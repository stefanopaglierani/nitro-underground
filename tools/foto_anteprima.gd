extends Node
## Test aid (11/12/2026): the Circuit Preview under the world map (scripts/anteprima_circuito.gd).
## Pictures of the opening animation frame by frame, of a change of circuit, of fast changes, checks that all 14
## circuits get their own banner, and the map + panel at other screen shapes. All wins only in memory.
## Use (WITH a window): Godot.exe --path <project> --resolution 1920x1080 res://tools/foto_anteprima.tscn -- --out=<dir>
const Mappa := preload("res://scripts/mappa_circuiti.gd")
const Anteprima := preload("res://scripts/anteprima_circuito.gd")

var out := "user://"


func _scatta(vp: Viewport, nome: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("%s/%s.png" % [out, nome])
	# saving a picture stops the game ~1 s: let the long frame pass, or the next timer fires at once
	await get_tree().process_frame
	await get_tree().process_frame


func _aspetta(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _scena(vp: Node, dim: Vector2) -> Control:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/ui/circuits_bg.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = dim
	vp.add_child(bg)
	var root := Control.new()
	root.size = dim
	vp.add_child(root)
	var m: Control = Mappa.new()
	m.selezionato = ""
	root.add_child(m)
	return m


func _fotogrammi(m: Control, ap: Control, id: String, nome: String, tempi: Array) -> void:
	m.selezionato = id; m._aggiorna_anteprima()
	while ap._in_corso != id:
		await get_tree().process_frame
	var tw: Tween = ap._tween
	tw.pause()
	var fatto := 0.0
	for t in tempi:
		tw.custom_step(t - fatto)
		fatto = t
		ap._aggiorna()
		await _scatta(get_viewport(), "%s_%03d" % [nome, int(t * 100)])
	tw.play()
	await _aspetta(0.5)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	SaveGame.wins = Array(Main.CAMPAIGN.map(func(c): return c[0]))   # everything open, only in memory
	var vp := get_viewport()
	var m: Control = _scena(self, Vector2(get_viewport().get_visible_rect().size))
	await _aspetta(0.5)
	var ap: Control = m._anteprima
	# 1) opening from a dot and 2) change of circuit, frame by frame: the animation is held and stepped by hand
	# (a picture takes ~1 s to save, so real time can't be used)
	await _fotogrammi(m, ap, "coast", "apertura", [0.04, 0.10, 0.17, 0.26, 0.36, 0.48, 0.60])
	await _fotogrammi(m, ap, "mountain", "cambio", [0.06, 0.11, 0.16, 0.22, 0.32])
	# 3) fast changes: 8 circuits in 0.4 s, it must end on the last one
	var giro := ["desert", "lakes", "tokyo", "greece", "delhi", "dubai", "finland", "riviera"]
	for id in giro:
		m.selezionato = id; m._aggiorna_anteprima()
		await _aspetta(0.05)
	await _aspetta(0.8)
	var ok_veloce: bool = ap._immagine.texture.resource_path == Anteprima.BANNER["riviera"]
	print("[anteprima] cambi veloci: finisce su riviera = %s" % ok_veloce)
	await _scatta(vp, "veloce_fine")
	# 4) every circuit gets its banner
	var errori := 0
	for c in Main.CAMPAIGN:
		m.selezionato = c[0]; m._aggiorna_anteprima()
		await _aspetta(0.6)
		var p: String = ap._immagine.texture.resource_path if ap._immagine.texture else "(niente)"
		var giusto: bool = p == Anteprima.BANNER[c[0]]
		if not giusto: errori += 1
		print("[anteprima] %-10s %-18s %s %s" % [c[0], c[1], p.get_file(), "OK" if giusto else "SBAGLIATO"])
		await _scatta(vp, "circuito_%s" % c[0])
	print("[anteprima] abbinamenti sbagliati: %d" % errori)
	# 5) same circuit again: no restart; nothing chosen: the panel closes
	var prima: Tween = ap._tween
	m._aggiorna_anteprima()
	await _aspetta(0.2)
	print("[anteprima] stesso circuito di nuovo, animazione rifatta = %s" % (ap._tween != prima))
	m.selezionato = ""; m._aggiorna_anteprima()
	await _aspetta(0.6)
	print("[anteprima] nessun circuito: pannello acceso = %s" % ap._acceso)
	await _scatta(vp, "nessuno")
	# 6) other screen shapes
	for dim in [Vector2i(1280, 720), Vector2i(1440, 900), Vector2i(2560, 1080), Vector2i(1024, 768)]:
		var sv := SubViewport.new()
		sv.size = dim
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(sv)
		var m2: Control = _scena(sv, Vector2(dim))
		await _aspetta(0.3)
		m2.selezionato = "greece"; m2._aggiorna_anteprima()
		await _aspetta(1.0)
		sv.get_texture().get_image().save_png("%s/formato_%dx%d.png" % [out, dim.x, dim.y])
		sv.queue_free()
	get_tree().quit()
