class_name Mountain
extends Track
## Daytime mountain pass: a closed 2.7 km road that winds, climbs and drops across hills, with
## no guardrails (removed 2026-11-04), rock cuttings where it runs into the slope and pine woods around.
## Everything is generated from fixed seeds, so the track is the same on every run.
## The road is a list of samples every SAMPLE_STEP metres; the AI follows it in either direction.

const SAMPLE_STEP := 2.0
const ROAD_HALF := 6.0  # asphalt: two 6 m lanes
const VERGE := 2.5  # gravel strip between asphalt and guardrail
const RAIL_OFFSET := ROAD_HALF + VERGE + 0.1
const LANE := 3.0  # traffic drives this far right of the centre line
const CELL := 4.0  # terrain grid
const CHUNK := 32  # terrain cells per chunk side
const BLEND := 44.0  # terrain meets the natural ground this far from the road centre
## 4/12/2026 (Stefano: "eliminare tutti quei crepacci e quei burroni attorno"): the bank between the road and the
## natural ground is never steeper than about 1 in SLOPE_RUN, so it may reach out to BLEND_FAR from the road centre.
const SLOPE_RUN := 3.5
const BLEND_FAR := 130.0
## 6/12 sera: un livello puo' volere scarpate ripide (Sydney: le pareti del canyon). Di serie restano dolci.
var slope_run := SLOPE_RUN
## Circuiti con celle grandi e pareti ripide (Riviera): il terreno non sale mai sopra strada e marciapiede.
var senza_dossi := false
var senza_dossi_extra := 0.5
var blend_min := BLEND
const MARGIN := 280.0  # terrain beyond the road
const GRIP := 0.85  # assumed tyre grip for corner speeds (fraction of g)
const DECEL := 8.0  # braking used to plan corner speeds, m/s^2
const PATH_STRIDE := 10  # race path: one point every PATH_STRIDE samples (20 m)
const CHECKPOINTS := 8

## Tree models (Quaternius textured trees, CC0) and how often each is picked.
const TREES := {"Pine_1": 3, "Pine_2": 3, "Pine_3": 3, "Pine_5": 3, "Birch_1": 1, "Birch_3": 1}
const TREE_DIR := "res://assets/props/trees/"
## Realistic conifers from assets/scenery (see Scenery). All of them line the road; the light
## first one also fills the far slopes. Used instead of TREES when present.
const SCENERY_TREES := ["pine", "spruce", "scots_pine", "pine_scan"]
## Nitro-Races (4/12/2026): un circuito puo' usare altri alberi (Rally Finland: abeti e betulle innevati, kit nostro).
var scenery_trees: Array = SCENERY_TREES
## Alpine Circuit (kit nostro, 4/12/2026 sera): abeti rossi (anche lontano) e larici. Lo imposta Main.make_level.
const ALPINE_TREES := ["nostro_abete_alpino", "nostro_abete_alpino", "nostro_larice", "nostro_abete_alpino"]
## Grass clump textures (Yughues grass packs, CC0).
const GRASS := ["grass_01", "grass_02", "grass_04"]
const TEX := "res://assets/materials/%s/%s_%s_1k.jpg"

var pts: Array[Vector3] = []  # road centre, every SAMPLE_STEP m, closed loop
var tangents: Array[Vector3] = []
var limits: PackedFloat32Array  # corner speed at each sample, m/s
var line_off := PackedFloat32Array()  # racing line: offset to the right of the centre at each sample
var line_speed := PackedFloat32Array()  # speed along the racing line, braking and accelerating
var start_i := 0
## 6/12/2026 (Stefano: "Rally Finland dovra' rimanere una gara lungo le strade tortuose... Route 66 dovra' rispettare
## la tipologia di strada reale"): larghezza della strada per livello. Di base 12 m (4 corsie); strade_strette() la
## porta a 2 corsie.
var road_half := ROAD_HALF
var rail_offset := RAIL_OFFSET
var lane := LANE
var corsie := 4
## 6/12/2026: usura dell'asfalto (0 nuovo .. 1 molto rovinato) e colore dentro le crepe (neve, sabbia), vedi
## arte/shader/asfalto_manga.gdshader. Prova senza toccare il codice: -- --usura=0.6
var usura := 0.3   # di base usura leggera (proposta 6/12, in attesa della scelta di Stefano)
var tinta_crepe := Color(0.05, 0.05, 0.06)


## Strada di campagna a 2 corsie: `mezza` = mezza carreggiata d'asfalto, `banchina` = ghiaia fino al guardrail.
func strada_stretta(mezza := 3.6, banchina := 1.4) -> void:
	road_half = mezza
	rail_offset = mezza + banchina + 0.1
	lane = mezza * 0.5
	corsie = 2
## 6/12/2026 (Stefano): routes. aperta = the road is open (map with APERTO): it does not join its own
## start, and the race goes from start_i to finish_i. Index helper: _k() wraps on a circuit, stops at
## the ends on a route.
var aperta := false
var finish_i := -1
var _buckets := {}
var _lane_curve: Curve3D
var _lane_curve_b: Curve3D
var _rng := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()
var _min := Vector2.ZERO  # terrain grid origin (x, z)
var _gw := 0  # terrain vertices per side
var _heights := PackedFloat32Array()
var _road_d := PackedFloat32Array()  # distance from each terrain vertex to the road centre
var _road_k := PackedInt32Array()   # per ogni vertice del terreno, il punto della strada piu' vicino
## Height of the lowest point of the road; -INF keeps the loop where the grade profile puts it.
var road_floor := -INF
## Farthest the road goes from the centre (set with the road line).
var _reach := 540.0
## Snow above this height on the terrain (high mountains).
var snow_line := 105.0
var rng_seed := 4242
var noise_seed := 7
var tree_tries := 9000
## Colour multiplied into the asphalt and the verges (darker at night).
var road_tint := Color.WHITE
var verge_tint := Color(1.25, 1.22, 1.15)
## Map of the circuit (tracks/<layout_id>.txt, see TrackLayout); empty: the old round formula.
var layout_id := ""
var layout: TrackLayout
## 4/12 (circuiti nuovi): quanti checkpoint ha il giro (l'autostrada ne ha meno, molto distanti).
var checkpoints := CHECKPOINTS
## Lato delle celle del terreno (CELL); l'autostrada, enorme, le ha piu' grandi.
var cella := CELL
## 10/12/2026: metri di terreno piano oltre la banchina prima della scarpata (Rally Finland ne vuole di piu')
var spalla := 4.0
## 4/12 (autostrada, Stefano): seconda carreggiata parallela, a questa distanza a destra (+) o a sinistra (-) del
## centro della strada di gara; 0 = nessuna. Ha il suo asfalto del Road Generator, i suoi guardrail e il traffico
## in senso opposto; il terreno e' spianato anche sotto di lei.
var carreggiata_b := 0.0
## Macchine del traffico (Main.TRAFFIC_CARS di base; New Delhi ne vuole di piu').
var traffico := -1
## 8/12/2026: colore delle rocce nostre in 3D (scripts/rocce.gd) di questo circuito.
var tinta_rocce := Color(0.6, 0.62, 0.66)


func _init() -> void:
	view_distance = 1600.0
	extent = 1200.0
	layout_id = "montagna"


func _k(k: int) -> int:
	return clampi(k, 0, pts.size() - 1) if aperta else posmod(k, pts.size())


func build() -> void:
	for step in build_steps():
		(step[1] as Callable).call()


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Mountains", _build_terrain],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],  # 4/12 (Stefano): guardrail di nuovo, a pezzi da 4 m che si staccano negli urti forti
		["Trees", _build_trees],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		# 4/12 sera (kit Alpine nostro): niente piu' lo chalet scaricato, le case nostre le mette Roadside
		["Houses, cones and signs", func(): Scenery.dress_road(self, false)],
		["Scenery", func(): Roadside.dress(self, "mountain")],
		# ["Ramps", _build_ramps],  # 4/12 sera (Stefano): salti tolti, servivano solo per provare la fisica
		["Racing line", _build_racing_line],
	]


# ---------- Road line ----------

