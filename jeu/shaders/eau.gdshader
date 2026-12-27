shader_type spatial;
render_mode cull_disabled, depth_draw_never;
#include "commun.gdshaderinc"
uniform sampler2D prof : hint_depth_texture, filter_nearest;
uniform float chute = 0.0;
uniform float large = 0.0;
uniform float ruisseau = 0.0; // 1 : la nappe porte dans ses couleurs la part du lagon, l'effacement, la pente et le courant
uniform vec4 impact = vec4(0.0); // où la cascade frappe l'eau : x, z, largeur de l'écume, présence
varying vec3 pos; varying vec4 riv;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; riv = mix(vec4(0.0, 1.0, 0.0, 0.0), COLOR, ruisseau); }
void fragment() {
	float z = texture(prof, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float d = max(VERTEX.z - q.z / q.w, 0.0);
	float dv = max(pos.y - (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).y, 0.0); d = min(d, max(dv, d * 0.35)); // la profondeur d'eau, à la verticale : l'écume reste un trait fin sur la berge
	vec3 c = mix(vec3(0.20, 0.78, 0.80), vec3(0.03, 0.42, 0.66), smoothstep(0.1, 2.2, d));
	c = mix(c, mix(vec3(0.42, 0.90, 0.86), vec3(0.05, 0.60, 0.78), smoothstep(0.05, 1.3, d)), max(large, riv.r));
	if (chute > 0.5) {
		float a = texture(bruit, vec2(UV.x * 0.9, UV.y * 0.35 - TIME * 0.42)).r * 0.6 + texture(bruit, vec2(UV.x * 1.7 + 0.3, UV.y * 0.22 - TIME * 0.60)).g * 0.4;
		c = mix(vec3(0.25, 0.74, 0.86), vec3(0.95, 1.0, 1.0), smoothstep(0.47, 0.53, a)); ALPHA = mix(1.0, smoothstep(1.0, 0.45, UV.y + (a - 0.5) * 0.6), step(0.9, chute)) * smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x) * 0.92;
	} else {
		vec2 u = pos.xz; float w = texture(bruit, u * 0.13 + TIME * 0.012).g + texture(bruit, u * 0.17 - TIME * vec2(0.010, 0.014)).g;
		if (riv.a > 0.01) { float w2 = texture(bruit, u * vec2(0.075, 0.19) - TIME * vec2(0.085, 0.004)).g + texture(bruit, u * vec2(0.11, 0.25) - TIME * vec2(0.125, -0.006)).g; w = mix(w, w2, riv.a); }
		float f = fwidth(w) * 0.8; c = mix(c, vec3(0.75, 0.97, 0.98), smoothstep(0.038 + f, 0.022 - min(f, 0.02), abs(w - 1.0)) * 0.55 * (1.0 - smoothstep(0.05, 0.16, f)));
		float ro = 0.0;
		if (impact.w > 0.0) { // les ronds partent de la chute et meurent en gagnant le large
			float l = length((u - impact.xy) * vec2(1.0, 1.0)) + (w - 1.0) * 0.55; float t = l * 1.25 - TIME * 1.5; float cr = smoothstep(0.80, 0.93, sin(t * 3.1416) * 0.5 + 0.5 + (w - 1.0) * 0.35);
			ro = cr * smoothstep(impact.z * 3.4, impact.z * 0.9, l) * smoothstep(impact.z * 0.5, impact.z * 0.9, l); c = mix(c, vec3(0.86, 0.99, 0.99), ro * 0.75);
		}
		if (pluie > 0.01) c = mix(c, vec3(0.88, 0.98, 1.0), ronds(u * 1.5, TIME) * pluie * 0.8);
		float ec = dv + sin(TIME * 1.3 + w * 9.0) * 0.018; float blanc = 1.0 - smoothstep(0.045, 0.06, ec);
		if (riv.b > 0.01) { float a = texture(bruit, u * vec2(0.083, 0.31) - TIME * vec2(0.14, 0.003)).r * 0.6 + texture(bruit, u * vec2(0.19, 0.47) - TIME * vec2(0.27, -0.004)).g * 0.4; blanc = max(blanc, smoothstep(0.60, 0.66, a * 0.70 + riv.b * 0.38)); }
		c = mix(c, vec3(0.93, 1.0, 0.99), blanc); ALPHA = max(mix(0.70, 0.93, smoothstep(0.0, 1.5, d)), blanc * 0.95) * riv.g;
	}
	ALBEDO = c * mix(vec3(1.0), vec3(0.55, 0.65, 0.95), nuit); ROUGHNESS = 0.2; SPECULAR = 0.3;
}
