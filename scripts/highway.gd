class_name Interstate
extends Mountain
## INTERSTATE 80 (4/12/2026, Stefano: "an American motorway like New York - Chicago, a very long race,
## checkpoints very far apart, few very wide bends, a top-speed race... a dual carriageway motorway...
## two 4-lane Road Generator roads, with double guardrails in the middle, one going one way, one the other").
## Map tracks/autostrada.txt (15 km open route since 6/12). The race runs on the right carriageway; the left one (carreggiata_b)
## has the traffic in the opposite direction.
## 6/12/2026 (Stefano: "we turn the Interstate into an Autobahn in the Black Forest, the whole setting must be redone"):
## it becomes AUTOBAHN BLACK FOREST. Hills covered with black firs and beeches, villages of half-timbered houses, farms, service
## areas, blue signs, delineator posts and noise barriers (kit in Roadside.HIGHWAY), fresh light and a little haze.

const SPARTITRAFFICO := 2.4   # grass between the two middle guardrails (m)

func _init() -> void:
	super()
	layout_id = "autostrada"
	usura = 0.3   # 6/12: well-kept motorway (Stefano: wear always between 0.3 and 0.6)
	rng_seed = 8080
	noise_seed = 80
	road_floor = 4.0
	snow_line = 100000.0
	tree_tries = 12000   # 6/12 Black Forest: wooded hills (before 5000, plain)
	cella = 8.0               # huge terrain: 8 m cells instead of 4
	carreggiata_b = -(2.0 * rail_offset + SPARTITRAFFICO)
	checkpoints = 6           # one about every 2 km
	view_distance = 2200.0
	extent = 3600.0
	scenery_trees = BLACK_FOREST_TREES
	traffico = 24   # 9/12/2026 (Stefano: "increase the traffic decisively"): before 9 cars (TRAFFIC_CARS) over 15 km; with 36 the FPS at 720p collapsed to an average of 22
	grass_color = Color(0.78, 1.0, 0.68)   # darker, fresher meadows than the plain

const BLACK_FOREST_TREES := ["nostro_abete_nero", "nostro_abete_nero", "nostro_faggio", "nostro_abete_nero"]


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Prairie", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Signs", _build_rocks],
		["Cones and signs", func(): Scenery.dress_road(self, false)],
		["Scenery", func(): Roadside.dress(self, "highway")],
		["Noise barriers", _barriere_antirumore],
		["Racing line", _build_racing_line],
	]


## Black Forest: soft hills around the road, higher wooded mountains in the distance.
func _natural(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var colli := maxf(0.0, r - _reach - 100.0) * 0.3
	return 5.0 + _noise.get_noise_2d(x * 0.5, z * 0.5) * 16.0 + colli


## Dark, mossy meadow: from afar the hills look covered with forest even where the trees do not reach.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.46, 0.66, 0.4))
	return mat


## Dense forest almost everywhere, with a few meadow clearings (where the villages are).
func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _noise.get_noise_2d(x * 5.0 + 900.0, z * 5.0) > -0.25


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.85
			env.fog_light_color = Color(0.68, 0.76, 0.84)   # fresh haze among the woods
			env.fog_density = 0.0006
			env.adjustment_saturation = 1.05
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-40, 120, 0)
			sun.light_color = Color(1.0, 0.96, 0.9)
			sun.light_energy = 1.25


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 420, 120, cos(t) * 420), c + Vector3(0, 10, 0)]


## 9/12/2026 (Stefano: "trees and plants inside the carriageway next to the racing one, especially towards the end"):
## with 8 m cells, near the road Mountain measures the real distance only from the racing carriageway, so
## trees, grass and objects ended up on the asphalt of the left one. Here the second carriageway counts too.
var _griglia_b := {}   # Vector2i(16 m cell) -> points of the left carriageway inside it

