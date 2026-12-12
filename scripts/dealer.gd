extends Control
## The dealer (v0.19, redone in v0.20 on Stefano's notes): the car turns on the platform of his
## showroom picture, big and right on its centre. Three sections, chosen with the tabs at the top:
## LE MIE AUTO (the cars owned: drive one, paint it, sell it if it isn't the last), IN VENDITA (the
## cars to buy) and TUNING (six parts, five stages each, as big cards scrolling sideways). The
## buttons are neon icons with marker-font captions (Neon). Everything is kept in SaveGame.
## Opened from the garage (menu.gd), GARAGE goes back.

const GARAGE_SCENE := "res://scenes/menu.tscn"
const DEALER_SCENE := "res://scenes/dealer.tscn"
const WORKSHOP_SCENE := "res://scenes/workshop.tscn"
## 11/12/2026 (Stefano): new pictures, and TUNING and PAINT move to a page of their own, the
## WORKSHOP (scenes/workshop.tscn, this same script with `officina` on). The dealer keeps MY CARS
## and FOR SALE; a button bottom right goes from one page to the other.
const DEALER_BG := "res://assets/ui/dealer_bg_1112.jpg"
const WORKSHOP_BG := "res://assets/ui/workshop_bg.jpg"
## Where the car stands in the background picture (pixels of the 1672 x 941 image): centre of
## the turntable's top (dealer) or of the floor in front of the door (workshop), and its width.
## The car is placed there whatever the shape of the screen.
const IMAGE_SIZE := Vector2(1672, 941)
const DEALER_PLATFORM := [Vector2(843, 700), 1260.0]
const WORKSHOP_PLATFORM := [Vector2(836, 772), 900.0]
var officina := false
var BACKGROUND := DEALER_BG
var PLATFORM_CENTER := Vector2(843, 700)
var PLATFORM_WIDTH := 1260.0
## Length of a car seen from the side, as a share of the platform width (v0.20: about twice v0.19).
const CAR_FILL := 0.85
## The camera looks down a little, like the picture (the platform is a flat ellipse).
const CAM_PITCH := 7.0
const CAM_FOV := 20.0

## The 15 paints (v0.20, Stefano: a choice of colours instead of RGB).
const PALETTE := [
	Color(0.95, 0.95, 0.95), Color(0.72, 0.74, 0.78), Color(0.32, 0.33, 0.36), Color(0.03, 0.03, 0.04),
	Color(0.85, 0.04, 0.04), Color(0.42, 0.02, 0.07), Color(1.0, 0.4, 0.02), Color(1.0, 0.82, 0.05),
	Color(0.45, 0.92, 0.08), Color(0.02, 0.32, 0.14), Color(0.0, 0.72, 0.72), Color(0.3, 0.62, 1.0),
	Color(0.04, 0.14, 0.72), Color(0.42, 0.08, 0.72), Color(1.0, 0.32, 0.68),
]
const PART_COLORS := [Neon.ORANGE, Neon.CYAN, Neon.RED, Neon.PINK, Neon.YELLOW, Neon.LIME]
## NR-UI-002 (11/12/2026, Stefano): the approved pictures on the same buttons (same signals and destinations).
## Sizes on the 720-row screen: main buttons and tabs (a bit above the document's starting values, for the lettering).
const NR_PRINCIPALE := 112.0
const NR_TAB := 96.0

var _all: Array = []
## Cars of the section on show, and the one on the platform.
var _list: Array = []
var _index := 0
var _mode := "mine"
var _money_label: Label
var _rep_label: Label
var _name: Label
var _info: Label
var _status: Label
var _toast: Label
var _toast_t := 0.0
var _tabs := {}
var _back_button: Neon.NeonButton
var _paint_button: Neon.NeonButton
var _tune_button: Neon.NeonButton
var _action: Neon.NeonButton
var _sell: Neon.NeonButton
var _sell_armed := 0.0
var _arrows: Array[Button] = []
var _color_panel: PanelContainer
var _swatches: Array[Neon.Swatch] = []
var _tune_box: Control
var _tune_card: PanelContainer
var _tune_icon: Neon.NeonIcon
var _tune_title: Label
var _tune_what: Label
var _tune_dots: Array[UiKit.Icon] = []
var _tune_buy: Neon.NeonButton
var _tune_page: Label
## The part shown on the tuning card (index in Tuning.PARTS).
var _part := 0
var _paint_mats: Array[Material] = []
var _view: SubViewportContainer
var _stage: Node3D
var _cam: Camera3D
var _preview: Node3D
var _car_length := 4.5
var _car_width := 1.8
var _floor_mat: ShaderMaterial
var _mirror: Node3D
var _pending: Array[String] = []
var _loaded := {}
## The car stands still, almost side on with the nose a little towards the player (v0.20.4,
## Stefano); a finger or the mouse dragged sideways turns it.
const VIEW_ANGLE := 1.9
var _turn := VIEW_ANGLE
var _car_arrows: Array[Button] = []
var _leaving := false


