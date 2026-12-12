class_name HudGuida
extends Control
## TROPICAL RACE - INTERFACCIA DI GUIDA (3/12/2026, disegnata da Stefano). Stile moderno 2.5D con elementi in
## stile anime: pannelli blu notte con il bordo d'inchiostro spesso, un'ombra solida spostata (profondita') e una
## striscia di luce in alto. Pezzi:
##  - MINIMAPPA esagonale in basso a sinistra: l'isola vista dall'alto (isola-x35/gioco/minimappa_isola.png), girata
##    nel verso di marcia, con lo zoom che si allarga con la velocita'
##  - (5/12, Stefano: "elimina lo specchietto, porta via troppi fps": niente piu' specchietto retrovisore)
##  - TEMPI in alto a sinistra (5/12): quattro righe di testo, giro 1-2-3 e totale
##  - CRUSCOTTO rettangolare in basso (5/12): contagiri a tacche che crescono in altezza (verdi basse, gialle il
##    doppio, rosse quanto gialle + verdi) e sotto, in fila, spie ABS e TCS, velocita' e marcia
##  - CLASSIFICA a destra in un riquadro ad angoli spezzati con un leggero rilievo: posizione e nome del pilota
## Testi in inglese (regola del progetto).
const INK := Color(0.05, 0.06, 0.11)
const PANNELLO := Color(0.09, 0.13, 0.27, 0.82)
const PROFONDO := Color(0.02, 0.03, 0.08, 0.55)
const CIANO := Color(0.25, 0.92, 1.0)
const MAGENTA := Color(1.0, 0.3, 0.62)
const AMBRA := Color(1.0, 0.68, 0.12)
const FONT_TITOLI := preload("res://assets/fonts/PermanentMarker-Regular.ttf")

var auto: Car
var minimappa: Minimappa
var tempi: Tempi
var cruscotto: Control      # 11/12: CruscottoV3 (scripts/cruscotto_v3.gd); con CRUSCOTTO_V3 = false torna il vecchio
const CRUSCOTTO_V3 := true
const V3_SCALA_MAX := 1.1    # grandezza del cruscotto V3 su 1080 righe (720 x 270 -> 792 x 297)
var classifica: Classifica

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	minimappa = Minimappa.new(); add_child(minimappa)
	tempi = Tempi.new(); add_child(tempi)
	cruscotto = CruscottoV3.new() if _v3() else Cruscotto.new()
	add_child(cruscotto)
	classifica = Classifica.new(); add_child(classifica)
	get_viewport().size_changed.connect(_disponi)
	_disponi()

## Tutto in proporzione all'altezza dello schermo (progettato su 1080 righe).
func _disponi() -> void:
	var s := get_viewport_rect().size
	var k := s.y / 1080.0
	for c in [minimappa, tempi, cruscotto, classifica]: c.scale = Vector2(k, k)
	minimappa.position = Vector2(34 * k, s.y - (minimappa.size.y + 120) * k)
	tempi.position = Vector2(34 * k, 24 * k)
	classifica.position = Vector2(s.x - (classifica.size.x + 20) * k, s.y * 0.30)      # 40% piu' vicina al bordo (3/12)
	if cruscotto is CruscottoV3:
		# V3: scala uniforme, in basso al centro dello spazio libero tra minimappa e classifica (mai sopra di loro)
		var sx := minimappa.position.x + minimappa.size.x * k + 16 * k
		var dx := classifica.position.x - 16 * k
		var sc := minf(V3_SCALA_MAX * k, (dx - sx) / 690.0)          # 690 = larghezza della cornice (x 15-705)
		cruscotto.scale = Vector2(sc, sc)
		cruscotto.position = Vector2((sx + dx) / 2.0 - 360.0 * sc, s.y - 10 * k - 245.0 * sc)
	else:
		cruscotto.position = Vector2(s.x * 0.54 - cruscotto.size.x * k / 2.0, s.y - (cruscotto.size.y + 14) * k)

## Prove: -- --cruscotto-vecchio rimette il cruscotto a 20 tacche (per confrontare gli FPS).
static func _v3() -> bool:
	return CRUSCOTTO_V3 and not OS.get_cmdline_user_args().has("--cruscotto-vecchio")

func collega(car: Car) -> void:
	auto = car

