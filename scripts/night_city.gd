class_name NightCity
extends Mountain
## Downtown at night, rebuilt from scratch (v0.11): a street circuit drawn on the map
## tracks/citta_notte.txt (avenues, elbow corners between the blocks, a chicane), lined with
## real building models (Sketchfab, CC-BY: see assets/LICENSES.md) whose windows light up at
## night, a skyline of lit towers all around, street lamps with real light near the camera,
## traffic lights at the crossings and neon blades on the shop fronts.
## The old night city was found too dark, so the light is everywhere: bright blue-violet
## ambient, warm windows and lamp pools on the asphalt, strong glow.

const SIDEWALK := 5.0  # from the guardrail to the building fronts
const LAMP_STEP := 13  # samples between street lamps (26 m), alternating sides
const LIVE_LIGHTS := 8  # real lights moved to the lamps nearest the camera
const BUILD_CHUNK := 80.0  # buildings are grouped in squares this big, so far ones are culled
const VICINO := 150.0  # 4/12 sera (FPS): oltre questa distanza i palazzi veri diventano scatole con le finestre disegnate
const NEON := [Color(1, 0.15, 0.6), Color(0.1, 0.85, 1), Color(0.7, 0.3, 1), Color(1, 0.55, 0.1), Color(0.3, 1, 0.45), Color(1, 0.95, 0.3)]
## Buildings along the streets: [pack, piece, scale, weight]. Piece indexes as shown by
## tools/pack_sheet.gd; the fronts of these models face +z.
## Tropical Race (4/12/2026, Stefano: "Citta' notte, vai con tutti i nostri edifici"): i palazzi sono quelli della
## nostra libreria modulare (assets/edifici_nostri). [modello, pezzo, scala, peso]
## 4/12 pomeriggio (Stefano: "troppe case piccole... utilizzerei piu' gli edifici piu' grandi"): i negozi piccoli
## diventano rari, palazzi, torri, banca e casino' molto piu' frequenti.
## Nitro-Races 4/12/2026 (kit Chicago Night): al posto delle case tropicali (negozietti, palazzi pastello, ristoranti con
## veranda) palazzine e magazzini in mattoni e diner; restano torri, banca, casino' e supermercato.
const STREET_BUILDINGS := [
	["nostro_palazzina_mattoni_001", 0, 1.0, 3], ["nostro_palazzina_mattoni_002", 0, 1.0, 3], ["nostro_palazzina_mattoni_003", 0, 1.0, 3],
	["nostro_palazzina_mattoni_004", 0, 1.0, 3], ["nostro_palazzina_mattoni_005", 0, 1.0, 3], ["nostro_palazzina_mattoni_006", 0, 1.0, 3],
	["nostro_magazzino_mattoni_001", 0, 1.0, 2], ["nostro_magazzino_mattoni_002", 0, 1.0, 2], ["nostro_magazzino_mattoni_005", 0, 1.0, 2],
	["nostro_diner_001", 0, 1.0, 1], ["nostro_diner_004", 0, 1.0, 1],
	["nostro_hotel_torre_001", 0, 1.0, 3], ["nostro_hotel_torre_002", 0, 1.0, 3],
	["nostro_banca_001", 0, 1.0, 3], ["nostro_casino_001", 0, 1.0, 3], ["nostro_casino_002", 0, 1.0, 3],
	["nostro_supermercato_001", 0, 1.0, 1], ["nostro_supermercato_002", 0, 1.0, 1],
]
const TOWERS := [
	["nostro_hotel_torre_001", 0, 1.0, 2], ["nostro_hotel_torre_002", 0, 1.0, 2],
	["nostro_palazzo_residenziale_001", 0, 1.4, 1], ["nostro_palazzo_residenziale_002", 0, 1.4, 1],
]
const LAMP := ["city_street_lights", 0, 1.55]
const TRAFFIC_LIGHT := ["city_street_props_traffic_light", 2, 1.35]
const HYDRANT := ["city_street_props_traffic_light", 4, 1.2]
const BIN := ["city_street_props_traffic_light", 5, 1.2]

var _lamps: Array[Vector3] = []  # lamp heads
var _lamp_colors: Array[Color] = []
var _live: Array[OmniLight3D] = []
var _live_t := 0.0
var _placed: Array[PackedVector2Array] = []  # building footprints
var _fronts: Array = []  # [front centre, outward normal, width, height] of street buildings
var _batches := {}  # [pack, piece, chunk] -> transforms
var _night_meshes := {}  # original mesh -> night copy


func _init() -> void:
	super()
	layout_id = "citta_notte"
	rng_seed = 9090
	noise_seed = 33
	road_floor = 0.25
	view_distance = 1400.0
	tree_tries = 0
	night = true
	road_tint = Color(0.4, 0.4, 0.46)
	verge_tint = Color(0.62, 0.6, 0.66)


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Streets and squares", _build_terrain],
		["Asphalt", _build_road],
		["Side streets", _build_side_streets],
		["Parks", _build_parks],
		["Guardrail", _build_rails],  # 4/12 (Stefano): guardrail di nuovo, a pezzi da 4 m che si staccano negli urti forti
		["Buildings", _build_buildings],
		["Skyscrapers", _build_skyline],
		["Street lights and traffic lights", _build_lamps],
		["Signs", _build_neon],
		["Ambiente", func(): Roadside.dress(self, "night")],
		# ["Ramps", _build_ramps],  # 4/12 sera (Stefano): salti tolti, servivano solo per provare la fisica
		["Racing line", _build_racing_line],
	]


