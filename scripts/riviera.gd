class_name Riviera
extends Coast
## FRENCH RIVIERA (6/12/2026, Stefano: "Côte d'Azur and Provence as a route... each one must have its own features,
## its own textures, and reflect the real setting as faithfully as possible").
## Open route (tracks/riviera.txt, about 7.6 km) that runs along the sea like the corniche: tight corners, a two-lane
## road halfway up the slope, the sea always on the right (towards +z, like Puerto Rico), dry, steep hills behind.
## Our own kit (Roadside.RIVIERA): Riviera villas, Provençal village houses, stone mas, umbrella pines,
## cypresses, olive trees, rows of lavender, dry-stone walls. The palms of the seafront are the Puerto Rico ones.

func _init() -> void:
	super()
	tinta_rocce = Color(0.92, 0.5, 0.36)   # 8/12: our own 3D rocks, in the colour of the local rock
	layout_id = "riviera"
	rng_seed = 6006
	noise_seed = 66
	road_floor = SEA + 14.0   # the corniche runs halfway up the slope, above the sea
	tree_tries = 9000
	cella = 10.0              # long, narrow route (6 km of coast): 10 m cells
	extent = 3000.0
	strada_stretta(3.6, 1.6)  # two-lane coast road
	slope_run = 0.9           # 6/12 evening: steep rock walls next to the road, on the mountain side
	blend_min = 14.0
	senza_dossi = true        # 6/12 night: the feet of the walls no longer rise over the asphalt
	senza_dossi_extra = 2.2   # covers the pavement too (1.8 m)
	usura = 0.3
	scenery_trees = ["nostro_pino_domestico", "nostro_pino_domestico", "nostro_cipresso", "nostro_ulivo"]
	grass_color = Color(1.05, 1.0, 0.68)   # dry grass of the south of France


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Pavement", _build_lungomare],   # 6/12 evening (Stefano): pavement instead of guardrails, to be tried
		["Pines and palms", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Scenery", func(): Roadside.dress(self, "riviera")],
		["Racing line", _build_racing_line],
	]


## 6/12 evening (Stefano: "a much redder colouring... the setting between Cannes and Saint-Tropez... red rock
## walls inside, and outside the sea"): it is the Corniche d'Or of the Esterel. Right behind the
## road the terrain rises steeply (so it becomes a red rock wall), then high hills; red rocks on the shore.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metres beyond the shore (negative: inland)
	var parete := smoothstep(-52.0, -95.0, s) * (26.0 + _noise.get_noise_2d(x * 2.0, z * 2.0) * 12.0)
	var inland := 20.0 + _noise.get_noise_2d(x, z) * 16.0 + parete + maxf(0.0, -s - 120.0) * 0.4
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## Red porphyry of the Esterel and red earth, dry scrub.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/red_laterite_soil_stones_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/red_laterite_soil_stones_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.05, 0.8, 0.62))
	mat.set_shader_parameter("rock_tint", Vector3(1.35, 0.68, 0.5))
	return mat


## Paved pavement on both sides; towards the sea (on the right) the stone parapet of the corniche.
func _build_lungomare() -> void:
	_marciapiedi(func(_k: int, _lato: float) -> bool: return true, 1.8, 0.14, Color(1.25, 1.2, 1.12),
		"gray_rocks_alb_ht.png", 3.0, 0.8, func(_k: int, lato: float) -> bool: return lato > 0.0)


## Trees everywhere on the hills, not on the beach.
func _plant_ok(x: float, z: float, h: float) -> bool:
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## Mediterranean light: high, warm sun, little haze.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0004
			env.fog_light_color = Color(0.74, 0.84, 0.96)
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_color = Color(1.0, 0.94, 0.82)


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 260, 90, cos(t) * 260), c + Vector3(0, 8, 0)]


## The sea: bigger than Puerto Rico's and centred at half route (the coast is 6 km long).
func _build_sea() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(16000, 16000)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/sea.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mezzo := pts[pts.size() / 2]
	mi.position = Vector3(mezzo.x, SEA, mezzo.z)
	add_child(mi)
