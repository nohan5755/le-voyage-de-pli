"""Langues inventées : lit textes/dialogues.txt, chante chaque réplique syllabe par syllabe, écrit jeu/voix/*.ogg
et jeu/voix/dialogues.json (texte, jeu d'acteur, minutage du texte, ouverture de la bouche, accents).
Synthèse additive : harmoniques de la voix filtrées par des formants mobiles, plus un souffle façonné. Rien d'enregistré.
usage : voix.py <dossier jeu> [Nom,…]"""

import numpy as np, re, json, sys, os, subprocess, zlib
from multiprocessing import Pool
from scipy.signal import stft, istft
from scipy.ndimage import gaussian_filter1d as G
import imageio_ffmpeg

R = 24000
H = 120
FR = R / H  # une image d'analyse toutes les 5 ms
JEU = sys.argv[1]
ICI = os.path.dirname(os.path.abspath(__file__))
# voyelles : quatre formants (Hz) pour un conduit moyen, ouverture de la bouche
V = dict(
    a=(760, 1300, 2550, 3500, 1.0),
    e=(420, 2050, 2650, 3600, 0.45),
    E=(590, 1780, 2550, 3500, 0.7),
    i=(290, 2250, 3000, 3700, 0.25),
    o=(450, 860, 2450, 3300, 0.6),
    O=(610, 1020, 2450, 3300, 0.8),
    u=(310, 760, 2300, 3300, 0.22),
    y=(280, 1800, 2150, 3300, 0.2),
    x=(430, 1450, 2350, 3400, 0.45),
    A=(660, 980, 2500, 3400, 0.75),
    I=(560, 1650, 2550, 3400, 0.6),
    N=(470, 780, 2500, 3300, 0.45),
)
NAS = "AIN"
# consonnes : durée, voix, formants visés, souffle (centre, largeur, force), occlusion, roulement
K = dict(
    m=(0.075, 0.42, (260, 1000, 2200, 3200), None, 0, 0),
    n=(0.065, 0.42, (260, 1650, 2500, 3300), None, 0, 0),
    l=(0.055, 0.55, (350, 1250, 2700, 3400), None, 0, 0),
    w=(0.06, 0.6, (310, 680, 2300, 3300), None, 0, 0),
    j=(0.06, 0.6, (280, 2250, 3000, 3600), None, 0, 0),
    r=(0.09, 0.55, (430, 1350, 2100, 3200), None, 0, 27),
    R=(0.09, 0.45, (520, 1150, 2300, 3200), (1300, 900, 0.35), 0, 34),
    b=(0.075, 0.20, (230, 850, 2200, 3300), (500, 500, 0.25), 1, 0),
    d=(0.07, 0.20, (260, 1750, 2600, 3400), (3200, 1800, 0.3), 1, 0),
    g=(0.075, 0.20, (260, 1900, 2300, 3300), (1900, 900, 0.35), 1, 0),
    p=(0.085, 0, (300, 900, 2300, 3300), (900, 900, 0.55), 1, 0),
    t=(0.085, 0, (330, 1750, 2600, 3500), (4200, 2200, 0.4), 1, 0),
    k=(0.09, 0, (330, 1800, 2350, 3300), (2000, 900, 0.7), 1, 0),
    s=(0.10, 0, (330, 1700, 2600, 3500), (6800, 2600, 0.2), 0, 0),
    S=(0.10, 0, (330, 1700, 2400, 3400), (3300, 1500, 0.26), 0, 0),
    f=(0.085, 0, (330, 1100, 2300, 3300), (5200, 5000, 0.12), 0, 0),
    h=(0.07, 0.05, None, (1500, 2600, 0.42), 0, 0),
    z=(0.075, 0.38, (280, 1700, 2600, 3500), (6300, 2600, 0.12), 0, 0),
    J=(0.08, 0.4, (280, 1700, 2400, 3400), (3000, 1500, 0.26), 0, 0),
    v=(0.065, 0.42, (280, 1100, 2300, 3300), (4500, 4000, 0.12), 0, 0),
)
# chaque habitant : hauteur, étendue (demi-tons), débit, taille du conduit, souffle, rugosité, tremblement (Hz, demi-tons), pente, nasal, legato ; ses consonnes, ses voyelles
P = dict(
    Pli=dict(
        f0=285,
        et=1.15,
        deb=6.2,
        tl=1.20,
        so=0.10,
        ru=0.05,
        tr=(5, 0.10),
        pe=0.9,
        na=0,
        C=dict(p="p", t="t", k="k", b="p", d="l", g="k", m="m", n="n", l="l", r="l", f="f", s="S", z="j", j="j", v="l"),
        Vo={},
    ),
    Cachet=dict(
        f0=182,
        et=0.95,
        deb=4.7,
        tl=1.06,
        so=0.16,
        ru=0.12,
        tr=(5.6, 0.55),
        pe=1.15,
        na=0,
        C=dict(p="b", t="l", k="g", b="b", d="l", g="m", m="m", n="m", l="l", r="l", f="v", s="J", z="J", j="w", v="v"),
        Vo=dict(i="e", a="O"),
    ),
    Bernique=dict(
        f0=132,
        et=1.55,
        deb=5.6,
        tl=0.98,
        so=0.05,
        ru=0.12,
        tr=(6.5, 0.2),
        pe=0.75,
        na=0.5,
        C=dict(p="p", t="t", k="k", b="b", d="t", g="g", m="b", n="n", l="r", r="r", f="p", s="k", z="g", j="r", v="b"),
        Vo=dict(e="E", x="o", y="u"),
    ),
    Zephyrine=dict(
        f0=236,
        et=1.3,
        deb=5.9,
        tl=1.07,
        so=0.07,
        ru=0.10,
        tr=(9.5, 0.35),
        pe=0.8,
        na=0.25,
        C=dict(p="b", t="z", k="k", b="b", d="z", g="g", m="m", n="n", l="l", r="R", f="f", s="z", z="z", j="J", v="v"),
        Vo=dict(a="E", o="E", u="x"),
    ),
    Toufik=dict(
        f0=128,
        et=0.75,
        deb=4.4,
        tl=0.98,
        so=0.20,
        ru=0.06,
        tr=(3.2, 0.15),
        pe=1.25,
        na=0.1,
        C=dict(p="b", t="S", k="g", b="w", d="l", g="w", m="m", n="n", l="l", r="w", f="f", s="S", z="J", j="j", v="w"),
        Vo=dict(i="y", e="x"),
    ),
    Lichen=dict(
        f0=88,
        et=0.85,
        deb=4.9,
        tl=0.87,
        so=0.12,
        ru=0.45,
        tr=(4.4, 0.2),
        pe=1.0,
        na=0,
        C=dict(p="g", t="d", k="g", b="b", d="d", g="g", m="m", n="m", l="R", r="R", f="h", s="h", z="R", j="g", v="b"),
        Vo=dict(i="e", e="E", y="u"),
    ),
    Puce=dict(
        f0=405,
        et=1.5,
        deb=7.6,
        tl=1.38,
        so=0.12,
        ru=0.03,
        tr=(7, 0.12),
        pe=0.95,
        na=0,
        C=dict(p="p", t="t", k="t", b="p", d="t", g="k", m="m", n="n", l="j", r="l", f="f", s="s", z="s", j="j", v="f"),
        Vo=dict(o="i", u="y", O="a"),
    ),
    Oscar=dict(
        f0=148,
        et=1.05,
        deb=4.8,
        tl=0.93,
        so=0.14,
        ru=0.04,
        tr=(5.2, 0.4),
        pe=1.6,
        na=0,
        C=dict(p="b", t="d", k="h", b="b", d="d", g="g", m="m", n="n", l="l", r="w", f="h", s="h", z="w", j="w", v="w"),
        Vo=dict(i="u", e="o", a="O", E="o", y="u"),
    ),
    Aurore=dict(
        f0=208,
        et=1.0,
        deb=4.9,
        tl=1.08,
        so=0.22,
        ru=0.02,
        tr=(5.0, 0.3),
        pe=1.2,
        na=0,
        C=dict(p="f", t="l", k="S", b="v", d="l", g="j", m="m", n="n", l="l", r="l", f="f", s="S", z="J", j="j", v="v"),
        Vo=dict(o="a", u="o", x="e"),
    ),
    Girolle=dict(
        f0=218,
        et=1.35,
        deb=5.8,
        tl=1.12,
        so=0.13,
        ru=0.14,
        tr=(7.2, 0.3),
        pe=0.9,
        na=0.1,
        C=dict(p="p", t="k", k="k", b="b", d="g", g="g", m="m", n="n", l="r", r="r", f="f", s="S", z="J", j="j", v="b"),
        Vo=dict(a="O", y="i"),
    ),
    Tricotin=dict(
        f0=112,
        et=0.9,
        deb=5.0,
        tl=0.92,
        so=0.10,
        ru=0.22,
        tr=(8.5, 0.65),
        pe=1.05,
        na=0.35,
        C=dict(p="b", t="b", k="m", b="b", d="m", g="b", m="m", n="m", l="l", r="l", f="v", s="z", z="z", j="j", v="v"),
        Vo=dict(a="E", o="E", e="E"),
    ),
    Ficelle=dict(
        f0=372,
        et=1.7,
        deb=8.0,
        tl=1.32,
        so=0.15,
        ru=0.04,
        tr=(8, 0.15),
        pe=0.7,
        na=0,
        C=dict(p="p", t="t", k="t", b="p", d="d", g="k", m="m", n="n", l="l", r="j", f="f", s="s", z="z", j="j", v="f"),
        Vo=dict(o="a", u="i", x="e"),
    ),
    Seraphin=dict(
        f0=158,
        et=1.35,
        deb=4.6,
        tl=0.99,
        so=0.08,
        ru=0.18,
        tr=(5.0, 0.45),
        pe=1.35,
        na=0.45,
        C=dict(p="p", t="t", k="R", b="b", d="d", g="R", m="m", n="n", l="l", r="R", f="f", s="s", z="z", j="R", v="v"),
        Vo=dict(e="E", i="y", u="o"),
    ),
    Marron=dict(
        f0=98,
        et=0.8,
        deb=4.5,
        tl=0.90,
        so=0.18,
        ru=0.30,
        tr=(4.2, 0.15),
        pe=1.1,
        na=0.2,
        C=dict(p="b", t="d", k="g", b="b", d="d", g="g", m="m", n="m", l="w", r="w", f="h", s="h", z="w", j="w", v="b"),
        Vo=dict(i="x", e="o", y="u"),
    ),
    Edredon=dict(
        f0=54,
        et=0.6,
        deb=3.1,
        tl=0.66,
        so=0.30,
        ru=0.20,
        tr=(2.4, 0.35),
        pe=1.9,
        na=0.1,
        C=dict(p="b", t="w", k="g", b="b", d="w", g="g", m="m", n="m", l="w", r="w", f="h", s="h", z="w", j="w", v="w"),
        Vo=dict(i="u", e="o", E="O", y="u"),
    ),
    Flanelle=dict(
        f0=96,
        et=0.8,
        deb=3.2,
        tl=0.80,
        so=0.34,
        ru=0.03,
        tr=(2.8, 0.45),
        pe=1.8,
        na=0,
        C=dict(p="f", t="l", k="j", b="w", d="l", g="w", m="m", n="n", l="l", r="l", f="f", s="S", z="J", j="j", v="w"),
        Vo=dict(o="u", e="i", a="A"),
    ),
)
HUM = dict(
    joie=(2.0, 1.35, 1.08, 1.0),
    fier=(1.0, 1.2, 0.96, 1.05),
    effort=(1.5, 1.25, 1.08, 1.15),
    mal=(2.5, 1.4, 1.05, 1.0),
    triste=(-1.8, 0.65, 0.80, 0.8),
    peur=(3.2, 1.2, 1.10, 0.85),
    murmure=(-0.5, 0.6, 0.92, 0.55),
    dort=(-2.5, 0.45, 0.68, 0.7),
    normal=(0, 1.0, 1.0, 1.0),
)
PLANS = {"gros", "large", "deux", "epaule", "contre", "bas"}
JETON = re.compile(r"\{(\w+)\}")


