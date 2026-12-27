"""Animations du renard : chaque pose est une fonction du temps, puis cuite à 30 images/s."""

import numpy as np, bpy
from mathutils import Matrix, Vector, Quaternion, Euler
from math import sin, cos, pi, radians
from squelette import OS

PAR = {n: p for n, p, _, _ in OS}
TET = {n: Vector(h) for n, _, h, _ in OS}
FIN = {n: Vector(t) for n, _, _, t in OS}


def K(t, *k):
    """courbe douce passant par (temps, valeur)"""
    if t <= k[0][0]:
        return k[0][1]
    for (a, u), (b, v) in zip(k, k[1:]):
        if t <= b:
            x = (t - a) / (b - a)
            x = x * x * (3 - 2 * x)
            return u + (v - u) * x if not isinstance(u, tuple) else tuple(p + (q - p) * x for p, q in zip(u, v))
    return k[-1][1]


E = lambda x=0, y=0, z=0: Euler((radians(x), radians(y), radians(z)), "XYZ").to_matrix()


class Pose:
    def __init__(s):
        s.r = {}
        s.d = {}
        s.hips = (0, 0, 0)
        s.pied = {}
        s.root = 0.0


def bras(p, c, a, b, m=None):
    """directions du bras et de l'avant-bras, x compté vers l'extérieur"""
    k = 1 if c == "L" else -1
    p.d["arm." + c] = Vector((a[0] * k, a[1], a[2])).normalized()
    p.d["forearm." + c] = Vector((b[0] * k, b[1], b[2])).normalized()
    if m:
        p.r["hand." + c] = E(m[0], m[1] * k, m[2] * k)


def calculer(p, rest):
    """matrices de pose dans l'espace de l'armature, puis bases locales"""
    M = {}
    B = {}
    for n, pa, h, t in OS:
        R0 = rest[n]
        L = (rest[pa].inverted() @ R0) if pa else R0
        C = (M[pa] @ L) if pa else L.copy()
        G = C.to_3x3()
        rot = Matrix.Identity(3)
        if n in p.d or n in ("thigh.L", "thigh.R", "shin.L", "shin.R"):
            act = G @ Vector((0, 1, 0))
            if n in p.d:
                ch = M["chest"].to_3x3() @ rest["chest"].to_3x3().inverted()
                but = ch @ p.d[n]
            else:
                c = n[-1]
                A = Vector(p.pied[c][:3])
                H = C.to_translation()
                if n[0] == "t":
                    l1 = (FIN[n] - TET[n]).length
                    l2 = (FIN["shin." + c] - TET["shin." + c]).length
                    v = A - H
                    d = min(max(v.length, 0.02), (l1 + l2) * 0.9995)
                    v.normalize()
                    ca = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)
                    av = M["hips"].to_3x3() @ rest["hips"].to_3x3().inverted() @ Vector((0.12 * (1 if c == "L" else -1), -1, 0.0))
                    f = (av - v * av.dot(v)).normalized()
                    ca = max(-1, min(1, ca))
                    but = v * ca + f * (1 - ca * ca) ** 0.5
                else:
                    but = (A - H).normalized()
            rot = act.rotation_difference(but).to_matrix()
            B3 = G.inverted() @ rot @ G
            B[n] = B3.to_4x4()
        elif n.startswith("foot"):
            c = n[-1]
            pi_ = p.pied[c][3]
            ref = M["hips"].to_3x3() @ rest["hips"].to_3x3().inverted()
            z = Euler((0, 0, ref.to_euler("ZXY").z)).to_matrix()
            W = z @ E(pi_) @ R0.to_3x3()
            B[n] = (G.inverted() @ W).to_4x4()
        elif n == "hips":
            Q = rest[n].to_3x3()
            B[n] = Matrix.Translation(Q.inverted() @ Vector(p.hips)) @ (
                (Q.inverted() @ p.r.get(n, Matrix.Identity(3)) @ Q).to_4x4()
            )
        else:
            Q = R0.to_3x3()
            B[n] = (Q.inverted() @ p.r[n] @ Q).to_4x4() if n in p.r else Matrix.Identity(4)
        M[n] = C @ B[n]
    return B


def pieds(p, L=(0, 0, 0), R=(0, 0, 0), pl=0, pr=0):
    """décalage par rapport au repos ; pl/pr : inclinaison du pied, positif = pointe vers le bas"""
    p.pied["L"] = (0.072 + L[0], 0.008 + L[1], 0.055 + L[2], pl)
    p.pied["R"] = (-0.072 + R[0], 0.008 + R[1], 0.055 + R[2], pr)


def queue(p, x=0, z=0, phase=0, amp=0, dx=0):
    for i in range(5):
        p.r["tail%d" % (i + 1)] = E(x * (1 - 0.12 * i) + dx * i, 0, z + amp * sin(phase - i * 0.65))


def oreilles(p, a=0, b=0):
    for c, k in (("L", 1), ("R", -1)):
        p.r["ear1." + c] = E(-a, b * k, 0)
        p.r["ear2." + c] = E(-a * 0.5, b * k * 0.5, 0)


def tronc(p, x=0, y=0, z=0, tete=(0, 0, 0)):
    p.r["spine"] = E(x * 0.4, y * 0.4, z * 0.4)
    p.r["chest"] = E(x * 0.6, y * 0.6, z * 0.6)
    p.r["neck"] = E(*[q * 0.35 for q in tete])
    p.r["head"] = E(*[q * 0.65 for q in tete])


BB = ((0.42, -0.10, -1), (0.22, -0.42, -1))


def repos(t, T):
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w * 2)
    p.hips = (0.006 * sin(w), 0.004, -0.013 + 0.004 * b)
    p.r["hips"] = E(2, 1.5 * sin(w), 0)
    pieds(p, (0.006, -0.012, 0), (-0.006, 0.014, 0))
    tronc(p, -1 + 1.6 * b, -1.5 * sin(w), 0, (-2 - 1.6 * b, 1.8 * sin(w + 0.6), 4 * sin(w)))
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.48 + 0.03 * b, 0.02, -1), (0.20 + 0.03 * b, -0.38, -1))
    queue(p, 2, 0, w * 2, 7)
    oreilles(p, 2 * b, 1.5 * sin(w))
    return p


