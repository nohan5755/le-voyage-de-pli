shader_type spatial;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
// la carte des sols (sols.py) : bord des chemins, sable ou feuilles, pavés, bord de l'eau douce ; un mètre vaut un huitième
uniform sampler2D sols : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform vec4 cadre = vec4(0.0, 0.0, 1.0, 1.0); // coin de la carte et sa taille, dans le repère de l'île
varying vec3 pos; varying vec3 nor; varying vec2 plan;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nor = normalize(MODEL_NORMAL_MATRIX * NORMAL); plan = VERTEX.xz; }

vec2 hasard(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
// un semis de pierres : distance au joint, écart au centre, tirage au sort de la pierre
void pierres(vec2 p, float jeu, out float joint, out vec2 centre, out vec2 sort) {
	vec2 i = floor(p); vec2 f = p - i; float m1 = 9.0; float m2 = 9.0; vec2 c = vec2(0.0); vec2 id = i;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)); vec2 r = g + 0.5 + (hasard(i + g) - 0.5) * jeu - f; float d = dot(r, r);
		if (d < m1) { m2 = m1; m1 = d; c = r; id = i + g; } else if (d < m2) { m2 = d; }
	}
	joint = sqrt(m2) - sqrt(m1); centre = -c; sort = hasard(id + 17.3);
}

