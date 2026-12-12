class_name NewDelhi
extends Mountain
## NEW DELHI (4/12/2026, Stefano: "si parte da una citta' fitta, fatiscente, stretta, piena di traffico, poi si sale
## in montagna e poi si ridiscende in citta'"). Mappa tracks/delhi.txt: gomiti fra i palazzi, salita al 4% sulle
## colline, discesa e di nuovo in citta'. La citta' e' fatta delle nostre case strette una all'altra, in due file,
## con fili della luce su tutti e due i lati e cianfrusaglie; aria calda e velata.

## La citta': frazioni del giro dalla partenza (all'inizio e alla fine del giro).
const CITTA := [[0.0, 0.3], [0.8, 1.0]]
## Nitro-Races 4/12/2026 (kit New Delhi): case indiane di cemento scolorito e file di botteghe con le saracinesche
## (libreria modulare, assets/edifici_nostri), con i serbatoi neri dell'acqua sui tetti; neem e banyan nei boschi.
const CASE := ["casa_indiana", "negozio_indiano"]

var _citta_pts := PackedVector2Array()
var _citta_box := Rect2()


func _init() -> void:
	super()
	tinta_rocce = Color(0.8, 0.62, 0.48)   # 8/12: rocce nostre in 3D, del colore della roccia del posto
	usura = 0.6; tinta_crepe = Color(0.55, 0.45, 0.32)   # 6/12: asfalto rovinato con polvere nelle crepe
	layout_id = "delhi"
	rng_seed = 9191
	noise_seed = 91
	road_floor = 4.0
	snow_line = 100000.0
	tree_tries = 6000
	traffico = TRAFFICO_CITTA + TRAFFICO_FUORI   # 10/12: 36 in citta' + 8 sul resto del giro (era 22, prima 16)
	extent = 1600.0
	scenery_trees = ["nostro_neem", "nostro_neem", "nostro_banyan", "nostro_albero"]
	# 5/12 (Stefano: "terreno troppo verde... piu' desertico"): ciuffi d'erba secchi, color paglia, e la meta'.
	grass_color = Color(1.25, 0.95, 0.55)
	grass_amount = 0.5


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["City and hills", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Side roads", _costruisci_strade],
		["City", _build_city],
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Scenery", func(): Roadside.dress(self, "delhi")],
		["Racing line", _build_racing_line],
	]


func _in_citta(x: float, z: float) -> float:
	if _citta_pts.is_empty():
		var n := pts.size()
		for c in CITTA:
			var f: float = c[0] - 0.02
			while f < c[1] + 0.02:
				var p := pts[(start_i + int(f * n) + n) % n]
				_citta_pts.append(Vector2(p.x, p.z))
				f += 0.01
		_citta_box = Rect2(_citta_pts[0], Vector2.ZERO)
		for t in _citta_pts: _citta_box = _citta_box.expand(t)
		_citta_box = _citta_box.grow(170.0)
	if not _citta_box.has_point(Vector2(x, z)):
		return 0.0
	var d := INF
	for t in _citta_pts:
		d = minf(d, t.distance_to(Vector2(x, z)))
	return 1.0 - smoothstep(80.0, 170.0, d)


## In citta' piano; fuori colline e montagne che salgono allontanandosi dal giro. (10/12: la citta' delle zone verdi
## la spiana _natural, piu' sotto.)
func _natural_prima(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var monti := maxf(0.0, r - _reach - 40.0) * (0.7 + 0.5 * _noise.get_noise_2d(x * 2.5 + 900.0, z * 2.5))
	var colle := 22.0 + _noise.get_noise_2d(x, z) * 40.0 + monti
	return lerpf(colle, 5.0 + _noise.get_noise_2d(x * 3.0, z * 3.0) * 1.0, _in_citta(x, z))


## Un serbatoio nero dell'acqua (a volte due) su ogni tetto delle case indiane, tutti in una MultiMesh.
## Il tetto e' il piano rivolto in alto piu' alto e piu' grande di 8 m2 (il tetto vero o il locale delle scale).
static var _tetti := {}   # mesh -> [Vector3 centro del tetto, Vector2 mezze misure]
func _serbatoi() -> void:
	var xfs := []
	for mi in find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).mesh
		if m == null or not ("casa_indiana" in m.resource_path or "negozio_indiano" in m.resource_path): continue
		if not _tetti.has(m): _tetti[m] = _tetto(m)
		var t: Array = _tetti[m]
		if t.is_empty(): continue
		var g := (mi as MeshInstance3D).global_transform
		var quanti := 1 if _rng.randf() < 0.6 else 2
		for q in quanti:
			var off := Vector3(_rng.randf_range(-1, 1) * (t[1] as Vector2).x * 0.5, 0, _rng.randf_range(-1, 1) * (t[1] as Vector2).y * 0.5)
			xfs.append(Transform3D(g.basis.orthonormalized() * Basis(Vector3.UP, _rng.randf() * TAU), g * ((t[0] as Vector3) + off)))
	if xfs.is_empty(): return
	var mesh: Mesh = (load("res://arte/piante_nostre/serbatoio_mesh.res") as Mesh)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xfs.size()
	for i in xfs.size(): mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.name = "Serbatoi"; mmi.visibility_range_end = 200.0
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