func _make_road_line() -> void:
	_rng.seed = rng_seed
	_noise.seed = noise_seed
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 0.0035
	_noise.fractal_octaves = 4
	# Closed loop around the origin: the radius wobbles to make bends, the height follows a grade
	# profile (at most about 12 %) that adds up to zero over the lap.
	var raw: Array[Vector2] = []
	var n := 1400
	if layout_id != "" and TrackLayout.exists(layout_id):
		layout = TrackLayout.load_id(layout_id)
		for w in layout.warnings:
			push_warning("Mappa %s: %s" % [layout_id, w])
		raw.assign(Array(layout.points))
		raw = _ritocca_tracciato(raw)
		n = raw.size()
		aperta = layout.aperto
	else:
		for i in n:
			raw.append(_loop_point(TAU * i / n))
	# Resample evenly.
	var total := 0.0
	for i in (n - 1 if aperta else n):
		total += raw[i].distance_to(raw[(i + 1) % n])
	var count := int(total / SAMPLE_STEP)
	var step := total / count
	var flat: Array[Vector2] = []
	var seg := 0
	var seg_start := 0.0
	for k in count:
		var s := k * step
		while seg < n - 1 and seg_start + raw[seg].distance_to(raw[(seg + 1) % n]) < s:
			seg_start += raw[seg].distance_to(raw[(seg + 1) % n])
			seg += 1
		var a := raw[seg]
		var b := raw[(seg + 1) % n]
		flat.append(a.lerp(b, (s - seg_start) / a.distance_to(b)))
	var h := 0.0
	for k in count:
		var u := TAU * k / count
		pts.append(Vector3(flat[k].x, h, flat[k].y))
		h += (layout.grade_at(float(k) / count) if layout else _loop_grade(u)) * step
	# Spread the tiny closing error over the lap, then lift the whole loop to the level's base.
	var lowest := INF
	for k in count:
		if not aperta: pts[k].y -= h * k / count
		lowest = minf(lowest, pts[k].y)
	if road_floor > -INF:
		for k in count:
			pts[k].y += road_floor - lowest
	_reach = 0.0
	for k in count:
		_reach = maxf(_reach, Vector2(pts[k].x, pts[k].z).length())
	for k in count:
		tangents.append((pts[_k(k + 1)] - pts[_k(k - 1)]).normalized())
	# Corner speed from the curvature over +-10 m.
	limits.resize(count)
	for k in count:
		var t0 := tangents[_k(k - 5)]
		var t1 := tangents[_k(k + 5)]
		var ang := absf(Vector2(t0.x, t0.z).angle_to(Vector2(t1.x, t1.z)))
		var radius := 10.0 * step / maxf(ang, 0.0001)
		limits[k] = sqrt(GRIP * 9.8 * radius)
	for k in count:
		var key := _bucket_key(pts[k])
		if not _buckets.has(key):
			_buckets[key] = []
		_buckets[key].append(k)
	if aperta:
		start_i = int(maxf(layout.start_frac, 0.0) * count)
		finish_i = int(layout.finish_frac * count) if layout.finish_frac > 0.0 else count - 1
		return
	if layout and layout.start_frac >= 0.0:
		start_i = int(layout.start_frac * count) % count
		return
	# Start on the straightest stretch, so the grid and the first metres are easy.
	var best := -INF
	for k in range(0, count, 5):
		var worst := INF
		for j in range(-20, 50):
			worst = minf(worst, limits[(k + j + count) % count])
		if worst > best:
			best = worst
			start_i = k


## 9/12/2026: un livello puo' cambiare un pezzo del tracciato della mappa (visto dall'alto, prima del ricampionamento),
## per esempio una deviazione dentro un paese (Italian Lakes). Di base resta com'e'.
func _ritocca_tracciato(raw: Array[Vector2]) -> Array[Vector2]:
	return raw


## Point of the loop (seen from above) at angle th: the radius wobbles to make bends.
func _loop_point(th: float) -> Vector2:
	var r := 330.0 + 110.0 * sin(3.0 * th + 0.5) + 45.0 * sin(5.0 * th + 1.3) + 20.0 * sin(8.0 * th + 0.2)
	return Vector2(r * cos(th), r * sin(th))


## Road grade (rise per metre) at u, from 0 to TAU round the lap. Must average to zero.
func _loop_grade(u: float) -> float:
	return 0.085 * sin(2.0 * u) + 0.04 * sin(5.0 * u + 1.0)


func _bucket_key(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / 40.0), floori(p.z / 40.0))


## Index of the road sample nearest to p.
func nearest(p: Vector3) -> int:
	var key := _bucket_key(p)
	var best := -1
	var best_d := INF
	for r in 3:
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if r > 0 and absi(dx) != r and absi(dz) != r:
					continue
				var b: Variant = _buckets.get(key + Vector2i(dx, dz))
				if b == null:
					continue
				for k in b:
					var d := Vector2(pts[k].x - p.x, pts[k].z - p.z).length_squared()
					if d < best_d:
						best_d = d
						best = k
		if best >= 0:
			return best
	for k in pts.size():
		var d := Vector2(pts[k].x - p.x, pts[k].z - p.z).length_squared()
		if d < best_d:
			best_d = d
			best = k
	return best


func _right(k: int) -> Vector3:
	var t := tangents[k]
	return Vector3(t.x, 0, t.z).normalized().cross(Vector3.UP)


# ---------- Terrain ----------

func _natural(x: float, z: float) -> float:
	# Around the pass, beyond the road, the ground climbs into high peaks with snow on top.
	var r := Vector2(x, z).length()
	var peaks := maxf(0.0, r - _reach - 90.0) * (0.75 + 0.55 * _noise.get_noise_2d(x * 2.5 + 900.0, z * 2.5))
	return 16.0 + _noise.get_noise_2d(x, z) * 48.0 + peaks


func _build_terrain() -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in pts:
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.z))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.z))
	var cells := ceili(maxf(hi.x - lo.x, hi.y - lo.y) / cella + 2.0 * MARGIN / cella)
	cells = ceili(float(cells) / CHUNK) * CHUNK
	_gw = cells + 1
	_min = (lo + hi) / 2.0 - Vector2.ONE * cells * cella / 2.0
	_heights.resize(_gw * _gw)
	_road_d.resize(_gw * _gw)
	_road_d.fill(INF)
	_road_k.resize(_gw * _gw)
	var road_h := PackedFloat32Array()
	road_h.resize(_gw * _gw)
	# Distance to the road and road height, splatted around every other sample.
	# Near the road every other sample, far from it (the wide gentle banks) every sixth: same result, much faster.
	var fonti: Array[Vector3] = pts.duplicate()
	if carreggiata_b != 0.0:
		for k in pts.size():
			fonti.append(pts[k] + _right(k) * carreggiata_b)
	for pass_ in [[2, BLEND], [6, BLEND_FAR]]:
		var reach := ceili(float(pass_[1]) / cella)
		for k in range(0, fonti.size(), int(pass_[0])):
			var p := fonti[k]
			var cx := roundi((p.x - _min.x) / cella)
			var cz := roundi((p.z - _min.y) / cella)
			for gz in range(maxi(cz - reach, 0), mini(cz + reach, _gw - 1) + 1):
				for gx in range(maxi(cx - reach, 0), mini(cx + reach, _gw - 1) + 1):
					var i := gz * _gw + gx
					var d := Vector2(_min.x + gx * cella - p.x, _min.y + gz * cella - p.z).length()
					if d < _road_d[i]:
						_road_d[i] = d
						road_h[i] = p.y
						_road_k[i] = k % pts.size()
	# 4/12: flat shoulder wide enough for the guardrail and a car that runs off.
	var flat_r := rail_offset + spalla
	for gz in _gw:
		for gx in _gw:
			var i := gz * _gw + gx
			var nat := _natural(_min.x + gx * cella, _min.y + gz * cella)
			var d := _road_d[i]
			if d == INF:
				_heights[i] = nat
			else:
				# 10 cm under the road (v0.18, Stefano): level with it (v0.16, 3 cm) the coarse
				# terrain grid often came up through the asphalt.
				var bed := road_h[i] - 0.1
				# 4/12: the bank is as wide as it needs to be to stay gentle (no more cliffs or ravines beside the road).
				var run := clampf(absf(nat - bed) * slope_run, blend_min - flat_r, BLEND_FAR - flat_r)
				_heights[i] = lerpf(bed, nat, smoothstep(flat_r, flat_r + run, d))
				# 6/12 notte (Stefano, Riviera: "i piedi delle montagne che non vadano sopra l'asfalto"): un triangolo
				# del terreno e' largo fino a cella*1,42; se uno dei suoi vertici sale, la faccia inclinata arriva fin
				# sopra la strada. Quindi tutti i vertici che possono toccare strada e marciapiede non superano il
				# letto della strada (possono stare sotto: i vuoti che fanno da ponticello restano).
				if senza_dossi and d < rail_offset + senza_dossi_extra + cella * 1.42:
					_heights[i] = minf(_heights[i], bed)

	var mat := _terrain_material()
	var body := StaticBody3D.new()
	add_child(body)
	var chunks := cells / CHUNK
	for cz in chunks:
		for cx in chunks:
			var mesh := _terrain_chunk(cx * CHUNK, cz * CHUNK, mat)
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # 4/12 (FPS): il terreno riceve le ombre ma non le fa
			add_child(mi)
			var col := CollisionShape3D.new()
			col.shape = mesh.create_trimesh_shape()
			body.add_child(col)


