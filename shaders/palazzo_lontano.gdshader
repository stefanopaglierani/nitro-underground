shader_type spatial;
render_mode cull_back;
// Tropical Race (4/12/2026): palazzo "finto" della Citta' notte per le file lontane dalla strada. Una scatola con le
// finestre disegnate dallo shader (piano per piano, accese a caso, calde o fredde): 12 triangoli invece di 10-40 mila.
uniform vec3 muro : source_color = vec3(0.16, 0.17, 0.27);
uniform float accese = 0.45;
varying vec3 wpos;
varying vec3 wnorm;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float parete = 1.0 - step(0.5, abs(wnorm.y));
	float lungo = abs(wnorm.x) > 0.5 ? wpos.z : wpos.x;
	vec2 g = vec2(lungo / 3.0, wpos.y / 3.4);
	vec2 f = fract(g);
	float vetro = step(0.22, f.x) * step(f.x, 0.78) * step(0.3, f.y) * step(f.y, 0.8) * step(2.0, wpos.y);
	vec2 cella = floor(g) + floor(wpos.xz / 40.0) * 13.0;
	float on = step(1.0 - accese, hash(cella));
	vec3 caldo = mix(vec3(1.0, 0.74, 0.4), vec3(0.6, 0.85, 1.0), step(0.7, hash(cella + 3.7)));
	vec3 tetto = muro * 0.7;
	ALBEDO = mix(tetto, muro * (1.0 - vetro * 0.5), parete);
	EMISSION = caldo * vetro * on * parete * 1.6;
	ROUGHNESS = 0.9;
}
