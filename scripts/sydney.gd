class_name Sydney
extends Coast
## SYDNEY (6/12/2026, Stefano: "Sydney and canyon... each one must have its own features, its own textures, and
## reflect the real setting as faithfully as possible").
## Closed circuit (tracks/sydney.txt, about 3.1 km): the harbour front with the Opera House (our own model,
## arte/piante_nostre/opera_house) on a low headland in the sea, then the road climbs onto a red sandstone plateau
## and runs along the bottom of a canyon (like the Blue Mountains), among eucalyptus trees, and back down to the harbour.

const OPERA_R := 75.0      # radius of the flat headland of the Opera House (m)
const ALTOPIANO := 48.0    # how far the sandstone plateau rises above the road, away from the harbour (m)

var _opera := Vector2.INF


func _init() -> void:
	super()
	tinta_rocce = Color(0.92, 0.6, 0.42)   # 8/12: our own 3D rocks, in the colour of the local rock
	layout_id = "sydney"
	rng_seed = 1973            # the year the Opera House opened
	noise_seed = 61
	road_floor = SEA + 6.0
	tree_tries = 5000
	strada_stretta(3.6, 1.6)
	usura = 0.45
	cella = 8.0               # finer grid: the canyon walls stay sharp
	slope_run = 0.45          # steep sandstone walls next to the road (not the default gentle embankments)
	blend_min = 16.0
	palme = false
	scenery_trees = ["nostro_eucalipto", "nostro_eucalipto", "nostro_eucalipto", "nostro_pino_domestico"]
	grass_color = Color(1.0, 0.95, 0.7)    # erba secca australiana


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Harbour and canyon", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Eucalyptus", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Opera House", _build_opera],
		["Scenery", func(): Roadside.dress(self, "sydney")],
		["Racing line", _build_racing_line],
	]


## The Opera House headland: in front of the road point closest to the sea, inside the harbour.
func _centro_opera() -> Vector2:
	if _opera == Vector2.INF:
		var best := 0
		for k in pts.size():
			if pts[k].z > pts[best].z:
				best = k
		_opera = Vector2(pts[best].x, pts[best].z + SHORE_GAP + 55.0)
	return _opera


## 6/12 evening (Stefano: "in the canyons the terrain ends up over the asphalt making bumps... the red desert under
## the asphalt and the canyon's red earth rock wall in the distance"): the road is flat all along, a flat red desert at the
## road's height, and the canyon walls rise steeply only beyond 90-130 m from the road, inland.
## (_road_d is already computed when Mountain._build_terrain calls _natural; beyond BLEND_FAR it is INF = full wall.)
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metres beyond the shore (negative: inland)
	var piano := road_floor - 0.1 - absf(_noise.get_noise_2d(x, z)) * 0.8   # never above the road
	var d := _road_dist_at(x, z)
	var orlo := 90.0 + _noise.get_noise_2d(x * 2.3, z * 2.3) * 25.0
	var parete := 1.0 if d == INF else smoothstep(orlo, BLEND_FAR, d)
	parete *= smoothstep(-80.0, -200.0, s)   # no walls on the harbour
	var alto := ALTOPIANO + _noise.get_noise_2d(x * 1.7, z * 1.7) * 14.0
	var h := piano + parete * alto
	h = lerpf(h, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))
	var dop := Vector2(x, z).distance_to(_centro_opera())
	return lerpf(h, SEA + 2.5, 1.0 - smoothstep(OPERA_R * 0.7, OPERA_R * 1.15, dop))


## Red and orange sandstone, dry grass.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))   # red desert
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.35, 0.72, 0.48))
	mat.set_shader_parameter("rock_tint", Vector3(1.35, 0.85, 0.6))
	return mat


## Trees on the hills and in the canyon, not on the beach and not on the headland.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if Vector2(x, z).distance_to(_centro_opera()) < OPERA_R:
		return false
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## No kit objects on the headland.
func _kit_ok(x: float, z: float) -> bool:
	if Vector2(x, z).distance_to(_centro_opera()) <= OPERA_R + 5.0:
		return false
	# no boulders hanging on the canyon walls: only where the terrain is almost flat
	var dx := ground_height(x + 2.0, z) - ground_height(x - 2.0, z)
	var dz := ground_height(x, z + 2.0) - ground_height(x, z - 2.0)
	return absf(dx) + absf(dz) < 2.5


## The Opera House with the sails towards the sea (+z) and the staircase towards the city.
func _build_opera() -> void:
	var c := _centro_opera()
	var h := ground_height(c.x, c.y)
	var opera := (load("res://arte/piante_nostre/opera_house.tscn") as PackedScene).instantiate() as Node3D
	opera.position = Vector3(c.x, h - 0.3, c.y)
	add_child(opera)


## Australian light: strong, warm sun, clear sky.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0004
			env.fog_light_color = Color(0.8, 0.88, 1.0)
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_color = Color(1.0, 0.95, 0.86)


func menu_camera(t: float) -> Array:
	var c := _centro_opera()
	var h := ground_height(c.x, c.y)
	return [Vector3(c.x + sin(t) * 220, h + 50, c.y + cos(t) * 220), Vector3(c.x, h + 15, c.y)]
