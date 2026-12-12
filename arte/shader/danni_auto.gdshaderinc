// Nitro-Races (11/12/2026, Stefano): danni visibili delle auto. Condiviso da toon_danni e contorno_danni.
// Ogni auto ha i suoi materiali (scripts/danni_visivi.gd) con fino a 8 ammaccature nello spazio del modello:
//   ammacca_pos[i] = centro (xyz) e raggio (w); ammacca_dir[i] = direzione della spinta (xyz) e profondita' in metri (w).
// Le superfici vicine vengono spinte verso l'interno con un'increspatura (lamiera accartocciata).
// Il cofano (scatola cofano_min/cofano_max, superfici rivolte in su) sparisce quando cofano_via = 1: il pezzo vola via
// come corpo a parte.
uniform int n_ammacche = 0;
uniform vec4 ammacca_pos[8];
uniform vec4 ammacca_dir[8];
uniform vec3 cofano_min = vec3(0.0);
uniform vec3 cofano_max = vec3(0.0);
uniform float cofano_via = 0.0;

varying vec3 pos_modello;
varying vec3 nor_modello;
varying float zona_danno;

float danni_rumore(vec3 p) {
	return sin(p.x * 23.0 + sin(p.z * 17.0) * 1.7) * sin(p.z * 19.0 + p.y * 13.0) * 0.5 + 0.5;
}

// sposta il vertice (spazio del modello) e torna quanto la zona e' rovinata (0..1+)
// (i varying li assegna vertex(): danni_prepara)
float danni_deforma(inout vec3 v, inout vec3 n) {
	float zona = 0.0;
	for (int i = 0; i < n_ammacche; i++) {
		vec4 p = ammacca_pos[i];
		vec4 d = ammacca_dir[i];
		float f = 1.0 - smoothstep(0.0, p.w, distance(v, p.xyz));
		if (f <= 0.0) continue;
		float r = danni_rumore(v * 3.0 + float(i));
		v += d.xyz * d.w * f * (0.65 + 0.7 * r);
		// pieghe: la normale si storce, la luce a fasce disegna le grinze
		vec3 g = vec3(cos(v.x * 31.0 + v.y * 7.0), cos(v.y * 29.0 + v.z * 5.0), cos(v.z * 27.0 + v.x * 3.0));
		n = normalize(n + g * f * clamp(d.w * 9.0, 0.0, 1.2));
		zona += f * clamp(d.w * 9.0, 0.15, 1.0);
	}
	return zona;
}

bool danni_cofano_tolto() {
	return cofano_via > 0.5 && nor_modello.y > 0.5
		&& all(greaterThan(pos_modello, cofano_min)) && all(lessThan(pos_modello, cofano_max));
}

// graffi e vernice saltata: righe nella direzione di marcia (z), lamiera scoperta e fondo grigio dove il colpo e' forte,
// pieghe scure nella lamiera accartocciata
vec3 danni_colore(vec3 c) {
	if (zona_danno <= 0.01) return c;
	float k = clamp(zona_danno, 0.0, 1.0);
	vec3 p = pos_modello;
	vec3 lamiera = vec3(0.70, 0.71, 0.74);
	vec3 fondo = vec3(0.42, 0.42, 0.40);
	vec3 sporco = vec3(0.10, 0.09, 0.08);
	float n1 = danni_rumore(p * 4.0);
	float graffi = smoothstep(0.9, 0.97, sin(p.y * (70.0 + 40.0 * n1) + p.x * 20.0 + sin(p.z * 5.0) * 4.0) * 0.5 + 0.5) * smoothstep(0.45, 0.6, n1);
	c = mix(c, lamiera, graffi * min(1.0, k * 1.8));
	float scrostato = smoothstep(0.52, 0.62, n1 * k + k * 0.35);
	c = mix(c, mix(fondo, lamiera, danni_rumore(p * 11.0)), scrostato * 0.9);
	float bordo = smoothstep(0.42, 0.5, n1 * k + k * 0.35) - scrostato;
	c = mix(c, sporco, clamp(bordo, 0.0, 1.0) * 0.8);
	float piega = smoothstep(0.62, 0.7, danni_rumore(p * 6.5 + vec3(3.1))) * smoothstep(0.75, 0.62, danni_rumore(p * 6.5 + vec3(3.1)));
	c *= 1.0 - piega * k * 0.45;
	return c;
}