func _ready() -> void:
	preload("res://scripts/stile_b2.gd").install(get_tree())   # Tropical Race: stile B2 (4/12)
	DisplayServer.screen_set_keep_on(true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_viewport().disable_3d = true
	if officina:
		BACKGROUND = WORKSHOP_BG
		PLATFORM_CENTER = WORKSHOP_PLATFORM[0]
		PLATFORM_WIDTH = WORKSHOP_PLATFORM[1]
	SaveGame.load_game()
	# Every car of the project is on sale (v0.28), read from disk only when it is on show.
	_all = CarCatalog.available(CarCatalog.shop())

	var bg := TextureRect.new()
	bg.texture = load(BACKGROUND)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# The car's 3D window covers the whole screen, so a big car is never cut.
	var win := UiKit.car_window(self)
	_view = win[0]
	UiKit.anchor(_view, 0, 0, 1, 1)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = win[1]
	_cam = win[2]
	_cam.fov = CAM_FOV
	resized.connect(_place_camera)
	_build_floor()
	_status = UiKit.label(28)
	_status.text = "Loading the car..."
	_status.set_anchors_preset(Control.PRESET_FULL_RECT)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_status)

	_build_header()
	_build_bottom()
	_build_color_panel()
	_build_tune_card()

	var start_mode := "tune" if officina else "mine"
	var show := SaveGame.car
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--dealercar="):
			show = a.substr(12)  # test aid: open on this car
		if a.begins_with("--tab="):
			start_mode = a.substr(6)  # test aid: mine, shop or tune
		if a == "--panel=tune":
			start_mode = "tune"
		if a.begins_with("--part="):
			_part = int(a.substr(7))  # test aid: tuning card shown
	_set_mode(start_mode, show)

	for a in args:
		if a.begins_with("--dealershot="):
			# Test aid: picture of the dealer (--panel=color opens the paints).
			if args.has("--panel=color"):
				_open_colors()
			if args.has("--sell"):
				_on_sell()
			await get_tree().create_timer(5.0).timeout
			get_viewport().get_texture().get_image().save_png(a.substr(13))
			get_tree().quit()


# ---------- Layout ----------