def curieux(t, T):
    p = repos(t, T)
    u = t / T
    g = K(u, (0, 0), (0.12, 38), (0.36, 42), (0.5, -34), (0.78, -40), (0.95, 0), (1, 0))
    tronc(p, 2, 0, g * 0.35, (-4, K(u, (0, 0), (0.2, 7), (0.5, -6), (0.8, -6), (1, 0)), g * 0.8))
    e = K(u, (0, 0), (0.18, 1), (0.4, 1), (0.5, 0), (1, 0))
    bras(
        p,
        "R",
        tuple(np.array((0.48, 0.02, -1)) * (1 - e) + np.array((0.75, -0.65, 0.15)) * e),
        tuple(np.array((0.2, -0.38, -1)) * (1 - e) + np.array((-0.55, -0.45, 0.85)) * e),
    )
    oreilles(p, 6 * sin(u * pi) * 1.0, 4 * sin(u * 30) * sin(u * pi))
    return p


def cycle(u, av, ar, h, sol):
    """trajectoire d'un pied : appui puis retour, u dans 0..1"""
    u %= 1
    if u < sol:
        s = u / sol
        return -av + (av + ar) * s, 0.0, (K(s, (0, -24), (0.22, 0), (0.6, 2), (1, 38)))
    s = (u - sol) / (1 - sol)
    return (
        ar - (av + ar) * (s * s * (3 - 2 * s)),
        h * sin(pi * min(1, s * 1.05)) ** 0.8 if s < 0.95 else h * 0.1,
        K(s, (0, 38), (0.35, 55), (0.8, -12), (1, -24)),
    )


def marche(t, T):
    p = Pose()
    u = t / T
    w = 2 * pi * u
    a = cycle(u, 0.085, 0.085, 0.05, 0.56)
    b = cycle(u + 0.5, 0.085, 0.085, 0.05, 0.56)
    pieds(p, (-0.018, a[0], a[1]), (0.018, b[0], b[1]), a[2], b[2])
    p.hips = (0.012 * sin(w + 0.6), 0, -0.022 + 0.010 * cos(2 * w + pi * 0.9))
    p.r["hips"] = E(4, 3 * sin(w), 7 * cos(w))
    tronc(p, 3, -3 * sin(w), -14 * cos(w), (-6, 2 * sin(w), 7 * cos(w)))
    for c, k in (("L", 1), ("R", -1)):
        s = k * cos(w) * 0.55
        bras(p, c, (0.42, s, -1), (0.18, s * 0.6 - 0.45, -1))
    queue(p, -2, 0, w, 11)
    oreilles(p, 4 * cos(2 * w), 0)
    return p


def course(t, T):
    p = Pose()
    u = t / T
    w = 2 * pi * u
    a = cycle(u, 0.135, 0.17, 0.15, 0.40)
    b = cycle(u + 0.5, 0.135, 0.17, 0.15, 0.40)
    h = 0.026 * sin(2 * w - pi * 0.75)
    fly = max(0, h) * 1.1
    pieds(p, (-0.03, a[0], a[1] + fly), (0.03, b[0], b[1] + fly), a[2], b[2])
    p.hips = (0, -0.02, -0.032 + h * 1.25)
    p.r["hips"] = E(13, 4 * sin(w), 15 * cos(w))
    tronc(p, 13, -5 * sin(w), -32 * cos(w), (-24 + 3 * cos(2 * w), 2 * sin(w), 17 * cos(w)))
    for c, k in (("L", 1), ("R", -1)):
        s = k * cos(w)
        bras(p, c, (0.52, 0.15 + 0.95 * s, -0.72), (0.10 + 0.10 * s, -0.75 + 0.35 * s, -0.10 - 0.55 * s))
    queue(p, -18 + 5 * sin(2 * w), 0, w, 13, 3)
    oreilles(p, -20 + 7 * sin(2 * w), -4)
    return p


def saut(t, T):
    p = Pose()
    e = K(t, (0, 0), (0.12, 1), (T, 0.75))
    s = K(t, (0, 1), (0.07, 0.0), (T, 0))
    p.hips = (0, -0.01, -0.05 * s + 0.02 * e)
    p.r["hips"] = E(6 - 10 * e, 0, 0)
    tronc(p, 8 - 16 * e, 0, 0, (-10 * e, 0, 0))
    pieds(p, (-0.01, -0.10 * e, 0.13 * e - 0.01), (0.01, 0.08 * e, 0.02 * e), 25 * e, 50 * e)
    bras(p, "L", (0.65, 0.35 - 0.5 * e, -1 + 1.7 * e), (0.35, -0.3 - 0.1 * e, -1 + 2.0 * e))
    bras(p, "R", (0.8, 0.35, -1 + 0.9 * e), (0.6, 0.1, -1 + 1.0 * e))
    queue(p, 14 * e, 0, 0, 0, -8 * e)
    oreilles(p, -16 * e, 0)
    return p


def chute(t, T):
    p = Pose()
    w = 2 * pi * t / T
    p.hips = (0, 0, 0.0)
    p.r["hips"] = E(7, 0, 0)
    tronc(p, 5, 0, 3 * sin(w), (9, 0, 0))
    pieds(p, (0.012, -0.05 + 0.02 * sin(w), 0.075), (-0.012, 0.05 - 0.02 * sin(w), 0.045), 18, 38)
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.95, 0.12, 0.35 + 0.16 * sin(w * 2 + k)), (0.75, -0.1, 0.75 + 0.2 * sin(w * 2 + k - 0.6)))
    queue(p, 22, 0, w, 5, 5)
    oreilles(p, 13, 4 + 3 * sin(w * 2))
    return p


def reception(t, T):
    p = Pose()
    e = K(t, (0, 1), (0.05, 1.25), (T, 0))
    p.hips = (0, 0.02 * e, -0.013 - 0.075 * e)
    p.r["hips"] = E(2 + 14 * e, 0, 0)
    tronc(p, 16 * e, 0, 0, (-12 * e, 0, 0))
    pieds(p, (0.02 * e + 0.006, -0.012 - 0.02 * e, 0), (-0.02 * e - 0.006, 0.014 + 0.01 * e, 0))
    for c in "LR":
        bras(p, c, (0.48 + 0.5 * e, 0.02 + 0.25 * e, -1 + 0.45 * e), (0.2 + 0.55 * e, -0.38 + 0.1 * e, -1 + 0.5 * e))
    queue(p, 2 - 20 * e, 0, 0, 0, 8 * e)
    oreilles(p, -14 * e, 5 * e)
    return p


