"""Ce qui pousse sur la tête des îles : inclus par decor2.py et decor4.py, avec leurs outils"""


def touffe(p, c, n, g, bord, tons=("4f9f3e", "79ba4d", "a5d65a")):
    """une poignée de brins épais ; au bord de la mousse, ils retombent"""
    d0 = V(n[0], n[1], 0) / (np.hypot(n[0], n[1]) + 1e-6)
    for k in range(5 if not bord else 6):
        a = g.uniform(0, 2 * pi)
        l = g.uniform(0.45, 0.95) * (1.25 if bord else 1.0)
        d = V(cos(a), sin(a), 0) * 0.45 + n * 0.9 if not bord else d0 * g.uniform(0.5, 0.9) + V(cos(a), sin(a), 0) * 0.35 + n * 0.3
        t = np.cross(d, (0.1, 0.2, 1.0))
        t = t / (np.linalg.norm(t) + 1e-9)
        o = c + V(cos(a), sin(a), 0) * g.uniform(0, 0.3) - n * 0.08
        ton = hx(tons[int(g.integers(3))])
        P, C = [], []
        for u, w in ((0.0, 0.10), (0.45, 0.085), (0.8, 0.05)):
            m = o + d * l * u - V(0, 0, 1) * l * u * u * (0.95 if bord else 0.25)
            P += [m - t * w, m + t * w]
            C += [ton * (0.72 + 0.35 * u)] * 2
        P.append(o + d * l - V(0, 0, 1) * l * (0.95 if bord else 0.25))
        C.append(ton * 1.12)
        deux_faces(p, P, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 6)], np.clip(np.array(C), 0, 1), "uni", 0.9)


def buisson(p, c, g, tons=("4f9f3e", "86bf55", "b6dc63")):
    """un buisson rond fait de feuilles, comme ceux de l'île"""
    e = g.uniform(0.9, 1.5)
    p.forme(ellip(c + V(0, 0, 0.42 * e), (0.80 * e, 0.80 * e, 0.66 * e)), c - e, c + V(e, e, 1.5 * e), 0.28, hx(tons[0]), 240, "uni")
    for k in range(120):  # les feuilles se couchent sur la boule, comme des tuiles
        z = 1 - 1.45 * (k + 0.5) / 120
        a = k * 2.39996
        u = V(cos(a) * (1 - z * z) ** 0.5, sin(a) * (1 - z * z) ** 0.5, z)
        t = np.cross(u, (0.2, 0.1, 1.0)) * g.uniform(-1, 1) - V(0, 0, 0.8) + u * 0.45
        feuillage(p, c + V(0, 0, 0.42 * e) + u * V(0.84, 0.84, 0.70) * e, 0.50 * e, hx(tons[(k * 7 // 3) % 3]) * (0.88 + 0.20 * max(z, 0)), t, 0.2)


def semis(p, c, n, g, tons=("fff3e0", "ffcf4a", "ff86ab")):
    for k in range(4):
        a = g.uniform(0, 2 * pi)
        o = c + V(cos(a), sin(a), 0) * g.uniform(0.1, 0.7)
        tige(p, [o - n * 0.15, o + n * 0.5], 0.022, LIERRE, 4, "uni")
        fleur(p, o + n * 0.5, 0.20, hx(tons[k % 3]), 5, rot(g.uniform(-25, 25), g.uniform(-25, 25), 0))


def liane(p, c, n, g, f, tons=("4f9a4a", "86bf55")):
    """elle part de la mousse et descend le long de la joue"""
    P = [c - n * 0.1]
    l = int(g.integers(6, 13))
    for k in range(l):
        q = P[-1] + V(g.uniform(-0.16, 0.16), g.uniform(-0.16, 0.16), -0.42)
        m = grad(f, q[None], 0.1)[0]
        P.append(q - m * (f(q[None])[0] - 0.36))
    tige(p, P, np.linspace(0.075, 0.03, len(P)), hx(tons[0]) * 0.8, 5, "uni")
    for k, q in enumerate(P[1:]):
        m = grad(f, q[None], 0.1)[0]
        t = np.cross(m, (0, 0, 1.0))
        for s in (-1, 1):
            feuillage(p, q, g.uniform(0.30, 0.48), hx(tons[k % 2]), t * s + V(0, 0, -0.5) + m * 0.35, 0.25)
