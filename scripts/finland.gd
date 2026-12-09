class_name FinlandRally
extends Mountain
## RALLY DI FINLANDIA (4/12/2026, Stefano: "l'ottavo circuito, Finlandia, rally di Finlandia: ambientazione
## completamente innevata, poche case attorno, molti boschi, una vegetazione fitta... curve ce ne possono essere un
## bel po'"). Mappa tracks/finlandia.txt, prende il posto del circuito quadrato. Terreno tutto neve (anche in piano),
## boschi fitti di conifere, qualche casa di legno, luce bassa e fredda.

func _init() -> void:
	super()
	usura = 0.6; tinta_crepe = Color(0.88, 0.9, 0.95)   # 6/12: erosione del gelo, neve dentro le crepe
	layout_id = "finlandia"
	rng_seed = 1952
	noise_seed = 52
	road_floor = 6.0
	snow_line = 100000.0      # per gli alberi: crescono dappertutto (la neve del terreno la mette _terrain_material)
	tree_tries = 16000        # bosco fitto
	extent = 1400.0
	# 6/12/2026: percorso di 13 km (2,5 km di lato): terreno a celle da 8 m come l'Interstate
	cella = 8.0
	strada_stretta(3.6, 1.4)  # 6/12: strada di rally stretta a 2 corsie (7,2 m d'asfalto), non un'autostrada
	extent = 2600.0
	# Nitro-Races 4/12 (kit Rally Finland): abeti innevati dappertutto, betulle d'inverno lungo la strada
	scenery_trees = ["nostro_abete_neve", "nostro_abete_neve", "nostro_betulla_neve", "nostro_abete_neve"]


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Snow", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Forest", _build_trees],
		["Rocks and signs", _build_rocks],
		["Ambiente", func(): Roadside.dress(self, "finland")],
		["Racing line", _build_racing_line],
	]


## Colline basse e boscose, che salgono un po' allontanandosi dal giro.
func _natural(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var colli := maxf(0.0, r - _reach - 60.0) * 0.3 * (0.7 + 0.5 * _noise.get_noise_2d(x * 2.0 + 500.0, z * 2.0))
	return 12.0 + _noise.get_noise_2d(x, z) * 24.0 + colli


func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("snow_line", -1000.0)   # neve dappertutto, meno sui pendii ripidi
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
