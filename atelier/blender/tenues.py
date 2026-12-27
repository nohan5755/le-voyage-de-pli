"""Les tenues de Pli : un chapeau sur la tête, un gilet sur le torse. Chaque pièce se nomme T_<tenue>_<partie>."""

import numpy as np
from sdf import *
from renard_corps import g, FO, S

R = rot(-10, 7, 0)
C0 = V(0.008, 0.0, 0.985)
loc = lambda p: (p - C0) @ R  # repère du chapeau, posé un peu de travers entre les oreilles
ax = lambda f: lambda p: f(loc(p))


def piece(nom, f, lo, hi, pas, tris, cols, champs=None, os="head"):
    P, F = mailler(f, lo, hi, pas)
    o = objet("T_" + nom, P, F, "k:" + ",".join(cols), tris, f)
    P = sommets(o)
    c = np.zeros((len(P), 4))
    c[:, 3] = 1
    if champs:
        for i, d in enumerate(champs(P)):
            c[:, i] = champ(d, 0.012)
    couleurs(o, c)
    poids(o, {os: np.ones(len(P))} if isinstance(os, str) else os(P))
    L.append(o)


L = []
LO, HI = (-0.27, -0.27, 0.84), (0.27, 0.27, 1.32)
torse = lambda p: smin(g["tronc"](p), g["cou"](p), 0.05)


def gilet(nom, cols, bas=0.315, ouvert=0.018, laine=False, motif=None):
    """coque du torse, ouverte devant en V, bordée"""

    def dedans(p):
        x, y, z = p[..., 0], p[..., 1], p[..., 2]
        o = np.where(y < 0, ouvert + 0.55 * np.clip(z - 0.46, 0, 1) + 0.22 * np.clip(0.36 - z, 0, 1) - np.abs(x), -9)
        return smax(np.maximum(bas - z, z - 0.555), o, 0.012)

    f = lambda p: smax(torse(p) - 0.0105, dedans(p), 0.008)
    piece(
        nom + "_gilet",
        f,
        (-0.17, -0.16, 0.28),
        (0.17, 0.16, 0.58),
        0.0062,
        3600,
        cols,
        lambda P: (0.011 + dedans(P),) + ((motif(P),) if motif else ()),
        lambda P: poids_formes(P, FO["tronc"]),
    )
    if laine:
        piece(
            nom + "_laine",
            lambda p: tore((0, 0.005, 0.548), 0.104, 0.030, rot(8, 0, 0), 1.05)(p)
            + 0.006 * np.sin(p[..., 0] * 90) * np.sin(p[..., 1] * 90) * np.sin(p[..., 2] * 90),
            (-0.16, -0.16, 0.49),
            (0.16, 0.17, 0.61),
            0.0068,
            2200,
            (laine,),
            None,
            "chest",
        )


