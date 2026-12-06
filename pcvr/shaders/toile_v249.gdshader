shader_type spatial;
render_mode cull_disabled;

// V249 : les toiles des boutiques de Néopolis (les stores, leurs lambrequins, les noren des restaurants) et
// l'enseigne du barbier. UV en mètres (x le long, y vers le bas pour un lambrequin) ; COLOR : la couleur ;
// UV2.x : la manière — 0 uni, 1 rayé (avec du crème), 2 lambrequin festonné uni, 3 lambrequin festonné
// rayé, 4 les rayures en spirale de l'enseigne du barbier (elles tournent).

uniform float nuit : hint_range(0.0, 1.0) = 0.0;

varying flat int mode;

void vertex() {
	mode = int(round(UV2.x));
}

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 creme = vec3(0.9, 0.87, 0.78);
	if (mode == 1 || mode == 3) {
		c = mix(c, creme, step(0.5, fract(UV.x / 0.3)));
	}
	if (mode == 2 || mode == 3) {
		float f = fract(UV.x / 0.3) * 2.0 - 1.0;
		if (UV.y > 0.19 + 0.07 * sqrt(max(1.0 - f * f, 0.0))) {
			discard;
		}
	}
	float rough = 0.85;
	if (mode == 4) {
		float st = fract((UV.x + UV.y * 0.8) / 0.16 - TIME * 0.35);
		c = st < 0.33 ? vec3(0.78, 0.08, 0.1) : (st < 0.66 ? vec3(0.95) : vec3(0.08, 0.22, 0.65));
		rough = 0.2;
	}
	// le grain de la toile
	c *= 0.93 + 0.07 * step(0.5, fract(UV.x * 40.0)) * step(0.5, fract(UV.y * 40.0));
	ALBEDO = FRONT_FACING ? c : c * 0.85;
	ROUGHNESS = rough;
	// le jour passe un peu à travers la toile
	BACKLIGHT = c * 0.35 * (1.0 - nuit);
}
