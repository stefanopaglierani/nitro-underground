class_name JapanTokyo
extends Coast
## TOKYO (6/12/2026, Stefano: "Tokyo e Giappone antico a circuito... ognuna deve avere le sue particolarita', le
## sue texture, e rispecchiare il piu' fedelmente possibile l'ambientazione reale").
## Circuito chiuso (tracks/tokyo.txt, circa 3,2 km): palazzine di Tokyo con le insegne, machiya di legno scuro e case
## tradizionali col tetto di tegole kawara, una collina verde con la pagoda a cinque piani (nostra,
## arte/piante_nostre/pagoda) e i torii, la baia a sud (verso +z), ciliegi in fiore. Stesso schema di Greece.

## 6/12 sera (Stefano: "i templi di Tokio avvicinali di parecchio"): la collina e' piu' piccola e bassa e sta a
## 70 m dal via invece di 150 (la strada piu' vicina passa a circa 60 m dal centro).
const ACROPOLI_R := 48.0    # raggio della collina della pagoda (m) (era 100)
const ACROPOLI_H := 10.0    # quanto sale sopra la campagna intorno (era 28)
const ACROPOLI_DIST := 70.0   # dalla linea del via verso l'interno del giro (era 150)

var _acropoli := Vector2.INF


func _init() -> void:
	super()
	layout_id = "tokyo"
	rng_seed = 1964            # le Olimpiadi di Tokyo
	noise_seed = 19
	road_floor = SEA + 10.0
	tree_tries = 6000
	strada_stretta(3.6, 1.6)
	usura = 0.4
	palme = false
	scenery_trees = ["nostro_ciliegio", "nostro_ciliegio", "nostro_pino_domestico", "nostro_cipresso"]
	grass_color = Color(0.9, 1.04, 0.8)   # erba verde della primavera giapponese


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],
		["Sidewalks", _build_marciapiedi],
		["Cherry trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Pagoda", _build_acropoli],
		["Ambiente", func(): Roadside.dress(self, "tokyo")],
		["Racing line", _build_racing_line],
	]


## La collina della pagoda (nel codice resta il nome di Greece, _acropoli): dentro il giro, ACROPOLI_DIST metri dalla linea del via verso il centro del giro
## (la media dei punti della strada), cosi' la pagoda si vede dal rettilineo d'arrivo.
func _centro_acropoli() -> Vector2:
	if _acropoli == Vector2.INF:
		var s := Vector2.ZERO
		for p in pts:
			s += Vector2(p.x, p.z)
		var centro := s / maxf(1.0, pts.size())
		var via := Vector2(pts[start_i].x, pts[start_i].z)
		_acropoli = via + (centro - via).normalized() * ACROPOLI_DIST
	return _acropoli


## Colline verdi e basse, la collina della pagoda in mezzo (cima piatta), riva bassa.
func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metri oltre la riva (negativo: verso l'interno)
	# 6/12 sera: Tokyo e' una pianura (la citta' moderna ha bisogno di terreno piano per i palazzi)
	var inland := road_floor + 0.5 + _noise.get_noise_2d(x, z) * 1.0 + maxf(0.0, -s - 400.0) * 0.03
	# la pianura segue la quota della strada (niente scarpate fra la strada e i palazzi)
	var k := nearest(Vector3(x, 0, z))
	if k >= 0:
		inland = lerpf(pts[k].y + 0.3 + _noise.get_noise_2d(x, z) * 0.6, inland, smoothstep(150.0, 300.0, _dist2d(x, z, k)))
	var d := Vector2(x, z).distance_to(_centro_acropoli())
	inland += ACROPOLI_H * (1.0 - smoothstep(ACROPOLI_R * 0.45, ACROPOLI_R, d))
	return lerpf(inland, SEA - 3.0 - s * 0.08, smoothstep(-40.0, 20.0, s))


## 6/12 sera (Stefano: "Tokio la farei partire dalla citta' moderna, e ci farei passare il 70% del giro del circuito
## dentro alla citta' moderna"): la citta' moderna va da poco prima del via (15% del giro) fino al 55% dopo.
const CITTA_PRIMA := 0.15
const CITTA_DOPO := 0.55
const MODERNI := ["negozio_tokyo", "palazzo_tokyo", "torre_tokyo"]
const TRADIZIONALI := ["machiya", "casa_giapponese", "torii", "lanterna_pietra"]

func in_citta(k: int) -> bool:
	var f := float(posmod(k - start_i, pts.size())) / pts.size()
	return f < CITTA_DOPO or f > 1.0 - CITTA_PRIMA

## Per Roadside: i palazzi solo nella citta' moderna, le case antiche solo fuori; in citta' pochi ciliegi.
func _zona_ok(model: String, k: int) -> bool:
	var citta := in_citta(k)
	for m in MODERNI:
		if m in model: return citta
	for m in TRADIZIONALI:
		if m in model: return not citta
	if "ciliegio" in model or "pino" in model or "cipresso" in model:
		return not citta or k % 4 == 0
	return true

## 6/12 notte (Stefano: "le case appoggiano sopra al prato invece che su del cemento"): in citta' il terreno intorno
## alla strada e' pavimentato (lastre di cemento), tranne la collina della pagoda.
func _cemento(k: int, d: float, x: float, z: float) -> float:
	if not in_citta(k) or Vector2(x, z).distance_to(_centro_acropoli()) < ACROPOLI_R + 4.0:
		return 0.0
	return 1.0 - smoothstep(105.0, 126.0, d)


## Niente palazzi addosso alla collina della pagoda.
func _kit_ok(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(_centro_acropoli()) > ACROPOLI_R + 6.0


func _dist2d(x: float, z: float, k: int) -> float:
	return Vector2(x, z).distance_to(Vector2(pts[k].x, pts[k].z))


## 6/12 sera (coordinatore per Stefano: "guardrail di campagna da togliere in citta'"): in citta' niente guardrail,
## al loro posto un marciapiede di cemento con il cordolo, su tutti e due i lati.
func _rail_skip(k: int, _side: float) -> bool:
	return in_citta(k)

const MARCIAPIEDE := 4.5   # larghezza del marciapiede (m)
const CORDOLO := 0.16      # altezza del cordolo sopra l'asfalto (m)

func _build_marciapiedi() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var a := rail_offset - 0.15
	var b := a + MARCIAPIEDE
	for side: float in [-1.0, 1.0]:
		for k in n:
			var k2 := _k(k + 1)
			if k2 == k or not in_citta(k) or not in_citta(k2):
				continue
			var r1 := _right(k) * side
			var r2 := _right(k2) * side
			var su := Vector3(0, CORDOLO, 0)
			var p1a := pts[k] + r1 * a; var p1b := pts[k] + r1 * b
			var p2a := pts[k2] + r2 * a; var p2b := pts[k2] + r2 * b
			# piano del marciapiede (u lungo la strada, v di traverso: la texture a lastre viene dalla scala UV)
			_quad(st, p1a + su, p2a + su, p2b + su, p1b + su, side)
			# cordolo verso la strada
			_quad(st, p1a, p2a, p2a + su, p1a + su, side)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.36, 0.35)
	mat.roughness = 0.9
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "Marciapiedi"
	add_child(mi)
	# il marciapiede e' calpestabile: una collisione sottile, cosi' le auto ci salgono sopra
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = mi.mesh.create_trimesh_shape()
	body.add_child(col)
	add_child(body)

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, side: float) -> void:
	if side > 0.0:
		for v in [a, b, c, a, c, d]: st.add_vertex(v)
	else:
		for v in [a, c, b, a, d, c]: st.add_vertex(v)


