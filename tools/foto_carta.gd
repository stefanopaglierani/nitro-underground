extends Node
## FOTO PER LE CARTE DEL MENU (4/12/2026, Stefano: "immagini rappresentative, non la minimappa... visuali ad altezza
## uomo, in mezzo agli alberi"). Costruisce il circuito come in gara (luce e stile B2) e scatta alcune foto da terra,
## a 1,7 m d'altezza, dal bordo della strada, guardando la strada che va avanti. Le foto finiscono in --out
## (<circuito>_<n>.png); la piu' bella si copia a mano in assets/carte_circuiti/<circuito>.png.
## Uso (CON finestra): Godot.exe --path <progetto> --resolution 800x800 res://tools/foto_carta.tscn -- --level=coast --out=C:/...
const FRAZIONI := [0.04, 0.17, 0.3, 0.43, 0.56, 0.69, 0.82, 0.93]

func _ready() -> void:
	var livello := "coast"; var out := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
		elif a.begins_with("--out="): out = a.substr(6)
	StileB2.install(get_tree())
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	var m := city as Mountain
	var cam := Camera3D.new(); cam.far = city.view_distance; cam.fov = 62.0; add_child(cam); cam.current = true
	# cielo, luce e stile come in gara (Main._ready)
	city.setup_environment(self)
	ComicStyle.setup_environment(self, city.night)
	ComicStyle.add_stylize_pass(cam)
	Perf.apply(self, cam, city)
	ComicStyle.install(get_tree())
	for n in find_children("*", "DirectionalLight3D", true, false):
		StileB2.install(get_tree(), (n as DirectionalLight3D).global_transform.basis.z.normalized())
		break
	# due auto da corsa sulla strada davanti, per dare vita alla foto
	var corpi := Car.rival_bodies()
	var auto: Array[Node3D] = []
	for i in 2:
		var a := CarModel.build([Color(0.95, 0.1, 0.1), Color(0.1, 0.45, 1.0)][i], corpi[(i * 3) % corpi.size()])
		add_child(a); auto.append(a)
	var n := m.pts.size()
	for i in FRAZIONI.size():
		var k := (m.start_i + int(FRAZIONI[i] * n)) % n
		# in piedi sul bordo dell'asfalto, a 1,7 m; davanti due auto, si guarda la strada 70 m piu' avanti
		var lato := 1.0 if i % 2 == 0 else -1.0
		var p: Vector3 = m.pts[k] + m._right(k) * lato * 5.0 + Vector3(0, 1.7, 0)
		for j in 2:
			var kk := (k + 9 + j * 6) % n
			var at: Vector3 = m.pts[kk] + m._right(kk) * (1.8 if j == 0 else -1.6)
			auto[j].global_transform = Transform3D(Basis.looking_at(m.tangents[kk], Vector3.UP), at + Vector3(0, 0.05, 0))
		var avanti: Vector3 = m.pts[(k + 35) % n] + Vector3(0, 1.0, 0)
		cam.global_position = p; cam.look_at(avanti, Vector3.UP)
		for f in 25: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [out, livello, i])
	get_tree().quit()
