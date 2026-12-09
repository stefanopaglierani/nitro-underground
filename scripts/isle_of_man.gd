class_name IsleOfMan
extends Coast
## ISLE OF MAN (6/12/2026, Stefano: "Isola di Man / Irlanda a circuito... ognuna deve avere le sue particolarita',
## le sue texture, e rispecchiare il piu' fedelmente possibile l'ambientazione reale").
## Circuito chiuso (tracks/isola_man.txt, circa 3,9 km) sulla falsariga del Tourist Trophy: strada stretta a due
## corsie tra muretti a secco grigi e siepi, colline verdi e basse, il Mare d'Irlanda a sud (verso +z, come Puerto
## Rico), il tornante vicino alla riva. Luce del nord, cielo chiaro e un po' di foschia.
## Kit nostro (Roadside.ISLE_OF_MAN): cottage imbiancati col tetto d'ardesia, case di pietra grigia, pub colorati,
## frassini, ginestrone giallo, siepi, muretti, pecore e balle di fieno.

## 6/12 sera (Stefano dopo la prova: "la prima meta' di circuito all'interno del paesino, che e' abbastanza caratteristico
## del Tourist Trophy... pieno di case, con le viuzze che si incrociano con il circuito, il marciapiedino di sassi senza
## il guardrail, le case che fanno proprio da confine della strada"): dal via a meta' giro si corre dentro il paese.
const PAESE := 0.5
const CASE_PAESE := ["casa_pietra_manx", "casa_pietra_manx", "casa_pietra_manx", "cottage_irlandese", "cottage_irlandese", "pub_irlandese"]   # pochi pub
const ISOLATO := 0.03      # un isolato di case: questa parte del giro (circa 115 m), poi una viuzza
const VIUZZA := 9.0        # larghezza del varco fra due isolati (m)

func in_paese(k: int) -> bool:
	return float(posmod(k - start_i, pts.size())) / pts.size() < PAESE


func _init() -> void:
	super()
	layout_id = "isola_man"
	rng_seed = 1907            # il primo Tourist Trophy
	noise_seed = 77
	road_floor = SEA + 8.0
	tree_tries = 6000
	strada_stretta(3.6, 1.6)   # strada di campagna a 2 corsie
	usura = 0.4
	palme = false
	scenery_trees = ["nostro_frassino", "nostro_frassino", "nostro_frassino", "nostro_frassino"]
	grass_color = Color(0.85, 1.05, 0.8)   # erba verde e grassa d'Irlanda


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
		["Ambiente", func(): Roadside.dress(self, "isleofman")],
		["Racing line", _build_racing_line],
	]


## Colline verdi e morbide che salgono piano verso l'interno, scogli bassi sulla riva.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metri oltre la riva (negativo: verso l'interno)
	var inland := 20.0 + _noise.get_noise_2d(x, z) * 12.0 + maxf(0.0, -s - 250.0) * 0.02
	# in paese il terreno segue la quota della strada (le case stanno a filo strada, senza scarpate)
	var k := nearest(Vector3(x, 0, z))
	if k >= 0 and in_paese(k):
		var d := Vector2(x, z).distance_to(Vector2(pts[k].x, pts[k].z))
		inland = lerpf(pts[k].y + 0.1, inland, smoothstep(55.0, 130.0, d))
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## Prati verdi e scuri, roccia grigia.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.5, 0.72, 0.42))
	mat.set_shader_parameter("rock_tint", Vector3(0.85, 0.88, 0.9))
	return mat


## Alberi sulle colline, non sulla spiaggia.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if _road_dist_at(x, z) < 40.0 and in_paese(nearest(Vector3(x, 0, z))):
		return false   # niente alberi fra le case
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## Per Roadside: muretti, siepi, pecore e case sparse solo fuori dal paese.
func _zona_ok(_model: String, k: int) -> bool:
	return not in_paese(k)


## In paese niente guardrail: il confine della strada sono le case.
func _rail_skip(k: int, _side: float) -> bool:
	return in_paese(k)


## Il paese: marciapiedino di sassi, isolati di case a filo strada sui due lati e una viuzza fra un isolato e l'altro.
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
		# la viuzza: una striscia d'asfalto che attraversa il circuito nel varco, 45 m per parte
		_viuzza(st, _k(start_i + int((f + ISOLATO + varco * 0.5) * n)))
		f += ISOLATO + varco
	_viuzze_fine(st)
	print("[isleofman] case del paese: ", case)


## Luce del nord: sole piu' basso e freddo, un velo di foschia grigio-azzurra.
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
