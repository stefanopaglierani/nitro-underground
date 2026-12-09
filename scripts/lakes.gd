class_name ItalianLakes
extends Mountain
## ITALIAN LAKES (4/12/2026, Stefano: "il secondo, i laghi del nord Italia: un giro attorno al lago con i paesini
## tipici del nord Italia"). Mappa tracks/lago.txt, in senso orario: il lago e' dentro il giro (a destra), colline
## boscose fuori, due paesi delle nostre case sulla riva (il lungolago della partenza e quello di meta' giro).

## 9/12: strade secondarie (taglio, stradine). Caricata per percorso: niente class_name nuovo da registrare.
const StradinaLib := preload("res://scripts/stradina.gd")

const LAGO := 0.0             # quota dell'acqua
## 9/12/2026 (Stefano, mappa segnata sulla minimappa 1400 px, lato 1664 m): partenza nuova a sud-ovest, il paese di
## sud-ovest con le case anche sul lato del lago, a nord la pista passa IN MEZZO al paese su una strada nuova (GIALLA)
## e la vecchia strada del lungolago (VERDE) diventa il taglio, stretta, una corsia per senso di marcia.
const PX := 1664.0 / 1400.0
const PARTENZA_PX := Vector2(565, 950)
const PAESE_SO_PX := Vector2(270, 770)        # il paese di sud-ovest va dalla partenza fin qui
const GIALLA_PX := [Vector2(550, 390), Vector2(592, 348), Vector2(650, 333), Vector2(760, 330), Vector2(840, 325),
	Vector2(897, 342), Vector2(929, 388), Vector2(945, 445)]
const VERDE_MEZZA := 3.6       # il taglio: due corsie da 3,2 m piu' i bordi
const STRADINE := [0.3, 0.55, 0.8]   # dove partono le stradine del paese nord (frazioni della strada gialla)
const STRADINA_MEZZA := 2.4
const PAESE_NORD := 80.0       # il paese nord arriva fin qui a sinistra (nord) della strada gialla (m)
## 4/12/2026 sera (kit Italian Lakes nostro): ville e case di paese ocra, gialle e rosa coi tetti di coppi
const CASE := ["villa_lago", "casa_lago", "casa_lago"]

var _riva := PackedVector2Array()   # la riva del lago vista dall'alto, per sapere se un punto e' dentro (lago) o fuori
var verde := PackedVector3Array()   # il taglio (la vecchia strada del lungolago), un punto ogni 2 m
var _verde2 := PackedVector2Array() # la stessa, com'era nella mappa (un punto al metro)
var _vecchia := PackedVector2Array()   # il giro vecchio (ogni 8 m): la riva dove non si cambia niente
var stradine: Array = []            # [PackedVector3Array] le stradine del paese nord, dalla gialla alla verde
var _ka := -1                       # dove la gialla lascia il giro vecchio (e parte il taglio)
var _kb := -1                       # dove la gialla torna sul giro vecchio (e finisce il taglio)
var _k_so := Vector2i(-1, -1)       # il paese di sud-ovest, dal campione al campione
var _nord := PackedVector2Array()   # il paese nord visto dall'alto (gialla spostata a nord, verde all'indietro)
var _nord_largo := PackedVector2Array()
var _rado: Array = []               # punti della verde e delle stradine ogni 6 m, per le distanze


func _init() -> void:
	super()
	usura = 0.6   # 6/12 (Stefano): asfalto molto rovinato, ma 0.6 e' il massimo ("0.9 mi sembra davvero esagerato", range 0.3-0.6)
	layout_id = "lago"
	rng_seed = 3131
	noise_seed = 31
	road_floor = LAGO + 3.0
	snow_line = 100000.0
	tree_tries = 7000
	extent = 1600.0
	scenery_trees = ["nostro_albero", "nostro_cipresso", "nostro_albero", "nostro_cipresso"]


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Lake and hills", _build_terrain],
		["Lake", _build_lake],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Lakeside road", _costruisci_verde],
		["Villages", _build_villages],
		["Harbours", _porticciolo],
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Ambiente", func(): Roadside.dress(self, "lakes")],
		["Racing line", _build_racing_line],
	]