func _loop_grade(_u: float) -> float:
	return 0.0


func _natural(_x: float, _z: float) -> float:
	return 0.0


func _terrain_material() -> Material:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/terrain.gdshader")
	# 4/12 (Stefano: "quella pavimentazione a scacchi e' veramente oscena"): cemento uniforme al posto degli scacchi
	mat.set_shader_parameter("grass_albedo", _tex("brushed_concrete", "diff"))
	mat.set_shader_parameter("rock_albedo", _tex("brushed_concrete", "diff"))
	mat.set_shader_parameter("gravel_albedo", _tex("brushed_concrete", "diff"))
	mat.set_shader_parameter("grass_scale", 0.05)
	mat.set_shader_parameter("grass_tint", Vector3(0.5, 0.5, 0.55))
	return mat


# ---------- Side streets (only to look at) ----------

## 4/12 (Stefano: "creare anche solo per effetto estetico i collegamenti stradali dei vari viali"): strade laterali
## che partono dal circuito e si infilano fra i palazzi, con la riga di mezzeria e le strisce pedonali all'incrocio.
## Solo da vedere: niente collisione (il circuito resta quello), e i palazzi non ci vengono costruiti sopra.
const SIDE_STEP := 55          # campioni fra una strada laterale e l'altra (circa 110 m)
const SIDE_HALF := 5.5         # meta' larghezza della strada laterale
const SIDE_LEN := 150.0

var _side_k: Array = []  # [campione, lato] di ogni strada laterale: li' il guardrail si apre
var _vie: Array = []     # [a, b] in pianta (x, z): tutte le strade interne, tagli compresi
var _incroci: Array = [] # [punto, direzione] dove una strada interna esce dal circuito (strisce pedonali)

## 8/12 sera (Stefano, mappa segnata, segni arancioni: "strade interne che si chiudono nel nulla, le possiamo collegare
## con il resto del circuito... dei piccoli tagli di percorso"): tre strade che attraversano gli isolati da un punto del
## circuito a un altro. Metri del mondo (x, z); i due capi si agganciano da soli al bordo del circuito.
const TAGLI := [
	[Vector2(-246, -287), Vector2(-246, -150), Vector2(-390, -25)],
	[Vector2(180, -42), Vector2(-75, 90)],
	[Vector2(388, -2), Vector2(308, 127), Vector2(274, 213), Vector2(277, 299)],
]
## Segni verdi: parchi veri (prato, recinto, vialetti, alberi) al posto degli alberi isolati sul cemento. [centro, meta' lati]
const PARCHI := [
	[Vector2(-385, 88), Vector2(50, 22)], [Vector2(63, 324), Vector2(70, 22)],
	[Vector2(470, 300), Vector2(30, 35)], [Vector2(378, 128), Vector2(26, 24)],
]


func _rail_skip(k: int, side: float) -> bool:
	for s in _side_k:
		if s[1] == side and absi(k - int(s[0])) * SAMPLE_STEP < SIDE_HALF + 3.0:
			return true
	return false


## Il tratto a-b resta lontano dal circuito (non lo attraversa e non gli corre addosso)?
func _libera(a: Vector2, b: Vector2) -> bool:
	var passi := maxi(1, int(a.distance_to(b) / 6.0))
	for j in passi + 1:
		var q := a.lerp(b, float(j) / passi)
		if _road_dist_at(q.x, q.y) < rail_offset + SIDE_HALF + 4.0:
			return false
	return true


