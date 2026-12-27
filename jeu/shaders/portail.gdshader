shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// le portail d'un temple : un tourbillon qui tire vers un point de lumière, et qui épouse la forme de sa porte
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float eveil = 1.0;
uniform vec2 taille = vec2(5.9, 5.7);
uniform float carre = 0.0;   // 0 : sous une arche ; 1 : dans une porte droite
uniform vec3 nuit_ : source_color = vec3(0.35, 0.22, 0.55);
uniform vec3 bras_ : source_color = vec3(0.68, 0.44, 0.87);
uniform vec3 eclat_ : source_color = vec3(0.99, 0.70, 0.87);
uniform vec3 bord_ : source_color = vec3(0.91, 0.77, 1.0);
void fragment() {
	vec2 p = (UV - vec2(0.5, mix(0.52, 0.5, carre))) * taille; vec2 b = abs(p) / (taille * 0.5);
	// dans une porte droite, les anneaux du tourbillon s'étirent vers les coins à mesure qu'ils s'éloignent du centre
	float q = pow(pow(b.x, 5.0) + pow(b.y, 5.0), 0.2); float rond = length(p); float r = mix(rond, mix(rond, q * 2.75, smoothstep(0.1, 1.0, q)), carre); float a = atan(p.y, p.x); float t = TIME * 0.35;
	float s = a / TAU * 3.0 + log(r + 0.18) * 1.25 + t * 1.6; float n = texture(bruit, vec2(a / TAU * 2.0 + t * 0.10, log(r + 0.2) * 0.45 + t * 0.55)).r;
	float bras = smoothstep(0.30, 0.0, abs(fract(s + n * 0.35) - 0.5)); float fil = smoothstep(0.07, 0.0, abs(fract(s * 2.0 + n * 0.6) - 0.5));
	vec3 c = mix(nuit_, bras_, bras); c = mix(c, eclat_, bras * smoothstep(0.55, 0.75, n) * 0.9); c += vec3(1.0, 0.82, 0.50) * fil * smoothstep(3.0, 0.4, r) * 0.55;
	c = mix(vec3(1.0, 0.93, 0.72), c, smoothstep(0.10, 0.95, r + 0.10 * sin(a * 5.0 - TIME * 2.0)));
	vec2 g = vec2(a * 5.0, log(r + 0.1) * 6.0 + TIME * 1.4); vec2 i = floor(g); float h = fract(sin(dot(i, vec2(41.3, 289.1))) * 4375.5); c += vec3(1.0, 0.95, 0.8) * step(0.90, h) * smoothstep(0.32, 0.05, length(fract(g) - 0.5));
	float arche = smoothstep(2.2, 2.95, length(vec2(p.x, max(-p.y - 0.0, 0.0)))); float droit = smoothstep(0.80, 1.0, max(b.x, b.y) + 0.03 * sin(a * 9.0 + TIME * 1.6)); c = mix(c, bord_, mix(arche * 0.6, droit * 0.85, carre));
	ALBEDO = c * mix(0.35, 1.0, eveil);
}
