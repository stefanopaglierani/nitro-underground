extends RefCounted
## Stili "Manga Tropicale Illustrato" per l'Art Style Test (Tropical Race, 24/11/2026).
## Tre varianti da far scegliere a Stefano (A, B, C). Ogni variante e' solo un insieme di valori: palette, luce,
## ombre, contorni. Gli shader sono gli stessi (arte/shader/). applica() va chiamata PRIMA di aggiungere la scena
## all'albero (Terrain3D legge texture e shader quando entra in scena).

const PRESET := {
	"A": {
		"titolo": "A - Mezzogiorno tropicale (colori pieni, contorni solo su auto e casa)",
		"globali": {
			"manga_soglia": 0.05, "manga_morbidezza": 0.03, "manga_tinta_ombra": Color(0.35, 0.42, 0.80), "manga_forza_ombra": 0.35,
			"manga_mezzatinta": 0.0, "manga_saturazione": 1.35, "manga_semplifica": 0.5, "manga_rim": 0.25,
			"manga_linea": Color(0.10, 0.12, 0.24), "manga_spessore": 0.0016, "manga_bordi": 0.0,
			"manga_tinta_foglie": Color(0.92, 1.08, 0.80), "manga_tinta_terreno": Color(1.0, 1.04, 0.92), "manga_verde": 1.12,
			"manga_acqua_riva": Color(0.48, 0.93, 0.86), "manga_acqua_media": Color(0.08, 0.72, 0.80), "manga_acqua_largo": Color(0.04, 0.30, 0.64),
			"manga_schiuma": Color(0.97, 0.99, 1.0),
			"manga_cielo_zenit": Color(0.10, 0.40, 0.90), "manga_cielo_orizzonte": Color(0.72, 0.91, 1.0),
			"manga_nuvole_luce": Color(1.0, 1.0, 1.0), "manga_nuvole_ombra": Color(0.68, 0.77, 0.93),
		},
		"sole": [Color(1.0, 0.96, 0.86), 1.05], "ambiente": [Color(0.55, 0.63, 0.88), 0.55],
		"saturazione": 1.08, "contrasto": 1.05, "nebbia": [Color(0.72, 0.86, 1.0), 0.00035], "glow": 0.0,
	},
	"B": {
		"titolo": "B - Inchiostro manga (linee scure anche su colline e alberi, tre toni di ombra)",
		"globali": {
			"manga_soglia": 0.10, "manga_morbidezza": 0.012, "manga_tinta_ombra": Color(0.42, 0.33, 0.66), "manga_forza_ombra": 0.28,
			"manga_mezzatinta": 0.7, "manga_saturazione": 1.15, "manga_semplifica": 0.75, "manga_rim": 0.1,
			"manga_linea": Color(0.07, 0.05, 0.08), "manga_spessore": 0.0026, "manga_bordi": 1.0,
			"manga_tinta_foglie": Color(0.90, 1.04, 0.82), "manga_tinta_terreno": Color(1.0, 1.0, 0.95), "manga_verde": 1.05,
			"manga_acqua_riva": Color(0.55, 0.95, 0.88), "manga_acqua_media": Color(0.05, 0.62, 0.74), "manga_acqua_largo": Color(0.03, 0.22, 0.52),
			"manga_schiuma": Color(1.0, 1.0, 1.0),
			"manga_cielo_zenit": Color(0.06, 0.30, 0.78), "manga_cielo_orizzonte": Color(0.65, 0.86, 1.0),
			"manga_nuvole_luce": Color(1.0, 1.0, 1.0), "manga_nuvole_ombra": Color(0.62, 0.68, 0.86),
		},
		"sole": [Color(1.0, 0.97, 0.90), 1.1], "ambiente": [Color(0.50, 0.52, 0.80), 0.5],
		"bordi_shader": "res://arte/shader/bordi_con_nebbia.gdshader",
		"saturazione": 1.0, "contrasto": 1.15, "nebbia": [Color(0.70, 0.84, 1.0), 0.00025], "glow": 0.0,
	},
	"B2": {
		"titolo": "B2 - Inchiostro manga, linee nere a meta' spessore (stile scelto da Stefano 24/11)",
		"globali": {
			"manga_soglia": 0.10, "manga_morbidezza": 0.012, "manga_tinta_ombra": Color(0.42, 0.33, 0.66), "manga_forza_ombra": 0.28,
			"manga_mezzatinta": 0.7, "manga_saturazione": 1.15, "manga_semplifica": 0.75, "manga_rim": 0.1,
			"manga_linea": Color(0.07, 0.05, 0.08), "manga_spessore": 0.0013, "manga_bordi": 1.0,
			"manga_tinta_foglie": Color(0.90, 1.04, 0.82), "manga_tinta_terreno": Color(1.0, 1.0, 0.95), "manga_verde": 1.05,
			"manga_acqua_riva": Color(0.55, 0.95, 0.88), "manga_acqua_media": Color(0.05, 0.62, 0.74), "manga_acqua_largo": Color(0.03, 0.22, 0.52),
			"manga_schiuma": Color(1.0, 1.0, 1.0),
			"manga_cielo_zenit": Color(0.06, 0.30, 0.78), "manga_cielo_orizzonte": Color(0.65, 0.86, 1.0),
			"manga_nuvole_luce": Color(1.0, 1.0, 1.0), "manga_nuvole_ombra": Color(0.62, 0.68, 0.86),
		},
		"sole": [Color(1.0, 0.97, 0.90), 1.1], "ambiente": [Color(0.50, 0.52, 0.80), 0.5],
		"saturazione": 1.0, "contrasto": 1.15, "nebbia": [Color(0.70, 0.84, 1.0), 0.00008], "glow": 0.0, "bordi_sottili": true,
	},
	"C": {
		"titolo": "C - Pastello acquerello (luce calda, ombre morbide, linee leggere)",
		"globali": {
			"manga_soglia": -0.05, "manga_morbidezza": 0.12, "manga_tinta_ombra": Color(0.60, 0.48, 0.80), "manga_forza_ombra": 0.5,
			"manga_mezzatinta": 0.0, "manga_saturazione": 1.12, "manga_semplifica": 0.6, "manga_rim": 0.35,
			"manga_linea": Color(0.32, 0.22, 0.26), "manga_spessore": 0.0011, "manga_bordi": 0.0,
			"manga_tinta_foglie": Color(0.98, 1.06, 0.84), "manga_tinta_terreno": Color(1.05, 1.02, 0.92), "manga_verde": 1.06,
			"manga_acqua_riva": Color(0.62, 0.95, 0.88), "manga_acqua_media": Color(0.25, 0.78, 0.84), "manga_acqua_largo": Color(0.18, 0.45, 0.75),
			"manga_schiuma": Color(1.0, 0.98, 0.95),
			"manga_cielo_zenit": Color(0.38, 0.62, 0.95), "manga_cielo_orizzonte": Color(1.0, 0.92, 0.84),
			"manga_nuvole_luce": Color(1.0, 0.97, 0.93), "manga_nuvole_ombra": Color(0.86, 0.76, 0.86),
		},
		"sole": [Color(1.0, 0.88, 0.72), 1.0], "ambiente": [Color(0.78, 0.70, 0.86), 0.7],
		"saturazione": 1.0, "contrasto": 0.98, "nebbia": [Color(1.0, 0.90, 0.82), 0.0005], "glow": 0.25,
	},
}

