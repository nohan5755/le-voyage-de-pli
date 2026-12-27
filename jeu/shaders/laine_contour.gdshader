shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
#include "laine.gdshaderinc"
// le trait d'encre des personnages (contour.gdshader), autour d'une toison qui bouge
uniform vec3 teinte : source_color = vec3(0.36, 0.27, 0.42);
void vertex() {
	vec3 v = friser(VERTEX, NORMAL, COLOR.a, MODEL_MATRIX);
	float d = clamp(-(MODELVIEW_MATRIX * vec4(v, 1.0)).z, 1.0, 14.0);
	VERTEX = v + NORMAL * 0.00125 * d * clamp(1.6 - d * 0.05, 0.5, 1.2);
}
void fragment() { ALBEDO = teinte; }
