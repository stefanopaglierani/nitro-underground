// Shared "manga" light (Tropical Race, Art Style Test, 24/11/2026). Compatible with OpenGL/Compatibility (verified).
// Sunlight does not fade realistically but changes in BANDS (lit / in shadow) with an adjustable soft
// edge. In the shaded part a coloured tint is added (typical of anime) so the shadows are not grey.
// The values are "global uniforms" (the same for all materials): arte/stile_manga.gd sets them for each variant.
global uniform float manga_soglia;        // from which tilt the surface goes into shadow (-1..1)
global uniform float manga_morbidezza;    // width of the light/shadow edge
global uniform vec4 manga_tinta_ombra;    // colour added in the shaded areas
global uniform float manga_forza_ombra;   // how much colour to add in shadow
global uniform float manga_mezzatinta;    // 0 = two bands; >0 adds an intermediate band
// 11/12 "modern comic" test (scripts/stile_fumetto.gd): crisp highlight on glossy surfaces. 0 = off
// (style B2 as before); matte surfaces (ROUGHNESS 1) never get it.
global uniform float manga_spec;

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float luce = smoothstep(manga_soglia - manga_morbidezza, manga_soglia + manga_morbidezza, ndl);
	if (manga_mezzatinta > 0.0) {
		float alta = smoothstep(0.5 - manga_morbidezza, 0.5 + manga_morbidezza, ndl);
		luce *= mix(1.0 - manga_mezzatinta * 0.4, 1.0, alta);
	}
	if (!LIGHT_IS_DIRECTIONAL) {
		// car lights and street lamps (30/11): only light that fades with distance, no shadow tint
		// (outside their range ATTENUATION is 0 and the tint coloured whole roads and pavements purple)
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