const TIPI_GLOBALI := {
	TYPE_FLOAT: RenderingServer.GLOBAL_VAR_TYPE_FLOAT, TYPE_COLOR: RenderingServer.GLOBAL_VAR_TYPE_COLOR,
	TYPE_VECTOR3: RenderingServer.GLOBAL_VAR_TYPE_VEC3,
}

## Registra (o aggiorna) i parametri globali degli shader. Va chiamata prima di caricare i materiali manga.
static var registrati := {}
static func registra(valori: Dictionary):
	# 11/12 (prova fumetto, scripts/stile_fumetto.gd): due valori nuovi, spenti, anche dove il preset non li ha
	valori = valori.duplicate()
	if not valori.has("manga_spec"): valori["manga_spec"] = 0.0
	if not valori.has("manga_contrasto"): valori["manga_contrasto"] = 1.0
	for k in valori:
		if registrati.has(k) or ProjectSettings.has_setting("shader_globals/" + k):
			registrati[k] = true; RenderingServer.global_shader_parameter_set(k, valori[k])
		else:
			registrati[k] = true
			RenderingServer.global_shader_parameter_add(k, TIPI_GLOBALI[typeof(valori[k])], valori[k])

static func registra_predefiniti():
	var v: Dictionary = PRESET["A"].globali.duplicate()
	v["manga_dir_sole"] = Vector3(0.5, 0.7, 0.5)
	registra(v)

