shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;
#include "commun.gdshaderinc"
// des gouttes en traits de crayon, dans une boîte qui suit la caméra ; force : la part des gouttes qui tombent
uniform float force = 0.0;
varying float v; varying float bout;
vec3 h3(float n) { return fract(sin(vec3(n, n + 1.7, n + 3.1) * 78.233) * 43758.5453); }
void vertex() {
	vec3 h = h3(float(INSTANCE_ID)); vec3 B = vec3(30.0, 18.0, 30.0); vec3 chute = vec3(vent.x * 2.2, -17.0 - 5.0 * h.z, vent.z * 2.2);
	vec3 p = h * B + chute * TIME; p = mod(p - CAMERA_POSITION_WORLD + B * 0.5, B) + CAMERA_POSITION_WORLD - B * 0.5; vec3 a = normalize(chute); vec3 r = normalize(cross(a, CAMERA_POSITION_WORLD - p) + 0.0001);
	float l = length(p - CAMERA_POSITION_WORLD); float ici = step(fract(h.x * 7.31 + h.y * 3.7), force);
	p += (a * (UV.y - 0.5) * (0.45 + 0.4 * h.y) + r * (UV.x - 0.5) * (0.013 + 0.0020 * l) * mix(0.35, 1.0, UV.y)) * ici; v = ici * smoothstep(1.6, 4.0, l) * smoothstep(15.0, 10.0, l); bout = UV.y;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() { ALBEDO = mix(vec3(0.93, 0.98, 1.0), vec3(0.55, 0.68, 1.0), nuit); ALPHA = v * 0.62 * smoothstep(0.0, 0.7, bout); }
