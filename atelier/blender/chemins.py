"""Les chemins, à partir des tracés de traces.json : leur emprise, au quart de mètre, et la hauteur du sol sous leur milieu"""

import json, os
import numpy as np

_F = os.path.join(os.path.dirname(os.path.abspath(__file__)), "traces.json")
TRACES = json.load(open(_F)) if os.path.exists(_F) else {}
PAS = 0.25
MARGE = 9.0


def _fond(a, b, k):
    """union douce : là où deux chemins se rejoignent, l'angle s'arrondit"""
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


class Reseau:
    """D : écart au bord du chemin en mètres, négatif dedans ; un bruit doux rend le bord irrégulier"""

    def __init__(s, nom, lo, hi, bruit):
        s.lo = np.array(lo, float)
        s.n = [int(np.ceil((hi[i] - lo[i]) / PAS)) + 1 for i in (0, 1)]
        x = s.lo[0] + np.arange(s.n[0]) * PAS
        y = s.lo[1] + np.arange(s.n[1]) * PAS
        s.X, s.Y = np.meshgrid(x, y, indexing="ij")
        s.D = np.full(s.X.shape, MARGE)
        s.pistes = []
        for t in TRACES.get(nom, []):
            if "pts" in t:
                P = np.array(t["pts"], float)
                w = np.full(len(P), float(t["larg"]))
                d, px, py = s._ligne(P, w)
                s.pistes.append((d, px, py))
                if t.get("fin"):
                    d = _fond(d, np.hypot(s.X - P[-1, 0], s.Y - P[-1, 1]) - t["fin"], 1.6)
            elif "disque" in t:
                a, b, r = t["disque"]
                d = np.hypot(s.X - a, s.Y - b) - r
            else:
                a, b, l, h = t["rect"]
                qx, qy = np.abs(s.X - a) - l + 0.8, np.abs(s.Y - b) - h + 0.8
                d = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - 0.8
            s.D = _fond(s.D, d, 1.7)
        s.B = s.D + 0.30 * bruit(s.X, s.Y, 2.2) + 0.10 * bruit(s.X + 31, s.Y, 0.8)

    def _ligne(s, P, w):
        d = np.full(s.X.shape, 99.0)
        px = np.zeros(s.X.shape)
        py = np.zeros(s.X.shape)
        for a, b, u, v in zip(P, P[1:], w, w[1:]):
            i0, j0 = [max(int((min(a[k], b[k]) - MARGE - 2 - s.lo[k]) / PAS), 0) for k in (0, 1)]
            i1, j1 = [min(int((max(a[k], b[k]) + MARGE + 2 - s.lo[k]) / PAS) + 1, s.n[k]) for k in (0, 1)]
            if i1 <= i0 or j1 <= j0:
                continue
            q = np.s_[i0:i1, j0:j1]
            X, Y = s.X[q], s.Y[q]
            e = b - a
            t = np.clip(((X - a[0]) * e[0] + (Y - a[1]) * e[1]) / max(e @ e, 1e-9), 0, 1)
            cx, cy = a[0] + t * e[0], a[1] + t * e[1]
            l = np.hypot(X - cx, Y - cy) - (u + t * (v - u))
            m = l < d[q]
            d[q] = np.where(m, l, d[q])
            px[q] = np.where(m, cx, px[q])
            py[q] = np.where(m, cy, py[q])
        return d, px, py

    def profil(s, f):
        """la hauteur f relevée au milieu du chemin le plus proche ; aux carrefours, une moyenne sans marche"""
        S = np.zeros(s.X.shape)
        W = np.zeros(s.X.shape)
        for d, px, py in s.pistes:
            m = d < MARGE
            w = 1.0 / (np.maximum(d[m], 0) + 0.25) ** 3
            S[m] += w * f(px[m], py[m])
            W[m] += w
        s.H = np.where(W > 0, S / np.maximum(W, 1e-12), 0.0)
        return s

    def lire(s, G, x, y, loin=MARGE):
        """lecture adoucie d'une grille"""
        x = np.asarray(x, float)
        y = np.asarray(y, float)
        u = (x - s.lo[0]) / PAS
        v = (y - s.lo[1]) / PAS
        dehors = (u < 0) | (v < 0) | (u > s.n[0] - 1.001) | (v > s.n[1] - 1.001)
        u = np.clip(u, 0, s.n[0] - 1.001)
        v = np.clip(v, 0, s.n[1] - 1.001)
        i = u.astype(int)
        j = v.astype(int)
        a = u - i
        b = v - j
        r = (G[i, j] * (1 - a) + G[i + 1, j] * a) * (1 - b) + (G[i, j + 1] * (1 - a) + G[i + 1, j + 1] * a) * b
        return np.where(dehors, loin, r)

    def ecart(s, x, y, u=1.0):
        """écart au bord du chemin ; u=0 : sans l'irrégularité"""
        return s.lire(s.B if u else s.D, x, y)
