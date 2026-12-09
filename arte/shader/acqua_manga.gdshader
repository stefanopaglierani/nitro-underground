shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded, shadows_disabled;
// Acqua "manga" per OpenGL (deriva da prova_strade/v6/acqua_gl.gdshader). Colori a FASCE secondo la profondita'
// (turchese a riva, verde-acqua, blu al largo), schiuma bianca netta sulla riva con una seconda linea che va e viene,
// scintillii del sole. Profondita' dalla mappa precalcolata (profondita_2048.png), come nella v6.
global uniform vec4 manga_acqua_riva;
global uniform vec4 manga_acqua_media;
global uniform vec4 manga_acqua_largo;
global uniform vec4 manga_schiuma;
global uniform vec3 manga_dir_sole;        // direzione verso il sole (mondo)

uniform sampler2D profondita : filter_linear, repeat_disable;
uniform sampler2D onde_a : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D onde_b : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float scala_onde = 0.03;
uniform float velocita = 0.02;
varying vec3 wpos;

void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 uv = wpos.xz * scala_onde;
	vec3 n1 = texture(onde_a, uv + vec2(TIME * velocita, 0.0)).rgb;
	vec3 n2 = texture(onde_b, uv * 1.7 - vec2(0.0, TIME * velocita * 1.3)).rgb;
	vec3 nn = normalize(mix(n1, n2, 0.5) * 2.0 - 1.0);
	vec2 puv = (wpos.xz + 4096.0) / 8192.0;
	float p = (puv.x < 0.0 || puv.y < 0.0 || puv.x > 1.0 || puv.y > 1.0) ? 1.0 : texture(profondita, puv).r;
	float m = p * 25.0 + (nn.x) * 0.6;   // metri, con un po' di onda per bordi delle fasce non dritti
	// fasce di colore con bordi morbidi ma netti
	vec3 col = manga_acqua_riva.rgb;
	col = mix(col, manga_acqua_media.rgb, smoothstep(2.2, 2.6, m));
	col = mix(col, manga_acqua_largo.rgb, smoothstep(8.0, 9.0, m));
	float alfa = mix(0.55, 1.0, smoothstep(0.5, 2.5, m));
	// schiuma: bordo fisso sulla riva + linea che avanza e si ritira
	float riva = 1.0 - smoothstep(0.25, 0.4, m);
	float onda = sin(m * 3.0 - TIME * 1.2);
	float linea = smoothstep(0.92, 0.97, onda) * (1.0 - smoothstep(0.8, 2.2, m));
	float schiuma = max(riva, linea) * step(0.35, n1.r * 0.7 + 0.45);
	col = mix(col, manga_schiuma.rgb, schiuma);
	alfa = max(alfa, schiuma);
	// scintillii del sole (riflesso a puntini netti)
	vec3 v = normalize(CAMERA_POSITION_WORLD - wpos);
	vec3 r = reflect(-v, normalize(vec3(nn.x * 0.35, 1.0, nn.y * 0.35)));
	float sc = smoothstep(0.985, 0.99, dot(r, normalize(manga_dir_sole)));
	col += vec3(1.0, 0.97, 0.85) * sc * 0.9;
	ALBEDO = col;
	ALPHA = alfa;
}