def lire(ch):
    """texte balisé → texte nu, style de chaque lettre, cris placés"""
    nu = ""
    st = ""
    cris = []
    s = "0"
    i = 0
    brut = ""
    while i < len(ch):
        c = ch[i]
        m = JETON.match(ch, i)
        if m:
            cris.append((len(nu), m[1]))
            i = m.end()
            i += 1 if i < len(ch) and ch[i] == " " and (not nu or nu[-1] == " ") else 0
            continue
        q = {"*": "1", "~": "2", "_": "3"}.get(c)
        if q:
            s = "0" if s == q else (q if s == "0" or q in "2" else (s if q == "1" and s == "2" else "0"))
            i += 1
            continue
        nu += c
        st += s
        i += 1
    return nu, st, cris


def ligne(cle, n, l):
    m = re.match(r"(\w+|\*)\s*(?:\[([^\]]*)\])?\s*:\s*(.*)$", l)
    assert m, (cle, l)
    nom, j, t = m[1], (m[2] or "").split(), m[3]
    nu, st, cris = lire(t)
    o = dict(nom=nom, texte=nu.strip(), style=st[: len(nu.strip())])
    h = [x for x in j if x in HUM]
    o["humeur"] = h[0] if h else "normal"
    p = [x for x in j if x in PLANS]
    o["plan"] = p[0] if p else ""
    o["vers"] = next((x[5:] for x in j if x.startswith("vers:")), "")
    o["coupe"] = "coupe" in j
    o["gestes"] = [x for x in j if x not in HUM and x not in PLANS and x != "coupe" and not x.startswith("vers:")]
    o["_c"] = cris
    o["id"] = re.sub(r"\W", "_", cle) + "_%02d" % n
    if o["humeur"] == "dort":
        o["gestes"].append("dort")
    return o


