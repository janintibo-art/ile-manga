shader_type spatial;
render_mode cull_back, depth_draw_opaque;

// V249 : la vitre d'une boutique de Néopolis, et la boutique derrière.
// La vitre est un simple rectangle posé sur la façade ; derrière, la boutique n'existe pas en vrai : on la
// calcule ici, pour chaque point de la vitre (le regard entre dans la pièce, on trouve le mur, le meuble, le
// sol ou le plafond qu'il touche, on le peint). Chaque œil voit donc la pièce sous son angle : au casque, elle
// a sa profondeur. Les meubles sont des boîtes (un comptoir, des rayons, des machines, des tables…) ; chaque
// métier a les siens et ses couleurs : neo/boutiques_v249.gd dit qui est qui.
// Ce que le maillage donne à chaque sommet :
//   UV    : le point de la pièce (x le long de la vitrine, de gauche à droite vu de la rue ; y depuis le sol), en m
//   UV2   : la largeur et la profondeur de la pièce (m)
//   COLOR : r le métier (0 à 25), g une graine (0 à 1), b les heures (bits 0-2), le rideau de fer (bit 3), la
//           porte (bit 4) ; a, sur la porte : le milieu de la porte (m, divisé par 16)
//   NORMAL : la façade, vers la rue
// Le jour, la boutique est éclairée mais plus sombre que la rue (comme dans la vie) ; la nuit, elle brille,
// si elle est ouverte. Fermée, elle est éteinte, ou son rideau de fer est baissé.

uniform float nuit : hint_range(0.0, 1.0) = 0.0;
uniform float heure = 15.0;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;

varying vec3 wpos;
varying vec3 wnrm;
varying flat int ty;
varying flat int bits;
varying flat float porte_x;
varying flat float graine;
varying vec2 dims;

const float HAUT = 3.2;