static func _tetto(m: Mesh) -> Array:
	var livelli := {}   # quota (5 cm) -> [area, somma dei centri pesata, min xz, max xz]
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx = a[Mesh.ARRAY_INDEX]
		var n := (idx as PackedInt32Array).size() if idx != null else v.size()
		for i in range(0, n, 3):
			var p0: Vector3 = v[idx[i] if idx != null else i]; var p1: Vector3 = v[idx[i + 1] if idx != null else i + 1]; var p2: Vector3 = v[idx[i + 2] if idx != null else i + 2]
			var cr := (p1 - p0).cross(p2 - p0)
			if cr.length() < 1e-6 or absf(cr.normalized().y) < 0.95: continue
			var k := roundi(p0.y * 20.0)
			var e: Array = livelli.get(k, [0.0, Vector3.ZERO, Vector2(INF, INF), Vector2(-INF, -INF)])
			var area := cr.length() / 2.0
			e[0] += area; e[1] += (p0 + p1 + p2) / 3.0 * area
			for p in [p0, p1, p2]:
				e[2] = (e[2] as Vector2).min(Vector2(p.x, p.z)); e[3] = (e[3] as Vector2).max(Vector2(p.x, p.z))
			livelli[k] = e
	var quote := livelli.keys(); quote.sort(); quote.reverse()
	for k in quote:
		var e: Array = livelli[k]
		if e[0] >= 8.0:
			var c: Vector3 = e[1] / e[0]
			return [Vector3(c.x, k / 20.0, c.z), ((e[3] as Vector2) - (e[2] as Vector2)) / 2.0 - Vector2(0.8, 0.8)]
	return []


## 5/12 (Stefano): terra arida e polverosa al posto del prato, come la piana del Gange d'estate e le colline del
## Ridge: sabbia color ocra, bordi della strada di terra battuta grigio-ocra, roccia color arenaria.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/gray_rocks_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.12, 0.9, 0.68))
	mat.set_shader_parameter("grass_scale", 0.035)
	mat.set_shader_parameter("rock_tint", Vector3(1.2, 0.9, 0.7))
	mat.set_shader_parameter("cemento_tint", Vector3(0.62, 0.55, 0.45))   # 10/12: terra battuta polverosa fra le case
	return mat


func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _in_citta(x, z) < 0.2 and _peso_citta(x, z, 12.0) <= 0.0 and _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + 3.0


## 10/12: il terreno della citta' fra le case e' battuto e pavimentato, color polvere.
func _cemento(_kk: int, _d: float, x: float, z: float) -> float:
	return _peso_citta(x, z, 15.0) * 0.8


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.95
			env.fog_light_color = Color(0.80, 0.70, 0.54)   # smog caldo e polvere (4/12: "molto sporchi e polverosi")
			env.fog_density = 0.0019
			env.adjustment_saturation = 0.82
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-45, 75, 0)
			sun.light_color = Color(1.0, 0.88, 0.7)
			sun.light_energy = 1.35


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 110, cos(t) * 380), c + Vector3(0, 10, 0)]


# ---------- 10/12/2026: la citta' fitta nelle due zone verdi, le vie, i due tagli, piu' traffico ----------
# Stefano (mappa segnata sulla minimappa 1400 px, lato 1664 m): "le due aree circondate dai segni verdi vanno
# totalmente ricoperte di case... circondate da 1000 stradine che si intrecciano tra loro, tutte che rientrano sulla
# strada principale... lo spazio di terreno prima del guardrail va eliminato... eliminiamo i guardrail in citta' e
# all'interno della parte cittadina triplichiamo il traffico... le due strade rosse (i tagli)".

const StradinaLib := preload("res://scripts/stradina.gd")
const PX := 1664.0 / 1400.0
## Le due zone verdi insieme (fuori dalla meta' nord del giro e dentro fino alla riga verde), in pixel della minimappa.
const CITTA_PX := [Vector2(160, 615), Vector2(148, 470), Vector2(200, 300), Vector2(300, 240), Vector2(420, 205),
	Vector2(560, 118), Vector2(700, 130), Vector2(800, 152), Vector2(1000, 255), Vector2(1130, 380), Vector2(1195, 510),
	Vector2(1228, 700), Vector2(1120, 730), Vector2(1070, 690), Vector2(1030, 660), Vector2(1020, 606), Vector2(800, 608),
	Vector2(600, 604), Vector2(380, 592), Vector2(345, 632), Vector2(250, 624)]
## I due tagli (segni rossi): a) dal rettilineo nord giu' fino al lato ovest; b) dalla curva a est giu' fino a sud-est.
const TAGLIO_A_PX := [Vector2(542, 330), Vector2(488, 362), Vector2(440, 398), Vector2(412, 470), Vector2(384, 545), Vector2(357, 628)]
const TAGLIO_B_PX := [Vector2(821, 470), Vector2(821, 535), Vector2(826, 610), Vector2(872, 682), Vector2(930, 770),
	Vector2(984, 832), Vector2(980, 888)]
const TAGLIO_MEZZA := 3.6       # una corsia per senso (come il lungolago di Italian Lakes)
const VIA_MEZZA := 2.5          # le vie della citta': 5 m d'asfalto, ci passano due auto piano
const PASSO_X := 42.0           # una via nord-sud ogni ~42 m
const PASSO_Z := 36.0           # una via est-ovest ogni ~36 m
const FRONTE_PISTA := 9.0       # le case sulla pista: facciata a 9 m dal centro (3 m di marciapiede, niente prato)
const CITTA_Y := 5.0
const ZONA := 200.0             # case e vie a pezzi di 200 m: si disegnano solo quelli vicini
## 10/12 (FPS: 3700 case da 2500-7800 triangoli): a pezzi di 80 m; quelle sulla pista si vedono fino a 300 m e fanno
## ombra, quelle sulle vie fino a 190 m, quelle dentro gli isolati fino a 140 m, senza ombra.
## Le case dentro gli isolati (dalla strada non si vedono, si vedono i tetti da lontano) sono blocchi di intonaco dei
## colori delle case indiane, 12 triangoli l'uno invece di 5000: sono quasi la meta' delle case.
const ZONA_CASE := 100.0
const VISTA := [300.0, 150.0, 260.0]
const INTONACI := [Color(0.55, 0.74, 0.72), Color(0.74, 0.8, 0.52), Color(0.86, 0.62, 0.34), Color(0.85, 0.8, 0.68),
	Color(0.85, 0.6, 0.62), Color(0.62, 0.74, 0.82), Color(0.8, 0.72, 0.6)]