## Dentro la riva il fondo del lago, fuori colline che salgono allontanandosi. 9/12: davanti al paese di sud-ovest,
## dalla parte del lago, una striscia di terra bassa per la fila di case sul lago.
func _natural(x: float, z: float) -> float:
	if _riva.is_empty():
		_fai_riva()
	if Geometry2D.is_point_in_polygon(Vector2(x, z), _riva):
		return LAGO - 9.0 + _noise.get_noise_2d(x, z) * 2.0
	if Geometry2D.is_point_in_polygon(Vector2(x, z), _vecchia):
		return LAGO + 3.2
	var r := Vector2(x, z).length()
	var colli := maxf(0.0, r - _reach) * 0.4 * (0.75 + 0.5 * _noise.get_noise_2d(x * 2.0 + 700.0, z * 2.0))
	return maxf(LAGO + 3.0, 10.0 + _noise.get_noise_2d(x, z) * 22.0 + colli)


func _build_lake() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(4000, 4000)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/sea.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(pts[start_i].x, LAGO, pts[start_i].z)
	add_child(mi)


func _build_villages() -> void:
	var n := pts.size()
	var f := func(k: int) -> float: return float((k - start_i + n) % n) / n
	# sud-ovest: fuori dal giro (sinistra) due file come prima; 9/12 anche una fila sul lago (destra), lasciando il
	# posto per il pontile a meta' paese
	var so0: float = f.call(_k_so.x); var so1: float = f.call(_k_so.y)
	if so1 < so0: so1 += 1.0
	var mezzo := (so0 + so1) / 2.0
	_paese(so0, so1, CASE, [-1.0], 2, 3.0, Vector2(2.0, 6.0))
	_paese(so0, mezzo - 0.006, CASE, [1.0], 1, 3.0, Vector2(2.0, 6.0))
	_paese(mezzo + 0.006, so1, CASE, [1.0], 1, 3.0, Vector2(2.0, 6.0))
	# nord: case ai due lati della strada gialla (si passa in mezzo al paese), fuori dalle stradine e dal taglio
	var n0: float = f.call(_ka); var n1: float = f.call(_kb)
	if n1 < n0: n1 += 1.0
	var libero := func(x: float, z: float, r: float) -> bool: return _vicino_rado(Vector2(x, z)) > r + 3.5
	_paese(n0 + 0.01, n1 - 0.01, CASE, [-1.0], 2, 3.0, Vector2(1.5, 4.0), 320.0, libero)
	_paese(n0 + 0.02, n1 - 0.02, CASE, [1.0], 1, 3.0, Vector2(1.5, 4.0), 320.0, libero)
	_giardini()


## 4/12 sera (kit Italian Lakes): a ogni paese un pontile di legno che entra nel lago e qualche barca a remi ormeggiata.
## Si cerca, a meta' paese, il punto dell'acqua (a destra della strada, verso il lago) dove il fondo e' sotto il pelo.
func _porticciolo() -> void:
	var n := pts.size()
	var pontile := load("res://arte/piante_nostre/pontile.tscn") as PackedScene
	var barca := load("res://arte/piante_nostre/barca.tscn") as PackedScene
	# a meta' del paese di sud-ovest (il paese nord ora sta lontano dall'acqua: c'e' il lungolago davanti)
	for p in [_k(_k_so.x + int(((_k_so.y - _k_so.x + n) % n) / 2.0))]:
		var k: int = p
		var dentro := _right(k)
		var riva := Vector3.INF
		for d in range(int(rail_offset) + 4, 120, 2):
			var q := pts[k] + dentro * d
			if ground_height(q.x, q.z) < LAGO - 0.4:
				riva = Vector3(q.x, LAGO, q.z); break
		if riva == Vector3.INF:
			continue
		var base := Basis.looking_at(dentro, Vector3.UP)   # -z del pontile = verso il lago
		var pt := pontile.instantiate() as Node3D
		pt.transform = Transform3D(base, riva - dentro * 1.0 + Vector3.DOWN * 0.3); add_child(pt)
		var lato := base.x
		for j in 4:
			var b := barca.instantiate() as Node3D
			var lungo := 3.0 + j * 2.6
			var s := 1.0 if j % 2 == 0 else -1.0
			b.transform = Transform3D(base.rotated(Vector3.UP, _rng.randf_range(-0.15, 0.15)), riva + dentro * lungo + lato * s * 2.6 + Vector3.DOWN * 0.35)
			add_child(b)


