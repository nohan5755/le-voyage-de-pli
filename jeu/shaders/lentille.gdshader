shader_type spatial;
render_mode unshaded;
uniform float feu = 0.0;
void fragment() { vec3 n = normalize(NORMAL); float r = pow(1.0 - abs(dot(n, VIEW)), 1.5); vec3 c = mix(vec3(0.36, 0.55, 0.68), vec3(0.80, 0.93, 1.0), step(0.5, r + 0.3 * n.y)); ALBEDO = mix(c, vec3(1.0, 0.82, 0.42) * 1.6, feu); }
