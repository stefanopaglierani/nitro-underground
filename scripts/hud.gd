class_name Hud
extends CanvasLayer
## Dashboard, race info, countdown clock, loading page and end screen of the race scene.
## Everything is built in code. The title screen is a separate scene (menu.gd).

signal restart_pressed
signal menu_pressed
## The MENU button in the race: the game pauses (see Main.pause_race).
signal pause_pressed
signal resume_pressed
signal exit_pressed

const ACCENT := Color(1, 0.18, 0.55)
const CYAN := Color(0.1, 0.9, 1)

var root: Control
var dashboard: Dashboard
var aids: AidPanel
var aid_tag: AidPanel.CenterTag
var info_label: Label
var message_label: Label
var end_panel: Control
var end_title: Label
var end_text: Label
var pause: Button
## "PAUSED" panel with MENÙ and RIPRENDI GARA, over the frozen race.
var pause_panel: Control
var minimap: Minimap
const MINIMAP_SIZE := 200.0
## Loading page (v0.17): the inside of the garage seen from the bonnet, with the roller door that
## opens as the loading goes on (pictures made by tools/art/garage_images.py).
var loading_panel: Control
var loading_label: Label
var loading_percent: Label
var _loading_stage: Control
var _door: TextureRect
var _floor_shade: ColorRect
var _door_target := 0.0
var _door_shown := 0.0
var speed_lines: ColorRect
## Countdown clock, big at the top centre, and the "+N s" that pops up under it at a checkpoint.
var clock_label: Label
var clock_bonus_label: Label
var _bonus_t := 0.0
var _message_t := 0.0
var wrong_way_label: Label
## "Derapata x2  +40 REP": reputation just earned, under the MENU button (v0.18).
var rep_label: Label
var _rep_t := 0.0
var _wrong_way_t := 0.0


func _ready() -> void:
	# Keeps working while the race is paused, so the pause panel can be used.
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	speed_lines = ComicStyle.make_speed_lines()
	root.add_child(speed_lines)

	dashboard = Dashboard.new()
	root.add_child(dashboard)

	# ABS and TCS keys in the bottom right corner, their tag next to the dashboard (v0.28).
	aids = AidPanel.new()
	root.add_child(aids)
	aid_tag = AidPanel.CenterTag.new()
	aid_tag.panel = aids
	aid_tag.size = Vector2(240, 60)
	root.add_child(aid_tag)
	aids.center_tag = aid_tag

	# Map of the circuit in the top left corner, the race info under it (v0.17).
	minimap = Minimap.new()
	minimap.position = Vector2(16, 14)
	minimap.size = Vector2(MINIMAP_SIZE, MINIMAP_SIZE)
	root.add_child(minimap)
	info_label = _label(24, Color.WHITE)
	info_label.position = Vector2(22, MINIMAP_SIZE + 20)

	message_label = _label(48, Color(1, 0.85, 0.2))
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.offset_left = -500
	message_label.offset_right = 500
	message_label.offset_top = 150
	message_label.offset_bottom = 230

	clock_label = _label(64, Color.WHITE)
	clock_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_label.offset_left = -200
	clock_label.offset_right = 200
	clock_label.offset_top = 6
	clock_label.offset_bottom = 86
	clock_label.add_theme_constant_override("outline_size", 12)
	clock_bonus_label = _label(34, Color(0.3, 1, 0.5))
	clock_bonus_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	clock_bonus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_bonus_label.offset_left = -200
	clock_bonus_label.offset_right = 200
	clock_bonus_label.offset_top = 84
	clock_bonus_label.offset_bottom = 130
	clock_bonus_label.visible = false

	# Red warning in the middle of the screen when the player drives against the race (v0.16).
	wrong_way_label = _label(56, Color(1, 0.15, 0.1))
	wrong_way_label.text = "WRONG WAY"
	wrong_way_label.set_anchors_preset(Control.PRESET_CENTER)
	wrong_way_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wrong_way_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wrong_way_label.offset_left = -600
	wrong_way_label.offset_right = 600
	wrong_way_label.offset_top = -60
	wrong_way_label.offset_bottom = 20
	wrong_way_label.add_theme_constant_override("outline_size", 14)
	wrong_way_label.visible = false

	rep_label = _label(28, Color(0.45, 0.8, 1))
	rep_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rep_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rep_label.offset_left = -520
	rep_label.offset_right = -24
	rep_label.offset_top = 150
	rep_label.offset_bottom = 190
	rep_label.visible = false

	pause = Button.new()
	pause.text = "MENU"
	pause.add_theme_font_size_override("font_size", 22)
	pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause.offset_left = -130
	pause.offset_right = -24
	pause.offset_top = 90
	pause.offset_bottom = 140
	pause.pressed.connect(func(): pause_pressed.emit())
	root.add_child(pause)

	_build_end()
	_build_pause()
	_build_loading()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_show_race_info(false)


