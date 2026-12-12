class_name Greece
extends Coast
## GREECE (6/12/2026, Stefano: "Greece and the Parthenon as a circuit... each one must have its own features, its own
## textures, and reflect the real setting as faithfully as possible").
## Closed circuit (tracks/grecia.txt, about 3.6 km); in the middle of the lap, on a flat clearing, there is the Parthenon
## (our own full-size model, arte/piante_nostre/partenone), the sea to the south (towards +z, like Puerto Rico),
## dry hills, strong white light. Our own kit (Roadside.GREECE): whitewashed houses with blue doors, ochre and pink
## neoclassical houses, tavernas, olive trees, cypresses, pines, oleanders, low walls and column ruins.

## 6/12 evening (Stefano: "let's remove that mountain from under the Parthenon, it is horrible and you cannot see the building"):
## no more hill, the temple stands on a flat clearing closer to the straight (about 95 m from the road).
const ACROPOLI_R := 140.0   # radius of the flattened clearing around the temple (m): it reaches the road
const ACROPOLI_H := 0.0     # no hill (it was 55 m)
const ACROPOLI_DIST := 100.0   # from the start line towards the inside of the lap: well visible from the straight

var _acropoli := Vector2.INF

## 6/12 evening (Stefano after the test: "2 or 3 small villages where they are now, with their own inner streets,
## interwoven with the circuit"): three real villages along the lap (fractions of the lap from the start), instead of scattered houses.
const VILLAGGI := [[0.14, 0.24], [0.42, 0.52], [0.68, 0.78]]
const CASE_VILLAGGIO := ["casa_cicladica", "casa_cicladica", "casa_cicladica", "casa_neoclassica", "taverna_greca"]
const ISOLATO := 0.022     # a block (about 80 m of road), then a side street
const STRADINA := 9.0
## "The Parthenon, I would add another 2 or 3... we must not really recreate Greece, only ideally": more
## smaller temples, at these parts of the lap, on the inner side, TEMPIO_DIST m from the road.
const TEMPLI := [[0.33, 0.6], [0.6, 0.5], [0.86, 0.45]]   # [part of the lap, scale]
const TEMPIO_DIST := 75.0
var _templi: Array[Vector2] = []

func in_villaggio(k: int) -> bool:
	var f := float(posmod(k - start_i, pts.size())) / pts.size()
	for v in VILLAGGI:
		if f >= v[0] and f <= v[1]: return true
	return false


func _init() -> void:
	super()
	tinta_rocce = Color(0.82, 0.78, 0.7)   # 8/12: our own 3D rocks, in the colour of the local rock
	layout_id = "grecia"
	rng_seed = 438             # the year the Parthenon was started (dedicated in 438 BC)
	noise_seed = 88
	road_floor = SEA + 10.0
	tree_tries = 6000
	strada_stretta(3.6, 1.6)
	usura = 0.4
	palme = false
	scenery_trees = ["nostro_ulivo", "nostro_ulivo", "nostro_cipresso", "nostro_pino_domestico"]
	grass_color = Color(1.05, 0.98, 0.66)   # erba secca dell'estate greca


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Olive trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Acropolis", _build_acropoli],
		["Villages", _build_villaggi],
		["Scenery", func(): Roadside.dress(self, "greece")],
		["Racing line", _build_racing_line],
	]


## The Acropolis hill: inside the lap, ACROPOLI_DIST metres from the start line towards the centre of the lap
## (the average of the road points), so the Parthenon dominates the finishing straight.
func _centro_acropoli() -> Vector2:
	if _acropoli == Vector2.INF:
		var s := Vector2.ZERO
		for p in pts:
			s += Vector2(p.x, p.z)
		var centro := s / maxf(1.0, pts.size())
		var via := Vector2(pts[start_i].x, pts[start_i].z)
		# 6/12 night (Stefano: "you put a Parthenon in the middle of the road"): the spot is chosen by measuring the
		# distance from EVERY stretch of road (the temple is 70 m long), not only from the start line.
		_acropoli = _posto_libero(via, (centro - via).normalized(), [ACROPOLI_DIST, 120.0, 140.0, 85.0, 160.0, 180.0, 200.0, 220.0, -100.0, -130.0], 58.0)
	return _acropoli