def scenes():
    D = {}
    c = None
    n = 0
    for l in open(ICI + "/../textes/dialogues.txt", encoding="utf8"):
        l = l.rstrip("\n")
        if not l.strip() or l.startswith("//"):
            continue
        if l.startswith("# "):
            c = l[2:].strip()
            D[c] = []
            n = 0
            continue
        if l.startswith("? "):
            if not D[c] or "options" not in D[c][-1]:
                D[c].append(dict(options=[]))
            m = re.match(r"(?:\[([^\]]*)\]\s*)?(.*)$", l[2:])
            D[c][-1]["options"].append(dict(ligne=ligne(c, n, "Pli [%s] : %s" % (m[1] or "normal", m[2])), suite=[]))
            n += 1
            continue
        x = ligne(c, n, l.strip())
        n += 1
        if l[0] == "\t":
            D[c][-1]["options"][-1]["suite"].append(x)
        else:
            D[c].append(x)
    return D


# --- du français à la langue inventée : on garde le rythme et la mélodie, on change les sons
GV = [
    ("eau", "o"),
    ("oin", "wI"),
    ("ain", "I"),
    ("ein", "I"),
    ("ien", "jI"),
    ("oi", "wa"),
    ("ou", "u"),
    ("au", "o"),
    ("ai", "E"),
    ("ei", "E"),
    ("eu", "x"),
    ("œu", "x"),
    ("an", "A"),
    ("am", "A"),
    ("en", "A"),
    ("em", "A"),
    ("on", "N"),
    ("om", "N"),
    ("in", "I"),
    ("im", "I"),
    ("un", "I"),
    ("é", "e"),
    ("è", "E"),
    ("ê", "E"),
    ("ë", "E"),
    ("â", "a"),
    ("à", "a"),
    ("î", "i"),
    ("ï", "i"),
    ("ô", "o"),
    ("û", "y"),
    ("ù", "y"),
    ("a", "a"),
    ("e", "x"),
    ("i", "i"),
    ("o", "O"),
    ("u", "y"),
    ("y", "i"),
    ("œ", "x"),
]
GC = [
    ("ch", "s"),
    ("ph", "f"),
    ("gn", "n"),
    ("qu", "k"),
    ("gu", "g"),
    ("ss", "s"),
    ("ç", "s"),
    ("c", "k"),
    ("q", "k"),
    ("h", ""),
    ("x", "k"),
    ("w", "v"),
]
NOMS = {"pli": ["pl", "i"], "pouf": ["p", "u"], "hop": ["", "O"], "boum": ["b", "u"], "hé": ["", "e"]}


