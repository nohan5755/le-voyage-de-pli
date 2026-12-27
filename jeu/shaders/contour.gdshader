shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
uniform vec3 teinte : source_color = vec3(0.23, 0.11, 0.16);
uniform float epais = 1.0;
void vertex() {
	vec4 p = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float d = clamp(-p.z, 1.0, 14.0);
	VERTEX += NORMAL * 0.00125 * d * epais * clamp(1.6 - d * 0.05, 0.5, 1.2);
}
void fragment() { ALBEDO = teinte; }
