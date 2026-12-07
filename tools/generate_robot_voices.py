#!/usr/bin/env python3
"""Gera 3 blips de voz sintéticos (WAV mono 22050 Hz 16-bit) para Andrezam, M8 e Zeka."""

import math
import os
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RATE = 22050


def synth_voice(filename: str, syllables: list[tuple[float, float, float]], mode: str) -> str:
    samples: list[int] = []
    phase = 0.0
    for f0, f1, dur in syllables:
        n = int(RATE * dur)
        for i in range(n):
            t = i / max(1, n - 1)
            freq = f0 + (f1 - f0) * t
            if mode == "lounge":
                freq *= 1.0 + 0.025 * math.sin(2.0 * math.pi * 12.0 * (i / RATE))
            phase += 2.0 * math.pi * freq / RATE
            # Envelope suave (attack + decay)
            atk = min(1.0, t / 0.14)
            rel = min(1.0, (1.0 - t) / 0.25)
            env = atk * rel
            if mode == "forge":
                # Grave metálico quente (fundamental + 2º e 3º harmônicos suaves)
                val = (
                    0.68 * math.sin(phase)
                    + 0.26 * math.sin(phase * 2.0)
                    + 0.12 * math.sin(phase * 3.0)
                )
            elif mode == "tactical":
                # Agudo tático (onda quadrada filtrada suavemente)
                sq = math.tanh(2.4 * math.sin(phase))
                val = 0.72 * sq + 0.20 * math.sin(phase * 2.0)
            else:
                # Médio-grave acolhedor tipo sintetizador lounge
                val = 0.75 * math.sin(phase) + 0.22 * math.sin(phase * 1.5)
            sample = max(-1.0, min(1.0, val * env * 0.72))
            samples.append(int(sample * 32767.0))
        # Pequena pausa entre sílabas
        gap = int(RATE * 0.018)
        samples.extend([0] * gap)

    out_path = os.path.join(ROOT, "assets", "audio", "sfx", filename)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with wave.open(out_path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(RATE)
        wf.writeframes(struct.pack("<" + "h" * len(samples), *samples))
    return out_path


def main() -> None:
    specs = [
        ("voice_andrezam.wav", [(150.0, 168.0, 0.08), (195.0, 185.0, 0.08), (165.0, 148.0, 0.09)], "forge"),
        ("voice_m8.wav", [(420.0, 460.0, 0.065), (540.0, 520.0, 0.065), (460.0, 430.0, 0.08)], "tactical"),
        ("voice_zeka.wav", [(240.0, 260.0, 0.08), (290.0, 275.0, 0.085), (220.0, 205.0, 0.095)], "lounge"),
    ]
    for fname, sylls, mode in specs:
        p = synth_voice(fname, sylls, mode)
        print("OK:", os.path.relpath(p, ROOT))


if __name__ == "__main__":
    main()