def syllabes(mot):
    m = mot.lower()
    s = []
    i = 0
    on = ""
    if m in NOMS:
        return [(NOMS[m][0], NOMS[m][1], 0, len(mot))]
    d = 0
    while i < len(m):
        for a, b in GV:
            if m.startswith(a, i) and not (
                a[-1] in "nm" and len(a) > 1 and i + len(a) < len(m) and m[i + len(a)] in "aeiouyéèêàânm"
            ):
                if a == "e" and i >= len(m) - 1 and s:
                    i += 1
                    break  # e muet
                if m[i:] in ("es", "ent") and s and len(m) > 4:
                    i = len(m)
                    break
                if a in ("i", "u") and i + 1 < len(m) and m[i + 1] in "eaéèoi" and on:
                    on += "j"
                    i += 1
                    break
                if len(b) == 2:
                    on += b[0]
                    b = b[1]
                s.append([on, b, d, i + len(a)])
                d = i + len(a)
                on = ""
                i += len(a)
                break
        else:
            for a, b in GC:
                if m.startswith(a, i):
                    on += b
                    i += len(a)
                    break
            else:
                if m[i].isalpha():
                    on += m[i]
                i += 1
    if s:
        s[-1][3] = len(mot)
    elif on:
        s = [[on[:1], "x", 0, len(mot)]]
    return [tuple(x) for x in s]


