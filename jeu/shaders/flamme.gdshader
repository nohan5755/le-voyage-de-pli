shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "commun.gdshaderinc"
// une flamme dessinée : trois aplats, du blanc doré au corail, rongés par le bruit
void vertex() { float h = UV.y; VERTEX.xz *= 1.0 + 0.22 * sin(TIME * 9.0 + h * 7.0) * h; VERTEX.x += (texture(bruit, vec2(TIME * 0.35, h * 0.25)).r - 0.5) * h * h * 0.7; VERTEX.z += (texture(bruit, vec2(h * 0.25, TIME * 0.31)).g - 0.5) * h * h * 0.7; VERTEX.y *= 0.9 + 0.14 * sin(TIME * 7.3); }
void fragment() { float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float n = texture(bruit, vec2(UV.x * 0.8, UV.y * 0.5 - TIME * 0.55)).r; float c = f * 0.75 + (1.0 - UV.y) * 0.55 + (n - 0.5) * 0.7; if (UV.y > 0.45 + n * 0.75) discard; ALBEDO = c > 0.86 ? vec3(1.0, 0.90, 0.52) : (c > 0.55 ? vec3(1.0, 0.55, 0.12) : vec3(0.88, 0.20, 0.07)); }
