// V283 : la lumière du phare qu'un robot de « Lueurs & Cie » est en train de boire (collecteur_v282.boire) : un
// filet doux, avec des brins qui s'enroulent et des perles qui filent de la lentille vers son nez.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 couleur = vec3(1.0, 0.64, 0.2);
uniform float force : hint_range(0.0, 2.0) = 1.0;

varying vec3 wpos;
varying vec3 wnrm;
varying float haut;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	haut = VERTEX.y + 0.5; // 0 : la lentille ; 1 : le nez du robot
}

void fragment() {
	vec3 vers = CAMERA_POSITION_WORLD - wpos;
	float d = length(vers);
	float coeur = pow(abs(dot(normalize(wnrm), vers / max(d, 0.001))), 3.0);
	float brin = 0.5 + 0.5 * sin((UV.x * 2.0 + haut * 3.5) * TAU - TIME * 13.0);
	float perle = pow(max(0.5 + 0.5 * sin(haut * 34.0 - TIME * 24.0), 0.0), 8.0);
	float bouts = smoothstep(0.0, 0.08, haut) * (1.0 - smoothstep(0.97, 1.0, haut));
	float a = force * coeur * (0.32 + 0.42 * brin * brin + 0.6 * perle) * bouts * smoothstep(0.7, 3.4, d);
	ALBEDO = mix(couleur, vec3(1.0, 0.92, 0.7), perle * 0.6);
	ALPHA = clamp(a, 0.0, 1.0);
}