## 10/12: traffico triplicato in citta' (Stefano: "almeno 30 auto a giro devono incrociare i nostri giocatori")
const TRAFFICO_CITTA := 36
const TRAFFICO_FUORI := 8
const MODELLI_NEGOZI := ["negozio_indiano_001", "negozio_indiano_002", "negozio_indiano_003", "negozio_indiano_004"]
const MODELLI_CASE := ["casa_indiana_001", "casa_indiana_002", "casa_indiana_003", "casa_indiana_004", "casa_indiana_005", "casa_indiana_006"]

var _citta := PackedVector2Array()
var _cbox := Rect2()
var tagli: Array = []           # [PackedVector3Array] un punto ogni 2 m
var _tagli_k: Array = []        # [Vector2i] campioni del giro ai due capi di ogni taglio
var _tagli_rado: Array = []     # [PackedVector2Array] punti ogni 6 m, per le distanze
var vie: Array = []             # [[PackedVector3Array, alza]] le vie della citta'
var _occ := PackedByteArray()   # celle da 1 m sulla citta': 0 libero, 1 strada/marciapiede, 2 casa
var _ow := 0
var _oh := 0
var _o0 := Vector2.ZERO
var case_messe: Array = []      # [modello, Transform3D, Vector3 misure, tipo (0 pista, 1 vie, 2 dentro)]
var _lane_citta: Curve3D
var _n_lane_citta := 0


static func _m(p: Vector2) -> Vector2:
	return (p - Vector2(700, 700)) * PX


func _peso_citta(x: float, z: float, bordo := 40.0) -> float:
	if _citta.is_empty() or not _cbox.grow(bordo + 5.0).has_point(Vector2(x, z)): return 0.0
	return Paesino.peso(_citta, Vector2(x, z), bordo)


func _make_road_line() -> void:
	super._make_road_line()
	_citta.clear()
	for p: Vector2 in CITTA_PX: _citta.append(_m(p))
	_cbox = Paesino.scatola(_citta)
	tagli.clear(); _tagli_k.clear(); _tagli_rado.clear()
	for disegno in [TAGLIO_A_PX, TAGLIO_B_PX]:
		_fai_taglio(disegno)
	_fai_vie()
	var lunghi := []
	for t: PackedVector3Array in tagli: lunghi.append(t.size() * 2)
	print("[delhi] citta' %d x %d m, tagli %s m, %d vie" % [_cbox.size.x, _cbox.size.y, lunghi, vie.size()])


## Un taglio dal disegno: Catmull-Rom sui punti, i capi sul punto del giro piu' vicino, un punto ogni 2 m.
func _fai_taglio(disegno: Array) -> void:
	var guida: Array[Vector2] = []
	for p: Vector2 in disegno: guida.append(_m(p))
	var ka := nearest(Vector3(guida[0].x, 0, guida[0].y))
	var kb := nearest(Vector3(guida[guida.size() - 1].x, 0, guida[guida.size() - 1].y))
	guida[0] = Vector2(pts[ka].x, pts[ka].z)
	guida[guida.size() - 1] = Vector2(pts[kb].x, pts[kb].z)
	var fitta: Array[Vector2] = []
	for i in guida.size() - 1:
		var p0 := guida[maxi(i - 1, 0)]; var p1 := guida[i]; var p2 := guida[i + 1]; var p3 := guida[mini(i + 2, guida.size() - 1)]
		var passi := maxi(2, int(p1.distance_to(p2)))
		for j in passi:
			var t := float(j) / passi; var t2 := t * t; var t3 := t2 * t
			fitta.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	fitta.append(guida[guida.size() - 1])
	var linea := PackedVector3Array()
	var rado := PackedVector2Array()
	var resto := 2.0
	for i in fitta.size():
		if i > 0: resto += fitta[i].distance_to(fitta[i - 1])
		if resto >= 2.0 or i == fitta.size() - 1:
			linea.append(Vector3(fitta[i].x, 0.0, fitta[i].y)); resto = 0.0
			if linea.size() % 3 == 1: rado.append(fitta[i])
	tagli.append(linea); _tagli_k.append(Vector2i(ka, kb)); _tagli_rado.append(rado)


func _vicino_taglio(p: Vector2) -> float:
	var d := INF
	for r: PackedVector2Array in _tagli_rado:
		for q in r: d = minf(d, p.distance_squared_to(q))
	return sqrt(d)


## Le vie: una griglia un po' storta (le vie vanno un poco di qua e di la'), con qualche tratto che manca (vicoli
## ciechi e isolati piu' grandi), tutta dentro la citta'. Le vie passano anche attraverso la pista: li' sono incroci.
func _fai_vie() -> void:
	vie.clear()
	var rng := RandomNumberGenerator.new(); rng.seed = 1012
	var xs: Array[float] = []; var zs: Array[float] = []
	var x := _cbox.position.x + PASSO_X * 0.6
	while x < _cbox.end.x: xs.append(x + rng.randf_range(-7.0, 7.0)); x += PASSO_X
	var z := _cbox.position.y + PASSO_Z * 0.6
	while z < _cbox.end.y: zs.append(z + rng.randf_range(-6.0, 6.0)); z += PASSO_Z
	for xv in xs: _via(Vector2(xv, _cbox.position.y), Vector2(0, 1), _cbox.size.y, zs, rng, 0.0)
	for zv in zs: _via(Vector2(_cbox.position.x, zv), Vector2(1, 0), _cbox.size.x, xs, rng, 0.03)


