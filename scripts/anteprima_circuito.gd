class_name AnteprimaCircuito
extends Control
## CIRCUIT PREVIEW (11/12/2026, Stefano: "Dynamic Circuit Preview System"). A wide, low digital display under the
## world map (scripts/mappa_circuiti.gd) that shows the banner of the chosen circuit (assets/ui/banners/<id>.jpg,
## Stefano's 14 panoramic 3:1 illustrations, shown untouched: no filters, no text on top).
## It switches on like a screen: a white-cyan dot in the middle (A), a thin line that runs to the full width (B),
## the line opens up and down and uncovers the picture through a clip that grows (C, the picture never stretches),
## the frame flashes and settles (D). Changing circuit: it closes to a line, swaps the picture while closed, reopens.
## Fast changes: the running animation is dropped and the panel always ends on the last circuit asked for.
## The panel is placed by its parent (set `position`/`size`); the picture keeps 3:1 and is cut in the middle when
## the panel is lower than that (`FUOCO` moves the cut up or down for a picture).
## Ready for later: a circuit could get an animated banner or a short video in place of the picture (`BANNER`).

## Internal circuit id -> banner (one table for all; the id never changes, the shown name may).
const BANNER := {
	"coast": "res://assets/ui/banners/coast.jpg",
	"night": "res://assets/ui/banners/night.jpg",
	"desert": "res://assets/ui/banners/desert.jpg",
	"mountain": "res://assets/ui/banners/mountain.jpg",
	"highway": "res://assets/ui/banners/highway.jpg",
	"lakes": "res://assets/ui/banners/lakes.jpg",
	"delhi": "res://assets/ui/banners/delhi.jpg",
	"finland": "res://assets/ui/banners/finland.jpg",
	"riviera": "res://assets/ui/banners/riviera.jpg",
	"isleofman": "res://assets/ui/banners/isleofman.jpg",
	"greece": "res://assets/ui/banners/greece.jpg",
	"tokyo": "res://assets/ui/banners/tokyo.jpg",
	"sydney": "res://assets/ui/banners/sydney.jpg",
	"dubai": "res://assets/ui/banners/dubai.jpg",
}
## Where the cut falls when the panel is lower than 3:1: 0 = top of the picture, 1 = bottom (0.5 middle).
const FUOCO := {"mountain": 0.4, "finland": 0.45, "tokyo": 0.42, "dubai": 0.45, "sydney": 0.5}

const CIANO := Color(0.21, 0.86, 1.0)
const BLU := Color(0.10, 0.45, 1.0)
const ARANCIO := Color(1.0, 0.62, 0.1)
const BIANCO_CIANO := Color(0.85, 1.0, 1.0)
const FONDO := Color(0.02, 0.05, 0.10, 0.96)
const SMUSSO := 16.0          # diagonal cut of the corners, at 720 lines

const T_PUNTO := 0.08
const T_LINEA := 0.15
const T_APRI := 0.22
const T_LAMPO := 0.10
const T_CHIUDI_CAMBIO := 0.12
const T_APRI_CAMBIO := 0.16
const ATTESA := 0.05          # a request must stay the same this long (mouse moving between label and dot)

static var _cache := {}       # path -> Texture2D, kept between visits to the map

var _finestra: Control        # clips the picture to the part uncovered so far
var _immagine: TextureRect
var _cornice: Control         # frame, corners and glow, drawn above the picture
var _tween: Tween
var _attuale := ""            # circuit shown (or being shown)
var _voluto := ""             # last circuit asked for
var _in_corso := ""           # circuit the running (or last) animation is going to
var _voluto_t := 0.0
var _acceso := false          # the panel is on (opening, open or changing)

# animation values, 0..1
var _punto := 0.0
var _largo := 0.0
var _alto := 0.0
var _lampo := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finestra = Control.new()
	_finestra.clip_contents = true
	_finestra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_finestra)
	_immagine = TextureRect.new()
	_immagine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_immagine.stretch_mode = TextureRect.STRETCH_SCALE   # its size always keeps 3:1 (see _disponi)
	_immagine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finestra.add_child(_immagine)
	_cornice = Control.new()
	_cornice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cornice.draw.connect(_disegna_cornice)
	add_child(_cornice)
	resized.connect(_disponi)
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			reset())
	_precarica()


## Starts reading all the banners in the background (once per game), so changing circuit never waits for the disk.
static func _precarica() -> void:
	for id in BANNER:
		var p: String = BANNER[id]
		if not _cache.has(p) and ResourceLoader.exists(p):
			ResourceLoader.load_threaded_request(p)
			_cache[p] = null


