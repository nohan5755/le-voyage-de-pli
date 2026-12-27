shader_type spatial;
render_mode unshaded;
global uniform float nuit;
uniform vec2 regard = vec2(0.0);
varying vec3 p;
void vertex() { p = VERTEX / 3.0; }
void fragment() {
	vec2 q = vec2(p.z, p.y) - regard * 0.25; float d = length(q); float e = fwidth(d); vec3 c = vec3(1.0, 0.97, 0.90);
	vec3 ir = mix(vec3(1.0, 0.78, 0.28), vec3(0.75, 0.36, 0.10), smoothstep(-0.5, 0.6, q.y)); float an = atan(q.y, q.x); ir *= 0.92 + (0.13 * sin(an * 26.0) + 0.07 * sin(an * 61.0 + 1.3)) * smoothstep(0.25, 0.6, d); ir = mix(ir, vec3(1.0, 0.88, 0.45), 0.55 * smoothstep(0.36, 0.30, abs(d - 0.05) ) * smoothstep(0.1, 0.3, d));
	c = mix(ir, c, smoothstep(0.66 - e, 0.66 + e, d)); c = mix(c, vec3(0.20, 0.09, 0.10), smoothstep(0.60 - e, 0.60 + e, d) * (1.0 - smoothstep(0.68 - e, 0.68 + e, d)));
	c = mix(vec3(0.10, 0.05, 0.10), c, smoothstep(1.0 - e * 4.0, 1.0 + e * 4.0, length(q / vec2(0.20, 0.42)))); c = mix(vec3(1.0), c, smoothstep(0.13 - e, 0.13 + e, length(q - vec2(-0.20, 0.27))));
	c = mix(c, vec3(1.0, 0.95, 0.80), 0.75 * (1.0 - smoothstep(0.06 - e, 0.06 + e, length(q - vec2(0.17, -0.24)))));   // second reflet, plus petit
	c *= mix(vec3(0.62, 0.60, 0.78), vec3(1.0), smoothstep(0.78, 0.18, p.y + 0.10 * p.z * p.z));                      // l'ombre de la paupière sur le haut de l'œil
	ALBEDO = c * mix(1.0, 0.8, nuit);
}
