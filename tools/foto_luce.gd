extends Node
## PHOTOS FOR THE LIGHT CALIBRATION (5/12/2026, Stefano: "the brightness is really too much"). Builds a circuit as
## in the race (circuit light and style B2, WITHOUT Luce.tara: the "1,1,1" variant is the old light), puts a car on the road and photographs it from behind, at the height
## of the race camera, at 3 points of the lap. For every variant --varianti=sun,sky,exposure;... (factors as
## in --luce, "1,1,1" = as before) it retakes the 3 photos: same point, same sunlight, only the calibration changes.
## Use (WITH a window): Godot.exe --path <project> --resolution 1280x720 res://tools/foto_luce.tscn -- --level=delhi
##        --out=C:/.../folder [--varianti=1,1,1;0.8,0.45,1] [--punti=0.05,0.4,0.7] [--meteo=pioggia]
var livello := "delhi"

func _ready() -> void:
	var out := "user://"
	var varianti := ["1,1,1"]
	var punti := [0.04, 0.4, 0.7]
	var menu := []
	var libera := []   # 8/12: --libera=x,high,z,tx,thigh,tz;... camera wherever you want (high = metres above the terrain)
	var alza := 2.5   # --alza=m: height of the camera above the road for --monumento
	var fov_mon := 50.0   # --fov= for --monumento (narrower = bigger monument from afar)
	var vicino := 0.0   # --vicino=m with --monumento: camera m metres from the monument, points = angles (fractions of a turn)
	var monumento := false   # 6/12: photo from the ground towards the circuit's monument (menu cards)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--varianti="): varianti = Array(a.substr(11).split(";"))
		elif a.begins_with("--punti="): punti = Array(a.substr(8).split(",")).map(func(x): return float(x))
		elif a == "--monumento": monumento = true
		elif a.begins_with("--alza="): alza = float(a.substr(7))
		elif a.begins_with("--fov="): fov_mon = float(a.substr(6))
		elif a.begins_with("--vicino="): vicino = float(a.substr(9))
		elif a.begins_with("--menu="): menu = Array(a.substr(7).split(",")).map(func(x): return float(x))
		elif a.begins_with("--libera="): libera = Array(a.substr(9).split(";"))
	StileB2.install(get_tree())
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	city.setup_environment(self)
	ComicStyle.setup_environment(self, city.night)
	var dir_sole := Vector3(0.5, 0.7, 0.5)
	for n in find_children("*", "DirectionalLight3D", true, false):
		dir_sole = (n as DirectionalLight3D).global_transform.basis.z.normalized(); break
	StileB2.install(get_tree(), dir_sole)
	# 5/12: with --meteo=sereno|pioggia|neve the photo is as in the race: calibrated light (Luce) and the weather's sky/light
	if Array(OS.get_cmdline_user_args()).any(func(x): return String(x).begins_with("--meteo=")):
		Luce.tara(self, city.night); Ora.leggi_argomenti(); Meteo.applica(self, livello, city.night or Ora.e_notte())
		Ora.applica(self, city.night)   # 6/12 notte: --ora=day|dawn|sunset|night
		for n in find_children("*", "DirectionalLight3D", true, false):
			StileB2.install(get_tree(), (n as DirectionalLight3D).global_transform.basis.z.normalized()); break
	# the circuit's original values, to redo every variant from scratch
	var env: Environment = null; var sole: DirectionalLight3D = null
	for c in get_children():
		if c is WorldEnvironment: env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D: sole = c
	var orig := [sole.light_energy, env.ambient_light_energy, env.tonemap_exposure]
	var path: Array[Vector3] = city.race_path()
	var auto := CarModel.build(Color(0.85, 0.12, 0.1), "phoenix_455")
	add_child(auto)
	var cam := Camera3D.new(); cam.far = city.view_distance; cam.fov = 70.0; add_child(cam); cam.current = true
	if Meteo.tempo != Meteo.SERENO: Meteo._cade(self, Meteo.tempo)   # 6/12: falling rain and snow in the photos too
	Perf.apply(self, cam, city)   # as in the race (orthogonal sun shadows on the PC)
	# 6/12: --menu=t1,t2 = photo from the circuit's menu camera (menu_camera(t)), for the monuments seen from above
	if not libera.is_empty():
		auto.visible = false
		for li in libera.size():
			var n: PackedStringArray = String(libera[li]).split(",")
			cam.global_position = Vector3(float(n[0]), city.ground_height(float(n[0]), float(n[2])) + float(n[1]), float(n[2]))
			cam.look_at(Vector3(float(n[3]), city.ground_height(float(n[3]), float(n[5])) + float(n[4]), float(n[5])), Vector3.UP)
			for f in 20: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/libera_%s_%d.png" % [out, livello, li])
		get_tree().quit()
		return
	if not menu.is_empty():
		for mi in menu.size():
			var mc: Array = city.menu_camera(float(menu[mi]))
			cam.global_position = mc[0]; cam.look_at(mc[1], Vector3.UP)
			for f in 20: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/menu_%s_%d.png" % [out, livello, mi])
		get_tree().quit()
		return
	# 6/12: --monumento = at every point of the lap the car on the road and the camera looking towards the monument
	# (Greece, Tokyo: _centro_acropoli), for the photos of the menu cards
	if monumento and (city.has_method("_centro_acropoli") or city.has_method("_centro_opera") or city.has_method("_centro_torre")):
		var c2: Vector2
		if city.has_method("_centro_acropoli"): c2 = city._centro_acropoli()
		elif city.has_method("_centro_opera"): c2 = city._centro_opera()
		else: c2 = city._centro_torre()   # Dubai: the 300 m tower
		var mira := 45.0 if city.has_method("_centro_torre") else 14.0
		var gh: float = city.ground_height(c2.x, c2.y)
		for pi in punti.size():
			if vicino > 0.0:
				auto.visible = false
				var ang := float(punti[pi]) * TAU
				cam.fov = fov_mon
				cam.global_position = Vector3(c2.x + cos(ang) * vicino, gh + alza, c2.y + sin(ang) * vicino)
				cam.look_at(Vector3(c2.x, gh + mira * 0.5, c2.y), Vector3.UP)
				for f in 20: await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/mon_%s_%d.png" % [out, livello, pi])
				continue
			var k := int(float(punti[pi]) * path.size()) % path.size()
			var p := path[k]; var q := path[(k + 6) % path.size()]
			var avanti := Vector3(q.x - p.x, 0, q.z - p.z).normalized()
			var verso := Vector3(c2.x - p.x, 0, c2.y - p.z).normalized()
			auto.global_position = p + Vector3(0, 0.05, 0)
			auto.look_at(auto.global_position + avanti, Vector3.UP)
			cam.global_position = p - verso * 12.0 + Vector3(0, alza, 0); cam.fov = fov_mon
			cam.look_at(Vector3(c2.x, p.y + (float(city.ACROPOLI_H) * 0.8 if "ACROPOLI_H" in city else mira), c2.y), Vector3.UP)
			for f in 20: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/mon_%s_%d.png" % [out, livello, pi])
		get_tree().quit()
		return
	for vi in varianti.size():
		var v: PackedStringArray = String(varianti[vi]).split(",")
		sole.light_energy = orig[0] * float(v[0]); env.ambient_light_energy = orig[1] * float(v[1]); env.tonemap_exposure = orig[2] * float(v[2])
		for pi in punti.size():
			var k := int(float(punti[pi]) * path.size()) % path.size()
			var p := path[k]; var q := path[(k + 6) % path.size()]
			var avanti := Vector3(q.x - p.x, 0, q.z - p.z).normalized()
			auto.global_position = p + Vector3(0, 0.05, 0)
			auto.look_at(auto.global_position + avanti, Vector3.UP)
			cam.global_position = p - avanti * 7.5 + Vector3(0, 2.6, 0)
			cam.look_at(p + avanti * 12.0 + Vector3(0, 1.0, 0), Vector3.UP)
			for f in 20: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/luce_%s_v%d_p%d.png" % [out, livello, vi, pi])
	get_tree().quit()
