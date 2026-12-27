shader_type spatial;
render_mode cull_disabled;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
#include "cou.gdshaderinc"
// L'écharpe de l'île : de la grosse laine. Chaque maille est un V bombé ; les rangs vont en travers, les rayures changent de laine
uniform float mailles = 13.0; // dans la largeur
uniform float rang = 0.30; // hauteur d'un rang, en mètres
uniform float plie = 1.0; // 1 : suit le cou de l'île ; 0 : libre
varying vec3 tg; varying float franges;
void vertex() { tg = TANGENT; franges = COLOR.a; if (plie > 0.5) { float w = cou_part(VERTEX); VERTEX = cou_pivot + cou_vire(VERTEX - cou_pivot, w) + cou_leve * w; NORMAL = cou_vire(NORMAL, w); } }
void fragment() {
	vec3 c = lin(COLOR.rgb); vec3 n = NORMAL; if (!FRONT_FACING) n = -n;
	if (franges > 0.5) {
		vec2 p = vec2(UV.x * mailles, UV.y / rang); float px = max(fwidth(p.x), fwidth(p.y)); float vu = 1.0 - smoothstep(0.25, 0.70, px);
		float x = fract(p.x) - 0.5; float y = p.y + abs(x) * 0.9; float r = floor(y); float t = fract(y) - 0.5; float h = fract(sin(r * 12.9 + floor(p.x) * 78.2) * 43758.5);
		// le brin : deux lobes inclinés qui se rejoignent au milieu de la maille
		float bx = abs(abs(x) - 0.25) / 0.25; float lobe = 1.0 - smoothstep(0.55, 1.0, max(bx, abs(t) * 1.9)); float creux = 1.0 - smoothstep(0.02, 0.14, min(abs(x), 0.5 - abs(x)));
		float fil = sin((t * 2.6 + bx * sign(x) * 1.2) * 9.0); c *= mix(1.0, mix(0.66, 1.06, lobe), vu); c *= 1.0 - 0.22 * vu * creux; c *= 1.0 + 0.05 * vu * fil; c *= 0.96 + 0.08 * h;
		vec3 T = normalize(TANGENT); vec3 B = normalize(BINORMAL); n = normalize(n + (T * sign(x) * (abs(x) - 0.25) * 2.4 + B * t * 1.3) * vu);
		c *= 0.90 + 0.18 * smoothstep(0.35, 0.65, texture(bruit, UV * vec2(1.1, 0.13)).r); // la laine n'est jamais tout à fait la même
	} else { float b = sin(UV.x * 40.0 + UV.y * 9.0); c *= 0.94 + 0.08 * b; }
	c = mix(c, c * vec3(0.52, 0.44, 0.66), (1.0 - UV2.y) * 0.75);
	NORMAL = n; ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