func _plant_ok(x: float, z: float, h: float) -> bool:
	return h > LAGO + 1.5 and _kit_ok(x, z)


## 9/12: niente alberi, pali o case sul taglio, sulle stradine e in mezzo al paese nord.
func _kit_ok(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if not _nord.is_empty() and Geometry2D.is_point_in_polygon(p, _nord): return false
	return _vicino_rado(p) > VERDE_MEZZA + 5.0


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.9
			env.fog_light_color = Color(0.66, 0.74, 0.86)
			env.fog_density = 0.0007
			env.adjustment_saturation = 1.08
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-35, 200, 0)
			sun.light_color = Color(1.0, 0.94, 0.84)
			sun.light_energy = 1.25


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 110, cos(t) * 380), c + Vector3(0, 10, 0)]


# ---------- 9/12/2026: partenza nuova, strada gialla nel paese nord, taglio sul lungolago ----------

static func _m(p: Vector2) -> Vector2:
	return (p - Vector2(700, 700)) * PX


static func _vicino_i(lista: Array[Vector2], p: Vector2) -> int:
	var meglio := 0; var d := INF
	for i in lista.size():
		var e := lista[i].distance_squared_to(p)
		if e < d: d = e; meglio = i
	return meglio


## Il giro della mappa (un punto al metro): il pezzo fra i due capi della strada gialla diventa la strada gialla, e il
## pezzo vecchio si tiene a parte per il taglio. Le pendenze della mappa restano dov'erano (la gialla e' piana).
func _ritocca_tracciato(raw: Array[Vector2]) -> Array[Vector2]:
	var n := raw.size()
	for j in range(0, n, 8): _vecchia.append(raw[j])
	var a := _m(GIALLA_PX[0]); var b := _m(GIALLA_PX[GIALLA_PX.size() - 1])
	var ia := _vicino_i(raw, a); var ib := _vicino_i(raw, b)
	_verde2.clear()
	var i := ia
	while i != ib:
		_verde2.append(raw[i]); i = (i + 1) % n
	_verde2.append(raw[ib])
	# la gialla: Catmull-Rom per i punti del disegno, attaccata in tangenza al giro ai due capi
	var guida: Array[Vector2] = [raw[(ia - 40 + n) % n], raw[ia]]
	for j in range(1, GIALLA_PX.size() - 1): guida.append(_m(GIALLA_PX[j]))
	guida.append(raw[ib]); guida.append(raw[(ib + 40) % n])
	var fitta: Array[Vector2] = []
	for j in range(1, guida.size() - 2):
		var p0 := guida[j - 1]; var p1 := guida[j]; var p2 := guida[j + 1]; var p3 := guida[j + 2]
		var passi := maxi(int(p1.distance_to(p2) * 2.0), 2)
		for q in passi:
			var t := float(q) / passi; var t2 := t * t; var t3 := t2 * t
			fitta.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	# un punto al metro, come la mappa
	var gialla: Array[Vector2] = [fitta[0]]
	var resto := 0.0
	for j in range(1, fitta.size()):
		var seg := fitta[j] - fitta[j - 1]; var l := seg.length()
		while resto + l >= 1.0 and l > 0.0:
			var u := (1.0 - resto) / l
			var q := fitta[j - 1] + seg * u
			gialla.append(q)
			fitta[j - 1] = q; seg = fitta[j] - q; l = seg.length(); resto = 0.0
		resto += l
	# il giro nuovo: gialla + il resto del giro, poi ruotato perche' cominci dove cominciava (le pendenze sono per
	# frazione del giro)
	var nuovo: Array[Vector2] = []; var pend := PackedFloat32Array()
	for q in gialla:
		nuovo.append(q); pend.append(0.0)
	i = (ib + 1) % n
	while i != ia:
		nuovo.append(raw[i]); pend.append(layout.grades[i] if i < layout.grades.size() else 0.0); i = (i + 1) % n
	var j0 := _vicino_i(nuovo, raw[0])
	var giro: Array[Vector2] = []; var gr := PackedFloat32Array()
	for j in nuovo.size():
		giro.append(nuovo[(j0 + j) % nuovo.size()]); gr.append(pend[(j0 + j) % nuovo.size()])
	layout.grades = gr
	print("[lakes] strada gialla %d m al posto di %d m del lungolago (giro %d -> %d m)" % [gialla.size(), _verde2.size(), n, giro.size()])
	return giro


