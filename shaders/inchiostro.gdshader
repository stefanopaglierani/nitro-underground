shader_type spatial;
// Nitro-Racers 11/12 (prova "fumetto moderno", scripts/stile_fumetto.gd): inchiostro a tutto schermo. Su un quadrato
// davanti alla telecamera legge solo la profondita' (niente copia dello schermo) e disegna una linea scura sul lato
// vicino di ogni salto di profondita': sagome di montagne, creste, rocce, alberi e case. Sfuma con la distanza.
// Compatibile con il renderer Compatibility (OpenGL).
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 ink : source_color = vec3(0.03, 0.02, 0.05);
uniform float line_px = 1.2;       // spessore a 720 righe (si adatta alla risoluzione)
uniform float soglia = 0.045;      // salto relativo di profondita' che fa linea
uniform float forza = 0.85;
uniform float vicino = 2.5;        // sotto questa distanza niente linee (cruscotto, auto del giocatore)
uniform float lontano = 900.0;     // oltre sfuma

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.5, 1.0);
}

float lin(vec2 uv, mat4 inv_proj) {
	float z = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(uv, z) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, z, 1.0);
#endif
	return -v.z / v.w;
}

void fragment() {
	float k = VIEWPORT_SIZE.y / 720.0;
	vec2 e = line_px * k / VIEWPORT_SIZE;
	vec2 uv = SCREEN_UV;
	float c = lin(uv, INV_PROJECTION_MATRIX);
	float n = lin(uv + vec2(0.0, e.y), INV_PROJECTION_MATRIX);
	float s = lin(uv - vec2(0.0, e.y), INV_PROJECTION_MATRIX);
	float w = lin(uv - vec2(e.x, 0.0), INV_PROJECTION_MATRIX);
	float o = lin(uv + vec2(e.x, 0.0), INV_PROJECTION_MATRIX);
	// solo il lato vicino del salto (il pixel e' davanti ai vicini): linea netta, non doppia
	float salto = max(max(n, s), max(w, o)) - c;
	float rel = salto / max(c, 0.001);
	// sui pendii lisci la profondita' cresce in modo regolare: conta solo il salto oltre la media dei lati opposti
	float curva = abs((n + s) * 0.5 - c) + abs((w + o) * 0.5 - c);
	float linea = smoothstep(soglia, soglia * 1.8, rel) * smoothstep(soglia * 0.5, soglia, curva / max(c, 0.001));
	linea *= smoothstep(vicino, vicino * 1.6, c) * (1.0 - smoothstep(lontano * 0.5, lontano, c));
	ALBEDO = ink;
	ALPHA = linea * forza;
}
