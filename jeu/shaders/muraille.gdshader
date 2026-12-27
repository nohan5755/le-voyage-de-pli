shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, shadows_disabled, depth_draw_never;
// le mur de vent du col : de longues bourrasques couchées qui défilent
uniform float force = 1.0;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
void fragment() {
	vec2 u = UV; float t = TIME; float a = texture(bruit, vec2(u.x * 0.55 - t * 0.55, u.y * 2.2 + 0.05 * sin(u.x * 9.0 + t * 2.0))).r; float b = texture(bruit, vec2(u.x * 0.9 - t * 0.95, u.y * 4.0 + 0.3)).g;
	float s = smoothstep(0.52, 0.72, a) * 0.6 + smoothstep(0.58, 0.8, b) * 0.6; float bord = smoothstep(0.0, 0.30, u.x) * smoothstep(1.0, 0.70, u.x) * smoothstep(0.0, 0.25, u.y) * smoothstep(1.0, 0.75, u.y);
	ALBEDO = mix(vec3(1.0, 0.93, 0.80), vec3(1.0, 0.80, 0.55), b); ALPHA = clamp(s + 0.10, 0.0, 0.8) * bord * force;
}
