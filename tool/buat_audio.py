"""Membuat efek suara dan musik latar SpeakUp Kids secara sintetis.

Semua suara dibuat dari nol (tanpa sampel berlisensi), jadi bebas dipakai.

    python3 tool/buat_audio.py

Butuh numpy. Hasilnya menimpa file di assets/audio/.
"""

import wave
from pathlib import Path

import numpy as np

SR = 22050
AKAR = Path(__file__).resolve().parent.parent / "assets" / "audio"
rng = np.random.default_rng(7)


def hz(nada: str) -> float:
    """'C5' → frekuensi. Mendukung tanda '#'."""
    urut = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    n = urut[nada[0]]
    i = 1
    if nada[i] == "#":
        n += 1
        i += 1
    oktaf = int(nada[i:])
    return 440.0 * 2 ** ((n + (oktaf - 4) * 12) / 12)


def waktu(detik: float) -> np.ndarray:
    return np.arange(int(detik * SR)) / SR


def selubung(n: int, serang=0.005, luruh=0.3) -> np.ndarray:
    t = np.arange(n) / SR
    a = np.clip(t / serang, 0, 1)
    return a * np.exp(-t / luruh)


def lonceng(f: float, durasi=0.6, luruh=0.25) -> np.ndarray:
    """Bunyi seperti glockenspiel: dasar + parsial tak harmonis."""
    t = waktu(durasi)
    x = (
        np.sin(2 * np.pi * f * t)
        + 0.35 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t / (luruh * 0.4))
        + 0.15 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t / (luruh * 0.2))
    )
    return x * selubung(len(t), 0.002, luruh)


def marimba(f: float, durasi=0.5) -> np.ndarray:
    t = waktu(durasi)
    x = np.sin(2 * np.pi * f * t) + 0.25 * np.sin(2 * np.pi * f * 4 * t) * np.exp(
        -t / 0.03
    )
    return x * selubung(len(t), 0.003, 0.18)


def petik(f: float, durasi=0.9, kecerahan=0.5) -> np.ndarray:
    """Senar dipetik (Karplus-Strong), terdengar seperti ukulele."""
    n = int(durasi * SR)
    p = max(2, int(SR / f))
    buf = rng.uniform(-1, 1, p)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * (0.993 + 0.006 * kecerahan)
    return out * selubung(n, 0.002, durasi * 0.6)


def campur(panjang: int, *bagian: tuple[float, np.ndarray, float]) -> np.ndarray:
    """Letakkan (detik_mulai, sinyal, volume) ke dalam satu jalur."""
    out = np.zeros(panjang)
    for mulai, x, v in bagian:
        i = int(mulai * SR)
        j = min(panjang, i + len(x))
        if i < panjang:
            out[i:j] += x[: j - i] * v
    return out


def normal(x: np.ndarray, puncak=0.85) -> np.ndarray:
    return x / (np.max(np.abs(x)) + 1e-9) * puncak


def simpan(nama: str, x: np.ndarray) -> None:
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    path = AKAR / nama
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print(f"{path.relative_to(AKAR.parent.parent)}  {len(x) / SR:.2f} dtk")


def benar() -> np.ndarray:
    """Dua denting naik yang cerah: 'ting-TING!'"""
    n = int(0.75 * SR)
    x = campur(
        n,
        (0.0, lonceng(hz("E6"), 0.6, 0.2), 0.7),
        (0.09, lonceng(hz("B6"), 0.65, 0.28), 0.9),
        (0.09, lonceng(hz("E7"), 0.4, 0.12), 0.25),
    )
    return normal(x, 0.8)


def salah() -> np.ndarray:
    """'Boing' lembut yang turun, tidak menakutkan."""
    t = waktu(0.42)
    f = 330 * np.exp(-t * 2.2)
    fase = 2 * np.pi * np.cumsum(f) / SR
    goyang = 1 + 0.08 * np.sin(2 * np.pi * 14 * t)
    x = (np.sin(fase * goyang) + 0.3 * np.sin(2 * fase)) * selubung(len(t), 0.01, 0.16)
    # Pukulan kayu kecil di awal.
    x[: int(0.03 * SR)] += marimba(hz("A3"), 0.03) * 0.5
    return normal(x, 0.6)


