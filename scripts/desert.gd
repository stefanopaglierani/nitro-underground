class_name Desert
extends Mountain
## Route 66 in the desert: the circuit drawn on tracks/deserto.txt. A very long straight, a fast
## sweeper, an S through a red-rock canyon, a hairpin at the bottom of it and a little desert
## town with elbow corners: gas station, motel with its big sign, bank, shacks and a water tower.
## Red mesas and buttes all around, cactus and boulders on the sand. Models: Sketchfab, CC-BY
## (assets/LICENSES.md).

## 8/12/2026 (Stefano, marked map): the town is a real western town (WesternTown) straddling the 450 m
## straight; fractions of the route from the start line.
const TOWN_FROM := 0.704
const TOWN_TO := 0.740
## Roadside stops (gas station and motel) on the first straights.
const STOPS_FROM := 0.045
const STOPS_TO := 0.117

var _mesa_noise := FastNoiseLite.new()
## Points along the town's main street: the mesas keep away from them, so the town sits on
## flat sand instead of perching on the rocks.
var paese: WesternTown


func _init() -> void:
	super()
	usura = 0.6; tinta_crepe = Color(0.62, 0.48, 0.34)   # 6/12: old Route 66, sand in the cracks
	layout_id = "deserto"
	rng_seed = 6666
	noise_seed = 66
	road_floor = 2.0
	tree_tries = 0
	snow_line = 100000.0
	tinta_rocce = Color(0.95, 0.56, 0.38)   # arenaria rossa
	view_distance = 1800.0
	# 6/12/2026: 13 km route (3 km side): terrain in 8 m cells like the Interstate
	cella = 8.0
	strada_stretta(3.6, 2.2)  # 6/12: the real Route 66, 2 lanes with wide shoulders
	extent = 3000.0
	road_tint = Color(0.82, 0.8, 0.78)
	verge_tint = Color(1.25, 1.05, 0.85)
	_mesa_noise.seed = 1966
	_mesa_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mesa_noise.frequency = 0.0042


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Desert and canyon", _build_terrain],
		["Asphalt", _build_road],
		# 8/12 (Stefano): "I would remove the guardrails along the whole route"
		["Town", _build_town],
		["Cacti and rocks", _build_desert_plants],
		["Signs", _build_rocks],
		["Scenery", func(): Roadside.dress(self, "desert")],
		# ["Ramps", _build_ramps],  # 4/12 evening (Stefano): jumps removed, they were only for testing the physics
		["Racing line", _build_racing_line],
	]


func _loop_grade(_u: float) -> float:
	return 0.0


## Sand with soft dunes; flat-topped red mesas rise with steep cliffs where the second noise is
## high (the road cuts through them in the canyon).
func _natural(x: float, z: float) -> float:
	if paese == null:
		var n := pts.size()
		paese = WesternTown.new(self, start_i + int((TOWN_FROM + TOWN_TO) / 2.0 * n), 215.0)
		print("[desert] paese: centro ", paese.o, " lungo ", paese.u)
	# 8/12 (Stefano: "the asphalt ribbon sits on a little hill that follows the route... I would bring it back to level 0"):
	# the road is now flat all along at the road_floor height and the dunes undulate around that height; the town sits
	# on a shelf and the mesas keep away from it.
	var piano := paese.peso(x, z, 50.0)
	var largo := paese.peso(x, z, 170.0)
	var dunes := road_floor - 0.1 + _noise.get_noise_2d(x, z) * 6.0 * (1.0 - piano)
	var m := _mesa_noise.get_noise_2d(x, z)
	var r := Vector2(x, z).length()
	var far := smoothstep(_reach - 40.0, _reach + 200.0, r) * 0.25
	var mesa := smoothstep(0.22, 0.3, m + far) * (38.0 + 30.0 * smoothstep(0.3, 0.6, m + far))
	return dunes + mesa * (1.0 - largo)


func _kit_ok(x: float, z: float) -> bool:
	return paese == null or not paese.dentro(x, z, 12.0)


