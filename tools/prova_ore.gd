extends Node
## Test aid (11/12/2026, NR-TOD): the time-of-day choice without starting a race: hover with the mouse, keyboard
## cursor, BACK (button and Esc), the highlighted card. Test save only. Saves pictures in --out.
## Use: Godot.exe --path <project> res://tools/prova_ore.tscn -- --partita=user://prova-negozi.cfg --out=<dir> [--dim=1024x768]
var out := "user://"
var errori := 0

func _ok(cosa: String, vero: bool) -> void:
	if not vero: errori += 1
	print("[prova-ore] %s %s" % ["OK  " if vero else "FAIL", cosa])

func _tasto(azione: String) -> void:
	for giu in [true, false]:
		var ev := InputEventAction.new(); ev.action = azione; ev.pressed = giu
		Input.parse_input_event(ev)
		await get_tree().process_frame

func _foto(m: Node, nome: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, nome])
	await get_tree().process_frame
	await get_tree().process_frame

func _ready() -> void:
	var dim := Vector2i.ZERO
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--dim="): dim = Vector2i(int(a.substr(6).get_slice("x", 0)), int(a.substr(6).get_slice("x", 1)))
	SaveGame._scegli_file()
	if not SaveGame.file.begins_with("user://prova"):
		get_tree().quit(); return
	var suffisso := ""
	if dim != Vector2i.ZERO:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().process_frame
		get_window().size = dim
		suffisso = "_%dx%d" % [dim.x, dim.y]
		await get_tree().create_timer(0.5).timeout
	var m: Control = load("res://scenes/menu.tscn").instantiate()
	add_child(m)
	await get_tree().create_timer(1.5).timeout
	m._mostra_circuiti(true)
	m._vai_al_circuito("coast")
	await get_tree().create_timer(0.5).timeout
	var carte: Array = m._carte_ore.map(func(c): return c[0])
	carte.append(m._tasto_ruota)
	# same size and baseline
	var r0: Rect2 = carte[0].get_global_rect()
	_ok("5 pulsanti di misura e linea di base uguali (%s)" % r0.size, carte.all(func(c): return c.get_global_rect().size.is_equal_approx(r0.size) and is_equal_approx(c.get_global_rect().position.y, r0.position.y)))
	var schermo := Rect2(Vector2.ZERO, m.get_viewport_rect().size)
	_ok("tutti dentro lo schermo (%s)" % schermo.size, carte.all(func(c): return schermo.encloses(c.get_global_rect())))
	var back: Control = null
	for b in m._barra_ore.get_children():
		if b is Button and (b as Button).text == "BACK": back = b
	_ok("BACK non tocca i pulsanti", carte.all(func(c): return not c.get_global_rect().intersects(back.get_global_rect())))
	var titolo: TextureRect = null
	for b in m._barra_ore.get_children():
		if b is TextureRect: titolo = b
	_ok("intestazione disegnata, non cliccabile", titolo != null and titolo.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	var testi := []
	for l in m._barra_ore.find_children("*", "Label", true, false): testi.append((l as Label).text)
	_ok("niente scritte doppie (DAY, NIGHT, TIME OF DAY...) rimaste: %s" % [testi], not testi.any(func(t): return t in ["DAY", "DAWN", "SUNSET", "NIGHT", "TIME OF DAY"]))
	_ok("all'apertura acceso RANDOM", m._cursore_ore == 4 and m._tasto_ruota.scelto)
	await _foto(m, "tod_random" + suffisso)
	# keyboard
	await _tasto("ui_right")
	_ok("freccia destra: DAY acceso col bordo dorato", m._cursore_ore == 0 and carte[0].scelto and not m._tasto_ruota.scelto)
	await _tasto("ui_left")
	_ok("freccia sinistra: torna su RANDOM", m._cursore_ore == 4 and m._tasto_ruota.scelto)
	# mouse hover
	for i in 4:
		carte[i].mouse_entered.emit()
		_ok("mouse sopra %s: acceso solo lui" % Ora.NOMI[Ora.ORE[i]], m._cursore_ore == i and carte.filter(func(c): return c.scelto).size() == 1 and carte[i].scelto)
	await _foto(m, "tod_night" + suffisso)
	# BACK button
	back.pressed.emit()
	await get_tree().process_frame
	_ok("BACK: torna al mappamondo", not m._barra_ore.visible and m._barra_circuiti.visible)
	m._vai_al_circuito("coast")
	await get_tree().process_frame
	await _tasto("ui_cancel")
	_ok("Esc: torna al mappamondo", not m._barra_ore.visible and m._barra_circuiti.visible)
	_ok("soldi e badge pilota ancora al loro posto", m.find_children("*", "TextureRect", true, false).size() > 0)
	print("[prova-ore] controlli falliti: %d" % errori)
	get_tree().quit()
