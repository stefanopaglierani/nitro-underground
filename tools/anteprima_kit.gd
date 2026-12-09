extends Node3D
## ANTEPRIMA DI UN KIT AMBIENTALE (Nitro-Races, 4/12/2026): mette in fila le case, le piante e gli oggetti di un kit
## su un terreno piatto, con lo stile B2, scatta una foto ed esce. Per farsi approvare il kit prima di montarlo nel circuito.
## Uso: Godot.exe --path <progetto> --resolution 1600x900 res://tools/anteprima_kit.tscn -- --kit=finland --vista=0 --foto=<file.png>
const KIT := {
	"finland": {
		"case": ["casa_finlandese_001", "casa_finlandese_007", "sauna_001", "casa_finlandese_002", "capanno_001",
			"casa_finlandese_003", "sauna_002", "casa_finlandese_008", "capanno_002", "casa_finlandese_004"],
		"piante": ["abete_neve", "betulla_neve"], "oggetti": ["catasta"],
		"suolo": Color(0.9, 0.93, 0.98), "cielo": Color(0.72, 0.8, 0.9), "sole": Vector3(-24, -40, 0),
	},
	# 4/12 sera: kit Alpine Circuit e Italian Lakes ("piante" con ripetizioni = piu' frequenti; "bordo" lungo la strada)
	"alpine": {
		"case": ["chalet_001", "fienile_001", "chalet_004", "chiesetta_001", "campanile_001", "chalet_002", "fienile_002",
			"chalet_005", "chalet_003", "fienile_003", "chalet_006"],
		"piante": ["abete_alpino", "abete_alpino", "larice"], "oggetti": ["fontana", "catasta"], "bordo": ["staccionata"], "prato": "fiori",
		"suolo": Color(0.46, 0.62, 0.34), "cielo": Color(0.6, 0.76, 0.94), "sole": Vector3(-34, -40, 0),
	},
	"lakes": {
		"case": ["villa_lago_001", "casa_lago_001", "villa_lago_002", "campanile_lago_001", "casa_lago_003", "villa_lago_003",
			"casa_lago_002", "villa_lago_004", "casa_lago_005", "villa_lago_005", "casa_lago_006", "villa_lago_006"],
		"piante": ["cipresso", "cipresso", "ulivo", "oleandro"], "oggetti": ["limone_vaso", "barca"], "bordo": ["lampione"], "prato": "",
		"suolo": Color(0.5, 0.6, 0.36), "cielo": Color(0.64, 0.78, 0.94), "sole": Vector3(-34, -50, 0),
	},
	# 6/12: kit Autobahn Black Forest (case a graticcio, fattorie, area di servizio; abeti neri e faggi; cartelli,
	# paletti e barriere antirumore lungo la strada)
	"blackforest": {
		"case": ["casa_graticcio_001", "fattoria_foresta_nera_001", "casa_graticcio_002", "area_servizio_001",
			"casa_graticcio_003", "fattoria_foresta_nera_002", "area_servizio_002", "fattoria_foresta_nera_003"],
		"piante": ["abete_nero", "abete_nero", "abete_nero", "faggio"], "oggetti": ["cartello_autobahn"],
		"bordo": ["barriera_antirumore", "paletto"], "prato": "",
		"suolo": Color(0.4, 0.54, 0.3), "cielo": Color(0.62, 0.74, 0.88), "sole": Vector3(-30, -40, 0),
	},
	# 6/12: kit Costa Azzurra e Provenza (ville della Riviera, case di villaggio, mas di pietra; pini a ombrello,
	# cipressi, ulivi, filari di lavanda, muretti a secco)
	"riviera": {
		"case": ["villa_riviera_001", "mas_provenzale_001", "casa_villaggio_provenza_001", "villa_riviera_002",
			"casa_villaggio_provenza_002", "mas_provenzale_002", "villa_riviera_003", "casa_villaggio_provenza_003", "mas_provenzale_003"],
		"piante": ["pino_domestico", "pino_domestico", "cipresso", "ulivo"], "oggetti": ["oleandro", "limone_vaso"],
		"bordo": ["muretto"], "prato": "lavanda",
		"suolo": Color(0.62, 0.6, 0.4), "cielo": Color(0.56, 0.74, 0.96), "sole": Vector3(-40, -40, 0),
	},
	# 6/12: kit Isle of Man / Irlanda (cottage imbiancati, case di pietra grigia, pub; frassini, ginestrone, siepi,
	# muretti a secco grigi, pecore, balle di fieno a bordo strada)
	"isleofman": {
		"case": ["cottage_irlandese_001", "casa_pietra_manx_001", "pub_irlandese_001", "cottage_irlandese_002",
			"casa_pietra_manx_002", "pub_irlandese_002", "cottage_irlandese_003", "casa_pietra_manx_003"],
		"piante": ["frassino", "frassino", "ginestrone", "siepe"], "oggetti": ["pecora", "balla_fieno"],
		"bordo": ["muretto_grigio", "siepe"], "prato": "",
		"suolo": Color(0.36, 0.56, 0.28), "cielo": Color(0.66, 0.74, 0.84), "sole": Vector3(-30, -40, 0),
	},
	# 6/12: kit Grecia (case imbiancate, case neoclassiche di Atene, taverne; ulivi, cipressi, pini; rovine; il Partenone)
	"greece": {
		"case": ["casa_cicladica_001", "casa_neoclassica_001", "taverna_greca_001", "casa_cicladica_002",
			"casa_neoclassica_002", "taverna_greca_002", "casa_cicladica_003", "casa_neoclassica_003"],
		"piante": ["ulivo", "ulivo", "cipresso", "pino_domestico"], "oggetti": ["colonna_rovina", "oleandro"],
		"bordo": ["muretto"], "prato": "", "monumento": "partenone",
		"suolo": Color(0.74, 0.68, 0.46), "cielo": Color(0.5, 0.72, 0.98), "sole": Vector3(-45, -40, 0),
	},
	# 6/12: kit Tokyo / Giappone antico (machiya, case tradizionali, palazzine con insegna; ciliegi, torii, lanterne; pagoda)
	"tokyo": {
		"case": ["machiya_001", "negozio_tokyo_001", "casa_giapponese_001", "machiya_002",
			"negozio_tokyo_002", "casa_giapponese_002", "machiya_003", "casa_giapponese_003"],
		"piante": ["ciliegio", "ciliegio", "pino_domestico", "cipresso"], "oggetti": ["torii", "lanterna_pietra"],
		"bordo": ["lanterna_pietra"], "prato": "", "monumento": "pagoda",
		"suolo": Color(0.42, 0.56, 0.32), "cielo": Color(0.62, 0.74, 0.92), "sole": Vector3(-40, -40, 0),
	},
}
var foto := ""
var vista := 0
var f := 0

