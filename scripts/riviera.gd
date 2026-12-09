class_name Riviera
extends Coast
## FRENCH RIVIERA (6/12/2026, Stefano: "Costa azzurra e provenza a percorso... ognuna deve avere le sue particolarita',
## le sue texture, e rispecchiare il piu' fedelmente possibile l'ambientazione reale").
## Percorso aperto (tracks/riviera.txt, circa 7,6 km) che corre lungo il mare come la corniche: curve strette, strada a
## due corsie a mezza costa, il mare sempre a destra (verso +z, come Puerto Rico), colline secche e ripide alle spalle.
## Kit nostro (Roadside.RIVIERA): ville della Riviera, case di villaggio provenzale, mas di pietra, pini a ombrello,
## cipressi, ulivi, filari di lavanda, muretti a secco. Le palme del lungomare sono quelle di Puerto Rico.

func _init() -> void:
	super()
	tinta_rocce = Color(0.92, 0.5, 0.36)   # 8/12: rocce nostre in 3D, del colore della roccia del posto
	layout_id = "riviera"
	rng_seed = 6006
	noise_seed = 66
	road_floor = SEA + 14.0   # la corniche corre a mezza costa, sopra il mare
	tree_tries = 9000
	cella = 10.0              # percorso lungo e stretto (6 km di costa): celle da 10 m
	extent = 3000.0
	strada_stretta(3.6, 1.6)  # strada costiera a 2 corsie
	slope_run = 0.9           # 6/12 sera: pareti di roccia ripide accanto alla strada, dal lato della montagna
	blend_min = 14.0
	senza_dossi = true        # 6/12 notte: i piedi delle pareti non salgono piu' sopra l'asfalto
	senza_dossi_extra = 2.2   # copre anche il marciapiede (1,8 m)
	usura = 0.3
	scenery_trees = ["nostro_pino_domestico", "nostro_pino_domestico", "nostro_cipresso", "nostro_ulivo"]
	grass_color = Color(1.05, 1.0, 0.68)   # erba secca del sud della Francia


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Pavement", _build_lungomare],   # 6/12 sera (Stefano): marciapiede al posto dei guardrail, da provare
		["Pines and palms", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Ambiente", func(): Roadside.dress(self, "riviera")],
		["Racing line", _build_racing_line],
	]


## 6/12 sera (Stefano: "una colorazione molto piu' rossa... l'ambiente che sta tra Cannes e Saint-Tropez... delle pareti
## di roccia sul rosso all'interno, e all'esterno invece il mare"): e' la Corniche d'Or dell'Esterel. Subito dietro la
## strada il terreno sale ripido (cosi' diventa parete di roccia rossa), poi colline alte; scogli rossi sulla riva.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metri oltre la riva (negativo: verso l'interno)
	var parete := smoothstep(-52.0, -95.0, s) * (26.0 + _noise.get_noise_2d(x * 2.0, z * 2.0) * 12.0)
	var inland := 20.0 + _noise.get_noise_2d(x, z) * 16.0 + parete + maxf(0.0, -s - 120.0) * 0.4
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## Porfido rosso dell'Esterel e terra rossa, macchia secca.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/red_laterite_soil_stones_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/red_laterite_soil_stones_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.05, 0.8, 0.62))
	mat.set_shader_parameter("rock_tint", Vector3(1.35, 0.68, 0.5))
	return mat


## Marciapiede lastricato sui due lati; verso il mare (a destra) il parapetto di pietra della corniche.
func _build_lungomare() -> void:
	_marciapiedi(func(_k: int, _lato: float) -> bool: return true, 1.8, 0.14, Color(1.25, 1.2, 1.12),
		"gray_rocks_alb_ht.png", 3.0, 0.8, func(_k: int, lato: float) -> bool: return lato > 0.0)


## Alberi dappertutto sulle colline, non sulla spiaggia.
func _plant_ok(x: float, z: float, h: float) -> bool:
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## Luce del Mediterraneo: sole alto e caldo, poca foschia.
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


## Il mare: piu' grande di quello di Puerto Rico e centrato a meta' percorso (la costa e' lunga 6 km).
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
