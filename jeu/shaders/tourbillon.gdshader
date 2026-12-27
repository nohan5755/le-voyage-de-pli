shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// à plat : l'appel d'air au pied de la colonne (cime 0), les ronds qui se dispersent en haut (cime 1)
uniform float cime = 0.0;
uniform float force = 1.0;
uniform vec3 teinte : source_color = vec3(0.86, 0.98, 1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float l = length(p); float a = atan(p.y, p.x) / 6.2832; float n = texture(bruit, p * 0.35 + 0.5).g - 0.5; float r = 0.0;
	if (cime < 0.5) {
		float s = fract(a * 3.0 + log(max(l, 0.03)) * 0.95 + TIME * 0.55 + n * 0.25); float f = min(fwidth(l) * 6.0, 0.2); float w = 0.10 + 0.13 * (1.0 - l); r = smoothstep(w + f, w - 0.03, abs(s - 0.5)) * smoothstep(1.0, 0.55, l) * smoothstep(0.05, 0.22, l);
		float g = fract(TIME * 0.42); r = max(r, smoothstep(0.05, 0.0, abs(l - (1.0 - g) * 0.95 + n * 0.10)) * g * 0.8 * step(l, 0.98)); r += 0.10 * smoothstep(1.0, 0.2, l);
	} else for (int k = 0; k < 3; k++) { float g = fract(TIME * 0.30 + float(k) / 3.0); float e = 0.075 * (1.0 - g) + 0.012; r = max(r, smoothstep(e, e * 0.35, abs(l - mix(0.30, 0.95, pow(g, 0.7)) + n * 0.10 * g)) * sin(g * 3.1416) * smoothstep(0.25, 0.75, texture(bruit, vec2(a, g * 0.12 + float(k) * 0.37)).r + 0.45 * (1.0 - g)) * 0.8); }
	ALBEDO = mix(teinte, vec3(1.0), r * 0.6) * mix(vec3(1.0), vec3(0.62, 0.74, 1.0), nuit * 0.8); ALPHA = clamp(r * force, 0.0, 0.9);
}
