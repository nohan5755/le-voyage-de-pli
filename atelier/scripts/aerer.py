"""Remet un script GDScript au propre : une instruction par ligne, un bloc par niveau.

Les instructions séparées par « ; » et les « if … : … » sur une ligne sont dépliés, sans changer l'ordre ni le sens.
Règle de GDScript respectée ici : ce qui suit un « : » sur la même ligne appartient au bloc, jusqu'au bout de la ligne.
Usage : aerer.py fichier.gd…   (puis gdformat, voir ranger.sh)
"""

import re
import sys

BLOCS = ("if", "elif", "else", "for", "while", "match", "func")


def morceaux(s):
    """Découpe en jetons : chaînes, commentaire, mots, signes ; rend [(texte, position)]."""
    motif = r'"""(?:.|\n)*?"""|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|#.*|\w+|\s+|.'
    return [(m.group(0), m.start()) for m in re.finditer(motif, s)]


def sans_commentaire(s):
    for t, i in morceaux(s):
        if t[0] == "#":
            return s[:i].rstrip(), t
    return s.rstrip(), ""


def couper(s, motif_de_match=False):
    """Première instruction de s, et le reste. Un bloc ou une fonction anonyme garde tout le reste."""
    prof, lambda_ouverte, premier, attente_in = 0, False, None, False
    for t, i in morceaux(s):
        if t.isspace():
            continue
        if premier is None and t not in ("static",) and t[0] != "@":
            premier = t
            attente_in = t == "for"
        if t in "([{":
            prof += 1
        elif t in ")]}":
            prof -= 1
        if prof < 0:
            return s, "", ""
        if prof == 0:
            if t == "in":
                attente_in = False
            if t == "func" and premier != "func":
                lambda_ouverte = True
            if t == ";":
                return s[:i].rstrip(), "", s[i + 1 :].strip()
            if t == ":" and not attente_in and (premier in BLOCS or lambda_ouverte or motif_de_match):
                return s[: i + 1], s[i + 1 :].strip(), ""
    return s, "", ""


def deplier(s, n, sortie, motif_de_match=False):
    while s:
        tete, corps, s = couper(s, motif_de_match)
        tete = deplier_lambdas(tete, n)
        sortie.append("\t" * n + tete)
        if corps:
            deplier(corps, n + 1, sortie)


def fin_de_corps(s, i):
    """Où finit le corps d'une fonction anonyme commencé en i, dans un appel."""
    prof = 0
    for t, k in morceaux(s[i:]):
        if t in "([{":
            prof += 1
        elif t in ")]}":
            prof -= 1
        if prof < 0 or (prof == 0 and t == ","):
            return i + k
    return len(s)


def deplier_lambdas(s, n):
    """Une fonction anonyme de plusieurs instructions, passée à un appel, prend une ligne par instruction."""
    prof, depart, i, J = 0, None, 0, morceaux(s)
    if "\n" in s:
        return s
    for k, (t, i) in enumerate(J):
        if t in "([{":
            prof += 1
        elif t in ")]}":
            prof -= 1
        if t == "func" and prof > 0:
            depart = i
            q, niveau = k + 1, 0
            while not (J[q][0] == ":" and niveau == 0):
                niveau += (J[q][0] in "([{") - (J[q][0] in ")]}")
                q += 1
            debut = J[q][1] + 1
            fin = fin_de_corps(s, debut)
            corps = s[debut:fin].strip()
            _, bloc, reste = couper(corps)
            if not bloc and not reste:
                continue
            lignes = []
            deplier(corps, n + 1, lignes)
            suite = s[fin:]
            return (
                s[:debut] + "\n" + "\n".join(lignes) + "\n" + "\t" * n + deplier_lambdas(suite, n)
                if suite.strip()
                else s[:debut] + "\n" + "\n".join(lignes)
            )
    return s


def aerer(source):
    sortie, matchs = [], []
    crans = []  # [(niveau, supplément)] : « for a: for b: » en fin de ligne décale tout son bloc
    for ligne in source.split("\n"):
        nu = ligne.lstrip("\t")
        origine = len(ligne) - len(nu)
        if not nu:
            sortie.append("")
            continue
        if nu[0] != "#":
            while crans and origine <= crans[-1][0]:
                crans.pop()
        n = origine + sum(k for m, k in crans if m < origine)
        if nu[0] == "#":
            sortie.append("\t" * n + nu)
            continue
        code, note = sans_commentaire(nu)
        bloc = []
        while matchs and n <= matchs[-1]:
            matchs.pop()
        deplier(code, n, bloc, bool(matchs) and n == matchs[-1] + 1)
        total = "\n".join(bloc).split("\n")
        dernier = total[-1]
        if dernier.endswith(":"):
            niveau = len(dernier) - len(dernier.lstrip("\t"))
            if niveau > n:
                crans.append((origine, niveau - n))
            if dernier.lstrip().startswith("match"):
                matchs.append(niveau)
        if note and len(total) > 1:
            sortie.append("\t" * n + "# " + note.lstrip("#").strip())
        elif note:
            total[0] += "  " + note
        sortie += total
    return "\n".join(sortie)


if __name__ == "__main__":
    for p in sys.argv[1:]:
        s = open(p, encoding="utf8").read()
        open(p, "w", encoding="utf8").write(aerer(s))