class Piste:
    """courbes image par image : hauteur, voix, formants, souffle"""

    def __init__(s, p, g):
        s.p = p
        s.g = g
        s.L = []
        s.t = 0.0

    def seg(s, d, f0a, f0b, av, F, fr=None, ah=0.0, nas=0.0, ro=0.0, ouv=0.0, env=None):
        n = max(1, int(round((s.t + d) * FR)) - int(round(s.t * FR)))
        s.t += d
        u = np.linspace(0, 1, n)
        e = np.ones(n) if env is None else env(u)
        z = np.zeros((n, 13))
        z[:, 0] = f0a + (f0b - f0a) * u
        z[:, 1] = av * e
        z[:, 2:6] = np.array(F[:4])
        z[:, 6] = ah * e
        if fr:
            z[:, 7], z[:, 8], z[:, 9] = fr[0], fr[1], fr[2] * e
        else:
            z[:, 7], z[:, 8] = 1500, 2000
        z[:, 10] = nas
        z[:, 11] = ro
        z[:, 12] = ouv * e
        s.L.append(z)

    def rendre(s):
        p, g = s.p, s.g
        z = np.concatenate(s.L + [np.zeros((8, 13)) + np.array([0, 0, 500, 1500, 2500, 3500, 0, 1500, 2000, 0, 0, 0, 0])])
        n = len(z)
        N = n * H
        T = np.arange(N) / R
        ti = (np.arange(n) + 0.5) / FR
        f0 = G(z[:, 0], 3.2)
        av = G(z[:, 1], 1.3)
        Fo = np.stack([G(z[:, 2 + i], 3.0) for i in range(4)], 1) * p["tl"]
        ah = G(z[:, 6], 1.6)
        fn = G(z[:, 9], 0.9)
        na = G(z[:, 10], 2)
        ro = z[:, 11]
        tt = np.arange(n) / FR
        f0 = (
            f0
            + p["tr"][1] * np.sin(2 * np.pi * p["tr"][0] * tt + g.random() * 6) * np.clip(tt * 3, 0, 1)
            + G(g.normal(size=n), 6) * 0.55
            + G(g.normal(size=n), 1) * 0.6 * p["ru"]
        )
        hz = p["f0"] * 2 ** (f0 / 12)
        am = 1 - 0.75 * (ro > 0) * (0.5 + 0.5 * np.sin(2 * np.pi * np.maximum(ro, 1) * tt))
        am = G(am, 0.6)
        hs = np.interp(T, ti, hz)
        ph = 2 * np.pi * np.cumsum(hs) / R
        ph0 = ph / (2 * np.pi)

        def env(f):  # réponse du conduit aux fréquences f (n×k)
            a = np.ones_like(f)
            for i, (B,) in enumerate(((70,), (100,), (150,), (230,))):
                F = Fo[:, i : i + 1]
                BB = B * (1 + 0.5 * p["so"]) * p["tl"]
                a = a * F * F / np.sqrt((f * f - F * F) ** 2 + (BB * f) ** 2)
            F5 = 4400 * p["tl"]
            a = a * F5 * F5 / np.sqrt((f * f - F5 * F5) ** 2 + (300 * f) ** 2)
            nn = (na + p["na"] * 0.45)[:, None]
            q = 1 - 0.65 * np.clip(nn, 0, 1) * np.exp(-(((f - 820) / 260) ** 2))
            return a * q * (1 + 0.8 * np.clip(nn, 0, 1) * np.exp(-(((f - 270) / 110) ** 2)))

        k = np.arange(1, min(70, int(10500 / hz.min())) + 1)[None]
        f = hz[:, None] * k
        A = env(f) * k ** (-1.0 - 0.35 * p["pe"]) * (f < 10500) * av[:, None]
        x = np.zeros(N)
        for j in range(k.shape[1]):
            x += np.interp(T, ti, A[:, j]) * np.sin(ph * (j + 1) + 0.6 * j * j % 6.28)
        if p["ru"] > 0.1:
            x *= 1 - min(0.75, p["ru"]) * (0.5 + 0.5 * np.sin(ph * 0.5 + 1.2 * np.sin(ph * 0.25)))
        x *= np.interp(T, ti, am)
        b = g.normal(size=N)
        fq, _, S = stft(b, R, nperseg=2 * H, noverlap=H)
        m = min(S.shape[1], n)
        ff = np.repeat(fq[None], n, 0)
        Es = env(np.maximum(ff, 60))
        Es = Es / np.maximum(Es.max(1, keepdims=True), 1e-6)
        W = 0.50 * (ah + p["so"] * 0.55 * av)[:, None] * Es * (ff > 250) * np.minimum(1, (ff / 900))
        W = W + fn[:, None] * np.exp(-(((ff - z[:, 7:8] * (0.6 + 0.4 * p["tl"])) / (z[:, 8:9] * 0.62)) ** 2))
        W = W * (1 - 0.6 * (ro > 0) * (0.5 + 0.5 * np.sin(2 * np.pi * np.maximum(ro, 1) * tt)))[:, None]
        _, y = istft(S[:, :m] * W[:m].T, R, nperseg=2 * H, noverlap=H)
        y = np.pad(y, (0, max(0, N - len(y))))[:N]
        return x * 0.55 / max(1e-6, np.abs(x).max() + 0.05) + y * 0.9 if np.abs(x).max() > 0.02 else y * 0.9, z[:, 12]