func _make_road_line() -> void:
	super._make_road_line()
	var n := pts.size()
	var r := _m(PARTENZA_PX)
	start_i = nearest(Vector3(r.x, 0, r.y))
	var so := _m(PAESE_SO_PX)
	_k_so = Vector2i(start_i, nearest(Vector3(so.x, 0, so.y)))
	_ka = nearest(Vector3(_verde2[0].x, 0, _verde2[0].y))
	_kb = nearest(Vector3(_verde2[_verde2.size() - 1].x, 0, _verde2[_verde2.size() - 1].y))
	# il taglio: un punto ogni 2 m, alla quota della strada (il lungolago e' piano)
	var ya := pts[_ka].y; var yb := pts[_kb].y
	verde.clear()
	for j in range(0, _verde2.size(), 2):
		var u := float(j) / (_verde2.size() - 1)
		verde.append(Vector3(_verde2[j].x, lerpf(ya, yb, smoothstep(0.0, 1.0, u)), _verde2[j].y))
	# le stradine: dalla gialla alla verde, quasi dritte, una ogni frazione di STRADINE
	stradine.clear()
	var lungo := (_kb - _ka + n) % n
	for fr: float in STRADINE:
		var k := _k(_ka + int(fr * lungo))
		var da := pts[k]
		var vi := 0; var vd := INF
		for j in verde.size():
			var d := Vector2(verde[j].x - da.x, verde[j].z - da.z).length()
			if d < vd: vd = d; vi = j
		var a := verde[vi]
		var linea := PackedVector3Array()
		var passi := maxi(int(vd / 2.0), 2)
		var storto := _right(k).cross(Vector3.UP) * 6.0 * (1.0 if fr < 0.5 else -1.0)   # una piega leggera, non a righello
		for q in passi + 1:
			var t := float(q) / passi
			var p := da.lerp(a, t) + storto * sin(t * PI)
			p.y = lerpf(da.y, a.y, t)
			linea.append(p)
		stradine.append(linea)
	_rado.clear()
	for j in range(0, verde.size(), 3): _rado.append(Vector2(verde[j].x, verde[j].z))
	for l: PackedVector3Array in stradine:
		for j in range(0, l.size(), 3): _rado.append(Vector2(l[j].x, l[j].z))
	# il paese nord visto dall'alto: dalla gialla spostata a nord di PAESE_NORD m, indietro lungo la verde
	_nord.clear(); _nord_largo.clear()
	for j in range(0, lungo + 1, 4):
		var k := _k(_ka + j)
		var p := pts[k] - _right(k) * PAESE_NORD; _nord.append(Vector2(p.x, p.z))
		p = pts[k] - _right(k) * (PAESE_NORD + 45.0); _nord_largo.append(Vector2(p.x, p.z))
	for j in range(verde.size() - 1, -1, -2):
		_nord.append(Vector2(verde[j].x, verde[j].z)); _nord_largo.append(Vector2(verde[j].x, verde[j].z))
	print("[lakes] partenza al campione %d, taglio %d m dal %d al %d, %d stradine" % [start_i, verde.size() * 2, _ka, _kb, stradine.size()])


