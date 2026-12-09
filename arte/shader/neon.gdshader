shader_type spatial;
// NEON E CORNICI DELLE INSEGNE (6/12/2026, nostro): colore pieno senza luce, preso dal colore dell'istanza del MultiMesh.
// I colori accesi pulsano appena; quelli scuri (tavole delle insegne, cornici degli schermi) restano fermi.
render_mode unshaded;

uniform vec3 tinta = vec3(1.0);   // fanali delle auto: colore del materiale (il MultiMesh dei neon usa quello dell'istanza)

void fragment() {
	float acceso = max(COLOR.r, max(COLOR.g, COLOR.b));
	float battito = 0.92 + 0.08 * sin(TIME * 2.6 + COLOR.r * 17.0 + COLOR.b * 9.0);
	ALBEDO = COLOR.rgb * tinta * mix(1.0, battito, step(0.5, acceso));
}