def plane(t, T):
    p = Pose()
    w = 2 * pi * t / T
    p.hips = (0, 0.0, 0)
    p.r["hips"] = E(14 + 2 * sin(w), 2.5 * sin(w), 0)
    tronc(p, -6, -2 * sin(w), 0, (-9, 2 * sin(w + 0.5), 0))
    pieds(p, (-0.022, 0.055 + 0.025 * sin(w), 0.035), (0.022, 0.085 + 0.025 * sin(w + 1.3), 0.055), 48, 56)
    for c in "LR":
        bras(
            p, c, (1, -0.02, 0.30 + 0.03 * sin(w)), (0.80, -0.04, 0.62 + 0.05 * sin(w))
        )  # bras ouverts : les pattes tiennent les bords de la cape
    queue(p, 12 + 4 * sin(w), 0, w, 9, 3)
    oreilles(p, -14 + 4 * sin(w * 2), 3)
    return p


def attaque(sens, tours, dur, saute=0.0):
    def f(t, T):
        p = Pose()
        a = K(t, (0, 0), (0.05, -34), (0.05 + dur, 360 * tours), (T, 360 * tours))
        e = K(t, (0, 0), (0.06, 1), (0.05 + dur * 0.85, 1), (T, 0))
        ac = K(t, (0, 0), (0.05, 1), (0.13, 0), (T, 0))
        j = saute * sin(pi * min(1, max(0, (t - 0.05) / (dur + 0.03))))
        p.hips = (0, 0, -0.03 * e - 0.025 * ac + j)
        p.r["hips"] = E(0, 0, a * sens) @ E(7 * e, 0, 0)
        r = a * sens * pi / 180
        tronc(p, 5 * e, 0, 12 * sens * e, (-6 * e, 0, 14 * sens * e))

        # les pieds tournent avec le corps, une jambe en compas
        def q(x, y, z):
            return (cos(r) * x - sin(r) * y, sin(r) * x + cos(r) * y, z)

        g = q(0.078 + 0.03 * e, 0.008 - 0.02 * e, 0.055 + 0.05 * e * (sens > 0) + j)
        d = q(-0.078 - 0.03 * e, 0.008 + 0.02 * e, 0.055 + 0.05 * e * (sens < 0) + j)
        p.pied["L"] = (*g, 15 * e)
        p.pied["R"] = (*d, 15 * e)
        for c, k in (("L", 1), ("R", -1)):
            m = e
            bras(
                p,
                c,
                (0.48 + 0.6 * m, 0.02 - 0.1 * k * sens * m, -1 + 1.05 * m),
                (0.2 + 0.9 * m, -0.38 - 0.1 * k * sens * m, -1 + 1.12 * m),
            )
        queue(p, 2 - 6 * e, -16 * sens * e, 0, 0)
        oreilles(p, -12 * e, 10 * e)
        return p

    return f


def esquive(t, T):
    p = Pose()
    a = K(t, (0, 0), (T * 0.8, 360), (T, 360))
    e = K(t, (0, 0), (0.07, 1), (T * 0.72, 1), (T, 0))
    r = radians(a)
    p.hips = (0, 0, -0.10 * e + 0.02)
    R = E(a, 0, 0)
    p.hips = (0, 0, -0.013 - 0.055 * e + 0.17 * e * sin(pi * min(1, a / 360)))
    p.r["hips"] = R
    tronc(p, 58 * e, 0, 0, (38 * e, 0, 0))
    H = Vector((0, 0, 0.29 + p.hips[2]))
    for c, k in (("L", 1), ("R", -1)):
        v = R @ (Vector((k * 0.072, 0.008 - 0.09 * e, 0.055 + 0.11 * e)) - Vector((0, 0, 0.29))) + H
        p.pied[c] = (*v, a + 20 * e)
        bras(p, c, (0.48 - 0.1 * e, 0.02 - 0.8 * e, -1 + 0.4 * e), (0.2 - 0.45 * e, -0.38 - 0.4 * e, -1 + 0.2 * e))
    queue(p, 2 - 52 * e, 0, 0, 0, -3 * e)
    oreilles(p, -25 * e, 0)
    return p


def lancer(t, T):
    p = Pose()
    e = K(t, (0, 0), (0.07, -1), (0.14, 1), (T, 1))
    m = abs(e)
    p.hips = (0, -0.02 * e, -0.02)
    p.r["hips"] = E(6 * e, 0, 16 * e)
    tronc(p, 4 * e, 0, 26 * e, (-6 * m, 0, -22 * e))
    pieds(p, (0.01, 0.05 * m, 0.02 * m), (-0.01, -0.07 * m, 0.01 * m), 20 * m, 0)
    bras(p, "R", (0.25, -e * 1.0, -0.35 + 0.75 * max(0, e)), (0.0, -e * 1.0 - 0.1, -0.1 + 0.55 * max(0, e)))
    bras(p, "L", (0.8, 0.6 * e, -0.5), (0.6, 0.3, -0.8))
    queue(p, -6 * e, -10 * e)
    oreilles(p, -10 * m, 0)
    return p


def tracte(t, T):
    p = Pose()
    w = 2 * pi * t / T
    p.hips = (0, 0, 0)
    p.r["hips"] = E(56 + 2 * sin(w), 0, 8)
    tronc(p, 2, 0, 12, (-44, 0, -10))
    pieds(p, (-0.02, 0.19, 0.10 + 0.012 * sin(w)), (0.02, 0.155, 0.055 - 0.012 * sin(w)), 88, 92)
    bras(p, "R", (0.12, -0.35, 1), (0.02, -0.15, 1))
    bras(p, "L", (0.55, 0.3, -1), (0.4, 0.2, -1))
    queue(p, -24, 0, w, 7, 2)
    oreilles(p, -32, 0)
    return p


def pilonne(t, T):
    p = Pose()
    a = K(t, (0, 0), (0.20, 360), (T, 360))
    e = K(t, (0, 0), (0.10, 1), (0.2, 0.6), (T, 1))
    R = E(a, 0, 0)
    p.hips = (0, 0, 0)
    p.r["hips"] = R
    tronc(p, 24 * (1 - t / T), 0, 0, (10, 0, 0))
    H = Vector((0, 0, 0.29))
    for c, k in (("L", 1), ("R", -1)):
        v = R @ (Vector((k * 0.06, 0.008 - 0.04 * e, 0.055 + 0.10 * e)) - H) + H
        p.pied[c] = (*v, a - 10)
        bras(p, c, (0.8, 0.1, 0.9 * e - 0.4), (0.35, 0.0, 1.2 * e - 0.4))
    queue(p, 30 * e, 0, 0, 0, 4)
    oreilles(p, 16 * e, 0)
    return p


