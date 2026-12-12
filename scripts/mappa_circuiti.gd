class_name MappaCircuiti
extends Control
## WORLD MAP RACE SELECTION (11/12/2026, Stefano): the 14 circuits on the neon world map
## (assets/ui/circuits_bg.jpg, drawn behind by the garage, menu.gd). Every circuit has a glowing
## dot on its place in the world, a thin line (bent at an angle) and a label with its name. Dot
## and label are both buttons. The labels are placed by hand in the free spaces of the map, the
## European ones around the continent, so nothing overlaps.
## States: locked (grey, dim, a small padlock), open (electric blue), won (bright green),
## selected (yellow-orange, pulsing), mouse over (everything lit up).
## Everything is given in pixels of the 1672 x 941 picture and placed on the picture as it is
## shown (it covers the screen keeping its shape), so it stays in place at any resolution.

## 11/12 pomeriggio: under the map, the Circuit Preview (scripts/anteprima_circuito.gd) shows the banner of the
## circuit under the mouse, or of the selected one (keyboard / pad / last raced). Locked circuits show no banner.

const Anteprima := preload("res://scripts/anteprima_circuito.gd")

signal scelto(id: String)
signal indietro

const IMAGE_SIZE := Vector2(1672, 941)
const AZZURRO := Color(0.21, 0.86, 1.0)
const VERDE := Color(0.25, 1.0, 0.42)
const ARANCIO := Color(1.0, 0.66, 0.08)
const GRIGIO := Color(0.52, 0.58, 0.64)
const FONDO := Color(0.04, 0.09, 0.15, 0.93)
const FONT_PX := 22.0      # size of the label text, in picture pixels
const ALTEZZA := 36.0      # height of a label, in picture pixels

## id -> [dot, corner points of the line, end of the line, side of the label from that end]
## Side: "dx" the label starts at the end and goes right, "sx" it ends there, "giu" it hangs
## under it, "su" it stands on it. Positions measured on the picture (Stefano's list).
const CIRCUITI := {
	"coast": [Vector2(488, 375), [Vector2(510, 417)], Vector2(530, 417), "dx"],          # Puerto Rico
	"night": [Vector2(425, 279), [], Vector2(425, 232), "su"],                           # Chicago
	"desert": [Vector2(293, 305), [Vector2(262, 372)], Vector2(240, 372), "sx"],         # Arizona
	"mountain": [Vector2(849, 247), [Vector2(857, 241), Vector2(946, 241)], Vector2(960, 252), "dx"],       # Switzerland
	"highway": [Vector2(843, 236), [Vector2(868, 200)], Vector2(960, 200), "dx"],        # south-west Germany
	"lakes": [Vector2(860, 254), [Vector2(860, 317)], Vector2(705, 317), "sx"],          # north Italy
	"delhi": [Vector2(1122, 327), [Vector2(1162, 296)], Vector2(1192, 296), "dx"],       # India
	"finland": [Vector2(910, 184), [], Vector2(885, 150), "su"],                         # Finland
	"riviera": [Vector2(842, 261), [], Vector2(745, 261), "sx"],                         # Côte d'Azur
	"isleofman": [Vector2(775, 219), [Vector2(762, 211)], Vector2(745, 211), "sx"],      # Irish Sea
	"greece": [Vector2(891, 289), [], Vector2(891, 385), "giu"],                         # Athens
	"tokyo": [Vector2(1417, 300), [Vector2(1452, 338)], Vector2(1475, 338), "dx"],       # Japan
	"sydney": [Vector2(1422, 622), [Vector2(1398, 648)], Vector2(1380, 648), "sx"],      # Melbourne (for now)
	"dubai": [Vector2(1038, 345), [], Vector2(1038, 420), "giu"],                        # United Arab Emirates
}

