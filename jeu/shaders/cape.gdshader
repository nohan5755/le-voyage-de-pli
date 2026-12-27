shader_type spatial;
render_mode cull_disabled;
#include "toon.gdshaderinc"
uniform vec3 dehors : source_color = vec3(0.075, 0.52, 0.60);
uniform vec3 dedans : source_color = vec3(1.0, 0.74, 0.30);
uniform vec3 bande : source_color = vec3(1.0, 0.95, 0.86);
uniform vec3 ourlet : source_color = vec3(1.0, 0.77, 0.22);
uniform int motif = 0;   // 0 facteur, 1 nacre, 2 étoiles, 3 tartan, 4 feuilles, 5 arc-en-ciel, 6 or, 7 cauchemar
uniform float gonfle = 0.0;   // lueur quand la cape prépare une bourrasque
// les 90 points du tissu simulé ; la peau, cinq fois plus fine, passe par eux en courbe douce
uniform vec3 fils[90];
uniform float deploye = 0.0;   // 1 : tendue en voile, les coins du haut s'arrondissent aussi
varying vec2 bord;
vec3 fil(int i, int j) {
	// au-delà du bord, le tissu continue tout droit
	int a = clamp(i, 0, 9); int c = clamp(j, 0, 8); vec3 x = fils[c * 10 + a];
	if (i != a) { x += x - fils[c * 10 + (i < 0 ? 1 : 8)]; }
	if (j != c) { x += x - fils[(j < 0 ? 1 : 7) * 10 + a]; }
	return x;
}
// moitié courbe qui passe par les points, moitié courbe qui les lisse
vec4 poids(float t) { float s = t * t; float r = s * t; return mix(0.5 * vec4(-t + 2.0 * s - r, 2.0 - 5.0 * s + 3.0 * r, t + 4.0 * s - 3.0 * r, r - s), vec4(1.0 - 3.0 * t + 3.0 * s - r, 4.0 - 6.0 * s + 3.0 * r, 1.0 + 3.0 * t + 3.0 * s - 3.0 * r, r) / 6.0, 0.5); }
vec4 pente(float t) { float s = t * t; return mix(0.5 * vec4(-1.0 + 4.0 * t - 3.0 * s, -10.0 * t + 9.0 * s, 1.0 + 8.0 * t - 9.0 * s, 3.0 * s - 2.0 * t), vec4(-1.0 + 2.0 * t - s, -4.0 * t + 3.0 * s, 1.0 + 2.0 * t - 3.0 * s, s) * 0.5, 0.5); }
void vertex() {
	bord = UV; float x = abs(UV.x * 2.0 - 1.0); float coin = 1.0 - sqrt(max(0.0, 1.0 - pow(max(0.0, x - 0.52) / 0.48, 2.0)));
	UV.y = mix(0.20 * coin * deploye, 1.0 - 0.24 * coin, UV.y);
	vec2 g = UV * vec2(9.0, 8.0); ivec2 k = ivec2(clamp(floor(g), vec2(0.0), vec2(8.0, 7.0))); vec2 f = g - vec2(k);
	vec4 px = poids(f.x); vec4 py = poids(f.y); vec4 dx = pente(f.x); vec4 dy = pente(f.y); vec3 P = vec3(0.0); vec3 U = vec3(0.0); vec3 V = vec3(0.0);
	for (int j = 0; j < 4; j++) { for (int i = 0; i < 4; i++) { vec3 q = fil(k.x + i - 1, k.y + j - 1); P += q * px[i] * py[j]; U += q * dx[i] * py[j]; V += q * px[i] * dy[j]; } }
	VERTEX = P; NORMAL = normalize(cross(U, V) + vec3(0.0, 1e-6, 0.0));
}
float b(float a0, float a1, float v) { float e = fwidth(v); return smoothstep(a0 - e, a0 + e, v) * (1.0 - smoothstep(a1 - e, a1 + e, v)); }
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5); }
float astre(vec2 p, float r) { float a = atan(p.x, p.y); return length(p) - r * (0.62 + 0.38 * cos(a * 5.0)); }
void fragment() {
	vec2 u = UV * vec2(1.35, 1.0); vec3 c = FRONT_FACING ? dehors : dedans; vec3 lu = vec3(0.0); float e = fwidth(u.y) * 1.2;
	if (FRONT_FACING) {
		if (motif == 0) { c = mix(c, bande, b(0.62, 0.80, UV.y)); }
		else if (motif == 1) {
			float k = 0.5 + 0.5 * sin(UV.y * 7.0 + UV.x * 5.0 + dot(NORMAL, VIEW) * 6.0); c = mix(dehors, mix(ourlet, vec3(1.0, 0.93, 0.80), k), 0.55 * k);
			vec2 q = vec2(u.x * 6.0, u.y * 6.0); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = fract(q) - vec2(0.5, 0.0); float d = abs(length(f) - 0.62); c = mix(c, bande, 1.0 - smoothstep(0.05, 0.09, d));
		} else if (motif == 2) {
			c = mix(dehors, dedans, 0.6 * smoothstep(0.35, 1.0, UV.y)); vec2 g = u * 5.2; vec2 i = floor(g); vec2 f = fract(g) - 0.5 - (vec2(h(i), h(i + 7.0)) - 0.5) * 0.5; float r = 0.10 + 0.17 * h(i + 3.0); float s = 1.0 - smoothstep(0.0, 0.03, astre(f, r)); s *= step(0.28, h(i + 11.0));
			c = mix(c, ourlet, s); lu = ourlet * s * (0.25 + 0.35 * sin(TIME * 2.5 + 20.0 * h(i)));
		} else if (motif == 3) {
			vec2 q = fract(u * 3.2); float v = b(0.12, 0.42, q.x); float w = b(0.12, 0.42, q.y); c = mix(c, bande, 0.5 * v + 0.5 * w); c = mix(c, ourlet, 0.9 * max(b(0.68, 0.73, q.x), b(0.68, 0.73, q.y)));
		} else if (motif == 4) {
			for (int k = 0; k < 2; k++) { vec2 g = u * (4.2 + float(k)) + float(k) * 3.7; vec2 i = floor(g); vec2 f = fract(g) - 0.5; float a = h(i) * 6.28; f = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * f; float l = abs(f.x) - 0.20 * (1.0 - pow(abs(f.y) / 0.40, 2.0)) * (0.85 + 0.15 * cos(f.y * 60.0)); float s = (1.0 - smoothstep(-0.02, 0.02, l)) * step(abs(f.y), 0.40); vec3 t = h(i + 5.0) < 0.4 ? dedans : (h(i + 5.0) < 0.75 ? bande : ourlet); c = mix(c, mix(t, t * 0.75, step(abs(f.x), 0.018)), s); }
		} else if (motif == 5) {
			float k = UV.y * 6.0 - 0.15 * sin(UV.x * 7.0 + TIME); float i = floor(k); c = i < 1.0 ? vec3(0.90, 0.16, 0.16) : (i < 2.0 ? vec3(1.0, 0.42, 0.10) : (i < 3.0 ? vec3(1.0, 0.75, 0.10) : (i < 4.0 ? vec3(0.22, 0.65, 0.20) : (i < 5.0 ? vec3(0.08, 0.42, 0.85) : vec3(0.42, 0.18, 0.72)))));
		} else if (motif == 8) {
			// la nuit au-dessus des braises : des lunes, des étincelles qui montent, et des flammes au bord
			c = mix(dehors, vec3(0.20, 0.09, 0.28), smoothstep(0.2, 0.9, UV.y)); vec2 g = u * vec2(4.4, 3.6); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 i = floor(g); vec2 f = fract(g) - 0.5;
			float l = (1.0 - smoothstep(0.20, 0.22, length(f))) * smoothstep(0.17, 0.19, length(f - vec2(0.09, -0.04))) * step(UV.y, 0.66); c = mix(c, bande, l); lu = bande * l * 0.30;
			float fl = 0.80 - 0.13 * abs(sin(UV.x * 15.7 + 0.25 * sin(TIME * 2.0))) - 0.03 * sin(UV.x * 40.0 + TIME * 5.0); float k = smoothstep(fl - 0.008, fl + 0.008, UV.y); float k2 = smoothstep(fl + 0.075, fl + 0.09, UV.y); c = mix(c, ourlet, k); c = mix(c, vec3(1.0, 0.72, 0.20), k2); lu += c * k * 0.35;
			vec2 q = vec2(u.x * 9.0, u.y * 6.0 + TIME * 0.35); vec2 n = floor(q); vec2 w = fract(q) - 0.5 - (vec2(h(n), h(n + 3.0)) - 0.5) * 0.6; float s = (1.0 - smoothstep(0.05, 0.08, length(w))) * step(0.62, h(n + 9.0)) * step(UV.y, 0.72); c = mix(c, dedans, s); lu += dedans * s * 0.6;
		} else if (motif == 7) {
			// la fumée d'un mauvais rêve, et des yeux qui s'y ouvrent
			float f = sin(u.x * 5.0 + 1.6 * sin(u.y * 6.0 - TIME * 1.5) + TIME * 0.7) * 0.5 + 0.5; c = mix(dehors, bande, smoothstep(0.55, 0.75, f * 0.6 + UV.y * 0.55)); c = mix(c, dedans, smoothstep(0.86, 0.90, f * 0.35 + UV.y * 0.72));
			vec2 g = u * vec2(2.6, 3.4); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 i = floor(g); vec2 q = fract(g) - 0.5; float o = h(i + 2.0); float cl = smoothstep(0.02, 0.16, abs(fract(TIME * (0.16 + 0.10 * o) + o) - 0.5)) * step(0.30, h(i + 9.0));
			vec2 w = vec2(abs(q.x) - 0.17, q.y + 0.35 * (abs(q.x) - 0.17)); float oe = length(vec2(w.x, w.y / max(cl, 0.03))) ; float s = 1.0 - smoothstep(0.105, 0.125, oe); vec2 pu = vec2(w.x + 0.03 * sin(TIME * 0.8 + o * 9.0), w.y); float pp = 1.0 - smoothstep(0.03, 0.045, length(vec2(pu.x * 1.6, pu.y)));
			c = mix(c, mix(vec3(1.0, 0.86, 0.35), vec3(0.12, 0.03, 0.18), pp), s); lu = vec3(1.0, 0.75, 0.30) * s * (1.0 - pp) * 0.55;
		} else {
			vec2 q = u * 5.0; q = vec2(q.x + q.y, q.x - q.y); vec2 f = abs(fract(q) - 0.5); c = mix(c, bande, 0.55 * (1.0 - smoothstep(0.03, 0.05, min(f.x, f.y)))); float k = pow(0.5 + 0.5 * sin(UV.y * 9.0 - TIME * 2.2 + UV.x * 3.0), 12.0); c = mix(c, vec3(1.0, 0.97, 0.80), k * 0.8); lu = vec3(1.0, 0.8, 0.3) * k * 0.35;
		}
	} else { c = mix(c, dedans * vec3(1.0, 0.86, 0.72), step(0.5, fract(UV.x * 5.0)) * 0.5); }
	float o = max(bord.y, max(1.0 - bord.y - (1.0 - deploye) * 2.0, 0.985 - (0.5 - abs(bord.x - 0.5)) * 1.35)); float eo = fwidth(o); c = mix(c, ourlet, smoothstep(0.945 - eo, 0.945 + eo, o)); c *= 1.0 - 0.22 * (1.0 - smoothstep(0.0, 0.012 + eo, abs(o - 0.940)));
	c = mix(c, vec3(0.75, 0.96, 1.0), gonfle * 0.45);
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	EMISSION = c * 0.10 + lu + vec3(0.35, 0.75, 0.95) * gonfle * 0.5;
}