static func _texture(id: String) -> Texture2D:
	if not BANNER.has(id):
		return null
	var p: String = BANNER[id]
	if _cache.get(p) == null:
		if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_cache[p] = ResourceLoader.load_threaded_get(p)
		else:
			_cache[p] = load(p)
	return _cache[p]


## Show this circuit ("" = nothing chosen: the panel closes).
func mostra(id: String) -> void:
	if id != "" and not BANNER.has(id):
		id = ""
	if id == _voluto:
		return
	_voluto = id
	_voluto_t = 0.0


## Back to switched off, at once (leaving the screen).
func reset() -> void:
	if _tween:
		_tween.kill()
	_attuale = ""; _voluto = ""; _in_corso = ""; _acceso = false
	_punto = 0.0; _largo = 0.0; _alto = 0.0; _lampo = 0.0
	_aggiorna()


func _process(delta: float) -> void:
	if _voluto != _in_corso:
		_voluto_t += delta
		if _voluto_t >= ATTESA:
			_avvia()
	if _tween and _tween.is_running():
		_aggiorna()
	elif _acceso:
		_cornice.queue_redraw()   # the slow breathing of the edge light


func _avvia() -> void:
	var id := _voluto
	_in_corso = id
	if _tween:
		_tween.kill()
	_tween = create_tween()
	if id == "":
		# close: the picture shuts to a line, the line shrinks to nothing
		_attuale = ""
		_tween.tween_property(self, "_alto", 0.0, T_CHIUDI_CAMBIO * _alto)
		_tween.tween_property(self, "_largo", 0.0, T_LINEA * 0.6)
		_tween.parallel().tween_property(self, "_punto", 0.0, T_LINEA * 0.6)
		_tween.tween_callback(func(): _acceso = false; _aggiorna())
		return
	_attuale = id
	if not _acceso or _largo < 0.05:
		# A-B-C-D: switching on from a single dot
		_acceso = true
		_immagine.texture = _texture(id)
		_disponi()
		_punto = 0.0; _largo = 0.0; _alto = 0.0; _lampo = 0.0
		_tween.tween_property(self, "_punto", 1.0, T_PUNTO).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "_largo", 1.0, T_LINEA).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "_alto", 1.0, T_APRI).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_callback(func(): _lampo = 1.0)
		_tween.tween_property(self, "_lampo", 0.0, T_LAMPO)
		return
	# change: close to a line, swap the picture while closed, reopen (0.28 s from fully open)
	_tween.tween_property(self, "_alto", 0.0, T_CHIUDI_CAMBIO * _alto).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(self, "_largo", 1.0, T_CHIUDI_CAMBIO * (1.0 - _largo))
	_tween.tween_callback(func():
		# always the last one asked for: a click that came during the closing wins
		_immagine.texture = _texture(_attuale)
		_disponi()
		_lampo = 0.6)
	_tween.tween_property(self, "_alto", 1.0, T_APRI_CAMBIO).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(self, "_lampo", 0.0, T_APRI_CAMBIO)


## Picture at full panel width keeping 3:1, cut in the middle (or at FUOCO) when the panel is lower.
func _disponi() -> void:
	var w := size.x
	var h := w / 3.0
	var tex := _immagine.texture
	if tex:
		h = w * tex.get_height() / maxf(1.0, tex.get_width())
	if h < size.y:   # panel taller than the picture: fill the height, cut the sides instead
		h = size.y
		w = h * (3.0 if tex == null else tex.get_width() / maxf(1.0, tex.get_height()))
	var f: float = FUOCO.get(_attuale, 0.5)
	_immagine.size = Vector2(w, h)
	_immagine.set_meta("pos_pannello", Vector2((size.x - w) * 0.5, (size.y - h) * f))
	_aggiorna()


func _aggiorna() -> void:
	visible_ratio_apply()
	_cornice.size = size
	_cornice.queue_redraw()


func visible_ratio_apply() -> void:
	# the uncovered window: full width x _largo, height x _alto, around the middle line
	var ww := size.x * _largo
	var hh := size.y * _alto
	var pos := Vector2((size.x - ww) * 0.5, (size.y - hh) * 0.5)
	_finestra.position = pos
	_finestra.size = Vector2(ww, hh)
	_finestra.visible = _acceso and hh > 0.5
	var p: Vector2 = _immagine.get_meta("pos_pannello", Vector2.ZERO)
	_immagine.position = p - pos   # the picture stays still: only the window grows


