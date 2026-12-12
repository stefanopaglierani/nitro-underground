shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;
// Nitro-Races 11/12: copia di contorno.gdshader che segue le ammaccature (danni_auto.gdshaderinc).
// Contorno selettivo a "guscio rovesciato" (inverted hull), da usare come next_pass del materiale.
// Spessore proporzionale alla distanza (a schermo resta quasi costante); svanisce oltre dist_fine.
// Colore e spessore globali (variante di stile) moltiplicati per un fattore della categoria dell'oggetto.
#include "res://arte/shader/danni_auto.gdshaderinc"
global uniform vec4 manga_linea;
global uniform float manga_spessore;

uniform float fattore = 1.0;        // categoria: auto 1.0, edifici 1.2, rocce 0.8 ...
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
	// 4/12 (FPS): oltre dist_fine il guscio si chiude in un punto: triangoli vuoti che la scheda video scarta subito
	if (d > dist_fine) { VERTEX = vec3(0.0); }
}

void fragment() {
	if (danni_cofano_tolto()) discard;
	ALBEDO = manga_linea.rgb;
}
