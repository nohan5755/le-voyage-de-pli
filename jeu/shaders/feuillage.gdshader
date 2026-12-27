shader_type spatial;
render_mode cull_disabled;
#include "commun.gdshaderinc"
#include "toon.gdshaderinc"
uniform sampler2D feuille : filter_linear_mipmap;
uniform vec3 clair : source_color = vec3(0.60, 0.84, 0.25);
uniform vec3 fonce : source_color = vec3(0.10, 0.52, 0.30);
varying float hh;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; hh = COLOR.r; float g = sin(TIME * 1.6 + o.x + VERTEX.x * 1.3) * 0.05 + sin(TIME * 2.7 + VERTEX.z * 2.0 + o.z) * 0.03; g *= 1.0 + 1.9 * rafale;
	vec2 c = (UV - 0.5) * 2.0 * UV2.x; float a = UV2.y + g * 1.5; c = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * c;
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX + vec3(g, g * 0.4, g), 1.0)).xyz; float e = length(MODEL_MATRIX[0].xyz);
	v.xy += c * e; POSITION = PROJECTION_MATRIX * vec4(v, 1.0); VERTEX = (inverse(MODELVIEW_MATRIX) * vec4(v, 1.0)).xyz;
}
void fragment() {
	float pr = length(VERTEX); if (pr < 3.2 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(0.8, 3.2, pr)) discard;
	// ce qui se trouve entre la caméra et le renard s'efface
	vec3 pl = (VIEW_MATRIX * vec4(joueur + vec3(0.0, 0.7, 0.0), 1.0)).xyz; float lp = length(pl); vec3 dp = pl / max(lp, 0.01); float av = dot(VERTEX, dp);
	if (lp < 14.0 && av > 0.0 && av < lp - 0.8) { float ec = length(VERTEX - dp * av) / mix(1.1, 1.9, av / lp); if (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) > smoothstep(0.75, 1.25, ec)) discard; }
	ALPHA = texture(feuille, UV).a; ALPHA_SCISSOR_THRESHOLD = 0.45; if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = mix(fonce, clair, smoothstep(0.1, 0.95, hh)); ROUGHNESS = 1.0; SPECULAR = 0.0;
}
