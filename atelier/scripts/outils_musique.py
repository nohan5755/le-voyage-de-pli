"""Les instruments de la musique : à inclure après outils_sons.py"""

# musique : marimba, flûte et nappes, 92 à la noire, en sol
b = 60 / 92
NB = 64
L = int(R * b * NB)
S = np.zeros((2, L + R * 4))
m = lambda n: 440 * 2 ** ((n - 69) / 12)


def pose(y, q, p, v):
    i = int(q * b * R)
    y = y * v
    for c, k in ((0, 1 - p), (1, p)):
        S[c, i : i + len(y)] += y[: S.shape[1] - i] * k


def mar(n, d=0.9):
    t = T(d)
    h = m(n)
    return (
        np.sin(ph(np.full_like(t, h))) * np.exp(-t / 0.26)
        + 0.35 * np.sin(ph(np.full_like(t, h * 3.93))) * np.exp(-t / 0.05)
        + 0.1 * np.sin(ph(np.full_like(t, h * 9.2))) * np.exp(-t / 0.015)
    ) * np.minimum(t / 0.002, 1)


def flu(n, d):
    t = T(d)
    h = m(n) * (1 + 0.004 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(t / 0.3, 1))
    e = np.minimum(t / 0.05, 1) * np.minimum((d - t) / 0.09, 1)
    return (
        np.sin(ph(h)) + 0.22 * np.sin(ph(2 * h)) + 0.08 * np.sin(ph(3 * h)) + 0.05 * f(bl(d)[: len(t)], m(n) * 0.9, m(n) * 2.2)
    ) * e


def nap(n, d):
    t = T(d)
    h = m(n)
    return (
        sum(np.sin(ph(np.full_like(t, h * k))) for k in (0.997, 1, 1.004))
        / 3
        * np.minimum(t / 0.7, 1)
        * np.minimum((d - t) / 0.7, 1)
    )


def bas(n, d=0.7):
    t = T(d)
    return (
        (np.sin(ph(np.full_like(t, m(n)))) + 0.3 * np.sin(ph(np.full_like(t, 2 * m(n)))))
        * np.minimum(t / 0.006, 1)
        * np.exp(-t / 0.3)
    )
