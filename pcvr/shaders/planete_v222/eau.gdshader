shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;
// V222 : l'eau d'Ysmara — une seule surface pour tout le disque, montrée seulement là où le sol est sous
// elle : les lacs phosphorescents de la jungle (des rides de lumière la nuit), la mer gelée de la banquise
// (de la glace), l'anneau d'eau du cratère. Jamais dans le vide.
uniform sampler2D hauteur : filter_nearest, repeat_disable;
uniform sampler2D regions : filter_linear_mipmap, repeat_disable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform vec3 origine;
uniform float taille = 4096.0;
uniform float bas = -120.0;
uniform float nuit = 0.0;

varying vec3 pm;

void vertex() {
	pm = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = (pm.xz - origine.xz) / taille + 0.5;
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		discard;
	}
	vec2 f = uv * 1024.0 - 0.5;
	ivec2 i = ivec2(floor(f));
	vec2 tt = f - floor(f);
	ivec2 m = ivec2(1023);
	float h = mix(mix(texelFetch(hauteur, clamp(i, ivec2(0), m), 0).r, texelFetch(hauteur, clamp(i + ivec2(1, 0), ivec2(0), m), 0).r, tt.x),
		mix(texelFetch(hauteur, clamp(i + ivec2(0, 1), ivec2(0), m), 0).r, texelFetch(hauteur, clamp(i + ivec2(1, 1), ivec2(0), m), 0).r, tt.x), tt.y);
	if (h < bas + 4.0 || h > 0.02) {
		discard;
	}
	vec4 r = texture(regions, uv);
	float prof = clamp(-h / 1.1, 0.0, 1.0);
	float w1 = texture(bruit, pm.xz * 0.05 + vec2(TIME * 0.012, TIME * 0.007)).r;
	float w2 = texture(bruit, pm.xz * 0.13 - vec2(TIME * 0.02, -TIME * 0.011)).r;
	vec3 n = normalize(vec3((w1 - 0.5) * 0.25, 1.0, (w2 - 0.5) * 0.25));
	// l'eau ordinaire (le cratère) et celle de la jungle, plus sombre et violette
	vec3 eau = mix(vec3(0.18, 0.30, 0.45), vec3(0.08, 0.06, 0.18), r.r);
	// la nuit, des rides de lumière dans les lacs de la jungle
	float ride = sin((w1 * 9.0 + w2 * 7.0) * 6.2832 + TIME * 0.8) * 0.5 + 0.5;
	float rare = smoothstep(0.55, 0.75, texture(bruit, pm.xz * 0.008).r);
	vec3 em = vec3(0.1, 0.9, 0.8) * pow(ride, 16.0) * r.r * (0.1 + nuit * 0.9) * prof * rare;
	// la mer gelée : de la glace
	float gel = smoothstep(0.4, 0.6, r.b);
	vec3 glace = mix(vec3(0.66, 0.82, 0.94), vec3(0.85, 0.93, 0.99), w2);
	ALBEDO = mix(eau, glace, gel);
	EMISSION = em * (1.0 - gel);
	ROUGHNESS = mix(0.05, 0.22, gel);
	SPECULAR = 0.5;
	ALPHA = mix(mix(0.45, 0.88, prof), 1.0, gel);
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(n, vec3(0.0, 1.0, 0.0), gel * 0.7), 0.0)).xyz);
}
