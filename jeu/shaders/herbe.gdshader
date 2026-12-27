shader_type spatial;
render_mode cull_disabled;
#include "commun.gdshaderinc"
uniform float loin_ = 1.0; // le mode performance ramène la prairie plus près
varying vec3 teinte; varying float t; varying vec3 haut;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; t = UV.y; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float loin = smoothstep(75.0, 45.0, distance(o, CAMERA_POSITION_WORLD) / loin_); w = mix(vec3(w.x, o.y, w.z), w, loin);
	float r = texture(bruit, o.xz * 0.012 - vent.xz * TIME * 0.022).r - 0.35; float f = sin(TIME * 3.1 + o.x * 1.7 + o.z) * 0.05;
	w.xz += vent.xz * (r * (0.62 + 1.5 * rafale) + f * (1.0 + 2.2 * rafale) + 0.42 * rafale) * t * t * 0.42; w.y -= abs(r) * t * t * 0.07;
	vec3 d = o - joueur; float k = (1.0 - smoothstep(0.15, 0.85, length(d.xz))) * (1.0 - smoothstep(0.4, 1.1, abs(d.y)));
	w.xz += normalize(d.xz + 0.001) * k * 0.34 * t; w.y -= k * 0.24 * t;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	teinte = herbe_couleur(o.xz) * mix(vec3(1.0), vec3(0.80, 0.90, 0.92), mouille) * mix(1.0, 1.0 + max(r, 0.0) * 0.75, t); haut = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	ALBEDO = mix(teinte * 0.93, teinte * vec3(1.30, 1.16, 1.0) + vec3(0.02, 0.015, 0.0), t * t); NORMAL = haut; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() { DIFFUSE_LIGHT += smoothstep(0.0, 0.1, dot(NORMAL, LIGHT)) * (0.86 + 0.14 * dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI; }
