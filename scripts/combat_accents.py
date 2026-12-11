"""Original combat and progression accents; regenerate without touching the paired score."""
import argparse
from pathlib import Path
import wave
import numpy as np


def guard(sample_rate=22050):
    t = np.arange(round(.22 * sample_rate)) / sample_rate
    # Inharmonic modes and a short attack suggest steel contact without a bass hit.
    modes = [(970, .30, 30), (1567, .19, 39), (2671, .10, 52), (4640, .05, 95)]
    sound = sum(gain * np.sin(2 * np.pi * hz * t) * np.exp(-t * decay)
                for hz, gain, decay in modes)
    return sound * (1 - np.exp(-t * 1800))


def cutin(sample_rate=22050):
    t = np.arange(round(.32 * sample_rate)) / sample_rate
    # A brief rising air stroke resolves into a small bright, inharmonic chime.
    envelope = np.sin(np.pi * np.minimum(t / .10, 1)) ** 2
    noise = np.random.default_rng(61823).uniform(-1, 1, len(t))
    air = (noise * .09 + np.sin(2 * np.pi * (540*t + 7000*t*t)) * .14) * envelope
    dt = np.maximum(t - .065, 0)
    chime = sum(gain * np.sin(2*np.pi*hz*dt) * np.exp(-dt*decay)
                for hz, gain, decay in [(1430, .14, 23), (2277, .07, 29), (3521, .03, 38)])
    return (air + chime) * np.clip((.32-t)/.035, 0, 1)


def levelup(sample_rate=22050):
    t = np.arange(round(.72 * sample_rate)) / sample_rate
    sound = np.zeros_like(t)
    # An original four-note ascending bell figure, with short soft attacks.
    for offset, hz in [(0, 659.255), (.095, 783.991), (.19, 987.767), (.285, 1318.51)]:
        dt = np.maximum(t-offset, 0)
        envelope = (1-np.exp(-dt*500))*np.exp(-dt*10)*(t>=offset)
        sound += (.15*np.sin(2*np.pi*hz*dt)+.035*np.sin(2*np.pi*hz*2.71*dt))*envelope
    return sound*np.clip((.72-t)/.06, 0, 1)


def approach(sample_rate=22050):
    duration = .38
    elapsed = np.arange(round(duration * sample_rate)) / sample_rate
    progress = elapsed / duration
    noise = np.random.default_rng(42161).normal(size=len(elapsed))
    soft = np.hanning(27)
    bright = np.hanning(7)
    low_air = np.convolve(noise, soft / soft.sum(), mode="same")
    high_air = np.convolve(noise, bright / bright.sum(), mode="same") - low_air
    envelope = np.sin(np.pi * progress) ** 2 * (.42 + .58 * progress)
    sweep = np.sin(2 * np.pi * (210 * elapsed + 1300 * elapsed ** 2)) * .025
    return ((.31 - .13 * progress) * low_air + (.055 + .21 * progress) * high_air + sweep) * envelope


def victory(sample_rate=22050):
    """A field drum and a brushed cymbal cadence over the continuing music."""
    duration = 1.36
    time = np.arange(round(duration * sample_rate)) / sample_rate
    mix = np.zeros_like(time)
    noise = np.random.default_rng(17891).normal(size=len(time))
    body = np.convolve(noise, [.09, .24, .34, .24, .09], mode="same")
    edge = noise - body
    for onset, strength in [(0.025, .7), (.23, .43), (.36, .55), (.56, 1.0)]:
        age = np.maximum(time - onset, 0)
        attack = 1 - np.exp(-age * 560)
        pitch = 56 * age + 1.8 * (1 - np.exp(-age * 26))
        skin = .28 * np.sin(2 * np.pi * pitch) * np.exp(-age * 14)
        rim = (.066 * body + .021 * edge) * np.exp(-age * 46)
        mix += (skin + rim) * strength * attack

    age = np.maximum(time - .53, 0)
    brush = (.035 * body + .029 * edge) * (1 - np.exp(-age * 29)) * np.exp(-age * 5.1)
    shimmer = sum(
        gain * np.sin(2 * np.pi * frequency * age) * np.exp(-age * decay)
        for frequency, gain, decay in [(947, .037, 11), (1613, .028, 13), (2687, .017, 14), (4249, .009, 19)]
    )
    mix += brush + shimmer * (1 - np.exp(-age * 90))
    dry = mix.copy()
    for delay, gain in [(.036, .18), (.083, .10)]:
        offset = round(delay * sample_rate)
        mix[offset:] += dry[:-offset] * gain
    return mix * np.clip((duration - time) / .17, 0, 1) * (.47 / np.max(np.abs(mix)))


def flood_rush(sample_rate=22050):
    duration = .76
    time = np.arange(round(duration * sample_rate)) / sample_rate
    noise = np.random.default_rng(18234).normal(size=len(time))
    low_window = np.hanning(83)
    high_window = np.hanning(9)
    rumble = np.convolve(noise, low_window / low_window.sum(), mode="same")
    spray = np.convolve(noise, high_window / high_window.sum(), mode="same") - rumble
    swell = np.sin(np.pi * np.minimum(time / .71, 1)) ** 2
    ripples = .57 + .25 * np.sin(time * 59) + .18 * np.cos(time * 103)
    breaking = np.exp(-((time - .22) / .12) ** 2)
    sound = (.40 * rumble + .19 * spray * ripples + .14 * spray * breaking) * swell
    return sound * (.49 / np.max(np.abs(sound)))


def legacy_vigil(voice, sample_rate):
    sound = np.zeros(round(1.52 * sample_rate))
    # A descending harp line settles on a low string note.
    notes = [(0, 69, .52, "harp", .50), (.20, 65, .66, "harp", .54),
             (.43, 62, .93, "harp", .69), (.43, 50, .86, "strings", .153)]
    for onset, pitch, length, instrument, volume in notes:
        note = voice(pitch, length, instrument, volume)
        start = round(onset * sample_rate)
        sound[start:start + len(note)] += note
    for delay, volume in [(.073, .13), (.131, .08)]:
        offset = round(delay * sample_rate)
        sound[offset:] += sound[:-offset] * volume
    tail = round(.16 * sample_rate)
    sound[-tail:] *= np.cos(np.linspace(0, np.pi * .5, tail)) ** 2
    return sound * (.34 / np.max(np.abs(sound)))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    effects = {"guard": guard, "cutin": cutin, "levelup": levelup, "approach": approach,
               "victory": victory, "flood-rush": flood_rush}
    parser.add_argument("--effect", choices=[*effects, "all"], default="all")
    args = parser.parse_args()
    for name, generate in effects.items():
        if args.effect not in [name, "all"]:
            continue
        output = Path(__file__).resolve().parent.parent / f"assets/audio/{name}.wav"
        sound = generate()
        with wave.open(str(output), "wb") as stream:
            stream.setparams((1, 2, 22050, 0, "NONE", "not compressed"))
            stream.writeframes((np.clip(sound, -.9, .9) * 32767).astype("<i2").tobytes())
        print(f"Wrote {output.name}: {len(sound)/22050:.2f}s, original synthesized accent")