def cri(q, k, f, vol):
    """rires, soupirs… chacun avec sa mélodie"""
    p = q.p
    a, o, u = V["a"], V["o"], V["u"]
    g = q.g
    arc = lambda x: np.sin(np.pi * np.clip(x, 0, 1)) ** 0.5
    if k == "rire":
        vv = {"Lichen": V["O"], "Oscar": u, "Cachet": V["e"], "Puce": V["i"], "Zephyrine": V["E"], "Bernique": V["O"]}.get(
            p["nom"], a
        )
        n = 5 if p["deb"] > 5 else 4
        for i in range(n):
            h = f + 5 - 1.7 * i + g.normal() * 0.5
            q.seg(0.055, h, h, 0.03 * vol, vv, None, 0.55 * vol, ouv=0.5)
            q.seg(0.085 + 0.012 * i, h + 1.2, h - 1, 0.95 * vol * (1 - 0.12 * i), vv, None, 0.12, ouv=0.9, env=arc)
        q.seg(0.12, f, f - 2, 0, vv, None, 0.25 * vol, env=lambda x: 1 - x)
    elif k == "soupir":
        q.seg(0.22, f + 2, f + 3, 0, V["x"], None, 0.35 * vol, ouv=0.3, env=arc)
        q.seg(
            0.62, f + 2, f - 6, 0.20 * vol, V["x"], None, 0.6 * vol, ouv=0.45, env=lambda x: (1 - x) ** 0.8 * np.minimum(1, x * 8)
        )
    elif k == "hum":
        q.seg(0.18, f - 1, f + 1, 0.55 * vol, (280, 1000, 2200, 3200), nas=1, env=lambda x: np.minimum(1, x * 6))
        q.seg(0.26, f + 1, f - 3, 0.55 * vol, (280, 1000, 2200, 3200), nas=1, env=lambda x: np.minimum(1, (1 - x) * 4))
        q.seg(0.12, f, f, 0, V["x"])
    elif k == "baille":
        q.seg(0.45, f, f + 5, 0.35 * vol, a, None, 0.35 * vol, ouv=1.0, env=lambda x: x**0.6)
        q.seg(0.75, f + 5, f - 6, 0.55 * vol, V["O"], None, 0.35 * vol, ouv=1.0, env=lambda x: 1 - x**2)
        q.seg(0.15, f, f, 0, u)
    elif k == "oh":
        q.seg(0.07, f + 2, f + 4, 0.4 * vol, o, None, 0.25 * vol, ouv=0.7)
        q.seg(0.26, f + 7, f + 1, 1.0 * vol, o, None, 0.08, ouv=0.9, env=lambda x: np.minimum(1, (1 - x) * 3))
        q.seg(0.10, f, f, 0, o)
    elif k == "hop":
        q.seg(0.05, f, f + 3, 0.3 * vol, o, None, 0.5 * vol, ouv=0.4)
        q.seg(0.24, f + 3, f + 11, 1.0 * vol, V["O"], ouv=1.0, env=lambda x: np.minimum(1, (1 - x) * 5))
        q.seg(0.05, f, f, 0, o)
    elif k == "grr":
        q.seg(0.62, f - 2, f - 4, 0.8 * vol, V["O"], (1100, 900, 0.3 * vol), ro=24, ouv=0.5, env=arc)
        q.seg(0.08, f, f, 0, o)
    elif k == "ronfle":
        for i in range(2):
            q.seg(0.55, f - 6, f - 5, 0.35 * vol, u, (700, 700, 0.6 * vol), ro=19, ouv=0.35, env=arc)
            q.seg(0.5, f + 14, f + 17, 0.12 * vol, u, None, 0.35 * vol, ouv=0.15, env=arc)