func _label(size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	return l


func _bar(color: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 1.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.5)
	bg.set_corner_radius_all(6)
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	fg.set_corner_radius_all(6)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(b)
	return b


func _layout() -> void:
	var s := root.get_viewport_rect().size
	_layout_loading(s)
	dashboard.size = Vector2(260, 200)
	dashboard.position = Vector2((s.x - dashboard.size.x) / 2.0, s.y - dashboard.size.y - 6.0)
	aids.position = Vector2(s.x - aids.size.x - 24.0, s.y - aids.size.y - 12.0)
	# Just left of the dashboard, at the height of the speed: in the middle of the view but off the car.
	aid_tag.position = Vector2(dashboard.position.x - aid_tag.size.x, dashboard.position.y + 86.0)


## The dashboard (speed, gear, nitro) during the race. The on-screen touch buttons of the phone
## version are gone (v0.27, PC only): the car is driven from the keyboard, see Main._setup_input.
## 8/12 (Stefano: "mi da' ancora sopra tutto il resto il cruscotto vecchio con alcuni dei tasti"): con l'interfaccia
## nuova (HudGuida) il cruscotto, i tasti ABS/TCS, la mappa e le scritte vecchie non tornano piu' visibili, nemmeno
## dopo la pausa (show_pause(false) li riaccendeva).
var interfaccia_nuova := false

func show_controls(on: bool) -> void:
	on = on and not interfaccia_nuova
	dashboard.visible = on
	aids.visible = on
	aid_tag.visible = on


func flash(text: String, seconds := 2.5) -> void:
	message_label.text = text
	message_label.modulate.a = 1.0
	_message_t = seconds


## Shows or hides the blinking wrong-way warning.
func set_wrong_way(on: bool) -> void:
	if on and not wrong_way_label.visible:
		_wrong_way_t = 0.0
	wrong_way_label.visible = on


## Shows the reputation just earned for a moment.
func rep_popup(text: String) -> void:
	rep_label.text = text
	rep_label.visible = true
	rep_label.modulate.a = 1.0
	_rep_t = 2.0


func _process(delta: float) -> void:
	_animate_door(delta)
	if _rep_t > 0.0:
		_rep_t -= delta
		rep_label.modulate.a = clampf(_rep_t / 0.5, 0.0, 1.0)
		rep_label.visible = _rep_t > 0.0
	if wrong_way_label.visible:
		_wrong_way_t += delta
		wrong_way_label.modulate.a = 1.0 if fmod(_wrong_way_t, 0.8) < 0.55 else 0.25
	if _message_t > 0.0:
		_message_t -= delta
		if _message_t < 0.5:
			message_label.modulate.a = maxf(_message_t / 0.5, 0.0)
	if _bonus_t > 0.0:
		_bonus_t -= delta
		clock_bonus_label.modulate.a = clampf(_bonus_t / 0.6, 0.0, 1.0)
		clock_label.scale = Vector2.ONE * (1.0 + 0.25 * clampf(_bonus_t - 1.2, 0.0, 0.6) / 0.6)
		clock_bonus_label.visible = _bonus_t > 0.0


## Countdown clock: white, yellow under 10 seconds, blinking red under 5.
func set_clock(seconds: float) -> void:
	clock_label.text = "%d.%d" % [int(seconds), int(fmod(seconds, 1.0) * 10.0)] if seconds < 10.0 else "%d" % ceili(seconds)
	var col := Color.WHITE
	if seconds < 5.0:
		col = Color(1, 0.2, 0.2) if fmod(seconds, 0.5) > 0.2 else Color(1, 0.75, 0.75)
	elif seconds < 10.0:
		col = Color(1, 0.85, 0.2)
	clock_label.add_theme_color_override("font_color", col)


## Time added at a checkpoint: "+N s" under the clock, which jumps a little.
func clock_bonus(seconds: float) -> void:
	clock_bonus_label.text = "+%d s" % roundi(seconds)
	clock_bonus_label.visible = true
	clock_label.pivot_offset = clock_label.size / 2.0
	_bonus_t = 1.8


# ---------- Menu and end screen ----------

## Pause and end screens, redrawn on 6/12/2026 (Stefano: "more aggressive, modern, in line with the rest of the
## UI"): same language as HudGuida and the track cards (near-black fill, electric-blue edges, Chakra Petch, solid
## offset shadow), plus a slanted band across the screen and slanted cut buttons. Colours: ACCENTO of the screen.
const BLU_ELETTRICO := Color(0.08, 0.38, 1.0)
const VERDE_ACIDO := Color(0.5, 1.0, 0.22)
const ORO := Color(1.0, 0.76, 0.12)
const ROSSO := Color(1.0, 0.22, 0.25)

## Whole-screen backdrop. The content lives in `contenuto`, a 1920x1080 page scaled with the screen height.
class SchermoTaglio extends Control:
	var accento := Color(0.25, 0.92, 1.0)
	var contenuto: Control
	var tag: Label
	var titolo: Label
	var testo: Label
	var pulsanti: HBoxContainer
	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		contenuto = Control.new()
		contenuto.size = Vector2(1920, 1080)
		contenuto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(contenuto)
		tag = _riga(30, false, Vector2(0, 268), 50)
		tag.add_theme_constant_override("outline_size", 0)
		titolo = _riga(128, true, Vector2(0, 312), 160)
		titolo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
		titolo.add_theme_constant_override("shadow_offset_x", 9)
		titolo.add_theme_constant_override("shadow_offset_y", 10)
		testo = _riga(36, false, Vector2(0, 500), 120)
		testo.add_theme_color_override("font_color", Color(0.86, 0.9, 1.0))
		testo.add_theme_constant_override("line_spacing", 4)
		pulsanti = HBoxContainer.new()
		pulsanti.alignment = BoxContainer.ALIGNMENT_CENTER
		pulsanti.add_theme_constant_override("separation", 46)
		pulsanti.position = Vector2(0, 690)
		pulsanti.size = Vector2(1920, 100)
		contenuto.add_child(pulsanti)
		resized.connect(_disponi)
	func _riga(fs: int, grosso: bool, pos: Vector2, alto: float) -> Label:
		var l := Label.new()
		l.add_theme_font_override("font", HudGuida.font_spigoloso(true, grosso))
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 10 if grosso else 6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.position = pos
		l.size = Vector2(1920, alto)
		contenuto.add_child(l)
		return l
	## Colour of the screen: the small tag, the stripes and the title's shadow take it.
	func imposta_accento(c: Color) -> void:
		accento = c
		tag.add_theme_color_override("font_color", c)
		titolo.add_theme_color_override("font_shadow_color", Color(c.r * 0.55, c.g * 0.55, c.b * 0.55, 0.9))
		queue_redraw()
	func aggiungi_pulsante(scritta: String, colore: Color) -> Button:
		var b := BottoneTaglio.new(scritta, colore)
		b.custom_minimum_size = Vector2(430, 96)
		pulsanti.add_child(b)
		return b
	func _disponi() -> void:
		var k := size.y / 1080.0
		contenuto.scale = Vector2(k, k)
		contenuto.position = Vector2((size.x - 1920.0 * k) / 2.0, 0)
		queue_redraw()
	func _draw() -> void:
		var w := size.x
		var k := size.y / 1080.0
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.005, 0.03, 0.6))
		# slanted band, rising from left to right
		var t := 40.0 * k
		var a := 236.0 * k
		var b := 846.0 * k
		draw_colored_polygon(PackedVector2Array([Vector2(0, a + t), Vector2(w, a - t), Vector2(w, b - t), Vector2(0, b + t)]),
				Color(0.005, 0.012, 0.05, 0.9))
		for lato: int in [-1, 1]:
			var y := a if lato < 0 else b
			draw_line(Vector2(0, y + t), Vector2(w, y - t), BLU_ELETTRICO, 5.0 * k, true)
			var o := 14.0 * k * lato
			draw_line(Vector2(0, y + t + o), Vector2(w * 0.62, y + t + o - 2.0 * t * 0.62), accento, 3.0 * k, true)
		# speed cuts on both sides of the band
		for i in 6:
			var x := (70.0 + i * 46.0) * k
			var alfa := 0.55 - i * 0.08
			for dx: float in [x, w - x - 26.0 * k]:
				var y0 := (450.0 - i * 4.0) * k
				var y1 := (650.0 - i * 4.0) * k
				draw_colored_polygon(PackedVector2Array([Vector2(dx + 60.0 * k, y0), Vector2(dx + 86.0 * k, y0),
						Vector2(dx + 26.0 * k, y1), Vector2(dx, y1)]), Color(accento.r, accento.g, accento.b, alfa))
		# accent stripe under the title (in page coordinates)
		var cx := contenuto.position.x + 960.0 * k
		var sy := contenuto.position.y + 478.0 * k
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 300 * k, sy), Vector2(cx + 320 * k, sy),
				Vector2(cx + 300 * k, sy + 8 * k), Vector2(cx - 320 * k, sy + 8 * k)]), accento)
		draw_colored_polygon(PackedVector2Array([Vector2(cx + 336 * k, sy), Vector2(cx + 376 * k, sy),
				Vector2(cx + 356 * k, sy + 8 * k), Vector2(cx + 316 * k, sy + 8 * k)]), BLU_ELETTRICO)


