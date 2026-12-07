// V251 : les lumières des voitures flottantes de Néopolis (phares, feux arrière, liserés, patins du coussin
// d'air). La couleur est celle du sommet (COLOR : blanc des phares, rouge des feux, cyan des patins) ; la
// nuit, tout brille plus fort. Les feux arrière s'allument franchement au freinage : INSTANCE_CUSTOM.r (les
// voitures de la circulation, dessinées ensemble) ou « frein » (la voiture qu'on conduit).
shader_type spatial;
render_mode unshaded, cull_back;

uniform float nuit : hint_range(0.0, 1.0) = 0.0;
uniform float frein : hint_range(0.0, 1.0) = 0.0;
uniform float force = 1.0;
varying float v_frein;

void vertex() {
	v_frein = max(frein, INSTANCE_CUSTOM.r);
}

void fragment() {
	// les feux arrière (le rouge domine) : plus vifs au freinage ; le reste : selon l'heure
	float rouge = step(0.6, COLOR.r) * step(COLOR.g, 0.35);
	float e = force * mix(1.2, 2.6, nuit) * (1.0 + rouge * v_frein * 1.8);
	ALBEDO = COLOR.rgb * e;
}