def dire(o):
    nom = o["nom"]
    p = dict(P[nom], nom=nom)
    g = np.random.default_rng(zlib.crc32((o["id"] + o["texte"]).encode()))
    q = Piste(p, g)
    dh, re_, rv, vol = HUM[o["humeur"]]
    tx = o["texte"]
    st = o["style"]
    cr = list(o["_c"])
    q.seg(0.03, dh, dh, 0, V["x"])
    deb = p["deb"] * rv
    et = p["et"] * re_
    rep = []
    acc = []
    J = [(m.start(), m[0]) for m in re.finditer(r"[^\W\d_]+|\d+|[.!?…,:;]+", tx)]
    phr = []
    cour = []
    for i, w in J:
        if w[0] in ".!?…,:;":
            cour.append((i, w))
            phr.append(cour)
            cour = []
        else:
            cour.append((i, w))
    if cour:
        phr.append(cour)
    fin = 0
    for F in phr:
        fi = F[-1][1] if F[-1][1][0] in ".!?…,:;" else "."
        M = [x for x in F if x[1][0] not in ".!?…,:;"]
        S = []
        for i, w in M:
            y = syllabes(w) if w[0].isalpha() else [("d", "x", 0, 1), ("s", "i", 1, len(w))]
            fort = st[i] == "1" or (w.isupper() and len(w) > 2)
            for k, (c, v, a, b) in enumerate(y):
                S.append([c, v, i + a, i + b, k == len(y) - 1 and len(w) > 3, fort, st[i]])
        ns = len(S)
        haut = dh + (2.2 if "!" in fi else 0)
        for k, (c, v, a, b, acct, fort, sty) in enumerate(S):
            while cr and cr[0][0] <= a:
                t0 = q.t
                cri(q, cr.pop(0)[1], dh, vol)
                rep.append((a, t0))
            u = k / max(1, ns - 1)
            der = k == ns - 1
            base = haut + et * (2.4 * (1 - u) - 1.4 * u)
            jolt = et * (2.6 if acct else 0) + (4.0 * et if fort else 0) + g.normal() * 0.9 * et
            d = 1 / deb * (1.12 if acct else 0.88) * (1.5 if fort else 1) * (1.45 if der else 1) * g.uniform(0.9, 1.1)
            f1 = base + jolt * 0.55
            f2 = base + jolt
            if der:
                if "?" in fi:
                    f1 = base - 1
                    f2 = base + 6.5 * et
                elif "!" in fi:
                    f1 = base + 4 * et
                    f2 = base - 3 * et
                elif "…" in fi:
                    f1 = base + 0.5
                    f2 = base - 1.0
                    d *= 1.35
                elif fi[0] in ",:;":
                    f2 = base + 2.2 * et
                else:
                    f1 = base + 0.6
                    f2 = base - 4.5 * et
            ch = sty == "3" or o["humeur"] == "murmure" and sty != "1"
            va = (0.35 if ch else 1.0) * vol * (1.25 if fort else 1)
            sc = 0.35 if ch else 0
            if sty == "2":
                f1 += 1.5
                f2 += 1.5
            vv = p["Vo"].get(v, v)
            T = V[vv]
            rep.append((a, q.t))
            co = [p["C"].get(x, x if x in K else "l") if x not in "Swj" else x for x in c if x][:2] or (
                [] if k and S[k - 1][3] == a else []
            )
            if fort or der and "!" in fi:
                acc.append(round(q.t, 2))
            for x in co:
                D, av, Fc, fr, oc, ro = K[x]
                D *= 0.75 + 0.25 * 5.5 / deb if deb < 8 else 0.72
                if len(co) > 1:
                    D *= 0.7
                Fc = Fc or T
                if oc:
                    q.seg(D * 0.6, f1, f1, av * va, Fc)
                    q.seg(
                        D * 0.4,
                        f1,
                        f1,
                        av * va * 1.6,
                        [(m + n) / 2 for m, n in zip(Fc, T)],
                        (fr[0], fr[1], fr[2] * vol),
                        sc,
                        env=lambda x: np.exp(-2.2 * x),
                    )
                else:
                    q.seg(
                        D,
                        f1,
                        f1,
                        av * va,
                        Fc,
                        (fr[0], fr[1], fr[2] * vol) if fr else None,
                        sc,
                        nas=1.0 if x in "mn" else 0,
                        ro=ro,
                        ouv=0.12,
                    )
            dv = max(0.05, d - sum(K[x][0] for x in co) * 0.7)
            na = 0.8 if vv in NAS else 0
            A = min(0.03, dv * 0.3)
            if sty == "2" or o["humeur"] == "peur":
                n = max(1, int(dv / 0.055))
                for i in range(n):
                    z = f1 + (f2 - f1) * i / n + (1.6 if i % 2 else -0.6)
                    q.seg(dv / n, z, z, va * 0.95, T, None, sc + 0.08, nas=na, ouv=T[4])
            else:
                q.seg(
                    dv * 0.55,
                    f1,
                    f2,
                    va,
                    T,
                    None,
                    sc,
                    nas=na,
                    ouv=T[4] * (1.15 if fort else 1),
                    env=lambda x: np.minimum(1, 0.35 + x * 4),
                )
                q.seg(
                    dv * 0.45,
                    f2,
                    f2 - (1.2 if not (der and "?" in fi) else -1.5),
                    va,
                    T,
                    None,
                    sc,
                    nas=na,
                    ouv=T[4],
                    env=lambda x, der=der: (1 - x**2 * 0.96) if der else 1 - 0.35 * x,
                )
            if nom == "Zephyrine" and der and dv > 0.2:  # elle bêle un peu en fin de phrase
                for i in range(4):
                    q.seg(
                        0.05,
                        f2 - i * 0.4,
                        f2 - i * 0.4 - 1,
                        va * (0.75 - 0.15 * i) * (1 if i % 2 else 0.35),
                        V["E"],
                        None,
                        0.05,
                        ouv=0.6,
                    )
            fin = b
        ie, wf = F[-1]
        while cr and cr[0][0] <= ie + len(wf):
            t0 = q.t
            q.seg(0.06, dh, dh, 0, V["x"])
            cri(q, cr.pop(0)[1], dh, vol)
        q.seg({",": 0.11, ":": 0.20, ";": 0.2}.get(fi[0], 0.40 if "…" in fi else 0.22) / rv**0.5, dh, dh, 0, T if S else V["x"])
    while cr:
        cri(q, cr.pop(0)[1], dh, vol)
    x, ouv = q.rendre()
    x = x[: int(q.t * R) + 900]
    act = x[np.abs(x) > 0.02]
    x *= 0.13 * (0.62 if o["humeur"] in ("murmure", "dort") else 1) / max(1e-4, np.sqrt((act**2).mean()) if len(act) else 1)
    x = np.tanh(x * 1.15) / 1.15
    e = 240
    x[-e:] *= np.linspace(1, 0, e)
    f = JEU + "/voix/%s.ogg" % o["id"]
    subprocess.run(
        [
            imageio_ffmpeg.get_ffmpeg_exe(),
            "-y",
            "-loglevel",
            "error",
            "-f",
            "f32le",
            "-ar",
            str(R),
            "-ac",
            "1",
            "-i",
            "-",
            "-c:a",
            "libvorbis",
            "-q:a",
            "4",
            f,
        ],
        input=x.astype("<f4").tobytes(),
        check=True,
    )
    fr = G(ouv, 1.5)
    n = int(q.t * 30) + 1
    b = "".join(str(int(np.clip(v * 9.99, 0, 9))) for v in np.interp(np.arange(n) / 30, np.arange(len(fr)) / FR, fr))
    r = []
    for a, t in sorted(rep, key=lambda x: x[1]):
        if not r or a > r[-1][0]:
            r.append([a, round(t, 3)])
    return o["id"], round(len(x) / R, 2), r, b, acc


