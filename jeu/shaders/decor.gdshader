shader_type spatial;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
global uniform float dore;
// La matière de tout le décor. Le dessin vient des sommets (outils_decor.py) : l'alpha dit la matière, UV le sens du fil en mètres,
// UV2 la lueur reçue des vitres et l'ombre de contact. Les vieilles pièces sans ces données gardent un alpha de 1 : elles sont unies
varying vec3 pos; varying vec3 lieu;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lieu = MODEL_MATRIX[3].xyz; }
float h1(float n) { return fract(sin(n * 78.233) * 43758.5453); }
float boite(vec2 p, vec2 c, vec2 b, float e) { vec2 d = abs(p - c) - b; return 1.0 - smoothstep(-e, e, max(d.x, d.y)); }

// l'intérieur d'une fenêtre : un mur chaud au fond, des rideaux, un objet sur l'appui, quelqu'un qui passe le soir
vec3 piece(vec2 u, float g, vec3 v, float net, out float lum) {
	float soir = clamp(max(nuit, dore * 0.75), 0.0, 1.0); vec2 d = clamp(v.xy / max(v.z, 0.35), vec2(-1.6), vec2(1.6)); float e = max(net * 1.5, 0.012);
	vec2 f = u - d * 0.34; vec2 m = u - d * 0.16; // le fond, puis le milieu de la pièce : ils glissent quand on se déplace
	vec3 c = mix(vec3(1.0, 0.70, 0.34), vec3(1.0, 0.90, 0.60), smoothstep(-0.1, 1.0, f.y)); c = mix(c, vec3(0.96, 0.62, 0.36), step(f.y, 0.22) * 0.55); // lambris
	float k = floor(g * 4.0); vec3 t = k < 1.0 ? vec3(0.93, 0.42, 0.36) : (k < 2.0 ? vec3(0.16, 0.56, 0.60) : (k < 3.0 ? vec3(1.0, 0.95, 0.84) : vec3(0.62, 0.48, 0.80)));
	c = mix(c, vec3(0.62, 0.36, 0.24), boite(f, vec2(0.30 + 0.4 * h1(g + 3.1), 0.66), vec2(0.13, 0.12), e) * 0.8); c = mix(c, t * 0.9 + 0.1, boite(f, vec2(0.30 + 0.4 * h1(g + 3.1), 0.66), vec2(0.095, 0.085), e) * 0.8);
	float passe = fract(TIME * 0.013 + g * 7.0); float px = mix(-0.6, 1.6, passe / 0.10); float tete = 1.0 - smoothstep(0.13 - e, 0.13 + e, length((m - vec2(px, 0.55 + 0.02 * sin(TIME * 7.0))) * vec2(1.0, 0.85))); float corps = boite(m, vec2(px, 0.16), vec2(0.17, 0.27), 0.05);
	c = mix(c, vec3(0.46, 0.24, 0.24), max(tete, corps) * step(passe, 0.10) * step(0.4, soir) * 0.75); // une silhouette, de temps en temps
	float o = floor(h1(g + 9.7) * 5.0); vec2 q = u - d * 0.05;
	if (o < 1.0) { float fl = 1.0 - smoothstep(0.55, 1.0, length((q - vec2(0.5, 0.33 + 0.006 * sin(TIME * 9.0 + g * 40.0))) / vec2(0.035, 0.075))); c = mix(c, vec3(1.0, 0.97, 0.88), boite(q, vec2(0.5, 0.13), vec2(0.035, 0.13), e)); c = mix(c, vec3(1.0, 0.98, 0.72), fl); }
	else if (o < 2.0) { c = mix(c, vec3(0.25, 0.52, 0.62), 1.0 - smoothstep(0.9, 1.0, length((q - vec2(0.33, 0.10)) / vec2(0.10, 0.13)))); for (int i = 0; i < 3; i++) { float a = float(i) - 1.0; c = mix(c, vec3(0.95, 0.42, 0.50), 1.0 - smoothstep(0.05, 0.06 + e, length(q - vec2(0.33 + a * 0.09, 0.32 + 0.05 * (1.0 - abs(a)))))); } }
	else if (o < 3.0) { float r = min(length((q - vec2(0.66, 0.10)) / vec2(0.15, 0.15)), length((q - vec2(0.55, 0.26)) / vec2(0.085, 0.10))); float or = min(length((q - vec2(0.50, 0.36)) / vec2(0.03, 0.05)), length((q - vec2(0.60, 0.36)) / vec2(0.03, 0.05))); c = mix(c, vec3(0.33, 0.22, 0.30), 1.0 - smoothstep(0.94, 1.0, min(r, or))); }
	float x = abs(u.x - 0.5) * 2.0; float ouvre = mix(0.44, 0.70, smoothstep(0.0, 1.0, u.y * 0.9 + 0.12 * sin(u.y * 5.0))) + 0.03 * sin(TIME * 0.8 + g * 20.0) * (1.0 - u.y); float pli = sin(x * 34.0 + sin(u.y * 4.0) * 1.3); float ri = 1.0 - smoothstep(-e, e, (1.0 - ouvre * 0.55) - x);
	c = mix(c, t * (0.80 + 0.16 * step(0.0, pli)), ri * 0.94); c = mix(c, t * 0.72, (1.0 - smoothstep(0.0, e * 2.0, abs(1.0 - ouvre * 0.55 - x) - 0.012)) * 0.6); c = mix(c, t * 1.08, step(0.90 + 0.02 * sin(u.x * 38.0), u.y));
	lum = mix(0.16, 1.0, soir) * (0.94 + 0.06 * sin(TIME * 3.1 + g * 50.0) * sin(TIME * 7.3 + g * 13.0)); return c;
}

