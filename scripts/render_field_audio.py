#!/usr/bin/env python3
"""Synthesize seamless stereo ambience beds for the campaign battlefields.

Whole-cycle swells cross the loop boundary. Brief, windowed stereo accents
fade well before it.
"""

import argparse
from pathlib import Path
import wave

import numpy as np


RATE = 22050
FRAMES = RATE * 8
FREQUENCIES = np.fft.rfftfreq(FRAMES, 1 / RATE)
PHASES = np.arange(FRAMES) * (2 * np.pi / FRAMES)
PROFILES = {
    "river": {
        "seed": 31393,
        "bands": [(100, 730, .73), (480, 2350, .27)],
        "swells": 3,
        "depth": .15,
        "spread": .29,
        "rms": .078,
    },
    "forest": {
        "seed": 76261,
        "bands": [(220, 1050, .31), (880, 3950, .69)],
        "swells": 2,
        "depth": .11,
        "spread": .36,
        "rms": .078,
    },
    "harbor": {
        "seed": 61871,
        "bands": [(55, 345, .78), (310, 1810, .22)],
        "swells": 2,
        "depth": .48,
        "spread": .26,
        "rms": .074,
    },
    "road": {
        "seed": 47732,
        "bands": [(118, 388, .44), (370, 870, .38), (790, 1770, .18)],
        "swells": 2,
        "depth": .26,
        "spread": .33,
        "rms": .048,
    },
    "mountain": {
        "seed": 54281,
        "bands": [(83, 365, .61), (330, 1460, .33), (1410, 3100, .06)],
        "swells": 2,
        "depth": .45,
        "spread": .42,
        "rms": .067,
    },
    "snow": {
        "seed": 43063,
        "bands": [(86, 260, .45), (270, 710, .49), (820, 2190, .12)],
        "swells": 2,
        "depth": .68,
        "spread": .45,
        "rms": .083,
    },
    "rain": {
        "seed": 68149,
        "bands": [(152, 502, .20), (680, 1520, .42), (1500, 3720, .47)],
        "swells": 3,
        "depth": .18,
        "spread": .48,
        "rms": .074,
        "rustles": [
            (1.46, .58, 470, 1760, .10, -.36),
            (4.01, .61, 760, 1950, .085, .42),
            (6.28, .74, 530, 1820, .095, .29),
        ],
    },
    "furnace": {
        "seed": 84913,
        "bands": [(40, 165, .64), (150, 550, .23), (750, 2350, .13)],
        "swells": 3,
        "depth": .28,
        "spread": .25,
        "rms": .057,
    },
    "engine": {
        "seed": 58109,
        "bands": [(46, 114, .55), (101, 268, .31), (305, 882, .14)],
        "swells": 8,
        "depth": .34,
        "spread": .30,
        "rms": .051,
    },
    "abbey": {
        "seed": 16365,
        "bands": [(90, 184, .54), (352, 632, .32), (752, 1270, .14)],
        "swells": 1,
        "depth": .18,
        "spread": .19,
        "rms": .044,
    },
    "village": {
        "seed": 90137,
        "bands": [(155, 420, .49), (460, 1210, .39), (1150, 2750, .12)],
        "swells": 1,
        "depth": .23,
        "spread": .36,
        "rms": .035,
        "calls": [
            (1.09, .13, 1900, 425, .10, -.57),
            (1.29, .16, 2210, -620, .078, -.52),
            (4.67, .11, 1640, 510, .063, .49),
            (4.83, .17, 2120, -530, .079, .52),
        ],
    },
    "aqueduct": {
        "seed": 74093,
        "bands": [(178, 580, .33), (625, 2080, .51), (1890, 4180, .16)],
        "swells": 4,
        "depth": .22,
        "spread": .46,
        "rms": .054,
        "calls": [
            (.44, .071, 1040, -720, .054, .43),
            (1.91, .069, 870, -410, .060, -.34),
            (2.27, .057, 1300, -590, .044, .40),
            (3.60, .085, 990, -435, .052, -.48),
            (5.28, .066, 1380, -720, .046, .36),
            (6.64, .081, 940, -580, .060, -.23),
            (7.04, .075, 1090, -590, .049, .44),
        ],
    },
    "observatory": {
        "seed": 64811,
        "bands": [(52, 154, .64), (292, 442, .25), (1270, 1760, .11)],
        "swells": 1,
        "depth": .25,
        "spread": .22,
        "rms": .035,
    },
    "castle": {
        "seed": 82531,
        "bands": [(116, 320, .54), (420, 980, .27), (1590, 3690, .19)],
        "swells": 3,
        "depth": .34,
        "spread": .42,
        "rms": .043,
        "rustles": [
            (.61, .28, 670, 1460, .062, .51),
            (2.50, .19, 840, 2800, .070, -.53),
            (4.84, .44, 590, 1880, .064, .39),
            (6.34, .26, 750, 2240, .074, -.56),
        ],
    },
    "folio": {
        "seed": 35903,
        "bands": [(145, 355, .32), (415, 970, .32), (1160, 2860, .36)],
        "swells": 2,
        "depth": .27,
        "spread": .35,
        "rms": .037,
        "rustles": [
            (.83, .54, 460, 1550, .095, -.40),
            (1.02, .26, 1460, 4500, .062, -.56),
            (3.04, .19, 850, 2840, .049, .48),
            (5.10, .64, 520, 1910, .105, .36),
            (5.33, .34, 1450, 3800, .071, .55),
            (6.78, .33, 1060, 3210, .064, -.43),
        ],
    },
    "valley-table": {
        "seed": 61057,
        "bands": [(62, 178, .65), (164, 404, .27), (373, 810, .08)],
        "swells": 1,
        "depth": .12,
        "spread": .15,
        "rms": .026,
        "rustles": [
            (2.81, .37, 85, 385, .18, -.28),
            (6.08, .52, 110, 470, .15, .25),
        ],
    },
}


