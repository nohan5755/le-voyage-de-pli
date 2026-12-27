shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// l'arc-en-ciel dans l'embrun : il ne se voit que de jour, et va et vient avec la brume
void fragment() {
	float h = UV.y; vec3 c = clamp(abs(fract(vec3(0.83, 0.50, 0.17) - (1.0 - h) * 0.80) * 6.0 - 3.0) - 1.0, 0.0, 1.0); float n = texture(bruit, vec2(UV.x * 0.5 + TIME * 0.015, TIME * 0.01)).r;
	float face = abs(dot(normalize(NORMAL), VIEW)); ALBEDO = c; ALPHA = smoothstep(0.0, 0.22, h) * smoothstep(1.0, 0.78, h) * smoothstep(0.0, 0.16, UV.x) * smoothstep(1.0, 0.84, UV.x) * (0.10 + 0.22 * smoothstep(0.35, 0.65, n)) * (1.0 - nuit) * smoothstep(0.15, 0.6, face);
}