func _via(da: Vector2, dir: Vector2, lungo: float, incroci: Array[float], rng: RandomNumberGenerator, alza: float) -> void:
	var lato := Vector2(-dir.y, dir.x)
	var fase := rng.randf() * TAU
	var storta := rng.randf_range(1.0, 3.5)
	var tratti: Array = []   # tratti fra un incrocio e l'altro
	var cur := PackedVector3Array()
	var s := 0.0
	var prossimo := 0
	var a_x := absf(dir.x) > 0.5
	while s <= lungo:
		var p := da + dir * s + lato * storta * sin(s / 37.0 + fase)
		var dentro := Paesino.dist_bordo(_citta, p) > 6.0 and _vicino_taglio(p) > TAGLIO_MEZZA + 0.6
		if dentro:
			cur.append(Vector3(p.x, -100.0, p.y))
		elif cur.size() > 0:
			tratti.append(cur); cur = PackedVector3Array()
		# a ogni incrocio si chiude un tratto (e il prossimo comincia dallo stesso punto)
		var coord := p.x if a_x else p.y
		if prossimo < incroci.size() and coord >= incroci[prossimo]:
			prossimo += 1
			if cur.size() > 1:
				tratti.append(cur); cur = PackedVector3Array([cur[cur.size() - 1]])
		s += 2.0
	if cur.size() > 1: tratti.append(cur)
	# qualche tratto manca (vicoli e isolati piu' grandi), ma non quelli che arrivano sulla pista
	var tenuti := PackedVector3Array()
	for t: PackedVector3Array in tratti:
		var sulla_pista := false
		for q in [t[0], t[t.size() - 1]]:
			if _road_dist_near(q.x, q.z) < FRONTE_PISTA + 12.0: sulla_pista = true
		if t.size() < 4 or (not sulla_pista and rng.randf() < 0.17):
			if tenuti.size() > 1: vie.append([tenuti, alza])
			tenuti = PackedVector3Array(); continue
		if tenuti.size() > 0 and tenuti[tenuti.size() - 1].distance_to(t[0]) > 2.5:
			if tenuti.size() > 1: vie.append([tenuti, alza])
			tenuti = PackedVector3Array()
		for i in t.size():
			if tenuti.size() > 0 and i == 0 and tenuti[tenuti.size() - 1].distance_to(t[0]) < 0.1: continue
			tenuti.append(t[i])
	if tenuti.size() > 1: vie.append([tenuti, alza])


## distanza dal centro del giro (prima che ci sia il terreno: dai punti del tracciato)
func _road_dist_near(x: float, z: float) -> float:
	var k := nearest(Vector3(x, 0, z))
	return Vector2(pts[k].x - x, pts[k].z - z).length()


## Citta' piana, attorno colline e montagne come prima.
func _natural(x: float, z: float) -> float:
	var prima := _natural_prima(x, z)
	var w := _peso_citta(x, z)
	if w <= 0.0: return prima
	return lerpf(prima, CITTA_Y + _noise.get_noise_2d(x * 3.0, z * 3.0) * 0.4, w)


## I tagli: profilo dolce fra i due capi, poi il terreno sagomato attorno (come il taglio di Alpine). Si fa una volta,
## dopo le scarpate della strada e prima delle mesh del terreno.
var _spianato := false

func _terrain_chunk(x0: int, z0: int, mat: Material) -> ArrayMesh:
	if not _spianato:
		_spianato = true
		_spiana_tagli()
		# il terreno della citta' e' pavimentato anche lontano dalla pista (dove _road_d e' INF il cemento non c'e')
		for i in _road_d.size():
			if _road_d[i] == INF:
				var x := _min.x + (i % _gw) * cella; var z := _min.y + (i / _gw) * cella
				if _peso_citta(x, z, 15.0) > 0.0: _road_d[i] = 9999.0
	return super._terrain_chunk(x0, z0, mat)


