class_name NewDelhi
extends Mountain
## NEW DELHI (4/12/2026, Stefano: "si parte da una citta' fitta, fatiscente, stretta, piena di traffico, poi si sale
## in montagna e poi si ridiscende in citta'"). Mappa tracks/delhi.txt: gomiti fra i palazzi, salita al 4% sulle
## colline, discesa e di nuovo in citta'. La citta' e' fatta delle nostre case strette una all'altra, in due file,
## con fili della luce su tutti e due i lati e cianfrusaglie; aria calda e velata.

## La citta': frazioni del giro dalla partenza (all'inizio e alla fine del giro).
const CITTA := [[0.0, 0.3], [0.8, 1.0]]
## Nitro-Races 4/12/2026 (kit New Delhi): case indiane di cemento scolorito e file di botteghe con le saracinesche
## (libreria modulare, assets/edifici_nostri), con i serbatoi neri dell'acqua sui tetti; neem e banyan nei boschi.
const CASE := ["casa_indiana", "negozio_indiano"]

var _citta_pts := PackedVector2Array()
var _citta_box := Rect2()


func _init() -> void:
	super()
	tinta_rocce = Color(0.8, 0.62, 0.48)   # 8/12: rocce nostre in 3D, del colore della roccia del posto
	usura = 0.6; tinta_crepe = Color(0.55, 0.45, 0.32)   # 6/12: asfalto rovinato con polvere nelle crepe
	layout_id = "delhi"
	rng_seed = 9191
	noise_seed = 91
	road_floor = 4.0
	snow_line = 100000.0
	tree_tries = 6000
	traffico = 22   # 5/12 (Stefano): "alzerei ancora un po' il traffico nella parte cittadina" (era 16)
	extent = 1600.0
	scenery_trees = ["nostro_neem", "nostro_neem", "nostro_banyan", "nostro_albero"]
	# 5/12 (Stefano: "terreno troppo verde... piu' desertico"): ciuffi d'erba secchi, color paglia, e la meta'.
	grass_color = Color(1.25, 0.95, 0.55)
	grass_amount = 0.5


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["City and hills", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["City", _build_city],
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Ambiente", func(): Roadside.dress(self, "delhi")],
		["Racing line", _build_racing_line],
	]


func _in_citta(x: float, z: float) -> float:
	if _citta_pts.is_empty():
		var n := pts.size()
		for c in CITTA:
			var f: float = c[0] - 0.02
			while f < c[1] + 0.02:
				var p := pts[(start_i + int(f * n) + n) % n]
				_citta_pts.append(Vector2(p.x, p.z))
				f += 0.01
		_citta_box = Rect2(_citta_pts[0], Vector2.ZERO)
		for t in _citta_pts: _citta_box = _citta_box.expand(t)
		_citta_box = _citta_box.grow(170.0)
	if not _citta_box.has_point(Vector2(x, z)):
		return 0.0
	var d := INF
	for t in _citta_pts:
		d = minf(d, t.distance_to(Vector2(x, z)))
	return 1.0 - smoothstep(80.0, 170.0, d)


