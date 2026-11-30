shader_type sky;
// V222 : le ciel d'Ysmara. Deux soleils (Vespa, grand et orange ; Ilo, petit et blanc), une grande lune
// pâle cerclée d'anneaux, visible le jour comme la nuit ; un ciel violet le jour, rose et or au couchant ;
// la nuit, des étoiles, une nébuleuse et des aurores au-dessus de la banquise. « espace » (0 à 1) : on
// quitte l'atmosphère — le ciel devient noir, les étoiles innombrables.
uniform vec3 dir_soleil = vec3(0.3, 0.8, 0.5);
uniform vec3 dir_soleil2 = vec3(-0.5, 0.6, 0.3);
uniform vec3 dir_lune = vec3(-0.35, 0.45, -0.82);
uniform float jour = 1.0;           // 0 la nuit, 1 le plein jour
uniform float espace = 0.0;
uniform float temps = 0.0;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec3 etoiles(vec3 d, float densite) {
	vec2 uv = vec2(atan(d.x, d.z) / 6.2832 + 0.5, d.y * 0.5 + 0.5) * vec2(900.0, 450.0);
	vec2 cel = floor(uv);
	float h = hash(cel);
	float seuil = 1.0 - densite;
	if (h < seuil) {
		return vec3(0.0);
	}
	vec2 f = fract(uv) - 0.5 - (vec2(hash(cel + 7.1), hash(cel + 3.3)) - 0.5) * 0.6;
	float p = smoothstep(0.22, 0.0, length(f));
	float v = (h - seuil) / densite;
	vec3 teinte = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.85, 0.7), hash(cel + 1.7));
	return teinte * p * (0.4 + v * 2.5);
}

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, 0.0, 1.0);
	// l'atmosphère
	float couchant = clamp(1.0 - abs(dir_soleil.y) * 3.0, 0.0, 1.0) * step(-0.2, dir_soleil.y);
	vec3 zen = mix(vec3(0.015, 0.01, 0.04), vec3(0.24, 0.16, 0.52), jour);
	vec3 hor = mix(vec3(0.05, 0.03, 0.09), vec3(0.78, 0.58, 0.82), jour);
	hor = mix(hor, vec3(1.0, 0.45, 0.35), couchant * 0.7 * smoothstep(0.0, 1.0, max(dot(normalize(d.xz + 0.0001), normalize(dir_soleil.xz + 0.0001)), 0.0)));
	vec3 c = mix(hor, zen, pow(up, 0.42));
	c = mix(c, hor * 0.35, smoothstep(0.0, -0.25, d.y));
	// l'espace
	c = mix(c, vec3(0.0), espace);
	float nuitf = max(1.0 - jour, espace);
	// les étoiles et la nébuleuse
	c += etoiles(d, mix(0.012, 0.03, espace)) * nuitf * step(-0.05 + espace * -2.0, d.y);
	vec2 nu = vec2(atan(d.x, d.z) * 0.6, d.y * 1.4);
	float neb = texture(bruit, nu * 0.35 + 0.1).r * texture(bruit, nu * 0.9 - 0.3).r;
	c += mix(vec3(0.35, 0.1, 0.55), vec3(0.1, 0.4, 0.6), texture(bruit, nu * 0.2).r) * smoothstep(0.25, 0.6, neb) * nuitf * 0.5;
	// les aurores (au nord, la nuit)
	float au = smoothstep(0.05, 0.35, d.y) * smoothstep(0.0, 0.6, -d.z) * (1.0 - espace);
	float rideau = texture(bruit, vec2(d.x * 1.3 + temps * 0.01, d.y * 0.25)).r;
	c += mix(vec3(0.1, 1.0, 0.5), vec3(0.7, 0.2, 1.0), d.y * 2.0) * pow(rideau, 4.0) * au * (1.0 - jour) * 2.5;
	// la lune et ses anneaux : on se place dans le plan de la lune (q : 1 au bord de son disque)
	float l = dot(d, dir_lune);
	float rl = 0.085;
	vec3 tangente = normalize(cross(dir_lune, vec3(0.0, 1.0, 0.0)));
	vec3 bit = cross(tangente, dir_lune);
	vec2 q = vec2(dot(d, tangente), dot(d, bit)) / sin(rl);
	float dq = length(q);
	float devant = step(0.0, l);
	float disque = smoothstep(1.02, 0.98, dq) * devant;
	// les anneaux : une ellipse inclinée (vue de biais), de 1,45 à 2,35 fois le rayon de la lune
	float ca = cos(0.45);
	float sa = sin(0.45);
	vec2 qr = vec2(ca * q.x - sa * q.y, sa * q.x + ca * q.y);
	vec2 e = vec2(qr.x, qr.y / 0.28);
	float re = length(e);
	float bande = smoothstep(1.4, 1.5, re) * smoothstep(2.4, 2.25, re) * devant;
	bande *= 0.55 + 0.25 * sin(re * 26.0) + 0.2 * sin(re * 61.0);
	// (la moitié haute de l'anneau passe derrière la lune)
	float cache = disque * step(0.0, qr.y);
	if (disque > 0.0) {
		vec3 nl = normalize(vec3(q, sqrt(max(0.0, 1.0 - dot(q, q)))));
		vec3 nlw = nl.x * tangente + nl.y * bit + nl.z * dir_lune;
		float eclaire = clamp(dot(nlw, dir_soleil) * 1.2 + 0.15, 0.04, 1.0);
		float mers = texture(bruit, q * 0.6 + 0.3).r;
		vec3 lune = mix(vec3(0.75, 0.72, 0.85), vec3(0.45, 0.42, 0.6), smoothstep(0.45, 0.65, mers)) * eclaire * 1.6;
		c = mix(c, lune, disque * mix(0.75, 1.0, nuitf));
	}
	c = mix(c, vec3(0.88, 0.82, 0.95) * mix(0.75, 1.25, jour), clamp(bande, 0.0, 1.0) * 0.6 * (1.0 - cache));
	// les soleils (le disque, et le halo dans l'air)
	float s1 = max(dot(d, normalize(dir_soleil)), 0.0);
	float s2 = max(dot(d, normalize(dir_soleil2)), 0.0);
	c += vec3(1.0, 0.55, 0.25) * (smoothstep(0.99955, 0.9998, s1) * 30.0 + pow(s1, 400.0) * 3.0 + pow(s1, 12.0) * 0.25 * (1.0 - espace));
	c += vec3(0.8, 0.9, 1.0) * (smoothstep(0.99985, 0.99993, s2) * 40.0 + pow(s2, 900.0) * 2.0 + pow(s2, 30.0) * 0.12 * (1.0 - espace));
	COLOR = c;
}
