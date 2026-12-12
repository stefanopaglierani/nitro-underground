class_name CruscottoV3
extends Control
## NITRO RACERS - cruscotto digitale V3 (NR-HUD-001, design approvato da Stefano l'11/12/2026).
## Tutto disegnato a vettori in _draw() nello spazio del prototipo (720 x 270): HudGuida lo scala in modo uniforme
## e lo ancora in basso al centro. Legge solo la telemetria che l'auto ha gia' (Car.rpm, speed, gear, nitro,
## using_nitro, danni, abs_on/tcs_on, abs_active/tcs_active): non tocca la simulazione e non prende l'input.
## Ridisegna solo quando un valore mostrato cambia. Testi in inglese (regola del progetto).

# --- colori del documento V3
const FONDO := Color(0.0235, 0.051, 0.094, 0.15)          # #060D18, alpha 0.15 (85% trasparente)
const BORDO_NERO := Color("050a12")
const BORDO_CIANO := Color("27a4d5")
const RIFLESSO := Color("86eaff")
const PANNELLO_VEL := Color(0.0275, 0.0627, 0.106, 0.42)  # #07101B .42
const BORDO_VEL := Color("42667e")
const PANNELLO_MARCIA := Color(0.0627, 0.173, 0.251, 0.65) # #102C40 .65
const BORDO_MARCIA := Color("20d7ff")
const BORDO_SHIFT := Color("ff4930")
const KMH := Color("9ceaff")
const GEAR := Color("77dfff")
const DAMAGE := Color("d2e0eb")
const SHIFT := Color("ff5535")
const RPM_ON := Color("25dfff")
const RPM_GIALLO := Color("ffce32")
const RPM_ROSSO := Color("ff4028")
const RPM_OFF := Color("182c40")
const RPM_CONTORNO := Color("050c16")
const NITRO_DA := Color("1267ef")
const NITRO_A := Color("65edff")
const NITRO_OFF := Color("243747")
const NITRO_CONTORNO := Color("080f1c")
const DANNI_VERDE := Color("b3ef47")
const DANNI_GIALLO := Color("ffce32")
const DANNI_ROSSO := Color("ff4a30")
const DANNI_FONDO := Color("182737")
const ESA_ON := [Color("103b54"), Color("24d9ff"), Color("68eaff")]    # fondo, bordo, testo (aiuto acceso)
const ESA_OFF := [Color("18212c"), Color("465360"), Color("667483")]   # aiuto spento

# --- geometria del documento V3 (riferimento 720 x 270)
const CORNICE := [Vector2(15, 215), Vector2(37, 55), Vector2(67, 25), Vector2(675, 25), Vector2(705, 55),
	Vector2(680, 215), Vector2(650, 245), Vector2(45, 245)]
const SEGMENTI := 36
const NITRO_SEG := 24

# --- scala dei giri adattata all'auto vera (il prototipo usava 0-9 x1000 solo come esempio)
## Fondo scala: il primo migliaio sopra il limitatore (Car.REDLINE_RPM 7800 -> scala 0-8).
var scala_k := int(ceil(Car.REDLINE_RPM / 1000.0))
## Regime a cui il cambio automatico passa alla marcia dopo (Car._update_gearbox: 94% della corsa tra minimo e limitatore).
const FRAZ_CAMBIATA := 0.94
var rpm_cambiata := Car.IDLE_RPM + (Car.REDLINE_RPM - Car.IDLE_RPM) * FRAZ_CAMBIATA

var font_b: Font       # Chakra Petch bold
## 11/12 sera (Stefano: "i numeri sono storti... tieniamoli verticali normali"): niente corsivo, tutto dritto
var _stato := []       # valori mostrati: si ridisegna solo se cambiano
var accesi := 0; var vel := 0; var marcia := 1; var nitro_seg := NITRO_SEG; var danni := 0
var abs_on := false; var tcs_on := false; var abs_att := false; var tcs_att := false; var shift := false
var _giallo_da := 0; var _rosso_da := 0


func _init() -> void:
	size = Vector2(720, 270)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font_b = HudGuida.font_spigoloso(true, false)
	# zone colore sui regimi veri: rosso dalla cambiata, giallo dagli ultimi 1500 giri prima della cambiata
	_rosso_da = _indice(rpm_cambiata)
	_giallo_da = _indice(rpm_cambiata - 1500.0)


