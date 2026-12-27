"""Tous les timbres peuvent-ils être atteints ? Relit captures/releve.json (PARTIES=releve atelier/essai.sh).
Pli marche et saute de proche en proche, plane depuis tout ce qu'il atteint, monte dans les colonnes d'air, rebondit et s'accroche."""

import json, sys
import numpy as np

SAUT, FINESSE, REBOND, GRAPPIN, MAIN = 1.9, 7.4 / 1.55, 6.2, 16.5, 1.7
R = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "captures/releve.json"))
R["timbres"] = [t for t in R["timbres"] if t[2] < 400]  # ceux des temples sont sur leur chemin
S = np.array(R["sol"], float)
X, Z = S[:, 0].astype(int) + 110, S[:, 2].astype(int) + 150
H = np.full((262, 397), np.nan)
H[X, Z] = S[:, 1]
vu = np.zeros(H.shape, bool)
vu[110, 150] = True
extra = []  # points de départ en l'air : sommets des colonnes, rebonds, anneaux


def marcher():
    """de proche en proche : une marche plus haute qu'un saut arrête Pli, descendre est toujours possible"""
    while True:
        n = vu.sum()
        for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            a = np.roll(np.where(vu, H, np.nan), (dx, dz), (0, 1))
            vu[(H <= a + SAUT) & ~np.isnan(a)] = True
        if vu.sum() == n:
            return


def departs():
    i, k = np.nonzero(vu)
    P = np.stack([i - 110, H[i, k] + SAUT, k - 150], 1).astype(float)
    return np.concatenate([P] + ([np.array(extra)] if extra else []))


def atteint(P, q, marge=0.0):
    d = np.hypot(P[:, 0] - q[0], P[:, 2] - q[2])
    return (P[:, 1] - np.maximum(d - MAIN, 0) / FINESSE + MAIN * 0.6 >= q[1] + marge).any()


for tour in range(8):
    n = vu.sum(), len(extra)
    marcher()
    P = departs()
    for v in R["vents"]:
        q = [v[0], v[1] + v[3] - 0.5, v[2]]
        if q not in extra and atteint(P, v[:3]):
            extra.append(q)
    for c in R["champignons"]:
        q = [c[0], c[1] + 0.8 * c[3] + REBOND, c[2]]
        if q not in extra and atteint(P, [c[0], c[1] + c[3] * 0.8, c[2]]):
            extra.append(q)
    for a in R["anneaux"]:
        if a not in extra and (np.linalg.norm(P - np.array(a), axis=1) < GRAPPIN).any():
            extra.append(a)
    P = departs()
    # se poser plus loin en planant : seuls les départs les plus hauts comptent
    haut = P[np.argsort(-P[:, 1])]
    i, k = np.nonzero(~np.isnan(H) & ~vu)
    for a in range(0, len(i), 4000):
        x, z, h = i[a : a + 4000] - 110.0, k[a : a + 4000] - 150.0, H[i[a : a + 4000], k[a : a + 4000]]
        ok = np.zeros(len(x), bool)
        for b in range(0, len(haut), 3000):
            q = haut[b : b + 3000]
            if q[0, 1] < h.min():
                break
            ok |= (q[None, :, 1] - np.hypot(q[None, :, 0] - x[:, None], q[None, :, 2] - z[:, None]) / FINESSE > h[:, None] + 0.3).any(1)
        vu[i[a : a + 4000][ok], k[a : a + 4000][ok]] = True
    if (vu.sum(), len(extra)) == n:
        break
P = departs()
rate = [t for t in R["timbres"] if not atteint(P, t[1:])]
print(f"ACCES {int(vu.sum())} m2 atteints, {len(R['vents'])} colonnes, {len(R['timbres'])} timbres, {len(rate)} hors d'atteinte")
for t in rate:
    d = np.hypot(P[:, 0] - t[1], P[:, 2] - t[3])
    print("  timbre", t[0], [round(v, 1) for v in t[1:]], "il manque", round(float((t[2] - (P[:, 1] - np.maximum(d - MAIN, 0) / FINESSE + MAIN * 0.6)).min()), 1), "m")
