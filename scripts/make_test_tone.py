"""Génère le son de test (petite mélodie de 12 s) : aucun audio n'est versionné."""
import math
import struct
import sys
import wave

RATE = 44_100
NOTES = [440.00, 523.25, 587.33, 659.25, 783.99, 659.25, 587.33, 523.25] * 3
NOTE_SECONDS = 0.5


def main(path: str) -> None:
    frames = bytearray()
    for frequency in NOTES:
        for i in range(int(RATE * NOTE_SECONDS)):
            t = i / RATE
            # Attaque de 10 ms puis décroissance, pour éviter les clics.
            envelope = min(t / 0.01, 1) * math.exp(-5 * t)
            value = math.sin(2 * math.pi * frequency * t) + 0.3 * math.sin(4 * math.pi * frequency * t)
            sample = int(32_767 * 0.5 * envelope * value)
            frames += struct.pack("<hh", sample, sample)
    with wave.open(path, "wb") as out:
        out.setnchannels(2)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(bytes(frames))


if __name__ == "__main__":
    main(sys.argv[1])