void fragment() {
	vec3 n = normalize(nor); float b = texture(bruit, pos.xz * 0.09).g; float b2 = texture(bruit, pos.xz * 0.33).g; float b4 = texture(bruit, pos.xz * 1.35).r;
	vec3 h = herbe_couleur(pos.xz); float au = automne(pos.xz);
	vec4 s4 = texture(sols, (plan - cadre.xy) / cadre.zw) * step(0.5, COLOR.g); vec2 px = fwidth(pos.xz); float net = max(px.x, px.y);
	float ch = (0.5 - s4.r) * 8.0 + (b2 - 0.5) * 0.30 + (b4 - 0.5) * 0.16; ch = mix(ch, -0.8, COLOR.r); // mètres jusqu'au bord du chemin, négatif dedans
	float e = max(net * 0.7, 0.012); vec3 c = h;
	// le sable d'Édredon : clair et sec en haut, ridé, puis mouillé au ras de l'eau
	float sa = (0.5 - s4.g) * 8.0 + (b2 - 0.5) * 0.5 + (b4 - 0.5) * 0.22;
	if (au < 0.5 && sa < 0.6) {
		float ride = sin((pos.x * 0.8 + pos.z * 0.6) * 9.0 + b * 26.0 + b2 * 5.0) * (1.0 - smoothstep(0.05, 0.16, net));
		vec3 sable = mix(vec3(0.76, 0.60, 0.36), vec3(0.84, 0.70, 0.45), smoothstep(0.30, 0.70, b * 0.6 + b2 * 0.4)); sable *= 1.0 + 0.035 * smoothstep(-0.3, 0.7, ride) - 0.05 * smoothstep(0.55, 0.95, -ride);
		sable = mix(sable, vec3(0.90, 0.80, 0.60), step(0.74, b4) * 0.45 * (1.0 - smoothstep(0.04, 0.12, net)));
		float eau = min(pos.y + 0.80 + (b2 - 0.5) * 0.10, ((0.5 - s4.a) * 8.0 - 0.30) * 0.6); sable = mix(sable, vec3(0.60, 0.45, 0.28), 1.0 - smoothstep(-0.02, 0.10, eau));
		c = mix(c, mix(h, vec3(0.72, 0.70, 0.30), 0.55), 1.0 - smoothstep(0.10, 0.45, sa)); c = mix(c, sable * mix(0.88, 1.0, smoothstep(0.0, -0.22, sa)), 1.0 - smoothstep(-e, e, sa));
	}
	// le tapis de feuilles de Flanelle : des feuilles, une à une, qui se clairsèment au bord
	if (au > 0.0) {
		float ta = s4.g - 0.5; vec3 fond = mix(vec3(0.62, 0.20, 0.08), vec3(0.80, 0.36, 0.09), step(0.5, b2)); vec3 tapis = mix(vec3(0.82, 0.30, 0.09), vec3(0.93, 0.50, 0.11), smoothstep(0.40, 0.60, b2 * 0.7 + b * 0.3)); float la = smoothstep(-e, e, ta + (b2 - 0.5) * 0.16);
		if (net < 0.12 && ta > -0.24) {
			float j; vec2 o; vec2 t; pierres(pos.xz * 4.2, 0.95, j, o, t); float an = t.x * 6.2832; vec2 q = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an))) * o; float fe = abs(q.y) * 2.3 + abs(q.x) * 1.15 + q.x * q.x * 0.9; float ici = step(0.24 - ta * 1.9, t.y) * step(fe, 0.50);
			vec3 co = t.y < 0.35 ? vec3(0.86, 0.22, 0.09) : (t.y < 0.62 ? vec3(0.97, 0.55, 0.10) : (t.y < 0.85 ? vec3(0.95, 0.74, 0.20) : vec3(0.62, 0.13, 0.20))); co *= q.y > 0.0 ? 1.06 : 0.90; co = mix(co, co * 0.70, step(abs(q.y), 0.018));
			vec3 gros = mix(mix(c, fond, la * 0.85), co, ici); c = mix(gros, mix(c, tapis, la), smoothstep(0.045, 0.12, net));
		} else c = mix(c, tapis, la * au);
	}
	// les chemins : une lisière d'herbe sèche, une lèvre à l'ombre, la terre battue, des ornières et des cailloux
	if (ch < 0.7) {
		vec3 terre = mix(vec3(0.80, 0.57, 0.32), vec3(0.91, 0.71, 0.44), smoothstep(0.38, 0.62, b2 * 0.55 + b * 0.45)); terre = mix(terre, vec3(0.96, 0.80, 0.55), smoothstep(-0.55, -1.1, ch) * 0.45);
		terre *= 1.0 - 0.10 * smoothstep(0.17, 0.05, abs(ch + 0.52 + (b - 0.5) * 0.2)) * smoothstep(0.42, 0.60, b + b2 * 0.3); terre = mix(terre, terre * 0.90, step(0.66, b4) * 0.7 * (1.0 - smoothstep(0.03, 0.10, net)));
		vec3 sec = mix(vec3(0.60, 0.62, 0.20), vec3(0.72, 0.50, 0.14), au); c = mix(c, mix(c, sec, 0.75), 1.0 - smoothstep(0.05, 0.42, ch + (b4 - 0.5) * 0.35));
		float place = s4.b * (1.0 - COLOR.r); float j; vec2 o; vec2 t;
		if (net < 0.16) {
			if (place < 0.97) {
				pierres(pos.xz * 5.0, 0.9, j, o, t); float r = length(o * vec2(1.0, 1.0 + 0.5 * t.x)); float ta = 0.10 + 0.26 * t.x; float vu = step(0.90 - 0.16 * smoothstep(-0.55, -0.10, ch), t.y) * (1.0 - smoothstep(0.05, 0.14, net)); vec3 ca = mix(vec3(0.72, 0.62, 0.55), vec3(0.95, 0.88, 0.76), t.x);
				terre = mix(terre, terre * 0.72, vu * smoothstep(ta + 0.10, ta, length(o - vec2(0.06, 0.05)))); terre = mix(terre, ca * (dot(o, vec2(-0.7, -0.7)) > -0.02 ? 1.05 : 0.86), vu * step(r, ta));
			}
			if (place > 0.02) {
				pierres(pos.xz * vec2(1.75, 1.75) + (b - 0.5) * 0.35, 0.55, j, o, t); float pose = step(t.y * 0.90 + 0.06, place); float bo = smoothstep(0.075, 0.115 + net * 1.5, j);
				vec3 pi = mix(vec3(0.70, 0.58, 0.50), vec3(0.88, 0.76, 0.62), t.x); pi = mix(pi, vec3(0.66, 0.60, 0.62), step(0.80, fract(t.x * 7.3))); pi *= 0.95 + 0.10 * step(0.5, b4); pi *= 1.0 + 0.09 * smoothstep(0.30, 0.14, j) * sign(dot(o, vec2(-0.6, -0.8)));
				vec3 creux = mix(terre * 0.74, h * 0.80, step(0.60, b2)); terre = mix(terre, mix(creux, pi, bo), pose * (1.0 - smoothstep(0.10, 0.16, net)) + step(0.5, place) * 0.55 * smoothstep(0.10, 0.16, net));
			}
		}
		terre *= mix(0.80, 1.0, smoothstep(0.0, -0.17, ch)); c = mix(c, terre, 1.0 - smoothstep(-e, e, ch));
	}
	// falaise : strates et facettes peintes
	float s = pos.y * 0.55 + texture(bruit, pos.xz * 0.05 + pos.y * 0.01).r * 1.6; float v = texture(bruit, vec2(atan(n.x, n.z) * 1.2, pos.y * 0.11)).r;
	vec3 r = mix(vec3(0.58, 0.44, 0.46), vec3(0.80, 0.65, 0.56), smoothstep(0.35, 0.65, fract(s) * 0.6 + v * 0.5));
	r = mix(r, mix(vec3(0.50, 0.33, 0.50), vec3(0.76, 0.57, 0.68), smoothstep(0.35, 0.65, fract(s) * 0.6 + v * 0.5)), au);
	r *= mix(vec3(0.86, 0.84, 0.95), vec3(1.10, 1.06, 1.0), smoothstep(-0.25, 0.65, n.y)); r = mix(r, h * 0.8, smoothstep(0.62, 0.66, b2) * smoothstep(0.15, 0.4, COLOR.b) * 0.8);
	r = mix(r, vec3(0.42, 0.36, 0.52), smoothstep(-4.0, -20.0, pos.y) * 0.85); r *= 0.92 + 0.16 * step(0.55, v);
	float pente = COLOR.b + (b - 0.5) * 0.16; float ep = max(fwidth(pente), 0.01);
	c = mix(r, c, smoothstep(0.66 - ep, 0.66 + ep, pente)); c = mix(c, h * 0.72, smoothstep(0.60 - ep, 0.60 + ep, pente) * (1.0 - smoothstep(0.66 - ep, 0.66 + ep, pente)) * step(-1.5, pos.y));
	// après l'averse : tout fonce un peu, et des flaques dorment dans les creux des chemins
	if (mouille > 0.01) {
		float plat = smoothstep(0.80, 0.92, n.y); c *= mix(vec3(1.0), vec3(0.80, 0.82, 0.88), mouille * smoothstep(0.2, 0.7, n.y));
		float cr = texture(bruit, pos.xz * 0.062 + 0.41).r * 0.62 + texture(bruit, pos.xz * 0.19 + 0.17).g * 0.38; float seuil = mix(0.86, 0.600, smoothstep(0.15, 1.0, mouille)); float ici = plat * smoothstep(-0.10, -0.45, ch);
		float fl = cr * ici - seuil; float ef = max(fwidth(fl), 0.002);
		if (fl > -0.05) {
			vec3 v = normalize(pos - CAMERA_POSITION_WORLD); float re = pow(1.0 - clamp(-v.y, 0.0, 1.0), 2.0); vec3 ciel = mix(vec3(0.36, 0.64, 0.86), vec3(0.62, 0.84, 0.96), re); ciel = mix(ciel, vec3(0.20, 0.30, 0.62), nuit); ciel = mix(ciel, vec3(1.0), smoothstep(0.60, 0.70, texture(bruit, pos.xz * 0.05 + v.xz * 0.35 + TIME * 0.004).r) * 0.30);
			ciel += ronds(pos.xz * 1.9, TIME) * pluie * 0.55; ciel = mix(ciel, vec3(1.0), smoothstep(0.016, 0.004, fl) * 0.35);
			c = mix(c, c * 0.78, smoothstep(-0.03, 0.0, fl)); c = mix(c, ciel, smoothstep(-ef, ef, fl) * 0.88);
		}
	}
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
