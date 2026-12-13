class_name NewDelhi
extends Mountain
## NEW DELHI (4/12/2026, Stefano: "we start from a dense, crumbling, narrow city full of traffic, then we climb
## into the mountains and then come back down into the city"). Map tracks/delhi.txt: elbow corners between the buildings, a 4% climb into the
## hills, descent and back into the city. The city is made of our own houses packed tightly together, in two rows,
## with power lines on both sides and clutter; hot, hazy air.

## The city: fractions of the lap from the start (at the beginning and at the end of the lap).
const CITTA := [[0.0, 0.3], [0.8, 1.0]]
## Nitro-Races 4/12/2026 (New Delhi kit): Indian houses of faded concrete and rows of shops with roller shutters
## (modular library, assets/edifici_nostri), with the black water tanks on the roofs; neem and banyan in the woods.
const CASE := ["casa_indiana", "negozio_indiano"]

var _citta_pts := PackedVector2Array()
var _citta_box := Rect2()


func _init() -> void:
	super()
	tinta_rocce = Color(0.8, 0.62, 0.48)   # 8/12: our own 3D rocks, in the colour of the local rock
	usura = 0.6; tinta_crepe = Color(0.55, 0.45, 0.32)   # 6/12: worn asphalt with dust in the cracks
	layout_id = "delhi"
	rng_seed = 9191
	noise_seed = 91
	road_floor = 4.0
	snow_line = 100000.0
	tree_tries = 6000
	traffico = TRAFFICO_CITTA + TRAFFICO_FUORI   # 10/12: 36 in the city + 8 on the rest of the lap (it was 22, before that 16)
	extent = 1600.0
	scenery_trees = ["nostro_neem", "nostro_neem", "nostro_banyan", "nostro_albero"]
	# 5/12 (Stefano: "terrain too green... more desert-like"): dry, straw-coloured grass tufts, and half as many.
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


