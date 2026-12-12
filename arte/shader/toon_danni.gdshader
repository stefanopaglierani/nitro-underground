shader_type spatial;
render_mode cull_back;   // 11/12: senza specular_disabled, per i punti luce del fumetto (spenti di base)
// Nitro-Races 11/12: copia di toon.gdshader con i danni visibili (danni_auto.gdshaderinc), solo per le auto.
// Materiale "manga" per oggetti (auto, edifici, rocce, tronchi). Colore e texture vengono copiati dal materiale
// originale (arte/stile_manga.gd). Saturazione piu' alta, dettagli fotografici attenuati, filo di luce sui bordi
// (rim) e luce a fasce (toon_luce.gdshaderinc).
#include "res://arte/shader/toon_luce.gdshaderinc"
#include "res://arte/shader/danni_auto.gdshaderinc"
global uniform float manga_saturazione;
global uniform float manga_semplifica;
global uniform float manga_rim;
global uniform float manga_contrasto;   // 11/12 fumetto: colori piu' decisi (1 = come prima)

uniform vec4 colore : source_color = vec4(1.0);
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool usa_tex = false;
uniform float lucido : hint_range(0.0, 1.0) = 0.0;   // riflesso netto "anime" (carrozzerie)
// Nitro-Races (4/12): vernice su una maschera, per le auto con la carrozzeria dipinta nella stessa texture del resto
// (Kraft Berlina, Cruiser '67). Bianco nella maschera = carrozzeria: prende il colore `vernice`, con le ombre della texture.
uniform bool usa_vernice = false;
uniform sampler2D tex_vernice : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec4 vernice : source_color = vec4(1.0);
uniform float vernice_base = 0.6;   // luminosita' media della carrozzeria nella texture

void vertex() {
	pos_modello = VERTEX;
	nor_modello = NORMAL;
	zona_danno = danni_deforma(VERTEX, NORMAL);
}

void fragment() {
	if (danni_cofano_tolto()) discard;
	vec4 c = colore;
	if (usa_tex) {
		vec4 t = texture(tex_albedo, UV);
		vec4 m = textureLod(tex_albedo, UV, 4.0);   // colore medio della zona: toglie la grana fotografica
		c *= mix(t, m, manga_semplifica);
		if (usa_vernice) {
			float k = texture(tex_vernice, UV).r;
			float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
			c.rgb = mix(c.rgb, vernice.rgb * clamp(0.85 + (lum - vernice_base) * 1.5, 0.45, 1.25), k);
		}
	}
	c.rgb = danni_colore(c.rgb);
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 colore_s = mix(vec3(l), c.rgb, manga_saturazione);
	// contrasto sulla sola luminosita' (la tinta resta): i bianchi non virano al giallo
	float l_s = max(dot(colore_s, vec3(0.299, 0.587, 0.114)), 0.001);
	colore_s *= max((l_s - 0.42) * manga_contrasto + 0.42, 0.0) / l_s;
	if (manga_contrasto != 1.0) colore_s /= max(1.0, max(colore_s.r, max(colore_s.g, colore_s.b)));   // spento: come prima
	ALBEDO = clamp(colore_s, 0.0, 1.0);
	// lucido (carrozzerie, metalli) solo col fumetto acceso: da' riflessi del cielo e punti luce netti
	ROUGHNESS = manga_spec > 0.0 ? 1.0 - lucido * 0.75 : 1.0;
	float fr = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = vec3(1.0, 0.97, 0.9) * pow(fr, 4.0) * manga_rim * ALBEDO;
	if (lucido > 0.0) {
		vec3 nw = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		float banda = smoothstep(0.78, 0.80, nw.y) * smoothstep(0.30, 0.55, fr);
		EMISSION += vec3(0.85, 0.93, 1.0) * banda * lucido * 0.7;
	}
}
