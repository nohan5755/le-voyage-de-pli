shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Large sourire de mauvais rêve, dents en zigzag
uniform float ouverte = 0.0;
uniform vec3 trait : source_color = vec3(0.13, 0.05, 0.20);
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0); float x = abs(p.x); float o = mix(0.55, 1.0, ouverte);
	float haut = 0.42 * x * x + 0.18; float bas = -0.80 * o * sqrt(max(1.0 - pow(x / 0.94, 2.0), 0.0)) + 0.18; bas = min(bas, haut); float e = fwidth(p.y);
	float dans = smoothstep(bas - e, bas + e, p.y) * (1.0 - smoothstep(haut - e, haut + e, p.y)) * step(x, 0.94);
	float z = abs(fract(p.x * 3.0 + 0.5) - 0.5) * 2.0; float t1 = haut - 0.10 - 0.34 * (1.0 - z); float z2 = abs(fract(p.x * 3.0) - 0.5) * 2.0; float t2 = bas + 0.08 + 0.26 * (1.0 - z2) * o;
	vec3 c = mix(vec3(0.42, 0.10, 0.30), vec3(0.95, 0.42, 0.55), smoothstep(0.1, -0.5, p.y - bas - 0.5));
	c = mix(c, vec3(1.0, 0.97, 0.88), max(smoothstep(t1 - e, t1 + e, p.y), 1.0 - smoothstep(t2 - e, t2 + e, p.y)));
	float b = min(haut - p.y, p.y - bas); c = mix(trait, c, smoothstep(0.045, 0.045 + e * 1.5, min(b, (0.94 - x) * 0.8)));
	ALBEDO = c; ALPHA = dans;
}