## Slanted cut button: near-black with a stripe of its colour on the left; under the mouse it fills with the colour.
## The text is drawn here (the Button's own text would sit under this drawing).
class BottoneTaglio extends Button:
	var colore: Color
	var scritta: String
	var font: Font
	func _init(t: String, c: Color) -> void:
		scritta = t
		colore = c
		focus_mode = Control.FOCUS_NONE
		for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		font = HudGuida.font_spigoloso(true, true)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		button_down.connect(queue_redraw)
		button_up.connect(queue_redraw)
	func _forma(g: float) -> PackedVector2Array:
		var w := size.x
		var h := size.y
		var s := h * 0.36
		return PackedVector2Array([Vector2(s - g, -g), Vector2(w + g, -g), Vector2(w - s + g, h + g), Vector2(-g, h + g)])
	func _has_point(p: Vector2) -> bool:
		return Geometry2D.is_point_in_polygon(p, _forma(3.0))
	func _draw() -> void:
		var su := is_hovered()
		if get_draw_mode() == DRAW_PRESSED or get_draw_mode() == DRAW_HOVER_PRESSED:
			draw_set_transform(Vector2(4, 5))
		var pts := _forma(0.0)
		var ombra := PackedVector2Array()
		for p in pts: ombra.append(p + Vector2(8, 9))
		draw_colored_polygon(ombra, Color(0, 0, 0, 0.65))
		draw_colored_polygon(pts, colore if su else Color(0.008, 0.015, 0.06, 0.96))
		if not su:
			var s := size.y * 0.36
			draw_colored_polygon(PackedVector2Array([Vector2(s, 0), Vector2(s + 22, 0), Vector2(22, size.y), Vector2(0, size.y)]), colore)
		var chiuso := pts.duplicate()
		chiuso.append(pts[0])
		draw_polyline(chiuso, colore.lightened(0.35) if su else colore, 3.0, true)
		var fs := 40
		var tw := font.get_string_size(scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2((size.x - tw) / 2.0 + 8.0, size.y / 2.0 + fs * 0.36)
		if su:
			draw_string(font, pos, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.01, 0.015, 0.05))
		else:
			draw_string_outline(font, pos, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.9))
			draw_string(font, pos, scritta, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)


