shader_type spatial;
// NEON AND SIGN FRAMES (6/12/2026, our own): flat unlit colour, taken from the MultiMesh instance colour.
// The bright colours pulse slightly; the dark ones (sign boards, screen frames) stay still.
render_mode unshaded;

uniform vec3 tinta = vec3(1.0);   // car lights: material colour (the neon MultiMesh uses the instance one)

void fragment() {
	float acceso = max(COLOR.r, max(COLOR.g, COLOR.b));
	float battito = 0.92 + 0.08 * sin(TIME * 2.6 + COLOR.r * 17.0 + COLOR.b * 9.0);
	ALBEDO = COLOR.rgb * tinta * mix(1.0, battito, step(0.5, acceso));
}