def horee() -> np.ndarray:
    """Arpeggio naik, lalu kilau bintang dan akor penutup."""
    n = int(1.8 * SR)
    nada = ["C5", "E5", "G5", "C6"]
    bagian = [(0.11 * i, marimba(hz(k), 0.45), 0.8) for i, k in enumerate(nada)]
    bagian += [(0.44, petik(hz(k), 1.2), 0.45) for k in ["C4", "E4", "G4", "C5"]]
    bagian += [(0.44, lonceng(hz("C7"), 1.0, 0.4), 0.35)]
    # Kilau: denting kecil acak di nada pentatonik tinggi.
    kilau = ["E7", "G7", "A6", "C7", "D7", "G6"]
    for i in range(10):
        bagian.append(
            (0.5 + i * 0.09, lonceng(hz(kilau[i % len(kilau)]), 0.3, 0.08), 0.18)
        )
    return normal(campur(n, *bagian), 0.85)


def musik() -> np.ndarray:
    """Loop 19,2 detik (8 birama 4/4 pada 100 bpm): ukulele, marimba, bas.

    Ekor nada di akhir dililitkan ke awal supaya loop tidak terputus.
    """
    bpm = 100
    ketuk = 60 / bpm
    birama = 4 * ketuk
    akor = [
        ["C4", "E4", "G4", "C5"],
        ["G3", "D4", "G4", "B4"],
        ["A3", "E4", "A4", "C5"],
        ["F3", "C4", "F4", "A4"],
    ] * 2
    bas = ["C3", "G2", "A2", "F2"] * 2
    # Melodi: (ketuk ke-, nada, panjang ketuk). Pentatonik C, riang.
    melodi = [
        (0, "E5", 1), (1, "G5", 1), (2, "A5", 0.5), (2.5, "G5", 0.5), (3, "E5", 1),
        (4, "D5", 1), (5, "G5", 1), (6, "D5", 1), (7, "B4", 1),
        (8, "C5", 1), (9, "E5", 1), (10, "A5", 1), (11, "G5", 1),
        (12, "F5", 1), (13, "E5", 0.5), (13.5, "D5", 0.5), (14, "C5", 2),
        (16, "E5", 0.5), (16.5, "E5", 0.5), (17, "G5", 1), (18, "C6", 1), (19, "A5", 1),
        (20, "G5", 1), (21, "D5", 1), (22, "B4", 0.5), (22.5, "D5", 0.5), (23, "G5", 1),
        (24, "A5", 1), (25, "G5", 1), (26, "E5", 1), (27, "C5", 1),
        (28, "D5", 1), (29, "E5", 1), (30, "C5", 2),
    ]
    panjang = 8 * birama
    n = int(panjang * SR)
    ekor = int(1.5 * SR)
    bagian = []
    # Ukulele: pola petik "turun, turun-naik, naik-turun-naik".
    pola = [(0, 1.0), (1, 0.6), (1.5, 0.5), (2.5, 0.5), (3, 0.7)]
    for b, nada in enumerate(akor):
        for pk, vol in pola:
            mulai = b * birama + pk * ketuk
            for s, k in enumerate(nada):
                bagian.append((mulai + s * 0.012, petik(hz(k), 0.8, 0.3), 0.16 * vol))
    for b, k in enumerate(bas):
        for pk in (0, 2):
            bagian.append((b * birama + pk * ketuk, marimba(hz(k), 0.6), 0.45))
    for kt, k, lama in melodi:
        bagian.append((kt * ketuk, marimba(hz(k), 0.35 + 0.25 * lama), 0.35))
        bagian.append((kt * ketuk, lonceng(hz(k) * 2, 0.3, 0.1), 0.05))
    # Shaker halus di setiap setengah ketuk.
    for i in range(int(panjang / (ketuk / 2))):
        desis = rng.uniform(-1, 1, int(0.05 * SR)) * selubung(int(0.05 * SR), 0.003, 0.015)
        bagian.append((i * ketuk / 2, desis, 0.05 if i % 2 else 0.08))

    x = campur(n + ekor, *bagian)
    x[:ekor] += x[n:]
    x = x[:n]
    return normal(x, 0.8)


if __name__ == "__main__":
    simpan("efek/benar.wav", benar())
    simpan("efek/salah.wav", salah())
    simpan("efek/horee.wav", horee())
    simpan("musik.wav", musik())
