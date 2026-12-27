shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// les lucioles : elles s'allument avec la nuit, dérivent et clignotent chacune à son rythme
varying float vie;
void vertex() {
	vec4 g = INSTANCE_CUSTOM; float t = TIME * (0.25 + 0.2 * g.x) + g.y * 60.0; vec3 o = MODEL_MATRIX[3].xyz + vec3(sin(t) * 1.6 + sin(t * 2.7) * 0.4, 0.9 + 0.7 * sin(t * 1.3 + g.z * 6.0), cos(t * 0.9 + g.w * 6.0) * 1.6);
	vie = nuit * (0.25 + 0.75 * smoothstep(-0.1, 0.8, sin(TIME * (1.2 + g.z) + g.w * 40.0))); vec2 p = (UV - 0.5) * (0.42 + 0.2 * g.x) * step(0.02, nuit);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(o + INV_VIEW_MATRIX[0].xyz * p.x + INV_VIEW_MATRIX[1].xyz * p.y, 1.0)).xyz;
}
void fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = mix(vec3(0.75, 1.0, 0.35), vec3(1.0, 1.0, 0.85), smoothstep(0.3, 0.0, d)); ALPHA = (pow(max(1.0 - d, 0.0), 2.6) * 0.8 + smoothstep(0.20, 0.10, d)) * vie; }
