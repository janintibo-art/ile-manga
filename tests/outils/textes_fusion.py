#!/usr/bin/env python3
"""Fusionne des traductions dans les tables du jeu.

    python3 tests/outils/textes_fusion.py fr.json en.json es.json

Trois listes JSON alignées (français, anglais, espagnol). Vérifie le même nombre d'entrées et les mêmes
trous ({…}, %s, %d) de chaque côté, puis écrit pcvr/data/langues/en.json et es.json (json.dumps(ensure_ascii=False,
indent=1) et le saut de ligne final d'origine). Un texte sans trou va dans « textes » ; un texte à trous de format
(%s, %d, %.1f : le jeu le remplit avant de l'afficher) va dans « motifs », écrit avec {} (un texte) et {n} (un nombre),
dans le même ordre des deux côtés. (V237)
"""
import json
import re
import sys
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
TROU = re.compile(r"\{[a-z_]+\}|%[sd]|%\.\d+f|%\d*d")


def motif(s: str) -> str:
    # (V283 : « %.1f » est un nombre aussi, et « %% » s'affiche « % » : ces motifs-là ne tombaient jamais juste)
    return re.sub(r"%\.\d+f", "{n}", s.replace("%s", "{}").replace("%d", "{n}")).replace("%%", "%")


def charger(p: str) -> list:
    return json.loads(Path(p).read_text(encoding="utf-8"))


def main() -> None:
    fr, en, es = (charger(p) for p in sys.argv[1:4])
    if not (len(fr) == len(en) == len(es)):
        sys.exit("pas le même nombre : fr %d, en %d, es %d" % (len(fr), len(en), len(es)))
    faux = []
    for i, (a, b, c) in enumerate(zip(fr, en, es)):
        t = sorted(TROU.findall(a))
        if sorted(TROU.findall(b)) != t or sorted(TROU.findall(c)) != t:
            faux.append("%d : %s" % (i, a[:50]))
    if faux:
        sys.exit("trous différents :\n" + "\n".join(faux))
    for code, liste in (("en", en), ("es", es)):
        chemin = RACINE / ("pcvr/data/langues/%s.json" % code)
        brut = chemin.read_text(encoding="utf-8")
        d = json.loads(brut)
        for a, b in zip(fr, liste):
            if re.search(r"%[sd]|%\.\d+f", a):
                d.setdefault("motifs", {})[motif(a)] = motif(b)
            else:
                d["textes"][a] = b
        fin = "\n" if brut.endswith("\n") else ""
        chemin.write_text(json.dumps(d, ensure_ascii=False, indent=1) + fin, encoding="utf-8")
        print("%s : %d textes ajoutés (%d en tout)" % (code, len(fr), len(d["textes"])))


if __name__ == "__main__":
    main()