func _terrain_material() -> Material:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/terrain.gdshader")
	mat.set_shader_parameter("grass_albedo", load("res://arte/texture_dipinte/sparse_grass_alb_ht.png"))
	mat.set_shader_parameter("rock_albedo", load("res://arte/texture_dipinte/rock_face_03_alb_ht.png"))
	mat.set_shader_parameter("gravel_albedo", load("res://arte/texture_dipinte/rocky_terrain_02_alb_ht.png"))
	mat.set_shader_parameter("snow_line", snow_line)
	return mat


## Quanto e' pavimentato (0-1) il terreno in (x, z): k = punto della strada piu' vicino, d = distanza dalla strada.
## I livelli con una citta' lo ridefiniscono (Tokyo, Dubai).
func _cemento(_k: int, _d: float, _x: float, _z: float) -> float:
	return 0.0


func _terrain_chunk(x0: int, z0: int, mat: Material) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var side := CHUNK + 1
	for gz in range(z0, z0 + side):
		for gx in range(x0, x0 + side):
			var i := gz * _gw + gx
			verts.append(Vector3(_min.x + gx * cella, _heights[i], _min.y + gz * cella))
			var hl := _heights[gz * _gw + maxi(gx - 1, 0)]
			var hr := _heights[gz * _gw + mini(gx + 1, _gw - 1)]
			var hd := _heights[maxi(gz - 1, 0) * _gw + gx]
			var hu := _heights[mini(gz + 1, _gw - 1) * _gw + gx]
			normals.append(Vector3(hl - hr, 2.0 * cella, hd - hu).normalized())
			var near := 1.0 - smoothstep(rail_offset + 2.0, rail_offset + 8.0, _road_d[i])
			# 6/12 notte: il verde dice allo shader dove il terreno e' pavimentato (citta': cemento, non prato)
			var cem := _cemento(_road_k[i], _road_d[i], _min.x + gx * cella, _min.y + gz * cella) if _road_d[i] < INF else 0.0
			colors.append(Color(near, cem, 0))
	for z in CHUNK:
		for x in CHUNK:
			var a := z * side + x
			var b := a + 1
			var c := a + side
			var d := c + 1
			for v in [a, b, c, b, d, c]:
				idx.append(v)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	return mesh


