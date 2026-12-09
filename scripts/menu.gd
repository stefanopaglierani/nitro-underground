extends Control
## The garage (v0.17, after the START page): one car big in the middle, its name and a few figures
## under it, arrows on its sides. Before the first choice the arrows browse the three starting cars
## and SELEZIONA (two taps) makes one the player's for good (kept in SaveGame); after that they
## browse the cars the player owns, and the one on show is the one driven. Top right: money and
## reputation; top left: the map button; bottom left: DEALER (v0.19, scenes/dealer.tscn); bottom
## right: INIZIO GARA, the next race of the campaign (Main.CAMPAIGN). Only the cars on offer are
## read from disk.

const RACE_SCENE := "res://scenes/main.tscn"
const DEALER_SCENE := "res://scenes/dealer.tscn"
const BACKGROUND := "res://assets/ui/garage_bg.jpg"
const GREEN := Color(0.25, 0.8, 0.35)

## Position of the car on show in the list (kept when coming back from a race).
static var car_index := -1

var _garage: Array = []
var _locked := false
var _confirming := false
var _select_button: Neon.NeonButton
var _go_button: Neon.NeonButton
var _dealer_button: Neon.NeonButton
var _barra_circuiti: Control   # Tropical Race (4/12): la fila dei 4 circuiti che si apre con START RACE
var _arrows: Array[Button] = []
var _car_name: Label
var _car_info: Label
var _car_status: Label
var _toast: Label
var _toast_t := 0.0
var _stage: Node3D
var _preview: Node3D
var _cam: Camera3D
var _pending: Array[String] = []  # car models being read in the background
var _loaded := {}  # car models already read, kept so switching back to a car is instant
## The car stands still, almost side on (Stefano, v0.20.4); dragging turns it.
const VIEW_ANGLE := 1.9
var _turn := VIEW_ANGLE
var _leaving := false


