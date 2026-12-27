shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() { float f = pow(abs(dot(normalize(NORMAL), VIEW)), 1.6); ALBEDO = vec3(1.0, 0.86, 0.52); ALPHA = f * 0.34 * pow(UV.y * 2.0 > 1.0 ? 1.0 : UV.y * 2.0, 1.2); }
