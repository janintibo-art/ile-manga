shader_type spatial;
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled;

// V249 : les enseignes au néon des boutiques de Néopolis, découpées dans l'image des enseignes
// (textures/neo/boutiques_v249.png : R le tube, G son halo). COLOR : la couleur du gaz ; UV2.y : une graine
// pour un néon fatigué qui clignote (0 : il ne clignote pas).

uniform float nuit : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D atlas : filter_linear_mipmap_anisotropic, repeat_disable;

void fragment() {
	vec4 a = texture(atlas, UV);
	float clig = 1.0;
	if (UV2.y > 0.0) {
		float t = floor(TIME * 9.0 + UV2.y * 57.0);
		clig = step(0.1, fract(sin(t * 12.9898 + UV2.y * 78.233) * 43758.5453)) * (0.85 + 0.15 * step(0.5, fract(TIME * 0.4 + UV2.y)));
	}
	float f = mix(0.85, 2.4, nuit) * clig;
	ALBEDO = (COLOR.rgb * (a.r * 1.1 + a.g * mix(0.25, 0.6, nuit)) + vec3(a.r * 0.45)) * f;
}
