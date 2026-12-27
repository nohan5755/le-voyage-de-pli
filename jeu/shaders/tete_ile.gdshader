shader_type spatial;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
#include "cou.gdshaderinc"
// La tête d'une île. Les écailles, leur relief et le bord de la mousse sont calculés au pixel : nets de près comme de loin.
// Le modèle (peau_ile.py) donne, dans la couleur des sommets, trois limites : mousse, ventre, ombre ; l'alpha à zéro dit « peau »
uniform vec3 peau : source_color = vec3(0.62, 0.78, 0.77);
uniform vec3 joint : source_color = vec3(0.42, 0.58, 0.62);
uniform vec3 ventre : source_color = vec3(0.90, 0.91, 0.80);
uniform vec3 mousse_a : source_color = vec3(0.44, 0.71, 0.27);
uniform vec3 mousse_b : source_color = vec3(0.62, 0.82, 0.34);
uniform vec3 mousse_c : source_color = vec3(0.27, 0.53, 0.25);
uniform vec3 ombre : source_color = vec3(0.30, 0.34, 0.45);
uniform vec2 oreilles = vec2(0.0); // le frémissement des deux oreilles, en mètres au bout
varying vec3 o; varying float w;
const float CASE = 3.3;
vec3 hasard(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
void vertex() {
	o = VERTEX; w = cou_part(o); vec3 v = o; float h = smoothstep(9.5, 17.5, v.y); v.z += (v.x > 0.0 ? oreilles.x : oreilles.y) * h * h;
	VERTEX = cou_pivot + cou_vire(v - cou_pivot, w) + cou_leve * w; NORMAL = cou_vire(NORMAL, w);
}
// distance au joint, tirage de l'écaille, et de quel côté est la voisine
float ecaille(vec3 p, out vec3 cote, out float n) {
	vec3 b = floor(p); float d1 = 9.0; float d2 = 9.0; vec3 c1 = vec3(0.0); vec3 c2 = vec3(0.0); n = 0.0;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) for (int k = -1; k <= 1; k++) {
		vec3 c = b + vec3(float(i), float(j), float(k)); vec3 h = hasard(c); vec3 q = c + 0.15 + 0.7 * h; float d = distance(q, p);
		if (d < d1) { d2 = d1; c2 = c1; d1 = d; c1 = q; n = h.x; } else if (d < d2) { d2 = d; c2 = q; }
	}
	cote = normalize(c2 - c1); return d2 - d1;
}
void fragment() {
	vec3 c;
	if (COLOR.a > 0.05) { // ce qui pousse dessus
		c = lin(COLOR.rgb); float n = texture(bruit, o.xz * 0.6 + o.y * 0.4).r; c *= 0.94 + 0.12 * smoothstep(0.44, 0.56, n);
	} else {
		vec3 lim = (COLOR.rgb - 0.5) * 4.0; vec2 px = vec2(length(dFdx(o)), length(dFdy(o))); float fin = max(px.x, px.y); float vu = 1.0 - smoothstep(0.05, 0.16, fin);
		float gros = texture(bruit, o.xz * 0.045 + o.y * 0.031).r; float moyen = texture(bruit, vec2(o.x + o.y * 0.7, o.z - o.y * 0.6) * 0.17).g; float petit = texture(bruit, vec2(o.x - o.y * 0.8, o.z + o.y * 0.5) * 0.62).r;
		float bord = (moyen - 0.5) * 2.4 + (petit - 0.5) * 0.45; float mo = lim.r + bord; float ve = lim.g + (moyen - 0.5) * 0.5; float om = lim.b; float e = max(fin * 1.2, 0.02);
		vec3 cote; float nu; float d = ecaille(o / CASE, cote, nu) * CASE;
		vec3 cot2; float nu2; float d2 = ecaille(o / 0.86 + 7.0, cot2, nu2) * 0.86;
		// chaque écaille a sa nuance, un cœur plus clair, un joint creusé ; de petites écailles la grènent
		c = peau * (0.93 + 0.14 * nu); c = mix(c, c * vec3(1.08, 1.07, 1.03) + 0.015, smoothstep(0.55, 0.60 + e, d + (petit - 0.5) * 0.5));
		c *= 1.0 - 0.10 * vu * (1.0 - smoothstep(0.045, 0.075 + e, d2)); c = mix(c, c * 1.09, vu * step(0.80, nu2) * smoothstep(0.10, 0.14, d2));
		c = mix(c, joint * 1.18, 1.0 - smoothstep(0.24, 0.28 + e, d + (petit - 0.5) * 0.12)); c = mix(c, joint * 0.86, 1.0 - smoothstep(0.09, 0.12 + e, d));
		float relief = (1.0 - smoothstep(0.10, 0.62, d)) * 0.85; vec3 pousse = cote * relief + cot2 * 0.22 * vu * (1.0 - smoothstep(0.0, 0.20, d2));
		// le ventre : clair, ridé en travers
		float ri = fract(dot(o, cou_dir) * 0.42 + 0.10 * sin(o.x * 0.7) + (moyen - 0.5) * 0.25); float cr = min(ri, 1.0 - ri) / 0.42; vec3 cv = ventre * (0.96 + 0.06 * smoothstep(0.42, 0.56, gros)); cv = mix(cv, ventre * vec3(0.80, 0.76, 0.80), 1.0 - smoothstep(0.07, 0.10 + e, cr));
		float kv = smoothstep(-e, e, ve); c = mix(c, joint * 1.05, smoothstep(-0.20 - e, -0.20 + e, ve)); c = mix(c, cv, kv); pousse = mix(pousse, -cou_dir * (1.0 - smoothstep(0.0, 0.40, cr)) * 0.5, kv);
		// l'ombre des lèvres, des narines et des cernes
		c = mix(c, mix(ombre, c, 0.25), smoothstep(-0.10, 0.10 + e, om));
		// la mousse : un ourlet sombre, puis des touches d'herbe couchées
		float km = smoothstep(-e, e, mo); c = mix(c, c * vec3(0.62, 0.60, 0.72), smoothstep(-0.42 - e, -0.34 + e, mo));
		float br = texture(bruit, vec2(o.x * 0.95 + o.z * 0.25, o.z * 0.30 - o.x * 0.08)).r; vec3 cm = mix(mousse_a, mousse_b, smoothstep(0.46, 0.50, gros * 0.6 + br * 0.4)); cm = mix(cm, mousse_c, smoothstep(0.44, 0.40, br) * 0.55 * mix(0.5, 1.0, vu)); cm = mix(cm, mousse_c, 1.0 - smoothstep(0.10, 0.34, mo));
		c = mix(c, cm, km); pousse *= 1.0 - km;
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (mat3(MODEL_MATRIX) * cou_vire(pousse, w)) * 0.75);
		c *= mix(1.0, 0.80, smoothstep(0.85, 0.35, UV2.y) * (1.0 - km));
	}
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
