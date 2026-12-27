shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
// La voûte du temple : le rêve doré de l'île
uniform float ton = 0.0;   // 0 : le rêve doré d'Édredon ; 1 : la longue nuit blanche de Flanelle
uniform float soir = 0.0;   // la veillée : le rêve s'assombrit autour du feu
varying vec3 d;
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void vertex() { d = VERTEX; }
void fragment() {
	vec3 u = normalize(d); float h = u.y + 0.05 * sin(u.x * 5.0 + TIME * 0.10) + 0.04 * sin(u.z * 7.0 - TIME * 0.13);
	vec3 c = mix(vec3(1.0, 0.70, 0.30), vec3(1.0, 0.56, 0.42), smoothstep(-0.75, -0.15, h)); c = mix(c, vec3(0.86, 0.48, 0.62), smoothstep(-0.15, 0.25, h)); c = mix(c, vec3(0.36, 0.34, 0.74), smoothstep(0.20, 0.85, h));
	vec3 k = mix(vec3(1.0, 0.62, 0.30), vec3(0.93, 0.36, 0.36), smoothstep(-0.75, -0.20, h)); k = mix(k, vec3(0.52, 0.22, 0.50), smoothstep(-0.20, 0.22, h)); k = mix(k, vec3(0.16, 0.12, 0.40), smoothstep(0.18, 0.80, h)); c = mix(c, k, ton);
	c = mix(c, c * vec3(0.20, 0.20, 0.42) + vec3(0.02, 0.02, 0.07), soir);
	float b = sin(h * 34.0 + 2.0 * sin(u.x * 3.0 + u.z * 2.0)); c += vec3(0.10, 0.07, 0.04) * (1.0 - 0.8 * soir) * smoothstep(0.55, 0.75, b) * smoothstep(-0.6, 0.0, h);
	vec3 q = u * 46.0; vec3 i = floor(q); float t = h31(i); c += vec3(1.0, 0.9, 0.6) * smoothstep(0.30, 0.05, length(fract(q) - 0.5)) * step(0.965, t) * (0.5 + 0.5 * sin(TIME * 1.6 + t * 700.0)) * (0.8 + 0.8 * soir);
	ALBEDO = c;
}
