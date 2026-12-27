shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// le bouillon au pied d'une chute : une nappe de mousse trouée de bulles, qui s'effiloche en dentelle vers le large
uniform vec2 forme = vec2(1.0); // la chute est plus large que profonde
varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment() {
	vec2 q = p / forme; float l = length(q); vec2 u = normalize(q + 1e-4); float an = atan(q.y, q.x);
	// deux nappes de bruit qui s'écartent du centre, fondues l'une dans l'autre : la mousse coule vers le bord sans jamais sauter
	float t1 = fract(TIME * 0.22); float t2 = fract(TIME * 0.22 + 0.5); float m = abs(t1 * 2.0 - 1.0);
	float a = mix(texture(bruit, (p - u * t1 * 1.5) * 0.24 + 0.13).r, texture(bruit, (p - u * t2 * 1.5) * 0.24 + 0.57).r, m);
	float b = mix(texture(bruit, (p - u * t1 * 1.5) * 0.66 + 0.31).g, texture(bruit, (p - u * t2 * 1.5) * 0.66 + 0.77).g, m);
	float n = a * 0.55 + b * 0.45; float f = fwidth(n) + 0.012;
	float plein = smoothstep(0.62 - f, 0.62 + f, n + (0.62 - l) * 0.95);
	float maille = 1.0 - smoothstep(0.028, 0.050 + f, abs(n - 0.50)); float dentelle = maille * smoothstep(1.0, 0.72, l + (a - 0.5) * 0.5);
	float ro = smoothstep(0.86, 0.97, sin((l * 3.1 - TIME * 0.55) * 6.2832 + (n - 0.5) * 5.0)) * smoothstep(1.0, 0.7, l) * smoothstep(0.35, 0.6, l) * 0.6;
	vec3 c = mix(vec3(0.72, 0.95, 0.97), vec3(1.0), max(plein, 0.35)); c = mix(c, vec3(0.80, 0.96, 0.98), step(b, 0.44) * plein * 0.8);
	ALBEDO = c * mix(vec3(1.0), vec3(0.50, 0.60, 0.92), nuit); ALPHA = clamp(max(plein * 0.96, max(dentelle * 0.85, ro)), 0.0, 1.0) * smoothstep(1.0, 0.94, l);
}
