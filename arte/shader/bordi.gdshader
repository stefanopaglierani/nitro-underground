shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// fog_disabled (24/11): without it the fog tinted the lines blue-grey (the full-screen quad is far from the camera).
// Full-screen outlines from depth (silhouettes of hills, trees, houses) - OpenGL/Compatibility.
// Verified 24/11/2026: in Compatibility the depth texture can ONLY be read from an opaque material: the pixels with no
// edge are thrown away with discard. Used on a quad that covers the screen (arte/stile_manga.gd).
global uniform vec4 manga_linea;
global uniform float manga_bordi;           // 0 = spenti
uniform sampler2D tex_prof : hint_depth_texture, filter_nearest;
uniform float soglia = 0.05;
uniform float dist_fine = 900.0;
uniform bool solo_lato_vicino = false;   // true = line 1 pixel wide instead of 2 (only on the side of the nearer object)

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

float lin(vec2 uv, mat4 ipm) {
	float d = texture(tex_prof, uv).r;
	vec4 p = ipm * vec4(vec3(uv, d) * 2.0 - 1.0, 1.0);
	return -p.z / p.w;
}

void fragment() {
	if (manga_bordi < 0.01) discard;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float c = lin(SCREEN_UV, INV_PROJECTION_MATRIX);
	float ex = lin(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX) + lin(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX) - 2.0 * c;
	float ey = lin(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX) + lin(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX) - 2.0 * c;
	// positive difference = the neighbours are farther away: this pixel is the edge of the object in front
	float e = solo_lato_vicino ? max(ex, 0.0) + max(ey, 0.0) : abs(ex) + abs(ey);
	float k = (1.0 - smoothstep(dist_fine * 0.5, dist_fine, c)) * manga_bordi;
	if (e / max(c, 0.1) < soglia || k < 0.5) discard;
	ALBEDO = manga_linea.rgb;
}