func _build_side_streets() -> void:
	var n := pts.size()
	var ciechi: Array = []   # capi rimasti senza sbocco
	# 1. i tagli
	for t in TAGLI:
		var pl: Array = (t as Array).duplicate()
		for capo: int in [0, pl.size() - 1]:
			var dentro: Vector2 = pl[1] if capo == 0 else pl[pl.size() - 2]
			var k := nearest(Vector3(pl[capo].x, 0, pl[capo].y))
			var r := _right(k)
			var r2 := Vector2(r.x, r.z).normalized()
			var qui := Vector2(pts[k].x, pts[k].z)
			var lato := 1.0 if (dentro - qui).dot(r2) >= 0.0 else -1.0
			pl[capo] = qui + r2 * lato * (rail_offset - 0.5)
			_side_k.append([k, lato])
			_incroci.append([pl[capo], r2 * lato])
		for j in pl.size() - 1:
			_vie.append([pl[j], pl[j + 1]])
	# 2. le strade laterali: dritte dal circuito fin dove incontrano un'altra strada (o 150 m)
	var i := 0
	for k in range(SIDE_STEP / 2, n, SIDE_STEP):
		var side := 1.0 if i % 2 == 0 else -1.0
		i += 1
		var occupato := false
		for sk in _side_k:
			if absi(k - int(sk[0])) < 18: occupato = true
		if occupato: continue
		var r := _right(k) * side
		var dir := Vector2(r.x, r.z).normalized()
		var start := Vector2(pts[k].x, pts[k].z) + dir * (rail_offset - 0.5)
		var lung := 0.0
		while lung < SIDE_LEN:
			var q := start + dir * (lung + 4.0)
			if lung > 12.0 and _road_dist_at(q.x, q.y) < rail_offset + SIDE_HALF + 4.0: break
			lung += 4.0
		if lung < 40.0: continue
		var fine := start + dir * lung
		var chiusa := false
		var meglio := INF
		for v in _vie:
			var x: Variant = Geometry2D.segment_intersects_segment(start + dir * 14.0, start + dir * (lung + 70.0), v[0], v[1])
			if x != null and start.distance_to(x) < meglio and (start.distance_to(x) <= lung or _libera(fine, x)):
				meglio = start.distance_to(x)
		if meglio < INF:
			fine = start + dir * meglio
			chiusa = true
		_side_k.append([k, side])
		_incroci.append([start, dir])
		_vie.append([start, fine])
		if not chiusa: ciechi.append(fine)
	# 3. niente strade che finiscono nel nulla: ogni capo cieco si collega al capo cieco piu' vicino, o alla strada
	# piu' vicina, senza mai attraversare il circuito
	var fatti := {}
	for ai in ciechi.size():
		if fatti.has(ai): continue
		var a: Vector2 = ciechi[ai]
		var arrivo := Vector2.INF
		var md := 330.0
		for bi in ciechi.size():
			var d := a.distance_to(ciechi[bi])
			if bi != ai and d > 8.0 and d < md and _libera(a, ciechi[bi]):
				md = d; arrivo = ciechi[bi]; fatti[bi] = true
		if arrivo == Vector2.INF:
			for v in _vie:
				var q := Geometry2D.get_closest_point_to_segment(a, v[0], v[1])
				var d := a.distance_to(q)
				if d > 8.0 and d < md and _libera(a, q):
					md = d; arrivo = q
		if arrivo != Vector2.INF:
			_vie.append([a, arrivo])
			fatti[ai] = true
	print("[night] strade interne: %d tratti, %d aperture sul circuito" % [_vie.size(), _side_k.size()])
	# 4. si disegnano: asfalto, mezzeria, tondi ai gomiti, strisce pedonali dove escono sul circuito
	var asfalto: Material = load("res://arte/stile/asfalto_manga.tres")
	var bianco := StandardMaterial3D.new(); bianco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bianco.albedo_color = Color(0.85, 0.86, 0.9)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var righe := SurfaceTool.new(); righe.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in _vie:
		var a2: Vector2 = v[0]; var b2: Vector2 = v[1]
		var lungo := a2.distance_to(b2)
		if lungo < 1.0: continue
		var d2 := (b2 - a2) / lungo
		var dir := Vector3(d2.x, 0, d2.y)
		var lat := Vector3(-dir.z, 0, dir.x)
		var pezzi := maxi(1, int(ceil(lungo / 4.0)))
		var passo := lungo / pezzi
		for j in pezzi:
			var a := Vector3(a2.x, 0, a2.y) + dir * (j * passo); var b := a + dir * passo
			var q := [a - lat * SIDE_HALF, a + lat * SIDE_HALF, b - lat * SIDE_HALF, b + lat * SIDE_HALF]
			for h in 4: q[h].y = ground_height(q[h].x, q[h].z) + 0.06
			for idx in [0, 2, 1, 1, 2, 3]:
				st.set_normal(Vector3.UP); st.set_uv(Vector2(q[idx].x, q[idx].z) / 8.0); st.add_vertex(q[idx])
			if j % 2 == 0 and j * passo >= 12.0 and (j + 1) * passo <= lungo - 12.0:
				var su := Vector3(0, ground_height(a.x, a.z) + 0.085, 0)
				_quad(righe, a + su - lat * 0.12, a + su + lat * 0.12, b + su - lat * 0.12, b + su + lat * 0.12)
		for e: Vector2 in [a2, b2]:   # tondo d'asfalto: raccorda i gomiti e gli innesti
			if _road_dist_at(e.x, e.y) < rail_offset + 2.0: continue
			var y := ground_height(e.x, e.y) + 0.06
			for o in 12:
				var q0 := e + Vector2.from_angle(TAU * o / 12.0) * SIDE_HALF; var q1 := e + Vector2.from_angle(TAU * (o + 1) / 12.0) * SIDE_HALF
				for vv in [Vector3(e.x, y, e.y), Vector3(q1.x, y, q1.y), Vector3(q0.x, y, q0.y)]:
					st.set_normal(Vector3.UP); st.set_uv(Vector2(vv.x, vv.z) / 8.0); st.add_vertex(vv)
		# i palazzi stanno fuori dalla strada (+ marciapiede)
		var w := SIDE_HALF + 3.0
		var l2 := Vector2(lat.x, lat.z)
		_placed.append(PackedVector2Array([a2 - d2 * 2.0 - l2 * w, b2 + d2 * w - l2 * w, b2 + d2 * w + l2 * w, a2 - d2 * 2.0 + l2 * w]))
	for inc in _incroci:
		var start := Vector3(inc[0].x, 0, inc[0].y); var dir := Vector3(inc[1].x, 0, inc[1].y)
		var lat := Vector3(-dir.z, 0, dir.x)
		for zz in range(-4, 5):
			var c := start + dir * 6.0 + lat * (zz * 1.1)
			c.y = ground_height(c.x, c.z) + 0.09
			_quad(righe, c - lat * 0.3 - dir * 2.0, c + lat * 0.3 - dir * 2.0, c - lat * 0.3 + dir * 2.0, c + lat * 0.3 + dir * 2.0)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = asfalto
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var mr := MeshInstance3D.new(); mr.mesh = righe.commit(); mr.material_override = bianco
	mr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mr)


# ---------- Parks ----------