func _build_header() -> void:
	_back_button = Neon.NeonButton.new().setup("GARAGE", "garage", Neon.CYAN, true, 24).con_immagine(Neon.nr_button("003_garage"))
	_back_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_back_button.offset_left = 14
	_back_button.offset_top = 10
	_back_button.offset_right = 14 + NR_PRINCIPALE
	_back_button.offset_bottom = 10 + NR_PRINCIPALE
	_back_button.pressed.connect(_back)
	add_child(_back_button)

	var labels := UiKit.money_and_rep(self)
	_money_label = labels[0]
	_rep_label = labels[1]

	var head := VBoxContainer.new()
	UiKit.anchor(head, 0.18, 0.0, 0.82, 0.0)
	head.offset_top = 4
	head.offset_bottom = 96
	head.add_theme_constant_override("separation", -6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(head)
	_name = Neon.label(40, UiKit.GOLD, 10)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(_name)
	_info = UiKit.label(22, Color(0.95, 0.93, 0.88))
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(_info)

	# The three sections (v0.20, Stefano).
	var tabs := HBoxContainer.new()
	UiKit.anchor(tabs, 0.5, 0.0, 0.5, 0.0)
	tabs.offset_left = -340
	tabs.offset_right = 340
	tabs.offset_top = 100
	tabs.offset_bottom = 100 + NR_TAB
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 18)
	add_child(tabs)
	var sezioni := [["tune", "TUNING", Neon.LIME, "tuning", "015_tuning"], ["paint", "PAINT", Neon.PINK, "paint", "008_paint"]] if officina \
			else [["mine", "MY CARS", Neon.CYAN, "my_cars", "013_my_cars"], ["shop", "FOR SALE", Neon.YELLOW, "for_sale", "006_for_sale"]]
	for t in sezioni:
		var b := Neon.NeonButton.new().setup(t[1], t[3], t[2], false, 22).con_immagine(Neon.nr_button(t[4]))
		b.custom_minimum_size = Vector2(NR_TAB, NR_TAB)   # square: the click area is the picture
		b.pressed.connect(_on_tab.bind(t[0]))
		tabs.add_child(b)
		_tabs[t[0]] = b

	for dir in [-1, 1]:
		var b := UiKit.ArrowButton.new()
		b.dir = dir
		var x := 0.07 if dir < 0 else 0.93
		UiKit.anchor(b, x, 0.5, x, 0.5)
		b.offset_left = -45
		b.offset_right = 45
		b.offset_top = -50
		b.offset_bottom = 50
		b.pressed.connect(_step.bind(dir))
		add_child(b)
		_arrows.append(b)

	# In TUNING the big arrows would sit under the card: small ones beside the name instead, to
	# change car without leaving the section.
	for dir in [-1, 1]:
		var b := UiKit.ArrowButton.new()
		b.dir = dir
		UiKit.anchor(b, 0.5, 0.0, 0.5, 0.0)
		b.offset_left = -300 if dir < 0 else 240
		b.offset_right = -240 if dir < 0 else 300
		b.offset_top = 6
		b.offset_bottom = 66
		b.pressed.connect(_step.bind(dir))
		b.visible = false
		add_child(b)
		_car_arrows.append(b)

	_toast = Neon.label(34, Color.WHITE, 12)
	_toast.set_anchors_preset(Control.PRESET_CENTER)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.offset_left = -500
	_toast.offset_right = 500
	_toast.offset_top = -150
	_toast.offset_bottom = -100
	_toast.visible = false
	add_child(_toast)


## VERNICIATURA bottom left, the main button (drive / buy / buy a new one) in the middle with
## VENDI beside it, TUNING bottom right.
func _build_bottom() -> void:
	_paint_button = Neon.NeonButton.new().setup("PAINT", "paint", Neon.PINK, true, 21)
	_paint_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_paint_button.offset_left = 18
	_paint_button.offset_right = 178
	_paint_button.offset_top = -158
	_paint_button.offset_bottom = -14
	_paint_button.pressed.connect(_open_colors)
	add_child(_paint_button)

	# From the dealer to the workshop and back (11/12/2026).
	_tune_button = Neon.NeonButton.new().setup("DEALER" if officina else "WORKSHOP", "shop" if officina else "tuning", Neon.YELLOW if officina else Neon.LIME, true, 22) \
			.con_immagine(Neon.nr_button("004_dealer" if officina else "007_workshop"))
	_tune_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_tune_button.offset_left = -18 - NR_PRINCIPALE
	_tune_button.offset_right = -18
	_tune_button.offset_top = -14 - NR_PRINCIPALE
	_tune_button.offset_bottom = -14
	_tune_button.pressed.connect(func(): _back(DEALER_SCENE if officina else WORKSHOP_SCENE))
	if officina:
		# bottom right is the tuning card's place: the way back to the dealer goes bottom left
		_tune_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		_tune_button.offset_left = 14
		_tune_button.offset_right = 14 + NR_PRINCIPALE
	add_child(_tune_button)

	_action = Neon.NeonButton.new().setup("", "key", Neon.GREEN, false, 28).con_immagine(null)
	_action.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_action.offset_left = -200
	_action.offset_right = 200
	_action.offset_top = -92
	_action.offset_bottom = -18
	_action.pressed.connect(_on_action)
	add_child(_action)

	_sell = Neon.NeonButton.new().setup("SELL", "wallet", Neon.RED, false, 22)
	_sell.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_sell.offset_left = 214
	_sell.offset_right = 444
	_sell.offset_top = -84
	_sell.offset_bottom = -26
	_sell.pressed.connect(_on_sell)
	add_child(_sell)


