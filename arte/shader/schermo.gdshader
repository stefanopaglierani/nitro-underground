shader_type spatial;
// SCHERMI GIGANTI DEI PALAZZI (6/12/2026, nostro; Stefano: "schermi che proiettano immagini"): tre immagini che si
// danno il cambio in dissolvenza, con un lento zoom, la griglia dei LED e una riga chiara che scorre.
render_mode unshaded;

uniform sampler2D img_a : source_color, filter_linear_mipmap;
uniform sampler2D img_b : source_color, filter_linear_mipmap;
uniform sampler2D img_c : source_color, filter_linear_mipmap;
uniform float sfasa = 0.0;
uniform float durata = 5.0;   // secondi per immagine

vec3 prendi(int quale, vec2 uv) {
	if (quale == 0) return texture(img_a, uv).rgb;
	if (quale == 1) return texture(img_b, uv).rgb;
	return texture(img_c, uv).rgb;
}

void fragment() {
	float t = TIME / durata + sfasa;
	int ora = int(mod(floor(t), 3.0));
	int poi = int(mod(floor(t) + 1.0, 3.0));
	float f = fract(t);
	vec2 uv = (UV - 0.5) * (1.0 - 0.07 * f) + 0.5;
	vec2 uv2 = (UV - 0.5) * 1.0 + 0.5;
	vec3 col = mix(prendi(ora, uv), prendi(poi, uv2), smoothstep(0.86, 1.0, f));
	vec2 led = fract(UV * vec2(96.0, 54.0));
	float punto = smoothstep(0.0, 0.3, led.x) * smoothstep(0.0, 0.3, led.y);
	col *= mix(0.72, 1.0, punto);
	float riga = smoothstep(0.035, 0.0, abs(fract(UV.y - TIME * 0.12) - 0.5));
	ALBEDO = col * 1.25 + vec3(0.07) * riga;
}
