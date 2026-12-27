shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float force = 1.0;
uniform vec3 teinte : source_color = vec3(1.0, 0.95, 0.75);
void fragment() {
	float r = 0.0;
	for (int k = 0; k < 3; k++) { float f = float(k); float u = fract(UV.x + UV.y * (0.7 + 0.3 * f) + f * 0.37); float s = smoothstep(0.045, 0.0, abs(u - 0.5)); float v = fract(UV.y * 1.3 + TIME * (0.55 + 0.17 * f) + f * 0.31); r += s * smoothstep(0.0, 0.25, v) * smoothstep(0.75, 0.35, v); }
	float b = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.8, UV.y); ALBEDO = teinte; ALPHA = (r * 0.75 + 0.05) * b * force;
}
