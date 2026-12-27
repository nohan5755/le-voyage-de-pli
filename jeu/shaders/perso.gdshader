shader_type spatial;
// Personnages : les couleurs de sommets portent des distances, d'où des bords nets à toute échelle
#include "toon.gdshaderinc"
uniform vec3 base : source_color = vec3(0.94, 0.49, 0.16);
uniform vec3 c1 : source_color = vec3(1.0, 0.94, 0.85);
uniform vec3 c2 : source_color = vec3(0.29, 0.17, 0.21);
uniform vec3 c3 : source_color = vec3(0.96, 0.72, 0.63);
uniform bool champs = false;
uniform vec3 eclat : source_color = vec3(1.0);
uniform float flash = 0.0;
varying float haut;
float m(float f) { float e = max(fwidth(f), 0.002); return smoothstep(0.5 - e, 0.5 + e, f); }
void vertex() { haut = VERTEX.y; }
void fragment() {
	vec3 c = base;
	if (champs) { c = mix(c, c1, m(COLOR.r)); c = mix(c, c2, m(COLOR.g)); c = mix(c, c3, m(COLOR.b)); }
	ALBEDO = mix(c, eclat, flash);
	EMISSION = eclat * flash * 0.6;
	ROUGHNESS = 1.0; SPECULAR = 0.0;
}