## Terrain height at (x, z), bilinear between grid vertices.
func ground_height(x: float, z: float) -> float:
	var fx := clampf((x - _min.x) / cella, 0.0, _gw - 1.001)
	var fz := clampf((z - _min.y) / cella, 0.0, _gw - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var h00 := _heights[iz * _gw + ix]
	var h10 := _heights[iz * _gw + ix + 1]
	var h01 := _heights[(iz + 1) * _gw + ix]
	var h11 := _heights[(iz + 1) * _gw + ix + 1]
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func _road_dist_at(x: float, z: float) -> float:
	var gx := clampi(roundi((x - _min.x) / cella), 0, _gw - 1)
	var gz := clampi(roundi((z - _min.y) / cella), 0, _gw - 1)
	var d := _road_d[gz * _gw + gx]
	# 6/12 notte (Riviera, celle da 10 m: "ciuffi d'erba in mezzo all'asfalto"): con le celle grandi la distanza del
	# vertice piu' vicino sbaglia anche di 7 m. Vicino alla strada si misura quella vera, dai punti del tracciato.
	if cella > 6.0 and d < 45.0:
		return _dist_strada_vera(x, z)
	return d


var _griglia_punti := {}   # Vector2i(cella da 16 m) -> indici dei punti della strada li' dentro

func _dist_strada_vera(x: float, z: float) -> float:
	if _griglia_punti.is_empty():
		for k in pts.size():
			var c := Vector2i(floori(pts[k].x / 16.0), floori(pts[k].z / 16.0))
			if not _griglia_punti.has(c):
				_griglia_punti[c] = PackedInt32Array()
			_griglia_punti[c].append(k)
	var best := INF
	var c0 := Vector2i(floori(x / 16.0), floori(z / 16.0))
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			var lista: PackedInt32Array = _griglia_punti.get(c0 + Vector2i(dx, dz), PackedInt32Array())
			for k in lista:
				best = minf(best, Vector2(x - pts[k].x, z - pts[k].z).length())
	return best


func _tex(folder: String, kind: String) -> Texture2D:
	var path := TEX % [folder, folder, kind]
	return load(path) if ResourceLoader.exists(path) else null


func _pbr(folder: String) -> BaseMaterial3D:
	var m := ORMMaterial3D.new()
	m.albedo_texture = _tex(folder, "diff")
	m.orm_texture = _tex(folder, "arm")
	m.normal_enabled = true
	m.normal_texture = _tex(folder, "nor_gl")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


# ---------- Road, verges, markings ----------

func _build_road() -> void:
	if aperta: _chiusure()
	# Tropical Race (4/12): la strada fatta con Godot Road Generator e cotta da tools/cuoci_strada.tscn, appoggiata sul
	# tracciato e sul terreno gia' sagomato. Se manca (o mentre la si cuoce) resta il nastro d'asfalto di prima.
	var cotta := "res://assets/strade/%s.scn" % _id_circuito()
	if not OS.has_environment("NO_CUCINA_STRADA") and ResourceLoader.exists(cotta):
		var strada := (load(cotta) as PackedScene).instantiate()
		# La collisione NON e' quella dei pezzi del Road Generator: fra un pezzo e l'altro ha fessure, e nelle curve
		# strette i pezzi si sovrappongono a quote diverse (gradini fino a 18 cm, colpi "invisibili"). Si usa il nastro
		# liscio del tracciato, lo stesso su cui e' sagomato il terreno; il Road Generator resta solo da vedere.
		var vecchia := strada.get_node_or_null("Collisione")
		if vecchia: strada.remove_child(vecchia); vecchia.free()
		_metti_usura(strada)
		add_child(strada)
		var corpo := StaticBody3D.new(); corpo.name = "CollisioneStrada"; add_child(corpo)
		# 6/12/2026 (Stefano: "piccoli dossi, ma cose veramente microscopiche che non devono far sobbalzare l'auto"):
		# il piano su cui corrono le ruote ondeggia di 1-2,5 cm (di piu' dove l'asfalto e' rovinato), su onde di 4-15 m.
		var dossi := 0.008 + 0.017 * usura
		var nastri := [_ribbon([-rail_offset, rail_offset], 0.0, 8.0, dossi)]
		var bordi := [-rail_offset, rail_offset]
		if carreggiata_b != 0.0:
			nastri.append(_ribbon([carreggiata_b - rail_offset, carreggiata_b + rail_offset], 0.0, 8.0, dossi))
			bordi = [minf(-rail_offset, carreggiata_b - rail_offset), maxf(rail_offset, carreggiata_b + rail_offset)]
		for m in nastri:
			var col := CollisionShape3D.new(); col.shape = (m as ArrayMesh).create_trimesh_shape(); corpo.add_child(col)
		for off: float in bordi:
			var sk := MeshInstance3D.new(); sk.mesh = _skirt(off)
			sk.material_override = CarModel.mat(Color(0.45, 0.43, 0.4), Color.BLACK, 0.0, 0.0, 0.9); add_child(sk)
		return
	# Ribbons across the road, from the left guardrail to the right one: (lateral offset, u).
	var asphalt := _ribbon([-road_half, road_half], 0.0, 8.0)
	var asphalt_mat := _pbr("asphalt_02")
	asphalt_mat.albedo_color = road_tint
	asphalt.surface_set_material(0, asphalt_mat)
	var verge_l := _ribbon([-rail_offset, -road_half], 0.0, 4.0)
	var verge_r := _ribbon([road_half, rail_offset], 0.0, 4.0)
	var gravel := _pbr("clean_asphalt")
	gravel.albedo_color = verge_tint
	verge_l.surface_set_material(0, gravel)
	verge_r.surface_set_material(0, gravel)
	var body := StaticBody3D.new()
	add_child(body)
	for m in [asphalt, verge_l, verge_r]:
		var mi := MeshInstance3D.new()
		mi.mesh = m
		add_child(mi)
		var col := CollisionShape3D.new()
		col.shape = (m as ArrayMesh).create_trimesh_shape()
		body.add_child(col)
	# Skirts under the outer edges, so embankments never show a gap under the road.
	for side: float in [-1.0, 1.0]:
		var skirt := _skirt(side * rail_offset)
		var skirt_mat := gravel.duplicate() as BaseMaterial3D
		skirt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		skirt.surface_set_material(0, skirt_mat)
		var smi := MeshInstance3D.new()
		smi.mesh = skirt
		add_child(smi)
	_markings()


func _metti_usura(strada: Node) -> void:
	var u := usura
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--usura="): u = float(a.substr(8))
	if u <= 0.0: return
	var mat: ShaderMaterial = null
	for mi: MeshInstance3D in strada.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(s)
			if m is ShaderMaterial:
				if mat == null:
					mat = (m as ShaderMaterial).duplicate()
					mat.set_shader_parameter("usura_tex", preload("res://arte/texture_dipinte/asfalto_usura.png"))
					mat.set_shader_parameter("usura", u)
					mat.set_shader_parameter("tinta_crepe", tinta_crepe)
				mi.set_surface_override_material(s, mat)


## 6/12/2026 (percorsi): la strada aperta finisce con una barriera bianca e rossa ai due capi.
func _chiusure() -> void:
	var largo := 2.0 * rail_offset + 2.0
	var corpo := StaticBody3D.new(); add_child(corpo)
	var mats := [CarModel.mat(Color(0.95, 0.95, 0.95), Color.BLACK, 0.0, 0.0, 0.6), CarModel.mat(Color(0.85, 0.05, 0.05), Color.BLACK, 0.0, 0.0, 0.6)]
	var lati := [[2, carreggiata_b * 0.5]]
	lati.append([pts.size() - 3, carreggiata_b * 0.5])
	for e in lati:
		var k: int = e[0]
		var t := Vector3(tangents[k].x, 0, tangents[k].z).normalized()
		var centro: Vector3 = pts[k] + _right(k) * float(e[1])
		var w := largo + absf(carreggiata_b)
		var base := Transform3D(Basis.looking_at(t, Vector3.UP), centro)
		var col := CollisionShape3D.new(); var box := BoxShape3D.new(); box.size = Vector3(w, 2.0, 1.2)
		col.shape = box; col.transform = base.translated_local(Vector3(0, 1.0, 0)); corpo.add_child(col)
		# fasce bianche e rosse da 2 m
		var pezzi := int(w / 2.0)
		for q in pezzi:
			var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(w / pezzi, 1.1, 1.0)
			mi.mesh = bm; mi.material_override = mats[q % 2]
			mi.transform = base.translated_local(Vector3(-w / 2.0 + (q + 0.5) * w / pezzi, 0.55, 0))
			add_child(mi)


## Strip along the whole loop between two lateral offsets. Texture repeats every `tile` metres.
## Onda dei dossi microscopici (-1..1) al campione k, lato 0 = sinistra, 1 = destra (un po' diversi: leggero rollio).
func _dosso(k: int, lato: float) -> float:
	var x := float(k)
	return sin(x * 0.85 + lato * 1.7) * 0.5 + sin(x * 0.31 + 2.1 * lato + 0.4) * 0.35 + sin(x * 1.63 + lato) * 0.15


func _ribbon(across: Array, dy: float, tile: float, dossi := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var a: float = across[0]
	var b: float = across[1]
	var segs := n - 1 if aperta else n
	for k in segs + 1:
		var i := k % n
		var r := _right(i)
		var v := k * SAMPLE_STEP / tile
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(a / tile, v))
		st.add_vertex(pts[i] + r * a + Vector3(0, dy + _dosso(k, 0.0) * dossi, 0))
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(b / tile, v))
		st.add_vertex(pts[i] + r * b + Vector3(0, dy + _dosso(k, 1.0) * dossi, 0))
	for k in segs:
		var i0 := k * 2
		# Left edge, right edge; clockwise seen from above.
		st.add_index(i0)
		st.add_index(i0 + 2)
		st.add_index(i0 + 1)
		st.add_index(i0 + 1)
		st.add_index(i0 + 2)
		st.add_index(i0 + 3)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _skirt(off: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var segs := n - 1 if aperta else n
	for k in segs + 1:
		var i := k % n
		var p := pts[i] + _right(i) * off
		st.set_uv(Vector2(k * SAMPLE_STEP / 4.0, 0))
		st.add_vertex(p + Vector3(0, -0.03, 0))
		st.set_uv(Vector2(k * SAMPLE_STEP / 4.0, 0.5))
		st.add_vertex(p + Vector3(0, -2.0, 0))
	for k in segs:
		var i0 := k * 2
		# Drawn with culling off, so one winding shows from both sides.
		for tri in [[i0, i0 + 2, i0 + 1], [i0 + 1, i0 + 2, i0 + 3]]:
			for v in tri:
				st.add_index(v)
	st.generate_normals()
	return st.commit()


func _markings() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var lift := Vector3(0, 0.015, 0)
	for k in (n - 1 if aperta else n):
		var k2 := (k + 1) % n
		var lines: Array[float] = [-road_half + 0.35, road_half - 0.35]
		if k % 5 < 2:
			lines.append(0.0)  # dashed centre line: 4 m painted, 6 m gap
		for off in lines:
			var w := 0.08
			var a0 := pts[k] + _right(k) * (off - w) + lift
			var a1 := pts[k] + _right(k) * (off + w) + lift
			var b0 := pts[k2] + _right(k2) * (off - w) + lift
			var b1 := pts[k2] + _right(k2) * (off + w) + lift
			for v in [a0, b0, a1, a1, b0, b1]:
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = CarModel.mat(Color(0.92, 0.92, 0.88), Color.BLACK, 0.0, 0.0, 0.5)
	add_child(mi)


# ---------- Guardrails ----------

## Not used since 2026-11-04: Stefano asked to take the guardrails off every circuit (they got in
## the way). Put ["Guardrail", _build_rails] back in a level's build_steps() to bring them back.
## Levels can leave openings in the guardrail (night city: where a side street joins).
func _rail_skip(_k: int, _side: float) -> bool:
	return false


func _build_rails() -> void:
	# Straight 4 m sections on both sides; each one can be torn off by a hard hit (GuardRails).
	var steel := CarModel.mat(Color(0.72, 0.74, 0.76), Color.BLACK, 0.0, 0.85, 0.35)
	var n := pts.size()
	var sections := []
	for side: float in [-1.0, 1.0]:
		for k in range(0, n, 2):
			if _rail_skip(k, side):
				continue
			var k2 := _k(k + 2)
			if k2 == k: continue
			sections.append([pts[k] + _right(k) * side * rail_offset, pts[k2] + _right(k2) * side * rail_offset])
			if carreggiata_b != 0.0:   # la seconda carreggiata: i due guardrail in mezzo sono doppi, uno per parte
				var o := carreggiata_b + side * rail_offset
				sections.append([pts[k] + _right(k) * o, pts[k2] + _right(k2) * o])
	var rails := GuardRails.new()
	add_child(rails)
	rails.build(sections, steel)


# ---------- Trees and rocks ----------

func _pine_mesh() -> ArrayMesh:
	var bark := CarModel.mat(Color(0.28, 0.2, 0.14), Color.BLACK, 0.0, 0.0, 0.95)
	var needles := CarModel.mat(Color(0.11, 0.25, 0.12), Color.BLACK, 0.0, 0.0, 0.9)
	needles.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh := ArrayMesh.new()
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18
	trunk.bottom_radius = 0.3
	trunk.height = 3.0
	trunk.radial_segments = 6
	trunk.rings = 1
	var arr := trunk.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i].y += 1.5
	arr[Mesh.ARRAY_VERTEX] = v
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(0, bark)
	# Three stacked cones of needles.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var layers := [[2.0, 2.6, 4.2], [4.2, 2.0, 3.6], [6.0, 1.4, 3.2]]  # base height, radius, cone height
	for l in layers:
		var base: float = l[0]
		var rad: float = l[1]
		var h: float = l[2]
		var segs := 7
		for s in segs:
			var a0 := TAU * s / segs
			var a1 := TAU * (s + 1) / segs
			var p0 := Vector3(cos(a0) * rad, base, sin(a0) * rad)
			var p1 := Vector3(cos(a1) * rad, base, sin(a1) * rad)
			var top := Vector3(0, base + h, 0)
			st.add_vertex(p0)
			st.add_vertex(top)
			st.add_vertex(p1)
			st.add_vertex(p1)
			st.add_vertex(Vector3(0, base, 0))
			st.add_vertex(p0)
	st.generate_normals()
	st.commit(mesh)
	mesh.surface_set_material(1, needles)
	return mesh