func _cassa(st: SurfaceTool, centro: Vector3, misure: Vector3, gira := 0.0) -> void:
	var bm := BoxMesh.new(); bm.size = misure
	st.append_from(bm, 0, Transform3D(Basis(Vector3.UP, gira), centro))


## 8/12 sera (Stefano: "alberi singoli in mezzo al cemento... zone di parco realistiche, gli mettiamo l'erba per terra,
## gli mettiamo un recinto"): un rettangolo di prato con cordolo, cancellata di ferro con quattro cancelli aperti,
## due vialetti in croce, fontana in mezzo, alberi, cespugli e lampioni.
func _build_parks() -> void:
	var prato := SurfaceTool.new(); prato.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ghiaia := SurfaceTool.new(); ghiaia.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pietra := SurfaceTool.new(); pietra.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ferro := SurfaceTool.new(); ferro.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new(); add_child(body)
	var alberi := []; var cespugli := []; var lampioni := []; var fontane := []; var fiori := []
	for pk in PARCHI:
		var c: Vector2 = pk[0]; var m: Vector2 = pk[1]
		# si stringe finche' sta tutto fuori dal circuito e dalle strade interne
		for giro in 10:
			var ok := true
			for o: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
				var q := c + o * m
				if _road_dist_at(q.x, q.y) < rail_offset + SIDEWALK: ok = false
			var fp := PackedVector2Array([c + Vector2(-m.x, -m.y), c + Vector2(m.x, -m.y), c + m, c + Vector2(-m.x, m.y)])
			for other in _placed:
				if not Geometry2D.intersect_polygons(fp, other).is_empty(): ok = false
			if ok: break
			m *= 0.9
		_placed.append(PackedVector2Array([c + Vector2(-m.x, -m.y), c + Vector2(m.x, -m.y), c + m, c + Vector2(-m.x, m.y)]))
		var y := 0.22
		prato.set_normal(Vector3.UP)
		for o: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			prato.set_normal(Vector3.UP); prato.add_vertex(Vector3(c.x + o.x * m.x, y, c.y + o.y * m.y))
		# vialetti in croce e piazzola tonda
		_cassa(ghiaia, Vector3(c.x, y + 0.01, c.y), Vector3(m.x * 2.0, 0.04, 3.0))
		_cassa(ghiaia, Vector3(c.x, y + 0.012, c.y), Vector3(3.0, 0.04, m.y * 2.0))
		var cm := CylinderMesh.new(); cm.top_radius = 6.0; cm.bottom_radius = 6.0; cm.height = 0.05; cm.radial_segments = 20
		ghiaia.append_from(cm, 0, Transform3D(Basis.IDENTITY, Vector3(c.x, y + 0.02, c.y)))
		fontane.append(Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))
		# cordolo e cancellata, con un cancello aperto (5 m) in mezzo a ogni lato
		for lato in 4:
			var lungo_x := lato < 2
			var segno := -1.0 if lato % 2 == 0 else 1.0
			var meta := m.x if lungo_x else m.y
			var fisso := (m.y if lungo_x else m.x) * segno
			for parte: float in [-1.0, 1.0]:
				var da := 2.5; var a := meta
				var mezzo := (da + a) / 2.0 * parte
				var cen := Vector3(c.x + (mezzo if lungo_x else fisso), 0, c.y + (fisso if lungo_x else mezzo))
				var lun := a - da
				var mis := Vector3(lun if lungo_x else 0.4, 0.4, 0.4 if lungo_x else lun)
				_cassa(pietra, cen + Vector3(0, 0.2, 0), mis)
				for alto: float in [0.75, 1.35]:
					_cassa(ferro, cen + Vector3(0, alto, 0), Vector3(lun if lungo_x else 0.06, 0.06, 0.06 if lungo_x else lun))
				var pali := maxi(2, int(lun / 0.5))
				for h in pali + 1:
					var t := lerpf(da, a, float(h) / pali) * parte
					var grosso := 0.14 if h % 6 == 0 else 0.045
					_cassa(ferro, Vector3(c.x + (t if lungo_x else fisso), 0.4 + (0.6 if h % 6 == 0 else 0.5), c.y + (fisso if lungo_x else t)), Vector3(grosso, 1.2 if h % 6 == 0 else 1.0, grosso))
				var sh := BoxShape3D.new(); sh.size = Vector3(mis.x, 1.5, mis.z)
				var col := CollisionShape3D.new(); col.shape = sh; col.position = cen + Vector3(0, 0.75, 0); body.add_child(col)
			# lampione accanto a ogni cancello
			lampioni.append(Transform3D(Basis.IDENTITY, Vector3(c.x + (3.4 if lungo_x else fisso * 0.94), y, c.y + (fisso * 0.94 if lungo_x else 3.4))))
		# alberi a filari nei quattro quarti, cespugli e fiori lungo i vialetti
		for qx: float in [-1.0, 1.0]:
			for qz: float in [-1.0, 1.0]:
				var nx := maxi(1, int((m.x - 6.0) / 9.0)); var nz := maxi(1, int((m.y - 6.0) / 9.0))
				for ix in nx:
					for iz in nz:
						var px := c.x + qx * lerpf(6.0, m.x - 3.5, (ix + 0.5) / nx) + _rng.randf_range(-1.2, 1.2)
						var pz := c.y + qz * lerpf(6.0, m.y - 3.5, (iz + 0.5) / nz) + _rng.randf_range(-1.2, 1.2)
						if Vector2(px, pz).distance_to(c) < 9.0: continue
						var sc := _rng.randf_range(0.8, 1.2)
						alberi.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * sc), Vector3(px, y, pz)))
						var cs := CylinderShape3D.new(); cs.radius = 0.35; cs.height = 3.0
						var cc := CollisionShape3D.new(); cc.shape = cs; cc.position = Vector3(px, 1.5, pz); body.add_child(cc)
				cespugli.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), Vector3(c.x + qx * 7.5, y, c.y + qz * 2.6)))
				fiori.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), Vector3(c.x + qx * 2.6, y, c.y + qz * 7.5)))
				fiori.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), Vector3(c.x + qx * 5.0, y, c.y + qz * 5.0)))
	for dati in [[prato, Color(0.2, 0.42, 0.14)], [ghiaia, Color(0.6, 0.55, 0.45)], [pietra, Color(0.5, 0.5, 0.52)], [ferro, Color(0.06, 0.08, 0.07)]]:
		var mat := StandardMaterial3D.new(); mat.albedo_color = dati[1]; mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var pm := MeshInstance3D.new(); pm.mesh = (dati[0] as SurfaceTool).commit(); pm.material_override = mat
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pm.visibility_range_end = 420.0; add_child(pm)
	Paesino._semina(self, "nostro_albero", 9.0, alberi.slice(0, alberi.size() / 2), 420.0)
	Paesino._semina(self, "nostro_faggio", 11.0, alberi.slice(alberi.size() / 2), 420.0)
	Paesino._semina(self, "nostro_cespuglio", 1.4, cespugli, 200.0)
	Paesino._semina(self, "nostro_fiori", 0.6, fiori, 140.0)
	Paesino._semina(self, "nostro_lampione", 5.0, lampioni, 300.0)
	Paesino._semina(self, "nostro_fontana", 2.6, fontane, 300.0)