var selezionato := ""
var _sopra := ""
var _k := 1.0
var _off := Vector2.ZERO
var _font: Font
var _rett := {}          # id -> Rect2 of the label, in picture pixels
var _sposta := {}        # id -> screen shift of a label that would fall off a narrower screen
var _pulsanti := {}      # id -> [label button, dot button]
var _t := 0.0
var _titolo: Label
var _avviso: Label
var _back: Button
var _anteprima: Control
const ANTEPRIMA_TOP := 718.0     # top of the preview panel, in picture pixels (under the hint line)
const ANTEPRIMA_LARGO := 0.88    # share of the screen width


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = HudGuida.font_spigoloso(true, false)
	for i in Main.CAMPAIGN.size():
		var id: String = Main.CAMPAIGN[i][0]
		var w := _font.get_string_size(_nome(i), HORIZONTAL_ALIGNMENT_LEFT, -1, int(FONT_PX)).x + 28.0
		if not Main.unlocked(i):
			w += 20.0   # the padlock
		var c: Array = CIRCUITI[id]
		var fine: Vector2 = c[2]
		var r := Rect2(fine, Vector2(w, ALTEZZA))
		match c[3]:
			"dx": r.position = fine - Vector2(0, ALTEZZA * 0.5)
			"sx": r.position = fine - Vector2(w, ALTEZZA * 0.5)
			"giu": r.position = fine - Vector2(w * 0.5, 0)
			"su": r.position = fine - Vector2(w * 0.5, ALTEZZA)
		_rett[id] = r
		var coppia := []
		for parte in 2:
			var b := Control.new()
			b.mouse_filter = Control.MOUSE_FILTER_STOP
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.mouse_entered.connect(func(): _sopra = id; _aggiorna_avviso(); _aggiorna_anteprima(); queue_redraw())
			b.mouse_exited.connect(func():
				if _sopra == id:
					_sopra = ""
					_aggiorna_avviso()
					_aggiorna_anteprima()
					queue_redraw())
			b.gui_input.connect(_clic.bind(id))
			add_child(b)
			coppia.append(b)
		_pulsanti[id] = coppia

	_titolo = Label.new()
	_titolo.text = "CHOOSE YOUR TRACK"
	_titolo.add_theme_font_override("font", _font)
	_titolo.add_theme_color_override("font_color", Color.WHITE)
	_titolo.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.08))
	_titolo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_titolo)
	_avviso = Label.new()
	_avviso.add_theme_font_override("font", _font)
	_avviso.add_theme_color_override("font_color", Color.WHITE)
	_avviso.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.08))
	_avviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_avviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_avviso)
	_anteprima = Anteprima.new()
	add_child(_anteprima)
	var back := Button.new()
	_back = back
	back.text = "BACK"
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_override("font", _font)
	back.add_theme_font_size_override("font_size", 22)
	for s in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = FONDO if s == "normal" else Color(0.06, 0.16, 0.27, 0.96)
		sb.border_color = AZZURRO
		sb.set_border_width_all(2 if s == "normal" else 3)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 22; sb.content_margin_right = 22
		back.add_theme_stylebox_override(s, sb)
	back.add_theme_color_override("font_color", AZZURRO)
	back.add_theme_color_override("font_hover_color", Color.WHITE)
	back.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	back.offset_left = -170; back.offset_right = -24; back.offset_top = -70; back.offset_bottom = -22
	back.pressed.connect(func(): indietro.emit())
	add_child(back)
	# Test aids (pictures): --mappa-sopra=<id> mouse over a circuit.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mappa-sopra="):
			_sopra = a.substr(14)
			_aggiorna_avviso.call_deferred()
	resized.connect(_disponi)
	visibility_changed.connect(_disponi)
	visibility_changed.connect(func():
		if is_visible_in_tree(): _aggiorna_anteprima.call_deferred())
	_aggiorna_anteprima.call_deferred()
	_disponi.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_disponi()


func _nome(i: int) -> String:
	return Main.CAMPAIGN[i][1]


func _indice(id: String) -> int:
	for i in Main.CAMPAIGN.size():
		if Main.CAMPAIGN[i][0] == id:
			return i
	return -1


