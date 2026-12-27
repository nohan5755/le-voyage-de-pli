"""Commun aux deux plans : poser une chose sur le sol. SOL est la forme de l'île, définie avant l'inclusion"""

import time

T0 = time.time()


def pose(x, y, f=SOL, z0=19.0):
    x = np.atleast_1d(np.asarray(x, float))
    y = np.atleast_1d(np.asarray(y, float))
    z = np.full(len(x), z0, float)
    act = np.arange(len(x))
    for _ in range(140):
        v = f(np.stack([x[act], y[act], z[act]], 1))
        z[act] -= np.clip(v, -0.5, 2.2) * 0.95
        act = act[(np.abs(v) > 0.004) & (z[act] > -9)]
        if not len(act):
            break
    return z


def assise(x, y, f=SOL, z0=19.0, r=2.35):
    """où poser une margelle ronde sur un sol en pente : au-dessus du point le plus haut qu'elle couvre, sa cuvette dégagée"""
    a = np.arange(28) * 2 * np.pi / 28
    haut = lambda k: float(max(pose(x + k * q * np.cos(a), y + k * q * np.sin(a), f, z0).max() for q in (0.35, 0.7, 1.0)))
    z = max(haut(r * 0.82) + 0.17, haut(r) + 0.03)
    b = float(pose(x + r * np.cos(a), y + r * np.sin(a), f, z0).min())
    print("ASSISE", x, y, round(z, 2), "au centre", round(float(pose(x, y, f, z0)[0]), 2), "au plus bas", round(b, 2))
    return round(z, 3)


def espacer(P, d, n):
    """garde au plus n points, éloignés d'au moins d les uns des autres"""
    L = []
    for q in P:
        if len(L) >= n:
            break
        if all(np.hypot(q[0] - a[0], q[1] - a[1]) > d for a in L):
            L.append(q)
    return L


def rives(eau, haute, lo, hi, vides, roseaux=44, nenuphars=13, large=-2.6):
    """roseaux par touffes sur les berges, nénuphars au calme ; tirage à part, pour ne rien déplacer d'autre"""
    g = np.random.default_rng(77)
    x, y = g.uniform(lo[0], hi[0], 9000), g.uniform(lo[1], hi[1], 9000)
    k = np.ones(len(x), bool)
    for a, b, r in vides:
        k &= np.hypot(x - a, y - b) > r
    e = eau(x, y)
    b = bruit(x + 11, y, 4.5)
    f = lambda v, z: [round(float(q), 3) for q in (v[0], z, -v[1], g.uniform(0, 360), g.uniform(0.75, 1.15))]
    R = np.stack([x, y], 1)[k & (np.abs(e + 0.02) < 0.24) & (b > 0.12)]
    for i, v in enumerate(espacer(R, 0.42, roseaux)):
        Q.setdefault("Roseau%d" % (i % 2), []).append(f(v, haute(v[0], v[1])))
    N = np.stack([x, y], 1)[k & (e > large) & (e < -0.75) & (b > 0.02)]
    for i, v in enumerate(espacer(N, 1.35, nenuphars)):
        Q.setdefault("Nenuphar%d" % (i % 2), []).append(f(v, haute(v[0], v[1]) + 0.012))
