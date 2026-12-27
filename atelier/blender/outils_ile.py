"""Commun aux deux îles : couleurs du sol et fabrication du terrain"""

import time

t0 = time.time()
from ile_forme import *

J = D + "/../../jeu/"
nettoyer()


def attributs(P, f, loin=False):
    """rouge : terre battue là où la carte des sols ne voit pas (grotte, seuil du temple) ; vert : l'île lit la carte ; bleu : sol à plat"""
    x, y, z = P.T
    n = np.clip(grad(f, P, 0.22)[:, 2], 0, 1)
    if loin:
        return np.stack([0 * x, 0 * x, n, np.ones(len(P))], 1)
    seuil = (np.abs(x - 5) < 8.5) & (y > 68.8) & (y < 72) & (z < 3)
    return np.stack([(grotte(x, y, z) < 0.7) | seuil, bord(x, y) > -1.0, n, np.ones(len(P))], 1).astype(float)


def carreaux(nom, P, F, f, A, t=52.0):
    """découpe en morceaux pour n'afficher que ce qui est visible"""
    N = grad(f, P, 0.05)
    c = P[F].mean(1)
    k = np.floor(c[:, :2] / t).astype(int)
    for i, u in enumerate(np.unique(k, axis=0)):
        f2 = F[(k == u).all(1)]
        v, inv = np.unique(f2, return_inverse=True)
        o = objet("%s_%d" % (nom, i), P[v], inv.reshape(-1, 3), "sol")
        couleurs(o, A[v])
        o.data.normals_split_custom_set_from_vertices([Vector(n) for n in N[v]])


def terre(nom, f, lo, hi, pas, tris, loin=False, marge=4.2, t=52.0):
    P, F = mailler_grand(f, lo, hi, pas, 8, marge)
    for _ in range(2):
        P = P - np.clip(f(P), -0.2, 0.2)[:, None] * grad(f, P, 0.05)
    o = objet("tmp", P, F, "sol", tris)
    o.data.calc_loop_triangles()
    n = len(o.data.loop_triangles)
    F = np.empty(n * 3, int)
    o.data.loop_triangles.foreach_get("vertices", F)
    F = F.reshape(-1, 3)
    P = sommets(o)
    bpy.data.objects.remove(o)
    carreaux(nom, P, F, f, attributs(P, f, loin), t)
    print("TERRE", nom, n, round(time.time() - t0), "s", flush=True)
