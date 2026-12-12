// Nitro-Races (11/12/2026, Stefano): visible car damage. Shared by toon_danni and contorno_danni.
// Each car has its own materials (scripts/danni_visivi.gd) with up to 8 dents in model space:
//   ammacca_pos[i] = centre (xyz) and radius (w); ammacca_dir[i] = direction of the push (xyz) and depth in metres (w).
// The nearby surfaces are pushed inwards with a ripple (crumpled sheet metal).
// The hood (box cofano_min/cofano_max, surfaces facing up) disappears when cofano_via = 1: the piece flies off
// as a separate body.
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

// moves the vertex (model space) and returns how damaged the area is (0..1+)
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
		// creases: the normal twists, the banded light draws the wrinkles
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

// scratches and chipped paint: lines in the driving direction (z), bare metal and grey primer where the hit is strong,
// dark creases in the crumpled sheet metal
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
