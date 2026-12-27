shader_type canvas_item;
render_mode unshaded;
// La page qui tourne : une feuille passe d'un côté à l'autre du pli du milieu. Son recto est l'ancienne page (avant), son verso la nouvelle, déjà peinte dessous
uniform sampler2D avant : filter_linear;
uniform sampler2D ecran : hint_screen_texture, filter_linear;
uniform float u = 0.0;  // de 0 à 1
uniform float sens = 1.0;  // 1 : de gauche à droite
uniform vec4 lettre;  // milieu x, demi-largeur, haut, bas, en fractions de l'écran
uniform vec4 encre : source_color;

void fragment() {
	float s = (SCREEN_UV.x - lettre.x) / lettre.y * sens;
	float a = -cos(PI * u);
	float l = max(abs(a), 0.001);
	float cote = a < 0.0 ? -1.0 : 1.0;
	float k = s * cote / l;  // place sur la feuille : 0 au pli, 1 à son bord
	float mi = (lettre.z + lettre.w) * 0.5;
	// levée vers nous, la feuille grandit un peu vers son bord
	float g = 1.0 + 0.10 * (1.0 - l) * clamp(k, 0.0, 1.0);
	float y = mi + (SCREEN_UV.y - mi) / g;
	bool feuille = k >= 0.0 && k <= 1.0 && y > lettre.z && y < lettre.w;
	bool dedans = abs(s) <= 1.0 && SCREEN_UV.y > lettre.z && SCREEN_UV.y < lettre.w;
	if (feuille) {
		vec2 p = vec2(lettre.x + sens * cote * k * lettre.y, y);
		vec3 c = a < 0.0 ? texture(avant, p).rgb : textureLod(ecran, p, 0.0).rgb;
		c *= mix(0.80, 1.0, l) - 0.10 * (1.0 - l) * k;
		float trait = 0.0035 / l;
		c = mix(c, encre.rgb, smoothstep(1.0 - trait, 1.0 - trait * 0.6, k) * (1.0 - smoothstep(0.80, 0.95, l)));
		COLOR = vec4(c, 1.0);
	} else if (dedans) {
		// dessous : l'ancienne page du côté où la feuille va se poser, la nouvelle de l'autre
		vec3 c = s > 0.0 ? texture(avant, SCREEN_UV).rgb : textureLod(ecran, SCREEN_UV, 0.0).rgb;
		float d = s * cote - l;
		float o = d > 0.0 ? 0.28 * exp(-d * 7.0) * (1.0 - l * l) : 0.0;
		COLOR = vec4(c * (1.0 - o), 1.0);
	} else {
		COLOR = vec4(0.0);
	}
}