## The 15 paints in three rows, ORIGINALE (the car's own colours) and OK.
func _build_color_panel() -> void:
	_color_panel = PanelContainer.new()
	_color_panel.add_theme_stylebox_override("panel", Neon.plate(Neon.PINK, 18, 10, 0.85))
	UiKit.anchor(_color_panel, 0.0, 0.0, 0.0, 0.0)
	_color_panel.offset_left = 18
	_color_panel.offset_top = 168
	_color_panel.offset_right = 410
	_color_panel.visible = false
	add_child(_color_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_color_panel.add_child(box)
	var t := Neon.label(30, Neon.PINK, 8)
	t.text = "PAINT"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for c in PALETTE:
		var s := Neon.Swatch.new()
		s.color = c
		s.custom_minimum_size = Vector2(66, 66)
		s.pressed.connect(_pick_color.bind(c))
		grid.add_child(s)
		_swatches.append(s)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var reset := Neon.NeonButton.new().setup("ORIGINAL", "reset", Neon.CYAN, false, 20)
	reset.custom_minimum_size = Vector2(0, 52)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(_reset_color)
	row.add_child(reset)
	var ok := Neon.NeonButton.new().setup("OK", "confirm", Neon.GREEN, false, 22)
	ok.custom_minimum_size = Vector2(110, 52)
	ok.pressed.connect(_close_colors)
	row.add_child(ok)


## TUNING as a catalogue (v0.21, Stefano): one card at the bottom right, the arrows beside it turn
## to the next part. The card: icon, name, what it does, the five stage dots, the price of the
## next stage and which page it is.
func _build_tune_card() -> void:
	_tune_box = Control.new()
	UiKit.anchor(_tune_box, 1.0, 1.0, 1.0, 1.0)
	_tune_box.offset_left = -470
	_tune_box.offset_right = -10
	_tune_box.offset_top = -372
	_tune_box.offset_bottom = -12
	_tune_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tune_box.visible = false
	add_child(_tune_box)
	_tune_card = PanelContainer.new()
	UiKit.anchor(_tune_card, 0.0, 0.0, 1.0, 1.0)
	_tune_card.offset_left = 62
	_tune_card.offset_right = -62
	_tune_box.add_child(_tune_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_tune_card.add_child(box)
	_tune_icon = Neon.NeonIcon.new()
	_tune_icon.custom_minimum_size = Vector2(0, 92)
	box.add_child(_tune_icon)
	_tune_title = Neon.label(30, Color.WHITE, 7)
	_tune_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_tune_title)
	_tune_what = UiKit.label(16, Color(0.92, 0.92, 0.92), 4)
	_tune_what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tune_what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tune_what.custom_minimum_size = Vector2(300, 42)
	box.add_child(_tune_what)
	var dots_row := HBoxContainer.new()
	dots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dots_row.add_theme_constant_override("separation", 6)
	box.add_child(dots_row)
	for k in Tuning.LEVELS:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dots_row.add_child(cell)
		var d := UiKit.Icon.new()
		d.kind = "dot"
		d.custom_minimum_size = Vector2(50, 26)
		cell.add_child(d)
		var l := UiKit.label(13, Color(0.88, 0.88, 0.88), 3)
		l.text = "stage %d" % (k + 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(l)
		_tune_dots.append(d)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	box.add_child(spacer)
	_tune_buy = Neon.NeonButton.new().setup("", "garage_upgrade", Color.WHITE, false, 21)
	_tune_buy.custom_minimum_size = Vector2(0, 54)
	_tune_buy.pressed.connect(func(): _buy_part(_part))
	box.add_child(_tune_buy)
	_tune_page = UiKit.label(15, Color(0.85, 0.85, 0.85), 4)
	_tune_page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_tune_page)
	for dir in [-1, 1]:
		var b := UiKit.ArrowButton.new()
		b.dir = dir
		var x := 0.0 if dir < 0 else 1.0
		UiKit.anchor(b, x, 0.5, x, 0.5)
		b.offset_left = 0 if dir < 0 else -60
		b.offset_right = 60 if dir < 0 else 0
		b.offset_top = -45
		b.offset_bottom = 45
		b.pressed.connect(_turn_page.bind(dir))
		_tune_box.add_child(b)


func _turn_page(dir: int) -> void:
	_part = posmod(_part + dir, Tuning.PARTS.size())
	_refresh()


# ---------- Sections ----------

func _on_tab(mode: String) -> void:
	if mode == "paint" and _mode == "paint" and not _leaving:
		_open_colors()
		return
	if _leaving or mode == _mode:
		return
	_set_mode(mode, _id() if not _list.is_empty() else SaveGame.car)


## Shows a section, on car `show` when it is in it (else on the car in use, else the first).
func _set_mode(mode: String, show := "") -> void:
	_mode = mode
	_close_colors()
	_list = []
	for entry in _all:
		var mine := SaveGame.owned.has(entry["id"])
		if mine == (mode != "shop"):
			_list.append(entry)
	_index = 0
	for want in [show, SaveGame.car]:
		var found := false
		for i in _list.size():
			if _list[i]["id"] == want:
				_index = i
				found = true
				break
		if found:
			break
	for k in _tabs:
		_tabs[k].active = k == mode
		_tabs[k].queue_redraw()
	_tune_box.visible = mode == "tune"
	_show_car()
	if mode == "paint":
		_open_colors()


# ---------- Showing a car ----------

func _id() -> String:
	return _list[_index]["id"] if not _list.is_empty() else ""


func _owned() -> bool:
	return SaveGame.owned.has(_id())


func _step(dir: int) -> void:
	if _leaving or _list.size() < 2:
		return
	_close_colors()
	_index = posmod(_index + dir, _list.size())
	_turn = VIEW_ANGLE
	_show_car()
	if _mode == "paint":
		_open_colors()


func _show_car() -> void:
	_refresh()
	if _list.is_empty():
		if _preview:
			_preview.queue_free()
			_preview = null
		_name.text = ""
		_info.text = ""
		_status.text = "You already own every car!"
		_status.visible = true
		return
	var entry: Dictionary = _list[_index]
	var id := _id()
	_name.text = entry["name"]
	var drive := {"RWD": "Rear-wheel drive", "FWD": "Front-wheel drive", "AWD": "All-wheel drive"}
	_info.text = "%d / %d   ·   %d km/h   ·   %s" % [_index + 1, _list.size(), CarCatalog.top_speed(id), drive[CarCatalog.drivetrain(id)]]
	if _mode == "tune":
		_info.text = "Stages fitted: %d / %d" % [Tuning.points(id), Tuning.PARTS.size() * Tuning.LEVELS]
	var path := _model_file(entry)
	if _loaded.has(path) or ResourceLoader.has_cached(path):
		_build_preview()
		return
	if _preview:
		_preview.visible = false
	_status.text = "Loading the car..."
	_status.visible = true
	if not _pending.has(path):
		_pending.append(path)
		ResourceLoader.load_threaded_request(path)


## Buttons, prices and money after any change.
func _refresh() -> void:
	var id := _id()
	var owned := _owned()
	_money_label.text = UiKit.thousands(SaveGame.money)
	_rep_label.text = UiKit.thousands(SaveGame.reputation)
	var tune := _mode == "tune"
	for b in _arrows:
		b.visible = not officina and _list.size() > 1 and not _color_panel.visible
	for b in _car_arrows:
		b.visible = officina and _list.size() > 1
	_paint_button.visible = false   # painting is in the workshop now (PAINT tab)
	_tune_button.visible = true
	_action.visible = not officina and id != ""
	_sell.visible = _mode == "mine" and owned and SaveGame.owned.size() > 1
	_sell_armed = 0.0
	if _sell.visible:
		_sell.set_caption("SELL  %s $" % UiKit.thousands(Tuning.sale_value(id)))
	_action.disabled = false
	if _mode == "shop" and id != "":
		var price := CarCatalog.price(id)
		_action.icon_kind = "shop"
		_action.set_caption("BUY  %s $" % UiKit.thousands(price), Neon.YELLOW)
		_action.disabled = SaveGame.money < price
	elif id == SaveGame.car:
		# Stefano: on the car in use the button becomes "buy a new one".
		_action.icon_kind = "for_sale"
		_action.set_caption("BUY A NEW ONE", Neon.YELLOW)
	else:
		_action.icon_kind = "switch_car"
		_action.set_caption("DRIVE THIS ONE", Neon.GREEN)
	# NR-UI-002: BUY A NEW ONE is the approved picture NR-BTN-014 (same action: opens FOR SALE); BUY ... $ and
	# DRIVE THIS ONE have no picture in the document and stay as they were
	var nuova := _mode != "shop" and id != "" and id == SaveGame.car
	_action.immagine = Neon.nr_button("014_buy_new") if nuova else null
	_action.offset_left = -NR_PRINCIPALE * 0.5 if nuova else -200.0
	_action.offset_right = NR_PRINCIPALE * 0.5 if nuova else 200.0
	_action.offset_top = -12 - NR_PRINCIPALE if nuova else -92.0
	_action.offset_bottom = -12 if nuova else -18.0
	_action.queue_redraw()
	if tune and id != "":
		var lv := SaveGame.levels_of(id)
		var col: Color = PART_COLORS[_part]
		_tune_card.add_theme_stylebox_override("panel", Neon.plate(col, 22, 8, 0.6))
		_tune_icon.kind = Neon.PART_ICONS[_part]
		_tune_icon.neon = col
		_tune_icon.queue_redraw()
		_tune_title.text = Tuning.PARTS[_part].to_upper()
		_tune_title.add_theme_color_override("font_color", col)
		_tune_what.text = Tuning.describe(_part)
		for k in Tuning.LEVELS:
			_tune_dots[k].kind = "dot_on" if k < lv[_part] else "dot"
			_tune_dots[k].queue_redraw()
		_tune_buy.neon = col
		if lv[_part] >= Tuning.LEVELS:
			_tune_buy.set_caption("MAX")
			_tune_buy.disabled = true
		else:
			var cost := Tuning.cost(id, _part, lv[_part] + 1)
			_tune_buy.set_caption("STAGE %d · %s $" % [lv[_part] + 1, UiKit.thousands(cost)])
			_tune_buy.disabled = SaveGame.money < cost
		_tune_page.text = "%d / %d" % [_part + 1, Tuning.PARTS.size()]


func _model_file(entry: Dictionary) -> String:
	var baked := CarModel.baked_path(entry["id"])
	return baked if ResourceLoader.exists(baked) else CarCatalog.model_path(entry)


func _build_preview() -> void:
	_status.visible = false
	if _preview:
		_preview.queue_free()
	var id := _id()
	_preview = CarModel.build(Color(0, 0, 0, 0), id)
	_paint_mats.clear()
	if _owned():
		_paint_mats = CarModel.paint_model(_preview, id, SaveGame.color_of(id))
	_stage.add_child(_preview)
	_preview.rotation.y = _turn
	# Size of the car and how low it goes: it is lowered so the tyres touch the platform.
	var box := AABB()
	var first := true
	for mi in _preview.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = CarModel._xf_in(mi, _preview) * (mi as MeshInstance3D).get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	_car_length = maxf(4.5, maxf(absf(box.position.z), absf(box.end.z)) * 2.0)
	var width := maxf(1.7, maxf(absf(box.position.x), absf(box.end.x)) * 2.0)
	_preview.position.y = -box.position.y if not first else 0.0
	_car_width = width
	_floor_mat.set_shader_parameter("car_half", Vector2(width * 0.5, _car_length * 0.5))
	# The car upside down under the floor: the glossy floor shows it as a reflection.
	if _mirror:
		_mirror.queue_free()
	_mirror = Node3D.new()
	_mirror.scale = Vector3(1, -1, 1)
	var copy := _preview.duplicate() as Node3D
	copy.rotation = Vector3.ZERO
	_mirror.add_child(copy)
	_stage.add_child(_mirror)
	_place_camera()


## The showroom floor in 3D (v0.20.2, Stefano chose it): a flat floor at the height of the
## platform that shows, pixel for pixel, the same picture that is behind it, so it can't be seen
## as a separate thing. Being real 3D, it takes the car's shadow from a light coming from the open
## door, a soft darker patch under the car, and the reflection of the car on the shiny floor.
const FLOOR_SHADER := """
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, depth_draw_opaque;
uniform sampler2D photo : source_color, filter_linear;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform float shadow_strength = 0.65;
uniform float contact_strength = 0.6;
uniform float reflection = 0.16;
uniform float car_turn = 0.0;
uniform vec2 car_half = vec2(0.9, 2.3);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 col = texture(photo, SCREEN_UV * uv_scale + uv_offset).rgb;
	// Soft dark patch under the car, turned with it.
	float c = cos(car_turn), s = sin(car_turn);
	vec2 p = vec2(c * world.x - s * world.z, s * world.x + c * world.z) / car_half;
	float d = length(p * vec2(0.92, 1.0));
	// The reflection only close to the car, fading away.
	vec4 refl = texture(screen, SCREEN_UV);
	col = mix(col, refl.rgb, reflection * refl.a * (1.0 - smoothstep(0.9, 1.7, d)));
	col *= mix(1.0 - contact_strength, 1.0, smoothstep(0.55, 1.35, d));
	ALBEDO = col;
	ALPHA = 1.0;
}

void light() {
	DIFFUSE_LIGHT += vec3(mix(1.0 - shadow_strength, 1.0, ATTENUATION));
}
"""


func _build_floor() -> void:
	# The lights of the car window light only the car (layer 1); the floor (layer 2) gets only the
	# light that makes the shadow.
	for n in _stage.get_children():
		if n is DirectionalLight3D:
			(n as DirectionalLight3D).light_cull_mask = 1
		if n is WorldEnvironment:
			# Colours of the floor must stay exactly those of the picture.
			(n as WorldEnvironment).environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var sun := DirectionalLight3D.new()
	# From the open door behind the platform, high: the shadow falls towards the viewer.
	sun.rotation_degrees = Vector3(-42, 155, 0)
	sun.light_energy = 0.35
	sun.light_color = Color(1, 0.95, 0.88)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.5
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 30.0
	_stage.add_child(sun)
	var shader := Shader.new()
	shader.code = FLOOR_SHADER
	_floor_mat = ShaderMaterial.new()
	_floor_mat.shader = shader
	_floor_mat.set_shader_parameter("photo", load(BACKGROUND))
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(18, 18)
	floor.mesh = plane
	floor.material_override = _floor_mat
	floor.layers = 2
	floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage.add_child(floor)


## Puts the camera so the car stands on the centre of the platform of the picture, as long as
## the platform is wide (CAR_FILL), on any screen: the picture covers the screen keeping its
## shape, so the platform's place on screen comes from the same scale and crop. In TUNING the
## car stays as it is and the card goes over it (Stefano, v0.20.3).
func _place_camera() -> void:
	if not _cam:
		return
	var screen := size
	if screen.y <= 0.0:
		return
	var s := maxf(screen.x / IMAGE_SIZE.x, screen.y / IMAGE_SIZE.y)
	var crop := (screen - IMAGE_SIZE * s) * 0.5
	var at := crop + PLATFORM_CENTER * s
	var length_px := PLATFORM_WIDTH * s * CAR_FILL
	var f := screen.y * 0.5 / tan(deg_to_rad(CAM_FOV * 0.5))
	var dist := _car_length * f / length_px
	var pitch := deg_to_rad(CAM_PITCH)
	_cam.position = Vector3(0, dist * sin(pitch), dist * cos(pitch))
	_cam.look_at(Vector3.ZERO, Vector3.UP)
	_cam.h_offset = -(at.x - screen.x * 0.5) * dist / f
	_cam.v_offset = (at.y - screen.y * 0.5) * dist / f
	_cam.far = dist * 4.0 + 50.0
	# The floor shows the picture where the picture is: screen point -> picture point.
	_floor_mat.set_shader_parameter("uv_scale", screen / (IMAGE_SIZE * s))
	_floor_mat.set_shader_parameter("uv_offset", -crop / (IMAGE_SIZE * s))


func _process(delta: float) -> void:
	for path in _pending.duplicate():
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_pending.erase(path)
		var res := ResourceLoader.load_threaded_get(path)
		_loaded[path] = res
		if res and not _list.is_empty() and _model_file(_list[_index]) == path and not _leaving:
			_build_preview()
	# Read the next and the previous car in the background; forget the others (little RAM).
	if _pending.is_empty() and not _leaving and not _list.is_empty():
		for step in [1, -1]:
			var next := _model_file(_list[posmod(_index + step, _list.size())])
			if not _loaded.has(next):
				_pending.append(next)
				ResourceLoader.load_threaded_request(next)
				break
		if _loaded.size() > 4:
			var keep := {}
			for step in [-1, 0, 1]:
				keep[_model_file(_list[posmod(_index + step, _list.size())])] = true
			for path in _loaded.keys():
				if not keep.has(path):
					_loaded.erase(path)
					CarModel.forget(CarCatalog.model_path(CarCatalog.find(path.get_file().get_basename())))
	if _preview:
		_preview.rotation.y = _turn
	if _mirror:
		_mirror.rotation.y = _turn
	_floor_mat.set_shader_parameter("car_turn", _turn)
	if _toast_t > 0.0:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t / 0.5, 0.0, 1.0)
		_toast.visible = _toast_t > 0.0
	if _sell_armed > 0.0:
		_sell_armed -= delta
		if _sell_armed <= 0.0:
			_refresh()


