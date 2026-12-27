shader_type spatial;
#include "toon.gdshaderinc"
#include "laine.gdshaderinc"
// des boucles serrées : le creux est mauve, chaque mèche porte sa spirale
vec3 lin(vec3 c) { return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045))); }
void vertex() { VERTEX = friser(VERTEX, NORMAL, COLOR.a, MODEL_MATRIX); }
void fragment() {
	vec3 c = lin(COLOR.rgb);
	float r = length(UV); float a = atan(UV.y, UV.x) / 6.28318;
	float k = r * 3.3 - a; float d = abs(fract(k) - 0.5) / 3.3; // distance au trait, en rayons de boucle
	float e = max(length(fwidth(UV)), 1e-4); float l = 0.042;
	float s = (1.0 - smoothstep(l - e * 0.6, l + e * 0.6, d)) * smoothstep(0.10, 0.18, r) * (1.0 - smoothstep(0.56, 0.66, r)) * (1.0 - smoothstep(0.10, 0.30, e));
	c = mix(c, c * vec3(0.60, 0.53, 0.78), s * 0.85);
	c *= mix(0.80, 1.0, smoothstep(0.25, 0.85, UV2.y));
	ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