func _ready() -> void:
	preload("res://scripts/stile_b2.gd").install(get_tree())   # Tropical Race: stile B2 (4/12)
	DisplayServer.screen_set_keep_on(true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# The garage has no 3D world of its own (the car window has its own): skip it entirely.
	# The race scene turns it back on when its level is ready.
	get_viewport().disable_3d = true
	var args := OS.get_cmdline_user_args()
	if args.has("--reset-garage"):
		SaveGame.reset()
	SaveGame.load_game()

	var bg := TextureRect.new()
	bg.texture = load(BACKGROUND)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_build_car_window()
	_build_top_bar()
	_build_buttons()
	_set_locked(SaveGame.car != "" and not CarCatalog.available([SaveGame.car]).is_empty())

	for a in args:
		if a.begins_with("--menushot="):
			# Test aid: picture of the garage screen.
			await get_tree().create_timer(5.0).timeout
			get_viewport().get_texture().get_image().save_png(a.substr(11))
			get_tree().quit()
		if a == "--menutest":
			# Test aid: next car, choose it (two taps), start the race.
			await get_tree().create_timer(1.5).timeout
			_step_car(1)
			await get_tree().create_timer(1.5).timeout
			_on_select()
			_on_select()
			await get_tree().create_timer(1.5).timeout
			_start_race()
		if a == "--to-dealer":
			_open_dealer.call_deferred()


# ---------- Layout ----------

## The car in the middle: a 3D window about 60% of the screen wide (the car fills about 40% of
## it), a soft shadow under it, the name and figures below.
func _build_car_window() -> void:
	var shadow := UiKit.Icon.new()
	shadow.kind = "shadow"
	UiKit.anchor(shadow, 0.26, 0.8, 0.74, 0.9)
	add_child(shadow)

	var win := UiKit.car_window(self)
	UiKit.anchor(win[0], 0.2, 0.34, 0.8, 0.98)
	_stage = win[1]
	_cam = win[2]
	_car_status = UiKit.label(26)
	_car_status.text = "Loading the car..."
	_car_status.set_anchors_preset(Control.PRESET_FULL_RECT)
	_car_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_car_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	(win[0] as Control).add_child(_car_status)

	var names := VBoxContainer.new()
	UiKit.anchor(names, 0.25, 0.865, 0.75, 1.0)
	names.add_theme_constant_override("separation", -2)
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(names)
	_car_name = UiKit.label(38, UiKit.GOLD, 12)
	_car_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	names.add_child(_car_name)
	_car_info = UiKit.label(22, Color(0.95, 0.93, 0.88))
	_car_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	names.add_child(_car_info)

	# Arrows on the two sides of the car.
	for dir in [-1, 1]:
		var b := UiKit.ArrowButton.new()
		b.dir = dir
		var x := 0.18 if dir < 0 else 0.82
		UiKit.anchor(b, x, 0.62, x, 0.62)
		b.offset_left = -50
		b.offset_right = 50
		b.offset_top = -55
		b.offset_bottom = 55
		b.pressed.connect(_step_car.bind(dir))
		add_child(b)
		_arrows.append(b)


## Money and reputation (top right), the map button (top left), the message in the middle.
func _build_top_bar() -> void:
	UiKit.money_and_rep(self)

	# EXIT (v0.28, Stefano 22/11/2026): closes the game. 4/12 sera (Stefano): il pulsante MAP non serve piu',
	# EXIT va al suo posto in alto a sinistra.
	var quit := Neon.NeonButton.new().setup("EXIT", "", Neon.RED, false, 26)
	quit.set_anchors_preset(Control.PRESET_TOP_LEFT)
	quit.offset_left = 14
	quit.offset_top = 40
	quit.offset_right = 134
	quit.offset_bottom = 100
	quit.pressed.connect(func(): if not _leaving: get_tree().quit())
	add_child(quit)

	_toast = UiKit.label(34, Color.WHITE, 12)
	_toast.set_anchors_preset(Control.PRESET_CENTER)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.offset_left = -500
	_toast.offset_right = 500
	_toast.offset_top = -30
	_toast.offset_bottom = 30
	_toast.visible = false
	add_child(_toast)


## SELEZIONA above the car, DEALER bottom left, INIZIO GARA bottom right: since v0.20.4 a
## coloured picture and a caption, no box (Neon, like the dealer).
func _build_buttons() -> void:
	_select_button = Neon.NeonButton.new().setup("SELECT", "confirm", Neon.GREEN, false, 32)
	_select_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_select_button.offset_left = -190
	_select_button.offset_right = 190
	_select_button.offset_top = 18
	_select_button.offset_bottom = 92
	_select_button.pressed.connect(_on_select)
	add_child(_select_button)

	_dealer_button = Neon.NeonButton.new().setup("DEALER", "dealer", Neon.CYAN, true, 26)
	_dealer_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dealer_button.offset_left = 18
	_dealer_button.offset_right = 178
	_dealer_button.offset_top = -168
	_dealer_button.offset_bottom = -12
	_dealer_button.pressed.connect(_open_dealer)
	add_child(_dealer_button)

	_go_button = Neon.NeonButton.new().setup("START RACE", "race_start", Neon.RED, true, 26)
	_go_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_go_button.offset_left = -218
	_go_button.offset_right = -18
	_go_button.offset_top = -190
	_go_button.offset_bottom = -12
	_go_button.pressed.connect(_start_race)
	add_child(_go_button)
	_crea_barra_circuiti()


## Tropical Race (4/12, Stefano: "una volta cliccato andiamo ad aprire in basso su tutta la linea bassa dello schermo
## ... 4 icone per selezionare quale circuito"). Ogni icona e' la foto dall'alto del circuito (assets/minimappe) con
## il nome; niente piu' ordine fisso delle gare. Colori decisi: fondo quasi nero, bordo blu elettrico.
const BLU_ELETTRICO := Color(0.08, 0.38, 1.0)
const FONDO_SCURO := Color(0.01, 0.015, 0.05, 0.94)

func _crea_barra_circuiti() -> void:
	_barra_circuiti = Control.new()
	_barra_circuiti.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_barra_circuiti.offset_top = -340
	_barra_circuiti.offset_bottom = 0
	_barra_circuiti.visible = false
	add_child(_barra_circuiti)
	# 4/12 sera (Stefano): niente fondo nero pieno, ma una fascia velata che stacca la fila come sezione a parte
	var fondo := Panel.new()
	var sf := StyleBoxFlat.new(); sf.bg_color = Color(0.0, 0.01, 0.05, 0.45); sf.border_color = BLU_ELETTRICO; sf.border_width_top = 3
	fondo.add_theme_stylebox_override("panel", sf)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra_circuiti.add_child(fondo)
	var titolo := Label.new(); titolo.text = "CHOOSE YOUR TRACK"
	titolo.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); titolo.add_theme_font_size_override("font_size", 26)
	titolo.add_theme_color_override("font_color", Color.WHITE)
	titolo.add_theme_color_override("font_outline_color", Color.BLACK); titolo.add_theme_constant_override("outline_size", 8)
	titolo.position = Vector2(28, 10)
	_barra_circuiti.add_child(titolo)
	var chiudi := Button.new(); chiudi.text = "BACK"; chiudi.focus_mode = Control.FOCUS_NONE
	chiudi.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); chiudi.add_theme_font_size_override("font_size", 22)
	chiudi.add_theme_stylebox_override("normal", _stile_carta(false)); chiudi.add_theme_stylebox_override("hover", _stile_carta(true))
	chiudi.add_theme_stylebox_override("pressed", _stile_carta(true))
	chiudi.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	chiudi.offset_left = -150; chiudi.offset_right = -24; chiudi.offset_top = 8; chiudi.offset_bottom = 48
	chiudi.pressed.connect(func(): _mostra_circuiti(false))
	_barra_circuiti.add_child(chiudi)
	# 4/12 sera (Stefano): con 8 circuiti la fila scorre di lato (rotella del mouse, barra in basso o frecce < >)
	var scorri := ScrollContainer.new()
	scorri.set_anchors_preset(Control.PRESET_FULL_RECT)
	scorri.offset_left = 70; scorri.offset_right = -70; scorri.offset_top = 58; scorri.offset_bottom = -6
	scorri.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var barra_h := scorri.get_h_scroll_bar()
	var binario := StyleBoxFlat.new(); binario.bg_color = Color(0.0, 0.01, 0.05, 0.5); binario.content_margin_top = 6; binario.content_margin_bottom = 6
	var cursore := StyleBoxFlat.new(); cursore.bg_color = BLU_ELETTRICO; cursore.set_corner_radius_all(3); cursore.content_margin_top = 6; cursore.content_margin_bottom = 6
	var cursore_su := cursore.duplicate() as StyleBoxFlat; cursore_su.bg_color = Color(0.35, 0.65, 1.0)
	barra_h.add_theme_stylebox_override("scroll", binario)
	barra_h.add_theme_stylebox_override("grabber", cursore)
	barra_h.add_theme_stylebox_override("grabber_highlight", cursore_su)
	barra_h.add_theme_stylebox_override("grabber_pressed", cursore_su)
	_barra_circuiti.add_child(scorri)
	var fila := HBoxContainer.new()
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila.add_theme_constant_override("separation", 24)
	scorri.add_child(fila)
	for i in Main.CAMPAIGN.size():
		var c: Array = Main.CAMPAIGN[i]
		var carta := _carta_circuito(c[0], c[1]) as CartaDodecagono
		if not Main.unlocked(i):
			# 4/12 sera (Stefano): bloccato finche' non si vince il circuito prima (i primi 3 per il 4o): velato, non si sceglie
			carta.disabled = true
			carta.velata = true
			(carta.get_child(0) as Label).modulate = Color(1, 1, 1, 0.55)   # nome del circuito spento
			carta.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
			var serr := Label.new(); serr.text = "LOCKED"
			serr.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); serr.add_theme_font_size_override("font_size", 30)
			serr.add_theme_color_override("font_color", Color.WHITE)
			serr.add_theme_color_override("font_outline_color", Color.BLACK); serr.add_theme_constant_override("outline_size", 8)
			serr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; serr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			serr.set_anchors_preset(Control.PRESET_FULL_RECT); serr.offset_bottom = -40
			serr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			carta.add_child(serr)
			var come := Label.new(); come.text = "WIN ALL 3 FIRST TRACKS" if i == 3 else "WIN %s" % Main.CAMPAIGN[i - 1][1]
			come.add_theme_font_override("font", HudGuida.font_spigoloso(false, false)); come.add_theme_font_size_override("font_size", 15)
			come.add_theme_color_override("font_color", Color.WHITE)
			come.add_theme_color_override("font_outline_color", Color.BLACK); come.add_theme_constant_override("outline_size", 6)
			come.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			come.set_anchors_preset(Control.PRESET_FULL_RECT); come.offset_top = 40; come.offset_bottom = -40
			come.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			come.mouse_filter = Control.MOUSE_FILTER_IGNORE
			carta.add_child(come)
		carta.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		carta.size_flags_vertical = Control.SIZE_EXPAND_FILL
		carta.custom_minimum_size = Vector2(270, 0)
		fila.add_child(carta)
	for lato: int in [-1, 1]:
		var freccia := Button.new(); freccia.text = "<" if lato < 0 else ">"; freccia.focus_mode = Control.FOCUS_NONE
		freccia.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); freccia.add_theme_font_size_override("font_size", 34)
		freccia.add_theme_stylebox_override("normal", _stile_carta(false)); freccia.add_theme_stylebox_override("hover", _stile_carta(true))
		freccia.add_theme_stylebox_override("pressed", _stile_carta(true))
		freccia.anchor_top = 0.0; freccia.anchor_bottom = 1.0
		freccia.anchor_left = 0.0 if lato < 0 else 1.0; freccia.anchor_right = freccia.anchor_left
		freccia.offset_top = 120; freccia.offset_bottom = -70
		freccia.offset_left = 12 if lato < 0 else -58; freccia.offset_right = freccia.offset_left + 46
		freccia.pressed.connect(func():
			var tw := create_tween()
			tw.tween_property(scorri, "scroll_horizontal", scorri.scroll_horizontal + lato * (270 + 24) * 2, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT))
		_barra_circuiti.add_child(freccia)


