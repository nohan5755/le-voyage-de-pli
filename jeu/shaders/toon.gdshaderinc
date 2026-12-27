// Lumière dessinée : une bascule nette mais douce, des ombres bleutées par l'ambiance, un liseré côté soleil
uniform float bascule = 0.05;
uniform float lisere = 0.35;
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float s = smoothstep(-0.02, 0.02 + bascule, ndl) * ATTENUATION;
	DIFFUSE_LIGHT += (s * 0.86 + max(ndl, 0.0) * ATTENUATION * 0.14) * LIGHT_COLOR / PI;
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	SPECULAR_LIGHT += smoothstep(0.25, 0.55, r * (0.4 + 0.6 * s)) * lisere * s * LIGHT_COLOR / PI * 0.5;
}
