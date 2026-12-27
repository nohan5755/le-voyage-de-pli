shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec3 teinte : source_color = vec3(1.0, 0.8, 0.35);
uniform float force = 0.6;
uniform float anneau = 0.0;
uniform float face = 1.0;
void vertex() { if (face > 0.5) MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { float d = length(UV - 0.5) * 2.0; float a = pow(max(1.0 - d, 0.0), 2.2); if (anneau > 0.5) a = smoothstep(0.55, 0.85, d) * (1.0 - smoothstep(0.88, 1.0, d)); ALBEDO = teinte; ALPHA = a * force; }
