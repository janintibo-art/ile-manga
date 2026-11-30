shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// V221 : l'ennemi vaincu se consume — premier temps. Posé par-dessus sa matière (material_overlay) : un front
// de braise parcourt son corps (il suit un bruit accroché au monde : jamais une ligne droite) et le change
// en autre chose : une forme de lumière pâle, un corps calciné veiné de braise s'il brûlait, de la glace
// s'il était gelé (« reste »). Quand tout le corps est changé, le second temps (cendre.gdshader, la même
// matière « reste ») le fait partir en poussière.
uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform vec3 lueur = vec3(1.0, 0.62, 0.25);
uniform vec3 reste = vec3(1.0, 0.93, 0.78);
uniform float veines = 0.3;       // la force des veines de lumière dans ce qui reste
uniform float t = 0.0;            // de 0 à 1
uniform float intensite = 3.0;
varying vec3 pm;

void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float nuage(vec3 p) {
	return texture(bruit, p.xz * 0.9 + vec2(p.y * 0.7, p.y * 0.3)).r * 0.6
		+ texture(bruit, p.zy * 2.1 + vec2(p.x * 0.5, 0.0)).r * 0.4;
}

// Ce que le front laisse derrière lui : la couleur « reste », nuancée, veinée de lumière, ourlée d'une lueur.
vec3 matiere(vec3 p, float bord) {
	float g = texture(bruit, p.xy * 1.7 + vec2(p.z * 1.3, p.z * 0.6)).r;
	float veine = 1.0 - smoothstep(0.0, 0.04, abs(g - 0.5));
	vec3 c = reste * (0.8 + 0.4 * g) + lueur * intensite * veine * veines;
	return mix(c, lueur * intensite * 0.8, bord * 0.7);
}

void fragment() {
	float n = nuage(pm);
	float seuil = t * 1.5 - 0.25;
	float front = smoothstep(seuil - 0.14, seuil, n) * (1.0 - smoothstep(seuil, seuil + 0.04, n));
	float deja = 1.0 - smoothstep(seuil - 0.05, seuil, n);
	float bord = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.5);
	ALBEDO = mix(matiere(pm, bord), lueur * intensite, front);
	ALPHA = clamp(max(front, deja) + bord * smoothstep(0.0, 0.3, t) * 0.5 * (1.0 - deja), 0.0, 1.0);
}