## Tree meshes with the model's own transform baked in: {name: [mesh, transform]}. Empty if the
## models are missing; the procedural pine is used then.
func _tree_models() -> Dictionary:
	var out := {}
	var leaves_mats := {}
	for tname in TREES:
		var path: String = TREE_DIR + tname + ".fbx"
		if not ResourceLoader.exists(path):
			continue
		var scene := (load(path) as PackedScene).instantiate() as Node3D
		var mi := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var xf := mi.transform
		var n := mi.get_parent() as Node3D
		while n != scene:
			xf = n.transform * xf
			n = n.get_parent() as Node3D
		var mesh := mi.mesh.duplicate() as ArrayMesh
		var birch: bool = tname.begins_with("Birch")
		var bark := StandardMaterial3D.new()
		bark.albedo_texture = load(TREE_DIR + ("Birch_Bark.png" if birch else "Tree_Bark.jpg"))
		bark.roughness = 0.95
		var leaf_tex: String = "Birch_Leaves_Green.png" if birch else "Pine_Leaves.png"
		if not leaves_mats.has(leaf_tex):
			var leaves := StandardMaterial3D.new()
			leaves.albedo_texture = load(TREE_DIR + leaf_tex)
			# Darker, less saturated than the cartoon texture, closer to real conifers.
			leaves.albedo_color = Color(0.5, 0.66, 0.5) if not birch else Color(0.6, 0.75, 0.55)
			leaves.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			leaves.alpha_scissor_threshold = 0.5
			leaves.cull_mode = BaseMaterial3D.CULL_DISABLED
			leaves.roughness = 0.9
			leaves_mats[leaf_tex] = leaves
		mesh.surface_set_material(0, bark)
		if mesh.get_surface_count() > 1:
			mesh.surface_set_material(1, leaves_mats[leaf_tex])
		out[tname] = [mesh, xf]
		scene.free()
	return out


func _build_trees() -> void:
	var real := Scenery.exists(scenery_trees[0])
	var models := {} if real else _tree_models()
	var names: Array = []
	for tname in models:
		for k in TREES[tname]:
			names.append(tname)
	if names.is_empty() and not real:
		models = {"pine": [_pine_mesh(), Transform3D.IDENTITY]}
		names = ["pine"]
	# Realistic trees come in two meshes (trunk and leaves): bigger groups keep draw calls down.
	var chunk_size := CHUNK * cella * (2.0 if real else 1.0)
	var per_chunk := {}  # Vector3i(chunk x, chunk z, model) -> transforms
	var trunks: Array[Vector3] = []
	var size := (_gw - 1) * cella
	for i in int(tree_tries * Perf.density()):
		var x := _min.x + _rng.randf() * size
		var z := _min.y + _rng.randf() * size
		var d := _road_dist_at(x, z)
		if d < rail_offset + 6.0 or d > 320.0:
			continue
		var h := ground_height(x, z)
		var slope := absf(ground_height(x + 2.0, z) - h) + absf(ground_height(x, z + 2.0) - h)
		if slope > 1.3 or h > snow_line - 25.0 or not _plant_ok(x, z, h):
			continue  # too steep: rock
		# Woods in patches.
		if _noise.get_noise_2d(x * 3.0 + 500.0, z * 3.0) < -0.05:
			continue
		var model_i: int
		var s: float
		if real:
			model_i = _rng.randi() % scenery_trees.size() if d < 55.0 else 0
			s = _rng.randf_range(12.0, 22.0)  # Scenery models are 1 m tall
		else:
			model_i = names.find(names[_rng.randi() % names.size()])
			# The models are about 7 m tall; mountain conifers are 12 to 20 m.
			s = _rng.randf_range(1.7, 2.7)
		var key := Vector3i(floori((x - _min.x) / chunk_size), floori((z - _min.y) / chunk_size), model_i)
		if not per_chunk.has(key):
			per_chunk[key] = []
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s * _rng.randf_range(0.9, 1.2), s))
		per_chunk[key].append(Transform3D(basis, Vector3(x, h - 0.2, z)))
		if d < 40.0:
			trunks.append(Vector3(x, h, z))
	for key in per_chunk:
		var list: Array = per_chunk[key]
		if real:
			# The detailed trees only show up close; far slopes keep the light one.
			Scenery.scatter(self, scenery_trees[key.z], 1.0, list, 700.0 if key.z == 0 else 260.0)
			continue
		var model: Array = models[names[key.z]]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = model[0]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i] * (model[1] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.visibility_range_end = 700.0
		add_child(mmi)
	# Trunks block cars that leave the road.
	var body := StaticBody3D.new()
	add_child(body)
	for t in trunks:
		var shape := CylinderShape3D.new()
		shape.radius = 0.5
		shape.height = 3.0
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position = t + Vector3(0, 1.5, 0)
		body.add_child(col)


## Tint and amount of the tall grass clumps (5/12: New Delhi wants them dry and fewer).
var grass_color := Color(0.95, 1.15, 0.75)
var grass_amount := 1.0

## Whether trees and grass may grow at (x, z), ground height h.
func _plant_ok(_x: float, _z: float, _h: float) -> bool:
	return true


## Two crossed quads with a grass texture, rooted at y = 0.
func _grass_mesh(tex_name: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in [0.0, PI / 2.0]:
		var r := Vector3(cos(a), 0, sin(a)) * 0.8
		var hgt := Vector3(0, 1.1, 0)
		var quad := [[-r, Vector2(0, 1)], [r, Vector2(1, 1)], [r + hgt, Vector2(1, 0)], [-r + hgt, Vector2(0, 0)]]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP)
			st.set_uv(quad[idx][1])
			st.add_vertex(quad[idx][0])
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/props/grass/%s.png" % tex_name)
	m.albedo_color = grass_color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	st.set_material(m)
	return st.commit()


## Tall grass clumps in the fields near the road, where the camera sees them up close.
func _build_grass() -> void:
	var meshes: Array[ArrayMesh] = []
	for g in GRASS:
		if ResourceLoader.exists("res://assets/props/grass/%s.png" % g):
			meshes.append(_grass_mesh(g))
	if meshes.is_empty():
		return
	var chunk_size := CHUNK * cella
	var per_chunk := {}
	for i in int(pts.size() * 6 * Perf.density() * grass_amount):
		var p := pts[_rng.randi() % pts.size()]
		var x := p.x + _rng.randf_range(-70.0, 70.0)
		var z := p.z + _rng.randf_range(-70.0, 70.0)
		var d := _road_dist_at(x, z)
		if d < rail_offset + 0.8 or d > 70.0:
			continue
		var h := ground_height(x, z)
		var slope := absf(ground_height(x + 2.0, z) - h) + absf(ground_height(x, z + 2.0) - h)
		if slope > 0.9 or not _plant_ok(x, z, h):
			continue
		var m := _rng.randi() % meshes.size()
		var key := Vector3i(floori((x - _min.x) / chunk_size), floori((z - _min.y) / chunk_size), m)
		if not per_chunk.has(key):
			per_chunk[key] = []
		var s := _rng.randf_range(0.7, 1.4)
		per_chunk[key].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, h - 0.05, z)))
	for key in per_chunk:
		var list: Array = per_chunk[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[key.z]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 160.0
		add_child(mmi)


## Chevron signs on the outer verge of the tight bends. They are loose bodies resting in place:
## a car knocks them flying.
func _build_signs() -> void:
	var n := pts.size()
	var tex := _chevron_texture()
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_texture = tex
	panel_mat.roughness = 0.6
	var post_mat := CarModel.mat(Color(0.75, 0.75, 0.75), Color.BLACK, 0.0, 0.6, 0.4)
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.08, 1.5, 0.08)
	post_mesh.material = post_mat
	var panel_mesh := BoxMesh.new()
	panel_mesh.size = Vector3(0.8, 0.6, 0.04)
	panel_mesh.material = panel_mat
	var k := 0
	while k < n:
		if limits[k] > 20.0:
			k += 1
			continue
		# Outer side: away from the middle of the chord across the bend.
		var mid := (pts[_k(k - 12)] + pts[_k(k + 12)]) / 2.0
		var out_side := -signf((mid - pts[k]).dot(_right(k)))
		var base := pts[k] + _right(k) * out_side * (road_half + 1.4)
		var sign := RigidBody3D.new()
		sign.mass = 25.0
		sign.can_sleep = true
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.8, 2.1, 0.12)
		col.shape = shape
		col.position.y = 1.05
		sign.add_child(col)
		var post := MeshInstance3D.new()
		post.mesh = post_mesh
		post.position.y = 0.75
		sign.add_child(post)
		var panel := MeshInstance3D.new()
		panel.mesh = panel_mesh
		panel.position.y = 1.75
		# The arrow points into the bend; mirror the panel on the other side.
		panel.scale.x = out_side
		sign.add_child(panel)
		add_child(sign)
		sign.global_transform = Transform3D(Basis.looking_at(-tangents[k], Vector3.UP), base + Vector3(0, 0.02, 0))
		sign.sleeping = true
		k += 9


