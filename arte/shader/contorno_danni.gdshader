shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;
// Nitro-Races 11/12: copy of contorno.gdshader that follows the dents (danni_auto.gdshaderinc).
// Selective "inverted hull" outline, to be used as the material's next_pass.
// Thickness proportional to distance (on screen it stays almost constant); it fades beyond dist_fine.
// Global colour and thickness (style variant) multiplied by a factor for the object's category.
#include "res://arte/shader/danni_auto.gdshaderinc"
global uniform vec4 manga_linea;
global uniform float manga_spessore;

uniform float fattore = 1.0;        // category: cars 1.0, buildings 1.2, rocks 0.8 ...
uniform float dist_fine = 70.0;

void vertex() {
	vec3 nn = NORMAL;
	pos_modello = VERTEX;
	nor_modello = NORMAL;
	zona_danno = danni_deforma(VERTEX, nn);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = distance(wp, CAMERA_POSITION_WORLD);
	float s = max(manga_spessore * fattore * d, 0.002) * (1.0 - smoothstep(dist_fine * 0.6, dist_fine, d));
	float sc = max(length(MODEL_MATRIX[0].xyz), 1e-4);
	VERTEX += normalize(NORMAL) * s / sc;
	// 4/12 (FPS): beyond dist_fine the hull collapses to a point: empty triangles that the graphics card throws away at once
	if (d > dist_fine) { VERTEX = vec3(0.0); }
}

void fragment() {
	if (danni_cofano_tolto()) discard;
	ALBEDO = manga_linea.rgb;
}
