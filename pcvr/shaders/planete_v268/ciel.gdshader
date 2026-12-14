shader_type sky;
// V268 : le ciel de Maréa, la planète-océan. Un seul soleil, blanc doré ; deux lunes — Flux, la grande, bleu
// pâle, et Reflux, la petite, cuivrée — qui tirent les marées ; un ciel bleu profond qui tourne au turquoise
// vers l'horizon, de grands nuages de beau temps qui passent ; des couchants or et rose sur la mer ; la nuit,
// les étoiles et la traînée de la galaxie. « espace » (0 à 1) : on quitte l'atmosphère pendant le voyage.
uniform vec3 dir_soleil = vec3(0.3, 0.8, 0.5);
uniform vec3 dir_flux = vec3(0.5, 0.42, -0.75);
uniform vec3 dir_reflux = vec3(-0.6, 0.3, 0.4);
uniform float jour = 1.0;           // 0 la nuit, 1 le plein jour
uniform float espace = 0.0;
uniform float temps = 0.0;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;

float hash3(vec3 p) {
	p = fract(p * vec3(443.897, 441.423, 437.195));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

vec3 champ(vec3 d, float cases, float seuil, float rayon) {
	vec3 p = d * cases;
	vec3 cel = floor(p);
	float h = hash3(cel);
	if (h < seuil) {
		return vec3(0.0);
	}
	vec3 centre = cel + 0.5 + (vec3(hash3(cel + 7.1), hash3(cel + 3.3), hash3(cel + 5.7)) - 0.5) * 0.5;
	float k = (h - seuil) / (1.0 - seuil);
	float scint = 0.72 + 0.28 * sin(temps * (1.3 + h * 4.0) + h * 40.0);
	float pt = smoothstep(rayon * (0.6 + k * 0.6), 0.0, length(p - centre));
	vec3 teinte = mix(vec3(0.72, 0.82, 1.0), vec3(1.0, 0.86, 0.68), hash3(cel + 1.7));
	return teinte * pt * pt * (0.5 + k * k * 3.2) * scint;
}

// Une lune : son disque éclairé par le soleil (un croissant selon l'angle), ses mers.
vec4 lune(vec3 d, vec3 dir, float rayon, vec3 claire, vec3 sombre) {
	vec3 dl = normalize(dir);
	float l = dot(d, dl);
	vec3 tangente = normalize(cross(dl, vec3(0.0, 1.0, 0.0)));
	vec3 bit = cross(tangente, dl);
	vec2 q = vec2(dot(d, tangente), dot(d, bit)) / sin(rayon);
	float disque = smoothstep(1.03, 0.97, length(q)) * step(0.0, l);
	if (disque <= 0.0) {
		return vec4(0.0);
	}
	vec3 nl = normalize(vec3(q, sqrt(max(0.0, 1.0 - dot(q, q)))));
	vec3 nlw = nl.x * tangente + nl.y * bit + nl.z * dl;
	float eclaire = clamp(dot(nlw, normalize(dir_soleil)) * 1.3 + 0.2, 0.05, 1.0);
	float mers = texture(bruit, q * 0.35 + dir.xz).r;
	return vec4(mix(claire, sombre, smoothstep(0.42, 0.62, mers)) * eclaire, disque);
}

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, 0.0, 1.0);
	vec3 ds = normalize(dir_soleil);
	float vers_soleil = max(dot(normalize(d.xz + 0.0001), normalize(ds.xz + 0.0001)), 0.0);
	float couchant = clamp(1.0 - abs(ds.y) * 3.2, 0.0, 1.0) * step(-0.22, ds.y);
	// l'atmosphère
	vec3 zen = mix(vec3(0.004, 0.008, 0.03), vec3(0.07, 0.24, 0.62), jour);
	vec3 hor = mix(vec3(0.015, 0.03, 0.07), vec3(0.56, 0.8, 0.9), jour);
	hor = mix(hor, vec3(1.0, 0.58, 0.28), couchant * 0.85 * smoothstep(0.0, 1.0, vers_soleil));
	zen = mix(zen, vec3(0.32, 0.2, 0.42), couchant * 0.35);
	vec3 c = mix(hor, zen, pow(up, 0.48));
	c = mix(c, hor * 0.5, smoothstep(0.0, -0.3, d.y));
	c = mix(c, vec3(0.0), espace);
	float nuitf = max(1.0 - jour, espace);
	// les étoiles, la traînée de la galaxie
	float voit = max(smoothstep(0.7, 0.2, jour), espace);
	vec3 et = champ(d, 95.0, 0.9, 0.34) * 1.25 + champ(d, 210.0, 0.93, 0.3) * 0.8 + champ(d, 330.0, 0.9, 0.3) * 0.7 * espace;
	c += et * voit * smoothstep(-0.02 - espace * 2.0, 0.1 - espace * 2.0, d.y);
	vec3 axe = normalize(vec3(0.35, 0.8, 0.5));
	float bande = 1.0 - abs(dot(d, axe));
	float voie = smoothstep(0.75, 1.0, bande) * texture(bruit, vec2(atan(d.x, d.z) * 0.5, d.y) * 0.8).r;
	c += vec3(0.28, 0.34, 0.5) * voie * nuitf * 0.55;
	// les deux lunes (le jour, leur côté sombre se fond dans le bleu du ciel : on ne voit que le croissant)
	vec4 l1 = lune(d, dir_flux, 0.075, vec3(0.86, 0.92, 1.0), vec3(0.6, 0.7, 0.86));
	c = mix(c, max(c, l1.rgb * mix(1.15, 1.6, nuitf)), l1.a);
	vec4 l2 = lune(d, dir_reflux, 0.032, vec3(1.0, 0.8, 0.6), vec3(0.72, 0.52, 0.4));
	c = mix(c, max(c, l2.rgb * mix(1.15, 1.6, nuitf)), l2.a);
	// le soleil : son disque, son halo
	float s1 = max(dot(d, ds), 0.0);
	c += vec3(1.0, 0.86, 0.6) * (smoothstep(0.9996, 0.99985, s1) * 32.0 + pow(s1, 500.0) * 3.0 + pow(s1, 14.0) * 0.3 * (1.0 - espace));
	// les nuages de beau temps : deux couches de bruit qui glissent, éclairées par le soleil
	if (d.y > 0.0 && espace < 0.98) {
		vec2 uv = d.xz / (d.y + 0.12) * 0.11 + vec2(temps * 0.0016, temps * 0.0006);
		float n = texture(bruit, uv).r * 0.62 + texture(bruit, uv * 2.7 + 0.31).r * 0.28 + texture(bruit, uv * 6.1).r * 0.1;
		float masse = smoothstep(0.5, 0.74, n) * smoothstep(0.0, 0.16, d.y);
		float dedans = smoothstep(0.5, 0.86, n);
		vec3 clair = mix(vec3(0.07, 0.09, 0.14), vec3(1.0, 0.98, 0.95), jour);
		vec3 ombre = mix(vec3(0.03, 0.04, 0.07), vec3(0.6, 0.68, 0.8), jour);
		vec3 nuage = mix(clair, ombre, dedans * 0.75);
		nuage = mix(nuage, vec3(1.0, 0.66, 0.4), couchant * 0.7 * (0.35 + 0.65 * vers_soleil));
		nuage += vec3(1.0, 0.9, 0.7) * pow(s1, 8.0) * 0.5 * jour;
		c = mix(c, nuage, masse * 0.92 * (1.0 - espace));
	}
	COLOR = c;
}
