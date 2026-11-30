shader_type spatial;
render_mode cull_disabled;
// V224 : un Givré, le peuple du héros. Le maillage et la texture du héros, où l'on reconnaît à la couleur
// la peau (jaune), le cuir (sombre), le métal (clair), et à la place sur le corps la crête et le visage
// (la position au repos de chaque sommet arrive dans CUSTOM0). La peau, le cuir et la crête prennent la
// teinte de chacun ; le visage peint est effacé et redessiné : des yeux et une bouche de sourire, qui
// clignent, parlent et suivent l'humeur.

uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 peau : source_color = vec3(1.0, 0.8, 0.0);
uniform vec3 tenue : source_color = vec3(0.1, 0.1, 0.1);
uniform float tenue_force : hint_range(0.0, 1.0) = 0.0;
uniform vec3 crete : source_color = vec3(0.1, 0.1, 0.1);
uniform float crete_force : hint_range(0.0, 1.0) = 0.0;
uniform float chauve = 0.0;
uniform vec3 tete_c = vec3(0.0, 1.3495, 0.0208);
uniform float tete_r = 0.199;
uniform int yeux = 0;                 // 0 ovales, 1 malins (ceux du héros), 2 rieurs, 3 clin d'œil, 4 ronds, 5 endormis
uniform float humeur : hint_range(-1.0, 1.0) = 0.6;
uniform float sourcils : hint_range(-1.0, 1.0) = 0.0;   // -1 froncés … +1 étonnés ; 0 : pas de sourcils
uniform float parle : hint_range(0.0, 1.0) = 0.0;
uniform float phase = 0.0;
uniform float lueur = 1.0;            // la part de couleur qui luit d'elle-même (comme le héros)
uniform float joues = 0.0;            // des pommettes roses

varying vec3 bp;

void vertex() {
	bp = CUSTOM0.xyz;
}

float ovale(vec2 p, vec2 c, vec2 r) {
	vec2 q = (p - c) / r;
	return 1.0 - smoothstep(0.82, 1.0, length(q));
}

float trait(vec2 p, vec2 a, vec2 b, float e) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return 1.0 - smoothstep(e * 0.7, e, length(pa - ba * h));
}

