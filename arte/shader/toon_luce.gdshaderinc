// Luce "manga" condivisa (Tropical Race, Art Style Test, 24/11/2026). Compatibile con OpenGL/Compatibility (verificato).
// La luce del sole non sfuma in modo realistico ma passa a FASCE (illuminato / in ombra) con un bordo morbido
// regolabile. Nella parte in ombra si aggiunge una tinta colorata (tipica degli anime) cosi' le ombre non sono grigie.
// I valori sono "global uniform" (uguali per tutti i materiali): li imposta arte/stile_manga.gd per ogni variante.
global uniform float manga_soglia;        // da che inclinazione la superficie va in ombra (-1..1)
global uniform float manga_morbidezza;    // larghezza del bordo luce/ombra
global uniform vec4 manga_tinta_ombra;    // colore aggiunto nelle zone in ombra
global uniform float manga_forza_ombra;   // quanto colore aggiungere in ombra
global uniform float manga_mezzatinta;    // 0 = due fasce; >0 aggiunge una fascia intermedia
// 11/12 prova "fumetto moderno" (scripts/stile_fumetto.gd): punto luce netto sulle superfici lucide. 0 = spento
// (stile B2 come prima); le superfici opache (ROUGHNESS 1) non lo ricevono mai.
global uniform float manga_spec;

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float luce = smoothstep(manga_soglia - manga_morbidezza, manga_soglia + manga_morbidezza, ndl);
	if (manga_mezzatinta > 0.0) {
		float alta = smoothstep(0.5 - manga_morbidezza, 0.5 + manga_morbidezza, ndl);
		luce *= mix(1.0 - manga_mezzatinta * 0.4, 1.0, alta);
	}
	if (!LIGHT_IS_DIRECTIONAL) {
		// luci delle auto e lampioni (30/11): solo luce che si spegne con la distanza, niente tinta d'ombra
		// (fuori dal loro raggio ATTENUATION e' 0 e la tinta coloriva di viola strade e marciapiedi interi)
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * luce * ATTENUATION;
	} else {
		float ombra_proiettata = smoothstep(0.35, 0.65, ATTENUATION);
		float k = min(luce, ombra_proiettata);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * k;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * manga_tinta_ombra.rgb * manga_forza_ombra * (1.0 - k);
		if (manga_spec > 0.0 && ROUGHNESS < 0.95) {
			float lucido_s = 1.0 - ROUGHNESS;
			float nh = dot(NORMAL, normalize(LIGHT + VIEW));
			float soglia_s = mix(0.995, 0.93, lucido_s);
			SPECULAR_LIGHT += LIGHT_COLOR * smoothstep(soglia_s, soglia_s + 0.004, nh) * lucido_s * manga_spec * k;
		}
	}
}