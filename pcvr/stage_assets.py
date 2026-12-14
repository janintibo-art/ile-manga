"""Prépare uniquement les vrais modèles déjà présents dans `www/` pour Godot.

L'archive de mise à jour reste minuscule : jamais de doublon des GLB dans Git.
Ce script s'exécute dans GitHub Actions avant import/export Godot.
"""
from __future__ import annotations

from pathlib import Path
import shutil
import sys

project = Path(__file__).resolve().parent
repo = project.parent
source = repo / "www" / "assets"
target = project / "assets"

selected = [
    "models/characters/hero.glb",
    "models/buildings/Maison.glb",
    "models/buildings/Petite_maison.glb",
    "models/buildings/Ile_flottante.glb",
    "models/props/Feu.glb",
    "models/props/Mur_de_son.glb",
    "models/props/Table_de_mixage.glb",
    "models/props/Distributeur_8_6.glb",
    "models/props/Corde.glb",
    "textures/pnj/habitant_sobre.png",
    "textures/ui/les_mondes_de_travers_logo.png",
    "textures/ui/les_mondes_de_travers_icon.png",
    "textures/ui/les_mondes_de_travers_icon.ico",
    "textures/ui/chargement_affiche.jpg",
    "textures/ui/chargement_v131.png",
    "textures/ui/saut_ysmara.jpg",
    "textures/ui/saut_marea.jpg",
    "textures/terrain/grass.jpg",
    "textures/terrain/sand.jpg",
    "textures/terrain/stone.jpg",
    "textures/water/water.jpg",
    "textures/terrain/grass_n.png",
    "textures/terrain/sand_n.png",
    "textures/terrain/stone_n.png",
    "textures/water/water_n.png",
    "textures/flora/leaves.png",
    "textures/flora/leaves_n.png",
    "textures/flora/bark.png",
    "textures/flora/bark_n.png",
    "textures/flora/flowers.png",
    "textures/flora/fern.png",
    "textures/terrain/rock.jpg",
    "textures/terrain/rock_n.png",
    "textures/doors/door_wood.png",
    "textures/doors/door_wood_n.png",
    "textures/doors/wood_plain.png",
    "textures/doors/plaster.png",
    "textures/doors/plaster_n.png",
    "textures/interior/floor.png",
    "textures/interior/floor_n.png",
    "textures/jungle/palm_frond.png",
    "textures/jungle/broadleaf.png",
    "textures/jungle/canopy_leaves.png",
    "textures/jungle/canopy_leaves_n.png",
    "textures/jungle/palm_trunk.png",
    "textures/jungle/thatch.png",
    "textures/jungle/jungle_soil.png",
    "textures/jungle/jungle_soil_n.png",
    "textures/jungle/jungle_moss.png",
    "textures/jungle/jungle_moss_n.png",
    "textures/jungle/jungle_rock.png",
    "textures/jungle/jungle_rock_n.png",
    "textures/items/pomme.png",
    "textures/items/champignon.png",
    "textures/items/baies.png",
    "textures/items/baton.png",
    "textures/items/caillou.png",
    "textures/items/coquillage.png",
    "textures/items/piece.png",
    "textures/items/boussole.png",
    "textures/items/canne_peche.png",
    "textures/items/sardine.png",
    "textures/items/maquereau.png",
    "textures/items/dorade.png",
    "textures/items/bar.png",
    "textures/items/poisson_perroquet.png",
    "textures/items/merou.png",
    "textures/items/poisson_lune.png",
    "textures/items/vieille_botte.png",
    "textures/items/pelle.png",
    "textures/items/hache.png",
    "textures/items/epee.png",
    "textures/items/buche.png",
    "textures/items/noix_coco.png",
    "textures/items/miel.png",
    "textures/items/perle.png",
    "textures/items/bague.png",
    "textures/items/rubis.png",
    "textures/items/piece_or.png",
    "textures/items/fragment_amulette.png",
    "textures/items/amulette_serpent.png",
    "textures/items/ecaille_naga.png",
    "textures/items/fiole_vide.png",
    "textures/items/eau_source.png",
    "textures/items/fleur_lune.png",
    "textures/items/graine_or.png",
    "textures/items/boussole_elfique.png",
    "textures/elfes/elfe_lyra.png",
    "textures/elfes/elfe_azur.png",
    "textures/elfes/elfe_pourpre.png",
    "textures/elfes/elfe_ivoire.png",
    "textures/elfes/elfe_crepuscule.png",
    "textures/items/potion_seve.png",
    "textures/items/tisane_lune.png",
    "textures/items/pain_miel.png",
    "textures/items/lanterne_fee.png",
    "textures/items/poussiere_fee.png",
    "textures/items/goutte_rosee.png",
    "textures/items/baguette_fee.png",
    "textures/items/eclat_cristal.png",
    "textures/items/nectar_fee.png",
    "textures/items/carte_naine.png",
    "textures/volcan/sable_noir.png",
    "textures/volcan/cendre.png",
    "textures/volcan/herbe_brulee.png",
    "textures/volcan/basalte.png",
    "textures/volcan/cendre_n.png",
    "textures/volcan/basalte_n.png",
    "textures/items/minerai_fer.png",
    "textures/items/obsidienne.png",
    "textures/items/champignon_braise.png",
    "textures/items/plume_corbeau.png",
    "textures/items/coeur_magma.png",
    "textures/items/rune_golem.png",
    "textures/items/epee_naine.png",
    "textures/items/ragout_nain.png",
    "textures/items/fromage_chevre.png",
    "textures/items/biere_naine.png",
    "textures/nains/nain_braise.png",
    "textures/nains/nain_suie.png",
    "textures/nains/nain_mousse.png",
    "textures/nains/nain_royal.png",
    "textures/temple/temple_wall.png",
    "textures/temple/temple_wall_n.png",
    "textures/temple/temple_floor.png",
    "textures/temple/temple_floor_n.png",
    "textures/temple/glyph_lune.png",
    "textures/temple/glyph_vague.png",
    "textures/temple/glyph_soleil.png",
    "textures/temple/glyph_serpent.png",
    "textures/temple/fresque.png",
    "textures/items/epee_bois.png",
    "textures/items/coeur_plein.png",
    "textures/items/coeur_moitie.png",
    "textures/items/coeur_vide.png",
    "textures/interior/ceiling.png",
    "textures/interior/ceiling_n.png",
    # V54 : Ventaile, l'île flottante, la Citadelle des Nuées
    "textures/aigle/plumage.png",
    "textures/aigle/plumage_n.png",
    "textures/aigle/tete.png",
    "textures/aigle/remige.png",
    "textures/aigle/couverture.png",
    "textures/aigle/rectrice.png",
    "textures/chateau/pierre_chateau.png",
    "textures/chateau/pierre_chateau_n.png",
    "textures/chateau/dalles_chateau.png",
    "textures/chateau/dalles_chateau_n.png",
    "textures/chateau/ardoise.png",
    "textures/chateau/ardoise_n.png",
    "textures/chateau/banniere.png",
    "textures/chateau/vitrail.png",
    "textures/chateau/tapis.png",
    "textures/chateau/livres.png",
    "textures/chateau/vitrail_comte.png",
    "textures/chateau/toile_peinte.png",
    "textures/chateau/portrait_comte.png",
    "textures/ciel/nuage.png",
    "textures/ciel/roche_ciel.png",
    "textures/ciel/roche_ciel_n.png",
    "textures/items/plume_ventaile.png",
    "textures/items/cristal_levant.png",
    "textures/items/cristal_couchant.png",
    "textures/items/couronne_nuees.png",
    "textures/items/epee_nuees.png",
    "textures/items/selle_aigle.png",
    # V55 : la mer, la vie sous-marine, l'Atlantide
    "textures/mer/sable_fond.png",
    "textures/mer/sable_fond_n.png",
    "textures/mer/roche_recif.png",
    "textures/mer/roche_recif_n.png",
    "textures/mer/caustiques.png",
    "textures/mer/algue.png",
    "textures/mer/herbier.png",
    "textures/mer/poissons.png",
    "textures/mer/bulle.png",
    "textures/mer/carapace.png",
    "textures/mer/epave_bois.png",
    "textures/mer/epave_bois_n.png",
    "textures/atlantide/marbre.png",
    "textures/atlantide/marbre_n.png",
    "textures/atlantide/mosaique.png",
    "textures/atlantide/mosaique_n.png",
    "textures/atlantide/cuivre_vert.png",
    "textures/atlantide/cuivre_vert_n.png",
    "textures/atlantide/frise.png",
    "textures/atlantide/frise_n.png",
    "textures/atlantide/fresque.png",
    "textures/pnj/atlante_turquoise.png",
    "textures/pnj/atlante_nacre.png",
    "textures/pnj/atlante_corail.png",
    "textures/pnj/atlante_abysse.png",
    "textures/items/masque_plongee.png",
    "textures/items/perle_lumiere.png",
    "textures/items/trident_marees.png",
    "textures/items/palmes_atlante.png",
    "textures/items/dent_requin.png",
    "textures/items/galette_algue.png",
]


