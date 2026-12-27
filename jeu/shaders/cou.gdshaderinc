// Le cou des îles : la tête tourne d'un bloc, le cou suit en se courbant, la base ne bouge pas. Même calcul dans tete_ile.gd (TeteIle.place)
uniform vec3 cou_base; uniform vec3 cou_dir = vec3(0.0, 0.0, 1.0); uniform vec2 cou_bornes = vec2(2.0, 16.0); // où le cou commence et finit de plier, en mètres depuis sa base
uniform vec3 cou_pivot; uniform vec3 cou_tour = vec3(0.0); uniform vec3 cou_leve = vec3(0.0); // l'axe multiplié par l'angle, et la montée
float cou_part(vec3 v) { return smoothstep(cou_bornes.x, cou_bornes.y, dot(v - cou_base, cou_dir)); }
vec3 cou_vire(vec3 v, float w) { float a = length(cou_tour) * w; if (abs(a) < 1e-5) return v; vec3 k = normalize(cou_tour); return v * cos(a) + cross(k, v) * sin(a) + k * dot(k, v) * (1.0 - cos(a)); }
vec3 cou_plie(vec3 v) { float w = cou_part(v); return cou_pivot + cou_vire(v - cou_pivot, w) + cou_leve * w; }