def ecrase(t, T):
    p = Pose()
    e = K(t, (0, 1.1), (0.10, 1), (T, 0))
    p.hips = (0, 0.01 * e, -0.013 - 0.10 * e)
    p.r["hips"] = E(2 + 16 * e, 0, 0)
    tronc(p, 20 * e, 0, 0, (-26 * e, 0, 0))
    pieds(p, (0.035 * e + 0.006, -0.012, 0), (-0.035 * e - 0.006, 0.014, 0))
    bras(p, "R", (0.48 - 0.2 * e, 0.02 - 0.5 * e, -1), (0.2 - 0.1 * e, -0.38, -1))
    bras(p, "L", (0.48 + 0.5 * e, 0.02 + 0.4 * e, -1 + 0.9 * e), (0.2 + 0.7 * e, -0.38 + 0.4 * e, -1 + 1.2 * e))
    queue(p, 2 + 20 * e, 0, 0, 0, 4 * e)
    oreilles(p, -14 * e, 0)
    return p


def touche(t, T):
    p = Pose()
    e = K(t, (0, 0), (0.06, 1), (0.22, 0.85), (T, 0))
    p.hips = (0, 0.04 * e, -0.013 - 0.02 * e)
    p.r["hips"] = E(2 - 18 * e, 0, 0)
    tronc(p, -14 * e, 6 * e, 10 * e, (16 * e, 8 * e, 0))
    pieds(p, (0.02 * e, -0.05 * e, 0.03 * e), (-0.02 * e, 0.03 * e, 0), -20 * e, 0)
    for c in "LR":
        bras(p, c, (0.48 + 0.5 * e, 0.02 - 0.6 * e, -1 + 1.1 * e), (0.2 + 0.3 * e, -0.38 - 0.5 * e, -1 + 1.5 * e))
    queue(p, 20 * e, 0, t * 30, 14 * e, 4 * e)
    oreilles(p, -30 * e, 10 * e)
    return p


def parler(t, T):
    p = repos(t, T)
    w = 2 * pi * t / T
    s = sin(w * 2)
    tronc(p, 2 + 2 * s, 0, 3 * sin(w), (-3 + 5 * sin(w * 3), 4 * sin(w), 5 * sin(w)))
    bras(p, "R", (0.55, -0.35, -0.8), (0.15, -1, 0.35 + 0.35 * s))
    bras(p, "L", (0.5, -0.15, -1), (0.2, -0.75, -0.45 - 0.2 * sin(w * 2 + 1)))
    return p


def saluer(t, T):
    p = repos(t, T)
    u = t / T
    e = K(u, (0, 0), (0.18, 1), (0.82, 1), (1, 0))
    s = sin(u * 2 * pi * 4) * e
    tronc(p, -2, -5 * e, 0, (-4, 8 * e, 0))
    m = lambda a, b: tuple(x + (y - x) * e for x, y in zip(a, b))
    bras(p, "R", m((0.48, 0.02, -1), (0.9, -0.1, 0.55)), m((0.2, -0.38, -1), (0.25 + 0.5 * s, -0.15, 1)))
    queue(p, 2, 0, u * 2 * pi * 4, 12 * e)
    oreilles(p, 4 * e, 0)
    return p


def joie(t, T):
    p = Pose()
    e = K(t, (0, 0), (0.16, -0.6), (0.34, 1), (T - 0.3, 1), (T, 0))
    u = max(0, e)
    j = 0.10 * sin(pi * min(1, max(0, (t - 0.18) / 0.3)))
    p.hips = (0, 0, -0.013 - 0.05 * max(0, -e) + j)
    p.r["hips"] = E(2 - 4 * u, 0, K(t, (0, 0), (0.16, -20), (0.40, 360), (T, 360)))
    a = radians(K(t, (0, 0), (0.16, -20), (0.40, 360), (T, 360)))
    tronc(p, -9 * u + 10 * max(0, -e), 0, 0, (-12 * u, 7 * u, 0))
    for c, k in (("L", 1), ("R", -1)):
        x, y = k * (0.075 + 0.01 * u), 0.008
        p.pied[c] = (cos(a) * x - sin(a) * y, sin(a) * x + cos(a) * y, 0.055 + j, 0)
    bras(p, "R", (0.48 - 0.2 * u, 0.02, -1 + 2.2 * u), (0.2 - 0.15 * u, -0.38 + 0.3 * u, -1 + 2.1 * u))
    bras(p, "L", (0.48 + 0.35 * u, 0.02, -1 + 0.55 * u), (0.2 - 0.9 * u, -0.38, -1 + 0.7 * u))
    queue(p, 2 + 10 * u, 0, t * 14, 14 * u)
    oreilles(p, 8 * u, 0)
    return p


# --- la cape au combat et en vol
def charge(t, T):
    """ramassé, les bras loin derrière : la cape se remplit d'air"""
    p = Pose()
    w = 2 * pi * t / T
    s = sin(w * 2)
    p.hips = (0.004 * s, 0.035, -0.075)
    p.r["hips"] = E(-4, 0, 18)
    tronc(p, -10, 0, 20, (8, 0, -30))
    pieds(p, (0.03, -0.07, 0), (-0.03, 0.09, 0.01), 0, 14)
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.75, 0.75 + 0.05 * s, -0.35), (0.45, 0.85, 0.05 + 0.08 * s))
    queue(p, -10, 0, w * 2, 9)
    oreilles(p, -20 + 4 * s, 4)
    return p


def souffle(t, T):
    """les deux bras balaient vers l'avant et lâchent la bourrasque"""
    p = Pose()
    e = K(t, (0, -1), (0.10, 1), (0.34, 1), (T, 0))
    r = K(t, (0, 1), (0.34, 1), (T, 0))
    m = max(0, e)
    p.hips = (0, 0.035 * (-min(0, e)) - 0.05 * m, -0.02 - 0.045 * r)
    p.r["hips"] = E(2 + 12 * m, 0, -18 * e * r)
    tronc(p, 16 * m - 8 * max(0, -e), 0, -20 * e * r, (-20 * m, 0, 24 * e * r))
    pieds(p, (0.02 * r, -0.08 * r, 0), (-0.02 * r, 0.10 * r, 0.012 * r), 0, 22 * m)
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.48 + 0.2 * r, 0.02 - 1.0 * e * r, -1 + 1.05 * r), (0.2 + 0.05 * r, -0.38 - 0.75 * e * r, -1 + 1.3 * r))
    queue(p, 2 - 14 * e, 0, t * 24, 8 * m)
    oreilles(p, -18 * m, 0)
    return p