func _disegna_cornice() -> void:
	if not _acceso and _punto <= 0.0:
		return
	var k := maxf(size.y / 236.0, 0.6)
	var c := size * 0.5
	var t := Time.get_ticks_msec() / 1000.0
	# A: the dot
	if _largo < 0.02:
		var r := (3.0 + 9.0 * _punto) * k
		_cornice.draw_circle(c, r * 2.6, Color(CIANO, 0.18 * _punto))
		_cornice.draw_circle(c, r, Color(BIANCO_CIANO, _punto))
		return
	var ww := size.x * _largo
	var hh := size.y * _alto
	var rect := Rect2((size.x - ww) * 0.5, (size.y - hh) * 0.5, ww, hh)
	if hh < 2.0 * k:
		# B: the line (and the end of a closing / the moment of a change)
		var y := c.y
		_cornice.draw_rect(Rect2(rect.position.x, y - 6.0 * k, ww, 12.0 * k), Color(CIANO, 0.12))
		_cornice.draw_rect(Rect2(rect.position.x, y - 2.5 * k, ww, 5.0 * k), Color(CIANO, 0.35))
		_cornice.draw_rect(Rect2(rect.position.x, y - 1.0 * k, ww, 2.0 * k), BIANCO_CIANO)
		return
	# C-D: frame around the uncovered part, corners cut on the diagonal
	var s := minf(SMUSSO * k, minf(rect.size.x, rect.size.y) * 0.3)
	var p := rect.position
	var e := rect.end
	var giro := PackedVector2Array([
		Vector2(p.x + s, p.y), Vector2(e.x - s, p.y), Vector2(e.x, p.y + s), Vector2(e.x, e.y - s),
		Vector2(e.x - s, e.y), Vector2(p.x + s, e.y), Vector2(p.x, e.y - s), Vector2(p.x, p.y + s), Vector2(p.x + s, p.y)])
	# the cut corners hide the corners of the picture
	for tri in [[p, Vector2(p.x + s, p.y), Vector2(p.x, p.y + s)], [Vector2(e.x, p.y), Vector2(e.x, p.y + s), Vector2(e.x - s, p.y)],
			[e, Vector2(e.x - s, e.y), Vector2(e.x, e.y - s)], [Vector2(p.x, e.y), Vector2(p.x, e.y - s), Vector2(p.x + s, e.y)]]:
		_cornice.draw_colored_polygon(PackedVector2Array(tri), Color(0.01, 0.03, 0.07))
	# outer glow (soft, outside the picture), brighter during the flash
	var respiro := 0.5 + 0.5 * sin(t * 2.2)
	var forza := 0.55 + 0.45 * _lampo + 0.1 * respiro
	for i in 3:
		var g := (3.0 + i * 3.5) * k
		var fuori := PackedVector2Array()
		for q in giro:
			fuori.append(q + (q - c).sign() * g)
		_cornice.draw_polyline(fuori, Color(BLU, (0.16 - i * 0.045) * forza), 3.5 * k, true)
	# the frame line: electric blue with a cyan core
	_cornice.draw_polyline(giro, Color(BLU, 0.9), 3.2 * k, true)
	_cornice.draw_polyline(giro, Color(CIANO.lerp(Color.WHITE, _lampo * 0.7), 0.95), 1.5 * k, true)
	# light orange accents: two short marks on the cut corners top-left and bottom-right
	var a := Color(ARANCIO, 0.85)
	_cornice.draw_line(Vector2(p.x + s * 0.2, p.y + s * 0.8) + Vector2(-3, -3) * k, Vector2(p.x + s * 0.8, p.y + s * 0.2) + Vector2(-3, -3) * k, a, 2.0 * k, true)
	_cornice.draw_line(Vector2(e.x - s * 0.2, e.y - s * 0.8) + Vector2(3, 3) * k, Vector2(e.x - s * 0.8, e.y - s * 0.2) + Vector2(3, 3) * k, a, 2.0 * k, true)
	# small tech ticks on the long sides
	for fx in [0.25, 0.75]:
		var x: float = p.x + rect.size.x * fx
		_cornice.draw_line(Vector2(x - 18.0 * k, p.y - 3.0 * k), Vector2(x + 18.0 * k, p.y - 3.0 * k), Color(CIANO, 0.7), 1.5 * k)
		_cornice.draw_line(Vector2(x - 18.0 * k, e.y + 3.0 * k), Vector2(x + 18.0 * k, e.y + 3.0 * k), Color(CIANO, 0.7), 1.5 * k)
	# D: the flash runs over the frame only, never over the picture
	if _lampo > 0.01:
		_cornice.draw_polyline(giro, Color(BIANCO_CIANO, 0.8 * _lampo), 4.5 * k, true)
