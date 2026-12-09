class_name WesternTown
extends RefCounted
## PAESE WESTERN (8/12/2026, Stefano sulla mappa segnata di Road 66: "il paesino mi piace molto, pero' e' fatto male:
## una fila a destra di case, una fila a sinistra... facciamo altre 2-3 file di case, texture, colori e materiali un
## pochettino piu' western... le sue stradine interne, i suoi collegamenti").
## Il paese sta a cavallo di un rettilineo del percorso, che fa da Main Street: negozi a facciata finta con portico e
## marciapiede di assi sui due lati, poi due vie sterrate parallele per parte con capanne di legno, case di adobe,
## fienili, recinti, e traverse sterrate che attraversano tutto e chiudono le vie ad anello (nessuna via finisce nel
## nulla). In fondo alla traversa di mezzo una chiesetta da una parte e la torre dell'acqua dall'altra.
## Tutto fatto qui da zero, a scatole: una sola mesh per materiale in tutto il paese (poche chiamate di disegno).
## Texture nostre: assets/western/planks.png e shingles.png (fatte da noi con uno script, vedi assets/LICENSES.md).
## Uso (da un livello che estende Mountain):
##   paese = WesternTown.new(self, k_centro, mezza_lunghezza)   # dopo _make_road_line: serve anche al terreno
##   paese.peso(x, z)             # 1 dentro il paese, 0 lontano: per spianare
##   paese.costruisci(_rng)       # dopo strada e terreno
##   paese.libero(x, z, raggio)   # si puo' mettere una pianta o un oggetto qui?

const VIE := [46.0, 92.0]                    # vie parallele alla Main Street, per parte (m dal centro strada)
const MEZZA_VIA := 3.0
const LARGO := 122.0                         # mezza larghezza del paese
const NOMI := ["SALOON", "HOTEL", "GENERAL STORE", "BANK", "SHERIFF", "BARBER", "POST OFFICE", "DRUG STORE",
	"BLACKSMITH", "TELEGRAPH", "ASSAY OFFICE", "LIVERY", "GUNSMITH", "DRY GOODS", "BAKERY", "LAND OFFICE",
	"UNDERTAKER", "HARDWARE", "FEED & GRAIN", "BOOTS & SADDLES", "CAFE", "NEWSPAPER", "DOCTOR", "LAUNDRY"]
const LEGNI := ["legno", "legno_scuro", "legno_grigio", "rosso", "ocra", "verde", "azzurro", "crema"]

var t: Mountain
var o := Vector2.ZERO        # centro del paese (x, z del mondo)
var u := Vector2.RIGHT       # lungo la Main Street
var v := Vector2.DOWN        # verso destra
var lungo := 215.0           # mezza lunghezza
var traverse: Array[float] = []
var ingombri := []           # [centro, raggio] di case e altro
var case := 0
var _st := {}
var _mat := {}
var _body: StaticBody3D
var _rng: RandomNumberGenerator
var _nomi := []
var quota_strada := 0.0


func _init(livello: Mountain, k: int, mezza := 215.0) -> void:
	t = livello
	lungo = mezza
	o = Vector2(t.pts[k].x, t.pts[k].z)
	quota_strada = t.pts[k].y
	var tg := t.tangents[k]
	u = Vector2(tg.x, tg.z).normalized()
	var r := t._right(k)
	v = Vector2(r.x, r.z).normalized()
	var s := -lungo + 15.0
	while s <= lungo - 14.0:
		traverse.append(s)
		s += (2.0 * lungo - 30.0) / 4.0


## Coordinate del paese: x = lungo la via, y = di lato (destra positiva).
func loc(x: float, z: float) -> Vector2:
	var d := Vector2(x, z) - o
	return Vector2(d.dot(u), d.dot(v))


func mondo(s: float, l: float) -> Vector2:
	return o + u * s + v * l


## Quanto spianare: 1 dentro il paese, sfuma a 0 entro `bordo` metri fuori.
func peso(x: float, z: float, bordo := 60.0) -> float:
	var q := loc(x, z)
	var fuori := maxf(absf(q.x) - lungo - 20.0, absf(q.y) - LARGO)
	return 1.0 - smoothstep(0.0, bordo, fuori)


func dentro(x: float, z: float, margine := 0.0) -> bool:
	var q := loc(x, z)
	return absf(q.x) < lungo + 20.0 + margine and absf(q.y) < LARGO + margine


## Niente vie ne' case entro `raggio` metri?
func libero(x: float, z: float, raggio := 1.0, anche_case := true) -> bool:
	var q := loc(x, z)
	if absf(q.y) < t.rail_offset + 6.0 + raggio:
		return false
	for l: float in VIE:
		if absf(absf(q.y) - l) < MEZZA_VIA + 1.0 + raggio and absf(q.x) < lungo:
			return false
	for s in traverse:
		if absf(q.x - s) < MEZZA_VIA + 1.0 + raggio and absf(q.y) < VIE[-1] + MEZZA_VIA:
			return false
	if not anche_case:
		return true
	for m in ingombri:
		if Vector2(x, z).distance_to(m[0]) < float(m[1]) + raggio:
			return false
	return true


