class_name Interstate
extends Mountain
## INTERSTATE 80 (4/12/2026, Stefano: "un'autostrada americana tipo New York - Chicago, gara lunghissima,
## checkpoint molto distanti, poche curve molto ampie, gara di massima velocita'... autostrada a doppia corsia...
## due strade di Road Generator a 4 corsie, con doppi guardrail in mezzo, una che va in un senso, una nell'altro").
## Mappa tracks/autostrada.txt (percorso aperto di 15 km dal 6/12). La gara corre sulla carreggiata di destra; quella di sinistra (carreggiata_b)
## ha il traffico in senso opposto.
## 6/12/2026 (Stefano: "la Interstate la trasformiamo in Autobahn nella foresta nera, bisogna rifare tutta l'ambientazione"):
## diventa AUTOBAHN BLACK FOREST. Colline coperte di abeti neri e faggi, paesi di case a graticcio, fattorie, aree di
## servizio, cartelli blu, paletti e barriere antirumore (kit in Roadside.HIGHWAY), luce fresca e un po' di foschia.

const SPARTITRAFFICO := 2.4   # erba fra i due guardrail di mezzo (m)

func _init() -> void:
	super()
	layout_id = "autostrada"
	usura = 0.3   # 6/12: autostrada tenuta bene (Stefano: usura sempre fra 0.3 e 0.6)
	rng_seed = 8080
	noise_seed = 80
	road_floor = 4.0
	snow_line = 100000.0
	tree_tries = 12000   # 6/12 Foresta Nera: colline coperte di bosco (prima 5000, pianura)
	cella = 8.0               # terreno enorme: celle da 8 m invece di 4
	carreggiata_b = -(2.0 * rail_offset + SPARTITRAFFICO)
	checkpoints = 6           # uno ogni 2 km circa
	view_distance = 2200.0
	extent = 3600.0
	scenery_trees = BLACK_FOREST_TREES
	traffico = 24   # 9/12/2026 (Stefano: "aumentare decisamente il traffico"): prima 9 auto (TRAFFIC_CARS) su 15 km; con 36 gli FPS a 720p crollavano a 22 di media
	grass_color = Color(0.78, 1.0, 0.68)   # prati piu' scuri e freschi della pianura

const BLACK_FOREST_TREES := ["nostro_abete_nero", "nostro_abete_nero", "nostro_faggio", "nostro_abete_nero"]


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Prairie", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Signs", _build_rocks],
		["Cones and signs", func(): Scenery.dress_road(self, false)],
		["Scenery", func(): Roadside.dress(self, "highway")],
		["Noise barriers", _barriere_antirumore],
		["Racing line", _build_racing_line],
	]


## Foresta Nera: colline morbide intorno alla strada, montagne boscose piu' alte lontano.
func _natural(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var colli := maxf(0.0, r - _reach - 100.0) * 0.3
	return 5.0 + _noise.get_noise_2d(x * 0.5, z * 0.5) * 16.0 + colli


## Prato scuro e muschioso: da lontano le colline sembrano coperte di bosco anche dove gli alberi non arrivano.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.46, 0.66, 0.4))
	return mat


## Bosco fitto quasi dappertutto, con qualche radura di prato (dove stanno i paesi).
func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _noise.get_noise_2d(x * 5.0 + 900.0, z * 5.0) > -0.25


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.85
			env.fog_light_color = Color(0.68, 0.76, 0.84)   # foschia fresca fra i boschi
			env.fog_density = 0.0006
			env.adjustment_saturation = 1.05
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-40, 120, 0)
			sun.light_color = Color(1.0, 0.96, 0.9)
			sun.light_energy = 1.25


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 420, 120, cos(t) * 420), c + Vector3(0, 10, 0)]


## 9/12/2026 (Stefano: "alberi e piante dentro la carreggiata accanto a quella di gara, soprattutto verso la fine"):
## con le celle da 8 m, vicino alla strada Mountain misura la distanza vera solo dalla carreggiata di gara, cosi'
## alberi, erba e oggetti finivano sull'asfalto di quella di sinistra. Qui conta anche la seconda carreggiata.
var _griglia_b := {}   # Vector2i(cella da 16 m) -> punti della carreggiata di sinistra li' dentro

