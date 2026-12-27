shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
#include "commun.gdshaderinc"
// une bulle : presque rien au centre, un bord clair, deux reflets dessinés ; mousse 1 : une boule de mousse pleine
uniform float mousse = 0.0;
void fragment() {
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 n = NORMAL; vec3 nu = mix(vec3(1.0), vec3(0.50, 0.60, 0.92), nuit);
	if (mousse > 0.5) { float h = dot(n, normalize((VIEW_MATRIX * vec4(-0.45, 0.85, 0.25, 0.0)).xyz)); ALBEDO = mix(vec3(0.62, 0.86, 0.95), vec3(1.0), smoothstep(-0.12, 0.10, h)) * nu; ALPHA = COLOR.a * smoothstep(0.98, 0.80, f); }
	else {
		float r1 = smoothstep(0.90, 0.95, dot(n, normalize(vec3(-0.45, 0.55, 0.70)))); float r2 = smoothstep(0.955, 0.98, dot(n, normalize(vec3(0.50, -0.45, 0.72)))); float bord = smoothstep(0.42, 0.86, f);
		vec3 iris = mix(vec3(0.62, 0.95, 1.0), vec3(1.0, 0.80, 0.95), smoothstep(-0.5, 0.6, n.y + n.x * 0.5)); ALBEDO = mix(iris, vec3(1.0), max(r1, r2)) * nu; ALPHA = clamp(bord * 0.75 + max(r1, r2 * 0.7) + 0.10, 0.0, 1.0) * COLOR.a;
	}
}