## Picture of the garage behind the loading page, in its own pixels.
const LOADING_PIC := "res://assets/ui/loading_garage.jpg"
const LOADING_DOOR := "res://assets/ui/loading_door.png"
const LOADING_PIC_SIZE := Vector2(1672, 941)
## The roller door in the picture: its columns, where its bottom edge is at 100% (as in the
## picture) and at 0% (closed, on the floor).
const DOOR_LEFT := 388.0
const DOOR_RIGHT := 1332.0
const DOOR_OPEN_Y := 258.0
const DOOR_CLOSED_Y := 590.0


## Full-screen loading page: the garage seen from the bonnet; the roller door is the loading bar,
## it goes up as the percentage grows, and the light from outside comes in with it.
func _build_loading() -> void:
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	loading_panel = bg
	# The picture and the door live in the picture's own pixels, scaled to cover the screen.
	_loading_stage = Control.new()
	_loading_stage.size = LOADING_PIC_SIZE
	_loading_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(_loading_stage)
	var pic := TextureRect.new()
	pic.texture = load(LOADING_PIC)
	pic.size = LOADING_PIC_SIZE
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_stage.add_child(pic)
	# The floor and the bonnet only catch the sun once the door is up.
	_floor_shade = ColorRect.new()
	_floor_shade.position = Vector2(0, DOOR_CLOSED_Y)
	_floor_shade.size = Vector2(LOADING_PIC_SIZE.x, LOADING_PIC_SIZE.y - DOOR_CLOSED_Y)
	_floor_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_stage.add_child(_floor_shade)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(DOOR_LEFT, 0)
	clip.size = Vector2(DOOR_RIGHT - DOOR_LEFT, DOOR_CLOSED_Y)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_stage.add_child(clip)
	_door = TextureRect.new()
	_door.texture = load(LOADING_DOOR)
	_door.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(_door)

	var title := Label.new()
	title.text = "NITRO-RACES"
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.offset_left = -500
	title.offset_right = 500
	title.offset_top = 14
	title.offset_bottom = 84
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color(1, 0.86, 0.3))
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	title.add_theme_constant_override("outline_size", 14)
	bg.add_child(title)
	loading_percent = Label.new()
	loading_percent.set_anchors_preset(Control.PRESET_CENTER_TOP)
	loading_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading_percent.offset_left = -300
	loading_percent.offset_right = 300
	loading_percent.offset_top = 82
	loading_percent.offset_bottom = 132
	loading_percent.add_theme_font_size_override("font_size", 40)
	loading_percent.add_theme_color_override("font_color", Color.WHITE)
	loading_percent.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	loading_percent.add_theme_constant_override("outline_size", 12)
	bg.add_child(loading_percent)
	loading_label = Label.new()
	loading_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading_label.offset_left = -500
	loading_label.offset_right = 500
	loading_label.offset_top = 132
	loading_label.offset_bottom = 170
	loading_label.add_theme_font_size_override("font_size", 24)
	loading_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.85))
	loading_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	loading_label.add_theme_constant_override("outline_size", 9)
	bg.add_child(loading_label)
	bg.visible = false
	_place_door(0.0)