## The picture covers the screen keeping its shape (as the TextureRect behind): same scale and crop.
func _disponi() -> void:
	if size.x <= 0.0 or size.y <= 0.0 or _titolo == null:
		return
	_k = maxf(size.x / IMAGE_SIZE.x, size.y / IMAGE_SIZE.y)
	_off = (size - IMAGE_SIZE * _k) * 0.5
	for id in _pulsanti:
		var r: Rect2 = _rett[id]
		# On a screen narrower than 16:9 the picture is cut at the sides: a label that would go off
		# the screen slides back in (its line follows), the dot stays where it is.
		var rs := Rect2(_a_schermo(r.position), r.size * _k)
		var dx := 0.0
		var bordo := 10.0
		if rs.position.x < bordo:
			dx = bordo - rs.position.x
		elif rs.end.x > size.x - bordo:
			dx = size.x - bordo - rs.end.x
		_sposta[id] = Vector2(dx, 0)
		var b: Control = _pulsanti[id][0]
		b.position = rs.position + _sposta[id]
		b.size = r.size * _k
		var p: Control = _pulsanti[id][1]
		var m: Vector2 = CIRCUITI[id][0]
		var mezzo := 7.0 * _k
		p.position = _a_schermo(m) - Vector2(mezzo, mezzo)
		p.size = Vector2(mezzo, mezzo) * 2.0
	_titolo.add_theme_font_size_override("font_size", int(30.0 * _k))
	_titolo.add_theme_constant_override("outline_size", int(10.0 * _k))
	_titolo.position = Vector2(0, _a_schermo(Vector2(0, 32)).y)
	_titolo.size = Vector2(size.x, 44.0 * _k)
	_avviso.add_theme_font_size_override("font_size", int(22.0 * _k))
	_avviso.add_theme_constant_override("outline_size", int(8.0 * _k))
	_avviso.position = Vector2(0, _a_schermo(Vector2(0, 680)).y)
	_avviso.size = Vector2(size.x, 36.0 * _k)
	# preview panel: from under the hint line to near the bottom, 88% wide, centred
	var bordo_basso := 16.0 * size.y / 720.0
	var top := _a_schermo(Vector2(0, ANTEPRIMA_TOP)).y
	_anteprima.position = Vector2(size.x * (1.0 - ANTEPRIMA_LARGO) * 0.5, top)
	_anteprima.size = Vector2(size.x * ANTEPRIMA_LARGO, maxf(size.y - bordo_basso - top, 40.0))
	var bs := _back.get_combined_minimum_size().max(Vector2(146, 48))
	_back.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_back.size = bs
	# BACK in the top-right corner (only the chequered flag there): at the bottom it would sit on KANGAROO CANYON
	_back.position = Vector2(size.x - bs.x - 24.0 * size.y / 720.0, 20.0 * size.y / 720.0)
	queue_redraw()


func _a_schermo(p: Vector2) -> Vector2:
	return _off + p * _k


func _stato(id: String) -> String:
	var i := _indice(id)
	if not Main.unlocked(i):
		return "bloccato"
	if id == selezionato:
		return "scelto"
	if SaveGame.wins.has(id):
		return "vinto"
	return "libero"


func _colore(stato: String) -> Color:
	match stato:
		"bloccato": return GRIGIO
		"scelto": return ARANCIO
		"vinto": return VERDE
	return AZZURRO


func _aggiorna_avviso() -> void:
	if _sopra == "":
		_avviso.text = ""
		return
	var i := _indice(_sopra)
	if Main.unlocked(i):
		_avviso.text = "%s  ·  %s" % [_nome(i), "WON" if SaveGame.wins.has(_sopra) else "READY TO RACE"]
	else:
		_avviso.text = "LOCKED  ·  WIN ALL 3 FIRST TRACKS" if i == 3 else "LOCKED  ·  WIN %s" % _nome(i - 1)


## Circuit for the preview: the open one under the mouse, otherwise the selected one if open; "" = none.
func _bersaglio() -> String:
	if _sopra != "" and Main.unlocked(_indice(_sopra)):
		return _sopra
	if selezionato != "" and Main.unlocked(_indice(selezionato)):
		return selezionato
	return ""


func _aggiorna_anteprima() -> void:
	if _anteprima and is_visible_in_tree():
		_anteprima.mostra(_bersaglio())


