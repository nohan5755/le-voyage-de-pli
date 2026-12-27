shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 teinte : source_color = vec4(0.05, 0.10, 0.25, 0.5);
void fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = teinte.rgb; ALPHA = teinte.a * (1.0 - smoothstep(0.6, 1.0, d)); }
