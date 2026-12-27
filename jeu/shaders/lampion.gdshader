shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// un lampion de papier : chaud au cœur, plus roux vers le haut, avec ses côtes et sa flamme qui tremble
varying vec3 o; varying vec3 lieu;
void vertex() { o = VERTEX; lieu = MODEL_MATRIX[3].xyz; }
void fragment() {
	float h = clamp(o.y / 0.44, 0.0, 1.0); float t = 0.95 + 0.05 * sin(TIME * 7.0 + lieu.x * 3.0) * sin(TIME * 4.3 + lieu.z * 5.0); float bord = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	vec3 c = mix(vec3(1.0, 0.86, 0.46), vec3(0.96, 0.45, 0.17), smoothstep(0.05, 0.95, h * 0.8 + bord * 0.35)); float a = atan(o.z, o.x) * 8.0 / 6.2832; c *= 1.0 - 0.13 * smoothstep(0.10, 0.02, abs(fract(a) - 0.5)); c *= 1.0 - 0.10 * smoothstep(0.03, 0.01, abs(h - 0.5));
	if (h < 0.05) c = vec3(0.45, 0.25, 0.22);
	ALBEDO = lin(c * t * (0.90 + 0.16 * nuit));
}
