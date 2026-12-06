shader_type spatial;
render_mode cull_back, depth_draw_opaque;

// V249 : les lettres et les pictogrammes des boutiques de Néopolis, découpés dans l'image des enseignes
// (textures/neo/boutiques_v249.png : R le tracé net). COLOR : la couleur ; UV2.x : 0 lettres peintes,
// 1 vinyle collé sur une vitre ; UV2.y : 1 pour des lettres de métal (dorées).

uniform float nuit : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D atlas : filter_linear_mipmap_anisotropic, repeat_disable;

void fragment() {
	float a = texture(atlas, UV).r;
	if (a < 0.45) {
		discard;
	}
	ALBEDO = COLOR.rgb;
	METALLIC = UV2.y;
	ROUGHNESS = UV2.x > 0.5 ? 0.55 : mix(0.45, 0.22, UV2.y);
	// la nuit, les petites lampes au-dessus de l'enseigne les éclairent
	EMISSION = COLOR.rgb * (UV2.x > 0.5 ? 0.04 : 0.18) * nuit;
}
