shader_type sky;
// Cielo "manga": sfumatura netta orizzonte -> zenit e nuvole a cumulo disegnate (bordo pulito, parte in ombra
// a fascia). Rumore calcolato nello shader (nessuna texture). Compatibile con OpenGL/Compatibility.
global uniform vec4 manga_cielo_zenit;
global uniform vec4 manga_cielo_orizzonte;
global uniform vec4 manga_nuvole_luce;
global uniform vec4 manga_nuvole_ombra;

float hash(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
	return v;
}

void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, 0.0, 1.0);
	vec3 col = mix(manga_cielo_orizzonte.rgb, manga_cielo_zenit.rgb, smoothstep(0.0, 0.55, pow(h, 0.7)));
	if (d.y < 0.0) col = manga_cielo_orizzonte.rgb * 0.92;
	if (!AT_CUBEMAP_PASS && d.y > 0.0) {
		vec2 uv = d.xz / (d.y + 0.25) * 0.55 + vec2(TIME * 0.003, 0.0);
		float n = fbm(uv);
		float copertura = smoothstep(0.02, 0.18, d.y);
		float nuv = smoothstep(0.55, 0.60, n) * copertura;
		// lato in ombra: rumore spostato verso il sole
		vec3 ls = normalize(LIGHT0_DIRECTION);
		float n2 = fbm(uv + ls.xz * 0.12);
		float lit = smoothstep(-0.02, 0.02, n - n2 + 0.01);
		vec3 cn = mix(manga_nuvole_ombra.rgb, manga_nuvole_luce.rgb, lit);
		col = mix(col, cn, nuv);
		// disco del sole
		float s = dot(d, ls);
		col += vec3(1.0, 0.95, 0.8) * smoothstep(0.9993, 0.9995, s) * 2.0;
		col += vec3(1.0, 0.9, 0.7) * pow(max(s, 0.0), 64.0) * 0.25;
	}
	COLOR = col;
}