func _say(text: String, seconds := 2.5) -> void:
	_toast.text = text
	_toast.visible = true
	_toast.modulate.a = 1.0
	_toast_t = seconds


# ---------- Buying, selling, colour, tuning ----------

func _on_action() -> void:
	var id := _id()
	if id == "":
		return
	if _mode == "shop":
		var price := CarCatalog.price(id)
		if SaveGame.money < price:
			return
		SaveGame.money -= price
		SaveGame.owned.append(id)
		SaveGame.car = id
		SaveGame.save_game()
		_say("%s is yours!" % _list[_index]["name"])
		_set_mode("mine", id)
	elif id == SaveGame.car:
		_set_mode("shop")
	else:
		SaveGame.car = id
		SaveGame.save_game()
		_say("Now driving the %s" % _list[_index]["name"])
		_refresh()


## First tap asks to confirm (the button shows the money), the second sells.
func _on_sell() -> void:
	var id := _id()
	if not _sell.visible or id == "":
		return
	if _sell_armed <= 0.0:
		_sell_armed = 3.0
		_sell.set_caption("SURE? +%s $" % UiKit.thousands(Tuning.sale_value(id)))
		return
	var car_name: String = _list[_index]["name"]
	var got := SaveGame.sell(id)
	if got > 0:
		_say("%s sold: +%s $" % [car_name, UiKit.thousands(got)])
		_set_mode("mine", SaveGame.car)