func _stile_carta(acceso: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.0, 0.02, 0.96) if not acceso else Color(0.02, 0.06, 0.2, 0.98)
	s.border_color = BLU_ELETTRICO if not acceso else Color(0.35, 0.65, 1.0)
	s.set_border_width_all(3 if not acceso else 5)
	s.set_corner_radius_all(4)
	return s


## 4/12 sera (Stefano): carte a dodecagono (12 lati), a tema con la minimappa esagonale della gara.
class CartaDodecagono extends Button:
	var tex: Texture2D
	var regione := Rect2(0, 0, 1, 1)   # parte della foto da mostrare, in coordinate 0..1
	var velata := false                # circuito bloccato: un velo scuro sopra l'immagine
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		for s in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw); mouse_exited.connect(queue_redraw)
	func _forma(r: float) -> PackedVector2Array:
		var c := Vector2(size.x / 2.0, (size.y - 40.0) / 2.0)
		var pts := PackedVector2Array()
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		return pts
	func _raggio() -> float: return minf(size.x, size.y - 40.0) / 2.0 - 6.0
	func _has_point(p: Vector2) -> bool:
		return Geometry2D.is_point_in_polygon(p, _forma(_raggio() + 4.0)) or p.y > size.y - 40.0 and absf(p.x - size.x / 2.0) < _raggio()
	func _draw() -> void:
		var su := is_hovered() or button_pressed
		var r := _raggio() * (1.04 if su else 1.0)
		var pts := _forma(r)
		if tex:
			var c := Vector2(size.x / 2.0, (size.y - 40.0) / 2.0)
			var uv := PackedVector2Array()
			for p in pts:
				var k := (p - c) / (2.0 * r) + Vector2(0.5, 0.5)
				uv.append(regione.position + k * regione.size)
			draw_colored_polygon(pts, Color.WHITE if su and not velata else Color(0.85, 0.85, 0.9), uv, tex)
		if velata:
			draw_colored_polygon(pts, Color(0.0, 0.01, 0.05, 0.68))
		var chiuso := pts.duplicate(); chiuso.append(pts[0])
		HudGuida.bordo(self, chiuso, Color(0.35, 0.65, 1.0) if su else HudGuida.BLU_ELETTRICO, 4.0 if su else 3.0)