## The picture covers the whole screen (cut at the edges if the screen is longer or taller).
func _layout_loading(s: Vector2) -> void:
	var k := maxf(s.x / LOADING_PIC_SIZE.x, s.y / LOADING_PIC_SIZE.y)
	_loading_stage.scale = Vector2(k, k)
	_loading_stage.position = (s - LOADING_PIC_SIZE * k) * 0.5


## Door bottom edge for a loading fraction (0 closed, 1 as high as in the picture).
func _place_door(open: float) -> void:
	var y := lerpf(DOOR_CLOSED_Y, DOOR_OPEN_Y, clampf(open, 0.0, 1.0))
	_door.position = Vector2(0, y - _door.texture.get_height())
	_floor_shade.color = Color(0, 0, 0, 0.5 * (1.0 - open))


func show_loading(text: String, progress: float) -> void:
	if not loading_panel.visible:
		_door_shown = progress  # a new loading page starts where it is, no slide from elsewhere
	loading_panel.visible = true
	_door_target = progress
	_place_door(_door_shown)
	loading_percent.text = "%d%%" % roundi(progress * 100.0)
	loading_label.text = text


## True once the door has slid up to the last percentage given.
func door_settled() -> bool:
	return absf(_door_target - _door_shown) < 0.004


## Moves the door towards the loading percentage with a short slide (called every frame).
func _animate_door(delta: float) -> void:
	if not loading_panel.visible or door_settled():
		return
	_door_shown = move_toward(_door_shown, _door_target, maxf(absf(_door_target - _door_shown) * 12.0, 0.25) * delta)
	_place_door(_door_shown)