func _ready() -> void:
	var kit_id := "finland"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kit="): kit_id = a.substr(6)
		elif a.begins_with("--vista="): vista = int(a.substr(8))
		elif a.begins_with("--foto="): foto = a.substr(7)
	var k: Dictionary = KIT[kit_id]
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = k["cielo"]
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.82, 0.87, 0.97); e.ambient_light_energy = 0.7
	e.fog_enabled = true; e.fog_light_color = Color(0.78, 0.84, 0.94); e.fog_density = 0.004
	env.environment = e; add_child(env)
	var sole := DirectionalLight3D.new(); sole.rotation_degrees = k["sole"]; sole.light_color = Color(1.0, 0.92, 0.82); sole.shadow_enabled = true; add_child(sole)
	var suolo := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(300, 300); suolo.mesh = pm
	var sm := StandardMaterial3D.new(); sm.albedo_color = k["suolo"]; sm.roughness = 1.0; suolo.material_override = sm; add_child(suolo)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	# case in due file ai lati di una "strada", rivolte verso il centro
	var case: Array = k["case"]
	for i in case.size():
		var lato := -1.0 if i % 2 == 0 else 1.0
		var n := (load("res://assets/edifici_nostri/%s.glb" % case[i]) as PackedScene).instantiate() as Node3D
		var radice := Node3D.new(); radice.add_child(n); add_child(radice)
		radice.position = Vector3(lato * 13.0, 0, -i * 7.5)
		radice.rotation.y = PI / 2 * -lato
		# un oggetto del kit accanto a ogni seconda casa
		if i % 2 == 1:
			var c := (load("res://arte/piante_nostre/%s.tscn" % k["oggetti"][(i / 2) % k["oggetti"].size()]) as PackedScene).instantiate() as Node3D
			c.position = radice.position + Vector3(-lato * 4.0, 0, 3.6); c.rotation.y = PI / 2 * (-lato if k["oggetti"][0] == "cartello_autobahn" else 1.0); add_child(c)
	# bosco dietro le case e qualche albero fra una casa e l'altra
	var piante: Array = k["piante"]
	for j in 160:
		var p := Vector3(rng.randf_range(-70, 70), 0, rng.randf_range(-110, 20))
		if absf(p.x) < 20.0 and j > 30: continue
		if absf(p.x) < 8.0: continue
		var sp: String = piante[rng.randi() % piante.size()] if piante.size() > 2 else (piante[0] if rng.randf() < 0.72 else piante[1])
		var n := (load("res://arte/piante_nostre/%s.tscn" % sp) as PackedScene).instantiate() as Node3D
		n.position = p; n.rotation.y = rng.randf() * TAU; n.scale = Vector3.ONE * rng.randf_range(0.8, 1.25); add_child(n)
	for b in k.get("bordo", []):
		var barriera: bool = b == "barriera_antirumore"   # 12 m, solo a sinistra e piu' lontana dalla strada
		for z in range(8, -90, -12 if barriera else -8):
			for lato in ([-1.0] if barriera else [-1.0, 1.0]):
				var n := (load("res://arte/piante_nostre/%s.tscn" % b) as PackedScene).instantiate() as Node3D
				n.position = Vector3(lato * (9.0 if barriera else 6.5), 0, z)
				n.rotation.y = PI / 2 if b in ["staccionata", "muretto", "muretto_grigio", "balla_fieno"] or barriera else (PI if lato > 0 else 0.0); add_child(n)
	if k.get("prato", "") != "":
		for j in 120:
			var p := Vector3(rng.randf_range(-40, 40), 0, rng.randf_range(-90, 12))
			if absf(p.x) < 7.5: continue
			var n := (load("res://arte/piante_nostre/%s.tscn" % k["prato"]) as PackedScene).instantiate() as Node3D
			n.position = p; n.rotation.y = rng.randf() * TAU; add_child(n)
	if k.has("monumento"):   # 6/12: un monumento grande in fondo alla strada (vista 3 per guardarlo)
		var m := (load("res://arte/piante_nostre/%s.tscn" % k["monumento"]) as PackedScene).instantiate() as Node3D
		m.position = Vector3(0, 0, -150); m.rotation.y = PI / 2; add_child(m)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 60
	if vista == 0:
		cam.position = Vector3(0, 4.0, 14); cam.look_at(Vector3(0, 3.0, -20))
	elif vista == 1:
		cam.position = Vector3(-4, 2.2, -10); cam.look_at(Vector3(13, 3.0, -16))
	elif vista == 3:
		cam.position = Vector3(-30, 9.0, -105); cam.look_at(Vector3(0, 8.0, -150))
	else:   # da vicino: la catasta e la sauna
		cam.position = Vector3(3.5, 2.4, -2.5); cam.look_at(Vector3(9.0, 0.8, -4.0))
	StileB2.install(get_tree(), Vector3(0.5, 0.45, 0.6))

func _process(_d: float) -> void:
	f += 1
	if f == 40:
		if foto != "": get_viewport().get_texture().get_image().save_png(foto)
		get_tree().quit()