func _spiana_tagli() -> void:
	var quanti := 0
	for ti in tagli.size():
		var linea: PackedVector3Array = tagli[ti]
		var kab: Vector2i = _tagli_k[ti]
		var n := linea.size()
		var h := PackedFloat32Array()
		for c in linea: h.append(ground_height(c.x, c.z) + 0.1)
		for giro in 6:
			var m := h.duplicate()
			for i in range(0, n):
				var somma := 0.0; var q := 0
				for j in range(maxi(i - 15, 0), mini(i + 16, n)):
					somma += h[j]; q += 1
				m[i] = somma / q
			h = m
		# i capi alla quota della pista con una rampa su tutta la lunghezza (niente gradino dove si stacca)
		var da := pts[kab.x].y + 0.015 - h[0]; var a := pts[kab.y].y + 0.015 - h[n - 1]
		for i in n: h[i] += lerpf(da, a, float(i) / (n - 1))
		# al massimo 7% di pendenza (0,14 m ogni 2 m): avanti e indietro finche' torna, i capi fermi
		for giro in 20:
			for i in range(1, n - 1): h[i] = clampf(h[i], h[i - 1] - 0.14, h[i - 1] + 0.14)
			for i in range(n - 2, 0, -1): h[i] = clampf(h[i], h[i + 1] - 0.14, h[i + 1] + 0.14)
		# e di nuovo lisciato un poco (niente spigoli dove il limite ha tagliato)
		for giro in 3:
			var m2 := h.duplicate()
			for i in range(1, n - 1): m2[i] = (h[maxi(i - 3, 0)] + h[i - 1] + h[i] + h[i + 1] + h[mini(i + 3, n - 1)]) / 5.0
			h = m2
		var ripida := 0.0
		var dbg := []
		for i in range(0, n, 10): dbg.append(snappedf(h[i], 0.1))
		print("[delhi] profilo taglio %d: %s" % [ti, dbg])
		for i in n:
			linea[i].y = h[i]
			if i > 0: ripida = maxf(ripida, absf(h[i] - h[i - 1]) / 2.0)
		tagli[ti] = linea
		var box := Rect2(Vector2(linea[0].x, linea[0].z), Vector2.ZERO)
		for c in linea: box = box.expand(Vector2(c.x, c.z))
		box = box.grow(32.0)
		var flat_r := rail_offset + 4.0
		var gx0 := clampi(floori((box.position.x - _min.x) / cella), 0, _gw - 1)
		var gx1 := clampi(ceili((box.end.x - _min.x) / cella), 0, _gw - 1)
		var gz0 := clampi(floori((box.position.y - _min.y) / cella), 0, _gw - 1)
		var gz1 := clampi(ceili((box.end.y - _min.y) / cella), 0, _gw - 1)
		for gz in range(gz0, gz1 + 1):
			for gx in range(gx0, gx1 + 1):
				var x := _min.x + gx * cella; var z := _min.y + gz * cella
				var vi := 0; var vd := INF
				for j in range(0, n, 2):
					var e := Vector2(linea[j].x - x, linea[j].z - z).length_squared()
					if e < vd: vd = e; vi = j
				vd = sqrt(vd)
				var w := 1.0 - smoothstep(TAGLIO_MEZZA + 2.5, TAGLIO_MEZZA + 26.0, vd)
				if w <= 0.0: continue
				var i := gz * _gw + gx
				w *= smoothstep(flat_r, flat_r + 8.0, _road_d[i])
				_heights[i] = lerpf(_heights[i], h[vi] - 0.08, w)
				quanti += 1
		print("[delhi] taglio %d: %d m, da quota %.1f a %.1f, pendenza massima %.1f%%" % [ti, n * 2, h[0], h[n - 1], ripida * 100.0])
	print("[delhi] terreno dei tagli sagomato: %d vertici" % quanti)


## Niente guardrail in citta' (Stefano: "eliminiamo i guardrail in citta'"), e un varco dove escono i tagli.
func _build_rails() -> void:
	var varchi: Array[Vector3] = []
	for linea: PackedVector3Array in tagli:
		for verso in [1, -1]:
			var i := 0 if verso == 1 else linea.size() - 1
			while i >= 0 and i < linea.size() and _dist_strada_vera(linea[i].x, linea[i].z) < rail_offset + 1.0:
				i += verso
			varchi.append(linea[clampi(i, 0, linea.size() - 1)])
	StradinaLib.guardrail_svasati(self, func(k: int, side: float) -> bool:
		var q := pts[k] + _right(k) * side * rail_offset
		if _peso_citta(q.x, q.z, 30.0) > 0.0 or _in_citta(q.x, q.z) > 0.5: return true
		for u in varchi:
			if Vector2(q.x - u.x, q.z - u.z).length() < 10.0: return true
		return false)


## I tagli (due corsie strette con la mezzeria) e le vie della citta' (asfalto vecchio e polveroso, niente righe),
## queste a pezzi di ZONA m con la loro collisione.
func _costruisci_strade() -> void:
	for i in tagli.size():
		StradinaLib.costruisci(self, tagli[i], TAGLIO_MEZZA, "Taglio%d" % i, true, Color(1.05, 1.02, 0.97))
	var asfalto := StradinaLib.materiale_asfalto(Color(1.18, 1.1, 0.98))
	var zone := {}
	var metri := 0.0
	for v: Array in vie:
		var linea: PackedVector3Array = v[0]; var alza: float = v[1]
		var n := linea.size()
		var prima := []
		var lungo := 0.0
		for i in n:
			var c := linea[i]
			var avanti := linea[mini(i + 1, n - 1)] - linea[maxi(i - 1, 0)]; avanti.y = 0.0
			var dx := Vector3(-avanti.z, 0, avanti.x).normalized()
			var d_strada := _dist_strada_vera(c.x, c.z)
			if d_strada < road_half - 0.5:
				prima = []; continue
			var y := -INF
			for o: float in [-VIA_MEZZA, 0.0, VIA_MEZZA]:
				y = maxf(y, ground_height(c.x + dx.x * o, c.z + dx.z * o) + 0.06 + alza)
			if d_strada < rail_offset + 8.0:
				y = lerpf(pts[nearest(c)].y + 0.015, y, smoothstep(rail_offset, rail_offset + 8.0, d_strada))
			var q := Vector3(c.x, y, c.z)
			var riga := [q - dx * VIA_MEZZA, q + dx * VIA_MEZZA]
			if not prima.is_empty():
				var chiave := Vector2i(floori(c.x / ZONA), floori(c.z / ZONA))
				if not zone.has(chiave):
					var st0 := SurfaceTool.new(); st0.begin(Mesh.PRIMITIVE_TRIANGLES); zone[chiave] = st0
				var st: SurfaceTool = zone[chiave]
				var u0 := lungo / 6.0; lungo += 2.0; var u1 := lungo / 6.0
				for w in [[prima[0], 0.0, u0], [prima[1], 1.0, u0], [riga[1], 1.0, u1], [prima[0], 0.0, u0], [riga[1], 1.0, u1], [riga[0], 0.0, u1],
						[prima[0], 0.0, u0], [riga[1], 1.0, u1], [prima[1], 1.0, u0], [prima[0], 0.0, u0], [riga[0], 0.0, u1], [riga[1], 1.0, u1]]:
					st.set_normal(Vector3.UP); st.set_uv(Vector2(w[1], w[2])); st.add_vertex(w[0])
				metri += 2.0
			prima = riga
	var corpo := StaticBody3D.new(); corpo.name = "CollisioneVie"; add_child(corpo)
	for chiave in zone:
		var mesh := (zone[chiave] as SurfaceTool).commit()
		var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = asfalto; mi.name = "Vie"
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		var forma := mesh.create_trimesh_shape(); forma.backface_collision = true
		var col := CollisionShape3D.new(); col.shape = forma; corpo.add_child(col)
	print("[delhi] vie della citta': %d m d'asfalto in %d pezzi" % [metri, zone.size()])


