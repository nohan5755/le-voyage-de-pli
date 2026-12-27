global uniform vec3 joueur;
global uniform vec3 vent;
global uniform float nuit;
global uniform float mouille; // le sol après l'averse
global uniform float pluie;
global uniform float rafale; // le grand vent
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable, hint_default_white;
vec3 lin(vec3 c) { return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045))); }
// les ronds que font les gouttes sur l'eau : un par case, chacun à son heure
float ronds(vec2 p, float t) {
	float s = 0.0; for (int k = 0; k < 2; k++) { vec2 q = p * (1.0 + 0.37 * float(k)) + float(k) * 7.3; vec2 i = floor(q); vec2 f = fract(q) - 0.5; float h = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453); float a = fract(t * 1.15 + h); vec2 c = (vec2(fract(h * 17.3), fract(h * 91.7)) - 0.5) * 0.35; s = max(s, smoothstep(0.055, 0.025, abs(length(f - c) - a * 0.30)) * (1.0 - a)); }
	return s;
}
// au sud commence Flanelle : tout y tourne à l'or et au roux
float automne(vec2 p) { return smoothstep(66.0, 86.0, p.y) * (1.0 - smoothstep(118.0, 140.0, abs(p.x))) * (1.0 - smoothstep(270.0, 290.0, p.y)); }
vec3 herbe_couleur(vec2 p) {
	float a = texture(bruit, p * 0.011).r; float b = texture(bruit, p * 0.045).g;
	vec3 c = mix(vec3(0.17, 0.56, 0.19), vec3(0.45, 0.73, 0.16), smoothstep(0.25, 0.8, a));
	c = mix(c, vec3(0.10, 0.47, 0.26), smoothstep(0.62, 0.8, b) * 0.45); float au = automne(p); if (au <= 0.0) return c;
	vec3 o = mix(vec3(0.74, 0.44, 0.07), vec3(0.93, 0.66, 0.14), smoothstep(0.25, 0.8, a)); o = mix(o, vec3(0.52, 0.55, 0.12), smoothstep(0.52, 0.75, texture(bruit, p * 0.019 + 0.3).g) * 0.8);
	return mix(c, mix(o, vec3(0.78, 0.27, 0.09), smoothstep(0.60, 0.8, b) * 0.55), au);
}
