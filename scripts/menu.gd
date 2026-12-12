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
## NR-UI-002 (11/12/2026): the personal garage NR-UI-006, shutter closed, no car drawn (was garage_bg.jpg)
const BACKGROUND := "res://assets/ui/backgrounds/nr_personal_garage.png"
## NR-UI-002 sizes on the 720-row screen (the pictures carry their own lettering, so a bit above the document's
## starting values to keep it readable): main buttons, the driver badge.
const NR_PRINCIPALE := 112.0
const NR_BADGE := 150.0
const CIRCUITS_BG := "res://assets/ui/circuits_bg.jpg"
var _mappa: TextureRect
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
	# 11/12/2026 (Stefano): while the track (and then the time of day) is chosen, the neon world map
	# covers the garage; for now the picture as it is, the page will be redone.
	_mappa = TextureRect.new()
	_mappa.texture = load(CIRCUITS_BG)
	_mappa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mappa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mappa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_mappa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mappa.visible = false
	add_child(_mappa)
	_build_top_bar()
	_build_buttons()
	_set_locked(SaveGame.car != "" and not CarCatalog.available([SaveGame.car]).is_empty())

	for a in args:
		if a.begins_with("--menushot="):
			# Test aid: picture of the garage screen (--circuiti: with the track choice open).
			if args.has("--circuiti"):
				for b in args:
					# test aids for pictures of the map, only in memory (the save is not written)
					if b.begins_with("--vinti="):
						SaveGame.wins = Array(b.substr(8).split(","))
					if b.begins_with("--scelto="):
						(_barra_circuiti as MappaCircuiti).selezionato = b.substr(9)
				_mostra_circuiti(true)
				for b in args:
					if b.begins_with("--mappa-clic="):
						# test aid: a click on a circuit of the map (locked ones are refused)
						var ev := InputEventMouseButton.new()
						ev.pressed = true
						ev.button_index = MOUSE_BUTTON_LEFT
						(_barra_circuiti as MappaCircuiti)._clic(ev, b.substr(13))
				for b in args:
					# test aid (11/12, NR-TOD): the time-of-day choice open, the cursor on card N (4 = RANDOM)
					if b.begins_with("--ore"):
						_vai_al_circuito((_barra_circuiti as MappaCircuiti).selezionato if (_barra_circuiti as MappaCircuiti).selezionato != "" else "coast")
						if b.begins_with("--ore="):
							_cursore_ore = int(b.substr(6)); _evidenzia_cursore()
			await get_tree().create_timer(5.0).timeout
			get_viewport().get_texture().get_image().save_png(a.substr(11))
			get_tree().quit()
		if a.begins_with("--ore-premi="):
			# test aid (11/12, NR-TOD): circuit -> time of day -> a real mouse click on card N (4 = RANDOM), or "tasti":
			# right, right, Enter with the keyboard (cursor starts on RANDOM -> DAY -> DAWN), then the race starts
			await get_tree().create_timer(1.5).timeout
			_mostra_circuiti(true)
			_vai_al_circuito("coast")
			await get_tree().create_timer(1.0).timeout
			var cosa := a.substr(12)
			if cosa == "tasti":
				for azione in ["ui_right", "ui_right", "ui_accept"]:
					var ev := InputEventAction.new(); ev.action = azione; ev.pressed = true
					Input.parse_input_event(ev)
					await get_tree().create_timer(0.3).timeout
					var su := InputEventAction.new(); su.action = azione; su.pressed = false
					Input.parse_input_event(su)
					print("[ore] dopo %s cursore %d" % [azione, _cursore_ore])
			else:
				var n := int(cosa)
				var tasto: Control = _tasto_ruota if n == 4 else _carte_ore[n][0]
				var dove := tasto.get_global_rect().get_center()
				for giu in [true, false]:
					var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = giu
					ev.position = get_viewport().get_final_transform() * dove
					ev.global_position = ev.position
					Input.parse_input_event(ev)
					await get_tree().process_frame
				print("[ore] clic su %s" % ("RANDOM" if n == 4 else Ora.ORE[n]))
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
## The empty name plate inside the driver badge (nr_btn_016_driver.png), as shares of the picture.
const TARGHETTA := Rect2(0.234, 0.727, 0.537, 0.10)