def bouclier(t, T):
    """campé derrière la cape tendue"""
    p = Pose()
    w = 2 * pi * t / T
    s = sin(w)
    p.hips = (0, 0.02, -0.055 + 0.004 * s)
    p.r["hips"] = E(6, 0, 10)
    tronc(p, 8, 0, -4, (-10, 0, -4))
    pieds(p, (0.022, -0.06, 0), (-0.022, 0.075, 0.008), 0, 14)
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.72, -0.80, 0.10 + 0.02 * s), (-0.05, -1, 0.55))
    queue(p, 0, 0, w, 8)
    oreilles(p, -12, 5)
    return p


def pare(t, T):
    p = bouclier(0, 1)
    e = K(t, (0, 0), (0.05, 1), (T, 0))
    p.hips = (0, 0.02 + 0.05 * e, -0.055 - 0.03 * e)
    tronc(p, 8 - 22 * e, 0, -4, (-10 + 16 * e, 0, -4))
    oreilles(p, -12 - 14 * e, 5)
    return p


def pique(t, T):
    """en flèche, bras le long du corps"""
    p = Pose()
    w = 2 * pi * t / T
    s = sin(w)
    p.hips = (0, 0, 0.05)
    p.r["hips"] = E(98, 3 * s, 0)
    tronc(p, -4, 0, 0, (-52, 0, 0))
    a = 0.0
    for c, k in (("L", 1), ("R", -1)):
        p.pied[c] = (k * 0.05, 0.30, 0.36 + 0.012 * sin(w + k), 96)
        bras(p, c, (0.42, 0.55, -1), (0.30, 0.40, -1))
    queue(p, -26, 0, w, 6, 3)
    oreilles(p, -34, 0)
    return p


# --- emotes : ce que Pli sait faire pour le plaisir
def croise(p, e=1.0):
    """bras croisés haut sur la poitrine"""
    bras(p, "L", (0.42, -0.62, -0.30 + 0.1 * e), (-0.95, -0.42, 0.12))
    bras(p, "R", (0.42, -0.66, -0.42 + 0.1 * e), (-0.95, -0.34, 0.02))


def groove(t, T):
    """quatre temps à gauche, quatre temps à droite, une patte qui montre le ciel"""
    p = Pose()
    b = 4 * 2 * pi * t / T
    w = b / 4
    rb = abs(sin(b / 2))
    cote = cos(w)
    q = K((t / T) % 1, (0, 1), (0.42, 1), (0.5, -1), (0.92, -1), (1, 1))
    dx = 0.045 * sin(b / 2) * 1.0
    p.hips = (dx, 0, -0.050 + 0.036 * rb)
    p.r["hips"] = E(3, -9 * sin(b / 2), 14 * sin(b / 2))
    tronc(p, -3 + 5 * rb, 9 * sin(b / 2), -16 * sin(b / 2) + 10 * q, (6 - 12 * rb, -10 * sin(b / 2), 8 * q))
    pieds(
        p,
        (0.03, -0.01, 0.030 * max(0, -sin(b / 2))),
        (-0.03, 0.01, 0.030 * max(0, sin(b / 2))),
        28 * max(0, -sin(b / 2)),
        28 * max(0, sin(b / 2)),
    )
    for c, k in (("L", 1), ("R", -1)):
        h = max(0, min(1, 0.5 + 0.5 * q * k))
        m = lambda a, c_: tuple(x * (1 - h) + y * h for x, y in zip(a, c_))
        bras(
            p,
            c,
            m((0.62, -0.30 + 0.25 * sin(b / 2), -0.75), (0.62, -0.12, 0.85 + 0.18 * rb)),
            m((-0.35, -0.80, 0.10 + 0.35 * rb), (0.42, -0.10, 1.0)),
        )
    queue(p, 8, 0, b / 2, 20)
    oreilles(p, 10 * rb - 4, 6 * sin(b / 2))
    return p


def cosaque(t, T):
    """accroupi, une patte après l'autre lancée devant"""
    p = Pose()
    w = 2 * pi * t / T
    s = sin(w)
    h = abs(sin(w))
    a = max(0, s)
    b = max(0, -s)
    p.hips = (-0.02 * s, 0.03, -0.125 + 0.045 * h)
    p.r["hips"] = E(-6, 0, 8 * s)
    tronc(p, 4, 0, -10 * s, (4 - 6 * h, 6 * s, 4 * s))
    pieds(
        p,
        (0.01 + 0.02 * a, 0.03 - 0.20 * a, 0.075 * a + 0.012 * h),
        (-0.01 - 0.02 * b, 0.03 - 0.20 * b, 0.075 * b + 0.012 * h),
        10 * (1 - a) - 38 * a,
        10 * (1 - b) - 38 * b,
    )
    croise(p, h)
    queue(p, 24, 0, w, 14, 2)
    oreilles(p, -6 + 12 * h, 0)
    return p


def toupie(t, T):
    """tourne sur une patte, les bras en corolle"""
    p = Pose()
    a = K(t / T, (0, 0), (1, 360))
    u = t / T * 2 * pi
    r = radians(t / T * 360)
    b = sin(u * 2)
    p.hips = (0, 0, 0.008 + 0.008 * b)
    p.r["hips"] = E(0, 0, degrees_(r))
    tronc(p, -5, 0, 0, (-8, 8 * sin(u), 0))
    q = lambda x, y, z: (cos(r) * x - sin(r) * y, sin(r) * x + cos(r) * y, z)
    p.pied["L"] = (*q(0.02, 0.0, 0.062), 42)
    p.pied["R"] = (*q(-0.055, -0.02, 0.185), 60)
    for c in "LR":
        bras(p, c, (0.62, -0.12, 0.95 + 0.05 * b), (-0.45, -0.10, 1.0))
    queue(p, -12, -20, 0, 0)
    oreilles(p, -10, 14)
    return p


def sieste(t, T):
    """allongé sur le dos, une patte croisée qui bat la mesure"""
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w)
    p.hips = (0, 0.10, -0.185 + 0.004 * b)
    p.r["hips"] = E(-74, 0, 0)
    tronc(p, 8 + 2.5 * b, 0, 0, (16 + 2 * b, 3 * sin(w), 0))
    p.pied["L"] = (0.085, -0.235, 0.055, 2)
    p.pied["R"] = (0.045, -0.225, 0.235 + 0.012 * sin(w * 2), -42 + 16 * sin(w * 2))
    for c in "LR":
        bras(p, c, (0.80, 0.35, 0.72), (-0.62, 0.62, 0.55))
    queue(p, 40, 0, w, 5, -5)
    oreilles(p, -6 + 3 * b, 8)
    return p


