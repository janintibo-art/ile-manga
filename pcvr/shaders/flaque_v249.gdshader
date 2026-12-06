shader_type spatial;
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled;

// V249 : la lumière d'une boutique ouverte, le soir, sur le trottoir devant elle. UV.x de 0 à 1 le long de la
// vitrine, UV.y de 0 (au pied de la vitrine) à 1 (vers la rue) ; COLOR : la couleur de sa lumière, et en .a
// ses heures (comme shaders/vitrine_v249) ; UV2.x : sa graine.

uniform float nuit : hint_range(0.0, 1.0) = 0.0;
uniform float heure = 15.0;

bool ouvert(int prof, float h, float s) {
	float d = (s - 0.5) * 1.0;
	if (prof == 0) { return h > 8.0 + d && h < 20.0 + d; }
	if (prof == 1) { return h > 10.0 + d && h < 23.0 + d; }
	if (prof == 2) { return true; }
	if (prof == 3) { return h > 17.0 + d || h < 3.5 + d; }
	if (prof == 5) { return h > 6.5 + d && h < 19.5 + d; }
	return false;
}

void fragment() {
	int prof = int(round(COLOR.a * 255.0)) & 7;
	float k = smoothstep(1.0, 0.05, UV.y) * smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
	float on = ouvert(prof, heure, UV2.x) ? 1.0 : 0.0;
	ALBEDO = COLOR.rgb * k * k * 0.5 * smoothstep(0.25, 0.85, nuit) * on;
}
