"""D'une ossature à des surfaces : chaque trait devient une suite de quadrilatères, coins cassés ou pliés. Sert à la police et aux enseignes du décor"""

import numpy as np

norme = lambda v: v / np.hypot(*v)


def casser(P, c, ferme, w):
    """remplace chaque angle droit par deux plis plus doux, sans jamais raccourcir un tronçon au point qu'il se croise"""
    n, R = len(P), []
    for i, p in enumerate(P):
        if not ferme and i in (0, n - 1):
            R.append(p)
            continue
        a, b = P[i - 1] - p, P[(i + 1) % n] - p
        la, lb = np.hypot(*a), np.hypot(*b)
        if abs(a @ b) < 0.3 * la * lb and c > 0:
            ta = (la - 0.45 * w) / 2 if ferme or i > 1 else la - 0.24 * w
            tb = (lb - 0.45 * w) / 2 if ferme or i < n - 2 else lb - 0.24 * w
            q = min(c, ta, tb)
            if q < 0.02:
                R.append(p)
                continue
            R += [p + a / la * q, p + b / lb * q]
        else:
            R.append(p)
    return R


def coupe(d, c):
    n = np.array([-d[1], d[0]])
    if c == "h":
        return np.array([1.0, 0.0])
    if c == "v":
        return np.array([0.0, 1.0])
    a = np.radians(c)
    return n * np.cos(a) + d * np.sin(a)


def bande(trait, w, c):
    """(quadrilatères de la bande, triangles de recouvrement aux plis)"""
    pts, c0, c1 = trait[:3]
    ferme = c0 == "o"
    P = casser([np.array(p, float) for p in pts], c, ferme, w)
    if ferme:
        P = P + [P[0]]
    D = [norme(b - a) for a, b in zip(P, P[1:])]
    m = len(D)

    def joint(d, e):
        """la ligne où deux tronçons se rejoignent : un pli pour un angle franc, un simple biais pour un angle doux"""
        return norme(d + e) if d @ e < 0.45 else norme(np.array([-(d + e)[1], (d + e)[0]]))

    Q, R = [], []
    for k in range(m):
        d = D[k]
        n = np.array([-d[1], d[0]])
        f0 = joint(D[k - 1], d) if k or ferme else coupe(d, c0)
        f1 = joint(d, D[(k + 1) % m]) if k < m - 1 or ferme else coupe(d, c1)
        L = np.hypot(*(P[k + 1] - P[k]))
        s0, s1 = [w / 2 * (f @ d) / (f @ n) if abs(f @ n) > 0.05 else 0.0 for f in (f0, f1)]
        q = [P[k] + d * a + n * v * w / 2 for a, v in ((-s0, -1), (L - s1, -1), (L + s1, 1), (s0, 1))]
        Q.append(q)
        if (k or ferme) and D[k - 1] @ d < 0.45:  # le triangle où la bande se recouvre elle-même
            e = D[k - 1]
            t = [P[k] + f0 * (w / 2) / abs(f0 @ n), P[k] - f0 * (w / 2) / abs(f0 @ n)]
            dedans = P[k] + (d - e) * w / 2
            if abs(e @ d) < 0.3:
                R.append(t + [dedans])
    return Q, R