## Low, dry hills, a flat clearing for the Parthenon in the middle of the lap, low shore.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metres beyond the shore (negative: inland)
	# 6/12 evening (Stefano: "all those little hills... are too high... much less raised"): almost flat
	# terrain, just undulating, a little above the road (before 18 +- 12 m)
	var inland := road_floor + 2.5 + _noise.get_noise_2d(x, z) * 3.0 + maxf(0.0, -s - 250.0) * 0.02
	var kk := nearest(Vector3(x, 0, z))
	if kk >= 0:   # near the road the terrain follows its height (the villages are flush with the road)
		inland = lerpf(pts[kk].y + 0.15, inland, smoothstep(50.0, 140.0, Vector2(x, z).distance_to(Vector2(pts[kk].x, pts[kk].z))))
	var c := _centro_acropoli()
	var d := Vector2(x, z).distance_to(c)
	var piano := road_floor + 1.0   # clearing at the road's height: the whole temple can be seen from the straight
	inland = lerpf(inland, piano + ACROPOLI_H, 1.0 - smoothstep(ACROPOLI_R * 0.55, ACROPOLI_R, d))
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## Terra secca color paglia, roccia chiara calcarea.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.95, 0.88, 0.58))
	mat.set_shader_parameter("rock_tint", Vector3(1.2, 1.14, 1.02))
	return mat


## Trees on the hills, not on the beach and not on top of the Acropolis.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if Vector2(x, z).distance_to(_centro_acropoli()) < 80.0:   # no trees in front of the temple
		return false
	if _road_dist_at(x, z) < 45.0 and in_villaggio(nearest(Vector3(x, 0, z))):
		return false   # no trees between the village houses
	for t in _centri_templi():
		if Vector2(x, z).distance_to(t) < 32.0: return false
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## For Roadside: the houses stand only in the villages (_build_villaggi), plants and walls only outside.
func _zona_ok(model: String, k: int) -> bool:
	if "casa_" in model or "taverna" in model:
		return false
	return not in_villaggio(k)


func _rail_skip(k: int, _side: float) -> bool:
	return in_villaggio(k)


## The first spot along the `verso` direction (at the given distances) that stays at least `libero` metres from every stretch of
## road and on dry land; if none works, the one farthest from the road. It writes in the log what it chose.
func _posto_libero(da: Vector2, verso: Vector2, distanze: Array, libero: float) -> Vector2:
	var meglio := da + verso * float(distanze[0])
	var meglio_d := -INF
	for giro: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4]:   # if there is no room straight ahead, it turns around
		var dir := verso.rotated(giro)
		for dd: float in distanze:
			var cand := da + dir * dd
			if cand.y > _shore_z(cand.x) - 45.0:
				continue
			var vicino := INF
			for q in pts:
				vicino = minf(vicino, cand.distance_to(Vector2(q.x, q.z)))
			if vicino > meglio_d:
				meglio = cand
				meglio_d = vicino
			if vicino > libero:
				break
		if meglio_d > libero:
			break
	print("[greece] temple %.0f m from the road (%.0f needed)" % [meglio_d, libero])
	return meglio