## Prati verdi, roccia grigia.
func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("grass_tint", Vector3(0.55, 0.74, 0.45))
	mat.set_shader_parameter("rock_tint", Vector3(0.9, 0.9, 0.88))
	return mat


## Alberi sulle colline, non sulla spiaggia e non in cima alla collina della pagoda.
func _plant_ok(x: float, z: float, h: float) -> bool:
	if Vector2(x, z).distance_to(_centro_acropoli()) < ACROPOLI_R * 0.55:
		return false
	# in citta' (entro 120 m dalla strada) un albero su sei: il resto e' palazzi
	if _road_dist_at(x, z) < 120.0 and in_citta(nearest(Vector3(x, 0, z))) and (int(absf(x * 7.0 + z * 13.0)) % 6) != 0:
		return false
	return h > SEA + 3.0 and z < _shore_z(x) - 8.0


## La pagoda in cima alla collina, un anello di lanterne di pietra e tre torii sul sentiero.
func _build_acropoli() -> void:
	var c := _centro_acropoli()
	var h := ground_height(c.x, c.y)
	var tempio := (load("res://arte/piante_nostre/pagoda.tscn") as PackedScene).instantiate() as Node3D
	tempio.position = Vector3(c.x, h - 0.4, c.y)
	tempio.rotation.y = PI / 4
	add_child(tempio)
	var rovina := load("res://arte/piante_nostre/torii.tscn") as PackedScene   # torii e lanterne intorno alla pagoda
	var lanterna := load("res://arte/piante_nostre/lanterna_pietra.tscn") as PackedScene
	for k in 8:
		var l := lanterna.instantiate() as Node3D
		var al := TAU * k / 8.0; var pl := c + Vector2(cos(al), sin(al)) * 12.0
		l.position = Vector3(pl.x, ground_height(pl.x, pl.y) - 0.1, pl.y); add_child(l)
	for k in 3:
		var a := TAU * k / 3.0 + 0.4; var r := 22.0 + k * 6.0
		var p := c + Vector2(cos(a), sin(a)) * r
		var n := rovina.instantiate() as Node3D
		n.position = Vector3(p.x, ground_height(p.x, p.y) - 0.2, p.y); n.rotation.y = -a + PI / 2   # rivolti alla pagoda
		add_child(n)


## Luce di primavera: sole tiepido, un velo di foschia sulla baia.
func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.fog_density = 0.0008
			env.fog_light_color = Color(0.86, 0.86, 0.92)
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_color = Color(1.0, 0.95, 0.9)


func menu_camera(t: float) -> Array:
	var c := _centro_acropoli()
	var h := ground_height(c.x, c.y)
	return [Vector3(c.x + sin(t) * 170, h + 45, c.y + cos(t) * 170), Vector3(c.x, h + 10, c.y)]
