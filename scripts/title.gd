extends Control
## Waiting page, the first thing the game shows (v0.18): Stefano's title picture and one START
## button at the bottom centre, which opens the garage (scenes/menu.tscn). Nothing else is loaded.

const GARAGE_SCENE := "res://scenes/menu.tscn"
const BACKGROUND := "res://assets/ui/start_bg.jpg"

var _start: Button
var _leaving := false
var _t := 0.0
## 10/12/2026 (Stefano): riquadro del nome del giocatore, la prima volta (partita nuova o salvataggio senza nome)
var _nome_box: Control
var _nome_campo: LineEdit
var _nome_avviso: Label


func _ready() -> void:
	preload("res://scripts/stile_b2.gd").install(get_tree())   # Tropical Race: stile B2 (4/12)
	DisplayServer.screen_set_keep_on(true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_viewport().disable_3d = true
	var bg := TextureRect.new()
	bg.texture = load(BACKGROUND)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_start = Button.new()
	_start.text = "START"
	_start.focus_mode = Control.FOCUS_NONE
	_start.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_start.offset_left = -170
	_start.offset_right = 170
	_start.offset_top = -120
	_start.offset_bottom = -32
	_start.pivot_offset = Vector2(170, 44)
	_start.add_theme_font_size_override("font_size", 46)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_start.add_theme_color_override(state, Color.WHITE)
	_start.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.0))
	_start.add_theme_constant_override("outline_size", 10)
	var normal := _box(Color(0.85, 0.15, 0.05, 0.92))
	var on := _box(Color(1, 0.45, 0.1))
	_start.add_theme_stylebox_override("normal", normal)
	_start.add_theme_stylebox_override("hover", normal)
	_start.add_theme_stylebox_override("focus", normal)
	_start.add_theme_stylebox_override("pressed", on)
	_start.pressed.connect(_go)
	add_child(_start)

	# EXIT (v0.28, Stefano 22/11/2026): closes the game. Bottom right, smaller and darker than START.
	var quit := Button.new()
	quit.text = "EXIT"
	quit.focus_mode = Control.FOCUS_NONE
	quit.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	quit.offset_left = -190
	quit.offset_right = -32
	quit.offset_top = -100
	quit.offset_bottom = -32
	quit.add_theme_font_size_override("font_size", 32)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		quit.add_theme_color_override(state, Color.WHITE)
	quit.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02))
	quit.add_theme_constant_override("outline_size", 8)
	var dark := _box(Color(0.08, 0.06, 0.06, 0.85))
	var lit := _box(Color(0.55, 0.08, 0.05, 0.95))
	quit.add_theme_stylebox_override("normal", dark)
	quit.add_theme_stylebox_override("hover", lit)
	quit.add_theme_stylebox_override("focus", dark)
	quit.add_theme_stylebox_override("pressed", lit)
	quit.pressed.connect(func(): get_tree().quit())
	add_child(quit)

	for a in OS.get_cmdline_user_args():
		if a.begins_with("--titleshot="):
			# Test aid: picture of the waiting page.
			await get_tree().create_timer(2.0).timeout
			get_viewport().get_texture().get_image().save_png(a.substr(12))
			get_tree().quit()
		if a.begins_with("--provanome="):
			# 10/12 prova: START, il riquadro del nome, un nome scritto, la foto, poi conferma (usare con --partita=...)
			await get_tree().create_timer(1.5).timeout
			_go()
			await get_tree().create_timer(0.6).timeout
			_nome_campo.text = ""
			_conferma_nome()
			print("[provanome] vuoto: avviso='%s' salvato='%s'" % [_nome_avviso.text, SaveGame.player_name])
			_nome_campo.text = "Sam Taylor"
			await get_tree().create_timer(0.4).timeout
			get_viewport().get_texture().get_image().save_png(a.substr(12))
			var albero := get_tree()
			_conferma_nome()
			print("[provanome] salvato='%s' corto='%s' file=%s" % [SaveGame.player_name, SaveGame.nome_giocatore(false), SaveGame.file])
			await albero.create_timer(1.5).timeout
			print("[provanome] scena dopo START: %s" % albero.current_scene.scene_file_path)
			albero.quit()
		if a == "--skiptitle" or a.begins_with("--menu"):
			# Test aid: straight to the garage.
			_go.call_deferred()