func _carta_circuito(id: String, nome: String) -> Button:
	var b := CartaDodecagono.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	# 4/12 sera (Stefano): sulle carte un'immagine rappresentativa del circuito, vista da terra ad altezza uomo
	# (tools/foto_carta.tscn -> assets/carte_circuiti/<id>.png), non piu' la minimappa dall'alto
	var png := "res://assets/carte_circuiti/%s.png" % id
	if ResourceLoader.exists(png):
		b.tex = load(png)
		b.regione = Rect2(0.275, 0.12, 0.45, 0.8)   # un quadrato al centro della foto 16:9, un po' alto (meno asfalto)
	var l := Label.new(); l.text = nome
	l.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK); l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = -42; l.offset_bottom = -6
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	b.pressed.connect(func(): _vai_al_circuito(id))
	return b


func _mostra_circuiti(si: bool) -> void:
	_barra_circuiti.visible = si
	_go_button.visible = not si
	_dealer_button.visible = not si
	# 4/12 sera: la barra ora e' trasparente, quindi nome e dati dell'auto e frecce si nascondono mentre e' aperta
	for n: CanvasItem in [_car_name, _car_info, _car_status, _select_button] + _arrows:
		if n:
			n.modulate.a = 0.0 if si else 1.0
			if n is BaseButton:
				(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE if si else Control.MOUSE_FILTER_STOP


func _vai_al_circuito(id: String) -> void:
	if _leaving:
		return
	Main.level = id
	_barra_circuiti.visible = false
	_mostra_ore(true)


## 6/12 notte (Stefano: "una seconda scelta dopo la scelta del circuito, prima di iniziare la gara: giorno, notte,
## tramonto e alba... per il momento manuale, cosi' facciamo i nostri test"). Quattro carte nella stessa fascia in basso.
var _barra_ore: Control
var _carte_ore: Array = []       # [PanelContainer, Label] nell'ordine di Ora.ORE
var _tasto_ruota: Button
var _ruota_gira := false
var _cursore_ore := 4            # tastiera/pad: 0-3 le carte, 4 il tasto RANDOM
var _suono_tick: AudioStreamPlayer
var _suono_fine: AudioStreamPlayer

## 6/12 notte, seconda versione (Stefano: "invece delle scritte mettiamo delle fotografie di tramonti, di alba... e lo
## facciamo fare in automatico... un tasto select, e poi sembrera' tipo la ruota della fortuna che fa il clic clic clic
## e si accende uno per uno, li gira e random viene fuori l'ora del giorno in cui si svolgera' la gara").
func _stile_ora(acceso: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.0, 0.02, 0.96)
	s.border_color = Color(1.0, 0.85, 0.2) if acceso else BLU_ELETTRICO
	s.set_border_width_all(7 if acceso else 3)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(7 if acceso else 3)
	return s


func _accendi_ora(quale: int) -> void:
	for i in _carte_ore.size():
		var acceso := i == quale
		(_carte_ore[i][0] as PanelContainer).add_theme_stylebox_override("panel", _stile_ora(acceso))
		(_carte_ore[i][0] as Control).modulate = Color.WHITE if (acceso or quale < 0) else Color(0.42, 0.42, 0.5)
		(_carte_ore[i][1] as Label).add_theme_color_override("font_color", Color(1.0, 0.85, 0.2) if acceso else Color.WHITE)


func _mostra_ore(si: bool) -> void:
	if _barra_ore == null:
		_barra_ore = Control.new()
		_barra_ore.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		_barra_ore.offset_top = -330
		add_child(_barra_ore)
		_suono_tick = AudioStreamPlayer.new(); _suono_tick.stream = load("res://assets/audio/ruota_tick.wav"); add_child(_suono_tick)
		_suono_fine = AudioStreamPlayer.new(); _suono_fine.stream = load("res://assets/audio/ruota_fine.wav"); add_child(_suono_fine)
		var fondo := Panel.new()
		var sf := StyleBoxFlat.new(); sf.bg_color = Color(0.0, 0.01, 0.05, 0.6); sf.border_color = BLU_ELETTRICO; sf.border_width_top = 3
		fondo.add_theme_stylebox_override("panel", sf)
		fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
		fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_barra_ore.add_child(fondo)
		var titolo := Label.new(); titolo.text = "TIME OF DAY"
		titolo.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); titolo.add_theme_font_size_override("font_size", 26)
		titolo.add_theme_color_override("font_color", Color.WHITE)
		titolo.add_theme_color_override("font_outline_color", Color.BLACK); titolo.add_theme_constant_override("outline_size", 8)
		titolo.position = Vector2(28, 10)
		_barra_ore.add_child(titolo)
		var indietro := Button.new(); indietro.text = "BACK"; indietro.focus_mode = Control.FOCUS_NONE
		indietro.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); indietro.add_theme_font_size_override("font_size", 22)
		indietro.add_theme_stylebox_override("normal", _stile_carta(false)); indietro.add_theme_stylebox_override("hover", _stile_carta(true))
		indietro.add_theme_stylebox_override("pressed", _stile_carta(true))
		indietro.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		indietro.offset_left = -150; indietro.offset_right = -24; indietro.offset_top = 8; indietro.offset_bottom = 48
		indietro.pressed.connect(func():
			if _ruota_gira: return
			_mostra_ore(false); _barra_circuiti.visible = true)
		_barra_ore.add_child(indietro)
		var fila := HBoxContainer.new()
		fila.set_anchors_preset(Control.PRESET_FULL_RECT)
		fila.offset_left = 40; fila.offset_right = -40; fila.offset_top = 58; fila.offset_bottom = -16
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		fila.add_theme_constant_override("separation", 14)
		_barra_ore.add_child(fila)
		for ora: String in Ora.ORE:
			var colonna := VBoxContainer.new()
			colonna.add_theme_constant_override("separation", 4)
			colonna.alignment = BoxContainer.ALIGNMENT_CENTER
			var cornice := PanelContainer.new()
			cornice.custom_minimum_size = Vector2(228, 128)
			# 9/12 (Stefano: "il giocatore deve poter scegliere direttamente l'ora cliccando la foto"; la ruota resta)
			var quale := _carte_ore.size()
			cornice.mouse_filter = Control.MOUSE_FILTER_STOP
			cornice.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			cornice.gui_input.connect(func(e: InputEvent):
				if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
					_scegli_ora(quale))
			cornice.mouse_entered.connect(func():
				if not _ruota_gira: _cursore_ore = quale; _evidenzia_cursore())
			var foto := TextureRect.new()
			foto.texture = load("res://assets/ore/ora_%s.png" % ora)
			foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			foto.custom_minimum_size = Vector2(214, 114)
			foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cornice.add_child(foto)
			colonna.add_child(cornice)
			var nome := Label.new(); nome.text = Ora.NOMI[ora]
			nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nome.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); nome.add_theme_font_size_override("font_size", 24)
			nome.add_theme_color_override("font_outline_color", Color.BLACK); nome.add_theme_constant_override("outline_size", 8)
			colonna.add_child(nome)
			fila.add_child(colonna)
			_carte_ore.append([cornice, nome])
		_tasto_ruota = Button.new(); _tasto_ruota.text = "RANDOM"; _tasto_ruota.focus_mode = Control.FOCUS_NONE
		_tasto_ruota.custom_minimum_size = Vector2(150, 100)
		_tasto_ruota.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_tasto_ruota.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); _tasto_ruota.add_theme_font_size_override("font_size", 28)
		_tasto_ruota.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5)); _tasto_ruota.add_theme_color_override("font_hover_color", Color.WHITE)
		_tasto_ruota.add_theme_color_override("font_outline_color", Color.BLACK); _tasto_ruota.add_theme_constant_override("outline_size", 8)
		_tasto_ruota.add_theme_stylebox_override("normal", _stile_carta(false)); _tasto_ruota.add_theme_stylebox_override("hover", _stile_carta(true))
		_tasto_ruota.add_theme_stylebox_override("pressed", _stile_carta(true)); _tasto_ruota.add_theme_stylebox_override("disabled", _stile_carta(false))
		_tasto_ruota.pressed.connect(_gira_ruota)
		_tasto_ruota.mouse_entered.connect(func():
			if not _ruota_gira: _cursore_ore = 4; _evidenzia_cursore())
		fila.add_child(_tasto_ruota)
		var aiuto := Label.new(); aiuto.text = "PICK A PICTURE, OR SPIN THE WHEEL WITH RANDOM"
		aiuto.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); aiuto.add_theme_font_size_override("font_size", 18)
		aiuto.add_theme_color_override("font_color", Color(0.75, 0.8, 1.0))
		aiuto.add_theme_color_override("font_outline_color", Color.BLACK); aiuto.add_theme_constant_override("outline_size", 6)
		aiuto.position = Vector2(270, 16)
		_barra_ore.add_child(aiuto)
	_barra_ore.visible = si
	if si:
		_ruota_gira = false
		_tasto_ruota.disabled = false
		_cursore_ore = 4
		_evidenzia_cursore()