## Flat in the city; outside, hills and mountains that rise moving away from the lap. (10/12: the city of the green areas
## is flattened by _natural, further down.)
func _natural_prima(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var monti := maxf(0.0, r - _reach - 40.0) * (0.7 + 0.5 * _noise.get_noise_2d(x * 2.5 + 900.0, z * 2.5))
	var colle := 22.0 + _noise.get_noise_2d(x, z) * 40.0 + monti
	return lerpf(colle, 5.0 + _noise.get_noise_2d(x * 3.0, z * 3.0) * 1.0, _in_citta(x, z))


## A black water tank (sometimes two) on every roof of the Indian houses, all in one MultiMesh.
## The roof is the highest upward-facing plane larger than 8 m2 (the real roof or the stairwell room).
static var _tetti := {}   # mesh -> [Vector3 centre of the roof, Vector2 half sizes]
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
	var livelli := {}   # height (5 cm) -> [area, weighted sum of the centres, min xz, max xz]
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


## 5/12 (Stefano): dry, dusty earth instead of the lawn, like the Ganges plain in summer and the hills of the
## Ridge: ochre sand, roadsides of grey-ochre beaten earth, sandstone-coloured rock.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/gray_rocks_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.12, 0.9, 0.68))
	mat.set_shader_parameter("grass_scale", 0.035)
	mat.set_shader_parameter("rock_tint", Vector3(1.2, 0.9, 0.7))
	mat.set_shader_parameter("cemento_tint", Vector3(0.62, 0.55, 0.45))   # 10/12: dusty beaten earth between the houses
	return mat


func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _in_citta(x, z) < 0.2 and _peso_citta(x, z, 12.0) <= 0.0 and _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + 3.0


## 10/12: the city's ground between the houses is beaten and paved, dust-coloured.
func _cemento(_kk: int, _d: float, x: float, z: float) -> float:
	return _peso_citta(x, z, 15.0) * 0.8


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.95
			env.fog_light_color = Color(0.80, 0.70, 0.54)   # warm smog and dust (4/12: "very dirty and dusty")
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


# ---------- 10/12/2026: the dense city in the two green areas, the streets, the two shortcuts, more traffic ----------
# Stefano (map marked on the 1400 px minimap, 1664 m side): "the two areas surrounded by the green marks must be
# completely covered with houses... surrounded by 1000 little streets that weave together, all coming back onto the
# main road... the strip of ground before the guardrail must go... let's remove the guardrails in the city and
# inside the city part let's triple the traffic... the two red roads (the shortcuts)".

const StradinaLib := preload("res://scripts/stradina.gd")
const PX := 1664.0 / 1400.0
## The two green areas together (outside the northern half of the lap and inside up to the green line), in minimap pixels.
const CITTA_PX := [Vector2(160, 615), Vector2(148, 470), Vector2(200, 300), Vector2(300, 240), Vector2(420, 205),
	Vector2(560, 118), Vector2(700, 130), Vector2(800, 152), Vector2(1000, 255), Vector2(1130, 380), Vector2(1195, 510),
	Vector2(1228, 700), Vector2(1120, 730), Vector2(1070, 690), Vector2(1030, 660), Vector2(1020, 606), Vector2(800, 608),
	Vector2(600, 604), Vector2(380, 592), Vector2(345, 632), Vector2(250, 624)]
## The two shortcuts (red marks): a) from the north straight down to the west side; b) from the eastern bend down to the south-east.
const TAGLIO_A_PX := [Vector2(542, 330), Vector2(488, 362), Vector2(440, 398), Vector2(412, 470), Vector2(384, 545), Vector2(357, 628)]
const TAGLIO_B_PX := [Vector2(821, 470), Vector2(821, 535), Vector2(826, 610), Vector2(872, 682), Vector2(930, 770),
	Vector2(984, 832), Vector2(980, 888)]
const TAGLIO_MEZZA := 3.6       # one lane each way (like the Italian Lakes lakefront)
const VIA_MEZZA := 2.5          # the city streets: 5 m of asphalt, two cars pass slowly
const PASSO_X := 42.0           # a north-south street every ~42 m
const PASSO_Z := 36.0           # an east-west street every ~36 m
const FRONTE_PISTA := 9.0       # the houses on the track: facade 9 m from the centre (3 m of pavement, no lawn)
const CITTA_Y := 5.0
const ZONA := 200.0             # houses and streets in 200 m pieces: only the nearby ones are drawn
## 10/12 (FPS: 3700 houses of 2500-7800 triangles): in 80 m pieces; those on the track are seen up to 300 m and cast
## shadows, those on the streets up to 190 m, those inside the blocks up to 140 m, without shadows.
## The houses inside the blocks (they cannot be seen from the road, only their roofs from afar) are plaster blocks in the
## colours of the Indian houses, 12 triangles each instead of 5000: they are almost half of the houses.
const ZONA_CASE := 100.0
const VISTA := [300.0, 150.0, 260.0]
const INTONACI := [Color(0.55, 0.74, 0.72), Color(0.74, 0.8, 0.52), Color(0.86, 0.62, 0.34), Color(0.85, 0.8, 0.68),
	Color(0.85, 0.6, 0.62), Color(0.62, 0.74, 0.82), Color(0.8, 0.72, 0.6)]
## 10/12: traffic tripled in the city (Stefano: "at least 30 cars per lap must cross our players")
const TRAFFICO_CITTA := 36
const TRAFFICO_FUORI := 8
const MODELLI_NEGOZI := ["negozio_indiano_001", "negozio_indiano_002", "negozio_indiano_003", "negozio_indiano_004"]
const MODELLI_CASE := ["casa_indiana_001", "casa_indiana_002", "casa_indiana_003", "casa_indiana_004", "casa_indiana_005", "casa_indiana_006"]

var _citta := PackedVector2Array()
var _cbox := Rect2()
var tagli: Array = []           # [PackedVector3Array] one point every 2 m
var _tagli_k: Array = []        # [Vector2i] lap samples at the two ends of each shortcut
var _tagli_rado: Array = []     # [PackedVector2Array] points every 6 m, for distances
var vie: Array = []             # [[PackedVector3Array, alza]] the city streets
var _occ := PackedByteArray()   # 1 m cells over the city: 0 free, 1 road/pavement, 2 house
var _ow := 0
var _oh := 0
var _o0 := Vector2.ZERO
var case_messe: Array = []      # [model, Transform3D, Vector3 size, type (0 track, 1 streets, 2 inside)]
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
	print("[delhi] city %d x %d m, shortcuts %s m, %d streets" % [_cbox.size.x, _cbox.size.y, lunghi, vie.size()])


## A shortcut from the drawing: Catmull-Rom on the points, the ends on the nearest lap point, one point every 2 m.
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


## The streets: a slightly crooked grid (the streets wander a little this way and that), with a few missing stretches (dead
## ends and bigger blocks), all inside the city. The streets also cross the track: there they are junctions.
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
	var tratti: Array = []   # stretches between one junction and the next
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
		# at every junction a stretch closes (and the next one starts from the same point)
		var coord := p.x if a_x else p.y
		if prossimo < incroci.size() and coord >= incroci[prossimo]:
			prossimo += 1
			if cur.size() > 1:
				tratti.append(cur); cur = PackedVector3Array([cur[cur.size() - 1]])
		s += 2.0
	if cur.size() > 1: tratti.append(cur)
	# some stretches are missing (alleys and bigger blocks), but not those that reach the track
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


## distance from the centre of the lap (before there is terrain: from the track points)
func _road_dist_near(x: float, z: float) -> float:
	var k := nearest(Vector3(x, 0, z))
	return Vector2(pts[k].x - x, pts[k].z - z).length()


## Flat city, hills and mountains around it as before.
func _natural(x: float, z: float) -> float:
	var prima := _natural_prima(x, z)
	var w := _peso_citta(x, z)
	if w <= 0.0: return prima
	return lerpf(prima, CITTA_Y + _noise.get_noise_2d(x * 3.0, z * 3.0) * 0.4, w)


## The shortcuts: a gentle profile between the two ends, then the terrain shaped around them (like the Alpine shortcut). Done once,
## after the road's embankments and before the terrain meshes.
var _spianato := false

func _terrain_chunk(x0: int, z0: int, mat: Material) -> ArrayMesh:
	if not _spianato:
		_spianato = true
		_spiana_tagli()
		# the city's ground is paved even far from the track (where _road_d is INF there is no concrete)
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
		# the ends at the track's height with a ramp along the whole length (no step where it branches off)
		var da := pts[kab.x].y + 0.015 - h[0]; var a := pts[kab.y].y + 0.015 - h[n - 1]
		for i in n: h[i] += lerpf(da, a, float(i) / (n - 1))
		# at most a 7% grade (0.14 m every 2 m): back and forth until it fits, the ends fixed
		for giro in 20:
			for i in range(1, n - 1): h[i] = clampf(h[i], h[i - 1] - 0.14, h[i - 1] + 0.14)
			for i in range(n - 2, 0, -1): h[i] = clampf(h[i], h[i + 1] - 0.14, h[i + 1] + 0.14)
		# and smoothed a little again (no sharp edges where the limit has cut)
		for giro in 3:
			var m2 := h.duplicate()
			for i in range(1, n - 1): m2[i] = (h[maxi(i - 3, 0)] + h[i - 1] + h[i] + h[i + 1] + h[mini(i + 3, n - 1)]) / 5.0
			h = m2
		var ripida := 0.0
		var dbg := []
		for i in range(0, n, 10): dbg.append(snappedf(h[i], 0.1))
		print("[delhi] shortcut profile %d: %s" % [ti, dbg])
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
		print("[delhi] shortcut %d: %d m, from height %.1f to %.1f, maximum grade %.1f%%" % [ti, n * 2, h[0], h[n - 1], ripida * 100.0])
	print("[delhi] shortcut terrain shaped: %d vertices" % quanti)


## No guardrails in the city (Stefano: "let's remove the guardrails in the city"), and a gap where the shortcuts come out.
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


## The shortcuts (two narrow lanes with the centre line) and the city streets (old dusty asphalt, no lines),
## the latter in pieces of ZONA m with their collision.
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
	print("[delhi] city streets: %d m of asphalt in %d pieces" % [metri, zone.size()])


# ---------- the houses ----------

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
static var _senza_contorno := {}   # mesh -> copy with the B2 materials without outline

func _misura(modello: String) -> AABB:
	if not _misure.has(modello):
		Scenery.parts("nostro_" + modello, 1.0)
		_misure[modello] = Scenery._bounds["nostro_" + modello]
	return _misure[modello]


## Tries to place a house w wide and d deep with its centre at c and the facade towards `fronte`; if it fits it marks it.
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
	# like the village houses (Mountain._paese): the facade (-z of the model) towards the road
	var basis := Basis.looking_at(Vector3(fronte.x, 0, fronte.y), Vector3.UP)
	case_messe.append([modello, Transform3D(basis, Vector3(c.x, 0, c.y)), b.size, _tipo])


## A row of houses along a line, on the `lato` side, with the facade `fronte_a` m from the centre of the line.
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
			# 10/12 (FPS): in every 100 m piece the street houses are of 4 models (3 houses and a shop), not 10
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
	# outside the green areas, the villages along the lap as before
	var fuori := func(x: float, z: float, r: float) -> bool: return _peso_citta(x, z, 20.0 + r) <= 0.0 and _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + r + 4.0
	for c in CITTA:
		_paese(c[0], c[1], CASE, [-1.0, 1.0], 2, 1.2, Vector2(0.2, 1.5), 200.0, fuori)   # 4/12 (FPS): houses seen up to 200 m
	_serbatoi()
	_citta_fitta()


func _citta_fitta() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 10122026
	_occupa_strade()
	case_messe.clear()
	var tutti := MODELLI_CASE + MODELLI_NEGOZI
	var sulla_pista := 0; var sulle_vie := 0; var dentro := 0
	# 1) on the track, flush with the pavement: shops and houses
	var giro: Array[Vector2] = []
	for k in range(0, pts.size(), 1): giro.append(Vector2(pts[k].x, pts[k].z))
	giro.append(giro[0]); giro.append(giro[1])
	_tipo = 0
	for lato: float in [-1.0, 1.0]:
		sulla_pista += _fila(giro, FRONTE_PISTA, lato, tutti + MODELLI_NEGOZI, rng)
	# 2) along the shortcuts and the streets, flush with the road
	_tipo = 1
	for t: PackedVector3Array in tagli:
		var l: Array[Vector2] = []
		for c in t: l.append(Vector2(c.x, c.z))
		for lato: float in [-1.0, 1.0]: sulle_vie += _fila(l, TAGLIO_MEZZA + 1.7, lato, tutti, rng)
	for v: Array in vie:
		var l: Array[Vector2] = []
		for c: Vector3 in v[0]: l.append(Vector2(c.x, c.z))
		for lato: float in [-1.0, 1.0]: sulle_vie += _fila(l, VIA_MEZZA + 1.0, lato, tutti, rng)
	# 3) inside the blocks: houses packed against each other wherever there is room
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
	print("[delhi] new houses: %d on the track, %d on the streets and shortcuts, %d inside the blocks (total %d)" % [sulla_pista, sulle_vie, dentro, case_messe.size()])
	_disegna_case()


## The houses as MultiMesh, one group per model and per 80 m zone (seen up to VISTA m), with collision,
## the plinth where the ground drops and the black tanks on the roofs.
func _disegna_case() -> void:
	var gruppi := {}   # [modello, zona] -> [Transform3D]
	var zoccoli := {}  # zona -> [Transform3D]
	var serbatoi := {} # zona -> [Transform3D]
	var corpo := StaticBody3D.new(); corpo.name = "CaseCitta"; add_child(corpo)
	var tetti := {}
	var blocchi := {}  # [zone, colour] -> [Transform3D] (a 1 m cube scaled)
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
		# the black water tank on the roof (sometimes two), as on the earlier houses (_serbatoi)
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
				# 10/12 (FPS): the street houses without the black outline (half the triangles and draw calls); those on the
				# track keep it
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


## The roof of a model at full size: [centre, half sizes] of the highest, largest plane (see _tetto).
func _tetto_modello(modello: String) -> Array:
	var b := _misura(modello)
	var meglio := []
	for part in Scenery.parts("nostro_" + modello, b.size.y):
		var t := _tetto(part[0])
		if t.is_empty(): continue
		var c: Vector3 = (part[1] as Transform3D) * (t[0] as Vector3)
		if meglio.is_empty() or c.y > (meglio[0] as Vector3).y: meglio = [c, t[1]]
	return meglio


## No clutter inside the houses and on the city streets.
func _kit_ok(x: float, z: float) -> bool:
	if _occ.is_empty(): return true
	var i := _cella(Vector2(x, z))
	if i >= 0 and _occ[i] != 0: return false
	return _vicino_taglio(Vector2(x, z)) > TAGLIO_MEZZA + 2.0


## Traffic: TRAFFICO_CITTA cars on the track in the city part (an open stretch: when they reach the end they start again
## from the other end), the others on the whole lap.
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
		print("[delhi] city traffic: %d cars on %d m of track" % [TRAFFICO_CITTA, _lane_citta.get_baked_length()])
	return {"curve": _lane_citta, "offset": lane, "dir": 1.0 if rng.randf() < 0.5 else -1.0, "loop": false}
