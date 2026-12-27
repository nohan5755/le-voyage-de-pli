shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
#include "commun.gdshaderinc"
global uniform float dore;
// la fumée d'une cheminée : quatorze volutes fondues l'une dans l'autre. Elles sortent serrées, gonflent, s'enroulent, se couchent au vent et s'effilochent.
// Tout est peint sur un carré tourné vers la caméra ; chaque volute garde sa vraie place dans l'espace, et le relief se calcule au pixel
const int N = 14;
const float CADENCE = 0.062;
instance uniform float graine = 0.0;
instance uniform float ampleur = 1.0;
varying flat vec4 ou[N]; // place dans le plan de l'image, avance vers la caméra, rayon
varying flat vec3 centre; varying vec2 p;
float h1(float n) { return fract(sin(n * 78.233) * 43758.5453); }
// l'âge d'une volute, de 0 à 1, puis ses trois tirages au sort, refaits à chaque naissance
vec4 etat(int i, float g, float temps) { float a = temps * CADENCE + (i < 11 ? float(i) / 11.0 : float(i) / 3.0 + 0.13) + g; float k = mod(floor(a), 512.0) * 14.0 + float(i) + g * 97.0; return vec4(fract(a), h1(k), h1(k + 0.37), h1(k + 0.71)); }
void vertex() {
	vec3 v = normalize(vec3(vent.x, 0.0, vent.z) + 1e-4); vec3 w = vec3(-v.z, 0.0, v.x); float g = graine * 6.2832; float bourrasque = 1.0 + 0.30 * sin(TIME * 0.31 + g) + 0.14 * sin(TIME * 0.83 + g * 2.0);
	vec3 bouche = MODEL_MATRIX[3].xyz; centre = (VIEW_MATRIX * vec4(bouche + (vec3(0.0, 2.55, 0.0) + v * 1.05) * ampleur, 1.0)).xyz;
	for (int i = 0; i < N; i++) {
		vec4 et = etat(i, graine, TIME); float t = et.x; vec3 s = et.yzw;
		float petite = step(10.5, float(i)); // les trois dernières sont des volutes folles, plus menues, qui tournent autour du panache
		float y = 4.8 * mix(t, 1.0 - pow(1.0 - t, 1.5), 0.35); float r = mix(0.19 + 0.62 * pow(t, 0.70), 0.08 + 0.25 * sqrt(t), petite) * (0.88 + 0.26 * s.x);
		vec3 q = vec3(0.0, y, 0.0) + v * (2.75 * pow(t, 1.65) * bourrasque) + (w * sin(y * 1.75 - TIME * 0.95 + g) + v * 0.6 * cos(y * 1.45 - TIME * 0.80 + g * 1.7)) * 0.34 * smoothstep(0.02, 0.6, t);
		float o = s.y * 6.2832 + t * 5.0; q += (v * cos(o) + w * sin(o) + vec3(0.0, s.z - 0.5, 0.0)) * mix(0.30 * r, 0.16 + 0.62 * sqrt(t), petite);
		vec3 e = (VIEW_MATRIX * vec4(bouche + q * ampleur, 1.0)).xyz; float f = centre.z / min(e.z, -0.2); // la perspective, ramenée au plan du carré
		ou[i] = vec4(e.xy * f - centre.xy, (e.z - centre.z), r * ampleur * f * smoothstep(-0.03, 0.03, t));
	}
	p = VERTEX.xy * 4.1 * ampleur; VERTEX = centre + vec3(p, 0.0); NORMAL = vec3(0.0, 0.0, 1.0); POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}
void fragment() {
	vec3 soleil = normalize((VIEW_MATRIX * vec4(-0.45, 0.80, 0.35, 0.0)).xyz); float vide = 1.0; float poids = 0.0; float haut = 0.0; vec3 nor = vec3(0.0); float age = 0.0; float grain = 0.0;
	for (int i = 0; i < N; i++) {
		vec4 b = ou[i]; vec2 d = (p - b.xy) / max(b.w, 0.001); float q0 = dot(d, d); if (q0 > 1.7) continue;
		vec4 s = etat(i, graine, TIME); float an = (s.y - 0.5) * 3.0 + s.x * 2.6 * (s.z > 0.5 ? 1.0 : -1.0); mat2 tour = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))); vec2 u = tour * d * 0.115 + s.yz * 7.0;
		vec3 n1 = texture(bruit, u).rgb; vec3 n2 = texture(bruit, u * 2.3 + 0.41).rgb; float bosse = (n1.r - 0.5) * 0.74 + (n2.r - 0.5) * 0.18 * (0.6 + s.x); // de grosses bosses, puis de petites
		float q = sqrt(q0) * (1.0 - bosse * 0.62); if (q >= 1.0) continue;
		float use = mix(-0.30, 1.05, smoothstep(0.34, 1.0, s.x)); // en vieillissant, la volute se troue et se défait
		float tenue = smoothstep(use - 0.10, use + 0.12, n2.g * 0.42 + n1.g * 0.58 + (1.0 - q) * 0.42); float a = smoothstep(1.0, 0.90 - 0.30 * s.x, q) * tenue * (1.0 - 0.55 * smoothstep(0.35, 1.0, s.x)); if (a < 0.004) continue;
		float z = sqrt(1.0 - q * q); vec3 n = normalize(vec3(d * (1.0 - bosse * 0.6), z + 0.12) + vec3((n1.gb - 0.5) * 0.80 + (n2.gb - 0.5) * 0.22, 0.0) * (0.35 + 0.65 * z));
		float h = b.z + z * b.w * (1.0 + bosse * 0.8); float w = exp(clamp(h * 5.0, -24.0, 24.0)) * a; vide *= 1.0 - a; poids += w; haut += w * h; nor += w * n; age += w * s.x; grain += w * n2.b;
	}
	if (poids <= 0.0) discard;
	nor = normalize(nor); haut /= poids; age /= poids; grain /= poids; float l = dot(nor, soleil) + (grain - 0.5) * 0.08; float f = fwidth(l) * 0.7;
	vec3 c = mix(vec3(0.44, 0.53, 0.82), vec3(0.62, 0.72, 0.94), smoothstep(-0.36 - f, -0.28 + f, l)); c = mix(c, vec3(0.82, 0.88, 0.99), smoothstep(0.06 - f, 0.13 + f, l)); c = mix(c, vec3(0.96, 0.975, 1.0), smoothstep(0.40 - f, 0.47 + f, l)); c = mix(c, vec3(1.0, 1.0, 0.98), smoothstep(0.68 - f, 0.76 + f, l));
	c = mix(c, c * vec3(0.80, 0.78, 0.84), smoothstep(0.16, 0.0, age)); c = mix(c, vec3(0.90, 0.95, 1.0), smoothstep(0.45, 1.0, age) * 0.40); // plus grise à la sortie, plus claire en se perdant dans le ciel
	c *= mix(vec3(1.0), mix(vec3(0.94, 0.70, 0.78), vec3(1.08, 0.88, 0.70), smoothstep(-0.1, 0.4, l)), dore); c *= mix(vec3(1.0), vec3(0.30, 0.38, 0.70), nuit); c += vec3(1.0, 0.46, 0.14) * 0.42 * nuit * smoothstep(0.20, 0.0, age);
	ALBEDO = c; ALPHA = (1.0 - vide) * 0.97; vec4 e = PROJECTION_MATRIX * vec4(centre + vec3(p, haut), 1.0); DEPTH = e.z / e.w;
}
