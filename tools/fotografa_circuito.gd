extends Node
## MINIMAPPA FOTOGRAFATA DEI CIRCUITI (4/12/2026, Stefano: "la minimappa fotografata"). Costruisce un circuito come in gara
## (Main.make_level + i suoi passi, luce e stile B2), mette una telecamera ortogonale che guarda giu' e scatta N x N
## riquadri che coprono il tracciato (piu' un margine), cuciti in assets/minimappe/<circuito>.png (2048 px) e
## assets/minimappe/<circuito>.json (centro e lato in metri, letti da main.gd per la minimappa esagonale).
## Le distanze di vista vengono spente (in una foto dall'alto non devono sparire alberi e case lontani).
## Uso (CON finestra): Godot.exe --path <progetto> --resolution 512x512 res://tools/fotografa_circuito.tscn -- --level=coast
const N := 16
const PX := 128
var livello := "coast"

func _spegni_distanze(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).visibility_range_end = 0.0; (n as GeometryInstance3D).visibility_range_begin = 0.0
	for c in n.get_children(): _spegni_distanze(c)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	StileB2.install(get_tree())
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	city.setup_environment(self)
	var dir_sole := Vector3(0.5, 0.7, 0.5)
	for n in find_children("*", "DirectionalLight3D", true, false):
		dir_sole = (n as DirectionalLight3D).global_transform.basis.z.normalized()
		(n as DirectionalLight3D).shadow_enabled = false   # niente ombre lunghe nella foto dall'alto
		break
	StileB2.install(get_tree(), dir_sole)
	# niente nebbia ne' foschia: da 800 m d'altezza coprirebbero tutto
	for we in find_children("*", "WorldEnvironment", true, false):
		var env: Environment = (we as WorldEnvironment).environment
		if env: env.fog_enabled = false; env.volumetric_fog_enabled = false; env.glow_enabled = false
	await get_tree().process_frame
	_spegni_distanze(self)
	var lo := Vector2(INF, INF); var hi := Vector2(-INF, -INF)
	for p in city.race_path(): lo = lo.min(Vector2(p.x, p.z)); hi = hi.max(Vector2(p.x, p.z))
	var centro := (lo + hi) / 2.0; var lato := maxf(hi.x - lo.x, hi.y - lo.y) + 1200.0
	# 8/12 (Road 66 con la partenza nuova): il riquadro non esce dal terreno, se no la foto ha fasce nere ai bordi
	if city is Mountain and (city as Mountain)._gw > 1:
		var mo := city as Mountain
		var largo := (mo._gw - 1) * mo.cella
		if lato > largo:
			lato = largo
			centro = mo._min + Vector2.ONE * largo / 2.0
		# 10/12 (Scandinavian Road): nemmeno spostato da una parte (fascia nera su un lato)
		centro = centro.clamp(mo._min + Vector2.ONE * lato / 2.0, mo._min + Vector2.ONE * (largo - lato / 2.0))
	# 4/12 (Stefano: "le immagini della minimappa si sovrappongono"): la foto si fa in un riquadro QUADRATO tutto suo.
	# Prima si fotografava la finestra: se Windows la apriva non quadrata, ogni riquadro copriva piu' terreno in
	# larghezza di quanto dovesse e i pezzi si ripetevano uno sopra l'altro.
	var vp := SubViewport.new(); vp.size = Vector2i(PX * 2, PX * 2); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.world_3d = get_viewport().world_3d; add_child(vp)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = lato / N
	cam.near = 1.0; cam.far = 6000.0; vp.add_child(cam); cam.current = true
	var mappa := Image.create(N * PX, N * PX, false, Image.FORMAT_RGB8)
	for j in N:
		for i in N:
			var cx: float = centro.x - lato / 2.0 + (i + 0.5) * lato / N
			var cz: float = centro.y - lato / 2.0 + (j + 0.5) * lato / N
			cam.global_transform = Transform3D(Basis.looking_at(Vector3.DOWN, Vector3(0, 0, -1)), Vector3(cx, 800.0, cz))
			for f in 3: await get_tree().process_frame
			var img := vp.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8); img.resize(PX, PX, Image.INTERPOLATE_LANCZOS)
			mappa.blit_rect(img, Rect2i(0, 0, PX, PX), Vector2i(i * PX, j * PX))
	# luce regolata sulla luminosita' media della foto (prima +70% fisso: il deserto veniva giallo bruciato)
	var somma := 0.0; var conta := 0
	for y in range(0, N * PX, 16):
		for x in range(0, N * PX, 16):
			var c := mappa.get_pixel(x, y)
			if c.r + c.g + c.b > 0.02: somma += c.get_luminance(); conta += 1
	var media := somma / maxi(conta, 1)
	mappa.adjust_bcs(clampf(0.5 / maxf(media, 0.05), 0.9, 1.7), 1.08, 1.1)
	print("[MINIMAPPA] luminosita' media %.2f" % media)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/minimappe"))
	mappa.save_png("res://assets/minimappe/%s.png" % livello)
	var fa := FileAccess.open("res://assets/minimappe/%s.json" % livello, FileAccess.WRITE)
	# 8/12: anche il tracciato (un punto ogni tanto, dal via nel senso di gara), per le mappe da segnare di Stefano
	var rp: Array[Vector3] = city.race_path(); var punti := []
	var salto := maxi(1, rp.size() / 600)
	for i in range(0, rp.size(), salto): punti.append([snappedf(rp[i].x, 0.1), snappedf(rp[i].z, 0.1)])
	fa.store_string(JSON.stringify({"centro": [centro.x, centro.y], "lato": lato, "punti": punti})); fa.close()
	print("[MINIMAPPA] %s: %d px, lato %.0f m" % [livello, N * PX, lato])
	get_tree().quit()
