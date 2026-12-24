"""Makes the bell sounds in Shared/Sounds. Needs numpy. Run: python3 Design/make_sounds.py"""
import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "Shared" / "Sounds"

# Each overtone is (pitch relative to the note, loudness, how long it rings relative to the note).
HAND_BELL = [(1, 1, 1), (2, 0.55, 0.7), (3, 0.3, 0.45), (4.2, 0.15, 0.3), (5.4, 0.08, 0.2)]
METAL_BAR = [(1, 1, 1), (2.76, 0.4, 0.4), (5.4, 0.2, 0.2), (8.93, 0.08, 0.1)]
MUSIC_BOX = [(1, 1, 1), (2.01, 0.25, 0.6), (3.98, 0.18, 0.25), (6.3, 0.08, 0.12)]
CHURCH_BELL = [(0.5, 0.45, 1.5), (1, 0.8, 1), (1.19, 0.5, 0.8), (1.5, 0.35, 0.6), (2, 0.7, 0.55),
               (2.51, 0.25, 0.35), (2.66, 0.2, 0.3), (3.01, 0.25, 0.25), (4.1, 0.15, 0.18)]


def strike(pitch, ring, overtones):
    """One hit of a bell. `ring` is roughly how many seconds it takes to fade away."""
    t = np.arange(int(RATE * ring * 1.6)) / RATE
    sound = np.zeros_like(t)
    for ratio, loudness, length in overtones:
        if pitch * ratio < RATE / 2.2:
            # Two nearly equal pitches give the gentle shimmer of a real bell.
            tone = np.sin(2 * np.pi * pitch * ratio * t) + 0.35 * np.sin(2 * np.pi * pitch * ratio * 1.0015 * t)
            sound += loudness * tone * np.exp(-4.5 * t / (ring * length))
    return sound * np.minimum(t / 0.002, 1)


def mix(*hits):
    """Combines (start time, volume, sound) hits."""
    total = np.zeros(max(int(start * RATE) + len(sound) for start, _, sound in hits))
    for start, volume, sound in hits:
        first = int(start * RATE)
        total[first:first + len(sound)] += volume * sound
    return total


def save(name, sound, volume=0.6):
    fade = int(RATE * 0.08)
    sound = sound.copy()
    sound[-fade:] *= np.linspace(1, 0, fade)
    samples = (sound / np.abs(sound).max() * volume * 32767).astype("<i2")
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(samples.tobytes())


C5, G5, C6, D6, E6, G6, A6, C7, D7, E7, G7 = (
    523.25, 783.99, 1046.5, 1174.66, 1318.51, 1567.98, 1760, 2093, 2349.32, 2637.02, 3135.96)

save("Little Bell", strike(C7, 1.0, HAND_BELL))
save("Desk Bell", strike(D7, 1.5, METAL_BAR))
save("Two-Note Chime", mix((0, 0.8, strike(G5, 1.0, HAND_BELL)), (0.16, 1, strike(C6, 1.3, HAND_BELL))))
save("Music Box", mix(*[(i * 0.11, 1, strike(p, 0.9, MUSIC_BOX)) for i, p in enumerate([C6, E6, G6, C7])]))
save("Wind Chimes", mix(*[(start, volume, strike(p, 1.4, METAL_BAR)) for start, volume, p in [
    (0, 0.9, A6), (0.13, 0.6, E7), (0.21, 0.8, G6), (0.38, 0.5, D7), (0.47, 0.7, C7), (0.66, 0.4, G7)]]))
save("Jingle Bells", mix(*[(start + offset, volume * v, strike(p, 0.22, METAL_BAR))
    for start, volume in [(0, 1), (0.17, 0.7), (0.34, 0.9)]
    for offset, v, p in [(0, 1, 3520), (0.012, 0.8, 4186), (0.021, 0.7, 3951), (0.034, 0.5, 4699)]]))
save("Church Bell", strike(C5, 2.2, CHURCH_BELL))