func _indice(rpm: float) -> int:
	return clampi(int(floor(rpm / (scala_k * 1000.0) * SEGMENTI)), 0, SEGMENTI)


## Solo per le foto di prova: -- --cruscotto-demo=giri,kmh,marcia,nitro%,danni%,abs,tcs (es. 7600,252,6,94,0,1,1)
## mostra valori fissi al posto di quelli dell'auto. Nel gioco normale non c'e'.
var _demo := []


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cruscotto-demo="):
			_demo = Array(a.substr(17).split(",")).map(func(x): return float(x))


func aggiorna(a: Car) -> void:
	if _demo.size() == 7:
		var d := _demo
		accesi = int(round(clampf(d[0] / (scala_k * 1000.0), 0.0, 1.0) * SEGMENTI)); vel = int(d[1]); marcia = int(d[2])
		nitro_seg = int(ceil(d[3] / 100.0 * NITRO_SEG - 0.001)); danni = int(d[4])
		abs_on = d[5] > 0.5; tcs_on = d[6] > 0.5; abs_att = false; tcs_att = false
		shift = marcia >= 1 and marcia < Car.GEAR_TOPS.size() and d[0] >= rpm_cambiata - 250.0
		queue_redraw()
		return
	var g := clampf(a.rpm / (scala_k * 1000.0), 0.0, 1.0)
	accesi = int(round(g * SEGMENTI))
	vel = int(round(absf(a.speed) * 3.6))
	marcia = a.gear
	nitro_seg = int(ceil(clampf(a.nitro, 0.0, 1.0) * NITRO_SEG - 0.001))
	danni = int(clampf(a.danni, 0.0, 100.0))
	abs_on = a.abs_on; tcs_on = a.tcs_on
	abs_att = a.abs_on and a.abs_active > 0.05
	tcs_att = a.tcs_on and a.tcs_active > 0.05
	# SHIFT!: vicino alla cambiata vera, solo se c'e' una marcia dopo
	shift = marcia >= 1 and marcia < Car.GEAR_TOPS.size() and a.rpm >= rpm_cambiata - 250.0
	var s := [accesi, vel, marcia, nitro_seg, danni, abs_on, tcs_on, abs_att, tcs_att, shift, a.using_nitro]
	if s != _stato:
		_stato = s
		queue_redraw()


# ------------------------------------------------------------------------------------------- disegno
func _testo(p: Vector2, t: String, fs: int, col: Color, f: Font, contorno := 0) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var q := Vector2(p.x - w / 2.0, p.y)     # centrato come text-anchor="middle"
	if contorno > 0:
		draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, contorno * 2, Color(0.02, 0.04, 0.07, 0.95))
	draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _chiuso(pts: Array) -> PackedVector2Array:
	var p := PackedVector2Array(pts); p.append(pts[0]); return p


func _segmento_rpm(i: int) -> PackedVector2Array:
	var x := 48.0 + 17.2 * i
	var y := 96.0 - 5.2 * i if i < 10 else 44.0
	return PackedVector2Array([Vector2(x, y), Vector2(x + 15, y), Vector2(x + 8, y + 27), Vector2(x - 7, y + 27)])


func _esagono(c: Vector2, testo: String, acceso: bool, interviene: bool) -> void:
	var pal: Array = ESA_ON if acceso else ESA_OFF
	var pts := [c + Vector2(0, -22), c + Vector2(19, -11), c + Vector2(19, 11), c + Vector2(0, 22), c + Vector2(-19, 11), c + Vector2(-19, -11)]
	var fondo: Color = pal[0]
	if interviene:
		fondo = fondo.lerp(pal[1], 0.35)    # l'aiuto sta agendo adesso: fondo piu' acceso (stato gia' esistente)
	draw_colored_polygon(PackedVector2Array(pts), fondo)
	draw_polyline(_chiuso(pts), pal[1], 2.0, true)
	_testo(c + Vector2(0, 4), testo, 11, Color.WHITE if interviene else pal[2], font_b)


