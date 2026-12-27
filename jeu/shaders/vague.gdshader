shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
uniform float age = 0.0;
uniform vec3 teinte : source_color = vec3(0.86, 0.98, 1.0);
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = fract(sin(vec4(dot(i, vec2(41.0, 289.0)), dot(i + vec2(1, 0), vec2(41.0, 289.0)), dot(i + vec2(0, 1), vec2(41.0, 289.0)), dot(i + vec2(1, 1), vec2(41.0, 289.0)))) * 4375.5); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void fragment() {
	float s = n(vec2(UV.x * 7.0 + sin(UV.y * 5.0) * 0.5, UV.y * 2.2 - age * 5.0)); float r = smoothstep(0.42, 0.50, s + 0.22 * (1.0 - abs(UV.y - 0.5) * 2.0) - age * 0.35);
	float b = smoothstep(0.0, 0.16, UV.x) * (1.0 - smoothstep(0.84, 1.0, UV.x)) * smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.6, 1.0, UV.y));
	ALBEDO = mix(teinte, vec3(1.0), smoothstep(0.55, 0.7, s)); ALPHA = r * b * (1.0 - age) * 0.85;
}
