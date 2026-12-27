shader_type spatial;
render_mode shadows_disabled, ambient_light_disabled;
global uniform float nuit;
global uniform float dore;
uniform float avance = 0.0;
uniform float couvert = 0.0;
uniform float trou = 0.0; // 1 : Flanelle est là, les nuages lui font de la place
uniform vec3 clair : source_color = vec3(1.0, 0.99, 0.96);
uniform vec3 ombre : source_color = vec3(0.66, 0.78, 0.96);
uniform vec3 loin : source_color = vec3(0.70, 0.88, 0.97);
varying vec3 pos;
void vertex() {
	vec4 o = vec4(mod(MODEL_MATRIX[3].x + avance + 540.0, 1080.0) - 540.0, MODEL_MATRIX[3].yzw); float k = trou * (1.0 - smoothstep(88.0, 125.0, distance(o.xz, vec2(0.0, 160.0)))); o.y += o.y > 0.0 ? 70.0 * k : -16.0 * k;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(MODEL_MATRIX[0], MODEL_MATRIX[1], MODEL_MATRIX[2], o); pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float l = dot(n, normalize(vec3(-0.45, 0.75, 0.55)));
	vec3 c = mix(ombre, clair, smoothstep(-0.15, 0.45, l)); float d = length(pos - CAMERA_POSITION_WORLD);
	ALBEDO = vec3(0.0); EMISSION = mix(c, loin, smoothstep(90.0, 420.0, d) * 0.8); EMISSION *= mix(vec3(1.0), mix(vec3(0.95, 0.66, 0.72), vec3(1.08, 0.86, 0.72), smoothstep(-0.15, 0.45, l)), dore); EMISSION *= mix(vec3(1.0), vec3(0.25, 0.36, 0.72), nuit); SPECULAR = 0.0; ROUGHNESS = 1.0;
	EMISSION = mix(EMISSION, EMISSION * vec3(0.72, 0.75, 0.86), couvert); FOG = vec4(0.0);
}
