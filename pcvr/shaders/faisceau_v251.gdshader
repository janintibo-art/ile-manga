// V251 : la nuit, devant une voiture flottante, la tache de ses phares sur la chaussée (un trapèze qui
// s'élargit et s'éteint au loin). Ajoutée à ce qu'il y a dessous ; rien le jour.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

uniform float nuit : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// UV.y : 0 contre la voiture, 1 au bout du faisceau ; UV.x : d'un bord à l'autre
	float bord = 1.0 - smoothstep(0.32, 0.5, abs(UV.x - 0.5));
	float loin = smoothstep(0.0, 0.12, UV.y) * pow(1.0 - UV.y, 1.7);
	ALBEDO = vec3(1.0, 0.95, 0.85) * bord * loin * nuit * 0.55;
}