func applica(scena: Node3D, nome: String) -> String:
	var p: Dictionary = PRESET[nome]
	var sole: DirectionalLight3D = scena.get_node("Sole")
	sole.light_color = p.sole[0]; sole.light_energy = p.sole[1]
	sole.shadow_bias = 0.08; sole.shadow_normal_bias = 2.5   # niente "denti" d ombra sulle superfici (luce a fasce)
	var g: Dictionary = p.globali.duplicate()
	g["manga_dir_sole"] = sole.global_transform.basis.z.normalized() if sole.is_inside_tree() else sole.transform.basis.z.normalized()
	registra(g)
	# terreno: texture dipinte + shader manga
	var t = scena.get_node("Terrain3D")
	t.assets = load("res://arte/stile/assets_manga.tres")
	t.material.shader_override = load("res://arte/shader/terreno_manga.gdshader")
	t.material.shader_override_enabled = true
	# mare
	scena.get_node("Mare").material_override = load("res://arte/stile/acqua_manga.tres")
	# strade
	var asf = load("res://arte/stile/asfalto_manga.tres")
	for c in scena.get_node("RoadManager").get_children():
		if c.has_method("get_segments"): c.material_resource = asf
	for mi in scena.get_node("RoadManager").find_children("*", "MeshInstance3D", true, false):
		mi.material_override = asf
	# cielo, ambiente, nebbia
	var env: Environment = scena.get_node("Ambiente").environment
	var cielo := ShaderMaterial.new(); cielo.shader = load("res://arte/shader/cielo_manga.gdshader")
	env.sky = Sky.new(); env.sky.sky_material = cielo
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = p.ambiente[0]; env.ambient_light_energy = p.ambiente[1]
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.adjustment_enabled = true; env.adjustment_saturation = p.saturazione; env.adjustment_contrast = p.contrasto
	env.fog_enabled = true; env.fog_light_color = p.nebbia[0]; env.fog_density = p.nebbia[1]; env.fog_sky_affect = 0.0
	env.glow_enabled = p.glow > 0.0; env.glow_intensity = p.glow; env.glow_bloom = 0.05
	# oggetti: auto (lucida, contorno) e casa (contorno piu' spesso)
	if scena.get_node_or_null("Auto"): _oggetto(scena.get_node("Auto"), 1.0, 1.0)
	if scena.get_node_or_null("Casa"): _oggetto(scena.get_node("Casa"), 1.2, 0.0)
	# contorni a tutto schermo (silhouette) - attivi solo se manga_bordi > 0
	var q := MeshInstance3D.new(); q.name = "BordiSchermo"; q.mesh = QuadMesh.new(); q.extra_cull_margin = 16384.0
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var qm := ShaderMaterial.new(); qm.shader = load(p.get("bordi_shader", "res://arte/shader/bordi.gdshader")); q.material_override = qm
	q.visible = p.globali.manga_bordi > 0.0
	qm.set_shader_parameter("solo_lato_vicino", p.get("bordi_sottili", false))
	scena.add_child(q)
	return p.titolo

## Converte i materiali di un oggetto importato in materiali manga (toon) e aggiunge il contorno.
func _oggetto(n: Node, fattore_linea: float, lucido: float):
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = mi.mesh
		for s in mesh.get_surface_count():
			var m: Material = mi.get_surface_override_material(s)
			if m == null: m = mesh.surface_get_material(s)
			if not (m is BaseMaterial3D): continue
			var sm: BaseMaterial3D = m
			if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue   # vetri: restano come sono
			var tm := ShaderMaterial.new(); tm.shader = load("res://arte/shader/toon.gdshader")
			tm.set_shader_parameter("colore", sm.albedo_color)
			if sm.albedo_texture:
				tm.set_shader_parameter("tex_albedo", sm.albedo_texture); tm.set_shader_parameter("usa_tex", true)
			tm.set_shader_parameter("lucido", lucido * (1.0 - sm.roughness * 0.5) if sm.metallic > 0.2 or sm.roughness < 0.5 else 0.0)
			var c := ShaderMaterial.new(); c.shader = load("res://arte/shader/contorno.gdshader")
			c.set_shader_parameter("fattore", fattore_linea)
			tm.next_pass = c
			mi.set_surface_override_material(s, tm)