# ---------- le case ----------

func _cella(p: Vector2) -> int:
	var cx := floori(p.x - _o0.x); var cz := floori(p.y - _o0.y)
	if cx < 0 or cz < 0 or cx >= _ow or cz >= _oh: return -1
	return cz * _ow + cx


func _segna_disco(p: Vector2, r: float, v: int) -> void:
	for dz in range(-ceili(r), ceili(r) + 1):
		for dx in range(-ceili(r), ceili(r) + 1):
			if dx * dx + dz * dz > r * r: continue
			var i := _cella(p + Vector2(dx, dz))
			if i >= 0 and _occ[i] < v: _occ[i] = v


func _occupa_strade() -> void:
	var box := _cbox.grow(12.0)
	_o0 = box.position; _ow = ceili(box.size.x); _oh = ceili(box.size.y)
	_occ.resize(_ow * _oh); _occ.fill(0)
	for k in pts.size():
		var p := Vector2(pts[k].x, pts[k].z)
		if box.grow(FRONTE_PISTA).has_point(p): _segna_disco(p, FRONTE_PISTA - 0.4, 1)
	for t: PackedVector3Array in tagli:
		for c in t: _segna_disco(Vector2(c.x, c.z), TAGLIO_MEZZA + 1.6, 1)
	for v: Array in vie:
		for c: Vector3 in v[0]: _segna_disco(Vector2(c.x, c.z), VIA_MEZZA + 0.9, 1)


static var _misure := {}   # modello -> AABB in grandezza vera
static var _senza_contorno := {}   # mesh -> copia con i materiali B2 senza contorno

func _misura(modello: String) -> AABB:
	if not _misure.has(modello):
		Scenery.parts("nostro_" + modello, 1.0)
		_misure[modello] = Scenery._bounds["nostro_" + modello]
	return _misure[modello]


## Prova a mettere una casa larga w e profonda d con il centro in c e la facciata verso `fronte`; se ci sta la segna.
func _prova_casa(c: Vector2, fronte: Vector2, w: float, d: float) -> bool:
	var r := Vector2(-fronte.y, fronte.x)
	var mezza := Vector2(w, d) / 2.0
	var est := absf(r.x) * mezza.x + absf(fronte.x) * mezza.y
	var esz := absf(r.y) * mezza.x + absf(fronte.y) * mezza.y
	for angolo in [c + r * mezza.x + fronte * mezza.y, c - r * mezza.x + fronte * mezza.y, c + r * mezza.x - fronte * mezza.y, c - r * mezza.x - fronte * mezza.y]:
		if not Geometry2D.is_point_in_polygon(angolo, _citta): return false
	var celle := PackedInt32Array()
	for z in range(floori(c.y - esz), ceili(c.y + esz) + 1):
		for x in range(floori(c.x - est), ceili(c.x + est) + 1):
			var q := Vector2(x + 0.5, z + 0.5) - c
			if absf(q.dot(r)) > mezza.x - 0.25 or absf(q.dot(fronte)) > mezza.y - 0.25: continue
			var i := _cella(Vector2(x + 0.5, z + 0.5))
			if i < 0 or _occ[i] != 0: return false
			celle.append(i)
	for i in celle: _occ[i] = 2
	return true


var _tipo := 0

func _metti(modello: String, c: Vector2, fronte: Vector2, b: AABB) -> void:
	# come le case dei paesi (Mountain._paese): la facciata (-z del modello) verso la strada
	var basis := Basis.looking_at(Vector3(fronte.x, 0, fronte.y), Vector3.UP)
	case_messe.append([modello, Transform3D(basis, Vector3(c.x, 0, c.y)), b.size, _tipo])


## Una fila di case lungo una linea, dal lato `lato`, con la facciata a `fronte_a` m dal centro della linea.
func _fila(linea: Array[Vector2], fronte_a: float, lato: float, modelli: Array, rng: RandomNumberGenerator) -> int:
	var messe := 0
	var lungo := 0.0
	var prossimo := rng.randf_range(0.0, 4.0)
	for i in range(1, linea.size() - 1):
		lungo += linea[i].distance_to(linea[i - 1])
		if lungo < prossimo: continue
		var avanti := (linea[i + 1] - linea[i - 1]).normalized()
		var destra := Vector2(-avanti.y, avanti.x) * lato
		var scelta := modelli
		if _tipo == 1:
			# 10/12 (FPS): in ogni pezzo di 100 m le case delle vie sono di 4 modelli (3 case e una bottega), non di 10
			var zona := Vector2i(floori(linea[i].x / ZONA_CASE), floori(linea[i].y / ZONA_CASE))
			var h := absi(hash(zona))
			scelta = [MODELLI_CASE[h % 6], MODELLI_CASE[(h / 6 + 1 + h % 6) % 6], MODELLI_CASE[(h / 36 + 3 + h % 6) % 6], MODELLI_NEGOZI[(h / 7) % 4]]
		var modello: String = scelta[rng.randi() % scelta.size()]
		var b := _misura(modello)
		var c := linea[i] + destra * (fronte_a + b.size.z / 2.0)
		if _prova_casa(c, -destra, b.size.x, b.size.z):
			_metti(modello, c, -destra, b)
			messe += 1
			prossimo = lungo + b.size.x + rng.randf_range(0.2, 1.2)
		else:
			prossimo = lungo + 2.0
	return messe


