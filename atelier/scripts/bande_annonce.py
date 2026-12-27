"""La bande-annonce : coupe les plans tournés par film.sh sur les mesures des musiques du jeu, pose les bandeaux, mixe le son.
bande_annonce.py <dossier des plans> <dossier où dessiner les bandeaux> <sortie.mp4>"""

import re, subprocess, sys, os
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont
import imageio_ffmpeg

FF = imageio_ffmpeg.get_ffmpeg_exe()
D, B, O = sys.argv[1:4]
SONS = os.path.join(os.path.dirname(__file__), "../../jeu/sons/")
T = O + ".morceaux"
os.makedirs(T, exist_ok=True)
A, C, F = 240 / 138, 240 / 146, 240 / 112  # une mesure du thème, du combat, de l'automne
# [plan, début après COUPE, durée, bandeau, vitesse, volume du son du jeu]
INTRO = [("cine-arrivee", 1.0, 4.6), ("cine-arrivee", 13.1, 4.5), ("cine-arrivee", 22.7, 4.7)]
THEME = [
    ("titre", 0.0, 2 * A),
    ("vol", 0.6, 2 * A, 0),
    ("course", 0.1, 2 * A),
    ("cine-moulin", 2.1, A),
    ("cine-moulin", 4.75, A),
    ("cine-moulin", 7.65, A),
    ("gros", 0.0, 2 * A, 1),
    ("glisse-moulin", 2.2, 2 * A, 9),
    ("ronde", 0.5, A, 2),
    ("ronde", 0.5 + A, 2 * A, 3),
    ("combat", 0.0, 2 * A, 4),
    ("mouton", 1.2, 2 * A),
]
COMBAT = [("portail", 0.7, C), ("cine-boss", 4.1, C), ("cine-boss", 7.0, 1.5 * C), ("cine-boss", 10.6, 1.5 * C)]
AUTOMNE = [
    ("cine-traversee", 36.4, 2 * F),
    ("flanelle", 0.7, 2 * F, 5),
    ("ballon", 1.0, F),
    ("peche", 2.0, F),
    ("calin", 1.0, F),
    ("maison", 3.0, F),
    ("capes", 0.0, 2 * F, 6, 5.25 / (2 * F)),
    ("lampions", 1.0, 2 * F),
    ("titre", 1.4, 3 * F, (7, 8)),
]
BANDEAUX = [
    "Tu es Pli, renard facteur",
    "Plane",
    "Accroche-toi",
    "Rebondis",
    "Au lit, les cauchemars",
    "Une seconde île",
    "Change de cape",
    "Gratuit",
    "Bientôt sur Mac",
    "Glisse",
]


def bandeau(n, s):
    """une bande de courrier du jeu : liseré par avion, bouts à 14 degrés, lettres au contour d'encre"""
    J = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../jeu/polices/Pliure-%s.ttf")
    p, r = ImageFont.truetype(J % "Titre", 150), ImageFont.truetype(J % "Rabats", 150)
    s = s.upper()
    h, b = 250, 62
    l = int(p.getlength(s)) + 220
    q = lambda e: [(b + e, e), (l - e * 1.3, e), (l - b - e, h - e), (e * 1.3, h - e)]
    i = Image.new("RGBA", (l, h + 14))
    d = ImageDraw.Draw(i)
    d.polygon([(x, y + 13) for x, y in q(0)], fill="#3a2433")
    d.polygon(q(0), fill="#3a2433")
    raies = Image.new("RGBA", i.size, "#fff6e2")
    e = ImageDraw.Draw(raies)
    for k, x in enumerate(range(-200, l + 200, 62)):
        e.polygon([(x + 100, 0), (x + 134, 0), (x + 34, h), (x, h)], fill=("#e85a45", "#1f7fa8")[k % 2])
    m = Image.new("L", i.size)
    ImageDraw.Draw(m).polygon(q(11), fill=255)
    i.paste(raies, (0, 0), m)
    c = [(x, 34 if y < h / 2 else h - 34) for x, y in q(11)]
    d.polygon(c, fill="#fb752c")
    d.text((l / 2, h / 2 + 8), s, font=p, fill="#fff6e2", anchor="mm", stroke_width=15, stroke_fill="#3a2433")
    d.text((l / 2, h / 2 + 8), s, font=p, fill="#fff6e2", anchor="mm")
    x0 = l / 2 - p.getlength(s) / 2
    d.text((x0, h / 2 + 8), s, font=r, fill="#eccf9f", anchor="lm")
    i.save(f"{B}/b_{n:02d}.png")


os.makedirs(B, exist_ok=True)
for n, s in enumerate(BANDEAUX):
    bandeau(n, s)


