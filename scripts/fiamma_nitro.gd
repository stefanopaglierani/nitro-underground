class_name FiammaNitro
extends Node3D
## NITRO: FIAMMA OSSIDRICA DALLO SCARICO (3/12/2026, Stefano: "qualcosa di piu' realistico come una illuminazione o
## una fiamma ossidrica particolare dello scarico e non una nuvola di fumo").
## Per ogni terminale di scarico: un cono interno bianco-azzurro corto e molto luminoso, un cono esterno blu piu' lungo
## e trasparente, tre "diamanti" chiari lungo il getto (come nei getti veri) e una luce blu che tremola sull'asfalto e
## sul paraurti. Tutto additivo (si somma alla scena, niente fumo). Si accende e si spegne in pochi centesimi.
const SHADER := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 colore_base : source_color = vec4(0.85, 0.95, 1.0, 1.0);
uniform vec4 colore_punta : source_color = vec4(0.1, 0.3, 1.0, 1.0);
uniform float forza = 1.0;
uniform float meta_altezza = 0.5;
varying float t;
void vertex() { t = clamp(0.5 + VERTEX.y / (2.0 * meta_altezza), 0.0, 1.0); }
void fragment() {
	float bordo = pow(abs(dot(NORMAL, VIEW)), 0.6);
	ALBEDO = mix(colore_base.rgb, colore_punta.rgb, t) * forza;
	ALPHA = pow(1.0 - t, 1.4) * bordo;
}"""
var accesa := false
var _forza := 0.0
var _getti: Array = []          # [Node3D getto, materiali]

## punti: posizioni dei terminali di scarico (locali all'auto, il retro e' +Z)
func prepara(punti: Array) -> void:
	var sh := Shader.new(); sh.code = SHADER
	for p in punti:
		var g := Node3D.new(); g.position = p; add_child(g)
		var mats := []
		for strato in [[0.6, 0.08, Color(0.95, 1.0, 1.0), Color(0.45, 0.75, 1.0), 2.2], [1.6, 0.15, Color(0.45, 0.7, 1.0), Color(0.05, 0.15, 0.9), 1.0]]:
			var cono := CylinderMesh.new(); cono.top_radius = 0.0; cono.bottom_radius = strato[1]; cono.height = strato[0]
			cono.radial_segments = 12; cono.rings = 4
			var m := ShaderMaterial.new(); m.shader = sh
			m.set_shader_parameter("colore_base", strato[2]); m.set_shader_parameter("colore_punta", strato[3])
			m.set_shader_parameter("meta_altezza", strato[0] / 2.0); m.set_shader_parameter("forza", strato[4])
			var mi := MeshInstance3D.new(); mi.mesh = cono; mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0, strato[0] / 2.0))
			g.add_child(mi); mats.append([m, strato[4]])
		# diamanti del getto
		for k in 3:
			var d := SphereMesh.new(); d.radius = 0.05 - k * 0.01; d.height = 0.16 - k * 0.03; d.radial_segments = 8; d.rings = 4
			var m := ShaderMaterial.new(); m.shader = sh
			m.set_shader_parameter("colore_base", Color(0.9, 0.97, 1.0)); m.set_shader_parameter("colore_punta", Color(0.5, 0.8, 1.0))
			m.set_shader_parameter("meta_altezza", d.height / 2.0); m.set_shader_parameter("forza", 1.6)
			var mi := MeshInstance3D.new(); mi.mesh = d; mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0, 0.18 + k * 0.2))
			g.add_child(mi); mats.append([m, 1.6])
		_getti.append([g, mats])
	# 5/12 (Stefano: "quelle maledette luci colorate sotto e a volte dentro le auto"): niente piu' luce blu del nitro,
	# illuminava l'abitacolo e l'asfalto sotto l'auto. Resta solo la fiamma.
	visible = false

func _process(delta: float) -> void:
	_forza = move_toward(_forza, 1.0 if accesa else 0.0, delta * (12.0 if accesa else 7.0))
	visible = _forza > 0.01
	if not visible:
		return
	for g in _getti:
		var getto: Node3D = g[0]
		# il getto tremola: lunghezza e spessore cambiano a ogni fotogramma
		getto.scale = Vector3(randf_range(0.9, 1.1), randf_range(0.9, 1.1), _forza * randf_range(0.82, 1.18))
		for m in g[1]: (m[0] as ShaderMaterial).set_shader_parameter("forza", m[1] * _forza * randf_range(0.85, 1.1))