func _terrain_material() -> Material:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/terrain.gdshader")
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("rock_albedo", load("res://arte/texture_dipinte/rock_face_03_alb_ht.png"))
	# 8/12: the shoulder next to the asphalt is sand like the rest (before it came out lawn green: not in the desert)
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.25, 0.92, 0.66))
	mat.set_shader_parameter("grass_scale", 0.035)
	mat.set_shader_parameter("rock_tint", Vector3(1.35, 0.72, 0.5))
	return mat


# ---------- Cactus and rocks ----------

## 8/12/2026: the rocks are our own 3D ones (scripts/rocce.gd), scattered in the desert and in small groups along the road.
func _build_desert_plants() -> void:
	var size := (_gw - 1) * cella
	var cactus_n := Scenery.pieces("desert_cactus_pack").size() if Scenery.exists("desert_cactus_pack") else 0
	var cactus := {}
	var body := StaticBody3D.new()
	add_child(body)
	var rocce := {}
	for i in 5200:
		var x := _min.x + _rng.randf() * size
		var z := _min.y + _rng.randf() * size
		var d := _road_dist_at(x, z)
		if d < rail_offset + 3.0 or d > 300.0:
			continue
		var h := ground_height(x, z)
		var slope := absf(ground_height(x + 2.0, z) - h) + absf(ground_height(x, z + 2.0) - h)
		if slope > 1.2:
			continue
		var in_paese := paese != null and paese.dentro(x, z, 6.0)
		var is_rock := _rng.randf() < 0.45
		if is_rock:
			if in_paese or paese.vicino_casa(x, z, 10.0): continue
			var grande := _rng.randf() < 0.12 and d > 28.0
			var idx := (5 + _rng.randi() % 3) if grande else _rng.randi() % 5
			var raggio := _rng.randf_range(4.0, 9.0) if grande else (_rng.randf_range(1.6, 3.2) if _rng.randf() < 0.3 else _rng.randf_range(0.5, 1.5))
			if d - raggio * 1.4 < rail_offset + 1.5:
				continue   # no rocks sticking out onto the road
			Rocce.aggiungi(rocce, idx, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * raggio), Vector3(x, h - raggio * 0.12, z)))
			if d < 45.0 and raggio > 0.9:
				var shape := CylinderShape3D.new()
				shape.radius = raggio * 0.85
				shape.height = maxf(raggio * 1.2, 2.0)
				var col := CollisionShape3D.new()
				col.shape = shape
				col.position = Vector3(x, h + shape.height / 2.0 - 0.3, z)
				body.add_child(col)
			continue
		if cactus_n == 0 or (in_paese and not paese.libero(x, z, 2.5)) or paese.vicino_casa(x, z, 3.0):
			continue
		var idx := _rng.randi() % cactus_n
		if not cactus.has(idx):
			cactus[idx] = []
		var box: AABB = Scenery.pieces("desert_cactus_pack")[idx]["box"]
		var want := _rng.randf_range(2.5, 6.5) * (0.6 if in_paese else 1.0)
		var s := want / maxf(box.size.y, 0.01)
		if d - maxf(box.size.x, box.size.z) * s * 0.5 < rail_offset + 1.0:
			continue   # Tropical Race (4/12): no rocks or cacti sticking out onto the road
		cactus[idx].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, h - 0.15, z)))
		if d < 40.0:
			var shape := CylinderShape3D.new()
			shape.radius = maxf(box.size.x, box.size.z) * s * 0.3
			shape.height = 3.0
			var col := CollisionShape3D.new()
			col.shape = shape
			col.position = Vector3(x, h + 1.5, z)
			body.add_child(col)
	# stones and boulders along the road too (the ones you see while driving), in small groups
	for i in 520:
		var k := _rng.randi() % pts.size()
		var lato := 1.0 if _rng.randf() < 0.5 else -1.0
		var c := pts[k] + _right(k) * lato * (rail_offset + _rng.randf_range(4.0, 40.0))
		for j in _rng.randi_range(1, 4):
			var x := c.x + _rng.randf_range(-5.0, 5.0); var z := c.z + _rng.randf_range(-5.0, 5.0)
			var d := _road_dist_at(x, z)
			if paese.dentro(x, z, 6.0) or paese.vicino_casa(x, z, 3.0): continue
			var raggio := _rng.randf_range(1.2, 2.6) if j == 0 else _rng.randf_range(0.35, 1.1)
			if d - raggio * 1.4 < rail_offset + 1.5: continue
			var h := ground_height(x, z)
			var idx := _rng.randi() % 5
			Rocce.aggiungi(rocce, idx, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * raggio), Vector3(x, h - raggio * 0.12, z)))
			if raggio > 0.9:
				var shape := CylinderShape3D.new()
				shape.radius = raggio * 0.85
				shape.height = maxf(raggio * 1.2, 2.0)
				var col := CollisionShape3D.new()
				col.shape = shape
				col.position = Vector3(x, h + shape.height / 2.0 - 0.3, z)
				body.add_child(col)
	for idx in cactus:
		Scenery.scatter_piece(self, "desert_cactus_pack", idx, cactus[idx], 420.0)
	var tot := Rocce.semina(self, rocce, tinta_rocce)
	print("[desert] rocce 3D: %d, cactus: %d forme" % [tot, cactus.size()])


