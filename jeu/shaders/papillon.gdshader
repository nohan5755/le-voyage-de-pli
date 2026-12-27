shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "commun.gdshaderinc"
// un papillon par instance : il va de fleur en fleur autour de la sienne, s'écarte quand Pli approche, dort la nuit
varying vec3 col;
void vertex() {
	vec4 g = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; float t = TIME * (0.35 + 0.3 * g.x) + g.y * 50.0;
	vec3 a = vec3(sin(t) * 1.3 + sin(t * 2.3 + g.z * 6.0) * 0.5, 1.00 + 0.40 * sin(t * 1.7) + 0.12 * sin(t * 7.0), cos(t * 0.8 + g.w * 6.0) * 1.3 + cos(t * 1.9) * 0.4);
	vec3 a2 = vec3(sin(t + 0.05) * 1.3 + sin((t + 0.05) * 2.3 + g.z * 6.0) * 0.5, 0.0, cos((t + 0.05) * 0.8 + g.w * 6.0) * 1.3 + cos((t + 0.05) * 1.9) * 0.4);
	vec3 d = o + a - joueur; float k = 1.0 - smoothstep(0.6, 2.4, length(d)); a += vec3(normalize(d.xz + 1e-3).x, 1.1, normalize(d.xz + 1e-3).y) * k * 1.2;
	vec2 v = normalize(a2.xz - a.xz + 1e-4); float b = sin(TIME * (13.0 + 5.0 * g.x) + g.y * 40.0) * 0.80 + 0.45; vec3 p = VERTEX * 1.15; float l = abs(p.x); p = vec3(sign(p.x) * l * cos(b), l * sin(b), p.z) * (1.0 - nuit) * smoothstep(60.0, 45.0, distance(o, CAMERA_POSITION_WORLD));
	vec3 w = o + a + vec3(-v.y, 0.0, v.x) * p.x + vec3(0.0, p.y, 0.0) + vec3(v.x, 0.0, v.y) * p.z; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz; col = mix(COLOR.rgb, vec3(0.05, 0.03, 0.06), UV.x);
}
void fragment() { ALBEDO = col; EMISSION = col * 0.35; ROUGHNESS = 1.0; SPECULAR = 0.0; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
