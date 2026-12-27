// La laine du mouton : la même déformation pour la toison et pour son trait de contour
global uniform vec3 vent;
global uniform float rafale;
instance uniform vec3 elan = vec3(0.0); // le retard de la laine sur le corps, dans le repère de la pièce
instance uniform float gonfle = 0.0;    // 1 : ébouriffée ; négatif : plaquée par l'air
instance uniform float phase = 0.0;
vec3 friser(vec3 v, vec3 n, float loin, mat4 monde) {
	float t = TIME;
	// elle respire, une risée la parcourt, chaque mèche tremble un peu
	float r = sin(t * 1.7 + phase) * 0.006 + sin(dot(v, vec3(9.0, 5.0, 7.0)) - t * 3.4 + phase) * (0.007 + 0.016 * rafale) + sin(dot(v, vec3(-17.0, 23.0, 19.0)) + t * 5.1) * 0.0035;
	vec3 w = normalize(inverse(mat3(monde)) * vec3(vent.x, 0.0, vent.z) + 1e-4);
	float haut = smoothstep(0.35, 1.05, v.y);
	return v + n * (r + gonfle * 0.045) * loin + (elan * (0.35 + 0.65 * haut) + w * (0.010 + 0.035 * rafale) * haut * sin(t * 1.9 + v.x * 3.0 + phase)) * loin;
}
