shader_type spatial;
render_mode unshaded, cull_disabled;
// V221 : l'ennemi vaincu se consume — second temps. Son corps, changé par le premier temps (consume.gdshader)
// en lumière, en charbon ou en glace, s'en va : il est rongé pour de bon (plus rien n'est dessiné là où le
// front est passé, son ombre part avec lui), d'un côté d'abord — celui d'où vient le souffle — et le bord de
// ce qui reste rougeoie. Cette matière remplace celle du corps (material_override).
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 lueur = vec3(1.0, 0.62, 0.25);
uniform vec3 reste = vec3(1.0, 0.93, 0.78);
uniform float veines = 0.3;
uniform float t = 0.0;            // de 0 à 1
uniform float intensite = 3.0;
uniform vec3 centre = vec3(0.0);  // le milieu du corps
uniform vec3 souffle = vec3(1.0, 0.0, 0.0);
uniform float rayon = 1.0;
varying vec3 pm;

void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float nuage(vec3 p) {
	return texture(bruit, p.xz * 0.9 + vec2(p.y * 0.7, p.y * 0.3)).r * 0.6
		+ texture(bruit, p.zy * 2.1 + vec2(p.x * 0.5, 0.0)).r * 0.4;
}

vec3 matiere(vec3 p, float bord) {
	float g = texture(bruit, p.xy * 1.7 + vec2(p.z * 1.3, p.z * 0.6)).r;
	float veine = 1.0 - smoothstep(0.0, 0.04, abs(g - 0.5));
	vec3 c = reste * (0.8 + 0.4 * g) + lueur * intensite * veine * veines;
	return mix(c, lueur * intensite * 0.8, bord * 0.7);
}

void fragment() {
	float bord = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.5);
	float pousse = clamp(dot(pm - centre, souffle) / max(rayon, 0.1), -1.0, 1.0);
	// (ce qui est sous le vent part en dernier)
	float d = nuage(pm) * 0.72 + (0.5 + pousse * 0.5) * 0.28;
	float seuil = t * 1.3 - 0.15;
	float braise = 1.0 - smoothstep(seuil, seuil + 0.09, d);
	ALBEDO = mix(matiere(pm, bord), lueur * intensite * 1.3, braise);
	ALPHA = step(seuil, d);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