def band_noise(random, low, high):
    spectrum = np.fft.rfft(random.standard_normal(FRAMES))
    safe_frequency = np.maximum(FREQUENCIES, 1)
    band = 1 / np.sqrt((1 + (low / safe_frequency) ** 6)
                       * (1 + (FREQUENCIES / high) ** 8))
    spectrum *= band
    spectrum[0] = 0
    samples = np.fft.irfft(spectrum, n=FRAMES)
    return samples / np.sqrt(np.mean(samples ** 2))


def render(profile):
    random = np.random.default_rng(profile["seed"])
    painted = np.zeros((FRAMES, 2))
    for low, high, strength in profile["bands"]:
        center = band_noise(random, low, high)
        for channel in range(2):
            side = band_noise(random, low, high)
            painted[:, channel] += strength * (center + profile["spread"] * side)

    swells = np.sin(PHASES * profile["swells"] - .75)
    secondary = np.sin(PHASES + .2)
    envelope = 1 + profile["depth"] * (.74 * swells + .26 * secondary)
    painted *= envelope[:, None]
    for start, duration, frequency, bend, strength, pan in profile.get("calls", ()):
        first = round(start * RATE)
        elapsed = np.arange(round(duration * RATE)) / RATE
        progress = elapsed / duration
        phase = 2 * np.pi * elapsed * (frequency + .5 * bend * progress)
        call = (np.sin(phase) + .18 * np.sin(phase * 2.01))
        phrase = strength * call * np.sin(np.pi * progress) ** 2
        stereo = np.sqrt(np.array([1 - pan, 1 + pan]) * .5)
        painted[first:first + len(phrase)] += phrase[:, None] * stereo
    for start, duration, low, high, strength, pan in profile.get("rustles", ()):
        first = round(start * RATE)
        count = round(duration * RATE)
        noise = band_noise(random, low, high)[first:first + count]
        window = np.sin(np.pi * np.arange(count) / count) ** 2
        stereo = np.sqrt(np.array([1 - pan, 1 + pan]) * .5)
        painted[first:first + count] += (strength * noise * window)[:, None] * stereo

    painted -= painted.mean(axis=0)
    painted *= profile["rms"] / np.sqrt(np.mean(painted ** 2))
    return np.rint(painted * 32767).astype("<i2")


