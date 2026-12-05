// The browser audio renderer can keep playing while Godot builds an arena.
// Keep both arrangements on the same clock, including their loop and seek.
(() => {
  const AudioContext = window.AudioContext || window.webkitAudioContext;
  const OfflineAudioContext = window.OfflineAudioContext || window.webkitOfflineAudioContext;
  if (!AudioContext || !OfflineAudioContext) return;
  const scoreURL = new URL(document.currentScript.src);
  let context;

  function audioContext() {
    if (!context) context = new AudioContext();
    return context;
  }

  function unlock() {
    const audio = audioContext();
    if (audio.state !== 'running') audio.resume().catch(() => {});
  }
  function unlockOnGesture() {
    // The gesture may arrive before Godot handles the button press.
    try { unlock(); } catch (_) { /* Playback can fall back to the engine. */ }
  }
  window.addEventListener('click', unlockOnGesture, {capture: true});
  window.addEventListener('keydown', unlockOnGesture, {capture: true});

  function gains(blend) {
    const calm = 1 - blend;
    const power = Math.sqrt(calm * calm + blend * blend + 0.76 * calm * blend);
    return [Math.max(0.001, calm / power), Math.max(0.001, blend / power)];
  }

  async function decode(audio, id, arrangement, signal) {
    const url = new URL(`index.score-${id}-${arrangement}.flac`, scoreURL);
    url.search = scoreURL.search;
    const response = await fetch(url, {signal});
    if (!response.ok) throw new Error(`Score download failed (${response.status})`);
    return audio.decodeAudioData(await response.arrayBuffer());
  }

  function create(onError) {
    let audio, output, voice, outgoing, pending, failed;
    let playing = false;
    let paused = false;
    let theme;
    let volume = 0;
    let offset = 0;
    let blend = 0;
    let ramp;

    function level(param, value, time, duration = 0) {
      param.cancelScheduledValues(time);
      if (duration) {
        param.setValueAtTime(param.value, time);
        param.linearRampToValueAtTime(value, time + duration);
      } else {
        param.setValueAtTime(value, time);
      }
    }

    function rampProgress(now) {
      if (!ramp) return 1;
      return Math.max(0, Math.min((now - ramp.start) / ramp.duration, 1));
    }

    function mixValue(now) {
      if (!ramp) return blend;
      return ramp.from + (blend - ramp.from) * rampProgress(now);
    }

    function pushMix(now) {
      if (!voice?.sources.length || voice.id !== theme.id) return;
      const value = mixValue(now);
      const remaining = ramp ? (1 - rampProgress(now)) * ramp.duration : 0;
      const start = gains(value);
      voice.gains.forEach((node, i) => level(node.gain, start[i], now));
      if (remaining <= 0) return;
      for (let step = 1; step <= 24; step++) {
        const progress = step / 24;
        const weights = gains(value + (blend - value) * progress);
        voice.gains.forEach((node, i) => {
          node.gain.linearRampToValueAtTime(weights[i], now + remaining * progress);
        });
      }
    }

    function drop(pair) {
      if (!pair) return;
      for (const node of pair.sources) {
        node.stop();
        node.disconnect();
      }
      pair.sources = [];
      pair.master.disconnect();
    }

    function start(pair, at, time) {
      pair.time = time;
      pair.offset = at % pair.buffers[0].duration;
      pair.master.connect(output);
      pair.sources = pair.buffers.map((buffer, i) => {
        const source = audio.createBufferSource();
        source.buffer = buffer;
        source.loop = true;
        source.connect(pair.gains[i]).connect(pair.master);
        source.start(time, pair.offset);
        return source;
      });
    }

    function crossfade(old, next, now) {
      drop(outgoing);
      outgoing = old;
      const end = now + 0.45;
      next.master.gain.setValueAtTime(0, now);
      next.master.gain.linearRampToValueAtTime(1, end);
      level(old.master.gain, 0, now, 0.45);
      for (const node of old.sources) node.stop(end);
      old.sources[0].onended = () => {
        if (outgoing !== old) return;
        drop(old);
        outgoing = null;
      };
    }

    function activate(pair) {
      const now = audio.currentTime + 0.015;
      const old = voice;
      voice = pair;
      start(pair, offset, now);
      offset = 0;
      pushMix(now);
      if (old?.sources.length) crossfade(old, pair, now);
      else drop(old);
    }

    function fail(error) {
      failed = true;
      transport.stop();
      console.warn('Poem browser score unavailable', error);
      onError();
    }

    async function cue() {
      if (!playing || paused || failed || pending?.theme === theme) return;
      if (voice?.id === theme.id) {
        if (!voice.sources.length) {
          const now = audio.currentTime + 0.015;
          start(voice, offset, now);
          pushMix(now);
        }
        return;
      }
      pending?.controller.abort();
      const request = {theme, controller: new AbortController()};
      pending = request;
      try {
        // Decode at the original rate to keep the authored loop sample and
        // avoid holding doubled PCM in memory on 44.1 or 48 kHz devices.
        const decoder = new OfflineAudioContext(2, 1, theme.rate);
        const buffers = await Promise.all(['calm', 'ablaze'].map(arrangement =>
          decode(decoder, request.theme.id, arrangement, request.controller.signal)));
        if (request !== pending) return;
        pending = null;
        if (buffers.some(buffer => buffer.length !== theme.frames || buffer.numberOfChannels !== 2)) {
          throw new Error('Score loop format differs from the authored pair');
        }
        if (!playing) return;
        const pair = {
          id: request.theme.id, buffers, sources: [], master: audio.createGain(),
          gains: buffers.map(() => audio.createGain()),
        };
        if (paused) {
          drop(voice);
          voice = pair;
        } else {
          activate(pair);
        }
      } catch (error) {
        if (!request.controller.signal.aborted) fail(error);
      }
    }

    const transport = {
      select(id, rate, frames) {
        if (theme?.id === id) return;
        theme = {id, rate, frames};
        offset = 0;
        blend = 0;
        ramp = null;
        pending?.controller.abort();
        pending = null;
        pushMix(audio?.currentTime ?? 0);
        cue();
      },
      play() {
        if (failed) return;
        try {
          if (!audio) {
            audio = audioContext();
            output = audio.createGain();
            output.gain.value = volume;
            output.connect(audio.destination);
          }
          unlock();
          playing = true;
          cue();
        } catch (error) {
          fail(error);
        }
      },
      mix(value, duration) {
        const now = audio?.currentTime ?? 0;
        const from = mixValue(now);
        ramp = duration && audio ? {from, start: now, duration} : null;
        blend = value;
        pushMix(now);
      },
      volume(gain) {
        volume = gain;
        if (output) level(output.gain, volume, audio.currentTime);
      },
      pause() {
        if (paused) return;
        paused = true;
        drop(outgoing);
        outgoing = null;
        if (!voice?.sources.length) return;
        const now = audio.currentTime;
        if (voice.id === theme.id) {
          offset = voice.offset + Math.max(0, now - voice.time);
          if (ramp) {
            const duration = ramp.duration * (1 - rampProgress(now));
            ramp = duration > 0 ? {from: mixValue(now), start: now, duration} : null;
          }
        }
        drop(voice);
      },
      resume() {
        paused = false;
        if (ramp) ramp.start = audio.currentTime;
        cue();
      },
      stop() {
        playing = false;
        pending?.controller.abort();
        pending = null;
        drop(voice);
        drop(outgoing);
        voice = outgoing = null;
        offset = 0;
        ramp = null;
        if (output) {
          output.disconnect();
          output = audio = null;
        }
      },
    };
    return transport;
  }

  window.poemWebScore = {create};
})();