# ---------- Town ----------

func _place(name: String, height: float, k: int, side: float, gap: float, body: StaticBody3D, turn := 0.0) -> float:
	var parts := Scenery.parts(name, height)
	var box := AABB()
	var first := true
	for p in parts:
		var b: AABB = (p[1] as Transform3D) * (p[0] as Mesh).get_aabb()
		box = b if first else box.merge(b)
		first = false
	var r := _right(k) * side
	var depth := box.size.z
	var at := pts[k] + r * (rail_offset + gap + depth / 2.0)
	if _road_dist_at(at.x, at.z) < rail_offset + gap + depth / 2.0 - 3.0:
		return 0.0  # another stretch of road is in the way
	at.y = ground_height(at.x, at.z) - 0.2
	var node := Scenery.instance(name, height)
	node.transform = Transform3D(Basis.looking_at(r, Vector3.UP).rotated(Vector3.UP, turn), at)
	add_child(node)
	for g in node.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).visibility_range_end = 900.0
	var shape := BoxShape3D.new()
	shape.size = Vector3(box.size.x, box.size.y, box.size.z)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.transform = Transform3D(node.transform.basis, at + Vector3(0, box.size.y / 2.0, 0))
	body.add_child(col)
	return box.size.x


func _build_town() -> void:
	var body := StaticBody3D.new()
	add_child(body)
	var n := pts.size()
	# 8/12 night (Stefano: "the textures of the new houses are very nice... let's use them on all the houses of the
	# track"): the scattered houses along the route are western too; modern shops, motels and petrol stations removed.
	var quante := paese.costruisci(_rng, 44)
	print("[desert] western town: %d houses (scattered ones included)" % quante)
	# Red buttes far out in the desert.
	if Scenery.exists("desert_desert_cliff"):
		var xfs := []
		for i in 16:
			var a := TAU * i / 16.0 + _rng.randf_range(-0.12, 0.12)
			var r := _reach + _rng.randf_range(180.0, 330.0)
			var at := Vector3(cos(a) * r, 0, sin(a) * r)
			at.y = ground_height(at.x, at.z) - 8.0
			xfs.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), at))
		var h := _rng.randf_range(45.0, 70.0)
		var nodes := Scenery.scatter(self, "desert_desert_cliff", h, xfs)
		for nd in nodes:
			(nd as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------- Track interface ----------

func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.95
			env.fog_light_color = Color(0.95, 0.78, 0.62)
			env.fog_density = 0.00045
			env.adjustment_saturation = 1.15
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-38, 60, 0)
			sun.light_color = Color(1.0, 0.9, 0.76)
			sun.light_energy = 1.45


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 110, cos(t) * 380), c + Vector3(0, 10, 0)]