# ---------- mattoni ----------

func _s(nome: String) -> SurfaceTool:
	if not _st.has(nome):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[nome] = s
	return _st[nome]


## Un triangolo visto da fuori (dalla parte di n), qualunque sia l'ordine dei punti.
func _tri(nome: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO) -> void:
	var s := _s(nome)
	var gira := (b - a).cross(c - a).dot(n) > 0.0      # Godot: davanti = senso orario
	s.set_normal(n); s.set_uv(ua); s.add_vertex(a)
	s.set_normal(n); s.set_uv(uc if gira else ub); s.add_vertex(c if gira else b)
	s.set_normal(n); s.set_uv(ub if gira else uc); s.add_vertex(b if gira else c)


func _faccia(nome: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	# uv in metri: 2 m per ripetizione, le assi restano verticali sulle pareti
	var uv := func(p: Vector3) -> Vector2:
		if absf(n.y) > 0.7: return Vector2(p.x, p.z) * 0.5
		return Vector2((p.x + p.z) * 0.5, -p.y * 0.5)
	_tri(nome, a, b, c, n, uv.call(a), uv.call(b), uv.call(c))
	_tri(nome, a, c, d, n, uv.call(a), uv.call(c), uv.call(d))


## Scatola fra due angoli, nelle coordinate di xf.
func _b(nome: String, xf: Transform3D, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	var p := []
	for z in [z0, z1]:
		for y in [y0, y1]:
			for x in [x0, x1]:
				p.append(xf * Vector3(x, y, z))
	var nx := (xf.basis.x).normalized(); var ny := (xf.basis.y).normalized(); var nz := (xf.basis.z).normalized()
	_faccia(nome, p[0], p[1], p[3], p[2], -nz)
	_faccia(nome, p[4], p[5], p[7], p[6], nz)
	_faccia(nome, p[0], p[2], p[6], p[4], -nx)
	_faccia(nome, p[1], p[3], p[7], p[5], nx)
	_faccia(nome, p[2], p[3], p[7], p[6], ny)
	_faccia(nome, p[0], p[1], p[5], p[4], -ny)


## Tetto a due falde col colmo lungo x, sopra il rettangolo x0..x1, z0..z1 a quota y; i timpani nel materiale `muro`.
func _tetto(nome: String, muro: String, xf: Transform3D, x0: float, x1: float, z0: float, z1: float, y: float, alto: float, sporge := 0.4) -> void:
	var zm := (z0 + z1) / 2.0
	var a0 := xf * Vector3(x0 - sporge, y - 0.05, z0 - sporge); var a1 := xf * Vector3(x1 + sporge, y - 0.05, z0 - sporge)
	var b0 := xf * Vector3(x0 - sporge, y - 0.05, z1 + sporge); var b1 := xf * Vector3(x1 + sporge, y - 0.05, z1 + sporge)
	var c0 := xf * Vector3(x0 - sporge, y + alto, zm); var c1 := xf * Vector3(x1 + sporge, y + alto, zm)
	var su := xf.basis.y.normalized(); var nz := xf.basis.z.normalized()
	_faccia(nome, a0, a1, c1, c0, (su * (z1 - z0) * 0.5 - nz * alto).normalized())
	_faccia(nome, b0, b1, c1, c0, (su * (z1 - z0) * 0.5 + nz * alto).normalized())
	# sotto (si vede dal basso sotto la gronda) e timpani
	_faccia(nome, a0, a1, b1, b0, -su)
	var nx := xf.basis.x.normalized()
	for lato in [[x0, -1.0], [x1, 1.0]]:
		var x: float = lato[0]
		_tri(muro, xf * Vector3(x, y, z0), xf * Vector3(x, y, z1), xf * Vector3(x, y + alto * 0.93, zm), nx * float(lato[1]))


func _terra(nome: String, a: Vector2, b: Vector2, mezza: float, su := 0.06) -> void:
	var lun := a.distance_to(b)
	if lun < 0.5: return
	var d := (b - a) / lun
	var n := Vector2(-d.y, d.x)
	var passi := maxi(1, int(lun / 6.0))
	var prima := []
	for j in passi + 1:
		var p := a.lerp(b, float(j) / passi)
		var riga := []
		for lato: float in [-1.0, 1.0]:
			var q := p + n * lato * mezza
			riga.append(Vector3(q.x, _quota(q.x, q.y) + su, q.y))
		if j > 0:
			_faccia(nome, prima[0], prima[1], riga[1], riga[0], Vector3.UP)
		prima = riga


## Quota del suolo; vicino al percorso quella dell'asfalto (il terreno li' sta 10 cm sotto).
func _quota(x: float, z: float) -> float:
	var g := t.ground_height(x, z)
	if absf(loc(x, z).y) < t.rail_offset + 3.0:
		g = maxf(g, quota_strada - 0.03)
	return g


func _scritta(xf: Transform3D, pos: Vector3, testo: String, alto_m: float, largo_max: float, col := Color(0.13, 0.09, 0.06)) -> void:
	var l := Label3D.new()
	l.text = testo
	l.font_size = 96
	l.outline_size = 10          # contorno dello stesso colore: lettere piu' grosse, da insegna dipinta
	l.outline_modulate = col
	l.modulate = col
	l.shaded = false
	l.double_sided = false
	# 96 px di corpo = alto_m metri; se la scritta e' lunga si stringe per stare nella tavola
	var px := alto_m / 96.0
	var lunga := testo.length() * 0.62 * alto_m
	if lunga > largo_max: px *= largo_max / lunga
	l.pixel_size = px
	l.visibility_range_end = 260.0
	# il Label3D si legge dal suo +z: lo giro verso la via (il -z della casa)
	var fuori := -(xf.basis.z).normalized()
	var su := Vector3.UP
	l.transform = Transform3D(Basis(su.cross(fuori).normalized(), su, fuori), xf * pos)
	t.add_child(l)


func _collisione(xf: Transform3D, w: float, h: float, d: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(w, h, d)
	var col := CollisionShape3D.new()
	col.shape = shape
	var c := xf * Vector3(w / 2.0, h / 2.0, d / 2.0)
	col.transform = Transform3D(Basis(xf.basis.x.normalized(), Vector3.UP, xf.basis.x.normalized().cross(Vector3.UP)), c)
	_body.add_child(col)
	var c2 := Vector2(c.x, c.z)
	ingombri.append([c2, Vector2(w, d).length() / 2.0 + 1.0])


## Riferimento di una casa: origine sullo spigolo sinistro della facciata, x lungo la via, z verso il retro.
func _rif(s: float, l: float, lungo_via: Vector2, retro: Vector2) -> Transform3D:
	var p := mondo(s, l)
	var g := t.ground_height(p.x, p.y)
	return Transform3D(Basis(Vector3(lungo_via.x, 0, lungo_via.y), Vector3.UP, Vector3(retro.x, 0, retro.y)), Vector3(p.x, g, p.y))


func _finestra(xf: Transform3D, x: float, y: float, w := 1.2, h := 1.5) -> void:
	_b("vetro", xf, x - w / 2.0, x + w / 2.0, y, y + h, -0.3, -0.22)
	_b("bianco", xf, x - w / 2.0 - 0.12, x + w / 2.0 + 0.12, y - 0.12, y, -0.36, -0.22)
	_b("bianco", xf, x - w / 2.0 - 0.12, x + w / 2.0 + 0.12, y + h, y + h + 0.12, -0.36, -0.22)
	_b("bianco", xf, x - 0.04, x + 0.04, y, y + h, -0.33, -0.22)
	_b("bianco", xf, x - w / 2.0, x + w / 2.0, y + h * 0.5 - 0.03, y + h * 0.5 + 0.03, -0.33, -0.22)


# ---------- le case ----------

## Negozio della Main Street: facciata finta piu' alta del tetto, portico su pali, marciapiede di assi, insegna.
func _negozio(xf: Transform3D, w: float, d: float, piani: int, vuoto: float) -> void:
	var col: String = LEGNI[_rng.randi() % LEGNI.size()]
	var orlo := "bianco" if col in ["rosso", "verde", "azzurro", "legno_scuro"] else "legno_scuro"
	var h := 4.3 if piani == 1 else 7.3
	var cima := h + _rng.randf_range(1.3, 2.1)
	_b(col, xf, 0, w, 0, h, 0, d)
	_b("tetto", xf, -0.1, w + 0.1, h, h + 0.2, 0.0, d + 0.25)
	_b(col, xf, -0.2, w + 0.2, 0, cima, -0.22, 0.02)
	_b(orlo, xf, -0.38, w + 0.38, cima, cima + 0.2, -0.42, 0.08)
	var forma := _rng.randi() % 3
	if forma == 1:      # gradino in mezzo
		_b(col, xf, w * 0.22, w * 0.78, cima + 0.2, cima + 1.0, -0.22, 0.02)
		_b(orlo, xf, w * 0.22 - 0.18, w * 0.78 + 0.18, cima + 1.0, cima + 1.2, -0.42, 0.08)
	elif forma == 2:    # frontone a punta
		for z: float in [-0.22, 0.02]:
			_tri(col, xf * Vector3(w * 0.15, cima + 0.2, z), xf * Vector3(w * 0.85, cima + 0.2, z), xf * Vector3(w * 0.5, cima + 1.3, z), xf.basis.z.normalized() * (-1.0 if z < 0.0 else 1.0))
	# insegna
	var nome: String = _nomi.pop_back() if not _nomi.is_empty() else NOMI[_rng.randi() % NOMI.size()]
	_b("insegna", xf, w * 0.1, w * 0.9, h + 0.2, cima - 0.2, -0.32, -0.2)
	_scritta(xf, Vector3(w / 2.0, (h + cima) / 2.0, -0.34), nome, minf(cima - h - 0.75, 0.95), w * 0.74)
	# marciapiede di assi (anche davanti al vuoto fino al negozio dopo), portico, pali
	_b("assi", xf, -0.2, w + vuoto + 0.2, 0, 0.26, -2.9, -0.2)
	var yp := 3.15
	_b("tetto", xf, -0.3, w + 0.3, yp, yp + 0.14, -3.05, -0.2)
	_b(orlo, xf, -0.3, w + 0.3, yp - 0.22, yp, -3.05, -2.93)
	var pali := maxi(2, roundi(w / 3.2) + 1)
	for i in pali:
		var x := lerpf(0.15, w - 0.15, float(i) / (pali - 1))
		_b(orlo, xf, x - 0.08, x + 0.08, 0.26, yp - 0.22, -2.92, -2.76)
	if piani == 2 and _rng.randf() < 0.6:      # balcone sopra il portico
		_b(orlo, xf, -0.3, w + 0.3, yp + 0.95, yp + 1.05, -3.0, -2.9)
		var n := maxi(3, int(w / 0.9))
		for i in n + 1:
			var x := lerpf(-0.25, w + 0.25, float(i) / n)
			_b(orlo, xf, x - 0.04, x + 0.04, yp + 0.14, yp + 0.95, -2.99, -2.91)
	# porta e finestre
	var saloon := nome == "SALOON"
	_b("bianco" if orlo == "bianco" else "legno_scuro", xf, w / 2.0 - 0.8, w / 2.0 + 0.8, 0.26, 2.75, -0.3, -0.2)
	_b("legno" if saloon else "porta", xf, w / 2.0 - 0.62, w / 2.0 + 0.62, 0.26 + (0.7 if saloon else 0.0), 2.55 - (0.6 if saloon else 0.0), -0.36, -0.28)
	if saloon:
		_b("buio", xf, w / 2.0 - 0.62, w / 2.0 + 0.62, 0.26, 2.55, -0.31, -0.29)
	for fx: float in [0.22, 0.78]:
		if w > 7.0: _finestra(xf, w * fx, 1.25, minf(1.6, w * 0.16), 1.5)
	if piani == 2:
		var n := 2 if w < 10.0 else 3
		for i in n:
			_finestra(xf, w * (i + 0.5) / n, 4.55, 1.0, 1.5)
	# lanterna sotto il portico
	_b("lanterna", xf, w / 2.0 + 1.1, w / 2.0 + 1.32, 2.2, 2.55, -0.5, -0.3)
	# baracchino sul retro
	if _rng.randf() < 0.5:
		var bw := _rng.randf_range(3.0, w * 0.6)
		_b("legno_grigio", xf, 0.5, 0.5 + bw, 0, 2.6, d, d + 3.0)
		_b("tetto", xf, 0.4, 0.6 + bw, 2.6, 2.75, d, d + 3.2)
	_collisione(xf, w, h, d)
	case += 1


## Capanna di legno col tetto a due falde, portico e camino.
func _capanna(xf: Transform3D, w: float, d: float) -> void:
	var col: String = ["legno", "legno_scuro", "legno_grigio", "ocra", "crema", "rosso"][_rng.randi() % 6]
	var h := _rng.randf_range(2.9, 3.4)
	_b(col, xf, 0, w, 0, h, 0, d)
	_tetto("scandole", col, xf, 0, w, 0, d, h, _rng.randf_range(1.5, 2.2))
	# portico
	_b("assi", xf, 0.3, w - 0.3, 0, 0.22, -1.9, 0)
	_b("scandole", xf, 0.1, w - 0.1, 2.55, 2.67, -2.05, 0)
	for x: float in [0.4, w - 0.4]:
		_b("legno_scuro", xf, x - 0.07, x + 0.07, 0.22, 2.55, -1.9, -1.76)
	var px := w * (0.35 if _rng.randf() < 0.5 else 0.65)
	_b("porta", xf, px - 0.5, px + 0.5, 0.22, 2.3, -0.08, 0.02)
	_finestra(Transform3D(xf.basis, xf * Vector3(0, 0, 0.2)), w - px, 1.2, 1.0, 1.1)
	# camino di pietra su un fianco
	var cx := -0.55 if _rng.randf() < 0.5 else w
	_b("pietra", xf, cx, cx + 0.55, 0, h + 2.6, d * 0.4, d * 0.4 + 1.1)
	_collisione(xf, w, h, d)
	case += 1


## Casa di adobe: muri color terra, tetto piano col parapetto, travi che sporgono.
func _adobe(xf: Transform3D, w: float, d: float) -> void:
	var col := "adobe" if _rng.randf() < 0.6 else "adobe_chiaro"
	var h := _rng.randf_range(3.2, 3.8)
	_b(col, xf, 0, w, 0, h, 0, d)
	_b("tetto", xf, 0.3, w - 0.3, h - 0.35, h - 0.3, 0.3, d - 0.3)
	var n := int(w / 1.1)
	for i in n:
		var x := (i + 0.5) * w / n
		_b("legno_scuro", xf, x - 0.09, x + 0.09, h - 0.85, h - 0.67, -0.5, 0.1)
	var px := w * (0.3 if _rng.randf() < 0.5 else 0.7)
	_b("azzurro" if _rng.randf() < 0.5 else "porta", xf, px - 0.5, px + 0.5, 0, 2.15, -0.07, 0.02)
	_b("vetro", xf, w - px - 0.45, w - px + 0.45, 1.2, 2.1, -0.05, 0.02)
	_b("legno_scuro", xf, w - px - 0.55, w - px + 0.55, 1.08, 1.2, -0.12, 0.02)
	if w > 9.0:      # un'ala piu' bassa
		_b(col, xf, w, w + 3.5, 0, h - 0.8, 1.0, d - 0.5)
	_collisione(xf, w, h, d)
	case += 1


## Fienile rosso col portone bianco a croce.
func _fienile(xf: Transform3D, w: float, d: float) -> void:
	var h := 5.0
	_b("rosso", xf, 0, w, 0, h, 0, d)
	_tetto("scandole", "rosso", xf, 0, w, 0, d, h, 3.0, 0.5)
	var m := w / 2.0
	_b("legno_scuro", xf, m - 1.9, m + 1.9, 0, 3.6, -0.06, 0.02)
	for q in [[m - 1.9, m - 1.75, 0.0, 3.6], [m + 1.75, m + 1.9, 0.0, 3.6], [m - 1.9, m + 1.9, 3.45, 3.6], [m - 0.07, m + 0.07, 0.0, 3.6], [m - 1.9, m + 1.9, 1.7, 1.85]]:
		_b("bianco", xf, q[0], q[1], q[2], q[3], -0.12, -0.04)
	_b("buio", xf, m - 0.6, m + 0.6, h + 0.6, h + 1.7, -0.05, 0.02)
	_collisione(xf, w, h, d)
	case += 1


## Staccionata a pali e due traverse lungo una spezzata (coordinate del mondo).
func _staccionata(punti: Array) -> void:
	for i in punti.size() - 1:
		var a: Vector2 = punti[i]; var b: Vector2 = punti[i + 1]
		var lun := a.distance_to(b)
		if lun < 1.0: continue
		var d := (b - a) / lun
		var n := maxi(1, roundi(lun / 2.6))
		for j in n + 1:
			var p := a.lerp(b, float(j) / n)
			if not libero(p.x, p.y, 0.0, false): continue
			var g := t.ground_height(p.x, p.y)
			var xf := Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(p.x, g, p.y))
			_b("legno_grigio", xf, -0.07, 0.07, 0, 1.25, -0.07, 0.07)
			if j < n:
				var q := a.lerp(b, (j + 1.0) / n)
				if not libero(q.x, q.y, 0.0, false): continue
				var passo := lun / n
				_b("legno_grigio", xf, 0, passo, 0.5, 0.62, -0.03, 0.03)
				_b("legno_grigio", xf, 0, passo, 0.98, 1.1, -0.03, 0.03)


## Chiesetta bianca col campanile, la facciata verso il paese.
func _chiesa(xf: Transform3D) -> void:
	var w := 8.0; var d := 15.0; var h := 5.2
	_b("bianco", xf, 0, w, 0, h, 0, d)
	_tetto("scandole", "bianco", Transform3D(Basis(xf.basis.z, xf.basis.y, xf.basis.x), xf.origin), 0, d, 0, w, h, 3.2, 0.4)
	# campanile davanti, in mezzo
	var m := w / 2.0
	_b("bianco", xf, m - 1.6, m + 1.6, 0, 10.0, -2.2, 1.0)
	_b("buio", xf, m - 0.7, m + 0.7, 7.4, 9.0, -2.26, -2.15)
	_b("legno_scuro", xf, m - 1.85, m + 1.85, 10.0, 10.2, -2.45, 1.25)
	var cima := xf * Vector3(m, 14.2, -0.6)
	var ang := [xf * Vector3(m - 1.75, 10.2, -2.35), xf * Vector3(m + 1.75, 10.2, -2.35), xf * Vector3(m + 1.75, 10.2, 1.15), xf * Vector3(m - 1.75, 10.2, 1.15)]
	for i in 4:
		var a: Vector3 = ang[i]; var b: Vector3 = ang[(i + 1) % 4]
		var nn := ((a + b) / 2.0 - xf * Vector3(m, 10.2, -0.6)).normalized() * 0.9 + Vector3.UP * 0.4
		_tri("scandole", a, b, cima, nn.normalized())
	_b("legno_scuro", xf, m - 0.06, m + 0.06, 14.0, 15.6, -0.66, -0.54)
	_b("legno_scuro", xf, m - 0.5, m + 0.5, 15.0, 15.12, -0.66, -0.54)
	_b("porta", xf, m - 0.8, m + 0.8, 0, 2.7, -2.28, -2.15)
	for z: float in [3.5, 7.5, 11.5]:
		for lato in [[-0.06, 0.02], [w - 0.02, w + 0.06]]:
			_b("vetro", xf, lato[0], lato[1], 1.6, 3.8, z - 0.5, z + 0.5)
	_collisione(Transform3D(xf.basis, xf * Vector3(0, 0, -2.2)), w, h, d + 2.2)
	case += 1


## Arco d'ingresso sopra la strada col nome del paese.
func _arco(s: float, verso: float) -> void:
	var largo := t.rail_offset + 3.2
	var p := mondo(s, -largo)
	var xf := Transform3D(Basis(Vector3(v.x, 0, v.y), Vector3.UP, Vector3(u.x, 0, u.y) * verso), Vector3(p.x, t.ground_height(p.x, p.y), p.y))
	var w := largo * 2.0
	for x: float in [0.0, w]:
		_b("legno_scuro", xf, x - 0.22, x + 0.22, 0, 7.4, -0.22, 0.22)
		var c := xf * Vector3(x, 1.5, 0)
		var shape := CylinderShape3D.new(); shape.radius = 0.3; shape.height = 3.0
		var col := CollisionShape3D.new(); col.shape = shape; col.position = c
		_body.add_child(col)
	_b("legno_scuro", xf, -0.6, w + 0.6, 7.0, 7.3, -0.16, 0.16)
	_b("insegna", xf, w * 0.2, w * 0.8, 5.7, 7.0, -0.12, 0.12)
	_scritta(xf, Vector3(w / 2.0, 6.5, -0.14), "REDROCK", 0.75, w * 0.5)
	_scritta(xf, Vector3(w / 2.0, 5.95, -0.14), "POP. 66", 0.36, w * 0.5)


# ---------- il paese ----------

func vicino_casa(x: float, z: float, raggio := 1.0) -> bool:
	for m in ingombri:
		if Vector2(x, z).distance_to(m[0]) < float(m[1]) + raggio:
			return true
	return false


## Case isolate lungo tutto il percorso, nello stesso stile del paese: fattorie con capanna o casa di adobe, a volte
## il fienile e il recinto, e ogni tanto un emporio con l'insegna, la facciata verso la strada.
func sparse(quante: int) -> void:
	var n := t.pts.size()
	var messe := 0
	var prove := 0
	var empori := ["TRADING POST", "CAFE", "ROADHOUSE", "CANTINA", "STAGE STOP", "SUPPLIES"]
	while messe < quante and prove < quante * 60:
		prove += 1
		var k := _rng.randi_range(40, n - 40)
		var lato := 1.0 if _rng.randf() < 0.5 else -1.0
		var tipo := _rng.randf()
		var w := _rng.randf_range(7.0, 11.0); var d := _rng.randf_range(6.0, 8.0)
		if tipo > 0.85: w = _rng.randf_range(9.0, 12.0); d = 10.0
		var via := t.tangents[k]; via.y = 0.0; via = via.normalized()
		var fuori := t._right(k) * lato
		var dist := t.rail_offset + _rng.randf_range(9.0, 26.0)
		var c := t.pts[k] + fuori * (dist + d / 2.0)
		if dentro(c.x, c.z, 60.0) or vicino_casa(c.x, c.z, 45.0): continue
		if t._road_dist_at(c.x, c.z) < dist - 2.0: continue      # un altro tratto di strada piu' vicino
		var lo := INF; var hi := -INF
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, 0), Vector2(3, 3), Vector2(-3, 3)]:
			var g := t.ground_height(c.x + via.x * q.x * w * 0.5 + fuori.x * q.y * d * 0.5, c.z + via.z * q.x * w * 0.5 + fuori.z * q.y * d * 0.5)
			lo = minf(lo, g); hi = maxf(hi, g)
		if hi - lo > 0.7: continue
		# origine sullo spigolo sinistro della facciata, x lungo la strada, z verso il retro
		var o3 := c - fuori * (d / 2.0) - via * (w / 2.0)
		var xf := Transform3D(Basis(via, Vector3.UP, fuori), Vector3(o3.x, lo, o3.z))
		if tipo > 0.85:
			_nomi.append(empori[messe % empori.size()])
			_negozio(xf, w, d, 1, 0.0)
		elif tipo > 0.55: _adobe(xf, w, d)
		else: _capanna(xf, w, d)
		if tipo <= 0.85 and _rng.randf() < 0.4:       # il fienile di fianco, un po' piu' indietro
			var of := c + via * (w / 2.0 + _rng.randf_range(5.0, 9.0)) + fuori * _rng.randf_range(2.0, 6.0)
			if absf(t.ground_height(of.x + via.x * 5.0, of.z + via.z * 5.0) - lo) < 0.6 and absf(t.ground_height(of.x + fuori.x * 10.0, of.z + fuori.z * 10.0) - lo) < 0.8 					and t._road_dist_at(of.x, of.z) > t.rail_offset + 8.0:
				_fienile(Transform3D(Basis(via, Vector3.UP, fuori), Vector3(of.x, lo, of.z)), 9.0, 11.0)
		if _rng.randf() < 0.6:       # recinto dietro la casa
			var dietro := d / 2.0 + _rng.randf_range(8.0, 14.0)
			var p0 := c - via * (w / 2.0 + 3.0) + fuori * (d / 2.0 + 0.5); var p1 := c - via * (w / 2.0 + 3.0) + fuori * dietro
			var p2 := c + via * (w / 2.0 + 3.0) + fuori * dietro; var p3 := c + via * (w / 2.0 + 3.0) + fuori * (d / 2.0 + 0.5)
			_staccionata([Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), Vector2(p2.x, p2.z), Vector2(p3.x, p3.z)])
		messe += 1