## The minor temples: on the inner side of the lap (towards the centre), TEMPIO_DIST m from the road.
func _centri_templi() -> Array[Vector2]:
	if _templi.is_empty():
		var s := Vector2.ZERO
		for p in pts: s += Vector2(p.x, p.z)
		var centro := s / maxf(1.0, pts.size())
		for t in TEMPLI:
			var k := _k(start_i + int(float(t[0]) * pts.size()))
			var qui := Vector2(pts[k].x, pts[k].z)
			var verso := (centro - qui).normalized()
			var scelto := _posto_libero(qui, verso, [75.0, 95.0, 115.0, 60.0, -75.0, -95.0, -60.0, 135.0, -115.0, 155.0, -135.0], 30.0 + 45.0 * float(t[1]))
			_templi.append(scelto)
	return _templi


## Three villages: light paved pavement, two rows of white houses flush with the road on both sides, side streets that
## cross the circuit between one block and the next.
func _build_villaggi() -> void:
	_marciapiedi(func(k: int, _lato: float) -> bool: return in_villaggio(k), 3.0, 0.12, Color(1.2, 1.17, 1.1),
		"gray_rocks_alb_ht.png", 2.0)
	var n := pts.size()
	var varco := STRADINA / (n * SAMPLE_STEP)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var case := 0
	for v in VILLAGGI:
		var f: float = v[0]
		_viuzza(st, _k(start_i + int((f - varco * 0.5) * n)), 60.0)
		while f + ISOLATO <= float(v[1]) + 0.001:
			case += _paese(f, f + ISOLATO, CASE_VILLAGGIO, [-1.0, 1.0], 2, 3.2, Vector2(0.0, 0.6), 200.0)
			_viuzza(st, _k(start_i + int((f + ISOLATO + varco * 0.5) * n)), 60.0)
			f += ISOLATO + varco
	_viuzze_fine(st)
	print("[greece] village houses: ", case)


## No houses or kit objects between the finishing straight and the temple, nor around the temple (6/12 evening).
func _kit_ok(x: float, z: float) -> bool:
	var c := _centro_acropoli()
	var via := Vector2(pts[start_i].x, pts[start_i].z)
	for t in _centri_templi():
		if Vector2(x, z).distance_to(t) < 34.0: return false
	return Geometry2D.get_closest_point_to_segment(Vector2(x, z), via, c).distance_to(Vector2(x, z)) > 70.0


## The Parthenon in the middle of the clearing (long axis east-west like the real one) and a few ruins around it.
func _build_acropoli() -> void:
	var c := _centro_acropoli()
	var h := ground_height(c.x, c.y)
	var tempio := (load("res://arte/piante_nostre/partenone.tscn") as PackedScene).instantiate() as Node3D
	tempio.position = Vector3(c.x, h - 0.6, c.y)
	tempio.rotation.y = PI / 2
	add_child(tempio)
	var cts := _centri_templi()
	for i in cts.size():
		var t := cts[i]
		var minore := (load("res://arte/piante_nostre/partenone.tscn") as PackedScene).instantiate() as Node3D
		minore.scale = Vector3.ONE * float(TEMPLI[i][1])
		minore.position = Vector3(t.x, ground_height(t.x, t.y) - 0.4, t.y)
		minore.rotation.y = PI / 2 + i * 0.7
		add_child(minore)
	var rovina := load("res://arte/piante_nostre/colonna_rovina.tscn") as PackedScene
	for k in 5:
		var a := _rng.randf() * TAU; var r := _rng.randf_range(42.0, 52.0)
		var p := c + Vector2(cos(a), sin(a)) * r
		var n := rovina.instantiate() as Node3D
		n.position = Vector3(p.x, ground_height(p.x, p.y) - 0.2, p.y); n.rotation.y = _rng.randf() * TAU
		add_child(n)


## Aegean light: high, white sun, clear air.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0004
			env.fog_light_color = Color(0.78, 0.86, 0.98)
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_color = Color(1.0, 0.97, 0.9)


func menu_camera(t: float) -> Array:
	var c := _centro_acropoli()
	var h := ground_height(c.x, c.y)
	return [Vector3(c.x + sin(t) * 200, h + 45, c.y + cos(t) * 200), Vector3(c.x, h + 10, c.y)]