def fabriquer():
    # --- jardinier : canotier de paille, ruban, une fleur
    calotte = cyl((0, 0, 0.035), 0.048, 0.108, 0.098, 0.022)
    bord = ellip((0, 0, -0.012), (0.205, 0.195, 0.012))
    paille = ax(lambda q: smin(calotte(q), bord(q), 0.02))
    ruban = ax(cyl((0, 0, 0.012), 0.016, 0.1125, 0.111, 0.006))
    piece(
        "jardin_chapeau",
        lambda p: np.minimum(paille(p), ruban(p)),
        LO,
        HI,
        0.0068,
        5200,
        ("f7d27a", "e8564d", "d9a94c"),
        lambda P: (0.002 - ruban(P), np.sin(np.linalg.norm(loc(P)[:, :2], axis=1) * 150) * 0.02 - 0.012),
    )
    fl = [
        ax(ellip(V(0.062 + 0.026 * np.cos(a), -0.104, 0.030 + 0.026 * np.sin(a)), (0.017, 0.012, 0.017)))
        for a in np.arange(5) * 2 * np.pi / 5
    ]
    co = ax(ellip((0.062, -0.112, 0.030), (0.013, 0.012, 0.013)))
    piece(
        "jardin_fleur",
        lambda p: np.minimum(np.min([f(p) for f in fl], 0), co(p)),
        (-0.02, -0.2, 0.92),
        (0.17, -0.03, 1.12),
        0.0042,
        1400,
        ("ffffff", "ffc53d"),
        lambda P: (0.002 - co(P),),
    )
    gilet("jardin", ("6fae4a", "4d8a38"))
    # --- champignon : un vrai chapeau de Bondinet
    dome = lambda q: smax(
        ellip((0, 0, -0.02), (0.185, 0.18, 0.150))(q), -0.012 - q[..., 2] + 0.10 * (q[..., 0] ** 2 + q[..., 1] ** 2), 0.022
    )
    pois = [(0, -0.35), (1.2, -0.75), (2.35, -0.42), (3.5, -0.8), (4.4, -0.35), (5.4, -0.78), (0, 0)]
    pp = [
        (
            V(
                np.sin(a) * 0.185 * np.sin(1.35 * min(1, abs(h) + 0.05) * 1.0),
                -np.cos(a) * 0.18 * np.sin(1.35 * min(1, abs(h) + 0.05)),
                0.15 * np.cos(1.35 * min(1, abs(h) + 0.05)) - 0.02,
            )
            if h
            else V(0, 0, 0.13)
        )
        for a, h in pois
    ]
    piece(
        "champi_chapeau",
        ax(dome),
        LO,
        HI,
        0.0068,
        5200,
        ("e8443e", "fff3df", "ffdfc0"),
        lambda P: (
            0.036 - np.min([np.linalg.norm(loc(P) - c, axis=1) for c in pp], 0),
            np.minimum(0.004 - loc(P)[:, 2], 0.166 - np.hypot(*loc(P)[:, :2].T)),
        ),
    )
    gilet("champi", ("f3e2c4", "e8443e"))

    # --- citrouille : côtes rondes, queue verte et sa vrille
    def cit(q):
        a = np.arctan2(q[..., 1], q[..., 0])
        k = 1 - 0.085 * (1 - np.abs(np.sin(a * 4)) ** 0.5)
        return smax((np.linalg.norm(q / V(0.165, 0.16, 0.128), axis=-1) / k - 1) * 0.125, -0.035 - q[..., 2], 0.02)

    tige = cone((0, 0, 0.10), (0.022, 0.012, 0.182), 0.026, 0.017)
    vr = (
        lambda q: np.min(
            [
                np.linalg.norm(
                    q - V(0.03 + 0.085 * t + 0.0, 0.02 + 0.022 * np.sin(t * 13), 0.12 + 0.05 * t + 0.022 * np.cos(t * 13)),
                    axis=-1,
                )
                for t in np.linspace(0, 1, 26)
            ],
            0,
        )
        - 0.0075
    )
    piece(
        "citrouille_chapeau",
        ax(lambda q: smin(cit(q), tige(q), 0.012)),
        LO,
        HI,
        0.0068,
        5600,
        ("ff9330", "4f8f3a", "e0701c"),
        lambda P: (0.012 - tige(loc(P)), 0.016 - 0.09 * np.abs(np.sin(np.arctan2(loc(P)[:, 1], loc(P)[:, 0]) * 4))),
    )
    piece("citrouille_vrille", ax(vr), (-0.02, -0.1, 1.02), (0.2, 0.15, 1.26), 0.0045, 900, ("6fae4a",))
    gilet("citrouille", ("6b3f7c", "ff9330"))
    # --- pilote : casque de cuir, lunettes relevées sur le front, col de laine
    tt = g["tete"]
    cap = lambda p: smax(
        tt(p) - 0.012,
        np.maximum(0.868 + 0.42 * np.clip(p[..., 1] + 0.02, -0.3, 0.12) * -1 - p[..., 2], (np.abs(p[..., 0]) - 0.205)),
        0.012,
    )
    cou = lambda p: 0.007 - np.abs(np.abs(p[..., 0]) - 0.052)
    piece(
        "pilote_casque",
        cap,
        (-0.25, -0.24, 0.78),
        (0.25, 0.24, 1.03),
        0.0068,
        5200,
        ("8a4f2c", "5f331d"),
        lambda P: (np.maximum(cou(P), 0.012 - (P[:, 2] - (0.868 - 0.42 * np.clip(P[:, 1] + 0.02, -0.3, 0.12)))),),
    )
    lu = [(s * 0.074, -0.158, 0.955) for s in S]
    RR = rot(-38, 0, 0)
    mont = lambda p: np.minimum(
        np.min([tore(c, 0.052, 0.015, RR @ rot(90, 0, 0), 1.2)(p) for c in lu], 0),
        cone((-0.02, -0.176, 0.955), (0.02, -0.176, 0.955), 0.012, 0.012)(p),
    )
    ver = lambda p: np.min([ellip((0, 0, 0), (0.05, 0.014, 0.05))((p - V(*c)) @ RR) for c in lu], 0)
    piece(
        "pilote_lunettes",
        lambda p: np.minimum(mont(p), ver(p)),
        (-0.17, -0.26, 0.87),
        (0.17, -0.08, 1.05),
        0.0052,
        2600,
        ("ffc53d", "8fe3ff"),
        lambda P: (mont(P) - ver(P),),
    )
    gilet("pilote", ("8a4f2c", "fff0da"), laine="fff0da")
    # --- bonnet de nuit : bleu, étoilé, un pompon qui retombe
    bon = lambda q: np.minimum(
        smin(
            smax(cone((0, 0, -0.01), (0.03, 0.03, 0.16), 0.122, 0.075)(q), -0.03 - q[..., 2], 0.02),
            cone((0.03, 0.03, 0.16), (0.135, 0.07, 0.20), 0.07, 0.040)(q),
            0.05,
        ),
        cone((0.135, 0.07, 0.20), (0.205, 0.09, 0.115), 0.040, 0.024)(q),
    )
    rev = tore((0, 0, -0.022), 0.112, 0.030, None, 0.95)
    pom = ellip((0.222, 0.095, 0.075), (0.040, 0.040, 0.040))
    et = np.array(
        [
            (0, -0.10, 0.09),
            (0.085, -0.055, 0.11),
            (-0.085, -0.05, 0.09),
            (0.06, -0.03, 0.215),
            (0.12, 0.03, 0.235),
            (-0.03, 0.10, 0.12),
            (0.17, 0.045, 0.165),
            (0.09, 0.10, 0.13),
        ]
    )
    piece(
        "nuit_bonnet",
        ax(lambda q: np.minimum(smin(bon(q), rev(q), 0.008), pom(q))),
        LO,
        (0.32, 0.27, 1.34),
        0.0068,
        5800,
        ("2f4aa0", "fff3d6", "ffd34d"),
        lambda P: (
            0.004 - np.minimum(rev(loc(P)), pom(loc(P))),
            0.019 - np.min([np.linalg.norm(loc(P) - c, axis=1) for c in et], 0),
        ),
    )
    gilet("nuit", ("2f4aa0", "ffd34d"))

    # --- couronne des songes
    def cour(q):
        a = np.arctan2(q[..., 0], -q[..., 1])
        r = np.hypot(q[..., 0], q[..., 1])
        h = 0.045 + 0.055 * np.abs(((a * 7 / (2 * np.pi) + 0.5) % 1) * 2 - 1) ** 1.2
        return smax(
            np.abs(r - 0.112 - 0.10 * np.clip(q[..., 2], 0, 0.2)) - 0.011, np.maximum(-0.035 - q[..., 2], q[..., 2] - h), 0.008
        )

    bo = (
        lambda q: np.min(
            [
                np.linalg.norm(q - V(np.sin(a) * 0.124, -np.cos(a) * 0.124, 0.108), axis=-1)
                for a in np.arange(7) * 2 * np.pi / 7 + np.pi / 7
            ],
            0,
        )
        - 0.016
    )
    ge = (
        lambda q: np.min(
            [
                np.linalg.norm((q - V(np.sin(a) * 0.122, -np.cos(a) * 0.122, 0.004)) / V(1, 1, 1.25), axis=-1)
                for a in np.arange(7) * 2 * np.pi / 7
            ],
            0,
        )
        - 0.017
    )
    piece(
        "roi_couronne",
        ax(lambda q: np.minimum(np.minimum(cour(q), bo(q)), ge(q))),
        LO,
        HI,
        0.0058,
        6500,
        ("ffc53d", "e8443e", "fff0c0"),
        lambda P: (0.004 - ge(loc(P)), 0.003 - bo(loc(P))),
    )
    gilet("roi", ("c2304a", "ffc53d"), laine="fff6ea")

    # --- l'hiver : un bonnet tricoté à gros pompon, une écharpe qui vole
    def tric(q):
        a = np.arctan2(q[..., 1], q[..., 0])
        k = 1 + 0.030 * np.cos(a * 22)
        return smax((np.linalg.norm((q - V(0, 0, 0.0)) / V(0.128, 0.124, 0.150), axis=-1) / k - 1) * 0.122, -0.03 - q[..., 2], 0.018)

    revers = lambda q: tore((0, 0, -0.018), 0.113, 0.030, None, 1.15)(q) + 0.0035 * np.cos(np.arctan2(q[..., 1], q[..., 0]) * 30)
    ponpon = lambda q: ellip((0, 0, 0.188), (0.058, 0.058, 0.056))(q) + 0.005 * np.sin(q[..., 0] * 130) * np.sin(q[..., 1] * 130) * np.sin(q[..., 2] * 130)
    piece(
        "hiver_bonnet",
        ax(lambda q: np.minimum(smin(tric(q), revers(q), 0.006), ponpon(q))),
        LO,
        (0.27, 0.27, 1.36),
        0.0064,
        6500,
        ("e2503f", "fff3df", "23a9bd"),
        lambda P: (
            0.004 - np.minimum(revers(loc(P)), ponpon(loc(P))),
            0.017 - np.abs(loc(P)[:, 2] - 0.066 - 0.013 * np.abs(((np.arctan2(loc(P)[:, 1], loc(P)[:, 0]) * 8 / np.pi) % 2) - 1)),
        ),
    )
    ech = lambda p: np.minimum(
        tore((0, 0.002, 0.553), 0.104, 0.036, rot(9, 0, 0), 1.0)(p),
        smin(cone((0.060, -0.135, 0.535), (0.088, -0.165, 0.40), 0.034, 0.036)(p), ellip((0.058, -0.130, 0.548), (0.040, 0.032, 0.036))(p), 0.02),
    )
    piece(
        "hiver_echarpe",
        ech,
        (-0.17, -0.24, 0.34),
        (0.17, 0.18, 0.62),
        0.0062,
        3600,
        ("23a9bd", "fff3df"),
        lambda P: (0.016 - np.abs(((np.where(P[:, 2] < 0.50, P[:, 2] * 1.0, np.arctan2(P[:, 0], -P[:, 1]) * 0.105) / 0.085) % 1) - 0.5) * 0.085,),
        "chest",
    )
    gilet("hiver", ("e2503f", "fff3df"))
    return L
