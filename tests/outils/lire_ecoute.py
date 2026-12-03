#!/usr/bin/env python3
"""Le bilan d'une séance au casque (V239) : lit les lignes ECOUTE du journal (journaux\\vr.txt) écrites par la
sonde (tests/memoire/outils/sonde_vr_ecoute.gd) et dit qui freine : la carte graphique ou le processeur.

    python3 tests/outils/lire_ecoute.py vr.txt [--csv SORTIE.csv]

- la séance en chiffres : images par seconde, temps de la carte graphique (médiane, pire 5 %), travail du
  processeur, triangles, appels de dessin ;
- la part des secondes où la carte dépasse le temps du casque (« la carte freine ») ;
- les endroits les plus lourds (par carré de 250 m, Ysmara à part) : où la carte met le plus de temps ;
- les moments de crise : les secondes à moins de la moitié des images voulues ;
- V240 : les à-coups (lignes ACCOUP) : combien, leur cause (processeur, physique, ni l'un ni l'autre), les
  tâches lourdes qui tournaient, les endroits ; et les grands moments (lignes MOMENT).
"""
import re
import statistics
import sys

L = re.compile(r"^ECOUTE (\d+) s : (\d+) i/s \(pire image ([\d.]+) ms\) ; travail du cœur principal ([\d.]+) ms.*?; (\d+) appels, (\d+) objets, (\d+) k triangles")
G = re.compile(r"carte graphique ([\d.]+) ms, rendu préparé ([\d.]+) ms, budget ([\d.]+) ms : ([a-zé ]+)")
P = re.compile(r"pos \((-?\d+), (-?\d+), (-?\d+)\)")
F = re.compile(r"fluidité ([a-zéè ]+?)( ;|$)")
A = re.compile(r"^ACCOUP (\d+) s : image de ([\d.]+) ms ; calculs ([\d.]+) ms, physique ([\d.]+) ms ; cause : (.*?) ; tâches lourdes : (.*?) ; pos")
AT = re.compile(r"^ACCOUP encore (\d+) autres")
TA = re.compile(r"([a-z_]+) ([\d.]+) ms")


def accoups(chemin, lieu_de):
    acc = []
    tus = 0
    moments = []
    for t in open(chemin, encoding="utf-8", errors="replace"):
        t = t.strip()
        m = A.search(t)
        if m:
            p = P.search(t)
            acc.append({"s": int(m.group(1)), "ms": float(m.group(2)), "calc": float(m.group(3)), "phys": float(m.group(4)),
                        "cause": m.group(5), "taches": m.group(6), "pos": tuple(int(v) for v in p.groups()) if p else (0, 0, 0)})
            continue
        m = AT.search(t)
        if m:
            tus += int(m.group(1))
            continue
        if t.startswith("MOMENT "):
            moments.append(t[7:])
    if not acc:
        print("\n(pas de ligne ACCOUP : sonde d'avant la V240)")
        return
    print("\nÀ-coups (images de plus d'une fois et demie le temps du casque) : %d détaillés, %d de plus non détaillés" % (len(acc), tus))
    causes = {}
    for a in acc:
        causes[a["cause"]] = causes.get(a["cause"], 0) + 1
    for c, nb in sorted(causes.items(), key=lambda x: -x[1]):
        print("  %4d  %s" % (nb, c))
    taches = {}
    for a in acc:
        for nom, ms in TA.findall(a["taches"]):
            v = taches.setdefault(nom, [0, 0.0])
            v[0] += 1
            v[1] = max(v[1], float(ms))
    if taches:
        print("Tâches lourdes présentes pendant un à-coup :")
        for nom, (nb, pire) in sorted(taches.items(), key=lambda x: -x[1][0]):
            print("  %-18s %4d fois (pire %.1f ms)" % (nom, nb, pire))
    zones = {}
    for a in acc:
        zones[lieu_de(*a["pos"])] = zones.get(lieu_de(*a["pos"]), 0) + 1
    print("Où :")
    for z, nb in sorted(zones.items(), key=lambda x: -x[1])[:8]:
        print("  %4d  %s" % (nb, z))
    pires = sorted(acc, key=lambda a: -a["ms"])[:8]
    print("Les pires :")
    for a in pires:
        print("  %4d s : %.0f ms (calculs %.1f, physique %.1f) %s ; %s" % (a["s"], a["ms"], a["calc"], a["phys"], a["taches"], lieu_de(*a["pos"])))
    if moments:
        print("Grands moments :")
        for m in moments:
            print("  " + m)