def render_table_unroll():
    count = round(.72 * RATE)
    time = np.arange(count) / RATE
    window = np.sin(np.pi * np.arange(count) / (count - 1)) ** 2
    random = np.random.default_rng(81629)
    paper = band_noise(random, 240, 1650)[:count]
    fibers = band_noise(random, 1050, 4650)[:count]
    folds = [(.14, .037, .40), (.27, .041, .79), (.41, .027, .63), (.52, .044, .31)]
    crinkles = sum(strength * np.exp(-((time - center) / width) ** 2)
                   for center, width, strength in folds)
    center = window * (.073 * paper + .067 * fibers * crinkles)
    side = .009 * window * band_noise(random, 560, 2790)[:count]
    stereo = np.stack((center - side, center + side), axis=-1)
    return np.rint(stereo * 32767).astype("<i2")


def render_table_approach():
    count = round(.42 * RATE)
    progress = np.linspace(0, 1, count)
    window = np.sin(np.pi * progress) ** 2
    random = np.random.default_rng(57071)
    brush = band_noise(random, 190, 910)[:count]
    grain = band_noise(random, 940, 3800)[:count]
    flecks = np.exp(-((progress - .53) / .14) ** 2) + .48 * np.exp(-((progress - .71) / .07) ** 2)
    center = window * (.081 * brush + .057 * grain * flecks)
    side = .010 * window * band_noise(random, 630, 2100)[:count]
    stereo = np.stack((center - side, center + side), axis=-1)
    return np.rint(stereo * 32767).astype("<i2")


def render_tide_bell():
    """A bronze strike with a low, slow beating tail."""
    t = np.arange(round(RATE * 1.65)) / RATE
    stereo = np.zeros((len(t), 2))
    for i, (multiple, gain, decay) in enumerate([(1, .35, 2.5), (2.38, .18, 4), (3.09, .11, 5), (4.21, .09, 7)]):
        for channel in range(2):
            hz = 215 * multiple + channel * (.8 + i * .17)
            stereo[:, channel] += gain * np.exp(-decay*t) * np.sin(2*np.pi*hz*t+.26*i)
    envelope = np.minimum(1, t/.009) * np.minimum(1, (t[-1]-t)/.18)
    return np.rint(stereo * envelope[:, None] * 32767).astype("<i2")


def render_folio_stroke():
    """A wet contact followed by separate bristles dragging over paper."""
    time = np.arange(round(.205 * RATE)) / RATE
    random = np.random.default_rng(58413)
    bristles = band_noise(random, 760, 3900)[:len(time)]
    paper = band_noise(random, 360, 1140)[:len(time)]
    contact = np.exp(-((time - .027) / .017) ** 2)
    drag = np.exp(-((time - .090) / .056) ** 2)
    drag *= .72 + .19 * np.sin(2 * np.pi * 33 * time) + .09 * np.sin(2 * np.pi * 56 * time)
    ink = np.sin(2 * np.pi * (230 * time - 580 * time ** 2)) * np.exp(-time / .038)
    envelope = np.minimum(time / .009, 1) * np.minimum((time[-1] - time) / .035, 1)
    center = (.086 * bristles * drag + .074 * paper * contact + .056 * ink) * envelope
    side = .018 * bristles * drag * envelope
    stereo = np.stack((center - side, center + side), axis=-1)
    return np.rint(stereo * 32767).astype("<i2")


def render_folio_fold():
    """Two inward paper sweeps meet at the book’s spine."""
    time = np.arange(round(.315 * RATE)) / RATE
    random = np.random.default_rng(87271)
    stereo = np.zeros((len(time), 2))
    for center, width, pan in [(.108, .057, -.58), (.171, .062, .58)]:
        body = band_noise(random, 330, 1320)[:len(time)]
        rim = band_noise(random, 1450, 4600)[:len(time)]
        swell = np.exp(-((time - center) / width) ** 2)
        crease = np.exp(-((time - center - .043) / .017) ** 2)
        movement = .114 * body * swell + .075 * rim * crease
        stereo += movement[:, None] * np.sqrt([(1-pan)/2, (1+pan)/2])
    settle = np.exp(-((time - .265) / .020) ** 2)
    spine = band_noise(random, 82, 405)[:len(time)]
    stereo += (.075 * settle * spine)[:, None]
    gate = np.minimum(1, time / .018) * np.minimum(1, (time[-1] - time) / .026)
    return np.rint(stereo * gate[:, None] * 32767).astype("<i2")