func _quad(s: SurfaceTool, a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3) -> void:
	for v in [a0, b0, a1, a1, b0, b1]:
		s.set_normal(Vector3.UP); s.add_vertex(v)


# ---------- Buildings ----------

## A copy of the mesh with the night facade material (lit windows) on every surface.
func _night_mesh(mesh: Mesh) -> Mesh:
	if _night_meshes.has(mesh):
		return _night_meshes[mesh]
	var copy := mesh.duplicate() as Mesh
	for i in copy.get_surface_count():
		var m := copy.surface_get_material(i) as BaseMaterial3D
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/city_facade.gdshader")
		if m:
			sm.set_shader_parameter("albedo_tex", m.albedo_texture)
			sm.set_shader_parameter("tint", m.albedo_color)
		copy.surface_set_material(i, sm)
	_night_meshes[mesh] = copy
	return copy


func _footprint(centre: Vector3, basis: Basis, w: float, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := centre + basis.x * (c.x * w / 2.0) + basis.z * (c.y * d / 2.0)
		out.append(Vector2(p.x, p.z))
	return out


## Whether a footprint is clear of the roads (and of the other buildings).
func _free(fp: PackedVector2Array, road_gap: float) -> bool:
	var probe := Array(fp)
	for i in 4:
		probe.append((fp[i] + fp[(i + 1) % 4]) / 2.0)
	probe.append((fp[0] + fp[2]) / 2.0)
	for q: Vector2 in probe:
		if _road_dist_at(q.x, q.y) < road_gap:
			return false
	var shrunk := PackedVector2Array()
	var c := (fp[0] + fp[2]) / 2.0
	for q in fp:
		shrunk.append(c + (q - c) * 0.96)
	for other in _placed:
		if not Geometry2D.intersect_polygons(shrunk, other).is_empty():
			return false
	return true


func _pick(list: Array) -> Array:
	var total := 0
	for e in list:
		total += e[3]
	var r := _rng.randi() % total
	for e in list:
		r -= e[3]
		if r < 0:
			return e
	return list[0]


## 8/12 sera (Stefano: "molti edifici non hanno le collisioni e la macchina si infila dentro, altri hanno qualcosa di
## invisibile davanti"; i neon "fluttuanti nell'aria"): i palazzi della nostra libreria hanno l'origine su uno spigolo
## della facciata, non al centro. La collisione, l'ingombro e i neon erano calcolati come se fosse al centro, quindi
## stavano spostati di mezzo palazzo. Questa funzione mette il modello col centro della sua scatola in `centro`.
func _xf_palazzo(basis: Basis, s: float, centro: Vector3, box: AABB) -> Transform3D:
	var b := basis.scaled(Vector3.ONE * s)
	var c := box.get_center()
	return Transform3D(b, centro - b * Vector3(c.x, 0, c.z))


func _add_building(e: Array, xf: Transform3D, body: StaticBody3D, size: Vector3, lontano := false, centro := Vector3.INF) -> void:
	if centro == Vector3.INF: centro = xf.origin
	var key := [e[0], e[1], Vector2i(floori(xf.origin.x / BUILD_CHUNK), floori(xf.origin.z / BUILD_CHUNK)), lontano]
	if not _batches.has(key):
		_batches[key] = []
	_batches[key].append(xf)
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, minf(size.y, 30.0), size.z)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.transform = Transform3D(xf.basis.orthonormalized(), centro + Vector3(0, shape.size.y / 2.0, 0))
	body.add_child(col)


