"""Commun à tous les sons : filtres, enveloppes, souffles, cloches et écriture des fichiers"""

import sys
import wave

import numpy as np
from scipy.signal import butter, sosfilt

R = 44100
g = np.random.default_rng(1)
O = sys.argv[1]
T = lambda d: np.arange(int(R * d)) / R


def f(x, lo, hi=None):
    return sosfilt(
        butter(2, (lo, hi) if lo and hi else (lo or hi), "band" if lo and hi else ("high" if lo else "low"), fs=R, output="sos"),
        x,
    )


def ec(n, x, v=0.8):
    x = np.asarray(x)
    x = x / np.abs(x).max() * v
    e = min(200, len(x) // 4)
    if n not in ("vent_plane", "ambiance", "glisse", "pluie") and not n.startswith("musique"):
        x[..., -e:] *= np.linspace(1, 0, e)
    s = x.ndim == 2
    w = wave.open(f"{O}/{n}.wav", "wb")
    w.setnchannels(2 if s else 1)
    w.setsampwidth(2)
    w.setframerate(R)
    w.writeframes(((x.T if s else x) * 32767).astype("<i2").tobytes())
    w.close()


bl = lambda d: g.normal(size=int(R * d))
ph = lambda h: 2 * np.pi * np.cumsum(h) / R


def env(t, a, d):
    return np.minimum(t / a, 1) * np.exp(-np.maximum(t - a, 0) / d)


def boucle(x, k):
    y = x[k:].copy()
    y[-k:] = y[-k:] * np.linspace(1, 0, k) + x[:k] * np.linspace(0, 1, k)
    return y


def souffle(d, a, b, q=0.35):
    t = T(d)
    n = bl(d)
    c = np.sin(np.pi * t / d) ** 1.4
    o = np.zeros_like(t)
    K = 12
    for i in range(K):
        h = a * (b / a) ** (i / (K - 1))
        w = np.exp(-(((t / d * K - i - 0.5) / 1.6) ** 2))
        o += f(n, h * (1 - q), h * (1 + q)) * w
    return o * c


def cloche(h, d, r=0.35):
    t = T(d)
    return (
        (
            np.sin(ph(np.full_like(t, h)))
            + 0.45 * np.sin(ph(np.full_like(t, h * 2.01))) * np.exp(-t * 5)
            + 0.2 * np.sin(ph(np.full_like(t, h * 3.98))) * np.exp(-t * 14)
        )
        * np.minimum(t / 0.003, 1)
        * np.exp(-t / r)
    )


def suite(l, d):
    x = np.zeros(int(R * d))
    for q, h, r in l:
        y = cloche(h, min(d - q, 1.6), r)
        i = int(q * R)
        x[i : i + len(y)] += y[: len(x) - i]
    return x