def salto(t, T):
    """un salto arrière, réception, bras levés"""
    p = Pose()
    c = K(t, (0, 0), (0.16, 1), (0.26, 0), (0.74, 0), (0.84, 1), (1.0, 0))
    v = max(0, min(1, (t - 0.20) / 0.56))
    a = -360 * K(v, (0, 0), (0.5, 0.5), (1, 1))
    e = sin(pi * v)
    f = K(t, (0.86, 0), (1.02, 1), (T - 0.15, 1), (T, 0))
    R = E(a, 0, 0)
    p.hips = (0, 0, -0.013 - 0.075 * c + 0.52 * e * 1.0)
    p.r["hips"] = R
    tronc(p, 22 * e + 14 * c - 8 * f, 0, 0, (18 * e - 10 * f, 0, 0))
    H = Vector((0, 0, 0.29 + p.hips[2]))
    for q, k in (("L", 1), ("R", -1)):
        x = (
            R
            @ (
                Vector(
                    (
                        k * (0.072 + 0.012 * c),
                        0.008 - 0.05 * e,
                        0.055 + 0.10 * e + (p.hips[2] * -1 if v <= 0 or v >= 1 else 0) * 0,
                    )
                )
                - Vector((0, 0, 0.29))
            )
            + H
            if 0 < v < 1
            else Vector((k * (0.074 + 0.02 * c + 0.012 * f), 0.008, 0.055))
        )
        p.pied[q] = (*x, a + 18 * e)
        bras(p, q, (0.55, -0.25 * e + 0.45 * c, -0.9 + 1.9 * max(e, f)), (0.25 + 0.2 * f, -0.30, -0.8 + 1.8 * max(e * 0.4, f)))
    queue(p, 6 - 26 * e + 10 * f, 0, t * 16 * f, 12 * f)
    oreilles(p, -18 * e + 8 * f, 0)
    return p


def reverence(t, T):
    p = repos(t, T)
    u = t / T
    e = K(u, (0, 0), (0.12, -0.12), (0.36, 1), (0.64, 1), (0.92, 0), (1, 0))
    m = lambda a, b: tuple(x + (y - x) * max(0, e) for x, y in zip(a, b))
    p.hips = (0, 0.03 * max(e, 0), -0.013 - 0.03 * max(e, 0))
    p.r["hips"] = E(2 + 24 * e, 0, 0)
    tronc(p, 30 * e, 0, 6 * e, (14 * e, 5 * e, 0))
    pieds(p, (0.006, -0.012 - 0.07 * max(e, 0), 0), (-0.02, 0.05 * max(e, 0) + 0.014, 0.015 * max(e, 0)), 0, 26 * max(e, 0))
    bras(p, "R", m((0.48, 0.02, -1), (0.30, -0.85, -0.55)), m((0.2, -0.38, -1), (-1, -0.35, -0.10)))
    bras(p, "L", m((0.48, 0.02, -1), (0.95, 0.55, 0.10)), m((0.2, -0.38, -1), (0.75, 0.60, 0.35)))
    queue(p, 2 + 20 * max(e, 0), 0, u * 12, 6)
    oreilles(p, -12 * max(e, 0), 0)
    return p


def caresse(t, T):
    """penché vers une laine, le poids qui va et vient avec la main ; le jeu pose ensuite les pattes pile sur le mouton"""
    p = Pose()
    w = 2 * pi * t / T
    s = sin(w)
    c_ = cos(w)
    p.hips = (0.014 * s, -0.028 + 0.008 * c_, -0.040 - 0.006 * c_)
    p.r["hips"] = E(12 + 1.5 * c_, 2 * s, 5 * s)
    tronc(p, 9 + 2.5 * c_, -2.5 * s, 9 * s, (-7 - 2 * c_, 7 + 3 * s, -6 * s))
    pieds(p, (0.016, -0.055, 0), (-0.020, 0.075, 0.012), 0, 18)
    bras(p, "R", (0.30 - 0.10 * s, -0.80, -0.30), (-0.10 - 0.35 * s, -1, 0.10))
    bras(p, "L", (0.42, -0.70, -0.42), (-0.05, -1, 0.05))
    queue(p, 16, 0, w * 2, 20)
    oreilles(p, 5 + 3 * c_, 7 + 3 * s)
    return p


degrees_ = lambda r: r * 180 / pi
def assise(p, b=0.0, ecart=0.075, av=-0.275, lev=0.0):
    """les fesses par terre, les jambes devant, la pointe des pieds en l'air"""
    p.hips = (0, 0.05, -0.200 + 0.004 * b)
    p.pied["L"] = (ecart, av, 0.075 + lev, -58)
    p.pied["R"] = (-ecart, av + 0.012, 0.075 + lev, -58)


def glisse(t, T):
    """assis sur sa cape comme sur une luge, les pattes sur le bord relevé"""
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w * 2)
    assise(p, b, 0.085, -0.265, 0.02 + 0.006 * b)
    p.r["hips"] = E(-16 + 1.5 * b, 3 * sin(w), 0)
    tronc(p, 14 + 2 * b, -4 * sin(w), 0, (4 - 2 * b, 3 * sin(w + 0.5), 3 * sin(w)))
    for c in "LR":
        bras(p, c, (0.42, -0.85, -0.45 + 0.05 * b), (0.02, -1, -0.12 + 0.06 * b))
    queue(p, 14 + 4 * b, 0, w * 2, 9, 1)
    oreilles(p, -26 + 6 * b, -5)
    return p


def glisse_haut(t, T):
    """youhou : les deux bras au ciel, la tête en arrière"""
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w)
    assise(p, b, 0.105, -0.262, 0.05 + 0.014 * b)
    p.r["hips"] = E(-22 + 2 * b, 0, 0)
    tronc(p, 4 + 2 * b, 0, 5 * b, (-8 + 3 * b, 5 * b, 0))
    for c, k in (("L", 1), ("R", -1)):
        q = sin(w + 0.9 * k)
        bras(p, c, (0.62 + 0.12 * q, -0.10, 0.95), (0.34 - 0.25 * q, -0.12, 1.0))
    queue(p, 6, 0, w, 14, 2)
    oreilles(p, -20 + 9 * b, 6)
    return p