func costruisci(rng: RandomNumberGenerator, case_sparse := 0) -> int:
	_rng = rng
	_body = StaticBody3D.new()
	t.add_child(_body)
	_nomi = NOMI.duplicate()
	# mescolati, ma SALOON, HOTEL, GENERAL STORE, BANK e SHERIFF ci sono sempre (stanno in fondo: si pescano per primi)
	var primi := _nomi.slice(0, 5); var altri := _nomi.slice(5)
	for i in range(altri.size() - 1, 0, -1):
		var j := _rng.randi() % (i + 1)
		var tmp = altri[i]; altri[i] = altri[j]; altri[j] = tmp
	_nomi = altri + primi
	var fronte := t.rail_offset + 4.6          # dove sta la facciata dei negozi
	# --- sterrato: Main Street fino ai marciapiedi, vie parallele, traverse
	for lato: float in [-1.0, 1.0]:
		var m := (t.rail_offset - 0.3 + fronte) / 2.0
		_terra("terra", mondo(-lungo - 8.0, lato * m), mondo(lungo + 8.0, lato * m), (fronte - t.rail_offset + 0.3) / 2.0, 0.05)
		for l: float in VIE:
			_terra("terra", mondo(traverse[0] - MEZZA_VIA, lato * l), mondo(traverse[-1] + MEZZA_VIA, lato * l), MEZZA_VIA, 0.07)
		for s in traverse:
			_terra("terra", mondo(s, lato * (t.road_half - 0.1)), mondo(s, lato * (VIE[-1] + MEZZA_VIA)), MEZZA_VIA, 0.09)
	# --- Main Street: negozi sui due lati, staccati solo dalle traverse
	for lato: float in [-1.0, 1.0]:
		var s := -lungo + 2.0
		while s < lungo - 8.0:
			var w := _rng.randf_range(8.0, 13.0)
			var vuoto := _rng.randf_range(0.4, 1.6)
			var salta := false
			for tr in traverse:
				if s < tr + MEZZA_VIA + 1.2 and s + w > tr - MEZZA_VIA - 1.2:
					s = tr + MEZZA_VIA + 1.3; salta = true
			if salta: continue
			# lungo la via si va sempre "a destra della facciata": a sinistra del percorso si conta al contrario
			var xf := _rif(s if lato < 0.0 else s + w, lato * fronte, u * (1.0 if lato < 0.0 else -1.0), v * lato)
			_negozio(xf, w, _rng.randf_range(9.0, 13.0), 2 if _rng.randf() < 0.45 else 1, vuoto)
			s += w + vuoto
	# --- le file dietro: capanne, adobe, fienili sui due fianchi di ogni via
	var cortili := []
	for lato: float in [-1.0, 1.0]:
		for iv in VIE.size():
			var l: float = VIE[iv]
			for fianco: float in [-1.0, 1.0]:      # -1 verso la Main Street, +1 verso fuori
				var rado := 0.45 if (iv == VIE.size() - 1 and fianco > 0.0) else 0.12
				var s := traverse[0] + MEZZA_VIA + _rng.randf_range(3.0, 6.0)
				while s < traverse[-1] - MEZZA_VIA - 8.0:
					var tipo := _rng.randf()
					var w := _rng.randf_range(7.0, 11.0)
					var d := _rng.randf_range(6.0, 8.0)
					if tipo > 0.9: w = 10.0; d = 12.0
					var occupato := false
					for tr in traverse:
						if s < tr + MEZZA_VIA + 3.0 and s + w > tr - MEZZA_VIA - 3.0:
							s = tr + MEZZA_VIA + _rng.randf_range(3.0, 5.0); occupato = true
					if occupato: continue
					# in fondo alla traversa di mezzo stanno la chiesa e la torre dell'acqua
					if iv == VIE.size() - 1 and fianco > 0.0 and s < 16.0 and s + w > -16.0:
						s = 16.0; continue
					if _rng.randf() < rado:
						s += w + _rng.randf_range(4.0, 9.0); continue
					var arretra := MEZZA_VIA + _rng.randf_range(3.5, 5.0)
					var ll := lato * (l + fianco * arretra)
					var retro := v * lato * fianco
					var dritto := (lato * fianco) < 0.0
					var xf := _rif(s if dritto else s + w, ll, u * (1.0 if dritto else -1.0), retro)
					if tipo > 0.9: _fienile(xf, w, d)
					elif tipo > 0.62: _adobe(xf, w, d)
					else: _capanna(xf, w, d)
					# cortile recintato dietro e ai fianchi (una casa su due)
					if _rng.randf() < 0.55:
						var f0 := lato * (l + fianco * (arretra + 0.5)); var f1 := lato * (l + fianco * (arretra + d + _rng.randf_range(4.0, 7.0)))
						cortili.append([mondo(s - 2.0, f0), mondo(s - 2.0, f1), mondo(s + w + 2.0, f1), mondo(s + w + 2.0, f0)])
					s += w + _rng.randf_range(5.0, 11.0)
	# --- chiesa (a sinistra) e torre dell'acqua (a destra) in fondo alla traversa di mezzo
	var fondo: float = VIE[-1] + MEZZA_VIA + 5.0
	_chiesa(_rif(-4.0, -fondo, u, -v))
	if Scenery.exists("desert_western_watertower"):
		var p := mondo(0.0, fondo + 6.0)
		var torre := Scenery.instance("desert_western_watertower", 16.0)
		torre.position = Vector3(p.x, t.ground_height(p.x, p.y) - 0.2, p.y)
		t.add_child(torre)
		var shape := CylinderShape3D.new(); shape.radius = 3.5; shape.height = 12.0
		var col := CollisionShape3D.new(); col.shape = shape; col.position = torre.position + Vector3(0, 6, 0)
		_body.add_child(col)
		ingombri.append([p, 6.0])
	for c in cortili:
		_staccionata(c)
	# un recinto per i cavalli a ogni capo del paese
	for capo: float in [-1.0, 1.0]:
		var s0 := capo * (lungo + 2.0); var s1 := capo * (lungo + 18.0)
		var l0 := -capo * 20.0; var l1 := -capo * 39.0
		_staccionata([mondo(s0, l0), mondo(s1, l0), mondo(s1, l1), mondo(s0, l1), mondo(s0, l0)])
		_arco(capo * (lungo + 10.0), 1.0)
	if case_sparse > 0:
		sparse(case_sparse)
	# --- si disegna: una mesh per materiale
	var assi: Texture2D = load("res://assets/western/planks.png")
	var scandole: Texture2D = load("res://assets/western/shingles.png")
	var colori := {
		"legno": [Color(0.5, 0.36, 0.24), assi], "legno_scuro": [Color(0.3, 0.21, 0.15), assi], "legno_grigio": [Color(0.48, 0.46, 0.42), assi],
		"rosso": [Color(0.45, 0.2, 0.16), assi], "ocra": [Color(0.62, 0.48, 0.27), assi], "verde": [Color(0.36, 0.42, 0.33), assi],
		"azzurro": [Color(0.4, 0.48, 0.52), assi], "crema": [Color(0.72, 0.65, 0.52), assi], "bianco": [Color(0.8, 0.77, 0.7), assi],
		"assi": [Color(0.5, 0.39, 0.28), assi], "porta": [Color(0.3, 0.2, 0.13), assi], "insegna": [Color(0.82, 0.74, 0.56), null],
		"tetto": [Color(0.3, 0.26, 0.23), null], "scandole": [Color(0.46, 0.36, 0.28), scandole], "adobe": [Color(0.66, 0.45, 0.32), null],
		"adobe_chiaro": [Color(0.75, 0.62, 0.47), null], "pietra": [Color(0.5, 0.46, 0.42), null], "vetro": [Color(0.12, 0.14, 0.17), null],
		"buio": [Color(0.07, 0.06, 0.06), null], "terra": [Color(0.47, 0.32, 0.21), null], "lanterna": [Color(1.0, 0.8, 0.45), null],
	}
	for nome in _st:
		var mesh: ArrayMesh = (_st[nome] as SurfaceTool).commit()
		if mesh == null or mesh.get_surface_count() == 0: continue
		var dati: Array = colori.get(nome, [Color.MAGENTA, null])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = dati[0]
		mat.roughness = 1.0
		if dati[1] != null:
			mat.albedo_texture = dati[1]
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if nome == "lanterna":
			mat.emission_enabled = true; mat.emission = Color(1.0, 0.75, 0.4); mat.emission_energy_multiplier = 2.5
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.name = "Western_" + String(nome)
		if nome == "terra":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.add_child(mi)
	return case
