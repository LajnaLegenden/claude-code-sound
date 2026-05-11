#!/usr/bin/env python3
import math, os, struct, sys, wave

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "sounds")

# (name, duration_s, [(freq_hz, amplitude)], attack_s, release_s)
TONES = [
    ("bell",  0.35, [(880.0, 0.55), (1760.0, 0.20)], 0.005, 0.30),
    ("chime", 0.45, [(1320.0, 0.50), (1980.0, 0.18)], 0.010, 0.35),
    ("ding",  0.30, [(1760.0, 0.55)],                 0.005, 0.25),
    ("pop",   0.08, [(440.0,  0.60)],                 0.002, 0.05),
    ("blip",  0.12, [(660.0,  0.55), (1320.0, 0.15)], 0.002, 0.08),
]


def env(t: float, dur: float, attack: float, release: float) -> float:
    if t < attack:
        return t / attack
    if t > dur - release:
        return max(0.0, (dur - t) / release)
    return 1.0


def render(path: str, dur: float, partials, attack: float, release: float) -> None:
    n = int(SR * dur)
    frames = bytearray()
    for i in range(n):
        t = i / SR
        s = sum(a * math.sin(2 * math.pi * f * t) for f, a in partials)
        s *= env(t, dur, attack, release)
        s = max(-1.0, min(1.0, s))
        frames += struct.pack("<h", int(s * 32767))
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(bytes(frames))


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    for name, dur, partials, attack, release in TONES:
        path = os.path.join(OUT, f"{name}.wav")
        render(path, dur, partials, attack, release)
        print(f"wrote {path} ({os.path.getsize(path)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