def info(p):
    s = subprocess.run([FF, "-i", f"{D}/{p}.avi"], capture_output=True, text=True).stderr
    ips = float(re.search(r"([\d.]+) fps", s)[1])
    return int(re.search(r"COUPE (\d+)", open(f"{D}/{p}.txt").read())[1]) / ips


def morceau(k, m):
    p, t0, d = m[:3]
    b = m[3] if len(m) > 3 else None
    v = m[4] if len(m) > 4 else 1.0
    b = () if b is None else (b if isinstance(b, tuple) else (b,))
    n = round(d * 60)
    o = f"{T}/{k:02d}.mov"
    e = ["-ss", f"{info(p) + t0:.4f}", "-t", f"{d * v + 0.3:.4f}", "-i", f"{D}/{p}.avi"]
    f = f"[0:v]setpts=(PTS-STARTPTS)/{v},fps=60,scale=1920:1080:flags=lanczos,setsar=1[v0]"
    for i, q in enumerate(b):
        e += ["-loop", "1", "-t", f"{d:.3f}", "-i", f"{B}/b_{q:02d}.png"]
        a = 0.20 if len(b) == 1 else 1.4 + 1.1 * i
        y = "H-h-84" if len(b) == 1 else f"H-{336 - 134 * i}"
        x0 = 90 if len(b) == 1 else 120
        k_ = f"clip((t-{a})/0.28,0,1)"
        fin = f"-(w+{x0 + 40})*pow(clip((t-{d - 0.22})/0.22,0,1),2)" if len(b) == 1 else ""
        f += f";[{i + 1}:v]format=rgba,scale=iw*{0.56 if len(b) == 1 else 0.60}:-1:flags=lanczos[b{i}];[v{i}][b{i}]overlay=eval=frame:x='-w+(w+{x0})*(1-pow(1-{k_},3))+{0 if len(b) == 1 else 0}{fin}':y={y}:shortest=0[v{i + 1}]"
    f += f";[v{len(b)}]format=yuv420p[v];[0:a]atempo={v},aresample=48000,afade=t=in:d=0.04,afade=t=out:st={d - 0.06:.3f}:d=0.06,apad[a]"
    subprocess.run(
        [FF, "-y", "-loglevel", "error", *e, "-filter_complex", f, "-map", "[v]", "-map", "[a]", "-frames:v", str(n), "-t", f"{n / 60:.5f}", "-c:v", "libx264", "-preset", "veryfast", "-crf", "12", "-c:a", "pcm_s16le", o],
        check=True,
    )
    return n


L = INTRO + THEME + COMBAT + AUTOMNE
with ThreadPoolExecutor(4) as X:
    N = list(X.map(lambda q: morceau(*q), enumerate(L)))
open(f"{T}/liste.txt", "w").write("".join(f"file '{k:02d}.mov'\n" for k in range(len(L))))
s, k = [0], 0
for G in (INTRO, THEME, COMBAT, AUTOMNE):
    s.append(s[-1] + sum(N[k : k + len(G)]) / 60)
    k += len(G)
print("PARTIES", [round(x, 2) for x in s])
fin = s[-1]
m = [("musique_nuit", s[0], s[1] + 0.25, 0.50, 1.2, 0.3), ("musique", s[1], s[2] + 0.15, 0.62, 0.01, 0.2), ("musique_boss", s[2], s[3] + 0.15, 0.66, 0.01, 0.2), ("musique_automne", s[3], fin, 0.66, 0.01, 1.8)]
e, f = [], "[0:a]volume=0.85[j]"
for i, (n, a, b, v, fi, fo) in enumerate(m):
    e += ["-i", f"{SONS}{n}.wav"]
    f += f";[{i + 1}:a]aresample=48000,atrim=0:{b - a:.3f},afade=t=in:d={fi},afade=t=out:st={b - a - fo:.3f}:d={fo},volume={v},adelay={int(a * 1000)}:all=1[m{i}]"
f += ";[j]" + "".join(f"[m{i}]" for i in range(len(m))) + f"amix=inputs={len(m) + 1}:normalize=0:duration=first,loudnorm=I=-15:TP=-1.2:LRA=11,aresample=48000[a];[0:v]fade=t=in:d=0.6,fade=t=out:st={fin - 0.7:.3f}:d=0.7[v]"
subprocess.run(
    [FF, "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", f"{T}/liste.txt", *e, "-filter_complex", f, "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "veryfast", "-crf", "15", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "224k", "-movflags", "+faststart", O],
    check=True,
)
print("FILM", round(fin, 1), "s", os.path.getsize(O) // 1000000, "Mo")