func _open_colors() -> void:
	if not _owned() or _mode != "paint":
		return
	_color_panel.visible = true
	_sync_swatches()
	_refresh()


func _close_colors() -> void:
	if _color_panel and _color_panel.visible:
		SaveGame.save_game()
		_color_panel.visible = false
		_refresh()


func _sync_swatches() -> void:
	var c := SaveGame.color_of(_id())
	for s in _swatches:
		s.chosen = c.a > 0.0 and s.color.is_equal_approx(Color(c.r, c.g, c.b))
		s.queue_redraw()


func _pick_color(c: Color) -> void:
	SaveGame.colors[_id()] = c
	if _paint_mats.is_empty() and _preview:
		_paint_mats = CarModel.paint_model(_preview, _id(), c)
	for m in _paint_mats:
		CarModel.set_paint(m, c)
	_sync_swatches()


func _reset_color() -> void:
	SaveGame.colors.erase(_id())
	SaveGame.save_game()
	_build_preview()
	_sync_swatches()


func _buy_part(part: int) -> void:
	var id := _id()
	var lv := SaveGame.levels_of(id)
	if lv[part] >= Tuning.LEVELS:
		return
	var cost := Tuning.cost(id, part, lv[part] + 1)
	if SaveGame.money < cost:
		return
	SaveGame.money -= cost
	lv[part] += 1
	SaveGame.tuning[id] = lv
	SaveGame.save_game()
	_say("%s: stage %d" % [Tuning.PARTS[part], lv[part]])
	_refresh()
	_info.text = "Stages fitted: %d / %d" % [Tuning.points(id), Tuning.PARTS.size() * Tuning.LEVELS]


## Dragging on the screen (not on a button) turns the car.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		_turn += (event as InputEventScreenDrag).relative.x * 0.012
	elif event.is_action_pressed("ui_left"):
		_step(-1)
	elif event.is_action_pressed("ui_right"):
		_step(1)


# ---------- Leaving ----------

func _back(scene := GARAGE_SCENE) -> void:
	if _leaving:
		return
	_leaving = true
	SaveGame.save_game()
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
