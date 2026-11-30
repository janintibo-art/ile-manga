shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// V222 : le dessous du disque d'Ysmara : une roche sombre qui descend en pointe vers le vide, veinée de
// cristaux qui luisent (on la voit du bord, par les gouffres des récifs, et de l'espace).
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 origine;
uniform float nuit = 0.0;

varying vec3 pm;

void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 q = pm - origine;
	float a = atan(q.x, q.z);
	float n1 = texture(bruit, vec2(a * 2.0, q.y * 0.004)).r;
	float n2 = texture(bruit, vec2(a * 9.0, q.y * 0.02)).r;
	float strate = sin(q.y * 0.08 + n1 * 8.0) * 0.5 + 0.5;
	ALBEDO = mix(vec3(0.07, 0.05, 0.08), vec3(0.22, 0.15, 0.2), strate * 0.6 + n2 * 0.4);
	ROUGHNESS = 0.85;
	float v = 1.0 - smoothstep(0.0, 0.02, abs(n2 - 0.5));
	EMISSION = mix(vec3(0.15, 0.8, 1.0), vec3(0.8, 0.3, 1.0), n1) * v * (0.4 + nuit * 1.4);
}