func _build_buildings() -> void:
	var body := StaticBody3D.new()
	add_child(body)
	var n := pts.size()
	var front_off := rail_offset + SIDEWALK
	# Street fronts: walk along both sides of the road, one building after the other.
	for side: float in [-1.0, 1.0]:
		var k := 0
		var fails := 0
		while k < n:
			var e := _pick(STREET_BUILDINGS)
			var box: AABB = Scenery.pieces(e[0])[e[1]]["box"]
			var s: float = e[2]
			var w := box.size.x * s
			var d := box.size.z * s
			var r := _right(k) * side
			var centre := pts[k] + r * (front_off + d / 2.0)
			centre.y = road_floor - 0.3
			var basis := Basis.looking_at(r, Vector3.UP)  # model front (+z) towards the road
			var fp := _footprint(centre, basis, w, d)
			if _free(fp, front_off - 1.0):
				_placed.append(fp)
				_add_building(e, _xf_palazzo(basis, s, centre, box), body, Vector3(w, box.size.y * s, d), false, centre)
				_fronts.append([pts[k] + r * front_off, -r, w, box.size.y * s])
				k += int((w + _rng.randf_range(0.5, 4.0)) / SAMPLE_STEP)
				fails = 0
			else:
				fails += 1
				k += 2 if fails < 6 else 6
	# 8/12 sera (Stefano: "completare tutte le stradine interne... se un giocatore vuole andare a esplorare dobbiamo
	# dargli un'ambientazione piu' realistica e completa"): anche le strade interne hanno i palazzi in fila sui due
	# lati, con la facciata sulla strada.
	var lato_via := SIDE_HALF + 3.0
	for v in _vie:
		var a2: Vector2 = v[0]; var b2: Vector2 = v[1]
		var lungo := a2.distance_to(b2)
		if lungo < 30.0: continue
		var d2 := (b2 - a2) / lungo
		for side: float in [-1.0, 1.0]:
			var fuori := Vector3(-d2.y, 0, d2.x) * side
			var sp := 4.0
			while sp < lungo - 4.0:
				var e := _pick(STREET_BUILDINGS)
				var box: AABB = Scenery.pieces(e[0])[e[1]]["box"]
				var s: float = e[2]
				var w := box.size.x * s
				var d := box.size.z * s
				var lungo_via := Vector3(a2.x, 0, a2.y) + Vector3(d2.x, 0, d2.y) * (sp + w / 2.0)
				var centre := lungo_via + fuori * (lato_via + d / 2.0)
				centre.y = road_floor - 0.3
				var basis := Basis.looking_at(fuori, Vector3.UP)
				var fp := _footprint(centre, basis, w, d)
				if _free(fp, front_off):
					_placed.append(fp)
					_add_building(e, _xf_palazzo(basis, s, centre, box), body, Vector3(w, box.size.y * s, d), true, centre)
					_fronts.append([lungo_via + fuori * lato_via, -fuori, w, box.size.y * s, true])
					sp += w + _rng.randf_range(0.5, 5.0)
				else:
					sp += 5.0
	# Second row and gaps: taller buildings further back, facing the nearest road.
	var size := (_gw - 1) * cella
	var impostori: Array[Transform3D] = []
	for i in 1500:   # 4/12: piu' palazzi dietro la prima fila (prima restavano grandi piazzali vuoti)
		var e := _pick(TOWERS if _rng.randf() < 0.75 else STREET_BUILDINGS)
		var box: AABB = Scenery.pieces(e[0])[e[1]]["box"]
		var s: float = e[2]
		var x := _min.x + _rng.randf() * size
		var z := _min.y + _rng.randf() * size
		var dist := _road_dist_at(x, z)
		if dist < front_off + 8.0:
			continue
		var k := nearest(Vector3(x, 0, z))
		var dvera := Vector2(pts[k].x - x, pts[k].z - z).length()
		if dvera > 190.0:   # la griglia delle distanze non arriva fin qui: distanza vera
			continue
		var to_road := Vector3(pts[k].x - x, 0, pts[k].z - z).normalized()
		var basis := Basis.looking_at(-to_road, Vector3.UP)
		var centre := Vector3(x, road_floor - 0.3, z)
		var fp := _footprint(centre, basis, box.size.x * s, box.size.z * s)
		if _free(fp, front_off):
			_placed.append(fp)
			if dvera > 70.0:
				# lontano dalla strada: palazzo "finto" (scatola con le finestre disegnate), stessa sagoma e collisione
				var sz: Vector3 = box.size * s
				impostori.append(Transform3D(basis.scaled(sz), centre + Vector3(0, sz.y / 2.0, 0)))
				var sh := BoxShape3D.new(); sh.size = Vector3(sz.x, minf(sz.y, 30.0), sz.z)
				var cs := CollisionShape3D.new(); cs.shape = sh
				cs.transform = Transform3D(basis, centre + Vector3(0, sh.size.y / 2.0, 0)); body.add_child(cs)
			else:
				_add_building(e, _xf_palazzo(basis, s, centre, box), body, box.size * s, true, centre)
	# le file dietro si vedono solo da vicino (4/12: con tutta la citta' piena gli FPS scendevano a 6-14)
	# 4/12 sera (FPS, misurato con tools/conta_scena.tscn: le torri hotel da sole facevano 3,6 milioni di triangoli):
	# ogni gruppo di palazzi vero si vede fino a VICINO metri; oltre, al suo posto, la stessa scatola con le finestre
	# disegnate dei palazzi lontani.
	var bm := BoxMesh.new()
	var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/palazzo_lontano.gdshader")
	bm.material = sm
	for key in _batches:
		_scatter_night(key[0], key[1], _batches[key], VICINO)
		var box: AABB = Scenery.pieces(key[0])[key[1]]["box"]
		var mm2 := MultiMesh.new(); mm2.transform_format = MultiMesh.TRANSFORM_3D; mm2.mesh = bm
		mm2.instance_count = _batches[key].size()
		for j in _batches[key].size():
			mm2.set_instance_transform(j, (_batches[key][j] as Transform3D) * Transform3D(Basis.from_scale(box.size), box.get_center()))
		var finto := MultiMeshInstance3D.new(); finto.multimesh = mm2
		finto.visibility_range_begin = VICINO; finto.visibility_range_end = 340.0 if key[3] else 800.0
		finto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(finto)
	if not impostori.is_empty():
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = bm
		mm.instance_count = impostori.size()
		for j in impostori.size(): mm.set_instance_transform(j, impostori[j])
		var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.name = "PalazziLontani"
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mmi)


