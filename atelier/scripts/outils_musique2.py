"""Instruments et mixage des musiques du jeu : à inclure après outils_musique.py"""


def fin(n, S, L, v=0.8, ech=1.0):
    E = S.copy()
    for k, (d, x) in enumerate(
        ((0.031, 0.22), (0.047, 0.2), (0.071, 0.17), (0.103, 0.14), (0.151, 0.11), (0.223, 0.08), (0.331, 0.06))
    ):
        z = int(d * R)
        E[k % 2, z:] += S[(k + 1) % 2, :-z] * x * ech
    E[:, : R * 4] += E[:, L : L + R * 4]
    ec(n, E[:, :L], v)


def neuf(bpm, nb):
    global b, S, L
    b = 60 / bpm
    L = int(R * b * nb)
    S = np.zeros((2, L + R * 4))


def clo(n, d=2.2):
    t = T(d)
    h = m(n)
    return (
        np.sin(ph(np.full_like(t, h))) * np.exp(-t / 0.7)
        + 0.35 * np.sin(ph(np.full_like(t, h * 2.76))) * np.exp(-t / 0.22)
        + 0.15 * np.sin(ph(np.full_like(t, h * 5.4))) * np.exp(-t / 0.07)
    ) * np.minimum(t / 0.003, 1)
