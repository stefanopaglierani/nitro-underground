shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled, fog_disabled;
// Inverted hull outline for the big monuments (temples, 6/12/2026): like contorno.gdshader but the thickness does not
// exceed `spessore_max` metres, so from afar the columns do not turn into a black blot, and it is visible up to dist_fine.
global uniform vec4 manga_linea;
global uniform float manga_spessore;

uniform float fattore = 1.6;
uniform float spessore_max = 0.22;
uniform float dist_fine = 600.0;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = distance(wp, CAMERA_POSITION_WORLD);
	float s = clamp(manga_spessore * fattore * d, 0.03, spessore_max) * (1.0 - smoothstep(dist_fine * 0.7, dist_fine, d));
	float sc = max(length(MODEL_MATRIX[0].xyz), 1e-4);
	VERTEX += normalize(NORMAL) * s / sc;
	if (d > dist_fine) { VERTEX = vec3(0.0); }
}

void fragment() {
	ALBEDO = manga_linea.rgb;
}
