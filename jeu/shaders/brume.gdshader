shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;
#include "commun.gdshaderinc"
uniform sampler2D prof : hint_depth_texture, filter_linear;
uniform vec3 teinte : source_color = vec3(1.0);
uniform float force = 0.3;
varying float ph;
void vertex() { ph = COLOR.a; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() {
	vec2 p = UV - 0.5; float d = length(p) * 2.0; float n = texture(bruit, UV * 0.35 + NODE_POSITION_WORLD.xz * 0.13 + TIME * 0.02).r; float a = smoothstep(1.0, 0.15, d + (n - 0.5) * 0.7);
	float z = texture(prof, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); a *= smoothstep(0.0, 0.7, VERTEX.z - q.z / q.w);
	ALBEDO = teinte * mix(vec3(1.0), vec3(0.50, 0.60, 0.95), nuit); ALPHA = a * force * ph;
}
