shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// ce que le vent emporte : pétales, feuilles, aigrettes, chacun sur son orbite, en culbutant
uniform float rayon = 2.0;
uniform float haut = 12.0;
uniform float lueur = 0.0;
varying vec3 col;
void vertex() {
	vec4 g = INSTANCE_CUSTOM; float t = fract(TIME * (0.075 + 0.06 * g.x) + g.y); float r = rayon * (0.35 + 0.55 * g.z + 0.35 * smoothstep(0.75, 1.0, t)); float a = g.w * 6.2832 + TIME * (1.5 + 1.3 * g.x) + t * 5.0;
	float e = smoothstep(0.0, 0.07, t) * smoothstep(1.0, 0.90, t); vec3 b = vec3(TIME * (2.0 + 3.0 * g.z) + g.y * 20.0, TIME * (1.4 + 2.0 * g.w) + g.x * 20.0, g.z * 6.0); vec3 s = sin(b); vec3 c = cos(b);
	mat3 m = mat3(vec3(c.y * c.z, c.y * s.z, -s.y), vec3(s.x * s.y * c.z - c.x * s.z, s.x * s.y * s.z + c.x * c.z, s.x * c.y), vec3(c.x * s.y * c.z + s.x * s.z, c.x * s.y * s.z - s.x * c.z, c.x * c.y));
	VERTEX = m * VERTEX * e + vec3(cos(a) * r, 0.2 + t * haut * 0.98 + 0.25 * sin(TIME * 1.7 + g.w * 30.0), sin(a) * r); NORMAL = m * NORMAL; col = COLOR.rgb;
}
void fragment() { ALBEDO = col; EMISSION = col * lueur; ROUGHNESS = 1.0; SPECULAR = 0.0; if (!FRONT_FACING) NORMAL = -NORMAL; }
void light() { float n = dot(NORMAL, LIGHT); DIFFUSE_LIGHT += (smoothstep(-0.05, 0.1, n) * 0.75 + smoothstep(-0.05, 0.1, -n) * 0.45 + 0.2) * ATTENUATION * LIGHT_COLOR / PI; }