## Tastiera/pad e mouse: accende la carta sotto il cursore, o il tasto RANDOM.
func _evidenzia_cursore() -> void:
	_accendi_ora(_cursore_ore if _cursore_ore < 4 else -1)
	_tasto_ruota.add_theme_stylebox_override("normal", _stile_carta(_cursore_ore == 4))


## Scelta diretta: l'ora cliccata lampeggia due volte (col suono della ruota che si ferma) e si parte.
func _scegli_ora(quale: int) -> void:
	if _ruota_gira or _leaving:
		return
	_ruota_gira = true
	_tasto_ruota.disabled = true
	_suono_fine.play()
	for lampo in 2:
		_accendi_ora(quale)
		await get_tree().create_timer(0.15).timeout
		_accendi_ora(-1)
		await get_tree().create_timer(0.08).timeout
	_accendi_ora(quale)
	await get_tree().create_timer(0.35).timeout
	if is_inside_tree():
		_parti(Ora.ORE[quale])


## La ruota: le carte si accendono una dopo l'altra, sempre piu' piano, e si ferma su un'ora tirata a sorte.
func _gira_ruota() -> void:
	if _ruota_gira or _leaving:
		return
	_ruota_gira = true
	_tasto_ruota.disabled = true
	var n := Ora.ORE.size()
	var esce := randi() % n
	var passi := n * 4 + esce        # quattro giri completi, poi fino a quella estratta
	for p in passi + 1:
		_accendi_ora(p % n)
		_suono_tick.pitch_scale = 0.9 + 0.25 * float(p % n) / n
		_suono_tick.play()
		if p < passi:
			var t := float(p) / passi
			await get_tree().create_timer(0.06 + 0.42 * t * t * t).timeout
			if not is_inside_tree():
				return
	_suono_fine.play()
	for lampo in 3:
		_accendi_ora(-1)
		await get_tree().create_timer(0.12).timeout
		_accendi_ora(esce)
		await get_tree().create_timer(0.2).timeout
	await get_tree().create_timer(0.5).timeout
	_parti(Ora.ORE[esce])


