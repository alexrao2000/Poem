#!/usr/bin/env python3
"""Render original weapon contacts and Watchtower bow strain."""

from pathlib import Path
import wave

import numpy as np


RATE = 22050
OUTPUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
PROFILES = {
    "sword": {
        "length": .22, "seed": 4417, "band": (680, 5800), "burst": .016, "body": .24,
        "partials": [(272, .35, .024), (1234, .22, .043), (1807, .16, .057), (3150, .07, .026)],
    },
    "axe": {
        "length": .31, "seed": 7153, "band": (95, 2900), "burst": .028, "body": .20,
        "partials": [(91, .60, .049), (144, .29, .057), (463, .19, .036), (906, .09, .027)],
    },
    "lance": {
        "length": .25, "seed": 8489, "band": (290, 4630), "burst": .018, "body": .23,
        "partials": [(186, .37, .028), (378, .21, .049), (784, .20, .036), (2046, .11, .051)],
    },
    "bow": {
        "length": .19, "seed": 6007, "band": (395, 3500), "burst": .011, "body": .26,
        "partials": [(211, .27, .026), (577, .31, .022), (1123, .14, .012), (1584, .06, .024)],
    },
}


def sound(profile):
    time = np.arange(round(RATE * profile["length"])) / RATE
    random = np.random.default_rng(profile["seed"])
    frequencies = np.fft.rfftfreq(len(time), 1 / RATE)
    low, high = profile["band"]
    safe = np.maximum(frequencies, 1)
    response = 1 / np.sqrt((1 + (low / safe) ** 6) * (1 + (frequencies / high) ** 8))
    noise = np.fft.irfft(np.fft.rfft(random.standard_normal(len(time))) * response, n=len(time))
    noise -= np.mean(noise)
    envelope = np.exp(-time / profile["burst"])
    samples = profile["body"] * noise * envelope / np.sqrt(np.mean(noise ** 2))
    for frequency, weight, decay in profile["partials"]:
        phase = 2 * np.pi * frequency * time
        samples += weight * np.sin(phase) * np.exp(-time / decay)
    # Round off the first two milliseconds and bring the tail fully to silence.
    samples *= np.sin(.5 * np.pi * np.minimum(time / .002, 1)) ** 2
    samples *= np.sin(.5 * np.pi * np.minimum((time[-1] - time) / .026, 1)) ** 2
    return samples * (.46 / np.max(np.abs(samples)))


def bow_strain():
    """A short run of dry leather and wood fibers under increasing tension."""
    length = .206
    time = np.arange(round(RATE * length)) / RATE
    random = np.random.default_rng(12485)
    frequencies = np.fft.rfftfreq(len(time), 1 / RATE)
    safe = np.maximum(frequencies, 1)
    response = 1 / np.sqrt((1 + (450 / safe) ** 6) * (1 + (frequencies / 2760) ** 8))
    noise = np.fft.irfft(np.fft.rfft(random.standard_normal(len(time))) * response, n=len(time))
    noise /= np.sqrt(np.mean(noise ** 2))
    fibers = np.zeros_like(time)
    for peak, width, gain, pitch in [
        (.034, .016, .49, 280), (.070, .022, .74, 350),
        (.119, .028, 1.0, 463), (.164, .016, .41, 543),
    ]:
        offset = time - peak
        grain = np.exp(-.5 * (offset / width) ** 2)
        phase = 2 * np.pi * (pitch * offset + .5 * 1380 * offset ** 2)
        wood = .54 * np.sin(phase) + .20 * np.sin(phase * 1.95) + .10 * np.sin(phase * 3.20)
        fibers += gain * grain * (wood + .33 * noise)
    edge = np.minimum(np.minimum(time, time[-1] - time) / .020, 1)
    fibers *= np.sin(edge * np.pi * .5) ** 2
    return fibers * (.29 / np.max(np.abs(fibers)))


def mothlight_flutter(duration, seed, knocks, tones, peak):
    time = np.arange(round(RATE * duration)) / RATE
    random = np.random.default_rng(seed)
    frequency = np.fft.rfftfreq(len(time), 1 / RATE)
    safe = np.maximum(frequency, 1)
    band = 1 / np.sqrt((1 + (950 / safe) ** 6) * (1 + (frequency / 5250) ** 8))
    wing = np.fft.irfft(np.fft.rfft(random.standard_normal(len(time))) * band, n=len(time))
    wing /= np.sqrt(np.mean(wing ** 2))
    envelope = np.zeros_like(time)
    for center, width, weight in knocks:
        envelope += weight * np.exp(-.5 * ((time - center) / width) ** 2)
    samples = .17 * envelope * wing
    for onset, pitch, glide, gain in tones:
        elapsed = np.maximum(0, time - onset)
        phase = 2 * np.pi * (pitch * elapsed + .5 * glide * elapsed ** 2)
        attack = np.minimum(1, elapsed / .014) ** 2
        decay = np.exp(-elapsed / .075)
        samples += gain * attack * decay * (np.sin(phase) + .23 * np.sin(phase * 2.06))
    edge = np.minimum(np.minimum(time, time[-1] - time) / .024, 1)
    samples *= np.sin(edge * np.pi * .5) ** 2
    return samples * (peak / np.max(np.abs(samples)))


def mothlight_cues():
    return {
        "release_mothlight": mothlight_flutter(
            .28, 5721, [(.023, .012, .8), (.067, .016, 1), (.115, .016, .7),
                       (.168, .017, .54), (.228, .018, .29)],
            [(.01, 392, -175, .18), (.07, 523, -260, .10)], .35),
        "impact_mothlight": mothlight_flutter(
            .19, 8341, [(.014, .010, 1), (.038, .014, .53), (.077, .019, .25)],
            [(.004, 322, -520, .33), (.012, 614, -840, .17)], .41),
        "return_mothlight": mothlight_flutter(
            .36, 6319, [(.033, .016, .24), (.082, .014, .45), (.137, .014, .57),
                       (.180, .016, .53), (.228, .013, .25)],
            [(.018, 330, 150, .10), (.107, 440, 110, .18), (.172, 659, 20, .22)], .33),
    }


def write(name, samples):
    pcm = np.rint(samples * 32767).astype("<i2")
    with wave.open(str(OUTPUT / f"{name}.wav"), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(pcm.tobytes())


def main():
    for family, profile in PROFILES.items():
        write(f"impact_{family}", sound(profile))
    write("draw_watchtower", bow_strain())
    for name, cue in mothlight_cues().items():
        write(name, cue)


if __name__ == "__main__":
    main()
