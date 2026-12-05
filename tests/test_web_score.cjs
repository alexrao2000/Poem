const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

const script = fs.readFileSync(require.resolve('../web/score.js'), 'utf8');
const settle = () => new Promise(resolve => setImmediate(resolve));

async function run() {
  const sources = [];
  const files = [];
  const strikes = [];
  const audio = {currentTime: 1, state: 'running', destination: {}};
  audio.createGain = () => {
    const events = [];
    return {connect: target => target, disconnect() {}, events, gain: {
      value: 1,
      cancelScheduledValues: time => events.push(['cancel', time]),
      setValueAtTime: (value, time) => events.push(['set', time, value]),
      linearRampToValueAtTime: (value, time) => events.push(['ramp', time, value]),
    }};
  };
  audio.createBufferSource = () => {
    const source = {
      connect(first) {this.input = first; return first;},
      start(time, offset) {sources.push(this); this.position = [time, offset];},
      stop(at) {this.stopAt = at ?? audio.currentTime;},
      disconnect() {},
    };
    return source;
  };
  const window = {
    AudioContext: function() { return audio; },
    OfflineAudioContext: function(_channels, _size, rate) {
      this.decodeAudioData = frames => ({length: frames, duration: frames / rate, numberOfChannels: 2});
    },
    addEventListener() {},
  };
  vm.runInNewContext(script, {
    window, URL, AbortController, document: {currentScript: {src: 'http://local/game/index.score.js?v=abcd'}},
    console: {warn: (...args) => strikes.push(args)},
    fetch: (url, {signal}) => new Promise(resolve => files.push({url, signal, resolve})),
  });
  const supply = (file, frames) => file.resolve({ok: true, arrayBuffer: async () => frames});
  const errors = [];
  const campaign = window.poemWebScore.create(() => errors.push('campaign'));
  campaign.select('reed_crossing', 22050, 44100);
  assert.equal(files.length, 0, 'Title selection prefetches no large audio assets');
  campaign.volume(0.2);
  campaign.play();
  assert.equal(files.length, 2);
  assert.equal(files[1].url.href, 'http://local/game/index.score-reed_crossing-ablaze.flac?v=abcd');
  supply(files[1], 44100);
  await settle();
  assert.equal(sources.length, 0, 'The faster stem never starts on its own');
  supply(files[0], 44100);
  await settle();
  assert.deepEqual(sources[0].position, sources[1].position);
  assert(sources.every(source => source.loop));
  campaign.mix(1, 0.45);
  const calm = sources[0].input.events;
  assert.deepEqual(calm.at(-1), ['ramp', 1.45, 0.001]);
  audio.currentTime = 1.2;
  campaign.mix(0, 0.45);
  const [, reversalTime, reversalGain] = calm.at(-25);
  assert.equal(reversalTime, 1.2);
  assert(reversalGain > 0.6 && reversalGain < 0.8, 'Reversal uses the blend at the browser clock');
  assert.deepEqual(calm.at(-1), ['ramp', 1.65, 1]);
  assert.equal(sources.length, 2, 'Mix reversals retain the actual playing pair');

  campaign.pause();
  assert(sources.every(source => source.stopAt === 1.2));
  audio.currentTime = 15;
  campaign.resume();
  assert.deepEqual(sources[2].position, sources[3].position);
  assert(Math.abs(sources[2].position[1] - 0.185) < 0.000001);
  assert.equal(sources[2].input.events.at(-1)[1], 15.45);
  campaign.select('folio', 22050, 44100);
  campaign.select('road', 22050, 44100);
  assert(files[2].signal.aborted && files[3].signal.aborted);
  assert.equal(sources[2].stopAt, undefined, 'The old score continues until its replacement is ready');
  for (const file of files.slice(2)) supply(file, 44100);
  await settle();
  assert.equal(sources.length, 6, 'Only the latest request reaches playback');
  assert(sources[2].stopAt > 15.45, 'The old pair drains on the audio clock');
  const audition = window.poemWebScore.create(() => errors.push('audition'));
  audition.select('greywood', 22050, 44100);
  audition.play();
  supply(files[6], 44100);
  supply(files[7], 22050);
  await settle();
  assert.deepEqual(errors, ['audition']);
  assert.equal(strikes.length, 1);
  assert.equal(sources.length, 6, 'A bad pair hands off to Godot without creating a partial audition');
  campaign.stop();
  assert(sources.slice(2).every(source => source.stopAt === 15));
  console.log('PASS: shared start/seek clock, ramp reversal, pause, overlapping requests and native fallback for a bad pair');
}

run().catch(error => { console.error(error); process.exitCode = 1; });