func _process(_delta: float) -> void:
	if auto == null or not is_instance_valid(auto): return
	minimappa.aggiorna(auto)
	cruscotto.aggiorna(auto)

## Ombra solida spostata (profondita' 2.5D), riempimento e bordo d'inchiostro.
static func pannello(ci: CanvasItem, punti: PackedVector2Array, riempi := PANNELLO, prof := Vector2(5, 6)) -> void:
	var ombra := PackedVector2Array()
	for p in punti: ombra.append(p + prof)
	ci.draw_colored_polygon(ombra, PROFONDO)
	ci.draw_colored_polygon(punti, riempi)
	var chiuso := punti.duplicate(); chiuso.append(punti[0])
	ci.draw_polyline(chiuso, INK, 5.0, true)

## ----------------------------------------------------------------------------------------------- MINIMAPPA
class Minimappa extends Control:
	var LATO_ISOLA := 20480.0       # lato del quadrato coperto dalla mappa (m)
	var META := 10240.0             # meta' del lato: la mappa va da -META a +META (centrata su ORIGINE)
	var ORIGINE := Vector2.ZERO
	## mappa di un circuito: immagine dall'alto e quadrato del mondo che copre (centro, lato)
	func imposta(tex: Texture2D, centro: Vector2, lato: float) -> void:
		mat.set_shader_parameter("mappa", tex); ORIGINE = centro; LATO_ISOLA = lato; META = lato / 2.0
	var mappa_rect: ColorRect
	var mat: ShaderMaterial
	var _zoom := 1100.0
	func _init() -> void:
		size = Vector2(364, 316)       # esagono con i lati piatti in alto e in basso (+30%, Stefano 3/12)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		mappa_rect = ColorRect.new(); mappa_rect.size = size; mappa_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