func _parti(ora: String) -> void:
	if _leaving:
		return
	Ora.scelta = ora
	_barra_ore.visible = false
	_say("LOADING...", 30.0)
	_leave(RACE_SCENE)


# ---------- Choosing the car ----------

## Locked: the starting car is chosen; the arrows browse the cars the player owns.
func _set_locked(on: bool) -> void:
	_locked = on
	_confirming = false
	_garage = CarCatalog.available(SaveGame.owned if on else CarCatalog.STARTER)
	if _garage.is_empty():
		_garage = CarCatalog.available()
	car_index = 0
	for i in _garage.size():
		if on and _garage[i]["id"] == SaveGame.car:
			car_index = i
	for b in _arrows:
		b.visible = _garage.size() > 1
	_select_button.set_caption("YOUR CAR" if on else "SELECT")
	_select_button.icon_kind = "my_cars" if on else "confirm"
	_select_button.disabled = on
	_go_button.disabled = not on
	_dealer_button.disabled = not on
	_show_car()


func _on_select() -> void:
	if _locked or _leaving:
		return
	if not _confirming:
		# First tap: one more tap to confirm, the choice is for good.
		_confirming = true
		_select_button.set_caption("CONFIRM?")
		_say("Tap again: you will not be able to change it")
		return
	SaveGame.car = _garage[car_index]["id"]
	SaveGame.owned = [SaveGame.car]
	SaveGame.save_game()
	var chosen: String = _garage[car_index]["name"]
	_set_locked(true)
	_say("%s is yours!" % chosen)


