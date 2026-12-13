extends Node
## Test aid (11/12/2026, NR-UI-002): drives the garage, the dealer and the workshop by code on a TEST save
## (never the real one) and checks that buttons, tabs, purchases, tuning, paint and saving work as before.
## Use: Godot.exe --path <project> res://tools/prova_negozi.tscn -- --partita=user://prova-negozi.cfg --out=<dir>
var out := "user://"
var errori := 0


func _ok(cosa: String, vero: bool) -> void:
	if not vero: errori += 1
	print("[negozi] %s %s" % ["OK  " if vero else "FAIL", cosa])


func _foto(nome: String) -> void:
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, nome])
	await get_tree().process_frame
	await get_tree().process_frame


func _ready() -> void:
	var lungo := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a == "--nome-lungo": lungo = true
	SaveGame._scegli_file()
	if not SaveGame.file.begins_with("user://prova"):
		print("[negozi] --partita=user://prova-....cfg is needed: the real save is not touched"); get_tree().quit(); return
	# a known start: the first starting car, 2000 $
	SaveGame.car = CarCatalog.STARTER[0]
	SaveGame.owned = [SaveGame.car]
	SaveGame.money = 2000
	SaveGame.tuning = {}
	SaveGame.colors = {}
	SaveGame.player_name = "Maximilian Alexander Longname" if lungo else "Ste Pax"
	SaveGame.save_game()
	SaveGame._loaded = true

	# ---------------- GARAGE
	var g: Control = load("res://scenes/menu.tscn").instantiate()
	add_child(g)
	await get_tree().create_timer(0.5).timeout
	var testi := []
	for n in g.find_children("*", "Label", true, false): testi.append((n as Label).text)
	_ok("garage: no DRIVER: lettering", not testi.any(func(t): return String(t).begins_with("DRIVER")))
	_ok("garage: nickname in the badge (%s)" % SaveGame.nome_giocatore(true).to_upper(), testi.has(SaveGame.nome_giocatore(true).to_upper()))
	_ok("garage: YOUR CAR is image 002 and cannot be clicked", g._select_button.immagine != null and g._select_button.disabled)
	_ok("garage: DEALER connected", g._dealer_button.pressed.get_connections().size() > 0 and g._dealer_button.immagine != null)
	_ok("garage: START RACE connected", g._go_button.pressed.get_connections().size() > 0 and g._go_button.immagine != null)
	_ok("garage: car arrows 009/010", g._arrows.size() == 2)
	await _foto("prova_garage%s" % ("_nome_lungo" if lungo else ""))
	if lungo:
		get_tree().quit(); return
	g.queue_free()

	# ---------------- DEALER
	var d: Control = load("res://scenes/dealer.tscn").instantiate()
	add_child(d)
	await get_tree().create_timer(0.8).timeout
	_ok("dealer: starts on MY CARS, tab highlighted", d._mode == "mine" and d._tabs["mine"].active and not d._tabs["shop"].active)
	_ok("dealer: on the car in use the button is BUY A NEW ONE (014)", d._action.immagine != null and d._action.caption == "BUY A NEW ONE")
	d._action.pressed.emit()
	await get_tree().process_frame
	_ok("dealer: BUY A NEW ONE opens FOR SALE", d._mode == "shop" and d._tabs["shop"].active)
	_ok("dealer: in FOR SALE the button stays BUY ... $ (without image)", d._action.immagine == null and d._action.caption.begins_with("BUY "))
	# not enough money
	SaveGame.money = 100
	d._refresh()
	var prima := SaveGame.owned.size()
	_ok("dealer: not enough money -> BUY disabled", d._action.disabled)
	d._on_action()
	_ok("dealer: purchase refused (money and cars unchanged)", SaveGame.money == 100 and SaveGame.owned.size() == prima)
	# enough money
	SaveGame.money = 999999
	d._refresh()
	var id: String = d._id()
	var prezzo := CarCatalog.price(id)
	d._action.pressed.emit()
	await get_tree().process_frame
	_ok("dealer: valid purchase (-%d $, new car in use)" % prezzo, SaveGame.money == 999999 - prezzo and SaveGame.owned.has(id) and SaveGame.car == id and d._mode == "mine")
	var i0: int = d._index
	d._arrows[1].pressed.emit()
	_ok("dealer: arrow 010 changes car", d._index != i0)
	d._arrows[0].pressed.emit()
	_ok("dealer: arrow 009 goes back", d._index == i0)
	_ok("dealer: WORKSHOP connected (007)", d._tune_button.pressed.get_connections().size() > 0 and d._tune_button.immagine != null)
	_ok("dealer: GARAGE connected (003)", d._back_button.pressed.get_connections().size() > 0 and d._back_button.immagine != null)
	await _foto("prova_dealer")
	d.queue_free()
	await get_tree().process_frame

	# ---------------- WORKSHOP
	var w: Control = load("res://scenes/workshop.tscn").instantiate()
	add_child(w)
	await get_tree().create_timer(0.8).timeout
	_ok("workshop: starts on TUNING, tab highlighted", w._mode == "tune" and w._tabs["tune"].active)
	w._part = 0
	w._turn_page(-1)
	_ok("workshop: back arrow from the first part goes to the last (wraps as before)", w._part == Tuning.PARTS.size() - 1)
	w._turn_page(1)
	_ok("workshop: and forward goes back to the first", w._part == 0)
	var auto: String = w._id()
	SaveGame.money = 0
	w._refresh()
	_ok("workshop: without money the upgrade cannot be clicked", w._tune_buy.disabled)
	w._buy_part(0)
	_ok("workshop: without money no purchase", SaveGame.levels_of(auto)[0] == 0)
	SaveGame.money = 999999
	w._refresh()
	for k in 5:
		w._tune_buy.pressed.emit()
	_ok("workshop: 5 stages bought, maximum stage", SaveGame.levels_of(auto)[0] == Tuning.LEVELS and w._tune_buy.disabled and w._tune_buy.caption == "MAX")
	var soldi := SaveGame.money
	w._buy_part(0)
	_ok("workshop: beyond the maximum nothing", SaveGame.money == soldi)
	_ok("workshop: stage counter (%s)" % w._info.text, w._info.text == "Stages fitted: %d / %d" % [Tuning.LEVELS, Tuning.PARTS.size() * Tuning.LEVELS])
	await _foto("prova_workshop_tuning")
	w._on_tab("paint")
	await get_tree().process_frame
	_ok("workshop: PAINT opens the colours", w._mode == "paint" and w._color_panel.visible and w._tabs["paint"].active)
	w._pick_color(Color(0.85, 0.04, 0.04))
	_ok("workshop: paint saved", SaveGame.colors.has(auto))
	await _foto("prova_workshop_paint")
	w._reset_color()
	_ok("workshop: ORIGINAL removes the paint", not SaveGame.colors.has(auto))
	_ok("workshop: DEALER connected (004)", w._tune_button.pressed.get_connections().size() > 0 and w._tune_button.immagine != null)

	# ---------------- the save on disk matches
	var cfg := ConfigFile.new()
	cfg.load(SaveGame.file)
	_ok("save: money, cars and tuning written as in memory", cfg.get_value("player", "money") == SaveGame.money \
		and cfg.get_value("garage", "owned") == SaveGame.owned and cfg.get_value("garage", "tuning") == SaveGame.tuning)
	print("[negozi] failed checks: %d (file %s)" % [errori, ProjectSettings.globalize_path(SaveGame.file)])
	get_tree().quit()