func _draw() -> void:
	# cornice unica: fondo quasi trasparente, bordo nero 6 px con sopra il ciano 2 px, riflesso in alto
	draw_colored_polygon(PackedVector2Array(CORNICE), FONDO)
	draw_polyline(_chiuso(CORNICE), BORDO_NERO, 6.0, true)
	draw_polyline(_chiuso(CORNICE), BORDO_CIANO, 2.0, true)
	draw_polyline(PackedVector2Array([Vector2(37, 55), Vector2(67, 25), Vector2(675, 25), Vector2(705, 55)]), RIFLESSO, 3.0, true)

	# contagiri: 36 segmenti inclinati
	for i in SEGMENTI:
		var pts := _segmento_rpm(i)
		var col := RPM_OFF
		if i < accesi:
			col = RPM_ROSSO if i >= _rosso_da else (RPM_GIALLO if i >= _giallo_da else RPM_ON)
		draw_colored_polygon(pts, col)
		var c := pts.duplicate(); c.append(pts[0])
		draw_polyline(c, RPM_CONTORNO, 2.0, true)
	# numeri della scala, ognuno sotto il punto della barra che corrisponde al suo regime
	for n in scala_k + 1:
		var idx := float(n) * SEGMENTI / scala_k
		var x := 48.0 + 17.2 * idx
		var y := (96.0 - 5.2 * idx if idx < 10.0 else 44.0) + 27.0
		_testo(Vector2(x - 7.0 + 3.0, y + 11.0), str(n), 10, KMH, font_b, 1)
	# 11/12 sera (Stefano: "RPM x 1000 sporge dai bordi di sinistra"): a (44,156) centrata usciva dal bordo inclinato;
	# ora parte da x 31, dentro la cornice (che li' e' a x 23), sopra gli esagoni ABS/TCS
	var w_rpm := font_b.get_string_size("RPM x1000", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	_testo(Vector2(31.0 + w_rpm / 2.0, 156), "RPM x1000", 10, KMH, font_b, 1)

	# velocita'
	var pv := [Vector2(176, 100), Vector2(444, 100), Vector2(426, 190), Vector2(157, 190)]
	draw_colored_polygon(PackedVector2Array(pv), PANNELLO_VEL)
	draw_polyline(_chiuso(pv), BORDO_VEL, 1.5, true)
	_testo(Vector2(289, 160), str(vel), 62, Color.WHITE, font_b, 3)
	_testo(Vector2(290, 179), "KM/H", 12, KMH, font_b, 1)

	# marcia (bordo rosso quando c'e' SHIFT!)
	var pm := [Vector2(465, 99), Vector2(555, 99), Vector2(538, 190), Vector2(448, 190)]
	draw_colored_polygon(PackedVector2Array(pm), PANNELLO_MARCIA)
	draw_polyline(_chiuso(pm), BORDO_SHIFT if shift else BORDO_MARCIA, 2.5, true)
	var m := "R" if marcia < 0 else ("N" if marcia == 0 else str(marcia))
	_testo(Vector2(502, 159), m, 57, Color.WHITE, font_b, 2)
	_testo(Vector2(495, 178), "GEAR", 11, GEAR, font_b, 1)
	if shift:
		_testo(Vector2(578, 96), "SHIFT!", 14, SHIFT, font_b, 1)

	# danni: percentuale e barra rossa proporzionale
	var cd := DANNI_VERDE if danni <= 20 else (DANNI_GIALLO if danni <= 60 else DANNI_ROSSO)
	_testo(Vector2(620, 122), "DAMAGE", 11, DAMAGE, font_b, 1)
	_testo(Vector2(620, 158), "%d%%" % danni, 31, cd, font_b, 2)
	draw_rect(Rect2(574, 168, 92, 6), DANNI_FONDO)
	if danni > 0:
		draw_rect(Rect2(574, 168, 92.0 * danni / 100.0, 6), DANNI_ROSSO)

	# ABS / TCS
	_esagono(Vector2(60, 191), "ABS", abs_on, abs_att)
	_esagono(Vector2(112, 191), "TCS", tcs_on, tcs_att)

	# nitro: 24 segmenti con il gradiente blu -> ciano, accesi quanto la riserva vera
	_testo(Vector2(164, 218), "N₂O", 12, Color.WHITE, font_b, 1)
	for i in NITRO_SEG:
		var x := 210.0 + 18.0 * i
		var pts := PackedVector2Array([Vector2(x, 203), Vector2(x + 16, 203), Vector2(x + 11, 220), Vector2(x - 5, 220)])
		var col := NITRO_DA.lerp(NITRO_A, float(i) / (NITRO_SEG - 1)) if i < nitro_seg else NITRO_OFF
		draw_colored_polygon(pts, col)
		var c := pts.duplicate(); c.append(pts[0])
		draw_polyline(c, NITRO_CONTORNO, 1.5, true)
