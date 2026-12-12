shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Come toon.gdshader ma per foglie e piante con ritaglio (alpha scissor), visibili da entrambi i lati.
#include "res://arte/shader/toon_luce.gdshaderinc"
global uniform float manga_saturazione;
global uniform float manga_semplifica;
global uniform vec4 manga_tinta_foglie;   // spinta di colore della palette sulle chiome
global uniform float manga_contrasto;   // 11/12 fumetto (1 = come prima)

uniform vec4 colore : source_color = vec4(1.0);
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float ritaglio : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 t = texture(tex_albedo, UV);
	vec4 m = textureLod(tex_albedo, UV, 3.0);
	vec4 c = colore * vec4(mix(t.rgb, m.rgb, manga_semplifica), t.a);
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	ALBEDO = clamp(((mix(vec3(l), c.rgb, manga_saturazione) - 0.3) * manga_contrasto + 0.3) * manga_tinta_foglie.rgb, 0.0, 1.0);
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = ritaglio;
	ROUGHNESS = 1.0;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
