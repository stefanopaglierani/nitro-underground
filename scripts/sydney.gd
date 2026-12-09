class_name Sydney
extends Coast
## SYDNEY (6/12/2026, Stefano: "Sydney e canyon... ognuna deve avere le sue particolarita', le sue texture, e
## rispecchiare il piu' fedelmente possibile l'ambientazione reale").
## Circuito chiuso (tracks/sydney.txt, circa 3,1 km): il lungomare del porto con la Opera House (modello nostro,
## arte/piante_nostre/opera_house) su un promontorio basso nel mare, poi la strada sale in un altopiano di arenaria
## rossa e corre in fondo a un canyon (come le Blue Mountains), fra eucalipti, e torna giu' al porto.

const OPERA_R := 75.0      # raggio del promontorio piano della Opera House (m)
const ALTOPIANO := 48.0    # quanto sale l'altopiano di arenaria sopra la strada, lontano dal porto (m)

var _opera := Vector2.INF


func _init() -> void:
	super()
	tinta_rocce = Color(0.92, 0.6, 0.42)   # 8/12: rocce nostre in 3D, del colore della roccia del posto
	layout_id = "sydney"
	rng_seed = 1973            # l'anno dell'inaugurazione della Opera House
	noise_seed = 61
	road_floor = SEA + 6.0
	tree_tries = 5000
	strada_stretta(3.6, 1.6)
	usura = 0.45
	cella = 8.0               # griglia piu' fitta: le pareti del canyon restano nette
	slope_run = 0.45          # pareti ripide di arenaria accanto alla strada (non le scarpate dolci di serie)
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
		["Ambiente", func(): Roadside.dress(self, "sydney")],
		["Racing line", _build_racing_line],
	]


## Il promontorio della Opera House: davanti al punto della strada piu' vicino al mare, dentro il porto.
func _centro_opera() -> Vector2:
	if _opera == Vector2.INF:
		var best := 0
		for k in pts.size():
			if pts[k].z > pts[best].z:
				best = k
		_opera = Vector2(pts[best].x, pts[best].z + SHORE_GAP + 55.0)
	return _opera


## 6/12 sera (Stefano: "nei canyon il terreno finisce sopra all'asfalto creando dossi... il deserto di colore rosso sotto
## l'asfalto e la parete rocciosa del canyon di terra rossa in lontananza"): strada tutta piana, deserto rosso piatto alla
## quota della strada, e le pareti del canyon che si alzano ripide solo oltre 90-130 m dalla strada, verso l'interno.
## (_road_d e' gia' calcolata quando Mountain._build_terrain chiama _natural; oltre BLEND_FAR vale INF = parete piena.)
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metri oltre la riva (negativo: verso l'interno)
	var piano := road_floor - 0.1 - absf(_noise.get_noise_2d(x, z)) * 0.8   # mai sopra la strada
	var d := _road_dist_at(x, z)
	var orlo := 90.0 + _noise.get_noise_2d(x * 2.3, z * 2.3) * 25.0
	var parete := 1.0 if d == INF else smoothstep(orlo, BLEND_FAR, d)
	parete *= smoothstep(-80.0, -200.0, s)   # niente pareti sul porto
	var alto := ALTOPIANO + _noise.get_noise_2d(x * 1.7, z * 1.7) * 14.0
	var h := piano + parete * alto
	h = lerpf(h, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))
	var dop := Vector2(x, z).distance_to(_centro_opera())
	return lerpf(h, SEA + 2.5, 1.0 - smoothstep(OPERA_R * 0.7, OPERA_R * 1.15, dop))


## Arenaria rossa e arancio, erba secca.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))   # deserto rosso
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.35, 0.72, 0.48))
	mat.set_shader_parameter("rock_tint", Vector3(1.35, 0.85, 0.6))
	return mat


## Alberi sulle colline e nel canyon, non sulla spiaggia e non sul promontorio.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if Vector2(x, z).distance_to(_centro_opera()) < OPERA_R:
		return false
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## Niente oggetti del kit sul promontorio.
func _kit_ok(x: float, z: float) -> bool:
	if Vector2(x, z).distance_to(_centro_opera()) <= OPERA_R + 5.0:
		return false
	# niente massi appesi alle pareti del canyon: solo dove il terreno e' quasi piano
	var dx := ground_height(x + 2.0, z) - ground_height(x - 2.0, z)
	var dz := ground_height(x, z + 2.0) - ground_height(x, z - 2.0)
	return absf(dx) + absf(dz) < 2.5


## La Opera House con le vele verso il mare (+z) e la scalinata verso la citta'.
func _build_opera() -> void:
	var c := _centro_opera()
	var h := ground_height(c.x, c.y)
	var opera := (load("res://arte/piante_nostre/opera_house.tscn") as PackedScene).instantiate() as Node3D
	opera.position = Vector3(c.x, h - 0.3, c.y)
	add_child(opera)


## Luce australiana: sole forte e caldo, cielo limpido.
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