## La riva del lago: il giro, ma a nord lungo il taglio (la strada vecchia) e davanti al paese di sud-ovest 30 m piu'
## in dentro (la striscia per le case sul lago).
func _fai_riva() -> void:
	var n := pts.size()
	_riva.clear()
	for j in range(0, verde.size(), 4): _riva.append(Vector2(verde[j].x, verde[j].z))
	var tratto := (_ka - _kb + n) % n
	for j in range(0, tratto + 1, 8):
		var k := _k(_kb + mini(j, tratto))
		var p := pts[k]
		var c := (k - _k_so.x + n) % n; var tot := float((_k_so.y - _k_so.x + n) % n)
		if c <= tot:
			# la striscia si allarga e si stringe ai due capi del paese
			p += _right(k) * 30.0 * smoothstep(0.0, 0.12, c / tot) * smoothstep(0.0, 0.12, 1.0 - c / tot)
		_riva.append(Vector2(p.x, p.z))


func _vicino_rado(p: Vector2) -> float:
	var d := INF
	for q: Vector2 in _rado: d = minf(d, p.distance_squared_to(q))
	return sqrt(d)


## Il terreno del paese nord, del taglio e delle stradine: piano alla quota del lungolago, sistemato DOPO le scarpate
## della strada (come ad Alpine); vicino all'asfalto della gialla comanda il suo letto.
var _spianato := false

func _terrain_chunk(x0: int, z0: int, mat: Material) -> ArrayMesh:
	if not _spianato:
		_spianato = true
		_spiana()
	return super._terrain_chunk(x0, z0, mat)


func _spiana() -> void:
	var box := Rect2(_nord_largo[0], Vector2.ZERO)
	for p in _nord_largo: box = box.expand(p)
	box = box.grow(40.0)
	var quota := (pts[_ka].y + pts[_kb].y) / 2.0 - 0.08
	var flat_r := rail_offset + 4.0
	var gx0 := clampi(floori((box.position.x - _min.x) / cella), 0, _gw - 1)
	var gx1 := clampi(ceili((box.end.x - _min.x) / cella), 0, _gw - 1)
	var gz0 := clampi(floori((box.position.y - _min.y) / cella), 0, _gw - 1)
	var gz1 := clampi(ceili((box.end.y - _min.y) / cella), 0, _gw - 1)
	var quanti := 0
	for gz in range(gz0, gz1 + 1):
		for gx in range(gx0, gx1 + 1):
			var x := _min.x + gx * cella; var z := _min.y + gz * cella
			var p := Vector2(x, z)
			var dv := _vicino_rado(p)
			var w := 1.0 - smoothstep(VERDE_MEZZA + 3.0, VERDE_MEZZA + 16.0, dv)
			if Geometry2D.is_point_in_polygon(p, _nord): w = 1.0
			elif Geometry2D.is_point_in_polygon(p, _nord_largo):
				# fra il paese e le colline: si sale piano
				var i := gz * _gw + gx
				w = maxf(w, 1.0 - smoothstep(PAESE_NORD - 10.0, PAESE_NORD + 45.0, _road_d[i]))
			if w <= 0.0: continue
			if Geometry2D.is_point_in_polygon(p, _riva): w = minf(w, 1.0 - smoothstep(VERDE_MEZZA + 1.5, VERDE_MEZZA + 9.0, dv))
			var i := gz * _gw + gx
			w *= smoothstep(flat_r, flat_r + 8.0, _road_d[i])
			_heights[i] = lerpf(_heights[i], quota, w)
			quanti += 1
	print("[lakes] terreno del paese nord spianato: %d vertici" % quanti)


## Guardrail: aperture dove escono il taglio e le stradine, con i capi svasati.
var _aperture: Array[Vector3] = []

