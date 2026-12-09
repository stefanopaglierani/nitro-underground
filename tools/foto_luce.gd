extends Node
## FOTO PER LA TARATURA DELLE LUCI (5/12/2026, Stefano: "la luminosita' e' davvero troppa"). Costruisce un circuito come
## in gara (luce del circuito e stile B2, SENZA Luce.tara: la variante "1,1,1" e' la luce di prima), mette un'auto sulla strada e la fotografa da dietro, ad altezza
## della telecamera di gara, in 3 punti del giro. Per ogni variante --varianti=sole,cielo,esposizione;... (fattori come
## in --luce, "1,1,1" = come prima) rifa' le 3 foto: stesso punto, stessa luce del sole, solo la taratura cambia.
## Uso (CON finestra): Godot.exe --path <progetto> --resolution 1280x720 res://tools/foto_luce.tscn -- --level=delhi
##        --out=C:/.../cartella [--varianti=1,1,1;0.8,0.45,1] [--punti=0.05,0.4,0.7] [--meteo=pioggia]
var livello := "delhi"

func _ready() -> void:
	var out := "user://"
	var varianti := ["1,1,1"]
	var punti := [0.04, 0.4, 0.7]
	var menu := []
	var libera := []   # 8/12: --libera=x,alto,z,tx,talto,tz;... telecamera dove si vuole (alto = metri sopra il terreno)
	var alza := 2.5   # --alza=m: altezza della telecamera sulla strada per --monumento
	var fov_mon := 50.0   # --fov= per --monumento (piu' stretto = monumento piu' grande da lontano)
	var vicino := 0.0   # --vicino=m con --monumento: telecamera a m metri dal monumento, punti = angoli (frazioni di giro)
	var monumento := false   # 6/12: foto da terra verso il monumento del circuito (carte del menu)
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
	# 5/12: con --meteo=sereno|pioggia|neve la foto e' come in gara: luce tarata (Luce) e cielo/luce del meteo
	if Array(OS.get_cmdline_user_args()).any(func(x): return String(x).begins_with("--meteo=")):
		Luce.tara(self, city.night); Ora.leggi_argomenti(); Meteo.applica(self, livello, city.night or Ora.e_notte())
		Ora.applica(self, city.night)   # 6/12 notte: --ora=day|dawn|sunset|night
		for n in find_children("*", "DirectionalLight3D", true, false):
			StileB2.install(get_tree(), (n as DirectionalLight3D).global_transform.basis.z.normalized()); break
	# valori originali del circuito, per rifare ogni variante da capo
	var env: Environment = null; var sole: DirectionalLight3D = null
	for c in get_children():
		if c is WorldEnvironment: env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D: sole = c
	var orig := [sole.light_energy, env.ambient_light_energy, env.tonemap_exposure]
	var path: Array[Vector3] = city.race_path()
	var auto := CarModel.build(Color(0.85, 0.12, 0.1), "phoenix_455")
	add_child(auto)
	var cam := Camera3D.new(); cam.far = city.view_distance; cam.fov = 70.0; add_child(cam); cam.current = true
	if Meteo.tempo != Meteo.SERENO: Meteo._cade(self, Meteo.tempo)   # 6/12: pioggia e neve che cadono anche nelle foto
	Perf.apply(self, cam, city)   # come in gara (ombre del sole ortogonali sul PC)
	# 6/12: --menu=t1,t2 = foto dalla telecamera del menu del circuito (menu_camera(t)), per i monumenti visti dall'alto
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
	# 6/12: --monumento = in ogni punto del giro l'auto sulla strada e la telecamera che guarda verso il monumento
	# (Grecia, Tokyo: _centro_acropoli), per le foto delle carte del menu
	if monumento and (city.has_method("_centro_acropoli") or city.has_method("_centro_opera") or city.has_method("_centro_torre")):
		var c2: Vector2
		if city.has_method("_centro_acropoli"): c2 = city._centro_acropoli()
		elif city.has_method("_centro_opera"): c2 = city._centro_opera()
		else: c2 = city._centro_torre()   # Dubai: la torre alta 300 m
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