## In citta' piano; fuori colline e montagne che salgono allontanandosi dal giro.
func _natural(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var monti := maxf(0.0, r - _reach - 40.0) * (0.7 + 0.5 * _noise.get_noise_2d(x * 2.5 + 900.0, z * 2.5))
	var colle := 22.0 + _noise.get_noise_2d(x, z) * 40.0 + monti
	return lerpf(colle, 5.0 + _noise.get_noise_2d(x * 3.0, z * 3.0) * 1.0, _in_citta(x, z))


func _build_city() -> void:
	for c in CITTA:
		_paese(c[0], c[1], CASE, [-1.0, 1.0], 2, 1.2, Vector2(0.2, 1.5), 200.0)   # 4/12 (FPS): case viste fino a 200 m
	_serbatoi()


## Un serbatoio nero dell'acqua (a volte due) su ogni tetto delle case indiane, tutti in una MultiMesh.
## Il tetto e' il piano rivolto in alto piu' alto e piu' grande di 8 m2 (il tetto vero o il locale delle scale).
static var _tetti := {}   # mesh -> [Vector3 centro del tetto, Vector2 mezze misure]
func _serbatoi() -> void:
	var xfs := []
	for mi in find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).mesh
		if m == null or not ("casa_indiana" in m.resource_path or "negozio_indiano" in m.resource_path): continue
		if not _tetti.has(m): _tetti[m] = _tetto(m)
		var t: Array = _tetti[m]
		if t.is_empty(): continue
		var g := (mi as MeshInstance3D).global_transform
		var quanti := 1 if _rng.randf() < 0.6 else 2
		for q in quanti:
			var off := Vector3(_rng.randf_range(-1, 1) * (t[1] as Vector2).x * 0.5, 0, _rng.randf_range(-1, 1) * (t[1] as Vector2).y * 0.5)
			xfs.append(Transform3D(g.basis.orthonormalized() * Basis(Vector3.UP, _rng.randf() * TAU), g * ((t[0] as Vector3) + off)))
	if xfs.is_empty(): return
	var mesh: Mesh = (load("res://arte/piante_nostre/serbatoio_mesh.res") as Mesh)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xfs.size()
	for i in xfs.size(): mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.name = "Serbatoi"; mmi.visibility_range_end = 200.0
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


static func _tetto(m: Mesh) -> Array:
	var livelli := {}   # quota (5 cm) -> [area, somma dei centri pesata, min xz, max xz]
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx = a[Mesh.ARRAY_INDEX]
		var n := (idx as PackedInt32Array).size() if idx != null else v.size()
		for i in range(0, n, 3):
			var p0: Vector3 = v[idx[i] if idx != null else i]; var p1: Vector3 = v[idx[i + 1] if idx != null else i + 1]; var p2: Vector3 = v[idx[i + 2] if idx != null else i + 2]
			var cr := (p1 - p0).cross(p2 - p0)
			if cr.length() < 1e-6 or absf(cr.normalized().y) < 0.95: continue
			var k := roundi(p0.y * 20.0)
			var e: Array = livelli.get(k, [0.0, Vector3.ZERO, Vector2(INF, INF), Vector2(-INF, -INF)])
			var area := cr.length() / 2.0
			e[0] += area; e[1] += (p0 + p1 + p2) / 3.0 * area
			for p in [p0, p1, p2]:
				e[2] = (e[2] as Vector2).min(Vector2(p.x, p.z)); e[3] = (e[3] as Vector2).max(Vector2(p.x, p.z))
			livelli[k] = e
	var quote := livelli.keys(); quote.sort(); quote.reverse()
	for k in quote:
		var e: Array = livelli[k]
		if e[0] >= 8.0:
			var c: Vector3 = e[1] / e[0]
			return [Vector3(c.x, k / 20.0, c.z), ((e[3] as Vector2) - (e[2] as Vector2)) / 2.0 - Vector2(0.8, 0.8)]
	return []


## 5/12 (Stefano): terra arida e polverosa al posto del prato, come la piana del Gange d'estate e le colline del
## Ridge: sabbia color ocra, bordi della strada di terra battuta grigio-ocra, roccia color arenaria.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/gray_rocks_alb_ht.png"))
	mat.set_shader_parameter("grass_tint", Vector3(1.12, 0.9, 0.68))
	mat.set_shader_parameter("grass_scale", 0.035)
	mat.set_shader_parameter("rock_tint", Vector3(1.2, 0.9, 0.7))
	return mat


func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _in_citta(x, z) < 0.2


func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.95
			env.fog_light_color = Color(0.80, 0.70, 0.54)   # smog caldo e polvere (4/12: "molto sporchi e polverosi")
			env.fog_density = 0.0019
			env.adjustment_saturation = 0.82
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			sun.rotation_degrees = Vector3(-45, 75, 0)
			sun.light_color = Color(1.0, 0.88, 0.7)
			sun.light_energy = 1.35


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 110, cos(t) * 380), c + Vector3(0, 10, 0)]
