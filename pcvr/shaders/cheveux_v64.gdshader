shader_type spatial;
// V64 : les cheveux et les barbes — mèches alpha (atlas de brins), reflet anisotrope le long
// des mèches, racines plus sombres, lumière qui traverse les pointes.
// V272 (v272 = vrai) : de loin, les brins fins de l'atlas se moyennent (mip) en un gris à moitié
// transparent que le seuil découpait en lambeaux (« papier déchiré », des trous jusqu'à la peau) : on
// garde la couverture d'un niveau de mip à l'autre (alpha × (1 + 0,2 × mip)). Et la teinte des brins ne
// vient plus des couleurs de l'atlas (des taches grises entre les brins, des écailles de loin) mais d'un
// fil à fil calculé le long de la mèche (qui s'efface avec la distance) et de l'épaisseur des brins.
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 couleur : source_color = vec3(0.2, 0.13, 0.08);
uniform float racine = 0.7;
uniform float seuil = 0.42;
uniform float coupe = 99.0;      // sous un chapeau : pas de mèches au-dessus de cette hauteur (repos)
uniform bool v272 = false;
uniform float garde_mip = 0.25; // V272 : la couverture gardée par niveau de mip (au-delà du premier)

varying float ry;

void vertex() {
	ry = CUSTOM0.x;
}

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	if (ry > coupe) {
		discard;
	}
	vec4 t = texture(tex, UV);
	float v = UV.y;
	// les cheveux blancs ne sont jamais d'un blanc pur : on plafonne la teinte (sinon le ciel les bleuit)
	vec3 base = couleur;
	float m = max(base.r, max(base.g, base.b));
	if (m > 0.62) {
		base *= 0.62 / m;
	}
	// les cheveux clairs montrent davantage les brins (plus de contraste entre eux)
	float clair = smoothstep(0.25, 0.6, m);
	vec3 brin;
	float a = t.a;
	if (v272) {
		// la couverture : le niveau de mip (taille de la texture à l'écran)
		vec2 px = UV * vec2(textureSize(tex, 0));
		vec2 ddx = dFdx(px);
		vec2 ddy = dFdy(px);
		float mip = max(0.0, 0.5 * log2(max(dot(ddx, ddx), dot(ddy, ddy))));
		// (de près, mip < 1 : les brins fins de l'atlas restent tels quels)
		a = clamp(a * (1.0 + max(mip - 1.0, 0.0) * garde_mip), 0.0, 1.0);
		// le fil à fil : une teinte par brin (le long de V), lissée entre voisins, effacée de loin
		float fx = UV.x * 620.0;
		float i0 = floor(fx);
		float sv = mix(hash11(i0), hash11(i0 + 1.0), smoothstep(0.0, 1.0, fract(fx)));
		float fx2 = UV.x * 150.0 + 7.0;
		float i2 = floor(fx2);
		float sv2 = mix(hash11(i2), hash11(i2 + 1.0), smoothstep(0.0, 1.0, fract(fx2)));
		float loin = clamp(fwidth(fx) * 0.8, 0.0, 1.0);
		float fil = mix(sv - 0.5, 0.0, loin) * mix(0.16, 0.24, clair) + (sv2 - 0.5) * mix(0.1, 0.16, clair);
		// là où les brins se croisent (alpha plein), la mèche est plus claire ; entre eux, l'ombre des brins
		// du dessous : le relief des brins, au même niveau de mip que leur découpe
		// de près, les couleurs des brins de l'atlas ; de plus loin (mip 1 à 3), le fil à fil calculé
		vec3 atlas = mix(t.rgb, t.rgb * t.rgb / 0.7, clair);
		vec3 calc = vec3((0.8 + 0.18 * t.a) * (1.0 + 0.7 * fil));
		brin = mix(atlas, calc, smoothstep(1.0, 3.0, mip));
	} else {
		brin = mix(t.rgb, t.rgb * t.rgb / 0.7, clair);
	}
	vec3 c = base * brin * COLOR.rgb * mix(racine, 1.0, smoothstep(0.0, 0.3, v));
	ALBEDO = c;
	AO = mix(0.55, 1.0, smoothstep(0.0, 0.5, v));
	AO_LIGHT_AFFECT = 0.0;
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = seuil;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ROUGHNESS = 0.55;
	SPECULAR = 0.25;
	ANISOTROPY = 0.7;
	ANISOTROPY_FLOW = vec2(1.0, 0.0);
	BACKLIGHT = c * 0.5;
}