void fragment() {
	vec3 t = texture(tex, UV).rgb;
	float lum = dot(t, vec3(0.3, 0.59, 0.11));
	float mx = max(t.r, max(t.g, t.b));
	float mn = min(t.r, min(t.g, t.b));
	float jaune = smoothstep(0.45, 0.62, t.r) * smoothstep(0.12, 0.3, t.r - t.b);
	float metal = (1.0 - jaune) * smoothstep(0.3, 0.5, lum) * (1.0 - smoothstep(0.12, 0.3, mx - mn));
	float sombre = (1.0 - jaune) * (1.0 - metal);

	vec3 d = (bp - tete_c) / tete_r;
	float rr = length(d);
	// la tête : la boule et ce qui en dépasse (la crête, la natte dans le dos)
	float dehors = smoothstep(1.04, 1.08, rr);
	float zone_crete = dehors * step(rr, 2.3) * max(step(-0.25, d.y), step(d.z, -0.45) * step(-1.05, d.y) * step(abs(d.x), 0.45));
	float sur_boule = (1.0 - dehors) * step(0.8, rr) * step(-0.98, d.y);
	float devant = sur_boule * smoothstep(0.1, 0.25, d.z);

	vec3 ton_peau = peau * (0.35 + 0.65 * clamp(lum / 0.72, 0.0, 1.25));
	vec3 col = mix(t, ton_peau, jaune);
	// le cuir
	float g = pow(lum, 0.4545);
	vec3 cuir = tenue * (0.07 + g * 3.4);
	col = mix(col, cuir, sombre * tenue_force * (1.0 - zone_crete) * (1.0 - sur_boule));
	// la crête
	vec3 poil = crete * (0.2 + g * 5.5);
	col = mix(col, poil, sombre * crete_force * zone_crete);
	// le crâne nu : plus de racines sombres
	col = mix(col, peau * 0.92, sombre * sur_boule * (1.0 - devant) * chauve);

	// --- le visage : on efface celui qui est peint, on dessine le nôtre
	if (devant > 0.0) {
		vec3 fond = peau * (0.84 + 0.16 * d.z);
		vec2 f = d.xy;
		float temps = TIME + phase * 7.0;
		float cligne = 1.0 - smoothstep(0.0, 0.03, abs(fract(temps * 0.23 + phase) - 0.5) - 0.47);   // 1 : ouverts ; 0 : fermés, un instant
		float encre = 0.0;
		float blanc = 0.0;
		vec2 og = vec2(-0.3, 0.22);
		vec2 od = vec2(0.3, 0.22);
		float h_oeil = 0.17 * max(cligne, 0.12);
		if (yeux == 0) {
			encre = max(ovale(f, og, vec2(0.085, h_oeil)), ovale(f, od, vec2(0.085, h_oeil)));
		} else if (yeux == 1) {
			float o = max(ovale(f, og, vec2(0.1, h_oeil * 0.8)), ovale(f, od, vec2(0.1, h_oeil * 0.8)));
			// la paupière en biais, comme le héros
			float biais = smoothstep(-0.01, 0.02, (f.y - 0.25) - (0.22 - abs(f.x) ) * -0.45 - 0.02);
			encre = o * (1.0 - biais);
			encre = max(encre, trait(f, vec2(-0.44, 0.44), vec2(-0.16, 0.3), 0.035));
			encre = max(encre, trait(f, vec2(0.44, 0.44), vec2(0.16, 0.3), 0.035));
		} else if (yeux == 2) {
			for (int k = 0; k < 2; k++) {
				vec2 c = k == 0 ? og : od;
				vec2 q = f - c;
				float y_arc = 0.07 - q.x * q.x * 7.0;
				encre = max(encre, (1.0 - smoothstep(0.022, 0.034, abs(q.y - y_arc))) * step(abs(q.x), 0.12));
			}
		} else if (yeux == 3) {
			encre = ovale(f, og, vec2(0.085, h_oeil));
			vec2 q = f - od;
			float y_arc = 0.05 - q.x * q.x * 6.0;
			encre = max(encre, (1.0 - smoothstep(0.022, 0.034, abs(q.y - y_arc))) * step(abs(q.x), 0.12));
		} else if (yeux == 4) {
			float hb = 0.19 * max(cligne, 0.1);
			blanc = max(ovale(f, og, vec2(0.15, hb)), ovale(f, od, vec2(0.15, hb)));
			encre = max(ovale(f, og + vec2(0.02, -0.02), vec2(0.07, min(0.09, hb))), ovale(f, od + vec2(-0.02, -0.02), vec2(0.07, min(0.09, hb))));
		} else {
			float o = max(ovale(f, og, vec2(0.1, 0.13)), ovale(f, od, vec2(0.1, 0.13)));
			encre = o * (1.0 - smoothstep(0.2, 0.23, f.y));
			encre = max(encre, trait(f, og + vec2(-0.11, 0.02), og + vec2(0.11, 0.02), 0.028));
			encre = max(encre, trait(f, od + vec2(-0.11, 0.02), od + vec2(0.11, 0.02), 0.028));
		}
		// les sourcils
		if (abs(sourcils) > 0.05 && yeux != 1) {
			float pente = -0.14 * sourcils;
			float haut = 0.47 + 0.05 * max(sourcils, 0.0);
			encre = max(encre, trait(f, vec2(-0.42, haut + pente), vec2(-0.18, haut - pente), 0.03));
			encre = max(encre, trait(f, vec2(0.42, haut + pente), vec2(0.18, haut - pente), 0.03));
		}
		// la bouche : un arc qui suit l'humeur ; elle s'ouvre quand il parle
		float w = 0.44;
		float s = 0.2 * humeur;
		float xn = clamp(f.x / w, -1.0, 1.0);
		float y_b = -0.3 - s * (1.0 - xn * xn) + s * 0.4;
		float bouche = (1.0 - smoothstep(0.03, 0.045, abs(f.y - y_b))) * (1.0 - smoothstep(w - 0.03, w, abs(f.x)));
		float ouvre = parle * (0.55 + 0.45 * sin(temps * 13.0)) ;
		float trou = ovale(f, vec2(0.0, -0.33 - s * 0.45), vec2(0.2 + 0.05 * humeur, 0.03 + 0.14 * ouvre)) * step(0.02, ouvre);
		float langue = ovale(f, vec2(0.0, -0.4 - s * 0.45 - 0.05 * ouvre), vec2(0.12, 0.07 * ouvre)) * trou;
		encre = max(encre, max(bouche, trou));
		vec3 visage = fond;
		// les pommettes
		float pom = max(ovale(f, vec2(-0.52, -0.08), vec2(0.13, 0.09)), ovale(f, vec2(0.52, -0.08), vec2(0.13, 0.09)));
		visage = mix(visage, vec3(1.0, 0.45, 0.35), pom * joues * 0.55);
		visage = mix(visage, vec3(0.97), blanc);
		visage = mix(visage, vec3(0.07, 0.045, 0.02), encre);
		visage = mix(visage, vec3(0.8, 0.2, 0.2), langue);
		col = mix(col, visage, devant * step(abs(f.x), 0.85) );
		metal *= 1.0 - devant;
	}

	ALBEDO = col;
	EMISSION = col * lueur;
	ROUGHNESS = mix(0.41, 0.25, metal);
	METALLIC = 1.0;                        // comme le héros : sa couleur est surtout celle qui luit
}
