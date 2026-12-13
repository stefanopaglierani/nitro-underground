shader_type spatial;
render_mode cull_back, specular_disabled;
// "Manga" asphalt (derived from prova_strade/v3/asfalto.gdshader): Road Generator lines, painted grain
// (texture_dipinte/asphalt_02), dark grey colour from the palette, banded light.
#include "res://arte/shader/toon_luce.gdshaderinc"
global uniform float manga_saturazione;
uniform sampler2D linee : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D asf_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 colore_asfalto : source_color = vec3(0.25, 0.25, 0.27);
uniform float scala = 0.1;
// 6/12/2026 (Stefano: "wear the asphalt a little bit too... erosion from time, from snow"): wear per circuit,
// 0 = new, 1 = very worn. texture_dipinte/asfalto_usura.png (our own, 16 m): R cracks, G patches, B potholes, A zones.
uniform sampler2D usura_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float usura : hint_range(0.0, 1.0) = 0.0;
uniform vec3 tinta_crepe : source_color = vec3(0.05, 0.05, 0.06);   // snow in Finland, sand in the desert
uniform float rattoppi : hint_range(0.0, 1.0) = 1.0;
// 6/12 evening, weather part 2 (scripts/meteo.gd): wet asphalt (darker, glossy, puddles) and snowy
uniform float bagnato : hint_range(0.0, 1.0) = 0.0;
uniform float neve : hint_range(0.0, 1.0) = 0.0;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 l = texture(linee, UV);
	vec3 a = texture(asf_alb, wpos.xz * scala).rgb;
	float mx = max(l.r, max(l.g, l.b));
	float sat = mx - min(l.r, min(l.g, l.b));
	float riga = clamp(max((sat - 0.15) * 5.0, (mx - 0.5) * 5.0), 0.0, 1.0);
	float bordo = clamp(dot(l.rgb, vec3(0.333)) / 0.051, 0.55, 1.0);
	vec3 base = colore_asfalto * (0.8 + 0.4 * dot(a, vec3(0.333))) * bordo;
	if (usura > 0.001) {
		vec4 u = texture(usura_tex, wpos.xz / 22.0);
		vec4 u2 = texture(usura_tex, wpos.zx / 37.0 + 0.31);          // second scale: no obvious repetition
		float zona = u2.a;                                           // more or less worn zones
		float k = clamp((usura * 1.25 - (1.0 - zona)) * 3.0, 0.0, 1.0);
		// patches: resurfaced asphalt, darker and smoother
		float g = smoothstep(0.4, 0.6, u2.g) * step(1.0 - usura * 0.9 * rattoppi, zona);
		base = mix(base, colore_asfalto * 0.72, g);
		// old asphalt: lighter and washed out where it is worn
		base = mix(base, base * 1.18 + 0.02, usura * 0.6 * zona * (1.0 - g));
		// cracks (not inside the patches)
		float c = max(u.r, u2.r * 0.6) * k * (1.0 - g);
		base = mix(base, tinta_crepe, clamp(c * 0.75, 0.0, 0.6));
		// potholes: dark with a slightly lighter edge
		float b = u.b * step(0.45, usura) * k;
		base = mix(base, colore_asfalto * 0.35, smoothstep(0.5, 0.8, b));
		base = mix(base, base * 1.25, smoothstep(0.15, 0.4, b) * (1.0 - smoothstep(0.5, 0.8, b)) * 0.6);
		// faded and broken lines
		riga *= 1.0 - usura * 0.85 * smoothstep(0.3, 0.8, zona + u.r * 0.5);
		riga *= 1.0 - smoothstep(0.5, 0.8, b);
	}
	vec3 rr = l.rgb;
	float lum = dot(rr, vec3(0.299, 0.587, 0.114));
	rr = mix(vec3(lum), rr, manga_saturazione);
	float rough = 1.0;
	if (bagnato > 0.001 || neve > 0.001) {
		float macchie = texture(usura_tex, wpos.zx / 37.0 + 0.31).a;   // stesse zone dell'usura
		float fine = texture(usura_tex, wpos.xz / 9.0).a;
		if (bagnato > 0.001) {
			float pozza = smoothstep(0.62, 0.78, macchie * 0.7 + fine * 0.3) * bagnato;
			base *= mix(1.0, 0.78, bagnato);
			base *= mix(1.0, 0.85, pozza);
			rr *= mix(1.0, 0.8, bagnato);
			rough = mix(1.0, 0.5, bagnato);
			rough = mix(rough, 0.12, pozza);
		}
		if (neve > 0.001) {
			float strato = neve * clamp(0.15 + 0.85 * smoothstep(0.4, 0.7, macchie * 0.6 + fine * 0.4), 0.0, 1.0);
			base = mix(base, vec3(0.86, 0.88, 0.92), strato * 0.85);
			riga *= 1.0 - strato * 0.65;
			rough = mix(rough, 0.6, neve);
		}
	}
	ALBEDO = mix(base, rr, riga);
	ROUGHNESS = rough;
	// wet: grazing reflection of the grey sky (fake, free: the Compatibility renderer has no real reflections)
	if (bagnato > 0.001) {
		float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
		EMISSION = vec3(0.34, 0.36, 0.40) * fres * bagnato * 0.9;
	}
}