uniform sampler2D mappa : filter_linear_mipmap, repeat_disable;
uniform vec2 centro = vec2(0.5);
uniform float ang = 0.0;
uniform float scala = 0.025;
uniform float aspetto = 0.866;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, 2.0 * aspetto);
	float dentro = step(abs(p.y), 0.866) * step(abs(p.x) * 0.866 + abs(p.y) * 0.5, 0.866);
	vec2 q = (UV - 0.5) * vec2(1.0, aspetto) * scala;
	float c = cos(ang), s = sin(ang);
	vec2 w = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);
	vec3 col = texture(mappa, centro + w).rgb;
	float bordo = max(abs(p.y) / 0.866, (abs(p.x) * 0.866 + abs(p.y) * 0.5) / 0.866);
	col *= mix(1.0, 0.72, smoothstep(0.78, 1.0, bordo));
	COLOR = vec4(col, dentro);
}"""
		mat = ShaderMaterial.new(); mat.shader = sh
		mat.set_shader_parameter("aspetto", size.y / size.x)
		mappa_rect.material = mat
	func _ready() -> void:
		add_child(mappa_rect)
		var sopra := SopraMappa.new(); sopra.mappa = self; sopra.size = size; add_child(sopra); _sopra = sopra
	func _esagono(m := 0.0) -> PackedVector2Array:
		var r := size.x / 2.0 + m; var c := size / 2.0; var pts := PackedVector2Array()
		for i in 6: pts.append(c + Vector2(cos(PI / 3.0 * i), sin(PI / 3.0 * i)) * r)
		return pts
	var avversari: Array = []       # 5/12: auto degli avversari, frecce rosse sulla mappa
	var _sopra: Control
	var _ang := 0.0
	var _centro_uv := Vector2.ZERO
	## da un punto del mondo al punto della minimappa (in pixel del controllo), come fa lo shader al contrario
	func a_mappa(w: Vector3) -> Vector2:
		var t := Vector2((w.x - ORIGINE.x + META) / LATO_ISOLA, (w.z - ORIGINE.y + META) / LATO_ISOLA) - _centro_uv
		var c := cos(_ang); var sn := sin(_ang)
		var q := Vector2(c * t.x - sn * t.y, sn * t.x + c * t.y)
		var sc := _zoom / LATO_ISOLA
		return (q / Vector2(sc, sc * size.y / size.x) + Vector2(0.5, 0.5)) * size
	func aggiorna(a: Car) -> void:
		var p := a.global_position
		_zoom = lerpf(_zoom, clampf(500.0 + absf(a.speed) * 7.0, 500.0, 1200.0), 0.03)      # circuiti: zoom piu' stretto      # zoom piu' ampio (3/12)
		mat.set_shader_parameter("centro", Vector2((p.x - ORIGINE.x + META) / LATO_ISOLA, (p.z - ORIGINE.y + META) / LATO_ISOLA))
		mat.set_shader_parameter("ang", a.heading())
		mat.set_shader_parameter("scala", _zoom / LATO_ISOLA)
		_ang = a.heading(); _centro_uv = Vector2((p.x - ORIGINE.x + META) / LATO_ISOLA, (p.z - ORIGINE.y + META) / LATO_ISOLA)
		if _sopra: _sopra.queue_redraw()
	func _draw() -> void:
		var ombra := _esagono(4.0)
		for i in ombra.size(): ombra[i] += Vector2(6, 7)
		draw_colored_polygon(ombra, PROFONDO)

## bordo e freccia sopra l'immagine della mappa
class SopraMappa extends Control:
	var mappa: Minimappa
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var e := mappa._esagono(); e.append(e[0])
		draw_polyline(e, INK, 7.0, true)
		var e2 := mappa._esagono(-6.0); e2.append(e2[0])
		HudGuida.bordo(self, e2, BLU_ELETTRICO, 3.0)
		# 5/12 (Stefano): gli avversari, frecce rosse nel loro verso di marcia (solo dentro l'esagono)
		var r_dentro := size.x / 2.0 - 16.0
		for av in mappa.avversari:
			if not is_instance_valid(av): continue
			var pa := mappa.a_mappa((av as Node3D).global_position)
			if pa.distance_to(size / 2.0) > r_dentro * 0.84: continue
			var avanti := mappa.a_mappa((av as Node3D).global_position - (av as Node3D).global_transform.basis.z * 20.0) - pa
			_freccia(pa, avanti.angle() + PI / 2.0, ROSSO_CORSA, 0.8)
		# l'auto: freccia al centro, sempre verso l'alto (5/12: blu, era verde)
		_freccia(size / 2.0, 0.0, Color(0.1, 0.45, 1.0), 1.0)
	func _freccia(c: Vector2, ang: float, col: Color, k: float) -> void:
		var forma := [Vector2(0, -14), Vector2(10, 11), Vector2(0, 5), Vector2(-10, 11)]
		var freccia := PackedVector2Array()
		for v in forma: freccia.append(c + (v as Vector2).rotated(ang) * k)
		draw_colored_polygon(freccia, col)
		var f2 := freccia.duplicate(); f2.append(freccia[0]); draw_polyline(f2, INK, 3.0, true)

## ----------------------------------------------------------------------------------------------- TEMPI
## 5/12 (Stefano): "il tempo sul giro, in alto a sinistra, senza contorni o box, semplicemente 4 righe di testo":
## giro 1, giro 2, giro 3 (il cronometro aspetta finche' il giro non comincia) e il totale. Nelle gare a tappe
## (non a circuito) al posto dei giri c'e' la percentuale di percorso fatta.
class Tempi extends Control:
	const GIRI := 3
	var giri_fatti: Array = []      # tempi dei giri finiti (s)
	var totale := 0.0
	var a_tappe := false
	var percento := 0.0
	var font: Font
	func _init() -> void:
		size = Vector2(420, 190)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		font = HudGuida.font_spigoloso(true, false)
	func imposta(t_totale: float, finiti: Array, tappe := false, pct := 0.0) -> void:
		totale = t_totale; giri_fatti = finiti; a_tappe = tappe; percento = pct
		queue_redraw()
	static func fmt(t: float) -> String:
		return "%d:%05.2f" % [int(t) / 60, fmod(t, 60.0)]
	func _riga(y: float, testo: String, col: Color) -> void:
		draw_string_outline(font, Vector2(0, y), testo, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 7, Color(0, 0, 0, 0.85))
		draw_string(font, Vector2(0, y), testo, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, col)
	func _draw() -> void:
		var righe := []
		if a_tappe:
			righe.append(["ROUTE  %d%%" % int(percento * 100.0), Color.WHITE])
		else:
			var passato := 0.0
			for t in giri_fatti: passato += t
			for g in GIRI:
				if g < giri_fatti.size(): righe.append(["LAP %d  %s" % [g + 1, fmt(giri_fatti[g])], Color(0.85, 0.9, 1.0)])
				elif g == giri_fatti.size() and totale - passato > 0.005: righe.append(["LAP %d  %s" % [g + 1, fmt(maxf(totale - passato, 0.0))], Color.WHITE])
				else: righe.append(["LAP %d  -:--.--" % (g + 1), Color(1, 1, 1, 0.45)])
		righe.append(["TOTAL  %s" % fmt(totale), NEON_GIALLO])
		for i in righe.size(): _riga(36.0 + i * 44.0, righe[i][0], righe[i][1])

## ----------------------------------------------------------------------------------------------- NEON
## Terza versione (Stefano 3/12: "molto piu' moderno e flashante, colori al neon, toni accesi, tinte nette").
const NEON_CIANO := Color(0.0, 0.96, 1.0)
const NEON_VERDE := Color(0.66, 1.0, 0.0)          # verde acido
const NEON_ROSA := Color(1.0, 0.08, 0.72)
const NEON_ARANCIO := Color(1.0, 0.45, 0.0)
const NEON_GIALLO := Color(1.0, 0.93, 0.0)
## 4/12 sera (Stefano): "un rosso corsa, un rosso acceso forte" al posto del rosa e dell'arancio
const ROSSO_CORSA := Color(1.0, 0.03, 0.02)

## Quarta versione (Stefano 4/12): "colori troppo chiari... quei contorni azzurri non mi stanno bene... blu elettrico
## o blu notte... l'ambiente e le auto sono il bianco, l'interfaccia il nero". Contorni decisi: anima nera spessa e
## linea blu elettrico piena sopra, quasi senza alone; fondi quasi neri.
const BLU_ELETTRICO := Color(0.05, 0.32, 1.0)
const BLU_NOTTE := Color(0.02, 0.05, 0.22)
const FONDO_NERO := Color(0.0, 0.01, 0.04, 0.32)   # 4/12 sera (Stefano): fondi molto piu' trasparenti (era 0.78)

static func bordo(ci: CanvasItem, pts: PackedVector2Array, col := BLU_ELETTRICO, w := 3.0) -> void:
	ci.draw_polyline(pts, Color(0, 0, 0, 0.9), w * 3.2, true)
	ci.draw_polyline(pts, Color(col, 0.35), w * 1.9, true)
	ci.draw_polyline(pts, col, w, true)

## linea al neon: alone largo, alone medio, colore pieno e anima bianca
static func neon(ci: CanvasItem, pts: PackedVector2Array, col: Color, w := 3.0) -> void:
	ci.draw_polyline(pts, Color(col, 0.10), w * 5.0, true)
	ci.draw_polyline(pts, Color(col, 0.28), w * 2.4, true)
	ci.draw_polyline(pts, col, w, true)
	ci.draw_polyline(pts, Color(1, 1, 1, 0.75), maxf(w * 0.35, 1.0), true)

## ----------------------------------------------------------------------------------------------- CRUSCOTTO
## Quinta versione (Stefano 5/12): via l'arco. Il contagiri e' un rettangolo di tacche che si accendono un po' alla
## volta da sinistra: le verdi basse e lunghe, le gialle alte il doppio, le rosse alte quanto gialle + verdi. Sotto,
## una barra sottile del nitro e poi, tutte in fila una di fianco all'altra, spie ABS e TCS, velocita' e marcia.
class Cruscotto extends Control:
	const TACCHE := 20       # 8 verdi, 6 gialle, 6 rosse (11/12, Stefano: di nuovo 20 tacche)
	const VERDI := 8
	const GIALLE := 14       # fino a questa (esclusa) gialle, poi rosse
	const H_VERDE := 22.0
	const LARGO := 860.0
	const BASE_TACCHE := 96.0
	var giri := 0.0; var vel := 0; var marcia := 1; var nitro := 1.0; var nitro_on := false
	var abs_on := true; var tcs_on := true; var abs_att := 0.0; var tcs_att := 0.0
	var danni := 0.0   # 10/12: danni dell'auto (%)
	var font_num: Font
	var font_testo: Font
	func _init() -> void:
		size = Vector2(900, 210)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		font_num = HudGuida.font_spigoloso(true, false)
		font_testo = HudGuida.font_spigoloso(false, false)
	func aggiorna(a: Car) -> void:
		giri = clampf(a.rpm / Car.REDLINE_RPM, 0.0, 1.0); vel = int(round(absf(a.speed) * 3.6)); marcia = a.gear
		nitro = a.nitro; nitro_on = a.using_nitro
		abs_on = a.abs_on; tcs_on = a.tcs_on; abs_att = a.abs_active; tcs_att = a.tcs_active
		danni = a.danni
		queue_redraw()
	func _draw() -> void:
		var x0 := (size.x - LARGO) / 2.0
		var passo := LARGO / TACCHE
		var pieno := giri * TACCHE
		for i in TACCHE:
			var col := NEON_VERDE if i < VERDI else (NEON_GIALLO if i < GIALLE else ROSSO_CORSA)
			var h := H_VERDE if i < VERDI else (H_VERDE * 2.0 if i < GIALLE else H_VERDE * 3.0)
			var r := Rect2(x0 + i * passo + 2.0, BASE_TACCHE - h, passo - 4.0, h)
			draw_rect(r.grow(2.0), Color(0, 0, 0, 0.55))
			draw_rect(r, Color(col, 0.16))
			var q := clampf(pieno - i, 0.0, 1.0)
			if q > 0.01:
				# 11/12 (Stefano): leggero bagliore dietro le tacche accese (tre rettangoli trasparenti, nessun costo)
				var acceso := Rect2(r.position, Vector2(r.size.x * q, r.size.y))
				draw_rect(acceso.grow(9.0), Color(col, 0.06 * q))
				draw_rect(acceso.grow(6.0), Color(col, 0.09 * q))
				draw_rect(Rect2(r.position - Vector2(2, 2), Vector2(r.size.x * q + 4, r.size.y + 4)), Color(col, 0.3))
				draw_rect(Rect2(r.position, Vector2(r.size.x * q, r.size.y)), col)
		# nitro: barra sottile sotto le tacche
		var nb := Rect2(x0 + 3.0, BASE_TACCHE + 8.0, LARGO - 6.0, 7.0)
		draw_rect(nb, Color(ROSSO_CORSA, 0.18))
		if nitro > 0.01:
			draw_rect(Rect2(nb.position, Vector2(nb.size.x * nitro, nb.size.y)), Color(1, 0.75, 0.7) if nitro_on else ROSSO_CORSA)
		# in fila sotto il contagiri: ABS, TCS, velocita', marcia
		var y := 178.0
		var fs := 64
		var testo := str(vel)
		var wv := font_num.get_string_size("888", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var m := "R" if marcia < 0 else ("N" if marcia == 0 else str(marcia))
		var wm := font_num.get_string_size("8", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var w_tot := 70.0 + 20.0 + 70.0 + 30.0 + wv + 70.0 + 30.0 + wm + 70.0
		var x := (size.x - w_tot) / 2.0
		_spia_abs(Vector2(x + 35.0, y - 22.0), abs_on, abs_att > 0.05); x += 90.0
		_spia_tcs(Vector2(x + 35.0, y - 22.0), tcs_on, tcs_att > 0.05); x += 100.0
		var w := font_num.get_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_numero(Vector2(x + wv - w, y), testo, fs, BLU_ELETTRICO, Color.WHITE); x += wv + 8.0
		draw_string(font_testo, Vector2(x, y), "km/h", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.75, 0.82, 1.0)); x += 92.0
		_numero(Vector2(x, y), m, fs, NEON_VERDE, Color(0.95, 1.0, 0.85)); x += wm + 8.0
		draw_string(font_testo, Vector2(x, y), "GEAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, NEON_VERDE)
		# 10/12/2026 (Stefano): danni dell'auto a destra, verdi, gialli dal 50%, rossi dal 90% (lì non passa i 40 km/h)
		var cd := NEON_VERDE if danni < 50.0 else (NEON_GIALLO if danni < 90.0 else ROSSO_CORSA)
		var td := "%d%%" % int(danni)
		var xd := size.x - 14.0 - font_num.get_string_size(td, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
		_numero(Vector2(xd, y), td, 44, cd, cd.lerp(Color.WHITE, 0.4))
		draw_string(font_testo, Vector2(size.x - 104.0, y - 50.0), "DAMAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, cd)
	func _numero(p: Vector2, t: String, fs: int, alone: Color, col: Color) -> void:
		draw_string_outline(font_num, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 18, Color(alone, 0.22))
		draw_string_outline(font_num, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 9, Color(0, 0, 0, 0.95))
		draw_string(font_num, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	func _colore_spia(attiva: bool, accesa: bool) -> Color:
		if not attiva: return Color(0.45, 0.47, 0.55, 0.5)       # aiuto spento
		return ROSSO_CORSA if accesa else Color(0.3, 0.55, 1.0)
	func _anello(c: Vector2, col: Color, accesa: bool) -> void:
		var pts := PackedVector2Array()
		for i in 7: pts.append(c + Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * 34.0)
		draw_colored_polygon(pts.slice(0, 6), FONDO_NERO)
		HudGuida.bordo(self, pts, col, 2.5)
		if accesa: draw_circle(c, 26, Color(col, 0.22))
	# simbolo ABS vero: cerchio con la scritta e due archi ai lati
	func _spia_abs(c: Vector2, attiva: bool, accesa: bool) -> void:
		var col := _colore_spia(attiva, accesa)
		_anello(c, col, accesa)
		draw_arc(c, 13, 0, TAU, 32, col, 2.6, true)
		draw_arc(c, 19, deg_to_rad(140), deg_to_rad(220), 10, col, 2.6, true)
		draw_arc(c, 19, deg_to_rad(-40), deg_to_rad(40), 10, col, 2.6, true)
		draw_string(font_testo, c + Vector2(-14, 4), "ABS", HORIZONTAL_ALIGNMENT_CENTER, 28, 10, col)
	# simbolo del controllo di trazione vero: auto con due tracce a S sotto
	func _spia_tcs(c: Vector2, attiva: bool, accesa: bool) -> void:
		var col := _colore_spia(attiva, accesa)
		_anello(c, col, accesa)
		c += Vector2(0, -5)
		var corpo := PackedVector2Array([c + Vector2(-13, -1), c + Vector2(-10, -8), c + Vector2(-6, -12), c + Vector2(6, -12), c + Vector2(10, -8),
			c + Vector2(13, -1), c + Vector2(13, 4), c + Vector2(-13, 4), c + Vector2(-13, -1)])
		draw_polyline(corpo, col, 2.6, true)
		draw_line(c + Vector2(-10, -7), c + Vector2(10, -7), col, 1.8)
		for lato in [-1.0, 1.0]:
			var s := PackedVector2Array()
			for i in 7:
				s.append(c + Vector2(lato * 7.5 + sin(i * 0.95) * 3.0, 7.0 + i * 2.2))
			draw_polyline(s, col, 2.4, true)

## Carattere spigoloso (Chakra Petch, licenza OFL) se c'e'; altrimenti quello di sistema. corsivo = inclinato in avanti.
static func font_spigoloso(grassetto: bool, corsivo: bool) -> Font:
	var file := "res://assets/fonts/ChakraPetch-Bold.ttf" if grassetto else "res://assets/fonts/ChakraPetch-SemiBold.ttf"
	var base: Font = load(file) if ResourceLoader.exists(file) else ThemeDB.fallback_font
	var fv := FontVariation.new(); fv.base_font = base
	if base == ThemeDB.fallback_font and grassetto: fv.variation_embolden = 0.9
	if corsivo: fv.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.22, 1), Vector2.ZERO)
	return fv

## ----------------------------------------------------------------------------------------------- CLASSIFICA
## Terza versione (Stefano 3/12): i contorni ad angoli spezzati restano, fondo grigio chiaro appena visibile, la
## posizione retroilluminata in verde acido, nome e numero senza riquadri, carattere dritto.
class Classifica extends Control:
	var titolo := "FREE ROAM"
	var nomi: Array = ["YOU"]
	var io := 0
	var tempi: Array = []   # 5/12: tempo sul giro sotto ogni nome (testo gia' pronto)
	var distacchi: Array = []   # 10/12: [testo, freccia] accanto a ogni nome (freccia 1 verde su, -1 rossa giu')
	var font_pos: Font
	var font_nome: Font
	func _init() -> void:
		size = Vector2(300, 120)   # 5/12 (Stefano): piu' stretta; 10/12: 60 px in piu' per i distacchi
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		font_pos = HudGuida.font_spigoloso(true, false)
		font_nome = HudGuida.font_spigoloso(false, false)
	## nomi in ordine di posizione; io = indice del giocatore (riga evidenziata)
	func imposta(t: String, lista: Array, indice_giocatore: int, lista_tempi: Array = [], lista_distacchi: Array = []) -> void:
		titolo = t; nomi = lista; io = indice_giocatore; tempi = lista_tempi; distacchi = lista_distacchi
		size.y = 68 + 62 * nomi.size()
		queue_redraw()
	func _draw() -> void:
		var w := size.x; var h := size.y; var k := 20.0
		var forma := PackedVector2Array([Vector2(k, 0), Vector2(w, 0), Vector2(w, h - k), Vector2(w - k, h), Vector2(0, h), Vector2(0, k)])
		draw_colored_polygon(forma, FONDO_NERO)          # fondo quasi nero (4/12)
		var b := forma.duplicate(); b.append(forma[0])
		HudGuida.bordo(self, b, BLU_ELETTRICO, 3.0)
		draw_string_outline(font_nome, Vector2(24, 38), titolo, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0, 0, 0, 0.9))
		draw_string(font_nome, Vector2(24, 38), titolo, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
		draw_line(Vector2(20, 50), Vector2(w - 20, 50), BLU_ELETTRICO, 2.5)
		for i in nomi.size():
			var y := 100.0 + i * 62.0
			var mio := i == io
			# retroilluminazione della posizione (4/12 sera, Stefano): rossa, stretta attorno al numero, solo per il giocatore
			if mio:
				var cp := Vector2(40, y - 15)
				for q in 4: draw_circle(cp, 22.0 - q * 4.0, Color(ROSSO_CORSA, 0.10 + q * 0.07))
			draw_string_outline(font_pos, Vector2(26, y), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 5, Color(0, 0, 0, 0.85))
			draw_string(font_pos, Vector2(26, y), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color.WHITE)
			# 5/12 (Stefano): nome in una casella senza fondo, sotto il tempo sul giro in piccolo
			var nome := String(nomi[i])
			var fs := 22
			var largo_nome := w - 168.0   # 10/12: a destra del nome resta il posto per distacco e freccia
			while fs > 14 and font_nome.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > largo_nome - 14: fs -= 1
			draw_rect(Rect2(72, y - 34, largo_nome, 30), Color(1, 1, 1, 0.85) if mio else Color(BLU_ELETTRICO, 0.8), false, 2.0)
			if i < distacchi.size() and String(distacchi[i][0]) != "":
				var dt := String(distacchi[i][0])
				var xd := w - 40.0 - font_nome.get_string_size(dt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
				draw_string_outline(font_nome, Vector2(xd, y - 12), dt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 5, Color(0, 0, 0, 0.7))
				draw_string(font_nome, Vector2(xd, y - 12), dt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)
				var fr := int(distacchi[i][1])
				if fr != 0:
					var c := Vector2(w - 24.0, y - 19.0)
					var su := fr > 0
					var punte := PackedVector2Array([c + Vector2(0, -8 if su else 8), c + Vector2(8, 5 if su else -5), c + Vector2(-8, 5 if su else -5)])
					var bordo := PackedVector2Array([c + Vector2(0, -11 if su else 11), c + Vector2(11, 7 if su else -7), c + Vector2(-11, 7 if su else -7)])
					draw_colored_polygon(bordo, Color(0, 0, 0, 0.8))
					draw_colored_polygon(punte, Color(0.15, 1.0, 0.3) if su else Color(1.0, 0.18, 0.15))
			draw_string_outline(font_nome, Vector2(80, y - 11), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.6))
			draw_string(font_nome, Vector2(80, y - 11), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE if mio else Color(0.9, 0.95, 1.0))
			if i < tempi.size():
				draw_string_outline(font_nome, Vector2(80, y + 14), String(tempi[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 4, Color(0, 0, 0, 0.7))
				draw_string(font_nome, Vector2(80, y + 14), String(tempi[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.85, 0.9, 1.0, 0.9))