func _scatter_night(pack: String, piece: int, xfs: Array, vis_end: float) -> void:
	var p: Dictionary = Scenery.pieces(pack)[piece]
	for part in p["parts"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		# le torri della nostra libreria hanno gia' le loro finestre: con le finestre accese "finte" venivano a scacchi
		mm.mesh = _night_mesh(part[0]) if (not pack.begins_with("nostro_") or "palazzo_residenziale" in pack or "mattoni" in pack) else part[0]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, (xfs[i] as Transform3D) * (part[1] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.visibility_range_end = vis_end
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)


## Lit towers all round the circuit, far out: the skyline seen above the streets.
func _build_skyline() -> void:
	if not Scenery.exists("city_night_skyline"):
		return
	var centre := Vector3.ZERO
	var reach := 0.0
	for p in pts:
		reach = maxf(reach, Vector2(p.x, p.z).length())
	var xfs := []
	var count := 14
	for i in count:
		var a := TAU * i / count + _rng.randf_range(-0.1, 0.1)
		var r := reach + _rng.randf_range(260.0, 420.0)
		var at := centre + Vector3(cos(a) * r, road_floor - 1.0, sin(a) * r)
		var s := _rng.randf_range(1.8, 2.6)
		xfs.append(Transform3D(Basis.looking_at(at - centre, Vector3.UP).scaled(Vector3.ONE * s), at))
	# The skyline model already has a night texture with lit windows.
	var nodes := Scenery.scatter_piece(self, "city_night_skyline", 0, xfs)
	for nd in nodes:
		(nd as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------- Street lamps, traffic lights, hydrants ----------

func _build_lamps() -> void:
	var n := pts.size()
	var body := StaticBody3D.new()
	add_child(body)
	var lamp_xf := []
	var pools: Array[Transform3D] = []
	var pool_cols: Array[Color] = []
	var heads: Array[Transform3D] = []
	var i := 0
	for k in range(0, n, LAMP_STEP):
		var side := 1.0 if i % 2 == 0 else -1.0
		i += 1
		var r := _right(k) * side
		var base := pts[k] + r * (rail_offset + 0.8)
		if _road_dist_at(base.x, base.z) < rail_offset + 0.3:
			continue   # Tropical Race (4/12): nell'interno delle curve il lampione finirebbe sull'asfalto
		var lamp_col := Color(1.0, 0.8, 0.52) if i % 3 != 0 else Color(0.85, 0.92, 1.0)
		# The model's arm points along -x: turn it over the road.
		lamp_xf.append(Transform3D(Basis.looking_at(r.cross(Vector3.UP), Vector3.UP).scaled(Vector3.ONE * LAMP[2]), base))
		var head := base - r * 2.6 + Vector3(0, 7.6, 0)
		heads.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.9, 0.25, 0.9)), head))
		var ground := head - r * 1.0
		pools.append(Transform3D(Basis.IDENTITY.scaled(Vector3(18, 1, 18)), Vector3(ground.x, pts[k].y + 0.06, ground.z)))
		pool_cols.append(lamp_col)
		_lamps.append(head)
		_lamp_colors.append(lamp_col)
		var shape := CylinderShape3D.new()
		shape.radius = 0.25
		shape.height = 4.0
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position = base + Vector3(0, 2.0, 0)
		body.add_child(col)
	if Scenery.exists(LAMP[0]):
		Scenery.scatter_piece(self, LAMP[0], LAMP[1], lamp_xf, 500.0)
	var head_cols: Array[Color] = []
	for c in _lamp_colors:
		head_cols.append(c)
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	_neon_multimesh(sphere, heads, head_cols, 4.5)
	_light_pools(pools, pool_cols)
	# Traffic lights over the road before the tight corners, hydrants and bins on the pavement.
	var tl := []
	var small := {HYDRANT: [], BIN: []}
	var k := 0
	while k < n:
		if limits[k] < 16.0:
			var kk := posmod(k - 14, n)
			var r := _right(kk)
			tl.append(Transform3D(Basis.looking_at(-r.cross(Vector3.UP), Vector3.UP).scaled(Vector3.ONE * TRAFFIC_LIGHT[2]), pts[kk] + r * (rail_offset + 1.2)))
			k += 40
		else:
			k += 1
	for j in range(0, n, 23):
		var side := 1.0 if _rng.randf() < 0.5 else -1.0
		var what: Array = HYDRANT if _rng.randf() < 0.4 else BIN
		var p := pts[j] + _right(j) * side * (rail_offset + _rng.randf_range(1.5, 3.5))
		small[what].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * what[2]), p))
	if Scenery.exists(TRAFFIC_LIGHT[0]):
		Scenery.scatter_piece(self, TRAFFIC_LIGHT[0], TRAFFIC_LIGHT[1], tl, 400.0)
		for what in small:
			Scenery.scatter_piece(self, what[0], what[1], small[what], 160.0)
	# Real lights, moved to the lamps nearest the camera (see _process).
	for j in (3 if Perf.mobile else LIVE_LIGHTS):
		var l := OmniLight3D.new()
		l.omni_range = 18.0
		l.omni_attenuation = 1.2
		l.light_energy = 2.8
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_live.append(l)