func _chevron_texture() -> ImageTexture:
	var w := 96
	var h := 72
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var u := float(x) / w
			var v := absf(float(y) / h - 0.5)
			# Two white chevrons pointing right on red.
			var c := Color(0.85, 0.08, 0.06)
			for off in [0.18, 0.5]:
				var d: float = u - off - (0.5 - v) * 0.45
				if d > 0.0 and d < 0.13:
					c = Color(0.97, 0.97, 0.95)
			if x < 3 or y < 3 or x >= w - 3 or y >= h - 3:
				c = Color(0.97, 0.97, 0.95)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _build_rocks() -> void:
	_build_signs()
	# 8/12 (Stefano: "rocce e sassi piatti... li sostituiamo in tutti i circuiti"): i massi caduti nelle trincee
	# sono le rocce nostre in 3D (scripts/rocce.gd) al posto dei modelli scaricati.
	var rocce := {}
	var placed := 0
	var tries := 0
	while placed < 45 and tries < 2000:
		tries += 1
		var k := _rng.randi_range(0, pts.size() - 1)
		var side := 1.0 if _rng.randf() < 0.5 else -1.0
		var off := rail_offset + _rng.randf_range(3.0, 14.0)
		var p := pts[k] + _right(k) * side * off
		var h := ground_height(p.x, p.z)
		# Boulders sit where the ground rises above the road (cuttings), so they look like they fell.
		if h < pts[k].y + 1.0:
			continue
		var s := _rng.randf_range(1.0, 2.2)
		if off - s * 1.4 < rail_offset + 1.0:
			continue
		Rocce.aggiungi(rocce, Rocce.scegli(_rng, false), Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, h - 0.15 * s, p.z)))
		placed += 1
	Rocce.semina(self, rocce, tinta_rocce, 230.0)


# ---------- Ramps ----------

func _build_ramps() -> void:
	# Two jumps on the middle of long, gentle stretches, far from the start and from each other,
	# with at least 120 m of easy road after the lip for the landing.
	var mat: Material = load("res://assets/materials/wall_metal_sheet.tres") if ResourceLoader.exists("res://assets/materials/wall_metal_sheet.tres") else null
	var n := pts.size()
	var chosen: Array[int] = []
	var candidates: Array = []
	for k in range(0, n, 5):
		var worst := INF
		var max_drop := 0.0
		for j in range(-40, 95):
			var i := _k(k + j)
			worst = minf(worst, limits[i])
		for j in range(0, 75):
			var i := _k(k + j)
			max_drop = maxf(max_drop, absf(tangents[i].y))
		var from_start := mini(absi(k - start_i), n - absi(k - start_i))
		if worst > 34.0 and max_drop < 0.09 and from_start > 150:
			candidates.append([worst, k])
	candidates.sort_custom(func(a, b): return a[0] > b[0])
	for c in candidates:
		var k: int = c[1]
		var ok := true
		for o in chosen:
			if mini(absi(k - o), n - absi(k - o)) < n / 4:
				ok = false
		if ok:
			chosen.append(k)
		if chosen.size() >= 2:
			break
	for k in chosen:
		var ramp := Ramp.create(14.0, 4.0, 15.0, mat, true)
		ramp.transform = Transform3D(Basis.looking_at(tangents[k], Vector3.UP), pts[k] - Vector3(0, 0.05, 0))
		add_child(ramp)


# ---------- Racing line ----------

## The best line round the loop: a band pulled tight inside the road (as straight as the road
## allows), so it swings wide before a bend, touches the inside and runs wide again. Drawn on the
## asphalt as dashes coloured by what to do: green accelerate, yellow lift, red brake.
func _build_racing_line() -> void:
	var n := pts.size()
	var room := road_half - 1.6
	line_off.resize(n)
	line_off.fill(0.0)
	var flat := PackedVector2Array()
	var rights := PackedVector2Array()
	flat.resize(n)
	rights.resize(n)
	for k in n:
		flat[k] = Vector2(pts[k].x, pts[k].z)
		var r := _right(k)
		rights[k] = Vector2(r.x, r.z)
	# Coarse passes with far neighbours shape the whole bend, fine passes smooth it.
	for pass_i in 220:
		var reach := 6 if pass_i < 150 else 2
		for k in n:
			var ka := _k(k - reach)
			var kb := _k(k + reach)
			var pa := flat[ka] + rights[ka] * line_off[ka]
			var pb := flat[kb] + rights[kb] * line_off[kb]
			var pk := flat[k] + rights[k] * line_off[k]
			line_off[k] = clampf(line_off[k] + ((pa + pb) * 0.5 - pk).dot(rights[k]) * 0.8, -room, room)
	# Speed along the line: corner limits from its own curvature, then braking (backwards) and
	# accelerating (forwards) between them, twice round so the loop closes.
	line_speed.resize(n)
	for k in n:
		var a := flat[_k(k - 6)] + rights[_k(k - 6)] * line_off[_k(k - 6)]
		var m := flat[k] + rights[k] * line_off[k]
		var b := flat[_k(k + 6)] + rights[_k(k + 6)] * line_off[_k(k + 6)]
		var ang := absf((m - a).angle_to(b - m))
		var radius := m.distance_to(a) / maxf(2.0 * sin(ang / 2.0), 0.0001)
		line_speed[k] = minf(sqrt(GRIP * 1.3 * 9.8 * radius), 64.0)
	for _round in 2:
		for j in n:
			var k := n - 1 - j
			line_speed[k] = minf(line_speed[k], sqrt(line_speed[_k(k + 1)] ** 2 + 2.0 * DECEL * SAMPLE_STEP))
		for k in n:
			line_speed[k] = minf(line_speed[k], sqrt(line_speed[_k(k - 1)] ** 2 + 2.0 * 4.0 * SAMPLE_STEP))
	# Dashes: 4 m painted every 8 m, 0.6 m wide.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lift := Vector3(0, 0.03, 0)
	for k in range(0, n, 4):
		var k2 := _k(k + 2)
		var drop := line_speed[k] - line_speed[_k(k + 4)]
		var col := Color(0.2, 1.0, 0.35)
		if drop > 0.6:
			col = Color(1.0, 0.15, 0.1)
		elif drop > 0.05 or line_speed[k] < 30.0:
			col = Color(1.0, 0.8, 0.1)
		col.a = 0.5  # half see-through (v0.18, Stefano)
		var a0 := _line_point(k) - _right(k) * 0.3 + lift
		var a1 := _line_point(k) + _right(k) * 0.3 + lift
		var b0 := _line_point(k2) - _right(k2) * 0.3 + lift
		var b1 := _line_point(k2) + _right(k2) * 0.3 + lift
		for v in [a0, b0, a1, a1, b0, b1]:
			st.set_color(col)
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	add_child(mi)
	guide = mi


