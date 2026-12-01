"""Synthesises the three short lo-fi tracks the site's notch demo plays.

Everything is generated from scratch (no samples), so the audio is ours to
ship. Writes public/audio/<slug>.m4a (AAC via macOS `afconvert`).

    python3 -I scripts/make_demo_tracks.py
"""

import math
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "public" / "audio"


def midi_hz(n: float) -> float:
    return 440.0 * 2 ** ((n - 69) / 12)


def env(n: int, decay: float, attack: float = 0.004) -> np.ndarray:
    t = np.arange(n) / SR
    a = np.clip(t / attack, 0, 1)
    return a * np.exp(-t * decay)


def epiano(freq: float, dur: float, vel: float = 1.0) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    tone = (
        np.sin(2 * np.pi * freq * t)
        + 0.32 * np.sin(2 * np.pi * 2 * freq * t + 0.3)
        + 0.12 * np.sin(2 * np.pi * 3 * freq * t)
        + 0.05 * np.sin(2 * np.pi * 4.01 * freq * t)
    )
    trem = 1 + 0.06 * np.sin(2 * np.pi * 4.5 * t)
    return vel * tone * trem * env(n, 1.6, 0.008)


def bass(freq: float, dur: float) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    tone = np.sin(2 * np.pi * freq * t) + 0.25 * np.sin(2 * np.pi * 2 * freq * t)
    e = env(n, 2.2, 0.01) * np.clip((dur - t) / 0.05, 0, 1)
    return tone * e


def pluck(freq: float, dur: float) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    # soft triangle-ish lead
    ph = (freq * t) % 1.0
    tri = 2 * np.abs(2 * ph - 1) - 1
    tone = 0.6 * tri + 0.4 * np.sin(2 * np.pi * freq * t)
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5 * t)
    return tone * vib * env(n, 3.0, 0.01)


def kick() -> np.ndarray:
    n = int(0.35 * SR)
    t = np.arange(n) / SR
    f = 45 + 85 * np.exp(-t * 30)
    phase = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(phase) * env(n, 11, 0.001)


def snare(rng: np.random.Generator) -> np.ndarray:
    n = int(0.25 * SR)
    noise = rng.standard_normal(n)
    noise = np.diff(noise, prepend=0) * 0.6
    t = np.arange(n) / SR
    body = 0.5 * np.sin(2 * np.pi * 185 * t) * env(n, 30)
    return (noise * env(n, 22, 0.001) + body) * 0.55


def hat(rng: np.random.Generator) -> np.ndarray:
    n = int(0.06 * SR)
    noise = rng.standard_normal(n)
    noise = np.diff(np.diff(noise, prepend=0), prepend=0) * 0.25
    return noise * env(n, 70, 0.0005)


def lowpass(x: np.ndarray, taps: int) -> np.ndarray:
    k = np.hanning(taps)
    k /= k.sum()
    return np.convolve(x, k, mode="same")