float h1(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
vec3 arc(float t) { return 0.5 + 0.5 * cos(6.2831 * (t + vec3(0.0, 0.33, 0.67))); }

bool ouvert(int prof, float h, float s) {
	float d = (s - 0.5) * 1.0;
	if (prof == 0) { return h > 8.0 + d && h < 20.0 + d; }
	if (prof == 1) { return h > 10.0 + d && h < 23.0 + d; }
	if (prof == 2) { return true; }
	if (prof == 3) { return h > 17.0 + d || h < 3.5 + d; }
	if (prof == 5) { return h > 6.5 + d && h < 19.5 + d; }
	return false;
}

// V250 : la largeur de la porte de chaque métier (boutiques_v249 : « porte »)
float largeur_porte(int t) {
	if (t == 0) { return 1.6; }
	if (t == 4 || t == 6 || t == 12 || t == 14) { return 1.4; }
	if (t == 5 || t == 17 || t == 20 || t == 23) { return 1.2; }
	if (t == 3) { return 1.1; }
	if (t == 11) { return 0.95; }
	return 1.0;
}

// Une boîte (un meuble) : si le regard la touche avant ce qu'on a déjà trouvé, on la retient
void bx(vec3 ro, vec3 ird, vec3 rd, vec3 a, vec3 b, int id, inout float tb, inout int ib, inout vec3 nb) {
	vec3 t1 = (a - ro) * ird;
	vec3 t2 = (b - ro) * ird;
	vec3 tn3 = min(t1, t2);
	vec3 tf3 = max(t1, t2);
	float tn = max(max(tn3.x, tn3.y), tn3.z);
	float tf = min(min(tf3.x, tf3.y), tf3.z);
	if (tn < tf && tn > 0.0 && tn < tb) {
		tb = tn;
		ib = id;
		if (tn == tn3.x) { nb = vec3(-sign(rd.x), 0.0, 0.0); }
		else if (tn == tn3.y) { nb = vec3(0.0, -sign(rd.y), 0.0); }
		else { nb = vec3(0.0, 0.0, -sign(rd.z)); }
	}
}

// Un cylindre dressé (de y0 à y1, centre c en x z) : un tabouret, une table ronde, un mannequin
void cy(vec3 ro, vec3 rd, vec2 c, float r, float y0, float y1, int id, inout float tb, inout int ib, inout vec3 nb) {
	vec2 o = ro.xz - c;
	vec2 d = rd.xz;
	float a = max(dot(d, d), 0.000001);
	float b = dot(o, d);
	float cc = dot(o, o) - r * r;
	float h = b * b - a * cc;
	if (h >= 0.0) {
		float t = (-b - sqrt(h)) / a;
		float y = ro.y + rd.y * t;
		if (t > 0.0 && t < tb && y > y0 && y < y1) {
			tb = t;
			ib = id;
			vec2 pn = (o + d * t) / r;
			nb = vec3(pn.x, 0.0, pn.y);
		}
	}
	if (rd.y < 0.0) {
		float tc = (y1 - ro.y) / rd.y;
		vec2 q = o + d * tc;
		if (tc > 0.0 && tc < tb && dot(q, q) < r * r) {
			tb = tc;
			ib = id;
			nb = vec3(0.0, 1.0, 0.0);
		}
	}
}

// Une boule (une tête, une lanterne)
void sp(vec3 ro, vec3 rd, vec3 c, float r, int id, inout float tb, inout int ib, inout vec3 nb) {
	vec3 o = ro - c;
	float b = dot(o, rd);
	float h = b * b - (dot(o, o) - r * r);
	if (h >= 0.0) {
		float t = -b - sqrt(h);
		if (t > 0.0 && t < tb) {
			tb = t;
			ib = id;
			nb = normalize(o + rd * t);
		}
	}
}

// Des rayons chargés : une planche tous les « pas » mètres, des produits de couleurs dessus
vec3 rayons(vec2 q, float pas, float s, vec3 fond, float vif) {
	float r = floor(q.y / pas);
	float fy = fract(q.y / pas);
	float planche = step(fy, 0.06);
	float lx = 0.12 + 0.2 * h1(r + s * 31.0);
	float c = floor(q.x / lx);
	float hp = h2(vec2(c, r) + s * 17.0);
	float haut = 0.45 + 0.45 * h1(c * 3.1 + r + s);
	float fx = fract(q.x / lx);
	float prod = step(0.08, fy) * step(fy, haut) * step(0.06, fx) * step(0.15, hp);
	// des emballages : une couleur douce, une étiquette plus claire au milieu
	vec3 pc = mix(vec3(0.78, 0.76, 0.72), arc(hp + s) * 0.8 + 0.1, vif * 0.65);
	pc = mix(pc, vec3(0.92, 0.9, 0.86), step(abs(fy / max(haut, 0.1) - 0.55), 0.12) * 0.6);
	pc *= 0.85 + 0.15 * smoothstep(0.0, 0.3, fx);
	vec3 rc = mix(fond, pc, prod);
	// l'ombre sous chaque planche
	rc *= 0.68 + 0.32 * smoothstep(0.06, 0.4, fy);
	return mix(rc, vec3(0.55, 0.55, 0.57), planche);
}

// Un bruit doux (pour le feuillage)
float vbruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Des livres : des dos de couleurs, serrés, sur des planches
vec3 livres(vec2 q, float s) {
	float r = floor(q.y / 0.38);
	float fy = fract(q.y / 0.38);
	float lx = 0.035 + 0.03 * h1(floor(q.x / 0.05) + r * 7.0 + s);
	float c = floor(q.x / 0.05);
	float hp = h2(vec2(c, r) + s);
	vec3 dos = mix(vec3(0.5, 0.15, 0.12), arc(hp * 0.7 + 0.05), 0.6) * (0.6 + 0.4 * hp);
	float haut = 0.6 + 0.3 * h1(c + r * 13.0);
	vec3 col = mix(vec3(0.3, 0.2, 0.13), dos, step(0.07, fy) * step(fy, haut));
	return mix(col, vec3(0.38, 0.26, 0.17), step(fy, 0.06));
}

// Des carreaux (sol, murs) : leur taille, deux couleurs, en damier ou non
vec3 carreaux(vec2 q, float t, vec3 a, vec3 b, float damier) {
	vec2 c = floor(q / t);
	vec2 f = fract(q / t);
	float joint = step(f.x, 0.04) + step(f.y, 0.04);
	float d = mod(c.x + c.y, 2.0);
	vec3 col = mix(a, mix(a, b, d), damier);
	col *= 0.94 + 0.06 * h2(c);
	return mix(col, col * 0.7, clamp(joint, 0.0, 1.0));
}

vec3 parquet(vec2 q) {
	float l = floor(q.x / 0.18);
	float o = h1(l) * 3.0;
	float p = floor((q.y + o) / 1.2);
	float v = h2(vec2(l, p));
	vec3 col = mix(vec3(0.42, 0.27, 0.15), vec3(0.62, 0.43, 0.26), v);
	col *= 0.9 + 0.1 * sin(q.y * 23.0 + v * 9.0);
	return col * (0.85 + 0.15 * step(0.04, fract(q.x / 0.18)));
}

vec3 beton(vec2 q) {
	float n = h2(floor(q * 6.0)) * 0.08 + h2(floor(q * 1.5)) * 0.06;
	return vec3(0.42, 0.42, 0.43) + n;
}

// Le plafond et ses lumières (style 0 : des rampes le long de la pièce ; 1 : des spots ; 2 : des boules ;
// 3 : sombre, des points de couleur) ; rend la couleur et, en .w, la lumière qu'il donne
vec4 plafond(vec2 q, int st, float s, float t, vec3 lum) {
	vec3 col = vec3(0.86, 0.86, 0.84);
	float e = 0.0;
	if (st == 0) {
		float r = step(abs(fract(q.x / 1.6) - 0.5), 0.05) * step(0.6, q.y);
		e = r * 3.0;
	} else if (st == 1) {
		vec2 g = fract(q / 1.2) - 0.5;
		e = step(length(g), 0.08) * 4.0;
	} else if (st == 2) {
		vec2 g = fract(q / vec2(1.4, 1.6)) - 0.5;
		e = smoothstep(0.2, 0.12, length(g)) * 2.5;
		col = vec3(0.3, 0.22, 0.16);
	} else {
		col = vec3(0.06, 0.05, 0.08);
		vec2 g = fract(q / 0.7) - 0.5;
		e = step(length(g), 0.05) * (0.5 + 0.5 * sin(t * 2.0 + h2(floor(q / 0.7)) * 6.28)) * 2.0;
	}
	return vec4(col, e);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	ty = int(round(COLOR.r * 255.0));
	bits = int(round(COLOR.b * 255.0));
	porte_x = COLOR.a * 16.0;
	graine = COLOR.g;
	dims = UV2;
}

void fragment() {
	vec3 n = normalize(wnrm);
	vec3 along = vec3(n.z, 0.0, -n.x);
	vec3 rdw = normalize(wpos - CAMERA_POSITION_WORLD);
	vec3 rd = vec3(dot(rdw, along), rdw.y, max(dot(rdw, -n), 0.02));
	rd = normalize(rd);
	float W = max(dims.x, 0.5);
	float D = max(dims.y, 1.0);
	vec3 ro = vec3(UV.x, UV.y, 0.0);
	float s = graine;
	int prof = bits & 7;
	bool rideau = ((bits >> 3) & 1) == 1;
	bool porte = ((bits >> 4) & 1) == 1;
	float T = TIME;
	bool ouv = ouvert(prof, heure, s) && ty != 22 && ty != 23;

	// --- la pièce : où le regard sort-il de la boîte ?
	vec3 rds = vec3(abs(rd.x) < 0.00001 ? 0.00001 : rd.x, abs(rd.y) < 0.00001 ? 0.00001 : rd.y, rd.z);
	vec3 ird = 1.0 / rds;
	float tx = rd.x > 0.0 ? (W - ro.x) / rd.x : -ro.x / min(rd.x, -0.00001);
	float ty2 = rd.y > 0.0 ? (HAUT - ro.y) / rd.y : -ro.y / min(rd.y, -0.00001);
	float tz = D / rd.z;
	float tb = min(min(tx, ty2), tz);
	int ib = tb == tz ? 0 : (tb == tx ? (rd.x > 0.0 ? 2 : 1) : (rd.y > 0.0 ? 4 : 3));
	vec3 nb = ib == 0 ? vec3(0.0, 0.0, -1.0) : (ib == 1 ? vec3(1.0, 0.0, 0.0) : (ib == 2 ? vec3(-1.0, 0.0, 0.0) : (ib == 3 ? vec3(0.0, 1.0, 0.0) : vec3(0.0, -1.0, 0.0))));

	// --- les meubles du métier (V250 : les mêmes qu'en vrai, dedans : neo/boutiques_metiers_v250, aux mêmes
	// formules ; la boutique est « retournée » quand sa porte est à droite : la porte toujours à gauche)
	float pxs = porte_x;
	bool mir = abs(pxs - W * 0.5) >= 0.3 && pxs > W * 0.5;
	if (mir) { ro.x = W - ro.x; rd.x = -rd.x; ird.x = -ird.x; }
	float px = mir ? W - pxs : pxs;
	float pw = min(largeur_porte(ty), max(W - 1.1, 0.9));
	float xr = px + pw * 0.5 + 0.45;
	if (ty == 0) {
		if (W >= 3.9) {
			bx(ro, ird, rd, vec3(W - 1.32, 0.0, 0.95), vec3(W - 0.78, 0.96, 2.85), 14, tb, ib, nb);
			bx(ro, ird, rd, vec3(W - 0.42, 0.0, 0.9), vec3(W - 0.02, 2.0, 2.9), 13, tb, ib, nb);
			for (int k = 0; k < 5; k++) {
				float x = xr + 0.3 + float(k) * 1.55;
				if (x + 0.3 < W - 1.32 - 0.85) { bx(ro, ird, rd, vec3(x - 0.3, 0.0, 1.75), vec3(x + 0.3, 1.45, D - 1.7), 10 + k % 3, tb, ib, nb); }
			}
			float b0 = max(xr, 0.25);
			float b1 = W - 1.45;
			if (b1 - b0 > 1.1) {
				bx(ro, ird, rd, vec3(b0, 1.04, 0.05), vec3(b1, 1.08, 0.48), 15, tb, ib, nb);
				int ns = int((b1 - b0) / 0.7);
				for (int k = 0; k < 10; k++) {
					if (k < ns) {
						float xs = b0 + (float(k) + 0.5) * (b1 - b0) / float(ns);
						cy(ro, rd, vec2(xs, 0.82), 0.18, 0.67, 0.74, 15, tb, ib, nb);
						cy(ro, rd, vec2(xs, 0.82), 0.025, 0.0, 0.67, 15, tb, ib, nb);
					}
				}
			}
		} else {
			bx(ro, ird, rd, vec3(0.35, 0.0, D - 2.4), vec3(0.85, 0.96, D - 1.0), 14, tb, ib, nb);
			bx(ro, ird, rd, vec3(W - 0.42, 0.0, 1.5), vec3(W - 0.02, 1.7, D - 0.9), 13, tb, ib, nb);
		}
		if (D - 0.95 - 1.7 > 0.8) { bx(ro, ird, rd, vec3(0.0, 0.0, 1.7), vec3(0.36, 1.5, min(D - 0.95, 3.6)), 12, tb, ib, nb); }
	} else if (ty == 1) {
		bx(ro, ird, rd, vec3(0.25, 0.0, D - 0.72), vec3(W - 0.25, 0.93, D - 0.05), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.25, 0.95, D - 0.72), vec3(W - 0.25, 1.88, D - 0.05), 11, tb, ib, nb);
		float bx0 = max(xr, W * 0.3);
		float bx1 = min(W - 1.0, W * 0.75);
		if (bx1 - bx0 > 0.9) { bx(ro, ird, rd, vec3(bx0, 0.0, 1.65), vec3(bx1, 0.47, 2.05), 12, tb, ib, nb); }
		if (W - 0.6 > xr) { bx(ro, ird, rd, vec3(W - 0.6, 0.0, 1.4), vec3(W - 0.05, 0.92, D - 1.0), 13, tb, ib, nb); }
		if (D - 1.0 > 2.4) { bx(ro, ird, rd, vec3(0.05, 0.0, D - 1.55), vec3(0.8, 1.85, D - 0.85), 14, tb, ib, nb); }
	} else if (ty == 2 || ty == 24) {
		float zc = D * 0.5;
		bx(ro, ird, rd, vec3(0.15, 0.0, zc - 0.08), vec3(W - 0.15, 1.0, zc + 0.55), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.2, 1.0, zc + 0.4), vec3(W - 0.2, 1.22, zc + 0.48), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.2, 0.0, D - 0.65), vec3(W - 0.2, 0.9, D - 0.05), 12, tb, ib, nb);
		for (int k = 0; k < 3; k++) {
			sp(ro, rd, vec3(W * (0.25 + 0.25 * float(k)), 2.65, zc - 1.0), 0.17, 16, tb, ib, nb);
		}
		int ns = int(clamp(floor((W - 0.6) / 0.8), 1.0, 6.0));
		for (int k = 0; k < 6; k++) {
			float x = 0.6 + float(k) * 0.8;
			if (k < ns && x <= W - 0.4) {
				cy(ro, rd, vec2(x, zc - 0.4), 0.18, 0.61, 0.68, 11, tb, ib, nb);
				cy(ro, rd, vec2(x, zc - 0.4), 0.025, 0.0, 0.61, 15, tb, ib, nb);
			}
		}
		if (W - 0.75 > xr && zc - 0.9 > 0.95) { bx(ro, ird, rd, vec3(W - 0.72, 0.0, 0.25), vec3(W - 0.12, 1.7, 0.75), 14, tb, ib, nb); }
	} else if (ty == 3) {
		bx(ro, ird, rd, vec3(W - 0.9, 0.0, 0.6), vec3(W, 0.8, D - 0.6), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(W - 0.5, 0.8, 0.6), vec3(W, 1.4, D - 0.6), 11, tb, ib, nb);
		float tx0 = max(W * 0.36, xr + 0.2);
		float tx1 = min(W * 0.68, W - 1.6);
		if (tx1 - tx0 > 0.6) { bx(ro, ird, rd, vec3(tx0, 0.0, 1.6), vec3(tx1, 0.85, 2.6), 12, tb, ib, nb); }
		float cx1 = W - 1.2;
		float cx0 = max(0.6, cx1 - 2.0);
		if (cx1 - cx0 > 0.8) { bx(ro, ird, rd, vec3(cx0, 0.0, D - 1.35), vec3(cx1, 0.95, D - 0.8), 13, tb, ib, nb); }
	} else if (ty == 4) {
		bx(ro, ird, rd, vec3(0.8, 0.0, D - 1.6), vec3(W - 0.8, 1.02, D - 1.0), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.3, 0.0, D - 0.42), vec3(W - 0.3, 2.4, D - 0.02), 12, tb, ib, nb);
		if (W > 4.0) {
			float xg = max(W * 0.5, xr + 0.35);
			if (xg + 0.3 < W - 0.4) { bx(ro, ird, rd, vec3(xg - 0.3, 0.0, 1.6), vec3(xg + 0.3, 1.35, D - 2.2), 11, tb, ib, nb); }
		}
		bx(ro, ird, rd, vec3(0.1, 0.0, 1.7), vec3(0.5, 1.25, 2.1), 13, tb, ib, nb);
	} else if (ty == 5) {
		float x0 = max(W * 0.12, xr);
		if (W * 0.44 - x0 >= 0.6) { bx(ro, ird, rd, vec3(x0, 0.0, 1.6), vec3(W * 0.44, 0.9, 2.8), 10, tb, ib, nb); }
		bx(ro, ird, rd, vec3(W * 0.56, 0.0, 1.6), vec3(W * 0.88, 0.9, 2.8), 11, tb, ib, nb);
		bx(ro, ird, rd, vec3(max(W * 0.5, xr), 0.0, D - 1.5), vec3(W - 0.3, 0.98, D - 0.95), 12, tb, ib, nb);
		if (D - 1.7 > 1.8) { bx(ro, ird, rd, vec3(W - 0.4, 0.0, 0.8), vec3(W - 0.02, 2.0, D - 1.7), 13, tb, ib, nb); }
		if (D - 1.6 > 2.6) { bx(ro, ird, rd, vec3(0.0, 0.0, 1.6), vec3(0.4, 2.0, D - 1.6), 13, tb, ib, nb); }
	} else if (ty == 6) {
		// les estrades de la vitrine (de part et d'autre de la porte), leurs mannequins tournés vers la rue
		float p0 = px - pw * 0.5 - 0.35;
		float p1 = px + pw * 0.5 + 0.35;
		for (int c = 0; c < 2; c++) {
			float x0 = c == 0 ? 0.15 : p1;
			float x1 = c == 0 ? p0 : W - 0.15;
			if (x1 - x0 >= 0.7) {
				bx(ro, ird, rd, vec3(x0, 0.0, 0.3), vec3(x1, 0.22, 1.2), 14, tb, ib, nb);
				int nm = int(clamp(floor((x1 - x0) / 0.8), 1.0, 3.0));
				for (int k = 0; k < 3; k++) {
					if (k < nm) {
						float x = x0 + (float(k) + 0.5) * (x1 - x0) / float(nm);
						float z = 0.75;
						bool robe = h1(s * 13.0 + float(k + c * 3)) > 0.45;
						if (robe) { cy(ro, rd, vec2(x, z), 0.24, 0.49, 1.17, 10 + k, tb, ib, nb); }
						else {
							cy(ro, rd, vec2(x - 0.07, z), 0.07, 0.49, 1.17, 10 + k, tb, ib, nb);
							cy(ro, rd, vec2(x + 0.07, z), 0.07, 0.49, 1.17, 10 + k, tb, ib, nb);
						}
						cy(ro, rd, vec2(x, z), 0.16, 1.17, 1.75, 10 + k, tb, ib, nb);
						cy(ro, rd, vec2(x, z), 0.045, 1.75, 1.85, 13, tb, ib, nb);
						sp(ro, rd, vec3(x, 1.94, z), 0.1, 13, tb, ib, nb);
					}
				}
			}
		}
		if (D - 1.4 - 1.7 >= 0.8) {
			bx(ro, ird, rd, vec3(0.1, 0.75, 1.7), vec3(0.6, 1.6, D - 1.4), 15, tb, ib, nb);
			bx(ro, ird, rd, vec3(W - 0.6, 0.75, 1.7), vec3(W - 0.1, 1.6, D - 1.4), 15, tb, ib, nb);
		}
		bx(ro, ird, rd, vec3(W - 1.8, 0.0, D - 1.0), vec3(W - 0.5, 0.98, D - 0.5), 14, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.1, 0.0, D - 1.2), vec3(1.2, 2.3, D - 1.14), 12, tb, ib, nb);
	} else if (ty == 7) {
		float cx0 = max(W - 2.4, xr);
		bx(ro, ird, rd, vec3(cx0, 0.0, D - 1.5), vec3(W - 0.2, 1.04, D - 0.9), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(W - 1.45, 1.04, D - 1.35), vec3(W - 0.9, 1.48, D - 1.0), 11, tb, ib, nb);
		for (int r = 0; r < 2; r++) {
			float zt = r == 0 ? 0.8 : 2.3;
			if (zt + 0.9 <= D - 1.6) {
				float xm = zt < D - 2.4 ? W - 0.3 : cx0 - 0.3;
				for (int k = 0; k < 7; k++) {
					float x = (r == 0 ? xr + 0.55 : 0.85) + float(k) * 1.45;
					if (x + 0.55 < xm) {
						cy(ro, rd, vec2(x, zt), 0.34, 0.72, 0.76, 12, tb, ib, nb);
						cy(ro, rd, vec2(x, zt), 0.035, 0.0, 0.72, 13, tb, ib, nb);
						for (int j = -1; j <= 1; j += 2) {
							bx(ro, ird, rd, vec3(x + 0.52 * float(j) - 0.22, 0.0, zt - 0.21), vec3(x + 0.52 * float(j) + 0.22, 0.48, zt + 0.21), 13, tb, ib, nb);
						}
					}
				}
			}
		}
	} else if (ty == 8) {
		bx(ro, ird, rd, vec3(0.4, 0.0, D - 1.8), vec3(W - 0.9, 1.23, D - 1.1), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.3, 0.0, D - 0.5), vec3(W - 0.3, 2.1, D - 0.05), 11, tb, ib, nb);
		if (W - 0.8 > xr + 0.6) { cy(ro, rd, vec2(W - 0.75, 1.0), 0.35, 0.0, 0.8, 12, tb, ib, nb); }
	} else if (ty == 9 || ty == 19) {
		bx(ro, ird, rd, vec3(0.3, 0.0, D - 1.4), vec3(W - 0.3, 1.04, D - 0.9), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.3, 0.0, D - 0.55), vec3(W - 0.3, 0.92, D - 0.05), 11, tb, ib, nb);
		float b0 = max(xr, 0.2);
		float b1 = W - 0.2;
		if (b1 - b0 > 1.0) {
			bx(ro, ird, rd, vec3(b0, 1.04, 0.05), vec3(b1, 1.08, 0.45), 12, tb, ib, nb);
			int ns = int((b1 - b0) / 0.65);
			for (int k = 0; k < 12; k++) {
				if (k < ns) {
					float xs = b0 + (float(k) + 0.5) * (b1 - b0) / float(ns);
					cy(ro, rd, vec2(xs, 0.8), 0.18, 0.67, 0.74, 13, tb, ib, nb);
					cy(ro, rd, vec2(xs, 0.8), 0.025, 0.0, 0.67, 15, tb, ib, nb);
				}
			}
		}
	} else if (ty == 10) {
		bx(ro, ird, rd, vec3(W - 0.38, 0.0, 0.3), vec3(W - 0.02, 2.5, D - 0.05), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.0, 0.0, 1.5), vec3(0.38, 2.5, D - 0.05), 11, tb, ib, nb);
		float tx0 = max(W * 0.3, xr - 0.2);
		if (W * 0.7 - tx0 > 0.7 && W > 3.6) { bx(ro, ird, rd, vec3(tx0, 0.0, 1.65), vec3(W * 0.7, 0.8, 2.55), 12, tb, ib, nb); }
		float cx0 = max(0.6, W - 2.2);
		if (W - 0.45 - cx0 > 0.8) { bx(ro, ird, rd, vec3(cx0, 0.0, D - 1.3), vec3(W - 0.45, 0.95, D - 0.8), 13, tb, ib, nb); }
	} else if (ty == 11) {
		float fx = max(W * 0.4, xr);
		bx(ro, ird, rd, vec3(fx, 0.0, 2.0), vec3(fx + 0.65, 0.7, 3.6), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(fx - 0.6, 0.0, 2.6), vec3(fx - 0.15, 0.8, 3.0), 11, tb, ib, nb);
		if (W - 1.4 > xr) { bx(ro, ird, rd, vec3(W - 1.4, 0.0, 0.8), vec3(W - 0.2, 1.02, 1.3), 11, tb, ib, nb); }
		if (D - 1.0 > 2.2) { bx(ro, ird, rd, vec3(0.1, 0.0, 1.65), vec3(0.82, 0.86, 3.15), 10, tb, ib, nb); }
	} else if (ty == 12) {
		bx(ro, ird, rd, vec3(0.25, 0.0, D - 1.05), vec3(W - 0.25, 0.94, D - 0.28), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(W * 0.5 - 0.14, 0.94, D - 0.79), vec3(W * 0.5 + 0.14, 1.5, D - 0.51), 11, tb, ib, nb);
		if (D - 1.5 > 1.6) { bx(ro, ird, rd, vec3(W - 0.48, 0.0, 0.9), vec3(W - 0.02, 2.1, D - 1.5), 12, tb, ib, nb); }
		for (int k = 0; k < 2; k++) {
			float z = 1.8 + float(k) * 0.85;
			if (z < D - 1.4) { bx(ro, ird, rd, vec3(0.3, 0.0, z - 0.2), vec3(0.6, 1.0, z + 0.2), 11, tb, ib, nb); }
		}
		if (W - 1.5 > xr) { bx(ro, ird, rd, vec3(W - 1.5, 0.0, 0.9), vec3(W - 0.55, 1.0, 1.4), 10, tb, ib, nb); }
	} else if (ty == 13) {
		bx(ro, ird, rd, vec3(W - 0.45, 0.0, 0.5), vec3(W - 0.02, 2.0, D - 0.05), 10, tb, ib, nb);
		if (D - 1.3 - 1.5 > 1.0) { bx(ro, ird, rd, vec3(0.0, 0.0, 1.5), vec3(0.45, 2.0, D - 1.3), 11, tb, ib, nb); }
		if (W > 3.5) {
			float xg = max(W * 0.5, xr + 0.4);
			if (xg + 0.45 < W - 0.9) { bx(ro, ird, rd, vec3(xg - 0.45, 0.0, 1.3), vec3(xg + 0.45, 0.75, D - 1.4), 12, tb, ib, nb); }
		}
		bx(ro, ird, rd, vec3(0.6, 0.0, D - 1.2), vec3(min(2.4, W - 1.0), 0.95, D - 0.65), 13, tb, ib, nb);
	} else if (ty == 14) {
		for (int r = 0; r < 2; r++) {
			float zl = r == 0 ? 1.8 : 3.6;
			if (zl + 0.6 <= D - 0.3) {
				float x0 = max(0.35, r == 0 ? xr : 0.35);
				float n = floor((W - 0.3 - 0.62 - x0) / 0.7) + 1.0;
				if (n >= 1.0) { bx(ro, ird, rd, vec3(x0, 0.0, zl - 0.25), vec3(x0 + (n - 1.0) * 0.7 + 0.62, 1.93, zl + 0.35), 10 + r, tb, ib, nb); }
			}
		}
		if (W - 0.8 > xr) { bx(ro, ird, rd, vec3(W - 0.75, 0.0, 0.4), vec3(W - 0.2, 1.65, 0.85), 12, tb, ib, nb); }
	} else if (ty == 15) {
		if (W - 1.8 > xr) { bx(ro, ird, rd, vec3(W - 1.8, 0.0, 0.9), vec3(W - 0.3, 1.04, 1.4), 10, tb, ib, nb); }
		bx(ro, ird, rd, vec3(W * 0.5 - 0.75, 0.0, D - 0.86), vec3(W * 0.5 + 0.75, 0.86, D - 0.14), 11, tb, ib, nb);
	} else if (ty == 16) {
		float x0 = 0.8;
		float x1 = W - 0.8;
		if (x1 - x0 < 1.6) { x0 = 0.5; x1 = W - 0.5; }
		float z0 = 1.6;
		float z1 = D - 1.2;
		bx(ro, ird, rd, vec3(x0 - 0.05, 0.0, z0 - 0.05), vec3(x1 + 0.05, 0.95, z1 + 0.05), 10, tb, ib, nb);
		for (int k = 0; k < 16; k++) {
			float x = x0 + 0.3 + float(k) * 0.62;
			if (x < x1 - 0.2 && x > xr - 0.2) {
				cy(ro, rd, vec2(x, z0 - 0.42), 0.18, 0.61, 0.68, 11, tb, ib, nb);
				cy(ro, rd, vec2(x, z0 - 0.42), 0.025, 0.0, 0.61, 15, tb, ib, nb);
			}
		}
		for (int k = 0; k < 2; k++) {
			sp(ro, rd, vec3(W * (0.3 + 0.4 * float(k)), 2.6, z0 - 0.9), 0.15, 17, tb, ib, nb);
		}
	} else if (ty == 17) {
		int nb2 = W > 4.6 ? 2 : 1;
		for (int k = 0; k < 2; k++) {
			if (k < nb2) {
				float x = nb2 == 2 ? W * (0.3 + 0.4 * float(k)) : W * 0.6;
				bx(ro, ird, rd, vec3(x - 0.6, 0.0, 2.1), vec3(x + 0.6, 0.75, 2.8), 10, tb, ib, nb);
				bx(ro, ird, rd, vec3(x - 0.25, 0.75, 2.6), vec3(x + 0.25, 1.08, 2.63), 12, tb, ib, nb);
			}
		}
		bx(ro, ird, rd, vec3(W - 0.5, 0.0, D - 1.0), vec3(W - 0.1, 1.5, D - 0.6), 11, tb, ib, nb);
	} else if (ty == 18) {
		int nc = int(clamp(floor((W - 0.4) / 1.3), 1.0, 4.0));
		for (int k = 0; k < 4; k++) {
			float x = 0.9 + float(k) * 1.3;
			if (k < nc && x <= W - 0.5) {
				bx(ro, ird, rd, vec3(x - 0.28, 0.0, D - 1.88), vec3(x + 0.28, 1.13, D - 1.32), 10, tb, ib, nb);
				bx(ro, ird, rd, vec3(x - 0.45, 0.85, D - 0.3), vec3(x + 0.45, 0.88, D - 0.05), 12, tb, ib, nb);
			}
		}
		if (W - 1.6 > xr) { bx(ro, ird, rd, vec3(W - 1.6, 0.0, 0.55), vec3(W - 0.2, 0.47, 0.95), 11, tb, ib, nb); }
	} else if (ty == 20) {
		float z0 = 2.0;
		float z1 = 2.9;
		if (z1 > D - 1.4) { z0 = D - 2.6; z1 = D - 1.7; }
		bx(ro, ird, rd, vec3(0.3, 0.0, z0), vec3(W - 0.95, 1.0, z1), 10, tb, ib, nb);
		bx(ro, ird, rd, vec3(0.3, 0.0, D - 0.6), vec3(W - 0.3, 0.9, D - 0.05), 11, tb, ib, nb);
	} else if (ty == 21) {
		for (int k = 0; k < 2; k++) {
			float z = k == 0 ? 1.6 : 3.4;
			if (z + 0.7 <= D - 0.4) {
				bx(ro, ird, rd, vec3(0.3, 0.0, z), vec3(W - 0.3, 0.76, z + 0.7), 10, tb, ib, nb);
				bx(ro, ird, rd, vec3(0.3, 0.76, z + 0.495), vec3(W - 0.3, 1.14, z + 0.53), 12, tb, ib, nb);
			}
		}
		if (W - 1.5 > xr) { bx(ro, ird, rd, vec3(W - 1.5, 0.0, 0.55), vec3(W - 0.25, 1.0, 1.0), 11, tb, ib, nb); }
	} else if (ty == 22) {
		bx(ro, ird, rd, vec3(W * 0.6 - 0.25, 0.0, D - 1.25), vec3(W * 0.6 + 0.25, 1.75, D - 1.05), 10, tb, ib, nb);
		if (W > 3.4 && D > 3.6) {
			float x = max(xr + 0.6, W * 0.35);
			bx(ro, ird, rd, vec3(x - 0.7, 0.0, 1.85), vec3(x + 0.7, 0.85, 2.55), 11, tb, ib, nb);
		}
	} else if (ty == 25) {
		float p0 = px - pw * 0.5 - 0.45;
		float p1 = px + pw * 0.5 + 0.45;
		if (p0 - 0.3 > 0.6) { bx(ro, ird, rd, vec3(0.3, 0.0, 1.7), vec3(p0, 1.22, 2.25), 10, tb, ib, nb); }
		if (W - 0.3 - p1 > 0.6) { bx(ro, ird, rd, vec3(p1, 0.0, 1.7), vec3(W - 0.3, 1.22, 2.25), 10, tb, ib, nb); }
		bx(ro, ird, rd, vec3(W * 0.3, 0.0, D - 1.55), vec3(W * 0.7, 1.2, D - 1.0), 10, tb, ib, nb);
	}

	vec3 p = ro + rd * tb;
	// le côté visible de la surface : x le long, y en haut (pour les motifs)
	vec2 q = abs(nb.x) > 0.5 ? vec2(p.z, p.y) : (abs(nb.y) > 0.5 ? vec2(p.x, p.z) : vec2(p.x, p.y));

	// --- l'ambiance du métier : la lumière, les murs, le sol, le plafond
	vec3 lum = vec3(1.0, 0.92, 0.82);
	vec3 mur = vec3(0.8, 0.78, 0.74);
	vec3 sol = beton(p.xz);
	int pst = 1;
	vec3 e = vec3(0.0);           // ce qui brille de soi-même
	if (ty == 0) { lum = vec3(0.92, 0.97, 1.0) * 1.15; mur = vec3(0.9); sol = carreaux(p.xz, 0.5, vec3(0.9), vec3(0.9), 0.0); pst = 0; }
	else if (ty == 1) { lum = vec3(0.9, 0.96, 1.0); mur = vec3(0.62, 0.8, 0.9); sol = carreaux(p.xz, 0.3, vec3(0.9), vec3(0.08), 1.0); pst = 0; }
	else if (ty == 2 || ty == 24) { lum = vec3(1.0, 0.72, 0.45); mur = vec3(0.42, 0.26, 0.15); sol = carreaux(p.xz, 0.25, vec3(0.3, 0.15, 0.1), vec3(0.3, 0.15, 0.1), 0.0); pst = 2; }
	else if (ty == 3) { lum = vec3(1.0, 0.96, 0.88); mur = vec3(0.86, 0.88, 0.82); pst = 1; }
	else if (ty == 4) { lum = vec3(0.94, 1.0, 0.97) * 1.1; mur = vec3(0.93); sol = carreaux(p.xz, 0.6, vec3(0.92), vec3(0.92), 0.0); pst = 0; }
	else if (ty == 5) { lum = vec3(0.6, 0.8, 1.0); mur = vec3(0.1, 0.11, 0.14); sol = vec3(0.08, 0.09, 0.11); pst = 3; }
	else if (ty == 6) { lum = vec3(1.0, 0.9, 0.78); mur = vec3(0.92, 0.9, 0.86); sol = parquet(p.xz); pst = 1; }
	else if (ty == 7) { lum = vec3(1.0, 0.76, 0.5); mur = mix(vec3(0.5, 0.2, 0.14), vec3(0.6, 0.3, 0.2), step(0.5, fract(p.y / 0.07 + floor(q.x / 0.22) * 0.5))); sol = parquet(p.xz); pst = 2; }
	else if (ty == 8) { lum = vec3(1.0, 0.8, 0.55); mur = vec3(0.9, 0.84, 0.72); sol = carreaux(p.xz, 0.3, vec3(0.62, 0.32, 0.2), vec3(0.62, 0.32, 0.2), 0.0); pst = 2; }
	else if (ty == 9) { lum = vec3(1.0, 0.9, 0.95); mur = vec3(1.0, 0.75, 0.82); sol = carreaux(p.xz, 0.4, vec3(0.9), vec3(0.6, 0.9, 0.82), 1.0); pst = 2; }
	else if (ty == 10) { lum = vec3(1.0, 0.82, 0.6); mur = vec3(0.3, 0.36, 0.3); sol = parquet(p.xz); pst = 2; }
	else if (ty == 11) { lum = vec3(1.0, 0.5, 0.85); mur = vec3(0.07, 0.06, 0.08); sol = carreaux(p.xz, 0.3, vec3(0.85), vec3(0.05), 1.0); pst = 3; }
	else if (ty == 12) { lum = vec3(1.0, 0.75, 0.5); mur = vec3(0.45, 0.46, 0.48); pst = 0; }
	else if (ty == 13) { lum = vec3(1.0, 0.95, 0.85); mur = vec3(0.85, 0.82, 0.75); pst = 0; }
	else if (ty == 14) { lum = vec3(0.8, 0.5, 1.0); mur = vec3(0.05, 0.04, 0.08); sol = mix(vec3(0.1, 0.03, 0.15), vec3(0.2, 0.05, 0.3), step(0.5, h2(floor(p.xz * 2.0)))); pst = 3; }
	else if (ty == 15) { lum = vec3(0.75, 0.45, 1.0); mur = vec3(0.22, 0.08, 0.3); sol = vec3(0.1, 0.05, 0.14); pst = 3; }
	else if (ty == 16) { lum = vec3(1.0, 0.92, 0.8); mur = vec3(0.92, 0.9, 0.85); sol = parquet(p.xz) * 1.15; pst = 1; }
	else if (ty == 17) { lum = vec3(0.92, 0.96, 1.0); mur = vec3(0.78, 0.8, 0.82); sol = vec3(0.35, 0.37, 0.4); pst = 0; }
	else if (ty == 18) { lum = vec3(1.0, 0.94, 0.9); mur = vec3(0.96, 0.88, 0.88); sol = carreaux(p.xz, 0.3, vec3(0.92), vec3(0.08), 1.0); pst = 1; }
	else if (ty == 19) { lum = vec3(1.0, 0.95, 0.8); mur = vec3(1.0, 0.78, 0.35); sol = carreaux(p.xz, 0.4, vec3(0.95), vec3(0.95), 0.0); pst = 2; }
	else if (ty == 20) { lum = vec3(0.88, 0.95, 1.0); mur = carreaux(q, 0.15, vec3(0.92), vec3(0.92), 0.0); sol = carreaux(p.xz, 0.3, vec3(0.6, 0.7, 0.75), vec3(0.6, 0.7, 0.75), 0.0); pst = 0; }
	else if (ty == 21) { lum = vec3(0.55, 0.7, 1.0); mur = vec3(0.07, 0.09, 0.15); sol = vec3(0.08, 0.08, 0.1); pst = 3; }
	else if (ty == 22) { lum = vec3(0.9, 0.9, 0.9) * 0.35; mur = beton(q) * 1.1; pst = 1; }
	else if (ty == 25) { lum = vec3(1.0, 0.9, 0.75); mur = vec3(0.22, 0.13, 0.08); sol = vec3(0.1, 0.06, 0.05); pst = 1; }

	vec3 col;
	if (ib == 4) {
		vec4 pl = plafond(p.xz, pst, s, T, lum);
		col = pl.rgb * 0.7;
		e += lum * pl.w * 0.6;
	} else if (ib == 3) {
		col = sol;
		// la flaque de lumière des lampes
		col *= 0.8 + 0.35 * smoothstep(1.6, 0.0, abs(fract(p.x / 1.6) - 0.5) * 3.2);
	} else if (ib == 0 || ib == 1 || ib == 2) {
		col = mur;
		vec2 w = ib == 0 ? vec2(p.x, p.y) : vec2(p.z, p.y);
		// le mur du fond (et ceux des côtés) : ce qui dit le métier
		if (ty == 0) {
			if (ib == 0) {
				// les frigos des boissons : des portes vitrées lumineuses, les bouteilles
				float pf = step(0.04, fract(w.x / 0.9)) * step(0.2, w.y) * step(w.y, 2.1);
				vec3 b = rayons(w, 0.3, s + 3.0, vec3(0.75, 0.85, 0.9), 0.9);
				col = mix(vec3(0.85), b, pf);
				e += b * pf * 0.55;
			} else { col = rayons(w, 0.38, s, vec3(0.85), 0.8) * step(w.y, 2.0) + mur * step(2.0, w.y); }
		} else if (ty == 1) {
			col = carreaux(w, 0.2, mur, mur, 0.0);
		} else if (ty == 2 || ty == 24) {
			if (ib == 0) {
				// la cuisine : l'inox, les marmites, la vapeur, et les menus de bois au-dessus
				col = mix(vec3(0.55, 0.57, 0.6), vec3(0.7), step(0.5, fract(w.x * 2.0)) * 0.3);
				float menu = step(1.75, w.y) * step(w.y, 2.35) * step(0.04, fract(w.x / 0.42));
				vec3 bois = vec3(0.75, 0.6, 0.4) * (0.85 + 0.15 * h1(floor(w.x / 0.42)));
				float trait = step(0.45, fract(w.x / 0.42)) * step(fract(w.x / 0.42), 0.55) * step(0.5, h2(floor(vec2(w.x / 0.42, w.y * 12.0))));
				col = mix(col, mix(bois, vec3(0.1), trait), menu);
				float vap = smoothstep(1.0, 1.7, w.y) * (0.5 + 0.5 * sin(w.x * 3.0 + T * 0.8 + sin(w.y * 4.0 - T)));
				col = mix(col, vec3(0.9), vap * 0.25);
				float marm = step(abs(fract(w.x / 0.9) - 0.5), 0.18) * step(1.05, w.y) * step(w.y, 1.4);
				col = mix(col, vec3(0.32, 0.33, 0.35), marm);
			} else { col = mur * (0.85 + 0.15 * step(0.5, fract(w.x / 0.12))); }
		} else if (ty == 3) {
			// un mur de verdure : des feuillages doux, quelques fleurs
			float f = vbruit(w * 4.0) * 0.65 + vbruit(w * 11.0) * 0.35;
			col = mix(vec3(0.05, 0.2, 0.07), vec3(0.3, 0.55, 0.2), f);
			vec2 cf = floor(w * 5.0);
			vec2 gf = fract(w * 5.0) - 0.5;
			float fl = step(0.8, h2(cf + 7.0)) * step(length(gf), 0.22);
			col = mix(col, arc(h2(cf + 3.0) * 0.35 + 0.85) * 0.9, fl);
		} else if (ty == 4) {
			col = rayons(w, 0.32, s, vec3(0.95), 0.25);
			if (ib == 0) {
				vec2 c = w - vec2(W * 0.5, 2.45);
				float cr = step(abs(c.x), 0.3) * step(abs(c.y), 0.1) + step(abs(c.x), 0.1) * step(abs(c.y), 0.3);
				col = mix(col, vec3(0.1, 0.8, 0.3), clamp(cr, 0.0, 1.0));
				e += vec3(0.1, 1.0, 0.35) * clamp(cr, 0.0, 1.0) * 1.5;
			}
		} else if (ty == 5) {
			if (ib == 0) {
				// le mur d'écrans
				vec2 g = fract(w / vec2(0.62, 0.42));
				vec2 c = floor(w / vec2(0.62, 0.42));
				float ec = step(0.05, g.x) * step(g.x, 0.95) * step(0.08, g.y) * step(g.y, 0.92) * step(0.4, w.y) * step(w.y, 2.6);
				vec3 im = arc(h2(c) + floor(T * 0.25 + h2(c + 5.0) * 4.0) * 0.37) * (0.6 + 0.4 * g.y);
				col = mix(vec3(0.05), im, ec);
				e += im * ec * 1.3;
			} else {
				float led = step(abs(fract(w.y / 0.45) - 0.5), 0.015);
				e += vec3(0.2, 0.6, 1.0) * led * 1.5;
				col = mix(mur, rayons(w, 0.45, s, mur, 0.6), step(w.y, 2.0));
			}
		} else if (ty == 6) {
			if (ib == 0) {
				// deux grandes photos encadrées : un fond pastel, une silhouette
				float xc = fract(w.x / (W * 0.5)) - 0.5;
				float cadre_ph = step(abs(xc), 0.3) * step(0.9, w.y) * step(w.y, 2.6);
				vec3 fond = mix(vec3(0.85, 0.78, 0.72), arc(s * 0.7 + floor(w.x / (W * 0.5)) * 0.3) * 0.45 + 0.45, 0.6);
				vec2 g = vec2(xc / 0.3, (w.y - 1.75) / 0.85);
				float corps = step(abs(g.x), 0.22 - 0.1 * g.y) * step(abs(g.y), 0.75) + step(length(g - vec2(0.0, 0.85)), 0.12);
				vec3 ph = mix(fond, arc(s * 2.3) * 0.5, clamp(corps, 0.0, 1.0));
				col = mix(col, ph, cadre_ph);
				col = mix(col, vec3(0.08), cadre_ph * (step(abs(xc), 0.3) - step(abs(xc), 0.29)) + cadre_ph * (step(w.y, 0.92) + step(2.58, w.y)));
			} else {
				// les portants : une barre, des vêtements de couleurs
				float barre = step(abs(w.y - 1.65), 0.015);
				float hab = step(0.65, w.y) * step(w.y, 1.62) * step(0.25, fract(w.x / 0.09));
				col = mix(mur, arc(h1(floor(w.x / 0.09) + s * 9.0) * 0.5 + s) * 0.75, hab);
				col = mix(col, vec3(0.75), barre);
			}
		} else if (ty == 7) {
			if (ib == 0) {
				// l'ardoise du menu, les étagères de tasses
				float ard = step(abs(w.x - W * 0.4), 0.8) * step(1.4, w.y) * step(w.y, 2.4);
				float ecrit = step(0.55, h2(floor(vec2(w.x * 14.0, w.y * 9.0)))) * step(0.5, fract(w.y * 9.0));
				col = mix(col, mix(vec3(0.08, 0.1, 0.09), vec3(0.85), ecrit * 0.8), ard);
				float tasse = step(abs(fract(w.x / 0.25) - 0.5), 0.2) * step(abs(w.y - 1.95), 0.07) * (1.0 - ard);
				col = mix(col, vec3(0.92), tasse);
			}
		} else if (ty == 8) {
			if (ib == 0) {
				// des pains dorés dans leurs paniers
				vec2 g = fract(w / vec2(0.32, 0.3)) - 0.5;
				float pain = step(length(g * vec2(1.0, 2.2)), 0.42) * step(0.4, w.y) * step(w.y, 2.2);
				col = mix(vec3(0.55, 0.38, 0.22), vec3(0.85, 0.55, 0.2) * (0.8 + 0.3 * h2(floor(w / vec2(0.32, 0.3)))), pain);
				col = mix(col, vec3(0.35, 0.22, 0.12), step(abs(fract(w.y / 0.6) - 0.02), 0.02));
			}
		} else if (ty == 9 || ty == 19) {
			if (ib == 0) {
				// les écrans du menu : des boissons
				float ec = step(abs(w.y - 2.15), 0.35) * step(0.05, fract(w.x / 0.8)) * step(fract(w.x / 0.8), 0.95);
				vec2 g = vec2(fract(w.x / 0.8) - 0.5, (w.y - 2.1) / 0.8);
				float verre = step(length(g * vec2(1.6, 1.0)), 0.3);
				vec3 boisson = ty == 9 ? mix(vec3(0.85, 0.7, 0.55), vec3(0.6, 0.85, 0.6), h1(floor(w.x / 0.8))) : arc(h1(floor(w.x / 0.8)) * 0.3 + 0.95);
				vec3 im = mix(vec3(0.98), boisson, verre);
				col = mix(col, im, ec);
				e += im * ec * 0.9;
			}
		} else if (ty == 10) {
			col = livres(w, s + float(ib));
		} else if (ty == 11) {
			// les planches de dessins (tatouages) et le néon rose
			vec2 g = fract(w / vec2(0.34, 0.44));
			float pl = step(0.08, g.x) * step(g.x, 0.92) * step(0.08, g.y) * step(g.y, 0.92) * step(0.9, w.y) * step(w.y, 2.4);
			vec3 des = mix(vec3(0.9, 0.88, 0.8), arc(h2(floor(w / vec2(0.34, 0.44)))), 0.35 * step(0.5, h2(floor(w * 18.0))));
			col = mix(col, des, pl);
			if (ib == 0) {
				float neon = step(abs(w.y - 2.65 - 0.12 * sin(w.x * 3.0)), 0.025);
				e += vec3(1.0, 0.2, 0.75) * neon * 3.0;
			}
		} else if (ty == 12) {
			if (ib == 0) {
				// le panneau à outils : des silhouettes
				col = mix(vec3(0.5, 0.42, 0.3), vec3(0.45, 0.38, 0.27), step(0.5, fract(w.x * 12.0)) * step(0.5, fract(w.y * 12.0)));
				vec2 c = floor(w / vec2(0.3, 0.35));
				vec2 g = fract(w / vec2(0.3, 0.35)) - 0.5;
				float outil = step(0.35, h2(c)) * step(abs(g.x), 0.05 + 0.15 * step(0.7, h2(c + 1.0))) * step(abs(g.y), 0.38) * step(1.0, w.y) * step(w.y, 2.4);
				col = mix(col, vec3(0.15, 0.16, 0.18), outil);
			} else { col = rayons(w, 0.5, s, mur, 0.3); }
		} else if (ty == 13) {
			col = rayons(w, 0.36, s, vec3(0.8, 0.75, 0.65), 0.75);
		} else if (ty == 14) {
			float neon = step(abs(fract(w.x / 1.3) - 0.5), 0.02) * step(0.3, w.y) * step(w.y, 2.8);
			e += arc(floor(w.x / 1.3) * 0.21 + s) * neon * 2.0;
		} else if (ty == 15) {
			if (ib == 0) {
				// le couloir des cabines : des portes à hublot, chacune sa couleur
				float pt = step(0.12, fract(w.x / 1.1)) * step(fract(w.x / 1.1), 0.88) * step(w.y, 2.1);
				vec2 g = vec2(fract(w.x / 1.1) - 0.5, w.y - 1.45);
				float hub = step(length(g), 0.14);
				vec3 cc = arc(h1(floor(w.x / 1.1)) + T * 0.05);
				col = mix(col, vec3(0.12, 0.05, 0.16), pt);
				e += cc * hub * pt * 2.0;
			}
			// la boule à facettes : des points qui tournent
			vec2 dt = fract(vec2(w.x * 2.5 + T * 0.4, w.y * 2.5)) - 0.5;
			e += vec3(1.0) * step(length(dt), 0.05) * step(0.5, h2(floor(vec2(w.x * 2.5 + T * 0.4, w.y * 2.5)))) * 0.8;
		} else if (ty == 16) {
			if (ib == 0) {
				col = carreaux(w, 0.15, vec3(0.95), vec3(0.95), 0.0);
				float banniere = step(abs(fract(w.x / 1.1) - 0.5), 0.22) * step(1.9, w.y) * step(w.y, 2.9);
				col = mix(col, vec3(0.1, 0.15, 0.35), banniere);
			}
		} else if (ty == 17) {
			// des photos encadrées
			vec2 g = fract(w / vec2(1.2, 1.0));
			float ph = step(0.2, g.x) * step(g.x, 0.8) * step(0.25, g.y) * step(g.y, 0.75) * step(1.2, w.y) * step(w.y, 2.4);
			vec3 im = mix(vec3(0.4, 0.6, 0.85), vec3(0.35, 0.55, 0.3), step(0.5, g.y + 0.1 * sin(g.x * 9.0)));
			col = mix(col, im, ph);
		} else if (ty == 18) {
			if (ib == 0) {
				// les miroirs : ils renvoient la lumière
				float mi = step(abs(fract((w.x - 0.9) / 1.3 + 0.5) - 0.5), 0.2) * step(1.0, w.y) * step(w.y, 2.2);
				col = mix(col, vec3(0.75, 0.8, 0.85), mi);
				e += vec3(0.9) * mi * 0.35;
			}
		} else if (ty == 20) {
			col = mix(col, vec3(0.1, 0.3, 0.6), step(abs(w.y - 1.2), 0.08));
		} else if (ty == 21) {
			float led = step(abs(w.y - 2.5), 0.02);
			e += vec3(0.2, 0.5, 1.0) * led * 2.0;
		} else if (ty == 22) {
			col = beton(w) * 0.9;
			col = mix(col, vec3(0.75), step(0.93, h2(floor(w * vec2(3.0, 4.0)))));
		} else if (ty == 25) {
			col = mur * (0.8 + 0.2 * step(0.5, fract(w.x / 0.4)));
		}
		// le haut des murs, plus clair (la lumière du plafond)
		col *= 0.7 + 0.3 * smoothstep(0.0, HAUT, p.y);
	} else {
		// les meubles
		vec3 m = vec3(0.6);
		bool dessus = nb.y > 0.5;
		if (ty == 0) {
			if (ib < 14) { m = dessus ? vec3(0.3) : (abs(nb.x) > 0.5 ? rayons(q, 0.36, s + float(ib), vec3(0.85), 0.9) : vec3(0.95, 0.4, 0.15)); }
			else { m = dessus ? vec3(0.35) : vec3(0.85, 0.87, 0.9); }
		} else if (ty == 1) {
			if (ib == 10 || ib == 11) {
				m = vec3(0.95);
				if (nb.z < -0.5) {
					vec2 g = vec2(fract(p.x / 0.68) - 0.5, p.y - (ib == 10 ? 0.45 : 1.4)) ;
					float r = length(g);
					float hub = step(r, 0.24);
					float ann = step(r, 0.28) * (1.0 - hub);
					float a = atan(g.y, g.x) + T * (2.0 + 2.0 * h1(floor(p.x / 0.68)));
					vec3 linge = arc(h1(floor(p.x / 0.68) + float(ib)) + 0.1 * sin(a * 3.0)) * 0.6;
					m = mix(m, mix(vec3(0.15, 0.2, 0.25), linge, 0.6 * step(0.5, fract(a / 3.1416))), hub);
					m = mix(m, vec3(0.7), ann);
					m = mix(m, vec3(0.3), step(abs(p.y - (ib == 10 ? 0.85 : 1.8)), 0.04));
				}
			} else if (ib == 12) { m = vec3(0.35, 0.25, 0.18); }
			else { m = vec3(0.85); }
		} else if (ty == 2 || ty == 24) {
			if (ib == 10) {
				m = dessus ? vec3(0.62, 0.45, 0.28) : vec3(0.35, 0.2, 0.1);
				if (dessus) {
					// les bols, les paniers vapeur
					vec2 g = fract(vec2(p.x / 0.6, (p.z - D * 0.5) / 0.55)) - 0.5;
					float bol = step(length(g), 0.22);
					m = mix(m, ty == 24 ? vec3(0.75, 0.6, 0.35) : vec3(0.92), bol);
				}
			} else if (ib == 16) {
				// les lanternes de papier : elles brillent
				m = vec3(0.9, 0.15, 0.1);
				float cote = step(abs(fract(p.y * 9.0) - 0.5), 0.06);
				e += vec3(1.0, 0.3, 0.15) * (1.0 - cote * 0.6) * 1.4;
			} else if (ib == 15) { m = vec3(0.25); }
			else if (ib == 12) { m = vec3(0.7, 0.72, 0.75); }
			else if (ib == 14) { m = vec3(0.92); }
			else { m = dessus ? vec3(0.65, 0.12, 0.1) : vec3(0.2); }
		} else if (ty == 3) {
			if (dessus && ib != 13) {
				float f = vbruit(p.xz * 7.0 + float(ib) * 3.0);
				float fl = step(0.62, vbruit(p.xz * 13.0 + 5.0));
				m = mix(mix(vec3(0.06, 0.25, 0.08), vec3(0.25, 0.5, 0.18), f), arc(h2(floor(p.xz * 13.0)) * 0.4 + 0.8), fl);
			} else { m = ib == 13 ? vec3(0.55, 0.57, 0.6) : vec3(0.5, 0.36, 0.22); }
		} else if (ty == 4) {
			m = dessus ? vec3(0.85) : ((ib == 11 || ib == 12) ? rayons(q, 0.3, s + 5.0, vec3(0.95), 0.3) : vec3(0.92));
		} else if (ty == 5) {
			m = vec3(0.12);
			if (dessus) {
				vec2 g = fract(p.xz / vec2(0.35, 0.4));
				float ap = step(0.2, g.x) * step(g.x, 0.8) * step(0.25, g.y) * step(g.y, 0.75);
				vec3 ec = arc(h2(floor(p.xz / vec2(0.35, 0.4))) + T * 0.1);
				m = mix(m, ec * 0.5, ap);
				e += ec * ap * 0.9;
			}
		} else if (ty == 6) {
			if (ib <= 12) {
				vec3 habit = arc(s * 2.0 + float(ib) * 0.23) * 0.7 + 0.05;
				vec3 haut = arc(s * 2.0 + float(ib) * 0.23 + 0.4) * 0.6 + 0.2;
				m = p.y > 0.97 ? haut : habit;
			} else if (ib == 13) { m = vec3(0.92, 0.9, 0.88); }
			else if (ib == 15) { m = arc(h1(floor(p.z / 0.07) + s * 7.0)) * 0.6 + 0.15; }
			else { m = dessus ? vec3(0.95) : vec3(0.15); }
		} else if (ty == 7) {
			m = ib == 10 ? (dessus ? vec3(0.25) : vec3(0.42, 0.28, 0.16)) : (ib == 11 ? vec3(0.75, 0.76, 0.78) : (ib == 12 ? vec3(0.9, 0.88, 0.84) : vec3(0.18, 0.14, 0.12)));
		} else if (ty == 8) {
			if (ib == 11) {
				// les paniers de pains, les baguettes
				m = mix(vec3(0.42, 0.27, 0.16), vec3(0.82, 0.56, 0.28), step(0.35, fract(p.y / 0.4)) * step(nb.z, -0.5));
			} else if (nb.z < -0.5 || dessus) {
				// la vitrine des gâteaux : des rangées de couleurs
				vec2 g = fract(vec2(p.x / 0.22, p.y / 0.32 + p.z));
				float gat = step(0.15, g.x) * step(g.x, 0.85) * step(0.2, g.y) * step(g.y, 0.55);
				m = mix(vec3(0.85, 0.9, 0.95), mix(vec3(0.95, 0.85, 0.7), arc(h2(floor(vec2(p.x / 0.22, p.y / 0.32))) * 0.3 + 0.9), 0.4), gat);
				e += m * 0.15;
			} else { m = vec3(0.5, 0.33, 0.2); }
		} else if (ty == 9 || ty == 19) {
			m = dessus ? vec3(0.95) : (ty == 9 ? vec3(0.65, 0.88, 0.8) : vec3(0.95, 0.55, 0.15));
			if (!dessus && ty == 19) {
				vec2 g = fract(q / 0.22) - 0.5;
				m = mix(m, vec3(1.0, 0.75, 0.1), step(length(g), 0.2));
			}
		} else if (ty == 10) {
			m = ib == 12 ? (dessus ? mix(vec3(0.85, 0.8, 0.7), arc(h2(floor(p.xz / vec2(0.3, 0.22)))), 0.5) : vec3(0.35, 0.24, 0.15)) : (ib == 13 ? vec3(0.36, 0.24, 0.15) : livres(q, s + float(ib) * 3.0));
		} else if (ty == 11) {
			m = ib == 10 ? vec3(0.08) : vec3(0.15);
		} else if (ty == 12) {
			if (ib == 11) {
				m = vec3(0.55, 0.58, 0.62);
				float oeil = step(length(vec2(fract(p.x * 4.0) - 0.5, p.y - 1.38) * vec2(1.0, 3.0)), 0.12);
				e += vec3(0.2, 0.9, 1.0) * oeil * step(nb.z, -0.5) * 2.0;
			} else { m = dessus ? vec3(0.45, 0.35, 0.25) : (ib == 12 ? rayons(q, 0.5, s, vec3(0.4), 0.4) : vec3(0.3, 0.3, 0.32)); }
		} else if (ty == 13) {
			if (ib == 12) { m = dessus ? arc(h2(floor(p.xz * 6.0)) * 0.3 + 0.95) * 0.8 : vec3(0.5, 0.36, 0.22); }
			else if (ib == 13) { m = vec3(0.5, 0.36, 0.22); }
			else { m = rayons(q, 0.34, s + float(ib), vec3(0.8, 0.75, 0.65), 0.95); }
		} else if (ty == 14) {
			m = vec3(0.06);
			if (nb.z < -0.5) {
				// les machines : chacune son écran, ses lumières qui clignotent
				float cab = floor(p.x / 0.7);
				vec2 g = vec2(fract(p.x / 0.7), p.y);
				float ec = step(0.12, g.x) * step(g.x, 0.88) * step(0.95, g.y) * step(g.y, 1.5);
				vec3 im = arc(h1(cab + float(ib)) + T * 0.3 + g.y);
				float clig = step(0.5, fract(T * 2.0 + h1(cab) * 3.0)) * step(abs(g.y - 0.75), 0.04) * step(abs(fract(g.x * 4.0) - 0.5), 0.2);
				m = mix(m, im * 0.4, ec);
				e += im * ec * 1.4 + arc(h1(cab + 3.0)) * clig * 2.0;
			}
		} else if (ty == 15) {
			m = vec3(0.3, 0.12, 0.35);
		} else if (ty == 16) {
			m = vec3(0.6, 0.45, 0.28);
			if (ib == 17) {
				m = vec3(0.95, 0.92, 0.85);
				e += vec3(1.0, 0.92, 0.75) * 1.2;
			}
			if (dessus && ib == 10) {
				// le tapis roulant et ses assiettes qui passent
				float bord = min(min(p.x - 0.8, W - 0.8 - p.x), min(p.z - 1.6, D - 1.2 - p.z));
				float tapis = step(bord, 0.3);
				float u = p.x + p.z;
				vec2 g = vec2(fract((u - T * 0.25) / 0.45) - 0.5, bord - 0.15);
				float as = step(length(g), 0.13) * tapis;
				m = mix(m, vec3(0.3), tapis);
				m = mix(m, mix(vec3(0.95), arc(h1(floor((u - T * 0.25) / 0.45)) * 0.3 + 0.95), step(length(g), 0.07)), as);
			}
		} else if (ty == 17) {
			m = ib == 12 ? vec3(0.05) : (dessus ? vec3(0.9) : vec3(0.3, 0.3, 0.32));
			if (ib == 12 && nb.z < -0.5) { e += vec3(0.4, 0.6, 1.0) * 0.8; }
		} else if (ty == 18) {
			m = dessus ? vec3(0.15) : vec3(0.12, 0.12, 0.14);
		} else if (ty == 20) {
			if (dessus && ib == 10) {
				// la glace pilée, les poissons, les citrons
				vec2 g = fract(p.xz / vec2(0.5, 0.25)) - 0.5;
				float poi = step(length(g * vec2(1.0, 2.6)), 0.38);
				m = mix(vec3(0.85, 0.9, 0.95), vec3(0.55, 0.6, 0.65) * (0.8 + 0.4 * h2(floor(p.xz / vec2(0.5, 0.25)))), poi);
				m = mix(m, vec3(1.0, 0.9, 0.2), step(0.93, h2(floor(p.xz * 9.0))));
			} else { m = vec3(0.92); }
		} else if (ty == 21) {
			m = vec3(0.1);
			if (ib == 12 && nb.z < -0.5) {
				float ec = step(0.08, fract(p.x / 0.9)) * step(fract(p.x / 0.9), 0.92);
				vec3 im = arc(h1(floor(p.x / 0.9) + p.z) + T * 0.05) * 0.8 + 0.1;
				e += im * ec * 1.2;
			}
		} else if (ty == 22) {
			m = vec3(0.6, 0.6, 0.55);
		} else if (ty == 25) {
			m = dessus ? vec3(0.08, 0.06, 0.1) : vec3(0.3, 0.2, 0.12);
			if (dessus) { e += vec3(1.0, 0.95, 0.8) * step(0.97, h2(floor(p.xz * 30.0) + floor(T * 2.0))) * 3.0; }
		}
		col = m;
		col *= 0.75 + 0.25 * max(nb.y, 0.0) + 0.1 * abs(nb.x);
	}

	// la lumière de la boutique ; plus loin, plus sombre
	float force = ouv ? mix(0.62, 1.05, nuit) : mix(0.32, 0.035, nuit);
	if (ty == 22) { force = mix(0.35, 0.02, nuit); }
	vec3 piece = col * lum * force + e * (ouv ? 1.0 : 0.05);
	piece *= mix(1.0, 0.72, clamp(p.z / D, 0.0, 1.0));

	// --- la vitre : les reflets (c'est le moteur qui les fait), un peu de buée en bas, ce qui est collé dessus
	vec3 vview = -rdw;
	float fres = pow(1.0 - clamp(dot(vview, n), 0.0, 1.0), 4.0);
	vec3 alb = vec3(0.02);
	float rough = 0.05;
	float metal = 0.0;
	float bas = smoothstep(0.6, 0.0, UV.y - (porte ? 0.0 : 0.45));
	piece *= 1.0 - bas * 0.25;
	// « ouvert » : la petite enseigne allumée derrière la vitre, près de la porte
	if (porte && ouv && ty != 22) {
		// (la case du pictogramme « ouvert » : la 25e, dans les deux rangées du bas de l'image)
		vec2 cell2 = vec2(float(24 % 16) * 128.0 / 2048.0, (3840.0 + float(24 / 16) * 128.0) / 4096.0);
		vec2 ou = vec2(0.5 + (UV.x - porte_x) / 0.42, 0.5 - (UV.y - 2.02) / 0.42);
		if (ou.x > 0.0 && ou.x < 1.0 && ou.y > 0.0 && ou.y < 1.0) {
			vec4 a = texture(atlas, cell2 + ou * vec2(128.0 / 2048.0, 128.0 / 4096.0));
			piece += vec3(1.0, 0.25, 0.2) * (a.r * 2.5 + a.g * 0.6) * (0.6 + 0.6 * nuit);
		}
	}
	// à louer : le verre passé au blanc d'Espagne
	if (ty == 22) {
		float blanc = smoothstep(0.35, 0.65, 0.5 + 0.3 * sin(UV.x * 7.0 + sin(UV.y * 5.0) * 1.5) + 0.2 * h2(floor(UV * 20.0)));
		alb = mix(alb, vec3(0.85, 0.85, 0.82), blanc * 0.85);
		piece *= 1.0 - blanc * 0.85;
		rough = mix(rough, 0.8, blanc);
	}
	vec3 emis = piece * (1.0 - fres * 0.85);

	// --- le rideau de fer, baissé quand la boutique est fermée (ou pour toujours)
	if (ty == 23 || (rideau && !ouv)) {
		float lame = fract(UV.y * 9.0);
		vec3 tole = vec3(0.4, 0.41, 0.43) * (0.82 + 0.18 * step(0.5, lame)) * (0.9 + 0.1 * h2(floor(UV * vec2(2.0, 9.0)) + s * 7.0));
		// des tags, parfois
		float tag = step(0.55, s) * smoothstep(0.45, 0.42, length((UV - vec2(W * (0.3 + 0.4 * h1(s * 9.0)), 1.1)) * vec2(0.6, 1.3)) + 0.08 * sin(UV.x * 9.0 + UV.y * 7.0));
		tole = mix(tole, arc(s * 3.0) * 0.8, tag * 0.85);
		alb = tole;
		rough = 0.5;
		metal = 0.6;
		emis = vec3(0.0);
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(0.0, (step(0.5, lame) - 0.5) * 0.4, 0.0, 0.0)).xyz);
	}
	ALBEDO = alb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.5;
	EMISSION = emis;
}
