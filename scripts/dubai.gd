class_name Dubai
extends Coast
## DUBAI (6/12/2026, Stefano: "Dubai and desert... each one must have its own features, its own textures, and
## reflect the real setting as faithfully as possible").
## Closed circuit (tracks/dubai.txt, about 3.9 km): the start on an avenue between the skyscrapers near the sea, with our own
## very tall tower (arte/piante_nostre/torre_dubai, stepped with three wings, inspired by the Burj Khalifa but drawn by us),
## then the road goes out into the desert among the orange sand dunes and back into the city.

const CITTA := -300.0     # metres from the shore inland: up to here it is city, beyond it is desert
const TORRE_R := 45.0     # flat clearing around the tower (m)

var _torre := Vector2.INF


func _init() -> void:
	super()
	tinta_rocce = Color(0.88, 0.68, 0.5)   # 8/12: our own 3D rocks, in the colour of the local rock
	layout_id = "dubai"
	rng_seed = 2010            # the year the Burj Khalifa opened
	noise_seed = 71
	road_floor = SEA + 4.0
	tree_tries = 600           # few trees: only in the city
	usura = 0.2                # new, smooth roads
	scenery_trees = ["nostro_ulivo"]   # a few dry trees in the city gardens; the palms are the Puerto Rico ones
	grass_color = Color(1.25, 1.0, 0.7)    # ciuffi secchi color sabbia


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["City and dunes", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Palms", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["The tower", _build_torre],
		["Scenery", func(): Roadside.dress(self, "dubai")],
		["Racing line", _build_racing_line],
	]


func in_citta_xz(x: float, z: float) -> bool:
	return z - _shore_z(x) > CITTA


## For Roadside: skyscrapers and buildings only in the city, boulders and shrubs only in the desert.
func _zona_ok(model: String, k: int) -> bool:
	var citta := in_citta_xz(pts[k].x, pts[k].z)
	if "torre" in model or "palazzo" in model or "hotel" in model:
		return citta
	return not citta


## No kit objects on the tower's clearing.
func _kit_ok(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(_centro_torre()) > TORRE_R + 10.0


## The tower: at the first point inland, behind the start, at least 60 m from every stretch of road.
func _centro_torre() -> Vector2:
	if _torre == Vector2.INF:
		var c := Vector2(pts[start_i].x, pts[start_i].z)
		for passo in 40:
			var p := c + Vector2(0, -60.0 - passo * 10.0)
			var vicino := INF
			for q in pts:
				vicino = minf(vicino, p.distance_to(Vector2(q.x, q.z)))
			if vicino > 60.0:
				_torre = p
				break
		if _torre == Vector2.INF:
			_torre = c + Vector2(0, -120)
	return _torre


## Flat city just above the sea; in the desert soft dunes that grow moving away from the city.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)
	var citta := 3.0 + _noise.get_noise_2d(x, z) * 0.6
	var onda := absf(_noise.get_noise_2d(x * 1.4, z * 0.7))           # dune crests
	var dune := road_floor + 3.0 + onda * 16.0 + maxf(0.0, -s + CITTA - 150.0) * 0.04
	var inland := lerpf(citta, dune, smoothstep(CITTA + 40.0, CITTA - 120.0, s))
	var h := lerpf(inland, SEA - 3.0 - s * 0.06, smoothstep(-30.0, 25.0, s))
	var d := Vector2(x, z).distance_to(_centro_torre())
	return lerpf(h, road_floor, 1.0 - smoothstep(TORRE_R, TORRE_R * 1.5, d))


## Orange sand of the Arabian desert (the same texture as Road 66, lighter and more golden).
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.3, 1.0, 0.68))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))   # sandy roadsides, not green
	mat.set_shader_parameter("cemento_tint", Vector3(0.66, 0.47, 0.42))   # light, warm paving of the city (6/12 night)
	mat.set_shader_parameter("rock_tint", Vector3(1.3, 0.95, 0.7))
	return mat


## 6/12 night: in the city the ground around the avenues is paved (light concrete), not sand.
func _cemento(_k: int, d: float, x: float, z: float) -> float:
	if not in_citta_xz(x, z) or z > _shore_z(x) - 6.0:
		return 0.0
	return (1.0 - smoothstep(105.0, 126.0, d)) * smoothstep(CITTA, CITTA + 40.0, z - _shore_z(x))


## Palms only in the city.
func _plant_ok(x: float, z: float, h: float) -> bool:
	return h > SEA + 1.5 and z < _shore_z(x) - 8.0 and in_citta_xz(x, z) \
		and Vector2(x, z).distance_to(_centro_torre()) > TORRE_R


func _build_torre() -> void:
	var c := _centro_torre()
	var torre := (load("res://arte/piante_nostre/torre_dubai.tscn") as PackedScene).instantiate() as Node3D
	torre.position = Vector3(c.x, ground_height(c.x, c.y) - 0.3, c.y)
	add_child(torre)


## Gulf light: white, very strong sun, warm sandy haze.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0009
			env.fog_light_color = Color(0.93, 0.85, 0.7)
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_color = Color(1.0, 0.95, 0.84)


func menu_camera(t: float) -> Array:
	var c := _centro_torre()
	var h := ground_height(c.x, c.y)
	return [Vector3(c.x + sin(t) * 320, h + 90, c.y + cos(t) * 320), Vector3(c.x, h + 110, c.y)]


## In the city no country guardrails (the avenues have pavements).
func _rail_skip(k: int, _side: float) -> bool:
	return in_citta_xz(pts[k].x, pts[k].z)
