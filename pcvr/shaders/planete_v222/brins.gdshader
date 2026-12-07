shader_type spatial;
render_mode world_vertex_coords, cull_disabled, diffuse_burley, specular_schlick_ggx;
// V226 : les petites choses du sol d'Ysmara, autour du joueur (cailloux, touffes, éclats de cristal,
// petits champignons). Un seul dessin par sorte : quelques milliers d'exemplaires semés une fois pour
// toutes dans un carré de « cote » mètres, que le shader replie autour du joueur (le carré le suit sans
// rien recalculer), pose sur le relief (la même carte que le sol), teinte selon la région, et efface là
// où la sorte n'a rien à faire (une autre région, une pente, l'eau, une ville, le loin).
uniform sampler2D hauteur : filter_nearest, repeat_disable;
uniform sampler2D regions : filter_linear, repeat_disable;
uniform vec3 origine;
uniform float taille = 4096.0;
uniform float bas = -120.0;
uniform vec3 joueur;
uniform float cote = 96.0;
uniform float nuit = 0.0;
uniform vec4 ou = vec4(1.0);             // combien la sorte aime : jungle, désert, banquise, récifs
uniform float ou_centre = 1.0;           // et le cratère
uniform vec3 c_jungle : source_color = vec3(0.2, 0.1, 0.3);
uniform vec3 c_desert : source_color = vec3(0.7, 0.35, 0.2);
uniform vec3 c_glace : source_color = vec3(0.85, 0.9, 0.95);
uniform vec3 c_recifs : source_color = vec3(0.08, 0.07, 0.1);
uniform vec3 c_centre : source_color = vec3(0.5, 0.45, 0.55);
uniform vec4 lueur = vec4(0.0);          // combien elle luit (par région), surtout la nuit
uniform float lueur_centre = 0.0;
uniform float vent = 0.0;                // les touffes ondulent
uniform float rugueux = 0.9;
uniform float metal = 0.0;
uniform vec4 villes[9];                  // x, z, rayon : rien ne pousse sur les places (V252 : neuf ronds, le quartier de la Glacière)

varying vec3 teinte;
varying float luit;
varying float alea;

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

void vertex() {
	// (en coordonnées du monde : VERTEX est déjà posé par l'exemplaire ; son pied est MODEL_MATRIX[3])
	vec3 pied = MODEL_MATRIX[3].xyz;
	vec3 bras = VERTEX - pied;
	vec2 p = pied.xz + cote * round((joueur.xz - pied.xz) / cote);
	vec2 uv = (p - origine.xz) / taille + 0.5;
	float h = HT(uv);
	float e = 1.0 / 1024.0;
	float hx = HT(uv + vec2(e, 0.0)) - HT(uv - vec2(e, 0.0));
	float hz = HT(uv + vec2(0.0, e)) - HT(uv - vec2(0.0, e));
	vec3 n = normalize(vec3(-hx, 8.0, -hz));
	vec4 r = textureLod(regions, uv, 0.0);
	float cen = clamp(1.0 - r.r - r.g - r.b - r.a, 0.0, 1.0);
	alea = INSTANCE_CUSTOM.x;
	// sa place : la sorte aime-t-elle cette région ? (le hasard de l'exemplaire fait des lisières douces)
	float aime = dot(r, ou) + cen * ou_centre;
	float k = step(0.25 + alea * 0.5, aime);
	k *= step(0.4, h) * step(bas + 6.0, h);                      // ni dans l'eau ni dans le vide
	k *= 1.0 - smoothstep(0.16, 0.26, 1.0 - n.y);                 // ni sur les pentes raides
	float d = length(p - joueur.xz);
	k *= 1.0 - smoothstep(cote * 0.36, cote * 0.47, d);           // le loin s'efface (avant le repli)
	for (int i = 0; i < 9; i++) {
		k *= step(villes[i].z, length(p - villes[i].xy));
	}
	// le vent (les touffes) : le haut penche
	float haut = max(bras.y, 0.0);
	bras.xz += vent * haut * vec2(sin(TIME * 1.7 + p.x * 0.3 + alea * 6.0), cos(TIME * 1.3 + p.y * 0.3)) * 0.22;
	// posé sur le relief, couché selon la pente
	vec3 t1 = normalize(cross(n, vec3(0.0, 0.0, 1.0)));
	vec3 t2 = cross(t1, n);
	vec3 w = vec3(p.x, h + origine.y, p.y) + (t1 * bras.x + n * bras.y - t2 * bras.z) * k;
	VERTEX = w;
	NORMAL = normalize(t1 * NORMAL.x + n * NORMAL.y - t2 * NORMAL.z);
	vec3 c = c_jungle * r.r + c_desert * r.g + c_glace * r.b + c_recifs * r.a + c_centre * cen;
	teinte = c * (0.75 + 0.5 * INSTANCE_CUSTOM.y);
	luit = dot(r, lueur) + cen * lueur_centre;
}

void fragment() {
	ALBEDO = teinte * (0.8 + 0.2 * COLOR.r);
	ROUGHNESS = rugueux;
	METALLIC = metal;
	// (COLOR.g : la part du dessin qui luit — le haut d'un éclat, le chapeau d'un champignon)
	EMISSION = teinte * luit * COLOR.g * (0.35 + nuit * 2.2) * (0.8 + 0.4 * sin(TIME * 1.1 + alea * 30.0));
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
