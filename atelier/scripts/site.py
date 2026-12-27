"""Les images, les vidéos et les voix du site, à partir de ce que le jeu a tourné.
site.py <plans de film.sh> <images de film_photos> <images de icones que=s, t, c et e> <bande-annonce.mp4 ou -> <dossier du site> [parties...]
parties du site : images sons galerie clips fonds, et titres pour les autres langues ; hors du site, si on les demande : habitants voix annonce"""

import glob, json, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw
import imageio_ffmpeg

FF = imageio_ffmpeg.get_ffmpeg_exe()
P, I, G, B, O = sys.argv[1:6]
PARTIES = sys.argv[6:] or ["images", "sons", "galerie", "clips", "fonds"]
J = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../jeu/")


def ff(*a):
    subprocess.run([FF, "-y", "-loglevel", "error", *map(str, a)], check=True)


def lu(p):
    return open(f"{P}/{p}.txt").read()


def ips(p):
    s = subprocess.run([FF, "-i", f"{P}/{p}.avi"], capture_output=True, text=True).stderr
    return float(re.search(r"([\d.]+) fps", s)[1])


def coupe(p):
    return int(re.search(r"COUPE (\d+)", lu(p))[1]) / ips(p)


def webp(src, nom, l=0, q=80):
    x = Image.open(src) if isinstance(src, str) else src
    if l:
        x = x.resize((l, l * x.height // x.width), Image.LANCZOS)
    x.save(f"{O}/images/{nom}.webp", quality=q, method=6)


def video(plan, a, d, c, l, nom, v=1.0, crf=25, boucle=0.0):
    """un extrait muet ; boucle : la fin se fond dans le début, en tant de secondes"""
    f = f"{c}scale={l}:-2:flags=lanczos,setpts=(PTS-STARTPTS)/{v},fps=30,setsar=1,format=yuv420p"
    if boucle:
        n = d / v
        f = f"[0:v]{f},split[p][q];[p]trim=start={boucle},setpts=PTS-STARTPTS,fps=30[p1];[q]trim=end={boucle},setpts=PTS-STARTPTS,fps=30[q1];[p1][q1]xfade=transition=fade:duration={boucle - 0.04}:offset={n - 2 * boucle}[v]"
    else:
        f = f"[0:v]{f}[v]"
    ff("-ss", a, "-t", d, "-i", f"{P}/{plan}.avi", "-an", "-filter_complex", f, "-map", "[v]", "-c:v", "libx264", "-preset", "slow", "-crf", crf, "-maxrate", "3500k" if l > 1200 else "3000k", "-bufsize", "5M", "-movflags", "+faststart", f"{O}/videos/{nom}.mp4")
    t = f"{P}/_{nom}.png"
    ff("-i", f"{O}/videos/{nom}.mp4", "-frames:v", 1, t)  # l'affiche est la première image : rien ne saute au départ
    webp(Image.open(t).convert("RGB"), nom)
    os.remove(t)


# nom : [plan, début, durée, recadrage, largeur, vitesse]
E = "crop=ih*1.6:ih,"  # 16:10, l'écran de l'ordinateur dessiné
C = "crop=ih:ih,"
CLIPS = {
    "plane": ("gros", 0.05, 2.95, E, 1120, 0.85),
    "accroche": ("gros", 2.95, 1.75, E, 1120, 0.62),
    "rebondis": ("gros", 4.6, 2.35, E, 1120, 0.75),
    "cauchemars": ("combat", 0.0, 2.75, E, 1120, 1.0),
    "course": ("course", 0.0, 3.7, E, 1120, 1.0),
    "glisse": ("glisse-moulin", 1.6, 5.0, E, 1120, 1.0),
    "calin": ("calin", 0.5, 3.6, E, 1120, 1.0),
    "mouton": ("mouton", 1.0, 3.2, E, 1120, 1.0),
    "maison": ("maison", 0.0, 7.0, E, 1280, 1.0),
    "ballon": ("ballon", 0.5, 6.0, "crop=ih:ih:iw*0.26:0,", 900, 1.0),
    "peche": ("peche", 0.4, 5.4, "crop=ih:ih:iw*0.22:0,", 720, 1.0),
    "banc": ("banc", 0.0, 4.8, "crop=ih:ih:iw*0.19:0,", 720, 1.0),
    "capes": ("capes", 0.0, 5.2, C, 720, 1.0),
}
FONDS = {"fete": ("lampions", 0.4, 7.4)}
# la galerie de l'accueil : [plan, début, durée] ; chaque extrait en appelle un autre, aucun ne boucle
GALERIE = {
    "vol": ("vol", 1.9, 7.6),
    "anneaux": ("anneaux-moulin", 0.3, 6.9),
    "bataille": ("bataille", 2.9, 6.0),
    "balade": ("balade", 0.1, 6.0),
    "glisse": ("glisse-moulin", 1.4, 6.2),
    "boss": ("boss", 17.4, 7.6),
    "ballon": ("ballon", 0.8, 6.6),
}


def clips():
    return [lambda k=k, q=q: video(q[0], coupe(q[0]) + q[1], q[2], q[3], q[4], k, q[5]) for k, q in CLIPS.items()]


def galerie():
    def un(k, q):
        video(q[0], coupe(q[0]) + q[1], q[2], "", 1600, "g-" + k, 1.0, 27)
        x = Image.open(f"{O}/images/g-{k}.webp")  # le timbre : la même image, cadrée sur Pli
        c = {"vol": 0.80, "anneaux": 0.62, "bataille": 0.70, "balade": 0.52, "glisse": 0.80, "boss": 0.62, "ballon": 0.66}[k]
        w = x.height
        a = min(max(int(x.width * c - w / 2), 0), x.width - w)
        webp(x.crop((a, 0, a + w, w)), "v-" + k, 220, 82)

    return [lambda k=k, q=q: un(k, q) for k, q in GALERIE.items()]


def fonds():
    return [lambda k=k, q=q: video(q[0], coupe(q[0]) + q[1], q[2], "", 1600, k, 1.0, 24, 0.7) for k, q in FONDS.items()]


def habitants():
    """les portraits de t_film_habitants, tournés en une ou plusieurs parts"""
    L = []
    for t in sorted(glob.glob(f"{P}/hab*.txt")):
        p = os.path.basename(t)[:-4]
        for k, n in re.findall(r"PLAN (\w+) (\d+)", lu(p)):
            L.append(lambda p=p, k=k, n=n: video(p, int(n) / ips(p), 4.5, "", 1600, "h_" + k.lower(), 1.0, 26, 0.5))
    return L


def annonce():
    def f():
        if B == "-":
            return
        ff("-i", B, "-vf", "fps=30,scale=1600:900", "-c:v", "libx264", "-preset", "slow", "-crf", 28, "-maxrate", "6M", "-bufsize", "12M", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", f"{O}/videos/bande-annonce.mp4")
        ff("-ss", coupe("titre") + 6.2, "-i", f"{P}/titre.avi", "-frames:v", 1, f"{P}/_annonce.png")
        webp(Image.open(f"{P}/_annonce.png").convert("RGB"), "bande-annonce", 1600, 82)

    return [f]


# le lieu sur la carte du site : [photo, timbre du jeu]
LIEUX = {"maison": ("maison", 11), "village": ("village", "Relais"), "moulin": ("moulin", 6), "porte": ("porte", 33), "phare": ("phare", 30), "lagon": ("lagon", 17), "pont": ("pont", 38), "bourg": ("nuit", 59), "orgues": ("orgues", 78)}


def images():
    def grandes():
        for n in ("clavier", "mac"):  # film_photos : clavier et ciel
            webp(Image.open(f"{I}/{'ciel' if n == 'mac' else n}.png").convert("RGB"), "fond-" + n, 2200, 76)
        for l in (2560, 1280):
            for n in ("phare", "eteint"):  # film_photos, sans et avec etape=3
                webp(Image.open(f"{I}/{n}.png").convert("RGB"), f"{n}-{l}", l)
        for k, (n, _) in LIEUX.items():
            x = Image.open(f"{I}/{n}.png").convert("RGB")
            w = x.height * 16 // 10
            webp(x.crop(((x.width - w) // 2, 0, (x.width + w) // 2, x.height)), "lieu-" + k, 960)

    def timbres():
        a, S = Image.open(J + "interface/timbres.png").convert("RGBA"), json.load(open(J + "interface/timbres.json"))
        w, h = S["taille"]
        case = lambda n: a.crop((n % S["colonnes"] * w, n // S["colonnes"] * h, n % S["colonnes"] * w + w, n // S["colonnes"] * h + h))
        for k, (_, n) in LIEUX.items():
            webp(case(0 if n == "Relais" else n), "t-" + k, 192, 88)
        # les deux rouleaux : timbres de la collection, et tout ce que Pli peut porter ou danser
        fds = ["#d9c4f0", "#bfe6f3", "#ffd9b8", "#cfe8b0", "#ffc53d", "#f7b7c6"]
        L = {q: sorted(os.path.basename(f)[:-4] for f in glob.glob(f"{G}/{q}_*.png")) for q in "tce"}
        peau = [x for k in range(10) for q in "cte" for x in L[q][k : k + 1]]
        numeros = [3, 23, 28, 7, 43, 13, 74, 45, 31, 80, 51, 99, 57, 61, 96, 6, 20, 30, 59, 66, 78, 50, 100, 17, 35, 55]
        for g in (0, 1):
            pp, nn = peau[g::2], numeros[g::2]
            r = Image.new("RGBA", (13 * (300 + 40 + 264 + 40), 360))
            x = 20
            for i in range(13):
                y = 30 + (10 if i % 2 else -10)
                f = Image.new("RGBA", (300, 310))
                d = ImageDraw.Draw(f)
                P = [(5, 5), (242, 5), (295, 58), (295, 295), (5, 295)]
                d.polygon([(a, b + 10) for a, b in P], fill="#3a2433")
                d.polygon(P, fill=fds[(i + 3 * g) % 6])
                im = Image.open(f"{G}/{pp[i % len(pp)]}.png").convert("RGBA").resize((276, 276), Image.LANCZOS)
                f.alpha_composite(im, (12, 15))
                d.line(P + [P[0], P[1]], fill="#3a2433", width=10, joint="curve")
                d.polygon([(242, 5), (242, 58), (295, 58)], fill="#fff6e2", outline="#3a2433", width=8)
                r.alpha_composite(f, (x, y))
                r.alpha_composite(case(nn[i]).resize((256, 320), Image.LANCZOS), (x + 344, y - 6 if y > 25 else y))
                x += 644
            webp(r, f"rouleau{g + 1}", 0, 84)

    def pieces():
        x = Image.open(J + "interface/ciel2.png").convert("RGBA").crop((280, 45, 1560, 1293))
        webp(x, "archipel", 0, 88)
        for n in ("coeur", "coeur_vide"):
            webp(Image.open(f"{J}interface/{n}.png").convert("RGBA"), n, 0, 90)
        for n in ("salue", "course"):
            x = Image.open(f"{G}/s_{n}.png")
            x = x.crop(x.getbbox())
            x.thumbnail((900, 900), Image.LANCZOS)
            webp(x, "pli-" + n, 0, 88)
        x = Image.open(J + "icone.png").convert("RGBA")
        x.resize((256, 256), Image.LANCZOS).save(f"{O}/images/icone.png")
        # l'image des liens partagés
        x = Image.open(f"{O}/images/g-vol.webp").convert("RGB").resize((1200, 675), Image.LANCZOS).crop((0, 22, 1200, 652))
        y = Image.open(f"{O}/images/titre.webp").convert("RGBA")
        y.thumbnail((560, 400), Image.LANCZOS)
        x.paste(y, (36, 120), y)
        x.save(f"{O}/images/partage.jpg", quality=88)

    return [grandes, timbres, pieces]


def titres():
    """les titres et les images de partage, une par langue. Avant, pour chaque langue :
    Godot --path jeu res://scenes/galerie.tscn -- langue=en logo=<images de film_photos>/logo_en.png"""

    def un(l, suite):
        x = Image.open(f"{I}/logo_{l}.png").convert("RGBA")
        x = x.crop(x.getbbox())
        webp(x, "titre" + suite, 1400, 88)
        f = Image.open(f"{O}/images/g-vol.webp").convert("RGB").resize((1200, 675), Image.LANCZOS).crop((0, 22, 1200, 652))
        x.thumbnail((560, 400), Image.LANCZOS)
        f.paste(x, (36, 120), x)
        f.save(f"{O}/images/partage{suite}.jpg", quality=88)

    return [lambda l=l, s=s: un(l, s) for l, s in (("en", "-en"), ("es", "-es"), ("de", "-de"))]


VOIX = {
    "cachet": "Cachet_10_06",
    "bernique": "Bernique_libre7_00",
    "zephyrine": "Zephyrine_20_00",
    "toufik": "Toufik_coq1_00",
    "lichen": "Lichen_40_00",
    "puce": "Puce_colis_01",
    "oscar": "Oscar_lunettes_00",
    "aurore": "Aurore_50_16",
    "girolle": "Girolle_70_00",
    "tricotin": "Tricotin_80_05",
    "ficelle": "Ficelle_90_00",
    "seraphin": "Seraphin_100_00",
    "marron": "Marron_libre_01",
}


def voix():
    def f():
        for q, i in VOIX.items():
            ff("-i", f"{J}voix/{i}.ogg", "-af", "loudnorm=I=-17:TP=-2,aresample=44100", "-c:a", "aac", "-b:a", "96k", f"{O}/voix/{q}.m4a")
    return [f]


def sons():
    def f():
        os.makedirs(f"{O}/sons", exist_ok=True)
        ff("-i", f"{J}sons/musique.wav", "-c:a", "aac", "-b:a", "128k", f"{O}/sons/musique.m4a")
        for n in ("Titre", "Rabats", "Gras", "Texte"):
            shutil.copy(f"{J}polices/Pliure-{n}.ttf", f"{O}/polices/")

    return [f]


with ThreadPoolExecutor(4) as X:
    for r in [X.submit(t) for n in PARTIES for t in globals()[n]()]:
        r.result()