func _box(fill: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = Color(1, 0.85, 0.3)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 10
	return sb


## The button breathes gently so it is clear where to tap.
func _process(delta: float) -> void:
	_t += delta
	_start.scale = Vector2.ONE * (1.0 + 0.04 * sin(_t * 3.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and _nome_box == null:
		_go()


func _go() -> void:
	if _leaving:
		return
	# 10/12 (Stefano): in una partita nuova, prima del garage, il giocatore scrive il suo nome
	SaveGame.load_game()
	if SaveGame.player_name.strip_edges() == "":
		_chiedi_nome()
		return
	_leaving = true
	get_tree().change_scene_to_file(GARAGE_SCENE)


## 10/12/2026 (Stefano: "all'inizio di una nuova partita... un label al centro dello schermo con la richiesta di far
## scrivere il nome al giocatore, ci salveremo quel nome per tutto il resto del gioco"). Da 1 a 16 caratteri.
func _chiedi_nome() -> void:
	if _nome_box != null:
		return
	_start.visible = false
	_nome_box = ColorRect.new()
	_nome_box.color = Color(0, 0, 0, 0.55)
	_nome_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_nome_box)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", _box(Color(0.06, 0.05, 0.08, 0.94)))
	pan.set_anchors_preset(Control.PRESET_CENTER)
	pan.custom_minimum_size = Vector2(640, 0)
	pan.offset_left = -320; pan.offset_right = 320; pan.offset_top = -170; pan.offset_bottom = 170
	_nome_box.add_child(pan)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	var margine := MarginContainer.new()
	for lato in ["left", "right", "top", "bottom"]: margine.add_theme_constant_override("margin_" + lato, 34)
	margine.add_child(col); pan.add_child(margine)
	var titolo := Label.new()
	titolo.text = "ENTER YOUR NAME"
	titolo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titolo.add_theme_font_size_override("font_size", 44)
	titolo.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	titolo.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.0))
	titolo.add_theme_constant_override("outline_size", 10)
	col.add_child(titolo)
	_nome_campo = LineEdit.new()
	_nome_campo.max_length = 16
	_nome_campo.placeholder_text = "Driver name"
	_nome_campo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome_campo.custom_minimum_size = Vector2(0, 74)
	_nome_campo.add_theme_font_size_override("font_size", 38)
	var campo := StyleBoxFlat.new()
	campo.bg_color = Color(0.0, 0.0, 0.0, 0.6); campo.border_color = Color(1, 0.85, 0.3)
	campo.set_border_width_all(3); campo.set_corner_radius_all(10)
	_nome_campo.add_theme_stylebox_override("normal", campo)
	_nome_campo.add_theme_stylebox_override("focus", campo)
	_nome_campo.text_submitted.connect(func(_t: String): _conferma_nome())
	_nome_campo.text_changed.connect(func(_t: String): _nome_avviso.text = "")
	col.add_child(_nome_campo)
	_nome_avviso = Label.new()
	_nome_avviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nome_avviso.add_theme_font_size_override("font_size", 22)
	_nome_avviso.add_theme_color_override("font_color", Color(1, 0.55, 0.45))
	col.add_child(_nome_avviso)
	var ok := Button.new()
	ok.text = "START"
	ok.focus_mode = Control.FOCUS_NONE
	ok.custom_minimum_size = Vector2(300, 80)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.add_theme_font_size_override("font_size", 40)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		ok.add_theme_color_override(state, Color.WHITE)
	ok.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.0))
	ok.add_theme_constant_override("outline_size", 10)
	ok.add_theme_stylebox_override("normal", _box(Color(0.85, 0.15, 0.05, 0.92)))
	ok.add_theme_stylebox_override("hover", _box(Color(0.85, 0.15, 0.05, 0.92)))
	ok.add_theme_stylebox_override("pressed", _box(Color(1, 0.45, 0.1)))
	ok.pressed.connect(_conferma_nome)
	col.add_child(ok)
	_nome_campo.grab_focus.call_deferred()


func _conferma_nome() -> void:
	var n := _nome_campo.text.strip_edges()
	if n == "":
		_nome_avviso.text = "Please type a name"
		return
	SaveGame.player_name = n
	SaveGame.save_game()
	_nome_box.queue_free()
	_nome_box = null
	_go()