# ---------- Track interface ----------

func setup_environment(parent: Node) -> void:
	var env := Environment.new()
	# The sky material itself comes from ComicStyle.setup_environment (painted pop-art sky): no
	# photo sky to load here (the 2k HDR panorama took memory and time on the phone for nothing).
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.glow_hdr_threshold = 1.4
	env.fog_enabled = true
	env.fog_light_color = Color(0.55, 0.66, 0.82)
	env.fog_density = 0.0006
	env.fog_aerial_perspective = 0.3
	env.fog_sky_affect = 0.1
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.1
	env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 70.0   # 4/12 (FPS): era 140
	parent.add_child(sun)


func route_point(pos: Vector3, target: Vector3) -> Vector3:
	if pos.distance_to(target) < 40.0:
		return target
	var n := pts.size()
	var i := nearest(pos)
	var j := nearest(target)
	var fwd := posmod(j - i, n)
	var dir := 1 if fwd <= n - fwd else -1
	var steps := fwd if dir == 1 else n - fwd
	if aperta:
		dir = 1 if j >= i else -1
		steps = absi(j - i)
	if steps <= 12:
		return target
	return pts[_k(i + dir * 12)]


func advised_speed(pos: Vector3, fwd: Vector3) -> float:
	var n := pts.size()
	var i := nearest(pos)
	var dir := 1 if fwd.dot(tangents[i]) >= 0.0 else -1
	var best := INF
	for j in range(1, 80):
		var lim := limits[_k(i + dir * j)]
		best = minf(best, sqrt(lim * lim + 2.0 * DECEL * j * SAMPLE_STEP))
	return best


func race_path() -> Array[Vector3]:
	# Along the racing line once it is built: the AI racers then cut the corners like a driver.
	# Points every 20 m, closer together in the tight bends (hairpins, elbows), where cutting
	# straight from one point to the next would hit the inside guardrail.
	var out: Array[Vector3] = []
	var n := pts.size()
	var k := 0
	if aperta:
		# A route: from the start line to the finish line, once.
		while start_i + k < finish_i:
			out.append(_line_point(start_i + k))
			var tight_r := INF
			for j in range(0, PATH_STRIDE + 4):
				tight_r = minf(tight_r, limits[_k(start_i + k + j)])
			k += 3 if tight_r < 22.0 else (5 if tight_r < 30.0 else PATH_STRIDE)
		out.append(pts[finish_i])
		return out
	while k < n:
		out.append(_line_point((start_i + k) % n))
		var tight := INF
		for j in range(0, PATH_STRIDE + 4):
			tight = minf(tight, limits[(start_i + k + j) % n])
		k += 3 if tight < 22.0 else (5 if tight < 30.0 else PATH_STRIDE)
	out.append(pts[start_i])  # one full lap: the finish is the start line
	return out


func drive_time(a: Vector3, b: Vector3) -> float:
	if line_speed.size() != pts.size():
		return -1.0
	var n := pts.size()
	var i := nearest(a)
	var steps := posmod(nearest(b) - i, n)
	if steps == 0:
		steps = n
	var t := 0.0
	for j in steps:
		t += SAMPLE_STEP / maxf(line_speed[_k(i + j)], 5.0)
	return t


func _line_point(k: int) -> Vector3:
	return pts[k] + _right(k) * (line_off[k] if line_off.size() == pts.size() else 0.0)


func off_track_distance(pos: Vector3) -> float:
	var k := nearest(pos)
	var d := Vector2(pos.x - pts[k].x, pos.z - pts[k].z).length() - rail_offset
	if pos.y < pts[k].y - 12.0:
		d = maxf(d, 60.0)  # fell down a slope
	return d


func recovery_point(pos: Vector3) -> Array:
	var k := nearest(pos)
	# Back on the near lane, facing the way the race goes.
	var side := signf((pos - pts[k]).dot(_right(k)))
	return [pts[k] + _right(k) * side * lane * 0.6 + Vector3(0, 0.6, 0), tangents[k]]


func racing_line() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for k in pts.size():
		out.append(_line_point(k))
	return out


func race_checkpoints() -> Array[Vector3]:
	var path := race_path()
	var out: Array[Vector3] = []
	for c in checkpoints:
		out.append(path[c * (path.size() - 1) / checkpoints])
	out.append(path[path.size() - 1])
	return out


func start_grid(count: int) -> Array:
	# 10/12/2026 (Stefano: "il primo in griglia sta sulla linea di partenza/arrivo, gli altri dietro"): prima le auto
	# partivano davanti alla linea. Ora il muso del primo e' sulla linea e gli altri sono dietro, sfalsati a destra
	# e a sinistra, uno ogni 6 m (12 m tra le file).
	var out := []
	var k := start_i
	var dietro := 0.0
	for c in count:
		var voglio := 2.2 + 6.0 * c
		while dietro < voglio and _k(k - 1) != k:
			dietro += pts[k].distance_to(pts[_k(k - 1)])
			k = _k(k - 1)
		var side := -2.8 if c % 2 == 0 else 2.8
		out.append([pts[k] + _right(k) * side, tangents[k]])
	return out


func escape_start() -> Array:
	var k := _k(start_i + 30)
	return [pts[k] + _right(k) * lane, tangents[k]]


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 420, 170, cos(t) * 420), c + Vector3(0, 20, 0)]


func autopilot_goal(pos: Vector3, _goal: Vector3) -> Vector3:
	# Keep driving round the loop: a quarter of a lap ahead is always reached the same way.
	if aperta:
		return pts[_k(nearest(pos) + 200)]
	return pts[posmod(nearest(pos) + pts.size() / 4, pts.size())]


func traffic_lane(rng: RandomNumberGenerator) -> Dictionary:
	if _lane_curve == null:
		_lane_curve = Curve3D.new()
		_lane_curve.bake_interval = 1.0
		for k in range(0, pts.size(), 4):
			_lane_curve.add_point(pts[k])
		if not aperta: _lane_curve.add_point(pts[0])
	if carreggiata_b != 0.0:
		# autostrada: ogni carreggiata a senso unico, 2 corsie per senso (a 1,5 e 4,5 m dal centro della carreggiata)
		var corsia := 1.5 if rng.randf() < 0.5 else 4.5
		if rng.randf() < 0.5:
			return {"curve": _lane_curve, "offset": corsia, "dir": 1.0, "loop": not aperta, "cruise": Vector2(20.0, 28.0)}
		if _lane_curve_b == null:
			_lane_curve_b = Curve3D.new()
			_lane_curve_b.bake_interval = 1.0
			for k in range(0, pts.size(), 4):
				_lane_curve_b.add_point(pts[k] + _right(k) * carreggiata_b)
			if not aperta: _lane_curve_b.add_point(pts[0] + _right(0) * carreggiata_b)
		return {"curve": _lane_curve_b, "offset": corsia, "dir": -1.0, "loop": not aperta, "cruise": Vector2(20.0, 28.0)}
	return {"curve": _lane_curve, "offset": lane, "dir": 1.0 if rng.randf() < 0.5 else -1.0, "loop": not aperta}

## nome del circuito come in Main.make_level (coast, mountain, desert, night)
func _id_circuito() -> String:
	var f: String = (get_script() as Script).resource_path.get_file().get_basename()
	return {"night_city": "night"}.get(f, f)