def main():
    D = scenes()
    os.makedirs(JEU + "/voix", exist_ok=True)
    seul = sys.argv[2].split(",") if len(sys.argv) > 2 else None
    T = [
        o
        for s in D.values()
        for l in s
        for o in (sum(([q["ligne"]] + q["suite"] for q in l["options"]), []) if "options" in l else [l])
    ]
    A = [o for o in T if o["nom"] != "*" and (not seul or o["nom"] in seul)]
    with Pool(8) as p:
        Z = {r[0]: r for r in p.imap_unordered(dire, A, 4)}
    if not seul:
        for f in os.listdir(JEU + "/voix"):
            if f.endswith(".ogg") and f[:-4] not in Z:
                os.remove(JEU + "/voix/" + f)
                (os.path.exists(JEU + "/voix/" + f + ".import") and os.remove(JEU + "/voix/" + f + ".import"))
    for o in T:
        o.pop("_c")
        if o["id"] in Z:
            _, o["d"], o["t"], o["b"], o["a"] = Z[o["id"]]
    if seul:
        print("extraits seulement : dialogues.json inchangé, relancer sans nom pour le jeu")
    else:
        json.dump(D, open(JEU + "/voix/dialogues.json", "w"), ensure_ascii=False, separators=(",", ":"))
        print(len(Z), "répliques, %.0f s" % sum(z[1] for z in Z.values()))


if __name__ == "__main__":
    main()