func _build_city() -> void:
	# fuori dalle zone verdi, i paesi lungo il giro come prima
	var fuori := func(x: float, z: float, r: float) -> bool: return _peso_citta(x, z, 20.0 + r) <= 0.0 and _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + r + 4.0
	for c in CITTA:
		_paese(c[0], c[1], CASE, [-1.0, 1.0], 2, 1.2, Vector2(0.2, 1.5), 200.0, fuori)   # 4/12 (FPS): case viste fino a 200 m
	_serbatoi()
	_citta_fitta()


func _citta_fitta() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 10122026
	_occupa_strade()
	case_messe.clear()
	var tutti := MODELLI_CASE + MODELLI_NEGOZI
	var sulla_pista := 0; var sulle_vie := 0; var dentro := 0
	# 1) sulla pista, a filo del marciapiede: botteghe e case
	var giro: Array[Vector2] = []
	for k in range(0, pts.size(), 1): giro.append(Vector2(pts[k].x, pts[k].z))
	giro.append(giro[0]); giro.append(giro[1])
	_tipo = 0
	for lato: float in [-1.0, 1.0]:
		sulla_pista += _fila(giro, FRONTE_PISTA, lato, tutti + MODELLI_NEGOZI, rng)
	# 2) lungo i tagli e le vie, a filo strada
	_tipo = 1
	for t: PackedVector3Array in tagli:
		var l: Array[Vector2] = []
		for c in t: l.append(Vector2(c.x, c.z))
		for lato: float in [-1.0, 1.0]: sulle_vie += _fila(l, TAGLIO_MEZZA + 1.7, lato, tutti, rng)
	for v: Array in vie:
		var l: Array[Vector2] = []
		for c: Vector3 in v[0]: l.append(Vector2(c.x, c.z))
		for lato: float in [-1.0, 1.0]: sulle_vie += _fila(l, VIA_MEZZA + 1.0, lato, tutti, rng)
	# 3) dentro gli isolati: case una addosso all'altra fin dove c'e' posto
	_tipo = 2
	for z in range(0, _oh, 4):
		for x in range(0, _ow, 4):
			var c := _o0 + Vector2(x + rng.randf_range(0, 3), z + rng.randf_range(0, 3))
			var i := _cella(c)
			if i < 0 or _occ[i] != 0: continue
			var fronte: Vector2 = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)][rng.randi() % 4]
			for prova in 3:
				var modello: String = MODELLI_CASE[rng.randi() % MODELLI_CASE.size()]
				var b := _misura(modello)
				var cc := c + fronte * b.size.z / 2.0 * 0.0
				if _prova_casa(cc, fronte, b.size.x, b.size.z):
					_metti(modello, cc, fronte, b); dentro += 1; break
	print("[delhi] case nuove: %d sulla pista, %d sulle vie e sui tagli, %d dentro gli isolati (totale %d)" % [sulla_pista, sulle_vie, dentro, case_messe.size()])
	_disegna_case()