func _step_car(dir: int) -> void:
	if _garage.size() < 2 or _leaving:
		return
	car_index = posmod(car_index + dir, _garage.size())
	_turn = VIEW_ANGLE
	if _confirming:
		_confirming = false
		_select_button.set_caption("SELECT")
	if _locked:
		# The car on show is the one the player drives.
		SaveGame.car = _garage[car_index]["id"]
		SaveGame.save_game()
	_show_car()


func _say(text: String, seconds := 2.5) -> void:
	_toast.text = text
	_toast.visible = true
	_toast.modulate.a = 1.0
	_toast_t = seconds


## Shows the chosen car: its name at once, its model as soon as it is read from disk.
func _show_car() -> void:
	var entry: Dictionary = _garage[car_index]
	Car.player_body = entry["id"]
	_car_name.text = entry["name"]
	var drive := {"RWD": "Rear-wheel drive", "FWD": "Front-wheel drive", "AWD": "All-wheel drive"}
	var info := "Top speed %d km/h   ·   %s" % [CarCatalog.top_speed(entry["id"]), drive[CarCatalog.drivetrain(entry["id"])]]
	if _garage.size() > 1:
		info = "%d / %d   ·   " % [car_index + 1, _garage.size()] + info
	_car_info.text = info
	var path := _model_file(entry)
	if _loaded.has(path) or ResourceLoader.has_cached(path):
		_build_preview()
		return
	if _preview:
		_preview.visible = false
	_car_status.visible = true
	if not _pending.has(path):
		_pending.append(path)
		ResourceLoader.load_threaded_request(path)