func _light_pools(pools: Array[Transform3D], cols: Array[Color]) -> void:
	var pool_mesh := PlaneMesh.new()
	pool_mesh.size = Vector2.ONE
	var pmat := ShaderMaterial.new()
	pmat.shader = preload("res://shaders/light_pool.gdshader")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = pool_mesh
	mm.instance_count = pools.size()
	for j in pools.size():
		mm.set_instance_transform(j, pools[j])
		mm.set_instance_color(j, cols[j])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = pmat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _neon_multimesh(mesh: Mesh, xfs: Array[Transform3D], cols: Array[Color], energy: float) -> MultiMeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/neon.gdshader")
	mat.set_shader_parameter("energy", energy)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, cols[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


## Neon on the shop fronts: vertical blades sticking out of the walls and long strips over the
## shop windows, in pop colours.
func _build_neon() -> void:
	# 8/12 sera: i neon sono raggruppati a quadrati come i palazzi, e quelli dei palazzi delle strade interne spariscono
	# alla stessa distanza dei loro palazzi (prima restavano accesi nel vuoto, da lontano)
	var gruppi := {}   # [quadrato, lontano] -> [trasformazioni, colori]
	for f in _fronts:
		var at: Vector3 = f[0]
		var out: Vector3 = f[1]
		var w: float = f[2]
		var h: float = f[3]
		var key := [Vector2i(floori(at.x / BUILD_CHUNK), floori(at.z / BUILD_CHUNK)), f.size() > 4]
		if not gruppi.has(key):
			var xa: Array[Transform3D] = []; var ca: Array[Color] = []
			gruppi[key] = [xa, ca]
		var xfs: Array[Transform3D] = gruppi[key][0]
		var cols: Array[Color] = gruppi[key][1]
		var across := Vector3.UP.cross(out).normalized()
		var col: Color = NEON[_rng.randi() % NEON.size()]
		# v0.21: about a third of the old neon (Stefano: too many lights, distracting).
		if h > 5.0 and _rng.randf() < 0.25:
			# Strip above the ground floor.
			# 8/12 sera: le misure lungo gli assi del neon, non del mondo (con .scaled() sulle vie nord-sud la striscia
			# usciva di traverso dal muro, lunga quanto il palazzo: i neon "appesi nel nulla" di Stefano)
			xfs.append(Transform3D(Basis(across * (w * 0.8), Vector3.UP * 0.22, out * 0.15), at + out * 0.1 + Vector3(0, 4.2, 0)))
			cols.append(col)
		if h > 12.0 and _rng.randf() < 0.18:
			var y := _rng.randf_range(7.0, minf(h - 3.0, 18.0))
			var off := _rng.randf_range(-w * 0.35, w * 0.35)
			xfs.append(Transform3D(Basis(out * 1.4, Vector3.UP * 5.5, across * 0.22), at + across * off + out * 0.7 + Vector3(0, y, 0)))
			cols.append(NEON[_rng.randi() % NEON.size()])
	for key in gruppi:
		if (gruppi[key][0] as Array).is_empty(): continue
		var mmi := _neon_multimesh(BoxMesh.new(), gruppi[key][0], gruppi[key][1], 3.4)
		mmi.visibility_range_end = 330.0 if key[1] else 790.0


func _process(delta: float) -> void:
	_live_t -= delta
	if _live_t > 0.0 or _lamps.is_empty():
		return
	_live_t = 0.15
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var at := cam.global_position
	var order: Array = []
	for j in _lamps.size():
		order.append([at.distance_squared_to(_lamps[j]), j])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for j in mini(_live.size(), order.size()):
		var idx: int = order[j][1]
		_live[j].global_position = _lamps[idx] - Vector3(0, 0.6, 0)
		_live[j].light_color = _lamp_colors[idx]
		_live[j].visible = true


# ---------- Track interface ----------

func setup_environment(parent: Node) -> void:
	var env := Environment.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/night_sky.gdshader")
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# Bright night: a strong blue-violet ambient so nothing is ever black.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.56, 0.88)
	env.ambient_light_energy = 0.7
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color(0.24, 0.15, 0.34)
	env.fog_density = 0.0009
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.2
	env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-38, 140, 0)
	moon.light_color = Color(0.7, 0.78, 1.0)
	moon.light_energy = 0.8
	moon.shadow_enabled = true
	moon.shadow_opacity = 0.6
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 70.0   # 4/12 (FPS): era 120
	parent.add_child(moon)


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 280, 75, cos(t) * 280), c + Vector3(0, 12, 0)]
