shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// le voile d'une colonne d'air : un fuseau qui ondule, strié de courants en hélice, plus dense sur ses bords
uniform float rayon = 2.0;
uniform float haut = 12.0;
uniform float force = 1.0;
uniform float sens = 1.0;
uniform vec3 teinte : source_color = vec3(0.86, 0.98, 1.0);
varying vec3 pos; varying vec3 axe;
float gabarit(float t) { return mix(0.62, 0.86, smoothstep(0.0, 0.18, t)) + 0.30 * smoothstep(0.62, 1.05, t) + 0.16 * smoothstep(0.10, 0.0, t); }
void vertex() {
	float t = UV.y; float a = UV.x * 6.2832; float r = rayon * gabarit(t) * (1.0 + 0.05 * sin(t * 9.0 - TIME * 2.6 + a * 2.0) + 0.035 * sin(t * 17.0 - TIME * 4.1 - a * 3.0));
	vec2 d = vec2(sin(t * 4.2 - TIME * 1.1), cos(t * 3.6 - TIME * 0.9)) * 0.10 * rayon * t; VERTEX = vec3(cos(a) * r + d.x, t * haut, sin(a) * r + d.y); NORMAL = vec3(cos(a), 0.0, sin(a));
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float t = UV.y; float f = abs(dot(normalize(NORMAL), VIEW)); float bord = pow(1.0 - f, 1.7);
	vec2 u = vec2(UV.x * 2.0 + t * 1.15 * sens, t * haut * 0.075); float n = texture(bruit, u * vec2(1.0, 1.0) + vec2(-TIME * 0.05 * sens, -TIME * 0.40)).r * 0.55 + texture(bruit, u * vec2(2.0, 1.7) + vec2(-TIME * 0.09 * sens, -TIME * 0.62)).g * 0.45;
	float strie = smoothstep(0.54, 0.60, n) * 0.55 + smoothstep(0.63, 0.67, n) * 0.45;
	float h = smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.62 + (n - 0.5) * 0.8, 1.0, t)); float la = exp(-dot(pos - joueur - vec3(0.0, 0.6, 0.0), pos - joueur - vec3(0.0, 0.6, 0.0)) / (rayon * rayon * 1.4));
	ALBEDO = mix(teinte, vec3(1.0), strie * 0.7 + la * 0.3) * mix(vec3(1.0), vec3(0.62, 0.74, 1.0), nuit * 0.8); float troue = smoothstep(0.34, 0.60, texture(bruit, u * vec2(0.5, 0.6) + vec2(0.0, -TIME * 0.21)).g); ALPHA = clamp((0.035 + bord * 0.24 * troue + strie * (0.15 + bord * 0.30) + la * 0.10) * h * force, 0.0, 0.85);
}
