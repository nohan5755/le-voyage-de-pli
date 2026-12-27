shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// l'éclat d'une goutte au sol : un rond qui s'ouvre et trois perles
varying float age;
void vertex() { age = INSTANCE_CUSTOM.x; }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float l = length(p); float r = 0.25 + 0.65 * age; float a = smoothstep(0.11, 0.05, abs(l - r)); float an = atan(p.y, p.x) * 3.0 / 6.2832; float k = abs(fract(an) - 0.5) * 2.0; a = max(a, smoothstep(0.32, 0.18, length(vec2(k * l * 1.6, l - r * 0.62)) * 2.0));
	ALBEDO = mix(vec3(0.95, 0.99, 1.0), vec3(0.6, 0.72, 1.0), nuit); ALPHA = a * (1.0 - age) * 0.7;
}
