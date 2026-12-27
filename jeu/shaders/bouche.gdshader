shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float ouverte = 0.0;
uniform vec3 trait : source_color = vec3(0.29, 0.15, 0.20);
void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	float x = abs(p.x);
	float y = 0.35 - 0.95 * sin(clamp(x / 0.62, 0.0, 1.0) * 3.0) * 0.55;
	float e = fwidth(p.y);
	float l = (1.0 - smoothstep(0.13, 0.13 + e, abs(p.y - y))) * step(x, 0.66);
	float h = mix(0.0, 0.75, ouverte);
	float dans = (1.0 - smoothstep(0.0, 0.05, length(vec2(p.x / 0.42, (p.y + 0.12) / max(h, 0.01))) - 1.0)) * step(0.05, ouverte) * step(p.y, y + 0.05);
	float langue = 1.0 - smoothstep(0.0, 0.05, length(vec2(p.x / 0.28, (p.y + 0.12 + h * 0.75) / max(h * 0.6, 0.01))) - 1.0);
	vec3 c = mix(trait, vec3(0.93, 0.42, 0.45), langue * dans * (1.0 - l));
	ALBEDO = c; ALPHA = max(l, dans);
}