def glisse_depart(t, T):
    """un petit bond, et hop, assis"""
    p = Pose()
    e = K(t, (0, 0), (0.10, 0.25), (0.30, 1), (T, 1))
    h = 0.17 * sin(pi * min(1, max(0, (t - 0.04) / 0.28)))
    c = K(t, (0, 0), (0.07, 1), (0.16, 0), (T, 0))
    q = K(t, (0.28, 0), (0.33, 1), (T, 0))
    p.hips = (0, 0.05 * e, -0.200 * e + h - 0.07 * c - 0.012 * q)
    p.r["hips"] = E(-16 * e + 10 * c, 0, 0)
    tronc(p, 14 * e + 14 * c + 8 * q, 0, 0, (4 * e - 12 * c, 0, 0))
    u = lambda a, b: a + (b - a) * e
    p.pied["L"] = (u(0.078, 0.085), u(0.0, -0.265), u(0.055, 0.095) + h * 0.9, u(0, -58))
    p.pied["R"] = (-u(0.078, 0.085), u(0.02, -0.253), u(0.055, 0.095) + h * 0.9, u(0, -58))
    for k in "LR":
        bras(p, k, (u(0.75, 0.42), u(0.1, -0.85), u(-0.4, -0.45) + h * 4), (u(0.5, 0.02), u(-0.2, -1), u(-0.2, -0.12) + h * 5))
    queue(p, 2 + 12 * e - 20 * c, 0, 0, 0, 10 * c + e)
    oreilles(p, -26 * e + 20 * c, 0)
    return p


def glisse_fin(t, T):
    """il se relève d'un coup de reins et tape ses fesses pour en chasser l'herbe"""
    p = Pose()
    e = K(t, (0, 1), (0.10, 1.05), (0.34, 0), (T, 0))
    c = K(t, (0.22, 0), (0.34, 1), (0.50, 0), (T, 0))
    f = K(t, (0.45, 0), (0.60, 1), (T - 0.18, 1), (T, 0))
    r = sin((t - 0.55) * 26) * f
    p.hips = (0, 0.05 * e - 0.02 * f, -0.200 * e - 0.05 * c - 0.013)
    p.r["hips"] = E(-16 * e + 16 * c + 6 * f, 0, 14 * f)
    tronc(p, 14 * e + 12 * c + 4 * f, 0, 26 * f, (4 * e - 8 * c, 0, 26 * f))
    u = lambda a, b: a + (b - a) * max(0, min(1, e))
    p.pied["L"] = (u(0.078, 0.085), u(-0.004, -0.265), u(0.055, 0.095), u(0, -58))
    p.pied["R"] = (-u(0.078, 0.085), u(0.022, -0.253), u(0.055, 0.095), u(0, -58))
    bras(p, "L", (0.5 + 0.3 * f, -0.4 * e + 0.05, -1 + 0.3 * e), (0.2 + 0.3 * f, -0.4 - 0.4 * e, -1 + 0.6 * e))
    bras(p, "R", (0.55 + 0.15 * r, -0.4 * e + 0.55 * f, -1), (0.0 + 0.25 * r, -0.4 - 0.4 * e + 1.0 * f, -1 + 0.6 * e))
    queue(p, 2 + 12 * e + 26 * f, 0, t * 20, 10 * f)
    oreilles(p, -20 * e, 4 * f)
    return p


def ebroue(t, T):
    """trempé : il se ramasse et se secoue du museau à la queue"""
    p = Pose()
    e = K(t, (0, 0), (0.18, 1), (T - 0.28, 1), (T, 0))
    w = 2 * pi * t * 7.0
    g = e * K(t, (0.12, 0), (0.24, 1), (T - 0.42, 1), (T - 0.24, 0))
    p.hips = (0.012 * sin(w) * g, 0.03 * e, -0.013 - 0.052 * e)
    p.r["hips"] = E(16 * e, 10 * sin(w - 1.0) * g, 0)
    tronc(p, 14 * e, 17 * sin(w - 0.6) * g, 12 * sin(w - 0.6) * g, (8 * e, 26 * sin(w) * g, 16 * sin(w) * g))
    pieds(p, (0.028 * e, -0.02, 0), (-0.028 * e, 0.02, 0))
    for c, k in (("L", 1), ("R", -1)):
        q = sin(w - 1.2) * g
        bras(p, c, (0.55 + 0.35 * e, -0.1, -1 + 0.35 * e + 0.25 * q * k), (0.45 + 0.4 * e, -0.3, -0.8 + 0.3 * q * k))
    queue(p, 2 + 22 * e, 0, w - 1.8, 22 * g)
    oreilles(p, 14 * e + 34 * sin(w * 1.0 + 0.8) * g, 22 * sin(w) * g)
    return p


def assis(t, T):
    """assis sur un banc ou dans un fauteuil : les jambes allongées sur l'assise, le bout des pieds qui bat la mesure ; le sol de la pose est l'assise"""
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w * 2)
    assise(p, b, 0.080, -0.270, 0.006)
    p.r["hips"] = E(-5, 1.5 * sin(w), 0)
    for c, k in (("L", 1), ("R", -1)):
        q = max(0.0, sin(w * 2 + (0 if k > 0 else pi)))
        x, y, z, a = p.pied[c]
        p.pied[c] = (x, y, z + 0.030 * q, a - 12 * q)
    tronc(p, 5 + 1.5 * b, -2 * sin(w), 0, (-4 - 2 * b, 4 * sin(w), 9 * sin(w)))
    for c in "LR":
        bras(p, c, (0.62, -0.05, -1), (0.12, -0.30, -1))
    queue(p, 30, 0, w * 2, 9, -4)
    oreilles(p, 3 * b, 3 * sin(w))
    return p


def farandole(t, T):
    """un pas sauté, puis l'autre, les bras ouverts pour donner la patte aux voisins"""
    p = Pose()
    w = 2 * pi * t / T
    a, b = max(0, sin(w)), max(0, -sin(w))
    h = abs(sin(w))
    s = sin(w)
    p.hips = (0.022 * s, 0, -0.020 + 0.055 * h)
    p.r["hips"] = E(4, 5 * s, 9 * s)
    tronc(p, 2, -7 * s, -8 * s, (-6 - 4 * h, 10 * s, -9 * s))
    pieds(p, (0.0, -0.085 * a, 0.17 * a + 0.03 * h), (0.0, -0.085 * b, 0.17 * b + 0.03 * h), 34 * a, 34 * b)
    for c, k in (("L", 1), ("R", -1)):
        bras(p, c, (0.95, 0.0, 0.02 + 0.16 * h + 0.10 * s * k), (0.92, -0.18, 0.34 + 0.22 * h))
    queue(p, 14 + 12 * h, 0, w, 20)
    oreilles(p, 16 * cos(2 * w), 5 * s)
    return p


