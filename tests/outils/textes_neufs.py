#!/usr/bin/env python3
"""Les textes français d'un ou plusieurs scripts qui manquent encore dans les tables de traduction.

    python3 tests/outils/textes_neufs.py pcvr/scripts/a.gd pcvr/scripts/b.gd > /tmp/fr.json

Écrit une liste JSON des chaînes à traduire (dans l'ordre du fichier, sans doublon) : celles qui contiennent
une espace ou une lettre accentuée, sauf les chemins, les identifiants de choix (« q56:… ») et les
commentaires. On écrit ensuite deux listes alignées (anglais, espagnol) et on fusionne avec
tests/outils/textes_fusion.py. (V237)
"""
import json
import re
import sys
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
ECHAP = {"n": "\n", "t": "\t", "r": "\r"}
CHAINE = re.compile(r'"((?:[^"\\]|\\.)*)"')


def connus() -> set:
    d = json.loads((RACINE / "pcvr/data/langues/en.json").read_text(encoding="utf-8"))
    return set(d.get("textes", {}).keys()) | set(d.get("motifs", {}).keys())


def chaines(chemin: str) -> list:
    out = []
    for ligne in Path(chemin).read_text(encoding="utf-8").splitlines():
        code = ligne.split("##")[0] if ligne.lstrip().startswith("##") else ligne
        if code.lstrip().startswith("#"):
            continue
        for m in CHAINE.finditer(code):
            s = re.sub(r"\\(.)", lambda e: ECHAP.get(e.group(1), e.group(1)), m.group(1))
            if s.startswith(("res://", "q56:", "user://")) or "/" in s and " " not in s:
                continue
            if " " not in s and not re.search(r"[À-ÿ]", s):
                continue
            if not re.search(r"[A-Za-zÀ-ÿ]", s):
                continue
            out.append(s)
    return out


def main() -> None:
    deja = connus()
    vus = set()
    liste = []
    for f in sys.argv[1:]:
        for s in chaines(f):
            if s in deja or re.sub(r"%[+0-9]*(\.\d+)?[df]", "{n}", s.replace("%s", "{}")).replace("%%", "%") in deja or s in vus:
                continue
            vus.add(s)
            liste.append(s)
    print(json.dumps(liste, ensure_ascii=False, indent=1))
    print("%d textes à traduire" % len(liste), file=sys.stderr)


if __name__ == "__main__":
    main()
