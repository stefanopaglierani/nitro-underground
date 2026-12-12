shader_type spatial;
render_mode specular_disabled;
// Tropical Race (4/12/2026): terreno in stile B2 "pennellato" (Stefano: "togliere quella patina di realismo e inserire
// tanto di pennellato"): luce a fasce (toon_luce), texture dipinte semplificate (mipmap), colori a macchie larghe
// come pennellate e leggermente posterizzati, saturazione e tinta della palette B2.
#include "res://arte/shader/toon_luce.gdshaderinc"
global uniform float manga_saturazione;
global uniform float manga_semplifica;
global uniform vec4 manga_tinta_terreno;
global uniform float manga_verde;
global uniform float manga_contrasto;   // 11/12 prova fumetto (1 = come prima)
// Mountain terrain: grass on gentle ground, rock on steep slopes (cuttings, cliffs).
// Grass is mapped from above at two scales to hide tiling; rock is triplanar so cliffs do not
// stretch. Textures: see assets/LICENSES.md.

uniform sampler2D grass_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float grass_scale = 0.06;
uniform float rock_scale = 0.05;
uniform vec3 grass_tint = vec3(0.74, 0.88, 0.58);
uniform vec3 rock_tint = vec3(1.0);
// Coast: sand below sand_top (beaches), wet and darker under the sea. Off by default.
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float sand_top = -1000.0;
uniform float sea_level = -1000.0;
uniform vec3 sand_tint = vec3(1.0, 0.95, 0.85);
// High mountains: snow above snow_line (ragged edge), less on steep rock. Off by default.
uniform float snow_line = 100000.0;

varying vec3 world_pos;
varying vec3 world_normal;
varying float road_near;
varying float cemento;
uniform vec3 cemento_tint = vec3(0.36, 0.36, 0.38);

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// COLOR.r is 1 next to the road (gravel verge) and 0 away from it.
	road_near = COLOR.r;
	// COLOR.g: terreno pavimentato (citta'): lastre di cemento al posto del prato (6/12/2026)
	cemento = COLOR.g;
}

vec3 dip(sampler2D tex, vec2 uv) {
	return mix(texture(tex, uv).rgb, textureLod(tex, uv, 4.0).rgb, manga_semplifica);
}

vec3 triplanar(sampler2D tex, vec3 p, vec3 n, float s) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	return dip(tex, p.zy * s) * w.x + dip(tex, p.xz * s) * w.y + dip(tex, p.xy * s) * w.z;
}

void fragment() {
	float slope = 1.0 - world_normal.y;
	float rock_w = smoothstep(0.22, 0.42, slope);
	vec3 grass = mix(dip(grass_albedo, world_pos.xz * grass_scale), dip(grass_albedo, world_pos.xz * grass_scale * 0.17), 0.45) * grass_tint;
	vec3 rock = triplanar(rock_albedo, world_pos, world_normal, rock_scale) * rock_tint;
	vec3 gravel = dip(gravel_albedo, world_pos.xz * 0.15);
	vec3 col = mix(grass, rock, rock_w);
	col = mix(col, gravel, road_near * (1.0 - rock_w));
	if (cemento > 0.0) {
		vec3 cem = cemento_tint * (0.86 + 0.28 * dip(gravel_albedo, world_pos.xz * 0.08).g);
		vec2 lastra = abs(fract(world_pos.xz / 5.0) - 0.5);
		cem *= 1.0 - 0.35 * smoothstep(0.482, 0.495, max(lastra.x, lastra.y));
		col = mix(col, cem, cemento * (1.0 - rock_w));
	}
	float sand_w = (1.0 - smoothstep(sand_top - 1.5, sand_top + 1.5, world_pos.y)) * (1.0 - smoothstep(0.3, 0.5, slope)) * (1.0 - road_near);
	if (sand_w > 0.0) {
		vec3 sand = dip(sand_albedo, world_pos.xz * 0.04) * sand_tint;
		col = mix(col, sand, sand_w);
	}
	// Under the sea: wet, then fading into blue-green with depth.
	float depth = sea_level - world_pos.y;
	col *= mix(1.0, 0.7, smoothstep(-0.6, 0.2, depth));
	col = mix(col, vec3(0.05, 0.32, 0.36), smoothstep(0.0, 8.0, depth) * 0.85);
	float ragged = texture(rock_albedo, world_pos.xz * 0.013).r * 22.0;
	float snow_w = smoothstep(snow_line - 6.0, snow_line + 6.0, world_pos.y + ragged) * (1.0 - smoothstep(0.3, 0.55, slope) * 0.85);
	col = mix(col, vec3(0.8, 0.85, 0.95), snow_w);
	// pennellate: macchie larghe di luce e ombra (da una mipmap molto alta della texture del prato, a grande scala)
	float macchia = textureLod(grass_albedo, world_pos.xz * 0.004, 6.0).g * 2.0 - 0.9;
	col *= 1.0 + 0.18 * clamp(macchia, -1.0, 1.0);
	// colori un po' posterizzati (a fasce morbide) e saturati come nella palette B2
	col = mix(col, floor(col * 9.0 + 0.5) / 9.0, 0.45);
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, manga_saturazione * 0.95);
	col.g *= mix(1.0, manga_verde, 1.0 - rock_w);
	// 11/12 fumetto: contrasto sulla sola luminosita' (1 = come prima)
	float l_c = max(dot(col, vec3(0.299, 0.587, 0.114)), 0.001);
	col *= max((l_c - 0.35) * manga_contrasto + 0.35, 0.0) / l_c;
	if (manga_contrasto != 1.0) col /= max(1.0, max(col.r, max(col.g, col.b)));   // spento: come prima
	ALBEDO = clamp(col * manga_tinta_terreno.rgb, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