def applaudit(t, T):
    """il bat des pattes en sautillant sur place"""
    p = Pose()
    w = 2 * pi * t / T
    f = 0.5 + 0.5 * cos(w * 2)
    h = max(0, sin(w * 2 - 0.6))
    p.hips = (0, 0, -0.022 + 0.020 * h)
    p.r["hips"] = E(2, 3 * sin(w), 0)
    tronc(p, 2, -4 * sin(w), 0, (-8, 7 * sin(w), 6 * sin(w)))
    pieds(p, (0.01, 0, 0.012 * h), (-0.01, 0, 0.012 * h), 10 * h, 10 * h)
    for c in "LR":
        bras(p, c, (0.50 + 0.22 * f, -0.75, -0.12), (-0.42 + 0.85 * f, -0.62, 0.62))
    queue(p, 14, 0, w * 2, 18)
    oreilles(p, 8 * cos(2 * w), 5)
    return p


def lache(t, T):
    """il tient un lampion contre lui, le regarde, puis l'offre au ciel et le suit des yeux"""
    p = Pose()
    e = K(t, (0, 0), (0.35, 0.25), (1.0, 0.3), (1.5, 1), (T, 1))
    b = sin(2 * pi * t / 3.0)
    g = K(t, (1.45, 0), (1.70, 1), (2.6, 1), (T, 0.75))
    p.hips = (0, 0.004, -0.030 + 0.034 * e + 0.003 * b)
    p.r["hips"] = E(4 - 8 * e, 0, 0)
    tronc(p, 7 - 15 * e, 2 * b, 0, (13 - 40 * e, 4 * b, 0))
    pieds(p, (0.008, -0.012, 0), (-0.008, 0.014, 0), 12 * g, 12 * g)
    for c in "LR":
        bras(p, c, (0.44 + 0.30 * g, -0.85 + 0.55 * e, -0.45 + 1.65 * e), (-0.24 + 0.62 * g, -0.80 + 0.5 * e, 0.25 + 1.0 * e))
    queue(p, 4 + 14 * e, 0, t * 4, 8 + 5 * g)
    oreilles(p, -6 + 12 * e + 3 * b, 4)
    return p


def lit(t, T):
    """une lettre tenue à deux pattes, les yeux qui suivent les lignes"""
    p = repos(t, T)
    w = 2 * pi * t / T
    tronc(p, 5, 0, 3 * sin(w), (15 + 2 * sin(w * 2), 0, 9 * sin(w * 2)))
    for c in "LR":
        bras(p, c, (0.46, -0.62, -0.55), (-0.28, -0.88, 0.42))
    queue(p, 6, 0, w * 2, 10)
    oreilles(p, 5 + 4 * sin(w * 3), 3)
    return p


def essouffle(t, T):
    """les pattes sur les genoux, il reprend son souffle"""
    p = Pose()
    w = 2 * pi * t / T
    b = sin(w * 2)
    p.hips = (0, 0.05, -0.045 + 0.006 * b)
    p.r["hips"] = E(22, 0, 0)
    tronc(p, 26 - 5 * b, 0, 0, (-14 + 5 * b, 0, 0))
    pieds(p, (0.025, -0.01, 0), (-0.025, 0.02, 0))
    for c in "LR":
        bras(p, c, (0.55, -0.55, -0.9), (-0.12, -0.25, -1))
    queue(p, -12, 0, w, 5, 4)
    oreilles(p, -14 + 5 * b, -5)
    return p


ANIMS = [
    ("repos", repos, 3.2, 1),
    ("curieux", curieux, 4.0, 0),
    ("marche", marche, 0.72, 1),
    ("course", course, 0.46, 1),
    ("saut", saut, 0.4, 0),
    ("chute", chute, 0.8, 1),
    ("reception", reception, 0.28, 0),
    ("plane", plane, 1.6, 1),
    ("attaque1", attaque(1, 1, 0.24), 0.46, 0),
    ("attaque2", attaque(-1, 1, 0.24), 0.46, 0),
    ("attaque3", attaque(1, 2, 0.42, 0.13), 0.70, 0),
    ("esquive", esquive, 0.42, 0),
    ("lancer", lancer, 0.24, 0),
    ("tracte", tracte, 0.6, 1),
    ("pilonne", pilonne, 0.32, 0),
    ("ecrase", ecrase, 0.42, 0),
    ("touche", touche, 0.5, 0),
    ("parler", parler, 2.4, 1),
    ("saluer", saluer, 1.8, 0),
    ("joie", joie, 2.2, 0),
    ("charge", charge, 0.8, 1),
    ("souffle", souffle, 0.52, 0),
    ("bouclier", bouclier, 1.2, 1),
    ("pare", pare, 0.3, 0),
    ("pique", pique, 0.5, 1),
    ("groove", groove, 2.0, 1),
    ("cosaque", cosaque, 0.9, 1),
    ("toupie", toupie, 0.8, 1),
    ("sieste", sieste, 3.2, 1),
    ("caresse", caresse, 0.95, 1),
    ("salto", salto, 1.6, 0),
    ("reverence", reverence, 2.2, 0),
    ("glisse", glisse, 0.9, 1),
    ("glisse_haut", glisse_haut, 0.7, 1),
    ("glisse_depart", glisse_depart, 0.42, 0),
    ("glisse_fin", glisse_fin, 1.15, 0),
    ("ebroue", ebroue, 1.35, 0),
    ("assis", assis, 2.4, 1),
    ("farandole", farandole, 0.76, 1),
    ("applaudit", applaudit, 0.76, 1),
    ("lache", lache, 3.4, 0),
    ("lit", lit, 3.2, 1),
    ("essouffle", essouffle, 1.4, 1),
]


def cuire(r, ips=30, anims=ANIMS):
    rest = {b.name: b.matrix_local.copy() for b in r.data.bones}
    r.animation_data_create()
    bpy.context.scene.render.fps = ips
    for b in r.pose.bones:
        b.rotation_mode = "QUATERNION"
    for nom, f, T, boucle in anims:
        a = bpy.data.actions.new(nom)
        a.use_fake_user = True
        r.animation_data.action = a
        n = max(2, round(T * ips))
        prec = {}
        for i in range(n + 1):
            B = calculer(f(T * i / n if not (boucle and i == n) else 0, T), rest)
            for b in r.pose.bones:
                q = B[b.name].to_quaternion()
                if b.name in prec and prec[b.name].dot(q) < 0:
                    q.negate()
                prec[b.name] = q.copy()
                b.rotation_quaternion = q
                b.keyframe_insert("rotation_quaternion", frame=i)
                if b.name == "hips":
                    b.location = B[b.name].to_translation()
                    b.keyframe_insert("location", frame=i)
