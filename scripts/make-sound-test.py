#!/usr/bin/env python3
"""Writes the speaker test sound: make-sound-test.py OUT.wav

Two slow sweeps from 100 Hz to 16 kHz, first at -24 dB, then at -12 dB, each after a
short beep. Recorded with another phone in a fixed place, it shows the speaker's tone
curve, distortion, and how much the loud part is held back. Record it once for every
setting and compare the recordings: the microphone's own errors then cancel out.
"""
import math
import struct
import sys
import wave

RATE, LOW, HIGH, SECONDS = 48000, 100.0, 16000.0, 12.0
BEEP, GAP = 0.2, 0.8


def fade(i, n, edge=960):
    return min(1.0, i / edge, (n - 1 - i) / edge)


def beep(level):
    n = int(BEEP * RATE)
    return [level * fade(i, n) * math.sin(2 * math.pi * 1000 * i / RATE) for i in range(n)]


def sweep(level):
    n, k = int(SECONDS * RATE), math.log(HIGH / LOW)
    scale = 2 * math.pi * LOW * SECONDS / k
    return [level * fade(i, n) * math.sin(scale * (math.exp(i / n * k) - 1)) for i in range(n)]


def main(path):
    pause = [0.0] * int(GAP * RATE)
    sound = pause[:]
    for decibel in (-24, -12):
        level = 10 ** (decibel / 20)
        sound += beep(level) + pause + sweep(level) + pause
    with wave.open(path, "wb") as out:
        out.setparams((2, 2, RATE, 0, "NONE", ""))
        out.writeframes(b"".join(struct.pack("<hh", round(x * 32767), round(x * 32767)) for x in sound))
    print(f"{path}: {len(sound) / RATE:.1f} s")


if __name__ == "__main__":
    main(sys.argv[1])
