shader_type spatial;
render_mode cull_disabled;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
// les décors qui bougent : roseaux pliés par le vent, nénuphars ballottés, ailes qui battent
uniform float plie = 0.0;
uniform float flotte = 0.0;
uniform float aile = 0.0;
varying vec3 pos;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float ph = o.x * 1.7 + o.z * 2.3;
	if (plie > 0.0) {
		float r = texture(bruit, o.xz * 0.012 - vent.xz * TIME * 0.022).r - 0.35; float h = max(VERTEX.y, 0.0); vec3 l = normalize(inverse(mat3(MODEL_MATRIX)) * vec3(vent.x, 0.0, vent.z) + 1e-4);
		VERTEX += l * (0.07 + r * 0.30 + 0.035 * sin(TIME * 2.3 + ph)) * h * h * plie; vec3 d = o - joueur; float k = 1.0 - smoothstep(0.3, 1.3, length(d.xz)); VERTEX += normalize(inverse(mat3(MODEL_MATRIX)) * vec3(d.x, 0.0, d.z) + 1e-4) * k * h * 0.45;
	}
	if (flotte > 0.0) { VERTEX.y += flotte * (0.012 * sin(TIME * 1.3 + ph) + VERTEX.x * 0.022 * sin(TIME * 1.0 + ph) + VERTEX.z * 0.018 * sin(TIME * 0.8 + ph * 1.3)); }
	if (aile > 0.0) { float b = smoothstep(-0.25, 0.35, sin(TIME * 0.55 + ph)); float a = abs(VERTEX.z); VERTEX.y += (sin(TIME * 7.5 + ph) * a * 0.62 - a * a * 0.18) * aile * b + a * a * 0.10 * (1.0 - b); }
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 c = lin(COLOR.rgb); float b = texture(bruit, pos.xz * 0.21 + pos.y * 0.17).g; c *= 0.94 + 0.12 * smoothstep(0.35, 0.65, b);
	if (plie > 0.0) { NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); } else if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