func hide_loading() -> void:
	loading_panel.visible = false


func _build_end() -> void:
	var sc := SchermoTaglio.new()
	root.add_child(sc)
	end_panel = sc
	end_title = sc.titolo
	end_text = sc.testo
	# RACE AGAIN reloads the race (Main._restart); it was called RESET CAR until 6/12/2026
	sc.aggiungi_pulsante("RACE AGAIN", Color(1.0, 0.3, 0.62)).pressed.connect(func(): restart_pressed.emit())
	sc.aggiungi_pulsante("GARAGE", BLU_ELETTRICO).pressed.connect(func(): menu_pressed.emit())
	end_panel.visible = false


## Pause panel: the race is frozen behind it until RESUME (or GARAGE / EXIT to leave).
func _build_pause() -> void:
	var sc := SchermoTaglio.new()
	root.add_child(sc)
	pause_panel = sc
	sc.tag.text = "RACE ON HOLD"
	sc.titolo.text = "PAUSED"
	sc.imposta_accento(Color(0.25, 0.92, 1.0))
	sc.pulsanti.position.y = 590   # no text under the title: buttons closer
	sc.aggiungi_pulsante("RESUME", VERDE_ACIDO).pressed.connect(func(): resume_pressed.emit())
	sc.aggiungi_pulsante("GARAGE", BLU_ELETTRICO).pressed.connect(func(): menu_pressed.emit())
	# EXIT (v0.28, Stefano 22/11/2026): closes the game (Main saves first).
	sc.aggiungi_pulsante("EXIT", ROSSO).pressed.connect(func(): exit_pressed.emit())
	pause_panel.visible = false


## Shows or hides the pause panel; the dashboard and the MENU button go away meanwhile.
func show_pause(on: bool) -> void:
	pause_panel.visible = on
	pause.visible = not on and not interfaccia_nuova
	show_controls(not on)


## The race is about to start: controls, info, clock and the MENU button come up.
func show_race_hud() -> void:
	_show_race_info(true)
	show_controls(true)


func _show_race_info(on: bool) -> void:
	on = on and not interfaccia_nuova
	pause.visible = on
	info_label.visible = on
	minimap.visible = on
	clock_label.visible = on


func show_end(won: bool, title: String, text: String) -> void:
	set_wrong_way(false)
	var sc := end_panel as SchermoTaglio
	end_title.text = title
	sc.tag.text = "RACE COMPLETE" if won else "RACE OVER"
	sc.imposta_accento(ORO if won else ROSSO)
	end_text.text = text
	end_panel.visible = true
	show_controls(false)