## The file read for a car: its ready-made light version (assets/cars_baked) when there is one.
func _model_file(entry: Dictionary) -> String:
	var baked := CarModel.baked_path(entry["id"])
	return baked if ResourceLoader.exists(baked) else CarCatalog.model_path(entry)


func _build_preview() -> void:
	_car_status.visible = false
	if _preview:
		_preview.queue_free()
	var id: String = _garage[car_index]["id"]
	_preview = CarModel.build(Color(0, 0, 0, 0), id)
	CarModel.paint_model(_preview, id, SaveGame.color_of(id))
	_stage.add_child(_preview)
	_preview.rotation.y = _turn
	UiKit.frame_car(_preview, _cam)


func _process(delta: float) -> void:
	# Models read in the background: collect the finished ones, show the one still wanted.
	for path in _pending.duplicate():
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_pending.erase(path)
		var res := ResourceLoader.load_threaded_get(path)
		_loaded[path] = res  # null if it could not be read: not asked for again
		if res and not _garage.is_empty() and _model_file(_garage[car_index]) == path and not _leaving:
			_build_preview()
	# Then read the next and the previous car in the background, so the arrows show them straight
	# away. Only these stay in memory: the phone has little RAM.
	if _pending.is_empty() and not _leaving and _garage.size() > 1:
		for step in [1, -1]:
			var next := _model_file(_garage[posmod(car_index + step, _garage.size())])
			if not _loaded.has(next):
				_pending.append(next)
				ResourceLoader.load_threaded_request(next)
				break
	if _preview:
		_preview.rotation.y = _turn
	if _toast_t > 0.0:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t / 0.5, 0.0, 1.0)
		_toast.visible = _toast_t > 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		# Dragging turns the car (the arrows change it).
		_turn += (event as InputEventScreenDrag).relative.x * 0.012
	elif _barra_ore != null and _barra_ore.visible and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		if not _ruota_gira:
			_cursore_ore = wrapi(_cursore_ore + (-1 if event.is_action_pressed("ui_left") else 1), 0, 5)
			_evidenzia_cursore()
	elif event.is_action_pressed("ui_left"):
		_step_car(-1)
	elif event.is_action_pressed("ui_right"):
		_step_car(1)
	elif event.is_action_pressed("ui_cancel") and _barra_ore != null and _barra_ore.visible:
		if not _ruota_gira:
			_mostra_ore(false)
			_barra_circuiti.visible = true
	elif event.is_action_pressed("ui_accept") and _barra_ore != null and _barra_ore.visible:
		if _cursore_ore < 4:
			_scegli_ora(_cursore_ore)
		else:
			_gira_ruota()
	elif event.is_action_pressed("ui_cancel") and _barra_circuiti.visible:
		_mostra_circuiti(false)
	elif event.is_action_pressed("ui_accept") and not _barra_circuiti.visible and not (_barra_ore != null and _barra_ore.visible):
		if _locked:
			_start_race()
		else:
			_on_select()


## Lets go of the models before changing scene, so nothing stays half-loaded in memory.
func _leave(scene: String) -> void:
	_leaving = true
	await get_tree().process_frame
	await get_tree().process_frame
	if _preview:
		_preview.queue_free()
		_preview = null
	for path in _pending:
		ResourceLoader.load_threaded_get(path)
	_pending.clear()
	_loaded.clear()
	CarModel.clear_cache()
	get_tree().change_scene_to_file(scene)


func _open_dealer() -> void:
	if _leaving:
		return
	if not _locked:
		_say("Choose your car first")
		return
	_leave(DEALER_SCENE)


## INIZIO GARA: frees the garage and opens the race scene on the next circuit of the campaign.
func _start_race() -> void:
	if _leaving:
		return
	if not _locked:
		_say("Choose your car first")
		return
	_mostra_circuiti(true)
