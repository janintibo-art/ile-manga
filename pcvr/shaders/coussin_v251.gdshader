// V251 : sous une voiture flottante, la lueur de son coussin d'air sur le sol (un ovale doux, qui bat un
// peu ; à peine visible le jour, franche la nuit). Ajoutée à ce qu'il y a dessous, sans ombre.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

uniform vec3 teinte : source_color = vec3(0.15, 0.75, 1.0);
uniform float nuit : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 d = (UV - 0.5) * 2.0;
	float r = length(d * vec2(1.0, 0.92));
	float a = pow(clamp(1.0 - r, 0.0, 1.0), 1.6);
	float bat = 0.9 + 0.1 * sin(TIME * 7.0 + UV.y * 3.0);
	ALBEDO = teinte * a * bat * mix(0.12, 0.85, nuit);
}