func _build_top_bar() -> void:
	UiKit.money_and_rep(self)

	# EXIT (v0.28, Stefano 22/11/2026): closes the game. 4/12 sera (Stefano): il pulsante MAP non serve piu',
	# EXIT va al suo posto in alto a sinistra.
	var quit := Neon.NeonButton.new().setup("EXIT", "", Neon.RED, false, 26).con_immagine(Neon.nr_button("001_exit"))
	quit.set_anchors_preset(Control.PRESET_TOP_LEFT)
	quit.offset_left = 14
	quit.offset_top = 10
	quit.offset_right = 14 + NR_PRINCIPALE
	quit.offset_bottom = 10 + NR_PRINCIPALE
	quit.pressed.connect(func(): if not _leaving: get_tree().quit())
	add_child(quit)

	# 10/12/2026 (Stefano): il nome del giocatore, sotto EXIT. NR-UI-002: dentro la targhetta vuota del badge pilota
	# (NR-BTN-016), senza "DRIVER:"; non cliccabile (non c'e' una pagina del profilo).
	var badge := TextureRect.new()
	badge.texture = Neon.nr_button("016_driver")
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_TOP_LEFT)
	badge.offset_left = 14 + (NR_PRINCIPALE - NR_BADGE) * 0.5 + 6
	badge.offset_top = 10 + NR_PRINCIPALE + 2
	badge.offset_right = badge.offset_left + NR_BADGE
	badge.offset_bottom = badge.offset_top + NR_BADGE
	add_child(badge)
	var pilota := UiKit.label(18, Color.WHITE, 4)
	pilota.text = SaveGame.nome_giocatore(true).to_upper()
	pilota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pilota.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pilota.clip_text = true
	pilota.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pilota.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# the empty plate of the badge picture (share of the 512 px picture)
	UiKit.anchor(pilota, TARGHETTA.position.x, TARGHETTA.position.y, TARGHETTA.end.x, TARGHETTA.end.y)
	badge.add_child(pilota)
	# long names: the letters get smaller (down to 11) before the "..." appears
	var f: Font = pilota.get_theme_font("font")
	var fs := 18
	while fs > 11 and f.get_string_size(pilota.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > NR_BADGE * TARGHETTA.size.x - 6:
		fs -= 1
	pilota.add_theme_font_size_override("font_size", fs)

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
	_select_button = Neon.NeonButton.new().setup("SELECT", "confirm", Neon.GREEN, false, 32).con_immagine(null)
	_select_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_select_button.offset_left = -190
	_select_button.offset_right = 190
	_select_button.offset_top = 18
	_select_button.offset_bottom = 92
	_select_button.pressed.connect(_on_select)
	add_child(_select_button)

	_dealer_button = Neon.NeonButton.new().setup("DEALER", "dealer", Neon.CYAN, true, 26).con_immagine(Neon.nr_button("004_dealer"))
	_dealer_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dealer_button.offset_left = 18
	_dealer_button.offset_right = 18 + NR_PRINCIPALE
	_dealer_button.offset_top = -12 - NR_PRINCIPALE
	_dealer_button.offset_bottom = -12
	_dealer_button.pressed.connect(_open_dealer)
	add_child(_dealer_button)

	_go_button = Neon.NeonButton.new().setup("START RACE", "race_start", Neon.RED, true, 26).con_immagine(Neon.nr_button("005_start_race"))
	_go_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_go_button.offset_left = -18 - NR_PRINCIPALE
	_go_button.offset_right = -18
	_go_button.offset_top = -12 - NR_PRINCIPALE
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
	# 11/12/2026 (Stefano): WORLD MAP RACE SELECTION. The row of cards becomes the neon world map
	# with the 14 circuits (scripts/mappa_circuiti.gd); same unlocking, then the time of day as before.
	var mappa := MappaCircuiti.new()
	mappa.selezionato = Main.level
	mappa.visible = false
	mappa.scelto.connect(_vai_al_circuito)
	mappa.indietro.connect(func(): _mostra_circuiti(false))
	add_child(mappa)
	_barra_circuiti = mappa


func _stile_carta(acceso: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.0, 0.02, 0.96) if not acceso else Color(0.02, 0.06, 0.2, 0.98)
	s.border_color = BLU_ELETTRICO if not acceso else Color(0.35, 0.65, 1.0)
	s.set_border_width_all(3 if not acceso else 5)
	s.set_corner_radius_all(4)
	return s


func _aggiorna_mappa() -> void:
	if _mappa:
		_mappa.visible = _barra_circuiti.visible or (_barra_ore != null and _barra_ore.visible)


func _mostra_circuiti(si: bool) -> void:
	_barra_circuiti.visible = si
	_aggiorna_mappa.call_deferred()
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
var _carte_ore: Array = []       # [TastoOra] nell'ordine di Ora.ORE (NR-TOD: prima [PanelContainer, Label])
var _tasto_ruota: TastoOra
var _ruota_gira := false
var _cursore_ore := 4            # tastiera/pad: 0-3 le carte, 4 il tasto RANDOM
var _suono_tick: AudioStreamPlayer
var _suono_fine: AudioStreamPlayer
## NR-TOD (11/12/2026): i disegni della scelta dell'ora (assets/ui/time_of_day, tela 640x360, intestazione a parte)
const TOD := "res://assets/ui/time_of_day/NR-TOD-%s.png"
const TOD_FILE := {Ora.GIORNO: "001_Day", Ora.ALBA: "002_Dawn", Ora.TRAMONTO: "003_Sunset", Ora.NOTTE: "004_Night"}
const TOD_TITOLO_H := 44.0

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
		# NR-TOD: la carta accesa ha il contorno dorato; le altre si spengono come prima (la ruota resta la stessa)
		var carta: TastoOra = _carte_ore[i][0]
		carta.scelto = acceso
		carta.modulate = Color.WHITE if (acceso or quale < 0) else Color(0.42, 0.42, 0.5)


func _mostra_ore(si: bool) -> void:
	_aggiorna_mappa.call_deferred()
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
		# NR-TOD (11/12/2026, Stefano): l'intestazione disegnata NR-TOD-006 al posto della scritta TIME OF DAY
		var titolo := TextureRect.new()
		titolo.texture = load(TOD % "006_Header")
		titolo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		titolo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		titolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		titolo.position = Vector2(18, 4)
		titolo.size = Vector2(TOD_TITOLO_H * titolo.texture.get_width() / titolo.texture.get_height(), TOD_TITOLO_H)
		titolo.set("accessibility_name", "TIME OF DAY")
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
		fila.offset_left = 24; fila.offset_right = -24; fila.offset_top = 58; fila.offset_bottom = -16
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		fila.add_theme_constant_override("separation", 14)
		_barra_ore.add_child(fila)
		# NR-TOD: cinque pulsanti disegnati, uguali per misura e linea di base (DAY, DAWN, SUNSET, NIGHT, RANDOM),
		# sugli stessi comandi di prima; via le scritte sotto le foto (sono gia' nei disegni)
		for ora: String in Ora.ORE:
			# 9/12 (Stefano: "il giocatore deve poter scegliere direttamente l'ora cliccando la foto"; la ruota resta)
			var quale := _carte_ore.size()
			var carta := TastoOra.new(load(TOD % TOD_FILE[ora]), Ora.NOMI[ora])
			carta.pressed.connect(func(): _scegli_ora(quale))
			carta.mouse_entered.connect(func():
				if not _ruota_gira: _cursore_ore = quale; _evidenzia_cursore())
			fila.add_child(carta)
			_carte_ore.append([carta])
		_tasto_ruota = TastoOra.new(load(TOD % "005_Random"), "RANDOM")
		_tasto_ruota.pressed.connect(_gira_ruota)
		_tasto_ruota.mouse_entered.connect(func():
			if not _ruota_gira: _cursore_ore = 4; _evidenzia_cursore())
		fila.add_child(_tasto_ruota)
		var aiuto := Label.new(); aiuto.text = "PICK A PICTURE, OR SPIN THE WHEEL WITH RANDOM"
		aiuto.add_theme_font_override("font", HudGuida.font_spigoloso(true, false)); aiuto.add_theme_font_size_override("font_size", 18)
		aiuto.add_theme_color_override("font_color", Color(0.75, 0.8, 1.0))
		aiuto.add_theme_color_override("font_outline_color", Color.BLACK); aiuto.add_theme_constant_override("outline_size", 6)
		aiuto.position = Vector2(18 + TOD_TITOLO_H * 1285.0 / 179.0 + 22, 16)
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
	_tasto_ruota.scelto = _cursore_ore == 4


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
	# NR-UI-002: with the car chosen it is only the heading YOUR CAR (NR-BTN-002, not clickable, as before);
	# before the first choice SELECT / CONFIRM? stay as they were (the document has no picture for them)
	_select_button.immagine = Neon.nr_button("002_your_car") if on else null
	_select_button.solo_titolo = on
	_select_button.offset_left = -NR_PRINCIPALE * 0.5 if on else -190.0
	_select_button.offset_right = NR_PRINCIPALE * 0.5 if on else 190.0
	_select_button.offset_top = 10 if on else 18
	_select_button.offset_bottom = 10 + NR_PRINCIPALE if on else 92
	_select_button.queue_redraw()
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
	elif _barra_circuiti.visible and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		(_barra_circuiti as MappaCircuiti).scorri(-1 if event.is_action_pressed("ui_left") else 1)
	elif _barra_circuiti.visible and event.is_action_pressed("ui_accept"):
		(_barra_circuiti as MappaCircuiti).conferma()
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


## NR-TOD (11/12/2026, Stefano): un pulsante della scelta dell'ora. Il disegno resta com'e' (proporzioni intatte);
## mouse sopra: un po' piu' luminoso e 1.03; premuto: 0.97; scelto: un sottile contorno dorato che pulsa e segue la
## cornice smussata (disegnato sopra, il PNG non cambia). Scatta alla pressione del tasto, come le carte di prima.
class TastoOra extends TextureButton:
	const TELA := Vector2(640, 360)
	const ORO := Color(1.0, 0.8, 0.25)
	var scelto := false:
		set(v):
			scelto = v
			set_process(v)
			queue_redraw()
	var _vista := Rect2()      # la parte disegnata del PNG (senza i margini trasparenti), in pixel della tela
	var _tw: Tween
	var _t := 0.0

	func _init(tex: Texture2D, nome: String) -> void:
		texture_normal = tex
		ignore_texture_size = true
		stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		custom_minimum_size = Vector2(232, 130.5)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		focus_mode = Control.FOCUS_NONE          # tastiera e pad passano dal cursore della pagina, come prima
		action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		set("accessibility_name", nome)
		_vista = Rect2(tex.get_image().get_used_rect())
		set_process(false)
		mouse_entered.connect(_anima)
		mouse_exited.connect(_anima)
		button_down.connect(_anima)
		button_up.connect(_anima)
		resized.connect(func(): pivot_offset = size * 0.5)

	func _anima() -> void:
		var s := 0.97 if is_pressed() else (1.03 if is_hovered() else 1.0)
		if _tw: _tw.kill()
		_tw = create_tween().set_parallel()
		_tw.tween_property(self, "scale", Vector2(s, s), 0.12)
		_tw.tween_property(self, "self_modulate", Color(1.15, 1.15, 1.15) if is_hovered() else Color.WHITE, 0.12)

	func _process(d: float) -> void:
		_t += d
		queue_redraw()

	func _draw() -> void:
		if not scelto:
			return
		var k := minf(size.x / TELA.x, size.y / TELA.y)
		var o := (size - TELA * k) * 0.5
		var r := Rect2(o + _vista.position * k, _vista.size * k)
		r = r.grow(-r.size.y * 0.025)   # the soft glow around the metal frame stays outside
		var c := r.size.y * 0.13
		var p := PackedVector2Array([Vector2(r.position.x + c, r.position.y), Vector2(r.end.x - c, r.position.y),
				Vector2(r.end.x, r.position.y + c), Vector2(r.end.x, r.end.y - c), Vector2(r.end.x - c, r.end.y),
				Vector2(r.position.x + c, r.end.y), Vector2(r.position.x, r.end.y - c), Vector2(r.position.x, r.position.y + c),
				Vector2(r.position.x + c, r.position.y)])
		var a := 0.8 + 0.2 * sin(_t * 6.0)
		draw_polyline(p, Color(ORO, 0.18 * a), 9.0, true)
		draw_polyline(p, Color(ORO, 0.35 * a), 5.0, true)
		draw_polyline(p, Color(1.0, 0.92, 0.55, a), 2.0, true)

