"""Membuat semua efek suara di assets/sfx (butuh numpy).

Jalankan dari root proyek: python3 tool/generate_sfx.py
"""

import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "sfx"
C5, D5, E5, G5, A5 = 523.25, 587.33, 659.26, 783.99, 880.0
C6, D6, E6, G6, C7 = 1046.5, 1174.66, 1318.51, 1567.98, 2093.0


def time(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def sweep(start, end, seconds, decay, attack=0.003):
    """Nada meluncur: dasar suara 'pop' dan 'boing'."""
    t = time(seconds)
    freq = start * (end / start) ** (t / seconds)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    return np.sin(phase) * np.exp(-t * decay) * np.minimum(1, t / attack)


def marimba(freq, seconds=0.5):
    t = time(seconds)
    return np.minimum(1, t / 0.003) * (
        np.sin(2 * np.pi * freq * t) * np.exp(-t * 8)
        + 0.22 * np.sin(2 * np.pi * freq * 3.93 * t) * np.exp(-t * 30)
    )


def bell(freq, seconds=0.9):
    t = time(seconds)
    return np.minimum(1, t / 0.003) * (
        np.sin(2 * np.pi * freq * t) * np.exp(-t * 5)
        + 0.3 * np.sin(2 * np.pi * freq * 2 * t) * np.exp(-t * 8)
        + 0.12 * np.sin(2 * np.pi * freq * 3.01 * t) * np.exp(-t * 14)
    )


def mix(*parts):
    """parts: (mulai_detik, volume, gelombang)."""
    length = max(int(start * RATE) + len(w) for start, _, w in parts)
    out = np.zeros(length)
    for start, gain, w in parts:
        i = int(start * RATE)
        out[i : i + len(w)] += gain * w
    return out


def notes(voice, freqs, step, start=0.0, gain=1.0):
    return [(start + i * step, gain, voice(f)) for i, f in enumerate(freqs)]


def chord(voice, freqs, start, gain=0.6):
    return [(start, gain, voice(f)) for f in freqs]


SPARKLE = [C7, E6 * 2, G6 * 2]

# nama: (gelombang, puncak). Suara yang sering terdengar dibuat lebih pelan.
SOUNDS = {
    "tap": (sweep(430, 950, 0.09, 38), 0.32),
    "locked": (mix((0, 1, marimba(196, 0.2)), (0.11, 1, marimba(165, 0.25))), 0.45),
    "pick": (sweep(330, 620, 0.10, 26), 0.32),
    "snap": (mix((0, 0.8, sweep(900, 420, 0.06, 45)), (0.04, 1, marimba(G5, 0.35))), 0.5),
    "wrong": (mix((0, 1, sweep(420, 300, 0.2, 9, 0.012)), (0.17, 1, sweep(330, 220, 0.3, 9, 0.012))), 0.38),
    "correct": (mix(*notes(bell, [E5, C6], 0.11)), 0.5),
    "success": (mix(*notes(marimba, [C5, E5, G5], 0.11), *chord(bell, [C5, E5, G5, C6], 0.34)), 0.6),
    "star_1": (mix(*notes(bell, [G5], 0.2)), 0.5),
    "star_2": (mix(*notes(bell, [G5, C6], 0.2)), 0.55),
    "star_3": (mix(*notes(bell, [G5, C6, E6], 0.2), *notes(bell, SPARKLE, 0.07, 0.62, 0.22)), 0.6),
    "mission": (mix(*notes(marimba, [G5, G5, C6], 0.12), *chord(bell, [E5, G5, C6], 0.37)), 0.6),
    "badge": (
        mix(
            *notes(marimba, [C5, E5, G5, C6], 0.1),
            *chord(bell, [D5, G5, A5, D6], 0.44, 0.45),
            *chord(lambda f: bell(f, 1.3), [C5, E5, G5, C6, E6], 0.74),
            *notes(bell, SPARKLE + [C7 * 2], 0.08, 0.9, 0.16),
        ),
        0.65,
    ),
}


def write(name, samples, peak):
    fade = min(len(samples), int(0.015 * RATE))
    samples = samples.copy()
    samples[-fade:] *= np.linspace(1, 0, fade)
    samples *= peak / np.abs(samples).max()
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((samples * 32767).astype("<i2").tobytes())


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (samples, peak) in SOUNDS.items():
        write(name, samples, peak)
        print(f"{name}: {len(samples) / RATE:.2f} dtk")