## 4/12 (circuiti nuovi): un paese delle NOSTRE case (libreria modulare, EdificiNostri) lungo la strada, fra le frazioni
## del giro da0 e a0 (dalla partenza), su tutti e due i lati (lati), in `file` file una dietro l'altra. Fra una casa e
## l'altra uno spazio fra varco.x e varco.y metri; la prima fila sta a `stacco` metri dal guardrail. Sul pendio le case
## hanno lo zoccolo. Torna quante case ha messo.
## 6/12 sera (Stefano, Riviera e Isola di Man: "un marciapiede glielo metterei piuttosto dei guardrail"): marciapiede
## lungo la strada dove `dove.call(k, lato)` dice di si': largo `largo` m, cordolo alto `cordolo` m, lastricato con la
## texture `tex` (ripetuta ogni `metri` m) tinta `colore`. Ci si sale con l'auto (collisione). Con `parapetto` > 0 il
## bordo esterno ha un muretto pieno alto cosi' (m) sui lati per cui `dove_muro.call(k, lato)` e' vero: tiene le auto.
func _marciapiedi(dove: Callable, largo := 2.0, cordolo := 0.14, colore := Color(0.5, 0.5, 0.48), tex := "", metri := 2.5, parapetto := 0.0, dove_muro := Callable()) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var a := rail_offset - 0.15
	var b := a + largo
	var su := Vector3(0, cordolo, 0)
	var muro := SurfaceTool.new()
	muro.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		for k in n:
			var k2 := _k(k + 1)
			if k2 == k or not dove.call(k, side) or not dove.call(k2, side):
				continue
			var r1 := _right(k) * side
			var r2 := _right(k2) * side
			var p1a := pts[k] + r1 * a; var p1b := pts[k] + r1 * b
			var p2a := pts[k2] + r2 * a; var p2b := pts[k2] + r2 * b
			_quad_uv(st, p1a + su, p2a + su, p2b + su, p1b + su, side, metri)
			_quad_uv(st, p1a - Vector3(0, 0.3, 0), p2a - Vector3(0, 0.3, 0), p2a + su, p1a + su, side, metri)
			if parapetto > 0.0 and dove_muro.is_valid() and dove_muro.call(k, side):
				var alto := Vector3(0, cordolo + parapetto, 0)
				var giu := Vector3(0, 1.5, 0)
				var p1c := pts[k] + r1 * (b + 0.4); var p2c := pts[k2] + r2 * (b + 0.4)
				_quad_uv(muro, p1b + su, p2b + su, p2b + alto, p1b + alto, side, metri)      # faccia verso la strada
				_quad_uv(muro, p1b + alto, p2b + alto, p2c + alto, p1c + alto, side, metri)  # sopra
				_quad_uv(muro, p1c + alto, p2c + alto, p2c - giu, p1c - giu, side, metri)    # faccia esterna
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colore
	if tex != "":
		mat.albedo_texture = load("res://arte/texture_dipinte/" + tex)
	mat.roughness = 0.9
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if mi.mesh.get_surface_count() == 0:
		return
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "Marciapiedi"
	add_child(mi)
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = mi.mesh.create_trimesh_shape()
	body.add_child(col)
	add_child(body)
	muro.generate_normals()
	var mm := muro.commit()
	if mm.get_surface_count() > 0:
		var mat2 := mat.duplicate() as StandardMaterial3D
		mat2.albedo_color = Color(colore.r * 0.62, colore.g * 0.6, colore.b * 0.58)   # il muretto piu' scuro del lastricato
		var mi2 := MeshInstance3D.new()
		mi2.mesh = mm
		mi2.material_override = mat2
		mi2.name = "Parapetto"
		add_child(mi2)
		var col2 := CollisionShape3D.new()
		col2.shape = mm.create_trimesh_shape()
		body.add_child(col2)


## Una viuzza: striscia d'asfalto larga 6 m che attraversa il circuito al punto k, `lungo` m per parte, appoggiata al
## terreno. Tutte le viuzze di un livello vanno nello stesso SurfaceTool `st` (poi _viuzze_fine).
func _viuzza(st: SurfaceTool, k: int, lungo := 45.0) -> void:
	var r := _right(k)
	var av := tangents[k] * 3.0
	var passi := int(lungo / 5.0)
	var prima := Vector3.ZERO
	for i in range(-passi, passi + 1):
		var c := pts[k] + r * (i * 5.0)
		c.y = (pts[k].y if absi(i) <= 1 else ground_height(c.x, c.z)) + 0.05
		if i > -passi:
			for v in [prima - av, prima + av, c + av, prima - av, c + av, c - av]:
				st.set_normal(Vector3.UP); st.add_vertex(v)
		prima = c


func _viuzze_fine(st: SurfaceTool) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.2, 0.22)
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if mi.mesh.get_surface_count() == 0:
		return
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "Viuzze"
	add_child(mi)


## Contorno nero marcato per un monumento grande (lo stile B2 lo da' solo agli oggetti piccoli): guscio rovesciato
## (arte/shader/contorno_monumento.gdshader) visibile fino a `dist` m, spesso al massimo `spesso` m.
func _contorno_forte(nodo: Node, spesso := 0.22, dist := 600.0) -> void:
	var c := ShaderMaterial.new()
	c.shader = load("res://arte/shader/contorno_monumento.gdshader")
	c.set_shader_parameter("spessore_max", spesso)
	c.set_shader_parameter("dist_fine", dist)
	for mi: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false) + ([nodo] if nodo is MeshInstance3D else []):
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s)
			if m:
				var m2 := m.duplicate() as Material
				m2.next_pass = c
				mi.set_surface_override_material(s, m2)


func _quad_uv(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, side: float, metri: float) -> void:
	var vert := absf((b - a).cross(d - a).normalized().y) < 0.5   # faccia verticale: v = quota
	var ord := [a, b, c, a, c, d] if side > 0.0 else [a, c, b, a, d, c]
	if vert:
		ord = [a, b, c, a, c, d, a, c, b, a, d, c]   # le facce verticali da tutti e due i lati (lo stile B2 taglia il retro)
	for v: Vector3 in ord:
		st.set_uv(Vector2(v.x + v.z, v.y) / metri if vert else Vector2(v.x, v.z) / metri)
		st.add_vertex(v)


## 9/12/2026: `posto_ok`, se c'e', dice se una casa (centro x,z e mezza diagonale) ci sta (Italian Lakes: non sulle stradine).
func _paese(da0: float, a0: float, tipi: Array, lati: Array, file: int, stacco: float, varco: Vector2, vista := 320.0, posto_ok := Callable()) -> int:
	var body := StaticBody3D.new()
	add_child(body)
	var zoccolo := CarModel.mat(Color(0.72, 0.68, 0.62), Color.BLACK, 0.0, 0.0, 0.9)
	var n := pts.size()
	var messe := 0
	for side: float in lati:
		var fondo := stacco
		for fila in file:
			var f := da0
			var piu_fondo := 0.0
			while f < a0:
				var k := _k(start_i + int(f * n))
				var mod := EdificiNostri.scegli(_rng, tipi)
				if mod.is_empty():
					return messe
				var w: float = mod.misure.x
				var dpt: float = mod.misure.z
				var hgt: float = mod.misure.y
				var off := rail_offset + fondo + dpt / 2.0
				var p := pts[k] + _right(k) * side * off
				var basis := Basis.looking_at(-_right(k) * side, Vector3.UP)  # facciata verso la strada
				var ok := _road_dist_at(p.x, p.z) > off - 3.0
				var lo := INF
				var hi := -INF
				for c in [Vector2(-w, -dpt), Vector2(w, -dpt), Vector2(-w, dpt), Vector2(w, dpt)]:
					var q := p + basis * Vector3(c.x / 2.0, 0, c.y / 2.0)
					if _road_dist_at(q.x, q.z) < rail_offset + 2.0: ok = false   # un'altra strada li' vicino
					var g := ground_height(q.x, q.z)
					lo = minf(lo, g); hi = maxf(hi, g)
				if ok and posto_ok.is_valid() and not posto_ok.call(p.x, p.z, Vector2(w, dpt).length() / 2.0): ok = false
				if ok and hi - lo < 4.0:
					var house := Node3D.new()
					add_child(house)
					house.transform = Transform3D(basis, Vector3(p.x, lo, p.z))
					var base := hi - lo
					if base > 0.15: CarModel.box(house, Vector3(w, base + 0.3, dpt), Vector3(0, (base + 0.3) / 2.0, 0), zoccolo)
					var casa: Node3D = mod.nodo; casa.position = Vector3(0, base, 0); house.add_child(casa)
					var shape := BoxShape3D.new()
					shape.size = Vector3(w, hgt + base, dpt)
					var col := CollisionShape3D.new()
					col.shape = shape
					col.transform = Transform3D(basis, Vector3(p.x, lo + (hgt + base) / 2.0, p.z))
					body.add_child(col)
					for g in house.find_children("*", "GeometryInstance3D", true, false):
						(g as GeometryInstance3D).visibility_range_end = vista if fila == 0 else vista * 0.55   # la fila dietro si vede solo da vicino (FPS)
					messe += 1
					piu_fondo = maxf(piu_fondo, dpt)
				else:
					(mod.nodo as Node).free()
				f += (w + _rng.randf_range(varco.x, varco.y)) / (n * SAMPLE_STEP)
			fondo += maxf(piu_fondo, 8.0) + _rng.randf_range(2.0, 5.0)
	return messe
