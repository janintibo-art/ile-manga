## V277 : les concours de pêche de Grand-Ponton. La coupe ; le tableau à côté de l'étal ; Hameçon propose le
## concours du jour (« Le concours de pêche ? ») ; l'inscription (10 pièces), un seul par jour ; la cloche ; les
## prises du joueur comptent (à la ligne, ou au harpon le jour de la chasse sous-marine, pas l'inverse) ; les
## Ondins pêchent aussi ; le classement ; la fin : les prix, la coupe, le carnet ; quatrième : rien ; quitter
## Maréa abandonne ; la sauvegarde ; les textes traduits.
const NOM := "96_marea_concours"
const PE277 = preload("res://scripts/planete_v268/peche_marea.gd")


func _serie() -> void:
	var m277: Node3D = inventory_v28.make_model("coupe_peche")
	_ok(inventory_v28.ITEMS.has("coupe_peche") and m277 != null and m277.get_child_count() >= 5, "la coupe du concours : un objet, un modèle")
	if m277 != null:
		m277.free()

	var pl277: Node3D = planete_v222
	pl277.testeur_marea_v268(true)
	await _att(1.5)
	var jour0_277: int = int(temps_v56.day_count)
	temps_v56.set_hour(9.0)
	var ma277: Node3D = pl277.eau
	var co277: Node3D = ma277.concours
	_ok(co277 != null and co277._tableau != null and co277._texte.text.contains("Concours de Grand-Ponton"), "le tableau du concours, à côté de l'étal : « %s »" % (co277._texte.text.left(60) if co277 != null and co277._texte != null else ""))
	var ge277: Node3D = ma277.gens
	for i277 in range(60):
		if ge277.en_attente() == 0:
			break
		await _att(0.2)
	var spot277: Dictionary = ge277.spot("grand_ponton:peche_etal")
	_ok(co277._tableau.global_position.distance_to(spot277["pos"]) < 4.0, "le tableau est à %.1f m d'Hameçon" % co277._tableau.global_position.distance_to(spot277["pos"]))

	# --- le jour du plus gros poisson : on s'inscrit chez Hameçon
	temps_v56.day_count = 4000            # (4000 % 4 == 0 : « lourd »)
	_ok(co277.epreuve_du_jour() == "lourd", "aujourd'hui : le plus gros poisson")
	var ham277: Node3D = ge277.by_id.get("hamecon_ma", null)
	_ok(ham277 != null, "Hameçon est là")
	var f277: Vector3 = -ham277.global_transform.basis.z
	f277.y = 0.0
	place_player_v35(ham277.global_position + f277.normalized() * 1.5 + Vector3.UP * 0.1, -f277)
	await _att(0.6)
	inventory_v28.add("piece", 30)
	var p0_277: int = int(inventory_v28.count("piece"))
	_talk_v31(ham277)
	await _att(0.5)
	var ids277: Array = []
	for c277 in dialogue_v31.choices:
		ids277.append(str((c277 as Dictionary).get("id", "")))
	_ok("c277:menu" in ids277, "« Le concours de pêche ? » parmi les sujets d'Hameçon")
	_on_dialogue_choice_v31("c277:menu")
	await _att(0.5)
	var ids2_277: Array = []
	for c2_277 in dialogue_v31.choices:
		ids2_277.append(str((c2_277 as Dictionary).get("id", "")))
	_ok(str(dialogue_v31._text.text).contains("plus gros poisson") and "c277:inscription" in ids2_277, "elle présente l'épreuve du jour et propose l'inscription")
	_on_dialogue_choice_v31("c277:inscription")
	await _att(0.5)
	_ok(co277.etat == "attente" and int(inventory_v28.count("piece")) == p0_277 - 10, "inscrit : dix pièces, et l'on attend la cloche")
	_ok(co277.pourquoi_pas() != "", "pas deux inscriptions")
	_close_dialogue_v31()
	await _att(0.3)
	_ok(co277._cadre != null and co277._cadre.visible, "au PC, le cadre du concours en haut à droite")
	co277.temps = co277.ATTENTE - 0.05
	await _att(0.3)
	_ok(co277.etat == "en_cours", "la cloche sonne : c'est parti")

	# --- nos prises comptent (à la ligne) ; un poisson au harpon, non ; la botte, non plus
	fishing_v32.prise.emit("dorade", 2.4, "ligne")
	fishing_v32.prise.emit("sar", 0.8, "traine")
	fishing_v32.prise.emit("merou", 9.0, "harpon")
	fishing_v32.prise.emit("vieille_botte", 1.0, "ligne")
	_ok((co277.joueur["prises"] as Array).size() == 2 and absf(co277._score(co277.joueur) - 2.4) < 0.01, "à la ligne et à la traîne, ça compte (le plus gros : 2,4 kg) ; au harpon et la botte, non")
	# --- les Ondins pêchent aussi
	for r277 in co277.rivaux:
		r277["prochain"] = 0.0
	await _att(0.3)
	var pris277: int = 0
	for r2_277 in co277.rivaux:
		pris277 += (r2_277["prises"] as Array).size()
	_ok(co277.rivaux.size() == 3 and str(co277.rivaux[0]["nom"]) == "Mérou" and pris277 >= 1, "Mérou, Bigorneau et Amarre pêchent aussi (%d prises)" % pris277)
	var cl277: Array = co277.classement()
	var trie277: bool = true
	for k277 in range(cl277.size() - 1):
		if co277._score(cl277[k277]) < co277._score(cl277[k277 + 1]):
			trie277 = false
	_ok(trie277 and co277._texte.text.contains("Toi") and co277._texte.text.contains("Il reste"), "le tableau tient le classement et le temps")

	# --- la fin : premier, cent pièces, la coupe, le carnet
	for r3_277 in co277.rivaux:
		r3_277["prises"] = [["sar", 0.5]]
		r3_277["prochain"] = 999.0
	var p1_277: int = int(inventory_v28.count("piece"))
	var st0_277: Dictionary = (fishing_v32.stats.get("concours", {}) as Dictionary).duplicate()
	co277.temps = co277.DUREE - 0.05
	await _att(0.3)
	var st1_277: Dictionary = fishing_v32.stats.get("concours", {})
	_ok(co277.etat == "libre" and int(inventory_v28.count("piece")) == p1_277 + 100 and int(inventory_v28.count("coupe_peche")) == 1, "premier : cent pièces et la coupe")
	_ok(int(st1_277.get("joues", 0)) == int(st0_277.get("joues", 0)) + 1 and int(st1_277.get("gagnes", 0)) == int(st0_277.get("gagnes", 0)) + 1, "le carnet compte le concours joué et gagné")
	_ok(co277.dernier.size() == 4 and str(co277.dernier[0]["nom"]) == "Toi" and co277._texte.text.contains("Dernier concours"), "le tableau garde les résultats")
	_ok(not co277._cadre.visible, "le cadre se range")
	_ok(PE277.texte_carnet(self).contains("Concours"), "le carnet de pêche : les concours")

	# --- le lendemain (la chasse sous-marine) : au harpon seulement ; quatrième, rien
	temps_v56.day_count = 4003            # (4003 % 4 == 3 : « harpon »)
	_ok(co277.pourquoi_pas() == "" and co277.epreuve_du_jour() == "harpon", "le lendemain, un autre concours : la chasse sous-marine")
	co277.inscrire()
	co277.temps = co277.ATTENTE
	await _att(0.2)
	_ok(str(co277.rivaux[0]["nom"]) == "Perle", "Perle concourt à la chasse sous-marine")
	fishing_v32.prise.emit("dorade", 3.0, "ligne")
	fishing_v32.prise.emit("sar", 1.0, "harpon")
	_ok((co277.joueur["prises"] as Array).size() == 1, "ce jour-là, seul le harpon compte")
	for r4_277 in co277.rivaux:
		r4_277["prises"] = [["merou", 9.0]]
		r4_277["prochain"] = 999.0
	var p2_277: int = int(inventory_v28.count("piece"))
	co277.temps = co277.DUREE
	await _att(0.3)
	_ok(co277.etat == "libre" and int(inventory_v28.count("piece")) == p2_277 and int(inventory_v28.count("coupe_peche")) == 1, "quatrième : pas de prix (et une seule coupe)")

	# --- quitter Maréa abandonne
	temps_v56.day_count = 4005
	co277.inscrire()
	_ok(co277.etat == "attente", "un troisième concours")
	pl277.testeur_marea_v268(false)
	await _att(0.5)
	_ok(co277.etat == "libre", "quitter Maréa abandonne le concours")

	# --- la sauvegarde
	var sv277: Dictionary = fishing_v32.serialize()
	fishing_v32.load_data({})
	fishing_v32.load_data(sv277)
	_ok(int((fishing_v32.stats.get("concours", {}) as Dictionary).get("gagnes", 0)) == int(st1_277.get("gagnes", 0)), "la sauvegarde garde les concours")

	# --- les textes traduits
	var lg277 = load("res://scripts/langue_v104.gd")
	var sans277: Array = []
	for code277 in ["en", "es"]:
		lg277.choisir(code277, false)
		for t277 in [str(inventory_v28.ITEMS["coupe_peche"]["name"]), str(inventory_v28.ITEMS["coupe_peche"]["desc"]), "Le concours de pêche ?", "Je m'inscris (10 pièces).",
				"Concours de Grand-Ponton : le plus gros poisson", "Il reste 2:30", "1. Mérou — 2.4 kg", "La cloche sonne : le concours commence ! Cinq minutes : le plus d'espèces.",
				"Inscriptions chez Hameçon, de 7 h à 18 h", "Un concours par jour, pas plus : les poissons aussi ont besoin de souffler. Reviens demain."]:
			if lg277.t(t277) == t277:
				sans277.append("%s:%s" % [code277, t277.left(34)])
	lg277.choisir("fr", false)
	_ok(sans277.is_empty(), "les textes des concours sont traduits %s" % str(sans277.slice(0, 6)))
	temps_v56.day_count = jour0_277
