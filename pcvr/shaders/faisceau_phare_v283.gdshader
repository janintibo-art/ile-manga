// V283 : un faisceau du phare de Port-Azur, la nuit : un cône de lumière douce, de la lanterne vers le large
// (les bords s'effacent, la lumière faiblit au loin, un peu d'air marin y danse). Tout près de nous, il
// s'efface : sur la galerie, il ne nous met pas de voile devant les yeux. force : port_azur_v56._process.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 couleur = vec3(1.0, 0.88, 0.62);
uniform float force : hint_range(0.0, 2.0) = 0.0;

varying vec3 wpos;
varying vec3 wnrm;
varying vec3 axe;

float h2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float bruit(vec2 p) {
	vec2 a = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(a), h2(a + vec2(1.0, 0.0)), f.x), mix(h2(a + vec2(0.0, 1.0)), h2(a + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	axe = normalize((MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	vec3 vers = CAMERA_POSITION_WORLD - wpos;
	float d = length(vers);
	vec3 V = vers / max(d, 0.001);
	// de côté : plus dense au milieu du cône ; quand il passe sur nous et qu'on regarde le phare : tout le cône
	// s'éclaire (mais pas depuis la galerie, dans l'autre sens)
	float bord = max(pow(abs(dot(normalize(wnrm), V)), 2.4), pow(max(dot(axe, V), 0.0), 6.0) * 0.5);
	// UV.y : 0 à la lanterne, 1 au bout
	float loin = clamp(UV.y, 0.0, 1.0);
	float air = 0.8 + 0.4 * bruit(vec2(UV.x * 10.0, loin * 16.0 - TIME * 0.12));
	// (il s'éteint avant le bout du cône : on ne voit pas de bout)
	float a = force * bord * pow(1.0 - loin, 1.6) * (1.0 - smoothstep(0.3, 0.85, loin)) * smoothstep(0.0, 0.012, loin) * air * smoothstep(3.0, 20.0, d);
	ALBEDO = couleur;
	ALPHA = clamp(a, 0.0, 1.0);
}
