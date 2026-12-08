shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// V222 : le sol d'Ysmara. Une grille plate (un anneau autour du joueur) posée ici sur le relief de la carte ;
// la couleur vient des régions (la part de chacune en chaque point) : la jungle lumineuse (mousses violettes,
// veines turquoise qui s'allument la nuit), le désert de cristal (sable rouge, falaises en strates, éclats
// de cristal), la banquise (neige, glace bleue des pentes, mer gelée et ses fissures), les récifs du vide
// (basalte noir, veines de cristal qui luisent), le cratère du centre (pierre mauve). Les pentes raides
// sont de la roche. Le vide n'est pas dessiné.
uniform sampler2D hauteur : filter_nearest, repeat_disable;
uniform sampler2D regions : filter_linear_mipmap, repeat_disable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 origine;              // le centre du disque (monde), à la hauteur de la mer
uniform float taille = 4096.0;     // le carré couvert par la carte
uniform float bas = -120.0;        // la hauteur du vide
uniform float pas = 1.0;           // la taille d'une case de cet anneau
uniform float trou = 0.0;
uniform vec3 dedans = vec3(0.0, 0.0, -1.0);  // le carré déjà dessiné par l'anneau plus fin : x, z, demi-côté
uniform float nuit = 0.0;
uniform vec3 teinte_essai = vec3(-1.0);    // (les outils d'atelier : chaque anneau d'une couleur)
// V226 : « c'est très beau mais ça manque de détail ». Le sol n'était fait que de couleurs et de bruit ; il
// reçoit les matières du jeu (leur grain et leur relief), région par région, sans changer sa palette : la
// texture module la couleur (son clair-obscur) et bosselle la normale. Deux échelles : de près un carreau
// de 3 m, de loin un carreau de 22 m (on ne voit pas la répétition). Chaque pixel ne lit que les matières
// des régions qui le touchent.
uniform float details = 1.0;               // 0 : comme avant
// V256 : « la texture du sol fait un peu fouillis et casse le côté épuré de la planète » (la mousse violette, les
// récifs) : leur grain fin (le petit bruit, les matières de la V226, leurs paillettes, leurs veines fines) se
// calme. 0 : comme avant ; 1 : épuré (il reste les grandes taches et les grandes veines). Le cratère, le désert
// et la banquise ne changent pas. L'auteur a choisi « épuré » (8 décembre 2026, photos 7, 8, 14, 15 en A/B/C ;
// pour la mousse ; les récifs : C aussi, à revoir s'il le demande).
uniform float calme = 1.0;
uniform sampler2D t_sable : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_sable_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_mousse : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_mousse_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_roche : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_roche_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_roche_e : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D t_givre : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_givre_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_pierre : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_pierre_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_falaise : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_falaise_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 pm;

// La hauteur, lissée entre les quatre points voisins de la carte (le même calcul que sol.gd : l'image et
// les collisions coïncident, sur toutes les cartes graphiques).
float HT(vec2 uv) {
	vec2 f = uv * 1024.0 - 0.5;
	ivec2 i = ivec2(floor(f));
	vec2 t = f - floor(f);
	ivec2 m = ivec2(1023);
	float a = texelFetch(hauteur, clamp(i, ivec2(0), m), 0).r;
	float b = texelFetch(hauteur, clamp(i + ivec2(1, 0), ivec2(0), m), 0).r;
	float c = texelFetch(hauteur, clamp(i + ivec2(0, 1), ivec2(0), m), 0).r;
	float d = texelFetch(hauteur, clamp(i + ivec2(1, 1), ivec2(0), m), 0).r;
	return mix(mix(a, b, t.x), mix(c, d, t.x), t.y);
}

float H(vec2 w) {
	return HT((w - origine.xz) / taille + 0.5);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = H(w.xz);
	// (la jupe descend : pas de fente entre deux anneaux)
	h -= UV.x * pas * 3.0;
	VERTEX.y = h + origine.y - MODEL_MATRIX[3].y;
	pm = vec3(w.x, h + origine.y, w.z);
}