def render_folio_clasp():
    """A heavy latch slips, then the released cover rustles."""
    time = np.arange(round(.42 * RATE)) / RATE
    random = np.random.default_rng(44862)
    wood = band_noise(random, 100, 595)[:len(time)]
    leather = band_noise(random, 320, 1480)[:len(time)]
    edge = band_noise(random, 1540, 5300)[:len(time)]
    stroke = .065 * wood * np.exp(-((time - .047) / .026) ** 2)
    crease = .092 * leather * np.exp(-((time - .133) / .057) ** 2)
    latch_time = np.maximum(time - .081, 0)
    latch_attack = np.minimum(latch_time * 560, 1)
    snap = np.zeros(len(time))
    for pitch, gain, ring in [(376, .24, .028), (928, .18, .047), (1718, .12, .050), (2921, .065, .026)]:
        snap += gain * np.sin(2 * np.pi * pitch * latch_time) * np.exp(-latch_time / ring)
    snap *= latch_attack
    snap += .117 * edge * np.exp(-((time - .083) / .0056) ** 2)
    paper = edge * (.077 * np.exp(-((time - .211) / .052) ** 2)
                    + .029 * np.exp(-((time - .319) / .033) ** 2))
    center = stroke + crease + snap + paper
    side = .18 * paper + .09 * crease
    gate = np.minimum(1, time / .013) * np.minimum(1, (time[-1] - time) / .038)
    stereo = np.stack((center - side, center + side), axis=-1) * gate[:, None]
    return np.rint(stereo * 32767).astype("<i2")


def render_mill_round():
    """A two-part field call, with a lower voice answering one beat later."""
    score = np.zeros((int(RATE * 2.45), 2))
    phrase = [(0, 62, .29), (.32, 65, .16), (.52, 64, .32),
              (.89, 69, .40), (1.36, 67, .21), (1.62, 62, .50)]
    for delay, transpose, pan, gain in [(0, 0, -.28, .26), (.27, -7, .32, .17)]:
        for onset, pitch, length in phrase:
            t = np.arange(round(RATE * length)) / RATE
            frequency = 440 * 2 ** ((pitch + transpose - 69) / 12)
            vibrato = .09 * np.sin(2 * np.pi * 5.1 * t)
            phase = 2 * np.pi * frequency * t + vibrato
            voice = np.sin(phase) + .31 * np.sin(2 * phase) + .16 * np.sin(3 * phase)
            envelope = np.minimum(t / .045, 1) * np.minimum((length - t) / .11, 1)
            start = round((onset + delay) * RATE)
            score[start:start + len(t)] += (gain * envelope * voice)[:, None] * np.sqrt([(1-pan)/2, (1+pan)/2])
    return np.rint(score * 32767).astype("<i2")


def write_audio(path, samples):
    with wave.open(str(path), "wb") as stream:
        stream.setnchannels(2)
        stream.setsampwidth(2)
        stream.setframerate(RATE)
        stream.writeframes(samples.tobytes())
    print(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path,
                        default=Path(__file__).resolve().parents[1] / "assets/audio")
    destination = parser.parse_args().output
    destination.mkdir(parents=True, exist_ok=True)
    for field, profile in PROFILES.items():
        write_audio(destination / f"field-{field}.wav", render(profile))
    write_audio(destination / "mill-round.wav", render_mill_round())
    write_audio(destination / "tide-bell.wav", render_tide_bell())
    write_audio(destination / "valley-unroll.wav", render_table_unroll())
    write_audio(destination / "valley-approach.wav", render_table_approach())
    write_audio(destination / "folio-stroke.wav", render_folio_stroke())
    write_audio(destination / "folio-fold.wav", render_folio_fold())
    write_audio(destination / "folio-clasp.wav", render_folio_clasp())


if __name__ == "__main__":
    main()
