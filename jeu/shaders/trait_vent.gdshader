shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// un trait de vent qui file, fait sa boucle et s'évanouit
uniform float age = 0.0;
uniform float boucle = 1.0;
varying float cote;
vec3 lieu(float t) { float c = clamp((t - 0.52) / 0.22, 0.0, 1.0); float a = c * 6.2832 * boucle; return vec3((t - c * 0.10) * 13.0 + sin(a) * 0.95, sin(t * 7.0) * 0.45 + (1.0 - cos(a)) * 0.95, cos(t * 4.0) * 0.5 + c * 0.35); }
void vertex() {
	float t = age * 1.42 - 0.42 * (1.0 - UV.x); t = clamp(t, 0.0, 1.0); vec3 p = lieu(t); vec3 d = normalize(lieu(t + 0.004) - p); vec3 r = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - p;
	VERTEX = p + normalize(cross(d, r)) * (UV.y - 0.5) * 0.085 * sin(UV.x * 3.14159); cote = UV.y;
}
void fragment() { ALBEDO = vec3(1.0) * mix(vec3(1.0), vec3(0.65, 0.78, 1.0), nuit); ALPHA = 0.62 * smoothstep(0.0, 0.15, age) * smoothstep(1.0, 0.85, age); }
