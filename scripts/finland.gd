class_name FinlandRally
extends Mountain
## RALLY FINLAND (4/12/2026, Stefano: "the eighth circuit, Finland, Rally Finland: a completely snowy
## setting, few houses around, many woods, dense vegetation... there can be quite a lot of
## corners"). Map tracks/finlandia.txt, it replaces the square circuit. Terrain all snow (even on the flat),
## dense conifer woods, a few wooden houses, low, cold light.

func _init() -> void:
	super()
	usura = 0.6; tinta_crepe = Color(0.88, 0.9, 0.95)   # 6/12: frost erosion, snow in the cracks
	layout_id = "finlandia"
	rng_seed = 1952
	noise_seed = 52
	road_floor = 6.0
	snow_line = 100000.0      # for the trees: they grow everywhere (_terrain_material puts the snow on the terrain)
	tree_tries = 16000        # bosco fitto
	extent = 1400.0
	# 6/12/2026: 13 km route (2.5 km side): terrain in 8 m cells like the Interstate
	cella = 8.0
	# 6/12: a two-lane rally road, not a motorway. 10/12 (Stefano: "it looks very narrow... one lane per
	# direction, but wider. At least half as much again"): from 7.2 to 10.8 m of asphalt
	strada_stretta(5.4, 1.4)
	# 10/12 (Stefano: "level a good piece of ground beside the road... a little bit of flat land beside
	# the asphalt"): 14 m of flat ground beyond the shoulder, then the terrain carries on as before
	spalla = 14.0
	senza_dossi = true        # 10/12: with 8 m cells the terrain grazed the asphalt at 5 points (3 cm)
	extent = 2600.0
	# Nitro-Races 4/12 (Rally Finland kit): snowy firs everywhere, winter birches along the road
	scenery_trees = ["nostro_abete_neve", "nostro_abete_neve", "nostro_betulla_neve", "nostro_abete_neve"]


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Snow", _build_terrain],
		["Asphalt", _build_road],
		# 10/12 (Stefano: "I would absolutely remove the guardrails"): no guardrails
		["Forest", _build_trees],
		["Rocks and signs", _build_rocks],
		["Scenery", func(): Roadside.dress(self, "finland")],
		["Racing line", _build_racing_line],
	]


## Low, wooded hills that rise a little moving away from the lap.
func _natural(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var colli := maxf(0.0, r - _reach - 60.0) * 0.3 * (0.7 + 0.5 * _noise.get_noise_2d(x * 2.0 + 500.0, z * 2.0))
	return 12.0 + _noise.get_noise_2d(x, z) * 24.0 + colli


## 10/12: no trees on the flat strip next to the road
func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _road_dist_at(x, z) > rail_offset + spalla - 2.0


func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("snow_line", -1000.0)   # snow everywhere, less on the steep slopes
	return mat


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 1.0
			env.fog_light_color = Color(0.78, 0.84, 0.94)
			env.fog_density = 0.0012
			env.adjustment_saturation = 0.95
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-22, 140, 0)   # sole basso dell'inverno nordico
			sun.light_color = Color(1.0, 0.9, 0.8)
			sun.light_energy = 1.1


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 110, cos(t) * 380), c + Vector3(0, 10, 0)]
