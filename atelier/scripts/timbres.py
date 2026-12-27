"""Un dessin par timbre : un objet, une maison ou un habitant du jeu sur un fond de couleur, bords dentelés.
timbres.py liste : les pièces à photographier (icones.tscn que=objets) ; timbres.py <photos> <interface> : écrit timbres.png et timbres.json"""

import json, os, sys
from PIL import Image, ImageDraw

# collection : [premier numéro ou liste, sujets, fonds]
S = {
    "village": ([0, 1, 2, 3, 4, 7], "Relais Mairie Puits Kiosque Boulangerie Maison3", "8fd3e6 ffd98a"),
    "foret": ([5, 6, 8, 9, 10, 11, 12], "Moulin Champignon Terrier Tonneau Caisse Boite Panneau0", "a9dc8a 7fcfb0"),
    "rivage": ([13, 14, 15, 19, 22], "Palmier Barque Coquillage Etoile Cabane", "8be0e6 ffd9a0"),
    "hauteurs": ([16, 17, 18, 20, 21], "Lampe Banc Etal Grange Potager", "c4b4f0 ffc9d9"),
    "iles": (range(23, 33), "Ballon Colvert Aile Colis Lettre Etable Foin Phare Caneton Nenuphar0", "8fc8f5 bfe6f3"),
    "temple": (range(33, 37), "Porte Colonne Arche Anneau", "ffc9b0 e3b6e8"),
    "glissades": (range(2060, 2063), "DepartLuge ArchePont Tremplin", "9be0d2 fff0b0"),
    "veillees": (range(2050, 2056), "Foyer LampionVol Livre Tasse Gateau Echiquier", "4a5a9a 7a5aa8"),
    "monstres": (range(2030, 2042), "p_grognon p_ronfleur p_chauve p_cauchemar p_insomnie p_grognon p_ronfleur p_chauve p_cauchemar p_insomnie p_grognon p_chauve", "ff9ac0 ffc53d 8fe0c8"),
    "bourg": (range(1000, 1006), "Bolet Citrouillette Rouet Moulinet Gland Lampion", "ffcf7a f5a26a"),
    "vergers": (range(1006, 1012), "Citrouille0 CitrouilleG Epouvantail Brouette TasFeuilles Bogue", "ffe08a c9dc7a"),
    "cretes": (range(1012, 1018), "CerfVolant Perchoir Bergerie Event Mouton Butte", "a8d8f0 ffb98a"),
    "orgues": (range(1100, 1104), "PorteO Tambour Orgues NoteLa", "b8a6ea f3c0e0"),
    "courses": (range(2000, 2005), "ClubFonceurs Cle FeuilleL Pelote ArriveeLuge", "ff9a78 8fd3e6"),
    "nuits": (range(2010, 2014), "LongueVue Guirlande Cabanon Parapluie0", "35508f 5a4a96"),
    "jours": (range(2020, 2025), "Galette Nid Table Arrosoir CoinPeche", "ffe6a8 a9dcc0"),
    "lettres": (range(2070, 2077), "p_aurore p_oscar p_tricotin p_lichen p_marron p_ficelle p_seraphin", "8fd3e6 ffc9d9 d9e88a"),
}  # fmt: skip
S["jours"] = (S["jours"][0], S["jours"][1].replace("Table", "TableFete"), S["jours"][2])
if sys.argv[1] == "liste":
    print(",".join(dict.fromkeys(n for _, l, _ in S.values() for n in l.split() if not n.startswith("p_"))))
    sys.exit()
P, D = sys.argv[1:3]
L, H, C = 96, 120, 12
assert all(len(N) == len(l.split()) for N, l, _ in S.values())
TT = [(n, s, f.split()[i % len(f.split())], k, i) for k, (N, l, f) in S.items() for i, (n, s) in enumerate(zip(N, l.split()))]
R = -(-(len(TT) + 1) // C)
A = Image.new("RGBA", (L * C, H * R))
Z = 4
J = {}


def papier(fond):
    i = Image.new("RGBA", (L * Z, H * Z))
    d = ImageDraw.Draw(i)
    d.rectangle([5 * Z, 5 * Z, (L - 5) * Z, (H - 5) * Z], fill="#fffaf0" if fond else "#e8d8b8")
    for n, l, v in ((9, L, 0), (11, H, 1)):
        for k in range(n + 1):
            t = 5 + (l - 10) * k / n
            for u in (5, (H if v == 0 else L) - 5):
                x, y = (t, u) if v == 0 else (u, t)
                d.ellipse([(x - 2.9) * Z, (y - 2.9) * Z, (x + 2.9) * Z, (y + 2.9) * Z], fill=(0, 0, 0, 0))
    if not fond:  # la place d'un timbre à trouver
        d.rectangle([13 * Z, 13 * Z, (L - 13) * Z, (H - 13) * Z], outline="#b79d74", width=3 * Z)
    if fond:
        d.rectangle([13 * Z, 13 * Z, (L - 13) * Z, (H - 13) * Z], fill="#" + fond)
        clair = tuple(min(255, int(int(fond[j : j + 2], 16) * 0.55 + 255 * 0.45)) for j in (0, 2, 4))
        d.ellipse([20 * Z, 24 * Z, (L - 20) * Z, (24 + L - 40) * Z], fill=clair)
    return i


for q, (n, s, f, k, i) in enumerate(TT):
    im = papier(f)
    o = Image.open(f"{D}/icones/{s}.png" if s.startswith("p_") else f"{P}/m_{s}.png").convert("RGBA")
    o = o.crop(o.getbbox())
    if k == "monstres" and i % 2:
        o = o.transpose(Image.FLIP_LEFT_RIGHT)
    larg = (L - 22) * Z * (1.28 if k == "monstres" and i > 7 else 1.0)
    if s.startswith("p_"):  # un portrait remplit son timbre, quitte à déborder du cadre
        e = max((H - 40) * Z / o.height, (L - 30) * Z / o.width) * (1.2 if i > 7 else 1.0)
        o = o.resize((int(o.width * e), int(o.height * e)), Image.LANCZOS)
        g = max(0, (o.width - im.width) // 2)
        o = o.crop((g, 0, g + min(o.width, im.width), o.height))
    else:
        o.thumbnail((larg, (H - 34) * Z), Image.LANCZOS)
    cadre = Image.new("RGBA", im.size)
    y = (H - 13) * Z - o.height if s.startswith("p_") else int((H - 19) * Z - o.height)
    cadre.alpha_composite(o, (max(0, (im.width - o.width) // 2), max(0, y)))
    m = Image.new("L", im.size)
    ImageDraw.Draw(m).rectangle([13 * Z, 13 * Z, (L - 13) * Z, (H - 13) * Z], fill=255)
    im.alpha_composite(Image.composite(cadre, Image.new("RGBA", im.size), m))
    ImageDraw.Draw(im).rectangle([13 * Z, 13 * Z, (L - 13) * Z, (H - 13) * Z], outline="#3a2433", width=2 * Z)
    A.alpha_composite(im.resize((L, H), Image.LANCZOS), (q % C * L, q // C * H))
    J[n] = q
A.alpha_composite(papier("").resize((L, H), Image.LANCZOS), (len(TT) % C * L, len(TT) // C * H))
A.save(f"{D}/timbres.png")
json.dump({"taille": [L, H], "colonnes": C, "vide": len(TT), "timbres": J}, open(f"{D}/timbres.json", "w"))
print(len(TT), "timbres", A.size)