def lieu(x, y, z):
    if (x, y, z) == (0, 0, 0):
        return "pendant le chargement"
    if z > 5000:
        return "Ysmara (%d, %d)" % (round(x / 250) * 250, round((z - 8000) / 250) * 250)
    if y > 2000:
        return "en l'air (%d m)" % (round(y / 1000) * 1000)
    return "chez nous (%d, %d)" % (round(x / 250) * 250, round(z / 250) * 250)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 1
    lignes = []
    for t in open(sys.argv[1], encoding="utf-8", errors="replace"):
        m = L.search(t)
        if not m:
            continue
        g = G.search(t)
        p = P.search(t)
        f = F.search(t)
        lignes.append({
            "s": int(m.group(1)), "ips": int(m.group(2)), "pire": float(m.group(3)), "cpu": float(m.group(4)),
            "appels": int(m.group(5)), "tri": int(m.group(7)),
            "gpu": float(g.group(1)) if g else None, "prep": float(g.group(2)) if g else None,
            "budget": float(g.group(3)) if g else 13.9, "verdict": g.group(4).strip() if g else "",
            "pos": tuple(int(v) for v in p.groups()) if p else (0, 0, 0), "mode": f.group(1).strip() if f else "?"})
    if not lignes:
        print("aucune ligne ECOUTE dans", sys.argv[1])
        return 1
    n = len(lignes)
    ips = [l["ips"] for l in lignes]
    gpu = sorted(l["gpu"] for l in lignes if l["gpu"] is not None)
    cpu = [l["cpu"] for l in lignes]
    budget = statistics.median(l["budget"] for l in lignes)
    print("Séance : %d secondes mesurées, mode(s) %s" % (n, ", ".join(sorted({l["mode"] for l in lignes}))))
    print("Images par seconde : médiane %d (le casque en veut %d)" % (statistics.median(ips), round(1000 / budget)))
    print("Processeur (cœur principal) : %.1f ms par image en médiane" % statistics.median(cpu))
    if gpu:
        p95 = gpu[min(len(gpu) - 1, int(len(gpu) * 0.95))]
        freine = sum(1 for l in lignes if l["verdict"] == "la carte freine")
        print("Carte graphique : %.1f ms en médiane, %.1f ms au pire 5 %% (le casque accorde %.1f ms)" % (statistics.median(gpu), p95, budget))
        print("La carte freine %d %% du temps ; le processeur %d %%" % (100 * freine // n, 100 * sum(1 for l in lignes if l["verdict"] == "le processeur freine") // n))
        zones = {}
        for l in lignes:
            if l["gpu"] is None:
                continue
            zones.setdefault(lieu(*l["pos"]), []).append(l)
        print("\nLes endroits les plus lourds pour la carte (au moins 5 s passées) :")
        tri_z = sorted(((statistics.median(x["gpu"] for x in v), k, len(v), statistics.median(x["tri"] for x in v), statistics.median(x["ips"] for x in v)) for k, v in zones.items() if len(v) >= 5), reverse=True)
        for g, k, nb, tri, ip in tri_z[:8]:
            print("  %-28s carte %5.1f ms, %4d i/s, %6d k triangles (%d s)" % (k, g, ip, tri, nb))
    else:
        print("(pas de temps de carte graphique dans ce journal : sonde d'avant la V239)")
    crises = [l for l in lignes if l["ips"] < 1000 / budget / 2]
    print("\nMoments de crise (moins de la moitié des images) : %d s" % len(crises))
    for l in crises[:10]:
        print("  %4d s : %d i/s, pire image %.0f ms, processeur %.1f ms, carte %s, %s" % (l["s"], l["ips"], l["pire"], l["cpu"], ("%.1f ms" % l["gpu"]) if l["gpu"] is not None else "?", lieu(*l["pos"])))
    accoups(sys.argv[1], lieu)
    if "--csv" in sys.argv:
        out = sys.argv[sys.argv.index("--csv") + 1]
        with open(out, "w", encoding="utf-8") as f:
            f.write("s;ips;pire_ms;cpu_ms;gpu_ms;prep_ms;budget_ms;verdict;appels;k_triangles;x;y;z;mode\n")
            for l in lignes:
                f.write("%d;%d;%.1f;%.1f;%s;%s;%.1f;%s;%d;%d;%d;%d;%d;%s\n" % (l["s"], l["ips"], l["pire"], l["cpu"], l["gpu"], l["prep"], l["budget"], l["verdict"], l["appels"], l["tri"], *l["pos"], l["mode"]))
        print("\n", out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