func _road_dist_at(x: float, z: float) -> float:
	var d := super(x, z)
	if d > 45.0 + absf(carreggiata_b):
		return d
	if _griglia_b.is_empty():
		for k in pts.size():
			var p := pts[k] + _right(k) * carreggiata_b
			var c := Vector2i(floori(p.x / 16.0), floori(p.z / 16.0))
			if not _griglia_b.has(c):
				_griglia_b[c] = PackedVector2Array()
			_griglia_b[c].append(Vector2(p.x, p.z))
	var c0 := Vector2i(floori(x / 16.0), floori(z / 16.0))
	var q := Vector2(x, z)
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			for p: Vector2 in _griglia_b.get(c0 + Vector2i(dx, dz), PackedVector2Array()):
				d = minf(d, q.distance_to(p))
	return d


## 9/12/2026 (Stefano: "now there are 1-2 stuck together and scattered without sense; 3-4 areas where there are 10-12 side
## by side"): the noise barriers are no longer in the scattered kit (Roadside.HIGHWAY) but in ZONE_BARRIERE continuous
## stretches of PANNELLI 12 m panels, on the two outer sides of the motorway, in the straightest stretches near the
## given fractions of the route.
const ZONE_BARRIERE := [0.2, 0.43, 0.64, 0.86]
const PANNELLI := 11
const ALTO_BARRIERA := 4.2

func _barriere_antirumore() -> void:
	var modello := "nostro_barriera_antirumore"
	if not Scenery.exists(modello): return
	var box := AABB(); var primo := true
	for part in Scenery.parts(modello, ALTO_BARRIERA):
		var b: AABB = (part[1] as Transform3D) * (part[0] as Mesh).get_aabb()
		box = b if primo else box.merge(b); primo = false
	var passo := box.size.x
	var lungo := passo * PANNELLI
	# length along the route, sample by sample
	var s := PackedFloat32Array([0.0])
	for k in range(1, pts.size()):
		s.append(s[k - 1] + pts[k].distance_to(pts[k - 1]))
	var corpo := StaticBody3D.new(); corpo.name = "BarriereAntirumore"; add_child(corpo)
	var totale := 0
	var fuori := [rail_offset + 4.0, carreggiata_b - rail_offset - 4.0]   # the two outer sides (right, left)
	for f: float in ZONE_BARRIERE:
		# the straightest stretch (minimum change of direction) within 600 m of the given point
		var meglio := -1; var curva_min := INF
		var k0 := s.bsearch(s[s.size() - 1] * f)
		for prova in range(-300, 301, 10):
			var ka := clampi(_k_a(s, s[k0] + prova), 1, pts.size() - 2)
			var kb := clampi(_k_a(s, s[ka] + lungo), 1, pts.size() - 2)
			if kb <= ka: continue
			var c := absf(tangents[ka].signed_angle_to(tangents[kb], Vector3.UP))
			if c < curva_min: curva_min = c; meglio = ka
		if meglio < 0: continue
		var posa: Array = []   # one group per zone: a single group would have its centre far from all of them and the view distance would switch it off
		for lato: float in fuori:
			for i in PANNELLI:
				var k := _k_a(s, s[meglio] + passo * (i + 0.5))
				var t := tangents[k]; t.y = 0; t = t.normalized()
				var c := pts[k] + _right(k) * lato
				var h := minf(ground_height(c.x - t.x * passo * 0.5, c.z - t.z * passo * 0.5), ground_height(c.x + t.x * passo * 0.5, c.z + t.z * passo * 0.5))
				h = minf(h, ground_height(c.x, c.z))
				var verso := -_right(k) * signf(lato)   # the face looks at the road
				var basis := Basis(Vector3(verso.z, 0, -verso.x).normalized(), Vector3.UP, Vector3(verso.x, 0, verso.z).normalized())
				var xf := Transform3D(basis, Vector3(c.x, h - 0.15, c.z))
				posa.append(xf)
				var cs := CollisionShape3D.new(); var sh := BoxShape3D.new()
				sh.size = Vector3(passo, box.size.y, 0.4); cs.shape = sh
				cs.transform = xf * Transform3D(Basis.IDENTITY, box.get_center())
				corpo.add_child(cs)
		Paesino._semina(self, modello, ALTO_BARRIERA, posa, 700.0)
		totale += posa.size()
	print("[autobahn] noise barriers: %d panels in %d zones" % [totale, ZONE_BARRIERE.size()])


func _k_a(s: PackedFloat32Array, metri: float) -> int:
	return clampi(s.bsearch(metri), 0, pts.size() - 1)