GARDER_V158 = {"items", "portraits", "ui", "carte", "pixel90"}
DECOUPES_V158 = {
    "aigle/couverture", "aigle/rectrice", "aigle/remige",
    "azur/feuille_bougainvillier", "azur/feuille_cypres", "azur/feuille_laurier", "azur/feuille_olivier",
    "azur/feuille_pin", "azur/feuille_platane", "azur/balcon", "azur/filet",
    "chateau/vitrail", "chateau/vitrail_comte", "beau161/vitrail", "cliquetis/verriere", "cliquetis/cadran",
    "coeur/encre_lune", "coeur/rose_sceaux", "fees/fleurs_arbre", "fees/runes_porte",
    "flora/fern", "flora/flowers", "flora/leaves",
    "jungle/broadleaf", "jungle/canopy_leaves", "jungle/palm_frond", "jungle/thatch",
    "mer/algue", "mer/herbier", "mer/poissons", "mer/bulle", "tazira/canisse",
}


IMPORT_V64 = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality={hq}
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map={nm}
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def main() -> int:
    if not (repo / "pcvr" / "project.godot").exists() or not source.is_dir():
        print("Erreur: le script attend la racine réelle du dépôt ile-manga", file=sys.stderr)
        return 1

    for rel in selected:
        path = source / rel
        if not path.is_file() or path.stat().st_size < 1_024:
            print("Asset absent ou trop petit : " + str(path), file=sys.stderr)
            return 1

    for rel in selected:
        dest = target / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source / rel, dest)
        print(f"Asset Godot: {rel} ({dest.stat().st_size // 1024 // 1024} Mo)")
    # V49 : tous les sons (ambiances, émetteurs, sons ponctuels)
    sons = source / "sons"
    if sons.is_dir():
        for f in sorted(sons.rglob("*.ogg")):
            rel = f.relative_to(source)
            dest = target / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
        print(f"Sons Godot: {len(list(sons.rglob('*.ogg')))} fichiers")
    # V56 : Port-Azur (textures de la ville), la carte, les portraits, toutes les icônes d'objets
    # V58 : le royaume des fées et Yggdrasil (textures/fees)
    # V63 : la grande enquête et le donjon du Cœur-de-Pierre (textures/coeur)
    # V93 : la toile peinte de la Grande Scène de Larsen (textures/larsen)
    # V94 : les écrans et les enseignes au néon de Néopolis (textures/neo)
    # V159 : les matières du Bois-Doré, de la Montagne de Feu et de Forgefer (textures/beau159 ; les
    # réglages d'import : la passe V158, plus bas) ; V160 : le kit des métaux (textures/beau160) ;
    # V161 : la Citadelle des Nuées et l'Île des Géants (textures/beau161) ; V162 : l'Atlantide et la
    # jungle (textures/beau162) ; V163 : Port-Azur, la teuf de la plage, le royaume des fées
    # (textures/beau163) ; V164 : la Grande Île (textures/beau164) ; V165 : Arcanelle, la Balafre, les Trois Soleils (textures/beau165) ;
    # V166 : Pandémonia, Montjoie, Port-Boucan (textures/beau166) ; V169 : les images des maisons
    # d'Al Dente, de l'Île Crayonnée et de Sombreval (textures/beau169) ; V170 : les images des boutiques
    # (textures/beau170) ; V171 : les temples, les palais, les tours (textures/beau171) ; V173 : les tours
    # de la Citadelle, la tour de contrôle d'Astralys (textures/beau173) ; V174 : chez les Géants (la
    # maison des Grandpré, le Moulin de la Butte : textures/beau174) ; V175 : l'Arcade du Dragon-Pixel, les
    # bus peints de l'Île de Larsen (textures/beau175) ; V250 : dans les boutiques de Néopolis (textures/neo250 :
    # les étiquettes des produits, les affiches et les menus, les carreaux, les lattes, la faïence) ; V271 : les tableaux
    # et le tapis des maisons de Maréa (textures/marea)
    n56 = 0
    for folder in ("textures/azur", "textures/carte", "textures/portraits", "textures/items", "textures/fees", "textures/carene", "textures/tazira", "textures/cliquetis", "textures/ramure", "textures/coeur", "textures/maisons", "textures/moai", "textures/pixel90", "textures/larsen", "textures/neo", "textures/beau159", "textures/beau160", "textures/beau161", "textures/beau162", "textures/beau163", "textures/beau164", "textures/beau165", "textures/beau166", "textures/beau169", "textures/beau170", "textures/beau171", "textures/beau173", "textures/beau174", "textures/beau175", "textures/neo250", "textures/marea"):
        d = source / folder
        if not d.is_dir():
            continue
        for f in sorted(list(d.glob("*.png")) + list(d.glob("*.jpg"))):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            n56 += 1
    print(f"Textures V56: {n56} fichiers")
    # V90 : les peintures du Clan sont du pixel art : importées sans perte et sans flou (pas de mipmaps)
    px90 = target / "textures" / "pixel90"
    if px90.is_dir():
        for f in sorted(px90.glob("*.png")):
            imp = f.with_name(f.name + ".import")
            if not imp.is_file() or "compress/mode=0" not in imp.read_text():
                imp.write_text(IMPORT_V64.format(nm=0, hq="false").replace("compress/mode=2", "compress/mode=0").replace("mipmaps/generate=true", "mipmaps/generate=false"))
    # V64 : les vrais corps des habitants (formes, cheveux, vêtements) et leurs textures ;
    # les textures sont importées compressées avec mipmaps (sinon moirés et scintillement).
    n64 = 0
    corps = source / "models" / "pnj64"
    if corps.is_dir():
        for f in sorted(corps.rglob("*.bin")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            n64 += 1
    # V89 : la roche du souterrain du Grand Moaï (maillage taillé par tools/generate_souterrain_v89.py)
    # V90 : le relief et les modèles en petits cubes de l'Île Pixelithique (tools/generate_pixel_v90.py)
    # V114 : la roche des Strates et de la Fronde (tools/generate_strates_v114.py)
    # V115 : la roche de la Fosse d'Azur (tools/generate_fosse_v115.py)
    for m89 in (source / "models" / "moai89", source / "models" / "pixel90", source / "models" / "strates114", source / "models" / "dome115"):
        if not m89.is_dir():
            continue
        for f in sorted(m89.glob("*.bin")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            n64 += 1
    tex64 = source / "textures" / "pnj64"
    if tex64.is_dir():
        for f in sorted(tex64.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            normal = f.name.endswith("_n.png")
            hq = f.name.startswith(("yeux", "peau_masques", "peau_synth"))      # V95 : les joints fins des androïdes
            imp = dest.with_name(dest.name + ".import")
            if not imp.is_file() or "mipmaps/generate=true" not in imp.read_text():
                imp.write_text(IMPORT_V64.format(nm=1 if normal else 2, hq="true" if hq else "false"))
            n64 += 1
    print(f"Habitants V64: {n64} fichiers")
    # V66 : les objets qu'on casse et les coffres (bois, osier, terre cuite, fer) : importés
    # compressés avec mipmaps, comme les habitants (vus de près en VR, et de loin sans moiré).
    n66 = 0
    tex66 = source / "textures" / "objets"
    if tex66.is_dir():
        for f in sorted(tex66.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            if not imp.is_file() or "mipmaps/generate=true" not in imp.read_text():
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n66 += 1
    print(f"Objets V66: {n66} fichiers")
    # V67 : Arcanelle, l'île des sorciers (sols, murs, toits, vitraux, runes) : importés
    # compressés avec mipmaps, comme les objets V66.
    # Les sols (le shader du terrain lit le bleu des cartes de reliefs) : sans perte.
    n67 = 0
    tex67 = source / "textures" / "arcanelle"
    sols67 = {"galets", "tourbe", "lande", "bruyere", "schiste"}
    if tex67.is_dir():
        for f in sorted(tex67.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols67:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n67 += 1
    print(f"Arcanelle V67: {n67} fichiers")
    # V68 : l'Île de la Balafre, l'île des pirates (sols, bois, toiles, voiles, pavillons,
    # enseignes) : même règle que pour Arcanelle (les sols sans perte).
    n68 = 0
    tex68 = source / "textures" / "pirates"
    sols68 = {"sable", "terre", "sousbois", "basalte", "vase"}
    if tex68.is_dir():
        for f in sorted(tex68.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols68:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n68 += 1
    print(f"Balafre V68: {n68} fichiers")
    # V69 : l'Île des Trois Soleils (sols, pierres, enduits, fresques, symboles des énigmes) :
    # même règle (les sols sans perte ; les fresques et les symboles, des images nettes).
    n69 = 0
    tex69 = source / "textures" / "soleils"
    sols69 = {"herbe", "jungle", "sable", "limon", "roche", "dalles_soleil"}
    if tex69.is_dir():
        for f in sorted(tex69.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols69:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n69 += 1
    print(f"Trois Soleils V69: {n69} fichiers")
    # V70 : l'Île de Braise et Pandémonia, la cité des démons (sols volcaniques, pierres gothiques,
    # vitraux, fresques des Neuf Cercles, enseignes) : même règle (les sols sans perte).
    n70 = 0
    tex70 = source / "textures" / "braise"
    sols70 = {"mousse_braise", "cendre", "sable_noir", "basalte", "roche_volcan", "paves_basalte", "lave_croute", "soufre"}
    if tex70.is_dir():
        for f in sorted(tex70.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols70:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n70 += 1
    print(f"Braise V70: {n70} fichiers")
    # V71 : l'Île de Montjoie (sols de campagne, pavés, crépis, colombages, tuiles, enseignes,
    # affiches, pierres du donjon) : même règle (les sols sans perte).
    n71 = 0
    tex71 = source / "textures" / "montjoie"
    sols71 = {"prairie", "champ", "chemin", "sous_bois", "roche_crocs", "sable_lac", "paves", "dalles"}
    if tex71.is_dir():
        for f in sorted(tex71.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols71:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n71 += 1
    print(f"Montjoie V71: {n71} fichiers")
    # V142 : l'Île des Géants (feuilles de chou, peau de citrouille, cœur de tournesol, épis de blé,
    # nénuphars, feuilles de citrouille) : compressées avec mipmaps (vues de près comme de loin).
    n142 = 0
    tex142 = source / "textures" / "geants"
    if tex142.is_dir():
        for f in sorted(tex142.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n142 += 1
    print(f"Île des Géants V142: {n142} fichiers")
    # V112 : Hautefond, la cité-colonne (pierre blonde, ardoise bleue, dalles, enseignes, bannière)
    n112 = 0
    tex112 = source / "textures" / "hautefond"
    if tex112.is_dir():
        for f in sorted(tex112.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n112 += 1
    print(f"Hautefond V112: {n112} fichiers")
    # V113 : la Cité des Nuées (dalles claires, béton blanc, bois blond, façades vitrées, panneaux
    # solaires, nuages, enseignes) : les dalles du sol sans perte, comme les sols du Boucan.
    n113 = 0
    tex113 = source / "textures" / "nuees"
    sols113 = {"dalle_claire"}
    if tex113.is_dir():
        for f in sorted(tex113.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols113:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n113 += 1
    print(f"Nuées V113: {n113} fichiers")
    # V114 : les Strates et la Fronde (enseignes, bannière, fresques, plaques) : comme Hautefond.
    n114 = 0
    tex114 = source / "textures" / "strates"
    if tex114.is_dir():
        for f in sorted(tex114.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n114 += 1
    print(f"Strates V114: {n114} fichiers")
    # V115 : le Dôme d'Azur (le terrazzo des sols, les enseignes) : comme les Strates.
    n115 = 0
    tex115 = source / "textures" / "dome115"
    if tex115.is_dir():
        for f in sorted(tex115.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n115 += 1
    print(f"Dôme d'Azur V115: {n115} fichiers")
    # V156 : les matières des intérieurs de Néopolis (couleur et relief), compressées, avec mipmaps
    n156 = 0
    tex156 = source / "textures" / "neo156"
    if tex156.is_dir():
        for f in sorted(tex156.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="true"))
            n156 += 1
    print(f"Néopolis V156: {n156} fichiers")
    # V75 : l'Île du Boucan (sols de friche, briques, tôles, béton, fresques, graffitis, affiches,
    # enseignes, champignons, l'Usine Grise) : même règle (les sols du relief sans perte).
    n75 = 0
    tex75 = source / "textures" / "boucan"
    sols75 = {"herbe_seche", "gravier", "beton", "asphalte", "terre_noire", "galets", "mousse_spores", "sable_gris"}
    if tex75.is_dir():
        for f in sorted(tex75.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols75:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n75 += 1
    print(f"Boucan V75: {n75} fichiers")
    # V76 : Astralys, l'île flottante des Lumens (nacre, cristal, mousse et roche astrales, métal
    # lumen, hologrammes, enseignes, fresques) : même règle (les sols du relief sans perte).
    n76 = 0
    tex76 = source / "textures" / "astralys"
    sols76 = {"nacre", "cristal_sol", "mousse_astrale", "roche_astrale", "sable_stellaire", "herbe_lunaire"}
    if tex76.is_dir():
        for f in sorted(tex76.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
            imp = dest.with_name(dest.name + ".import")
            old = imp.read_text() if imp.is_file() else ""
            if f.stem.removesuffix("_n") in sols76:
                if "compress/mode=0" not in old or "compress/normal_map=0" not in old or "mipmaps/generate=true" not in old:
                    imp.write_text(IMPORT_V64.replace("compress/mode=2", "compress/mode=0").format(nm=0, hq="false"))
            elif "mipmaps/generate=true" not in old:
                imp.write_text(IMPORT_V64.format(nm=1 if f.name.endswith("_n.png") else 2, hq="false"))
            n76 += 1
    print(f"Astralys V76: {n76} fichiers")
    # Extension « Le Château d'Ombrelac » : ses textures (pierre de taille, pierre fine, dalles),
    # copiées telles quelles ; la règle V158 ci-dessous leur donne compression et mipmaps.
    ext_ch = source / "textures" / "ext_chateau"
    if ext_ch.is_dir():
        for f in sorted(ext_ch.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
        print(f"Château d'Ombrelac: {len(list(ext_ch.glob('*.png')))} textures")
    # Extension « Lunegarde » (Ysmara) : ses enseignes au néon, sa bannière, ses affiches, ses écrans.
    ext_lg = source / "textures" / "ext_lunegarde"
    if ext_lg.is_dir():
        for f in sorted(ext_lg.glob("*.png")):
            dest = target / f.relative_to(source)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dest)
        print(f"Lunegarde: {len(list(ext_lg.glob('*.png')))} textures")
    # V158 : toutes les autres textures du monde (importées par défaut sans perte et sans mipmaps :
    # scintillement et moiré au loin, mémoire vidéo pleine) : compressées, avec mipmaps. Les cartes
    # de relief (_n) en haute qualité (BPTC : les shaders du terrain lisent leurs trois canaux), les
    # sols partagés aussi. Restent comme avant : les images de l'interface (objets, portraits,
    # carte, ui), le pixel art du Clan, et les découpes fines (feuillages, plumes, filets, vitraux)
    # dont la transparence fondrait au loin.
    n158 = 0
    tex_dir = target / "textures"
    for f in sorted(list(tex_dir.rglob("*.png")) + list(tex_dir.rglob("*.jpg"))):
        rel = f.relative_to(tex_dir)
        if len(rel.parts) < 2 or rel.parts[0] in GARDER_V158 or f"{rel.parts[0]}/{f.stem}" in DECOUPES_V158:
            continue
        imp = f.with_name(f.name + ".import")
        old = imp.read_text() if imp.is_file() else ""
        if "mipmaps/generate=true" in old:
            continue
        hq = f.name.endswith("_n.png") or rel.parts[0] == "terrain"
        imp.write_text(IMPORT_V64.format(nm=2, hq="true" if hq else "false"))
        n158 += 1
    print(f"Textures du monde V158 (compressées, mipmaps): {n158} fichiers")
    # V56 : les polices du carnet (Lora, et DejaVu Sans pour les symboles ★ ⚓ ♥ ✓)
    fonts = source / "fonts"
    if fonts.is_dir():
        for f in sorted(fonts.iterdir()):
            if f.suffix in (".ttf", ".otf", ".txt"):
                dest = target / "fonts" / f.name
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(f, dest)
    print("Modèles et textures préparés pour Godot.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