// Une matière à deux échelles (pres : 1 tout près, 0 au loin). gx, gy : les dérivées de p à l'écran.
vec3 matiere(sampler2D t, vec2 p, vec2 gx, vec2 gy, float pres) {
	vec3 loin = textureGrad(t, p * 0.045, gx * 0.045, gy * 0.045).rgb;
	if (pres <= 0.001) {
		return loin;
	}
	return mix(loin, textureGrad(t, p * 0.31, gx * 0.31, gy * 0.31).rgb, pres);
}

vec2 bosse(sampler2D t, vec2 p, vec2 gx, vec2 gy) {
	return textureGrad(t, p * 0.31, gx * 0.31, gy * 0.31).xy * 2.0 - 1.0;
}

float clair(vec3 c, float moyenne) {
	return clamp(dot(c, vec3(0.3333)) / moyenne, 0.35, 2.4);
}

float veine(float n, float l) {
	return 1.0 - smoothstep(0.0, l, abs(n - 0.5));
}

void fragment() {
	if (dedans.z > 0.0 && abs(pm.x - dedans.x) < dedans.z && abs(pm.z - dedans.y) < dedans.z) {
		discard;
	}
	vec2 uv = (pm.xz - origine.xz) / taille + 0.5;
	float hc = HT(uv);
	if (hc < bas + 4.0) {
		discard;
	}
	float e = 1.0 / 1024.0;
	float hx = HT(uv + vec2(e, 0.0)) - HT(uv - vec2(e, 0.0));
	float hz = HT(uv + vec2(0.0, e)) - HT(uv - vec2(0.0, e));
	vec3 n = normalize(vec3(-hx, 8.0, -hz));
	vec3 bw = pow(abs(n), vec3(4.0));
	bw /= bw.x + bw.y + bw.z;
	float d1 = texture(bruit, pm.xz * 0.011).r;
	float d2 = texture(bruit, pm.xz * 0.063).r * bw.y + texture(bruit, pm.zy * 0.063).r * bw.x + texture(bruit, pm.xy * 0.063).r * bw.z;
	float d3 = texture(bruit, pm.xz * 0.37).r * bw.y + texture(bruit, pm.zy * 0.37).r * bw.x + texture(bruit, pm.xy * 0.37).r * bw.z;
	float d4 = texture(bruit, pm.xz * 1.9).r * bw.y + texture(bruit, pm.zy * 1.9).r * bw.x + texture(bruit, pm.xy * 1.9).r * bw.z;
	vec4 r = texture(regions, uv);
	// le détail de près : la normale frémit un peu (moins dans la mousse et les récifs calmés)
	vec3 nd = normalize(n + vec3(d3 - 0.5, 0.0, d4 - 0.5) * 0.35 * (1.0 - 0.6 * calme * clamp(r.r + r.a, 0.0, 1.0)));
	float cen = clamp(1.0 - r.r - r.g - r.b - r.a, 0.0, 1.0);
	float pente = 1.0 - n.y;
	float roche = smoothstep(0.22, 0.42, pente + (d2 - 0.5) * 0.16);
	float h = pm.y - origine.y;

	// V226 : les matières (lues seulement là où leur région compte)
	float dist = length(VERTEX);
	float pres = (1.0 - smoothstep(14.0, 60.0, dist)) * details;
	float garde = (1.0 - smoothstep(700.0, 1500.0, dist)) * details;      // au loin, plus de grain
	vec2 gx = dFdx(pm.xz);
	vec2 gy = dFdy(pm.xz);
	vec2 pn = vec2(0.0);               // la bosse des matières à plat (x, z)
	vec3 pf = vec3(0.0);               // la bosse de la roche des pentes
	float fl = 1.0;                    // le clair-obscur de la roche des pentes
	if (roche > 0.01 && garde > 0.0) {
		vec2 gzx = dFdx(pm.zy); vec2 gzy = dFdy(pm.zy);
		vec2 gxx = dFdx(pm.xy); vec2 gxy = dFdy(pm.xy);
		vec3 fa = matiere(t_falaise, pm.xz, gx, gy, pres) * bw.y + matiere(t_falaise, pm.zy, gzx, gzy, pres) * bw.x + matiere(t_falaise, pm.xy, gxx, gxy, pres) * bw.z;
		fl = mix(1.0, clair(fa, 0.478), garde);
		if (pres > 0.001) {
			vec2 b1 = bosse(t_falaise_n, pm.zy, gzx, gzy);
			vec2 b2 = bosse(t_falaise_n, pm.xy, gxx, gxy);
			vec2 b3 = bosse(t_falaise_n, pm.xz, gx, gy);
			pf = (vec3(0.0, b1.y, b1.x) * bw.x + vec3(b2.x, b2.y, 0.0) * bw.z + vec3(b3.x, 0.0, b3.y) * bw.y) * roche * pres;
		}
	}
	float plat = 1.0 - roche;

	// la jungle lumineuse
	vec3 mousse = mix(vec3(0.10, 0.05, 0.17), vec3(0.22, 0.09, 0.30), d2);
	mousse = mix(mousse, vec3(0.04, 0.16, 0.19), smoothstep(0.55, 0.75, d1));
	mousse *= mix(0.8 + 0.4 * d4, 1.0, calme);
	if (r.r > 0.02 && garde > 0.0) {
		vec3 tm = matiere(t_mousse, pm.xz, gx, gy, pres);
		// (la mousse astrale : son grain, et ses paillettes qui prennent la lumière)
		mousse = mix(mousse, mousse * clair(tm, 0.192) + tm * 0.22, garde * 0.85 * (1.0 - 0.8 * calme));
		if (pres > 0.001) {
			pn += bosse(t_mousse_n, pm.xz, gx, gy) * r.r * plat * pres * (1.0 - 0.5 * calme);
		}
	}
	vec3 jr = mix(vec3(0.13, 0.08, 0.17), vec3(0.22, 0.14, 0.26), d3) * fl;
	vec3 j = mix(mousse, jr, roche);
	float jv = veine(d2, 0.012) * (1.0 - roche) * smoothstep(0.55, 0.7, d1);
	vec3 je = vec3(0.15, 0.95, 0.85) * jv * (0.1 + nuit * 1.3) + vec3(0.7, 0.2, 1.0) * step(0.96, d4) * (1.0 - roche) * nuit * 0.8;

	// le désert de cristal
	vec3 sable = mix(vec3(0.70, 0.30, 0.15), vec3(0.86, 0.47, 0.25), d3);
	sable *= 0.96 + 0.04 * sin(dot(pm.xz, vec2(0.9, 0.35)) + d2 * 9.0);
	if (r.g > 0.02 && garde > 0.0) {
		// (le sable stellaire : ses rides, ses grains qui brillent)
		vec3 ts = matiere(t_sable, pm.xz, gx, gy, pres);
		sable *= mix(1.0, clair(ts, 0.657), garde * 0.9);
		if (pres > 0.001) {
			pn += bosse(t_sable_n, pm.xz, gx, gy) * r.g * plat * pres;
		}
	}
	float strate = sin(h * 0.6 + d1 * 4.0 + d3 * 0.6) * 0.5 + 0.5;
	vec3 falaise = mix(vec3(0.62, 0.25, 0.14), vec3(0.86, 0.55, 0.34), strate);
	falaise = mix(falaise, vec3(0.95, 0.83, 0.66), smoothstep(0.85, 1.0, strate) * 0.6);
	falaise *= fl;
	vec3 dz = mix(sable, falaise, roche);
	vec3 de = vec3(1.0, 0.45, 0.85) * step(0.975, d4) * step(0.5, d3) * (0.3 + nuit * 1.6);

	// la banquise
	vec3 neige = vec3(0.80, 0.85, 0.93) * (0.94 + 0.06 * d2);
	vec3 glacier = mix(vec3(0.35, 0.62, 0.86), vec3(0.62, 0.83, 0.96), d3) * mix(1.0, fl, 0.5);
	if (r.b > 0.02 && garde > 0.0) {
		// (le givre : la neige a du grain, des cristaux)
		vec3 tg = matiere(t_givre, pm.xz, gx, gy, pres);
		neige *= mix(1.0, clair(tg, 0.498), garde * 0.4);
		if (pres > 0.001) {
			pn += bosse(t_givre_n, pm.xz, gx, gy) * r.b * plat * pres * 0.6;
		}
	}
	vec3 mer_gelee = mix(vec3(0.62, 0.80, 0.93), vec3(0.78, 0.90, 0.98), d2);
	mer_gelee *= 1.0 - veine(d2, 0.02) * 0.4 * smoothstep(0.3, 0.6, d1);
	vec3 g = mix(neige, glacier, roche);
	g = mix(g, mer_gelee, 1.0 - smoothstep(0.4, 1.5, h));

	// les récifs du vide
	vec3 basalte = mix(vec3(0.05, 0.045, 0.07), vec3(0.13, 0.11, 0.16), d3) * mix(0.8 + 0.4 * d4, 1.0, calme);
	float rv = veine(d2, 0.01) + veine(d3, 0.012) * 0.4 * (1.0 - calme);
	vec3 re = vec3(0.12, 0.75, 1.0) * rv * (0.25 + nuit * 1.3);
	if (r.a > 0.02 && garde > 0.0) {
		// (la roche astrale : ses éclats, ses veines de lumière)
		vec3 tr = matiere(t_roche, pm.xz, gx, gy, pres);
		basalte = mix(basalte, basalte * clair(tr, 0.188) * 0.7 + tr * 0.45, garde * (1.0 - 0.75 * calme));
		re += textureGrad(t_roche_e, pm.xz * 0.31, gx * 0.31, gy * 0.31).rgb * pres * (0.22 + nuit * 3.0) * (1.0 - 0.85 * calme);
		if (pres > 0.001) {
			pn += bosse(t_roche_n, pm.xz, gx, gy) * r.a * plat * pres * (1.0 - 0.5 * calme);
		}
	}

	// le cratère
	vec3 c = mix(vec3(0.55, 0.50, 0.60), vec3(0.40, 0.36, 0.48), d2) * (0.85 + 0.3 * d4);
	if (cen > 0.02 && garde > 0.0) {
		// (la pierre craquelée du cratère)
		vec3 tp = matiere(t_pierre, pm.xz, gx, gy, pres);
		c *= mix(1.0, clair(tp, 0.528), garde * 0.9);
		if (pres > 0.001) {
			pn += bosse(t_pierre_n, pm.xz, gx, gy) * cen * plat * pres;
		}
	}

	vec3 alb = j * r.r + dz * r.g + g * r.b + basalte * r.a + c * cen;
	vec3 em = je * r.r + de * r.g + re * r.a;
	float rough = 0.9 * r.r + 0.95 * r.g + mix(0.55, 0.18, roche) * r.b + 0.55 * r.a + 0.8 * cen;
	// le bord de l'eau est mouillé
	float mouille = (1.0 - smoothstep(0.0, 0.5, h)) * (1.0 - r.b);
	alb *= 1.0 - mouille * 0.35;
	rough = mix(rough, 0.25, mouille);
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = 0.35 + r.b * 0.3;
	EMISSION = em;
	nd = normalize(nd + (vec3(pn.x, 0.0, pn.y) + pf) * 0.85);
	NORMAL = normalize((VIEW_MATRIX * vec4(nd, 0.0)).xyz);
	if (teinte_essai.x >= 0.0) {
		ALBEDO = teinte_essai;
		EMISSION = vec3(0.0);
	}
}