def place(buf: np.ndarray, sig: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(at * SR)
    if i >= len(buf):
        return
    j = min(len(buf), i + len(sig))
    buf[i:j] += sig[: j - i] * gain


def render(spec: dict) -> np.ndarray:
    rng = np.random.default_rng(spec["seed"])
    bpm, root, prog = spec["bpm"], spec["root"], spec["prog"]
    beat = 60 / bpm
    bar = 4 * beat
    bars = spec["bars"]
    total = bars * bar + 3.0
    n = int(total * SR)
    keys = np.zeros(n)
    low = np.zeros(n)
    drums = np.zeros(n)
    lead = np.zeros(n)
    swing = beat * 0.08

    scale = [0, 3, 5, 7, 10] if spec["minor"] else [0, 2, 4, 7, 9]

    for b in range(bars):
        chord = prog[b % len(prog)]
        t0 = b * bar
        # keys: hit on 1, push on the "and" of 2
        for hit, vel in ((0.0, 0.9), (1.5 * beat + swing, 0.55)):
            for k, iv in enumerate(chord):
                strum = k * 0.012
                place(keys, epiano(midi_hz(root + 12 + iv), bar - hit + 0.6, vel), t0 + hit + strum, 0.16)

        has_drums = 4 <= b < bars - 3 or (b >= bars - 3 and b % 2 == 0 and b < bars - 1)
        if b >= 4:
            place(low, bass(midi_hz(root - 12 + chord[0]), beat * 1.6), t0, 0.5)
            place(low, bass(midi_hz(root - 12 + chord[0]), beat * 1.3), t0 + 2 * beat + swing, 0.4)
            if b % 2 == 1:
                place(low, bass(midi_hz(root - 12 + chord[2]), beat * 0.6), t0 + 3.5 * beat + swing, 0.32)
        if has_drums:
            place(drums, kick(), t0, 0.95)
            place(drums, kick(), t0 + 2.5 * beat + swing, 0.7)
            if b % 4 == 3:
                place(drums, kick(), t0 + 3.5 * beat + swing, 0.5)
            place(drums, snare(rng), t0 + beat, 0.55)
            place(drums, snare(rng), t0 + 3 * beat, 0.55)
            for e in range(8):
                at = t0 + e * beat / 2 + (swing if e % 2 else 0)
                place(drums, hat(rng), at, 0.5 if e % 2 == 0 else 0.3)

        if 8 <= b < bars - 2:
            # a lazy pentatonic melody, mostly on chord tones
            for e in range(8):
                if rng.random() < (0.42 if e % 2 == 0 else 0.22):
                    if rng.random() < 0.6:
                        note = root + 24 + chord[rng.integers(0, len(chord))]
                    else:
                        note = root + 24 + scale[rng.integers(0, 5)]
                    at = t0 + e * beat / 2 + (swing if e % 2 else 0)
                    place(lead, pluck(midi_hz(note), beat * 1.2), at, 0.13)

    keys = lowpass(keys, 9)
    lead = lowpass(lead, 7)
    crackle = (rng.random(n) < 0.0006) * rng.standard_normal(n) * 0.05
    hiss = lowpass(rng.standard_normal(n), 31) * 0.004

    # simple stereo: Haas-widened keys, lead slightly right
    d = int(0.013 * SR)
    left = keys + low + drums + 0.85 * lead + crackle + hiss
    keys_r = np.concatenate([np.zeros(d), keys[:-d]])
    right = keys_r + low + drums + 1.0 * lead + np.roll(crackle, 777) + hiss
    mix = np.stack([left, right], axis=1)

    # fade in/out
    t = np.arange(n) / SR
    fade = np.clip(t / 1.5, 0, 1) * np.clip((total - t) / 4.0, 0, 1)
    mix *= fade[:, None]
    mix = np.tanh(mix * 1.4)
    mix /= np.max(np.abs(mix)) / 0.89
    return mix


TRACKS = [
    {"slug": "golden-hour-drive", "bpm": 86, "root": 57, "minor": True, "seed": 7, "bars": 26,
     "prog": [[8, 12, 15, 19], [7, 10, 14, 17], [5, 8, 12, 15], [3, 7, 10, 14]]},
    {"slug": "paper-lanterns", "bpm": 76, "root": 50, "minor": False, "seed": 21, "bars": 22,
     "prog": [[0, 4, 7, 11, 14], [-3, 0, 4, 7, 11], [-7, -3, 0, 4, 7], [-5, -1, 2, 4, 9]]},
    {"slug": "night-shift", "bpm": 94, "root": 48, "minor": True, "seed": 3, "bars": 28,
     "prog": [[0, 3, 7, 10, 14], [-4, 0, 3, 7], [3, 7, 10, 14], [-2, 2, 5, 9]]},
]


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for spec in TRACKS:
            mix = render(spec)
            pcm = (mix * 32767).astype("<i2")
            wav = Path(tmp) / f"{spec['slug']}.wav"
            with wave.open(str(wav), "wb") as w:
                w.setnchannels(2)
                w.setsampwidth(2)
                w.setframerate(SR)
                w.writeframes(pcm.tobytes())
            dst = OUT / f"{spec['slug']}.m4a"
            subprocess.run(
                ["afconvert", "-f", "m4af", "-d", "aac", "-b", "128000", str(wav), str(dst)],
                check=True,
            )
            secs = len(mix) / SR
            print(f"{dst.name}: {math.floor(secs // 60)}:{int(secs % 60):02d}, {dst.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
