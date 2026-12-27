shader_type sky;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float nuit = 0.0; uniform float dore = 0.0; uniform float couvert = 0.0; uniform float arc = 0.0; uniform float brume = 0.0; uniform vec3 arc_dir = vec3(0.0, 0.0, 1.0);
float h31(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void sky() {
	float h = EYEDIR.y; vec3 bas = vec3(0.62, 0.86, 0.95); vec3 mil = vec3(0.16, 0.56, 0.90); vec3 ht = vec3(0.045, 0.26, 0.72);
	vec3 c = mix(bas, mil, smoothstep(-0.02, 0.28, h)); c = mix(c, ht, smoothstep(0.25, 0.95, h)); c = mix(c, vec3(1.0, 0.93, 0.80), smoothstep(0.10, -0.04, abs(h - 0.0)) * 0.35);
	c = mix(c, vec3(0.70, 0.88, 0.97), smoothstep(0.0, -0.08, h));
	c = mix(c, mix(vec3(1.0, 0.55, 0.34), vec3(0.42, 0.42, 0.78), smoothstep(0.0, 0.5, h)), dore * 0.72);
	c = mix(c, mix(vec3(0.10, 0.20, 0.50), vec3(0.015, 0.035, 0.16), smoothstep(-0.05, 0.6, h)), nuit);
	if (nuit > 0.01 && h > 0.0) { vec3 q = EYEDIR * 130.0; vec3 i = floor(q); float t = h31(i); float e = smoothstep(0.42, 0.05, length(fract(q) - 0.5)) * step(0.985, t); c += vec3(0.95, 0.95, 1.0) * e * nuit * (0.7 + 0.3 * sin(TIME * 2.0 + t * 900.0)) * 1.3; c += vec3(0.20, 0.16, 0.42) * smoothstep(0.55, 0.8, texture(bruit, EYEDIR.xz * 0.35 + EYEDIR.y * 0.4).r) * nuit * 0.6; }
	float s = dot(EYEDIR, LIGHT0_DIRECTION); c += vec3(1.0, 0.85, 0.6) * (smoothstep(0.9975, 0.9983, s) * 1.6 + pow(max(s, 0.0), 24.0) * 0.16 + pow(max(s, 0.0), 220.0) * 0.4);
	if (h > 0.02) {
		vec2 p = EYEDIR.xz / (h + 0.22); float a = texture(bruit, p * 0.10 + TIME * 0.0009).r * 0.65 + texture(bruit, p * vec2(0.42, 0.16) + TIME * 0.0016).g * 0.35;
		c = mix(c, vec3(1.0), smoothstep(0.60, 0.78, a) * 0.55 * smoothstep(0.05, 0.3, h) * (1.0 - nuit * 0.9));
	}
	// l'averse : un couvercle de nuages doux, plus clair à l'horizon
	if (couvert > 0.0) {
		vec2 p = EYEDIR.xz / (max(h, 0.0) + 0.30); float a = texture(bruit, p * 0.13 + TIME * 0.004).r * 0.6 + texture(bruit, p * vec2(0.34, 0.22) - TIME * 0.003).g * 0.4;
		vec3 g = mix(vec3(0.74, 0.82, 0.90), vec3(0.40, 0.50, 0.68), smoothstep(0.0, 0.55, h)); g = mix(g, g * 1.16, smoothstep(0.46, 0.54, a)); g = mix(g, g * 0.86, smoothstep(0.44, 0.38, a)); g *= mix(vec3(1.0), vec3(0.18, 0.26, 0.55), nuit); c = mix(c, g, couvert * smoothstep(-0.10, 0.02, h));
	}
	c = mix(c, mix(vec3(0.90, 0.92, 0.95), vec3(0.98, 0.86, 0.80), dore), brume * 0.9 * smoothstep(0.55, 0.0, h));
	// l'arc-en-ciel : six bandes franches, comme au crayon
	if (arc > 0.0) {
		float t = (0.80 - acos(clamp(dot(EYEDIR, normalize(arc_dir)), -1.0, 1.0))) / 0.135; float k = floor(t * 6.0); float f = fract(t * 6.0);
		if (t > 0.0 && t < 1.0) {
			vec3 b[6] = { vec3(0.98, 0.36, 0.36), vec3(1.0, 0.62, 0.28), vec3(1.0, 0.88, 0.38), vec3(0.48, 0.86, 0.48), vec3(0.36, 0.72, 0.98), vec3(0.66, 0.50, 0.95) }; int i = int(k); vec3 q = mix(b[i], b[min(i + 1, 5)], smoothstep(0.72, 1.0, f));
			c = mix(c, q, arc * 0.62 * smoothstep(0.0, 0.10, t) * smoothstep(1.0, 0.90, t) * smoothstep(-0.12, 0.10, h));
		}
	}
	COLOR = c;
}