func _build_rails() -> void:
	_aperture.clear()
	for linea: PackedVector3Array in [verde] + stradine:
		for verso in [1, -1]:
			if linea == verde or verso == 1:
				var i := 0 if verso == 1 else linea.size() - 1
				while i >= 0 and i < linea.size() and _dist_strada_vera(linea[i].x, linea[i].z) < rail_offset + 1.0:
					i += verso
				_aperture.append(linea[clampi(i, 0, linea.size() - 1)])
	StradinaLib.guardrail_svasati(self, func(k: int, side: float) -> bool:
		var q := pts[k] + _right(k) * side * rail_offset
		for u in _aperture:
			if Vector2(q.x - u.x, q.z - u.z).length() < 9.0: return true
		return false)


## Il taglio sul lungolago (due corsie strette con la mezzeria tratteggiata), un muretto basso dalla parte del lago e
## le stradine del paese.
func _costruisci_verde() -> void:
	StradinaLib.costruisci(self, verde, VERDE_MEZZA, "Lungolago", true)
	for i in stradine.size():
		StradinaLib.costruisci(self, stradine[i], STRADINA_MEZZA, "Stradina%d" % i, false, Color(1.15, 1.12, 1.08))
	# muretto di pietra sul lago (alto 0,7 m), con la collisione
	var pietra := CarModel.mat(Color(0.7, 0.66, 0.58), Color.BLACK, 0.0, 0.0, 0.95)
	var corpo := StaticBody3D.new(); corpo.name = "MurettoLungolago"; add_child(corpo)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(0, verde.size() - 2, 2):
		var a := verde[j]; var b := verde[j + 2]
		var dx := Vector3(-(b.z - a.z), 0, b.x - a.x).normalized()
		# il muretto sta dalla parte del lago
		var prova := (a + b) / 2.0 + dx * 12.0
		var lato := 1.0 if Geometry2D.is_point_in_polygon(Vector2(prova.x, prova.z), _riva) else -1.0
		var c := (a + b) / 2.0 + dx * lato * (VERDE_MEZZA + 1.3)
		if _dist_strada_vera(c.x, c.z) < rail_offset + 1.5: continue
		var y := ground_height(c.x, c.z)
		var lungo := a.distance_to(b) + 0.05
		var xf := Transform3D(Basis.looking_at(b - a, Vector3.UP), Vector3(c.x, y + 0.3, c.z))
		var box := BoxMesh.new(); box.size = Vector3(0.45, 0.8, lungo)
		var arr := box.get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for q in idx:
			st.set_normal(xf.basis * nn[q]); st.add_vertex(xf * v[q])
		var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = box.size; cs.shape = sh; cs.transform = xf
		corpo.add_child(cs)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = pietra; mi.name = "Muretto"
	add_child(mi)


## Qualche giardino nel paese nord: siepi e alberelli dove non ci sono case ne' strade.
func _giardini() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 3132
	var space := get_world_3d().direct_space_state
	var posa := {"nostro_cespuglio": [], "nostro_cipresso": [], "nostro_albero": []}
	var q := PhysicsShapeQueryParameters3D.new(); var sf := SphereShape3D.new(); sf.radius = 2.5; q.shape = sf
	var box := Rect2(_nord[0], Vector2.ZERO)
	for p in _nord: box = box.expand(p)
	var messi := 0
	for prova in 900:
		if messi >= 70: break
		var p := Vector2(rng.randf_range(box.position.x, box.end.x), rng.randf_range(box.position.y, box.end.y))
		if not Geometry2D.is_point_in_polygon(p, _nord): continue
		if _road_dist_at(p.x, p.y) < rail_offset + 2.5 or _vicino_rado(p) < VERDE_MEZZA + 2.5: continue
		var h := ground_height(p.x, p.y)
		q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, h + 3.0, p.y))
		if not space.intersect_shape(q, 1).is_empty(): continue   # una casa
		var tipo: String = ["nostro_cespuglio", "nostro_cespuglio", "nostro_cipresso", "nostro_albero"][rng.randi() % 4]
		posa[tipo].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, h - 0.05, p.y)))
		messi += 1
	var alto := {"nostro_cespuglio": 1.6, "nostro_cipresso": 9.0, "nostro_albero": 7.0}
	for tipo in posa:
		Paesino._semina(self, tipo, alto[tipo], posa[tipo], 260.0)