## Le case a MultiMesh, un gruppo per modello e per zona di 80 m (si vedono fino a VISTA m), con la collisione,
## lo zoccolo dove il terreno scende e i serbatoi neri sui tetti.
func _disegna_case() -> void:
	var gruppi := {}   # [modello, zona] -> [Transform3D]
	var zoccoli := {}  # zona -> [Transform3D]
	var serbatoi := {} # zona -> [Transform3D]
	var corpo := StaticBody3D.new(); corpo.name = "CaseCitta"; add_child(corpo)
	var tetti := {}
	var blocchi := {}  # [zona, colore] -> [Transform3D] (un cubo da 1 m scalato)
	for e: Array in case_messe:
		var modello: String = e[0]; var xf: Transform3D = e[1]; var mis: Vector3 = e[2]
		var lo := INF; var hi := -INF
		for o in [Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(-0.5, 0, 0.5), Vector3(0.5, 0, 0.5), Vector3.ZERO]:
			var q: Vector3 = xf * (o * mis)
			var g := ground_height(q.x, q.z); lo = minf(lo, g); hi = maxf(hi, g)
		var base := hi - lo
		xf.origin.y = lo + base
		var tipo: int = e[3]
		var zona := Vector2i(floori(xf.origin.x / ZONA_CASE), floori(xf.origin.z / ZONA_CASE))
		if tipo == 2:
			var ci := absi(hash(xf.origin)) % INTONACI.size()
			if not blocchi.has([zona, ci]): blocchi[[zona, ci]] = []
			blocchi[[zona, ci]].append(Transform3D(xf.basis.scaled(mis), xf.origin + Vector3(0, mis.y / 2.0, 0)))
		else:
			var chiave := [modello, zona, tipo]
			if not gruppi.has(chiave): gruppi[chiave] = []
			gruppi[chiave].append(xf)
		if base > 0.12:
			if not zoccoli.has(zona): zoccoli[zona] = []
			zoccoli[zona].append(Transform3D(xf.basis.scaled(Vector3(mis.x, base + 0.3, mis.z)), Vector3(xf.origin.x, lo + (base + 0.3) / 2.0 - 0.3, xf.origin.z)))
		var col := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(mis.x, mis.y + base, mis.z)
		col.shape = sh; col.transform = Transform3D(xf.basis, Vector3(xf.origin.x, lo + (mis.y + base) / 2.0, xf.origin.z))
		corpo.add_child(col)
		# il serbatoio nero dell'acqua sul tetto (a volte due), come sulle case di prima (_serbatoi)
		if not tetti.has(modello): tetti[modello] = _tetto_modello(modello)
		var t: Array = tetti[modello] if tipo != 2 else [Vector3(0, mis.y, 0), Vector2(mis.x, mis.z) / 2.0 - Vector2(1, 1)]
		if not t.is_empty():
			if not serbatoi.has(zona): serbatoi[zona] = []
			for q in (1 if _rng.randf() < 0.6 else 2):
				var off := Vector3(_rng.randf_range(-1, 1) * (t[1] as Vector2).x * 0.5, 0, _rng.randf_range(-1, 1) * (t[1] as Vector2).y * 0.5)
				serbatoi[zona].append(Transform3D(xf.basis * Basis(Vector3.UP, _rng.randf() * TAU), xf * ((t[0] as Vector3) + off)))
	var parti := {}
	for chiave: Array in gruppi:
		var modello: String = chiave[0]
		if not parti.has(modello):
			var b := _misura(modello)
			parti[modello] = Scenery.parts("nostro_" + modello, b.size.y)
		for part in parti[modello]:
			var mesh: Mesh = part[0]
			if chiave[2] == 1:
				# 10/12 (FPS): le case delle vie senza il contorno nero (meta' dei triangoli e delle chiamate); quelle sulla
				# pista lo tengono
				if not _senza_contorno.has(mesh):
					var copia := mesh.duplicate() as ArrayMesh
					for si in copia.get_surface_count():
						var nm := StileB2._b2(copia.surface_get_material(si), false)
						if nm: copia.surface_set_material(si, nm)
					_senza_contorno[mesh] = copia
				mesh = _senza_contorno[mesh]
			_multi("Citta_" + modello, mesh, part[1], gruppi[chiave], VISTA[chiave[2]], chiave[2] == 0)
	var cubo := BoxMesh.new(); cubo.size = Vector3.ONE
	cubo.material = CarModel.mat(Color(0.7, 0.64, 0.56), Color.BLACK, 0.0, 0.0, 0.9)
	for zona in zoccoli: _multi("Zoccoli", cubo, Transform3D.IDENTITY, zoccoli[zona], VISTA[1], false)
	var mats := []
	for c: Color in INTONACI:
		var cubo_c := BoxMesh.new(); cubo_c.size = Vector3.ONE
		cubo_c.material = CarModel.mat(c, Color.BLACK, 0.0, 0.0, 0.95)
		mats.append(cubo_c)
	for chiave: Array in blocchi:
		_multi("Isolati", mats[chiave[1]], Transform3D.IDENTITY, blocchi[chiave], VISTA[2], false)
	var tank: Mesh = load("res://arte/piante_nostre/serbatoio_mesh.res")
	for zona in serbatoi: _multi("SerbatoiCitta", tank, Transform3D.IDENTITY, serbatoi[zona], VISTA[1], false)


func _multi(nome: String, mesh: Mesh, parte: Transform3D, xfs: Array, vista: float, ombra: bool) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xfs.size()
	for i in xfs.size(): mm.set_instance_transform(i, (xfs[i] as Transform3D) * parte)
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.name = nome; mmi.visibility_range_end = vista
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


## Il tetto di un modello in grandezza vera: [centro, mezze misure] del piano piu' alto e grande (vedi _tetto).
func _tetto_modello(modello: String) -> Array:
	var b := _misura(modello)
	var meglio := []
	for part in Scenery.parts("nostro_" + modello, b.size.y):
		var t := _tetto(part[0])
		if t.is_empty(): continue
		var c: Vector3 = (part[1] as Transform3D) * (t[0] as Vector3)
		if meglio.is_empty() or c.y > (meglio[0] as Vector3).y: meglio = [c, t[1]]
	return meglio


## Niente cianfrusaglie dentro le case e sulle vie della citta'.
func _kit_ok(x: float, z: float) -> bool:
	if _occ.is_empty(): return true
	var i := _cella(Vector2(x, z))
	if i >= 0 and _occ[i] != 0: return false
	return _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + 2.0


## Traffico: TRAFFICO_CITTA auto sulla pista nella parte cittadina (un tratto aperto: arrivate in fondo ricominciano
## dall'altro capo), le altre su tutto il giro.
func traffic_lane(rng: RandomNumberGenerator) -> Dictionary:
	if _n_lane_citta >= TRAFFICO_CITTA:
		return super(rng)
	_n_lane_citta += 1
	if _lane_citta == null:
		var n := pts.size()
		var a := start_i; var b := start_i
		while _peso_citta(pts[_k(a - 1)].x, pts[_k(a - 1)].z, 0.0) > 0.5 and (b - a) < n - 8: a -= 1
		while _peso_citta(pts[_k(b + 1)].x, pts[_k(b + 1)].z, 0.0) > 0.5 and (b - a) < n - 8: b += 1
		_lane_citta = Curve3D.new(); _lane_citta.bake_interval = 1.0
		for k in range(a, b + 1, 4): _lane_citta.add_point(pts[_k(k)])
		print("[delhi] traffico in citta': %d auto su %d m di pista" % [TRAFFICO_CITTA, _lane_citta.get_baked_length()])
	return {"curve": _lane_citta, "offset": lane, "dir": 1.0 if rng.randf() < 0.5 else -1.0, "loop": false}