func _clic(ev: InputEvent, id: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if not Main.unlocked(_indice(id)):
			var prima := _sopra
			_sopra = id
			_aggiorna_avviso()   # says how to unlock it
			_sopra = prima
			return
		selezionato = id
		queue_redraw()
		scelto.emit(id)


## Keyboard / pad: the selection moves along the open circuits in race order, accept starts it.
func scorri(dir: int) -> void:
	var n := Main.CAMPAIGN.size()
	var i := _indice(selezionato)
	for _k2 in n:
		i = posmod(i + dir, n)
		if Main.unlocked(i):
			selezionato = Main.CAMPAIGN[i][0]
			break
	_sopra = ""
	_avviso.text = _nome(_indice(selezionato))
	_aggiorna_anteprima()
	queue_redraw()


func conferma() -> void:
	if selezionato != "" and Main.unlocked(_indice(selezionato)):
		scelto.emit(selezionato)


func _process(delta: float) -> void:
	if visible:
		_t += delta
		queue_redraw()


func _draw() -> void:
	# Locked first, then the others, the selected and the one under the mouse on top.
	var ordine: Array = Main.CAMPAIGN.map(func(c): return c[0])
	ordine.sort_custom(func(a, b): return _peso(a) < _peso(b))
	for id in ordine:
		_disegna(id)


func _peso(id: String) -> int:
	var s := _stato(id)
	return (3 if id == _sopra else 0) + (2 if s == "scelto" else 0) + (0 if s == "bloccato" else 1)


func _disegna(id: String) -> void:
	var c: Array = CIRCUITI[id]
	var stato := _stato(id)
	var col := _colore(stato)
	var su := id == _sopra and stato != "bloccato"
	var spento := stato == "bloccato"
	if su:
		col = col.lightened(0.35)
	var pulsa := 0.5 + 0.5 * sin(_t * 5.0) if stato == "scelto" else 0.0
	var k := _k
	# the line, with a soft glow
	var punti := PackedVector2Array([_a_schermo(c[0])])
	for q in c[1]:
		punti.append(_a_schermo(q))
	punti.append(_a_schermo(c[2]) + _sposta.get(id, Vector2.ZERO))
	var a_linea := 0.6 if spento else (1.0 if su else 0.9)
	if not spento:
		draw_polyline(punti, Color(col, 0.22 + 0.2 * pulsa), maxf(4.0, 5.0 * k), true)
	draw_polyline(punti, Color(col, a_linea), maxf(1.5, (2.6 if su else 2.0) * k), true)
	# the dot
	var m := _a_schermo(c[0])
	if stato == "scelto":
		draw_arc(m, (9.0 + 9.0 * pulsa) * k, 0, TAU, 32, Color(col, 0.9 - 0.7 * pulsa), maxf(1.5, 2.0 * k), true)
	if not spento:
		draw_circle(m, (14.0 if su else 10.0) * k, Color(col, 0.2 + 0.14 * pulsa))
	draw_circle(m, (6.5 if su else 5.0) * k, Color(col, 0.7 if spento else 1.0))
	draw_circle(m, 2.2 * k, Color(1, 1, 1, 0.5 if spento else 0.95))
	# the label
	var r: Rect2 = _rett[id]
	var rs := Rect2(_a_schermo(r.position) + _sposta.get(id, Vector2.ZERO), r.size * k)
	if not spento:
		var alone := rs.grow(3.0 * k)
		draw_rect(alone, Color(col, 0.14 + (0.16 if su else 0.0) + 0.18 * pulsa), true)
	var fondo := FONDO if not su else Color(0.06, 0.16, 0.27, 0.96)
	if stato == "scelto":
		fondo = Color(0.2, 0.11, 0.02, 0.95)
	draw_rect(rs, fondo, true)
	draw_rect(rs, Color(col, 0.6 if spento else 1.0), false, maxf(1.5, (2.4 if su or stato == "scelto" else 1.6) * k))
	var fs := int(round(FONT_PX * k))
	var x := rs.position.x + 14.0 * k
	if spento:
		_lucchetto(Vector2(x + 6.0 * k, rs.position.y + rs.size.y * 0.5), k, col)
		x += 20.0 * k
	var testo: String = _nome(_indice(id))
	var base := rs.position.y + rs.size.y * 0.5 + fs * 0.36
	draw_string_outline(_font, Vector2(x, base), testo, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(2, int(3.0 * k)), Color(0, 0.02, 0.05, 0.9))
	draw_string(_font, Vector2(x, base), testo, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, 0.75) if spento else (Color.WHITE if su else col))


## A small padlock centred on c.
func _lucchetto(c: Vector2, k: float, col: Color) -> void:
	var w := 11.0 * k
	var h := 8.0 * k
	draw_arc(c + Vector2(0, -h * 0.35), w * 0.32, PI, TAU, 12, col, maxf(1.2, 1.8 * k), true)
	draw_rect(Rect2(c + Vector2(-w * 0.5, -h * 0.3), Vector2(w, h)), col, true)
	draw_circle(c + Vector2(0, h * 0.15), 1.3 * k, Color(0.04, 0.09, 0.15))