void fragment() {
	vec3 c = lin(COLOR.rgb); float ma = floor(COLOR.a * 10.0 + 0.5); vec2 px = fwidth(UV); float net = max(px.x, px.y); float b = texture(bruit, pos.xz * 0.21 + pos.y * 0.17).g; float vu = 1.0 - smoothstep(0.012, 0.045, net); // les détails s'effacent avant de scintiller
	float ombre = ma > 9.5 && UV2.y <= 0.001 ? 1.0 : UV2.y; float lueur = UV2.x; float soir = clamp(max(nuit, dore * 0.55), 0.0, 1.0);
	c *= 0.95 + 0.10 * smoothstep(0.35, 0.65, b);
	if (ma > 9.5) { }
	else if (ma > 8.5) { // bois : de larges nuances couchées dans le fil, puis des veines fines
		float l = texture(bruit, vec2(UV.x * 0.055, UV.y * 0.42)).r; float n = texture(bruit, vec2(UV.x * 0.11 + 0.3, UV.y * 1.25)).g; float f = max(fwidth(n), 0.02);
		c *= 0.93 + 0.13 * smoothstep(0.40, 0.60, l); c *= 1.0 - 0.17 * vu * (1.0 - smoothstep(0.018, 0.030 + f, abs(n - 0.46))); c *= 1.0 - 0.10 * vu * (1.0 - smoothstep(0.012, 0.020 + f, abs(n - 0.62))); c = mix(c, c * vec3(1.10, 1.06, 0.98), smoothstep(0.66, 0.70, n) * vu * 0.7);
	} else if (ma > 7.5) { // enduit : des coups de taloche, quelques éclats clairs, de fines lézardes
		float l = texture(bruit, UV * vec2(0.30, 0.17) + 0.2).r; float n = texture(bruit, UV * vec2(0.95, 0.60)).g; float z = texture(bruit, UV * 0.13 + 0.7).b;
		c *= 0.99 + 0.035 * smoothstep(0.46, 0.52, l); c = mix(c, c * vec3(1.05, 1.03, 1.0), smoothstep(0.60, 0.63, n) * vu * 0.8); c *= 1.0 - 0.06 * smoothstep(0.34, 0.31, n) * vu; c *= 1.0 - 0.20 * vu * (1.0 - smoothstep(0.004, 0.012, abs(z - 0.5))) * smoothstep(0.58, 0.66, l);
	} else if (ma > 6.5) { // pierre : des touches de couleur, des grains, un peu de mousse dans les creux
		vec3 nm = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec2 q = nm.y > max(nm.x, nm.z) ? pos.xz : (nm.x > nm.z ? pos.zy : pos.xy); // posée à plat sur chaque face : la touche ne coule pas
		float l = texture(bruit, q * 0.42).r; float n = texture(bruit, q * 1.5).g;
		c *= 0.985 + 0.075 * smoothstep(0.44, 0.56, l); c = mix(c, c * vec3(1.05, 0.99, 0.96), smoothstep(0.55, 0.60, b)); c *= 1.0 - 0.13 * vu * smoothstep(0.30, 0.27, n); c = mix(c, c * 1.10, vu * smoothstep(0.71, 0.74, n)); c = mix(c, vec3(0.20, 0.33, 0.12), smoothstep(0.60, 0.42, ombre) * smoothstep(0.50, 0.60, l) * 0.35);
	} else if (ma > 5.5) { // fer et laiton : un reflet franc sur l'arête du regard
		float r = dot(NORMAL, normalize(VIEW + vec3(-0.35, 0.75, 0.2))); c = mix(c * 0.90, min(c * 1.35 + 0.05, vec3(1.0)), smoothstep(0.86, 0.90, r));
	} else if (ma > 4.5) { // tissu : une trame à peine visible
		vec2 q = UV * 46.0; c *= 1.0 - 0.055 * vu * step(0.0, sin(q.x) * sin(q.y)); c *= 0.95 + 0.09 * smoothstep(0.42, 0.58, texture(bruit, UV * 0.4).r);
	} else if (ma > 3.5) { // paille et cordage : des brins
		float n = texture(bruit, vec2(UV.x * 0.22, UV.y * 2.3)).r; c *= 1.0 + 0.09 * smoothstep(0.42, 0.58, n);
	} else if (ma > 2.5) {
		float g = fract(floor(UV.x * 0.5) * 0.137 + h1(floor(lieu.x * 3.0) + floor(lieu.z * 3.0) * 1.7)); vec2 u = vec2(fract(UV.x), UV.y); if (UV.x - floor(UV.x * 0.5) * 2.0 >= 1.0) u.x = 1.0;
		vec3 v = vec3(dot(VIEW, normalize(TANGENT)), dot(VIEW, normalize(BINORMAL)), dot(VIEW, NORMAL)); float lum; vec3 k = lin(piece(u, g, v, net, lum));
		// le jour, le carreau renvoie un peu de ciel et une bande de lumière qui file quand on se déplace
		float o = u.x * 0.75 + u.y * 0.55 + (v.x * 0.9 + v.y * 0.6) * 0.8; float re = smoothstep(0.02, 0.03, abs(fract(o * 0.62 + g) - 0.42) - 0.05) * smoothstep(0.02, 0.03, abs(fract(o * 0.62 + g) - 0.60) - 0.018); float ciel = (0.10 + 0.40 * pow(1.0 - clamp(v.z, 0.0, 1.0), 2.0)) * (1.0 - soir * 0.8);
		k = mix(k, vec3(0.62, 0.83, 0.98), ciel); k = mix(k, vec3(1.0), (1.0 - re) * 0.42 * (1.0 - soir * 0.75)); c = k; EMISSION = k * (0.34 + 1.25 * soir * lum); ombre = 1.0;
	} else if (ma > 1.5) { // le verre d'une lanterne : une flamme derrière
		vec3 v = normalize(pos - lieu); float t = 0.93 + 0.07 * sin(TIME * 8.0 + lieu.x * 3.0) * sin(TIME * 5.3 + lieu.z); float n = smoothstep(0.25, 0.95, dot(NORMAL, VIEW)); c = mix(vec3(1.0, 0.55, 0.14), vec3(1.0, 0.80, 0.38), n); EMISSION = c * (0.24 + 1.45 * soir * t * (0.55 + 0.45 * n)); c *= 0.92; ombre = 1.0;
	} else { float n = texture(bruit, pos.xz * 1.1 + pos.y).r; c *= 0.93 + 0.12 * smoothstep(0.44, 0.56, n); }
	// l'ombre de contact tire vers le prune, jamais vers le noir
	c = mix(c, c * vec3(0.50, 0.42, 0.62), smoothstep(0.86, 0.22, ombre) * 0.66);
	if (mouille > 0.01) c *= mix(vec3(1.0), vec3(0.80, 0.83, 0.90), mouille * smoothstep(-0.2, 0.6, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y)); // les toits luisent plus sombres
	EMISSION += c * vec3(1.0, 0.62, 0.26) * lueur * (0.04 + 1.05 * soir);
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
