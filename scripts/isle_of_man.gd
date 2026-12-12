class_name IsleOfMan
extends Coast
## ISLE OF MAN (6/12/2026, Stefano: "Isle of Man / Ireland as a circuit... each one must have its own features,
## its own textures, and reflect the real setting as faithfully as possible").
## Closed circuit (tracks/isola_man.txt, about 3.9 km) along the lines of the Tourist Trophy: a narrow two-lane
## road between grey dry-stone walls and hedges, low green hills, the Irish Sea to the south (towards +z, like Puerto
## Rico), the hairpin near the shore. Northern light, a clear sky and a little haze.
## Our own kit (Roadside.ISLE_OF_MAN): whitewashed cottages with slate roofs, grey stone houses, colourful pubs,
## ash trees, yellow gorse, hedges, low walls, sheep and hay bales.

## 6/12 evening (Stefano after the test: "the first half of the circuit inside the village, which is quite typical
## of the Tourist Trophy... full of houses, with the little streets crossing the circuit, the little stone pavement without
## the guardrail, the houses that really make the edge of the road"): from the start to half a lap you race through the village.
const PAESE := 0.5
const CASE_PAESE := ["casa_pietra_manx", "casa_pietra_manx", "casa_pietra_manx", "cottage_irlandese", "cottage_irlandese", "pub_irlandese"]   # pochi pub
const ISOLATO := 0.03      # a block of houses: this part of the lap (about 115 m), then a little street
const VIUZZA := 9.0        # width of the gap between two blocks (m)

func in_paese(k: int) -> bool:
	return float(posmod(k - start_i, pts.size())) / pts.size() < PAESE


func _init() -> void:
	super()
	layout_id = "isola_man"
	rng_seed = 1907            # the first Tourist Trophy
	noise_seed = 77
	road_floor = SEA + 8.0
	tree_tries = 6000
	strada_stretta(3.6, 1.6)   # two-lane country road
	usura = 0.4
	palme = false
	scenery_trees = ["nostro_frassino", "nostro_frassino", "nostro_frassino", "nostro_frassino"]
	grass_color = Color(0.85, 1.05, 0.8)   # lush green Irish grass


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Ash trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Village", _build_paese],
		["Scenery", func(): Roadside.dress(self, "isleofman")],
		["Racing line", _build_racing_line],
	]


## Soft green hills that rise slowly inland, low rocks on the shore.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metres beyond the shore (negative: inland)
	var inland := 20.0 + _noise.get_noise_2d(x, z) * 12.0 + maxf(0.0, -s - 250.0) * 0.02
	# in the village the terrain follows the road's height (the houses are flush with the road, no embankments)
	var k := nearest(Vector3(x, 0, z))
	if k >= 0 and in_paese(k):
		var d := Vector2(x, z).distance_to(Vector2(pts[k].x, pts[k].z))
		inland = lerpf(pts[k].y + 0.1, inland, smoothstep(55.0, 130.0, d))
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## Dark green meadows, grey rock.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.5, 0.72, 0.42))
	mat.set_shader_parameter("rock_tint", Vector3(0.85, 0.88, 0.9))
	return mat


## Trees on the hills, not on the beach.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if _road_dist_at(x, z) < 40.0 and in_paese(nearest(Vector3(x, 0, z))):
		return false   # no trees between the houses
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## For Roadside: walls, hedges, sheep and scattered houses only outside the village.
func _zona_ok(_model: String, k: int) -> bool:
	return not in_paese(k)


## In the village no guardrails: the edge of the road is the houses.
func _rail_skip(k: int, _side: float) -> bool:
	return in_paese(k)


## The village: a little stone pavement, blocks of houses flush with the road on both sides and a little street between one block and the next.
func _build_paese() -> void:
	_marciapiedi(func(k: int, _lato: float) -> bool: return in_paese(k), 3.0, 0.12, Color(0.95, 0.93, 0.9),
		"gray_rocks_alb_ht.png", 2.0)
	var n := pts.size()
	var varco := VIUZZA / (n * SAMPLE_STEP)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f := 0.004
	var case := 0
	while f + ISOLATO < PAESE:
		case += _paese(f, f + ISOLATO, CASE_PAESE, [-1.0, 1.0], 1, 3.2, Vector2(0.0, 0.5), 170.0)
		# the little street: a strip of asphalt that crosses the circuit in the gap, 45 m on each side
		_viuzza(st, _k(start_i + int((f + ISOLATO + varco * 0.5) * n)))
		f += ISOLATO + varco
	_viuzze_fine(st)
	print("[isleofman] village houses: ", case)


## Northern light: a lower, colder sun, a veil of grey-blue haze.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0009
			env.fog_light_color = Color(0.76, 0.82, 0.88)
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.light_color = Color(0.98, 0.96, 0.92)
			sun.rotation_degrees.x = -32.0


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 240, 80, cos(t) * 240), c + Vector3(0, 8, 0)]
