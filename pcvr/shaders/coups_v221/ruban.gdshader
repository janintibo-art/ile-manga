shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// V221 : le ruban d'énergie des coups d'arme — une seule matière pour l'entaille (là où le coup porte), la
// lame d'énergie du coup chargé, les bras de l'attaque tournoyante et la traînée de la lame. Partout le même
// dessin, celui d'un coup de pinceau : un fil vif d'un côté (blanc de chaleur), un corps de la couleur de
// l'âme de l'arme, qui s'assombrit et se déchire en filets de l'autre côté, et que le temps défait. Aucun
// trait droit, aucun cercle parfait : les filets suivent un bruit.
// Mélange ordinaire (pas additif) : en plein soleil sa couleur tient ; son fil, bien plus vif que le blanc,
// s'entoure d'une lueur.
//  forme 0 : une bande (UV.x le long de l'arc, UV.y du dedans (0) au fil (1)). « bras » = 0 : un croissant,
//            effilé aux deux bouts ; « bras » > 0 : un anneau fait de ce nombre de bras qui se poursuivent
//            en spirale (une tête pleine, une queue qui s'amincit vers le dedans) ;
//  forme 1 : l'entaille, sur un carré posé face au regard (UV.x dans le sens du coup) : un croissant fin
//            qui se dessine d'un trait, puis s'efface par où il a commencé ;
//  forme 2 : la traînée (UV.x : son âge, de 0 — à l'instant — à 1 ; UV.y : du fil de la lame (0) à sa base).
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform int forme = 0;
uniform vec3 couleur = vec3(0.66, 0.86, 1.0);
uniform vec3 profond = vec3(0.2, 0.5, 0.85);     // la même, plus saturée et plus sombre : la queue
uniform vec3 coeur = vec3(1.0, 1.0, 1.0);
uniform float t = 0.0;            // sa vie, de 0 à 1 (formes 0 et 1)
uniform float graine = 0.0;
uniform float bras = 0.0;         // forme 0
uniform float cambrure = 0.18;    // forme 1 : combien le croissant se cambre (son signe : de quel côté)
uniform float epaisseur = 0.18;   // forme 1
uniform float intensite = 1.0;
uniform float force = 1.0;

void fragment() {
	float u = UV.x;                // le long du ruban (là où courent les filets)
	float v = UV.y;                // en travers : 1 = le fil
	float larg = 1.0;              // la part de la bande occupée
	float bouts = 1.0;
	float fil_force = 1.0;
	float fil_large = 0.14;
	float defait = t;
	float vie = 1.0;
	float temps = t * 0.45;
	if (forme == 1) {
		float x = UV.x;
		float bosse = clamp(1.0 - (2.0 * x - 1.0) * (2.0 * x - 1.0), 0.0, 1.0);
		float tremble = (texture(bruit, vec2(x * 0.5 + graine, graine * 0.37)).r - 0.5) * 0.07;
		float sg = cambrure >= 0.0 ? 1.0 : -1.0;
		// le fil du croissant, puis son épaisseur du côté creux : nulle aux deux bouts, plus forte au
		// premier tiers (un coup de pinceau), et en pointe là où le trait avance encore
		float yo = 0.5 + cambrure * (bosse - 0.55) + tremble;
		float tete = smoothstep(0.0, 0.22, t) * 1.3;
		float pointe = 1.0 - smoothstep(tete - 0.3, tete, x);
		float ep = epaisseur * pow(bosse, 0.7) * mix(1.25, 0.7, x) * pointe;
		v = 1.0 - (yo - UV.y) * sg / max(ep, 0.0001);
		u = x * 0.8;
		// il se dessine d'un trait, puis s'efface par où il a commencé
		float trace = 1.0 - smoothstep(tete - 0.06, tete, x);
		float queue = smoothstep(0.3, 1.0, t) * 1.3;
		bouts = trace * smoothstep(queue - 0.4, queue, x);
		fil_large = 0.3;
		defait = smoothstep(0.2, 1.0, t);
		vie = 1.0 - smoothstep(0.85, 1.0, t);
		temps = 0.0;
	} else if (forme == 2) {
		float age = clamp(UV.x, 0.0, 1.0);
		v = 1.0 - UV.y;
		u = age * 0.55;
		bouts = pow(1.0 - age, 0.6) * smoothstep(0.0, 0.03, age);
		fil_force = pow(1.0 - age, 1.5);
		fil_large = 0.08;
		defait = age * 0.9;
		temps = TIME;
	} else {
		if (bras > 0.5) {
			// (le dedans traîne un peu : la tête de chaque bras est en biseau)
			float a = fract(u * bras + (1.0 - v) * 0.05);
			larg = pow(a, 0.75) * (1.0 - pow(smoothstep(0.8, 1.0, a), 2.0) * 0.999);
			bouts = smoothstep(0.0, 0.25, a);
			fil_force = smoothstep(0.1, 0.55, a);
			// en spirale : la queue est plus au-dedans que la tête
			v += (1.0 - a) * 0.34;
		} else {
			bouts = pow(max(sin(u * 3.14159), 0.0), 0.55);
		}
		vie = smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.62, 1.0, t));
	}
	float dans = step(0.0, v) * step(v, 1.0) * step(0.001, larg);
	v = clamp(v, 0.0, 1.0);
	dans *= step(1.0 - larg, v);
	float s = clamp((v - (1.0 - larg)) / max(larg, 0.0001), 0.0, 1.0) * dans;
	// des filets, longs dans le sens du ruban, qui filent vers l'arrière
	float f1 = texture(bruit, vec2(u + graine - temps * 0.8, v * 2.4 + graine * 0.31)).r;
	float f2 = texture(bruit, vec2(u * 3.0 - graine + temps * 0.35, v * 5.2 - graine * 0.17)).r;
	float filets = f1 * 0.62 + f2 * 0.38;
	// le corps : plein contre le fil, en lambeaux de l'autre côté ; le temps le défait
	float seuil = (1.0 - s) * 0.62 + defait * 0.6 - 0.12;
	float corps = smoothstep(seuil - 0.07, seuil + 0.07, filets) * dans;
	// le fil : vif, d'une épaisseur qui respire ; le temps le rompt lui aussi (il ne reste jamais un trait
	// fin et régulier à la fin : des éclats de fil, inégaux)
	float fil = smoothstep(1.0 - fil_large - 0.08, 1.0 - fil_large + 0.06, s + (f1 - 0.5) * 0.2) * dans * fil_force;
	fil *= smoothstep(defait * 1.1 - 0.32, defait * 1.1 - 0.12, f2 * 0.6 + f1 * 0.4);
	// tout au bord, il s'adoucit (pas d'arête dure) — sauf sur une bande, dont le fil est l'arête où ses
	// deux ailes se rejoignent : l'adoucir y laisserait une couture
	float bord = forme == 0 ? 1.0 : 1.0 - smoothstep(0.975, 1.0, s);
	vec3 col = mix(profond, couleur, smoothstep(0.15, 0.8, s)) * 1.25;
	col = mix(col, coeur * 3.2, fil);
	ALBEDO = col * intensite;
	ALPHA = clamp(max(fil, corps * mix(0.5, 0.95, s)) * bouts * bord * vie * force, 0.0, 1.0);
}
