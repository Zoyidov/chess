"""Writes the game's sound effects to assets/sounds. Plain Python, no packages.

Run from the project root: python3 tool/make_sounds.py
"""
import math
import random
import struct
import wave

RATE = 44100


def silence(sec):
    return [0.0] * int(RATE * sec)


def knock(freq, sec=0.12, noise=0.5, gain=0.9):
    """A wooden tap: a short burst of noise and two fast-fading tones."""
    rng = random.Random(int(freq))
    out, low = [], 0.0
    for i in range(int(RATE * sec)):
        t = i / RATE
        low += 0.35 * (rng.uniform(-1, 1) - low)
        tone = math.sin(2 * math.pi * freq * t) * math.exp(-t * 45)
        tone += 0.5 * math.sin(2 * math.pi * freq * 2.76 * t) * math.exp(-t * 80)
        out.append(gain * (0.6 * tone + noise * low * math.exp(-t * 140)))
    return out


def tone(freq, sec, gain=0.4, fade=6.0, attack=0.006):
    out = []
    for i in range(int(RATE * sec)):
        t = i / RATE
        env = min(1, t / attack) * math.exp(-t * fade) * min(1, (sec - t) / 0.02)
        v = math.sin(2 * math.pi * freq * t)
        v += 0.3 * math.sin(4 * math.pi * freq * t) + 0.12 * math.sin(6 * math.pi * freq * t)
        out.append(gain * env * v)
    return out


def mix(*parts):
    """Each part is (start second, samples)."""
    n = max(int(RATE * at) + len(s) for at, s in parts)
    out = [0.0] * n
    for at, s in parts:
        k = int(RATE * at)
        for i, v in enumerate(s):
            out[k + i] += v
    return out


def save(name, samples, peak=0.85):
    top = max(abs(v) for v in samples) or 1
    data = b''.join(struct.pack('<h', int(v / top * peak * 32767)) for v in samples)
    with wave.open(f'assets/sounds/{name}.wav', 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data)


save('move', knock(310), 0.7)
save('capture', mix((0, knock(240, noise=0.9)), (0.055, knock(420, noise=0.7))), 0.85)
save('check', mix((0, knock(300)), (0.03, tone(740, 0.16)), (0.15, tone(988, 0.3))), 0.8)
save('low_time', mix((0, tone(880, 0.14, fade=8)), (0.18, tone(880, 0.14, fade=8)), (0.36, tone(660, 0.3))), 0.75)
save('tick', knock(1250, 0.05, noise=0.2), 0.4)
# The king wobbles, falls and rolls, over a low closing chord.
save('checkmate', mix(
    (0, knock(300)),
    (0.45, knock(190, 0.2, noise=1.0, gain=1.3)),
    (0.62, knock(230, 0.14, gain=0.7)),
    (0.74, knock(260, 0.12, gain=0.45)),
    (0.82, knock(280, 0.1, gain=0.3)),
    (0.55, tone(196, 1.3, 0.4, fade=2.6)),
    (0.65, tone(294, 1.2, 0.3, fade=2.6)),
    (0.75, tone(392, 1.2, 0.3, fade=2.6)),
), 0.9)
save('game_over', mix((0, tone(523, 0.3)), (0.16, tone(392, 0.6, fade=4))), 0.75)
