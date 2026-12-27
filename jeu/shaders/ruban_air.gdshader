shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// les coups de pinceau du vent : chaque ruban grimpe en hélice, s'effile aux deux bouts et finit en crosse au sommet
uniform float rayon = 2.0;
uniform float haut = 12.0;
uniform float force = 1.0;
uniform vec3 teinte : source_color = vec3(1.0);
varying float vie; varying float cote;
vec3 lieu(float t, vec4 g) {
	float s = clamp(t, 0.0, 1.0); float r = rayon * (mix(0.50, 0.80, smoothstep(0.0, 0.25, s)) + 0.22 * (g.x - 0.5) + 0.42 * smoothstep(0.70, 1.0, s)); float a = g.y * 6.2832 + s * (7.5 + 4.5 * g.z) + TIME * 0.5;
	float cr = smoothstep(0.86, 1.14, t); a += cr * 4.6; r *= 1.0 - cr * 0.70; return vec3(cos(a) * r, 0.25 + min(t, 1.0) * haut * (0.80 + 0.17 * g.z) - cr * 0.55, sin(a) * r);
}
void vertex() {
	vec4 g = COLOR; float l = 0.20 + 0.16 * g.x; float v = 0.17 + 0.10 * g.w; float tete = fract(TIME * v + g.y * 7.13 + g.w * 3.7) * (1.30 + l); float t = tete - l * (1.0 - UV.x);
	vec3 p = lieu(t, g); vec3 q = lieu(t + 0.01, g); vec3 d = normalize(q - p + vec3(0.0, 1e-4, 0.0)); vec3 r = normalize(vec3(p.x, 0.0, p.z) + 1e-4); vec3 w = normalize(cross(d, r));
	float e = pow(sin(clamp(UV.x, 0.0, 1.0) * 3.14159), 0.75) * (0.085 + 0.13 * g.w) * (0.75 + rayon * 0.16); VERTEX = p + w * e * (UV.y - 0.5) * 2.0;
	vie = smoothstep(-0.02, 0.06, t) * (1.0 - smoothstep(1.02, 1.20, t)); cote = UV.y;
}
void fragment() { ALBEDO = mix(teinte, vec3(1.0), smoothstep(0.25, 0.6, cote)) * mix(vec3(1.0), vec3(0.68, 0.80, 1.0), nuit * 0.8); ALPHA = vie * force * mix(0.45, 0.95, smoothstep(0.15, 0.55, cote)); }