func _road_dist_at(x: float, z: float) -> float:
	var d := super(x, z)
	if d > 45.0 + absf(carreggiata_b):
		return d
	if _griglia_b.is_empty():
		for k in pts.size():
			var p := pts[k] + _right(k) * carreggiata_b
			var c := Vector2i(floori(p.x / 16.0), floori(p.z / 16.0))
			if not _griglia_b.has(c):
				_griglia_b[c] = PackedVector2Array()
			_griglia_b[c].append(Vector2(p.x, p.z))
	var c0 := Vector2i(floori(x / 16.0), floori(z / 16.0))
	var q := Vector2(x, z)
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			for p: Vector2 in _griglia_b.get(c0 + Vector2i(dx, dz), PackedVector2Array()):
				d = minf(d, q.distance_to(p))
	return d


## 9/12/2026 (Stefano: "ora sono 1-2 attaccati e sparsi senza senso; 3-4 zone dove ce ne sono 10-12 uno di fianco
## all'altro"): le barriere antirumore non sono piu' nel kit sparso (Roadside.HIGHWAY) ma in ZONE_BARRIERE tratti
## continui di PANNELLI pannelli da 12 m, sui due lati esterni dell'autostrada, nei tratti piu' dritti vicino alle
## frazioni del percorso indicate.
const ZONE_BARRIERE := [0.2, 0.43, 0.64, 0.86]
const PANNELLI := 11
const ALTO_BARRIERA := 4.2

func _barriere_antirumore() -> void:
	var modello := "nostro_barriera_antirumore"
	if not Scenery.exists(modello): return
	var box := AABB(); var primo := true
	for part in Scenery.parts(modello, ALTO_BARRIERA):
		var b: AABB = (part[1] as Transform3D) * (part[0] as Mesh).get_aabb()
		box = b if primo else box.merge(b); primo = false
	var passo := box.size.x
	var lungo := passo * PANNELLI
	# lunghezza lungo il percorso, campione per campione
	var s := PackedFloat32Array([0.0])
	for k in range(1, pts.size()):
		s.append(s[k - 1] + pts[k].distance_to(pts[k - 1]))
	var corpo := StaticBody3D.new(); corpo.name = "BarriereAntirumore"; add_child(corpo)
	var totale := 0
	var fuori := [rail_offset + 4.0, carreggiata_b - rail_offset - 4.0]   # i due lati esterni (destra, sinistra)
	for f: float in ZONE_BARRIERE:
		# il tratto piu' dritto (cambio di direzione minimo) entro 600 m dal punto indicato
		var meglio := -1; var curva_min := INF
		var k0 := s.bsearch(s[s.size() - 1] * f)
		for prova in range(-300, 301, 10):
			var ka := clampi(_k_a(s, s[k0] + prova), 1, pts.size() - 2)
			var kb := clampi(_k_a(s, s[ka] + lungo), 1, pts.size() - 2)
			if kb <= ka: continue
			var c := absf(tangents[ka].signed_angle_to(tangents[kb], Vector3.UP))
			if c < curva_min: curva_min = c; meglio = ka
		if meglio < 0: continue
		var posa: Array = []   # un gruppo per zona: un gruppo unico avrebbe il centro lontano da tutte e la distanza di vista lo spegnerebbe
		for lato: float in fuori:
			for i in PANNELLI:
				var k := _k_a(s, s[meglio] + passo * (i + 0.5))
				var t := tangents[k]; t.y = 0; t = t.normalized()
				var c := pts[k] + _right(k) * lato
				var h := minf(ground_height(c.x - t.x * passo * 0.5, c.z - t.z * passo * 0.5), ground_height(c.x + t.x * passo * 0.5, c.z + t.z * passo * 0.5))
				h = minf(h, ground_height(c.x, c.z))
				var verso := -_right(k) * signf(lato)   # la faccia guarda la strada
				var basis := Basis(Vector3(verso.z, 0, -verso.x).normalized(), Vector3.UP, Vector3(verso.x, 0, verso.z).normalized())
				var xf := Transform3D(basis, Vector3(c.x, h - 0.15, c.z))
				posa.append(xf)
				var cs := CollisionShape3D.new(); var sh := BoxShape3D.new()
				sh.size = Vector3(passo, box.size.y, 0.4); cs.shape = sh
				cs.transform = xf * Transform3D(Basis.IDENTITY, box.get_center())
				corpo.add_child(cs)
		Paesino._semina(self, modello, ALTO_BARRIERA, posa, 700.0)
		totale += posa.size()
	print("[autobahn] barriere antirumore: %d pannelli in %d zone" % [totale, ZONE_BARRIERE.size()])


func _k_a(s: PackedFloat32Array, metri: float) -> int:
	return clampi(s.bsearch(metri), 0, pts.size() - 1)
