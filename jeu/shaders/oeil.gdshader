shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Œil dessiné : amande, iris à dégradé, cerne, reflets, cil supérieur épaissi vers l'extérieur
uniform float ferme = 0.0;
uniform float joie = 0.0;
uniform float colere = 0.0;
uniform float triste = 0.0;
uniform float peur = 0.0;
uniform float cote = 1.0;
uniform float cils = 1.0;
uniform vec2 regard = vec2(0.0);
uniform vec3 iris : source_color = vec3(0.93, 0.52, 0.12);
uniform vec3 sombre : source_color = vec3(0.17, 0.07, 0.12);
uniform vec4 arcs : source_color = vec4(0.0); // la couleur des yeux rieurs sur un visage sombre ; transparent : celle des cils
uniform float dort = 0.0; // 1 : l'arc se retourne, il dort
uniform vec3 blanc : source_color = vec3(1.0, 0.97, 0.92);
float disque(vec2 p, vec2 c, vec2 r) { float d = length((p - c) / r) - 1.0; float e = fwidth(d) * 0.8; return 1.0 - smoothstep(-e, e, d); }
void fragment() {
	vec2 p = vec2((UV.x * 2.0 - 1.0) * cote, 1.0 - UV.y * 2.0); // x positif vers l'extérieur du visage
	vec2 lum = vec2(cote, 1.0); float e = fwidth(p.y) * 0.9;
	float k = sqrt(max(1.0 - pow(abs(p.x) / 0.80, 2.2), 0.0)); float inc = 0.13 * p.x;
	float haut = 0.80 * pow(k, 0.85) + inc; float bas = -0.80 * k + inc * 0.6;
	float lid = mix(haut, bas + 0.10, ferme); lid = min(lid, mix(9.0, 0.34 + 0.62 * p.x, colere)); lid = min(lid, mix(9.0, 0.44 - 0.52 * p.x, triste));
	float dans = smoothstep(bas - e, bas + e, p.y) * (1.0 - smoothstep(lid - e, lid + e, p.y)) * step(0.001, k);
	vec2 q = p - regard * vec2(0.16 * cote, 0.12) - vec2(-0.05, 0.02); vec2 qi = q / (vec2(0.62, 0.74) * (1.0 - 0.30 * peur)); float r = length(qi);
	vec3 ir = mix(iris * vec3(1.25, 1.25, 1.1), iris * vec3(0.42, 0.26, 0.34), smoothstep(-0.62, 0.62, q.y));
	ir += iris * 0.35 * smoothstep(0.35, 0.0, abs(length(qi - vec2(0.0, 0.22)) - 0.86)) * smoothstep(0.0, -0.5, q.y);
	ir = mix(ir, sombre, smoothstep(0.86, 0.94, r));
	vec3 c = mix(blanc * mix(1.0, 0.80, smoothstep(0.2, 0.7, p.y)), ir, 1.0 - smoothstep(0.98, 1.02, r));
	c = mix(c, sombre * 0.6, disque(q, vec2(0.0, 0.03), vec2(0.27, 0.40) * (1.0 - 0.42 * peur)));
	c = mix(c, sombre, 0.38 * smoothstep(lid - 0.42, lid - 0.12, p.y));
	c = mix(c, vec3(1.0), disque(q * lum, vec2(-0.22, 0.33), vec2(0.19, 0.22)));
	c = mix(c, vec3(1.0, 0.96, 0.86), disque(q * lum, vec2(0.23, -0.30), vec2(0.09, 0.10)));
	// cil : bande sous la paupière, qui dépasse en pointe vers l'extérieur
	float ep = mix(0.13, 0.27, smoothstep(-0.5, 0.75, p.x)); float cil = smoothstep(lid - ep - e, lid - ep + e, p.y) * dans;
	float pointe = 0.0;
	if (cils > 0.5) { float t = clamp((p.x - 0.50) / 0.48, 0.0, 1.0); float cy = mix(haut * 0.0 + 0.46, 0.0, 0.0) * (1.0 - ferme) + mix(0.0, -0.42, ferme) + t * mix(0.34, 0.10, ferme); pointe = (1.0 - smoothstep(0.15 * (1.0 - t) - e, 0.15 * (1.0 - t) + e, abs(p.y - cy))) * step(0.50, p.x) * step(p.x, 0.98) * step(p.y, 0.97); pointe *= 1.0 - colere * 0.6; }
	float dessous = (1.0 - smoothstep(0.045 - e, 0.045 + e, abs(p.y - bas - 0.02))) * smoothstep(-0.05, 0.4, p.x) * step(0.05, k) * (1.0 - ferme);
	c = mix(c, sombre, max(cil, dessous)); float a = max(dans, dessous); c = mix(c, sombre, pointe * (1.0 - dans)); a = max(a, pointe);
	// yeux rieurs
	vec2 h = vec2(p.x, p.y * (1.0 - 2.0 * dort) + 0.40); float arc = abs(length(h * vec2(1.0, 0.95)) - 0.62); float ja = 0.13 * smoothstep(-0.05, 0.35, h.y) + 0.03;
	float j = (1.0 - smoothstep(ja - e, ja + e, arc)) * smoothstep(-0.02, 0.02, h.y);
	c = mix(c, mix(sombre, arcs.rgb, arcs.a), joie); a = mix(a, j, joie);
	ALBEDO = c; ALPHA = a;
}
