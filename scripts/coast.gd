class_name Coast
extends Mountain
## Daytime coastal road: the same kind of closed loop as the mountain pass, but stretched along
## the sea. The southern half runs a few metres above the beach with palms on the sea side, the
## northern half climbs into green hills with white houses. A lighthouse stands on a headland.
## The sea is a big transparent plane at y = 0 (SEA); the terrain under it is sand fading to blue.

const SEA := 0.0
const SHORE_GAP := 34.0  # from the most seaward stretch of road to the waterline, roughly
const BIN := 10.0  # shore line: one point every BIN metres along x

var _shore := PackedFloat32Array()  # z of the shore for each x bin (sea towards +z)
var _shore_x0 := 0.0
var _cape := Vector2.ZERO  # headland with the lighthouse
var palme := true  # 6/12: the Isle of Man has no palm trees

## 8/12 (Stefano, marked map of Puerto Rico). Everything in world metres (x, z), read from his marks:
## RED = the boundaries of the 4 villages where the houses are gathered; GREEN = two exaggerated hills to smooth;
## CLAY = the lighthouse islet (a less round shape) and two new islets.
const TIPI_CASE := ["casa_pescatori", "bungalow", "casa", "negozio", "ristorante_hotel"]
const PAESI_COSTA := [
	[Vector2(-136, -182), Vector2(-15, -151), Vector2(97, -126), Vector2(103, -70), Vector2(78, -46), Vector2(-40, -42), Vector2(-77, -58), Vector2(-121, -133)],
	[Vector2(371, -8), Vector2(408, -18), Vector2(445, 7), Vector2(445, 135), Vector2(414, 163), Vector2(371, 157), Vector2(366, 42)],
	[Vector2(-186, 197), Vector2(-164, 163), Vector2(-65, 135), Vector2(69, 135), Vector2(63, 191), Vector2(-77, 198)],
	[Vector2(-450, -52), Vector2(-431, -75), Vector2(-407, -52), Vector2(-388, 10), Vector2(-366, 85), Vector2(-372, 113), Vector2(-397, 104), Vector2(-425, 35)],
]
const COLLINE_COSTA := [[Vector2(-357, -83), Vector2(70, 70)], [Vector2(116, -67), Vector2(93, 47)]]   # centro, semiassi
## Lobed islets [offset from the centre, radius, height]: the first is the lighthouse one (centre = _cape).
const LOBI_FARO := [[Vector2(0, 0), 42.0, 9.0], [Vector2(40, -10), 30.0, 6.0], [Vector2(-34, 16), 25.0, 5.0], [Vector2(14, 36), 21.0, 4.0], [Vector2(-58, 34), 15.0, 3.0]]
const ISOLOTTI_COSTA := [
	[Vector2(-484, 195), 34.0, 7.5], [Vector2(-470, 236), 40.0, 9.0], [Vector2(-500, 264), 27.0, 5.0], [Vector2(-452, 270), 17.0, 3.5],
	[Vector2(188, 322), 27.0, 5.0], [Vector2(243, 316), 31.0, 8.0], [Vector2(296, 311), 27.0, 6.0], [Vector2(270, 330), 19.0, 4.0], [Vector2(330, 318), 14.0, 3.0],
]
var paesini := []    # [boundary, enlarged box, height, plane of the streets]
var colline := []
var lobi := []       # [centro, raggio, altezza]


func _init() -> void:
	super()
	rng_seed = 5151
	noise_seed = 21
	road_floor = SEA + 4.5
	tree_tries = 3500
	layout_id = "costa"
	snow_line = 100000.0


func build_steps() -> Array:
	return [
		["Track", _make_road_line],
		["Coast and hills", _build_terrain],
		["Sea", _build_sea],
		["Asphalt", _build_road],
		["Guardrail", _build_rails],  # 4/12 (Stefano): guardrail again, in 4 m pieces that break off in hard hits
		["Palms and pines", _build_trees],
		["Houses and lighthouse", _build_village],
		["Grass", _build_grass],
		["Rocks and signs", _build_rocks],
		["Cones and signs", func(): Scenery.dress_road(self, false)],
		["Scenery", func(): Roadside.dress(self, "coast")],
		# ["Ramps", _build_ramps],  # 4/12 evening (Stefano): jumps removed, they were only for testing the physics
		["Racing line", _build_racing_line],
	]


# ---------- Road line and shore ----------

func _loop_point(th: float) -> Vector2:
	var r := 330.0 + 70.0 * sin(3.0 * th + 1.1) + 35.0 * sin(5.0 * th + 0.4) + 15.0 * sin(7.0 * th + 2.0)
	return Vector2(1.3 * r * cos(th), 0.85 * r * sin(th))


## Lowest along the sea (the southern half, +z), up into the hills on the far side.
func _loop_grade(u: float) -> float:
	return -0.055 * cos(u) + 0.025 * sin(3.0 * u + 0.7)


func _make_road_line() -> void:
	super()
	# The shore follows the most seaward stretch of road SHORE_GAP metres further out, smoothed;
	# past the ends of the loop it curves back inland into two bays.
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.x)
		hi = maxf(hi, p.x)
	_shore_x0 = lo - MARGIN - 200.0
	var bins := ceili((hi + MARGIN + 200.0 - _shore_x0) / BIN) + 1
	var raw := PackedFloat32Array()
	raw.resize(bins)
	raw.fill(-INF)
	for p in pts:
		var b := clampi(roundi((p.x - _shore_x0) / BIN), 0, bins - 1)
		raw[b] = maxf(raw[b], p.z)
	var first := -1
	var last := -1
	for b in bins:
		if raw[b] > -INF:
			if first < 0:
				first = b
			last = b
	for b in bins:
		if b < first:
			raw[b] = raw[first] - (first - b) * BIN * 0.35
		elif b > last:
			raw[b] = raw[last] - (b - last) * BIN * 0.35
		elif raw[b] == -INF:
			raw[b] = raw[b - 1]
	_shore.resize(bins)
	for b in bins:
		var sum := 0.0
		var cnt := 0
		for j in range(b - 6, b + 7):
			if j >= 0 and j < bins:
				sum += raw[j]
				cnt += 1
		_shore[b] = sum / cnt + SHORE_GAP
	# Headland: out to sea from the most seaward point of the road.
	var best := 0
	for k in pts.size():
		if pts[k].z > pts[best].z:
			best = k
	_cape = Vector2(pts[best].x + 40.0, pts[best].z + SHORE_GAP + 70.0)
	if layout_id == "costa":
		_prepara_costa()


## Puerto Rico only: the villages, the hills to smooth and the islets of the map marked by Stefano.
func _prepara_costa() -> void:
	colline = COLLINE_COSTA
	for l in LOBI_FARO:
		lobi.append([_cape + (l[0] as Vector2), l[1], l[2]])
	lobi.append_array(ISOLOTTI_COSTA)
	for c in PAESI_COSTA:
		var pol := PackedVector2Array(c)
		var piano := Paesino.piano(self, pol)
		# the village's height: that of the circuit where the access roads arrive (or of the nearest point)
		var quota := 0.0
		if (piano.accessi as Array).is_empty():
			var bd := INF
			for k in pts.size():
				var d := Vector2(pts[k].x, pts[k].z).distance_to(piano.centro)
				if d < bd: bd = d; quota = pts[k].y
		else:
			for a in piano.accessi:
				quota += pts[int(a[0])].y / (piano.accessi as Array).size()
		quota = maxf(quota - 0.1, SEA + 4.0)
		paesini.append([pol, Paesino.scatola(pol).grow(48.0), quota, piano])
		print("[coast] village: height %.1f, streets %d, entrances %d" % [quota, (piano.strade as Array).size(), (piano.accessi as Array).size()])


## Inside a village (or on one of its streets, access roads included)?
func _nel_paese(x: float, z: float, largo := 6.0) -> bool:
	var p := Vector2(x, z)
	for pa in paesini:
		if not (pa[1] as Rect2).has_point(p): continue
		if Paesino.dist_bordo(pa[0], p) > -largo or Paesino.dist_vie(pa[3], p) < largo:
			return true
	return false


func _rail_skip(k: int, side: float) -> bool:
	for pa in paesini:
		if Paesino.varco(pa[3], k, side, pts.size()):
			return true
	return super(k, side)


## The kit's houses are no longer scattered along the lap: in Puerto Rico they live in the villages.
func _zona_ok(model: String, _k: int) -> bool:
	return paesini.is_empty() or not ("casa" in model or "bungalow" in model or "house" in model)


func _kit_ok(x: float, z: float) -> bool:
	return not _nel_paese(x, z)


func _shore_z(x: float) -> float:
	var f := clampf((x - _shore_x0) / BIN, 0.0, _shore.size() - 1.001)
	var i := int(f)
	return lerpf(_shore[i], _shore[i + 1], f - i)


func _natural(x: float, z: float) -> float:
	var s := z - _shore_z(x)  # metres past the waterline (negative: inland)
	var p := Vector2(x, z)
	var rumore := _noise.get_noise_2d(x, z) * 34.0
	for c in colline:   # 8/12: the hills marked in green keep a third of their relief
		rumore *= lerpf(0.3, 1.0, smoothstep(0.9, 1.8, ((p - (c[0] as Vector2)) / (c[1] as Vector2)).length()))
	var inland := maxf(14.0 + rumore, 5.0) + maxf(0.0, -s - 260.0) * 0.35
	for pa in paesini:  # 8/12: the villages sit on an almost flat shelf at the circuit's height
		if (pa[1] as Rect2).has_point(p):
			inland = lerpf(inland, float(pa[2]) + _noise.get_noise_2d(x * 3.0, z * 3.0) * 1.2, Paesino.peso(pa[0], p, 42.0))
	var h := lerpf(inland, SEA - 3.0 - s * 0.06, smoothstep(-45.0, 25.0, s))
	if lobi.is_empty():
		# The headland: a rocky hump rising out of the water.
		var dc := p.distance_to(_cape)
		return maxf(h, SEA + 9.0 - dc * dc * 0.0045 + _noise.get_noise_2d(x * 4.0, z * 4.0) * 2.0)
	# 8/12 (Stefano: "the islet is just round, let's give it more abstract shapes"): more humps merged together, with the edge
	# deformed by noise (inlets and points), instead of the single round hump.
	var storto := 1.0 + 0.38 * _noise.get_noise_2d(x * 5.0 + 500.0, z * 5.0)
	for l in lobi:
		var q := p.distance_to(l[0]) * storto / float(l[1])
		if q < 1.6:
			h = maxf(h, SEA + float(l[2]) * (1.0 - q * q) + _noise.get_noise_2d(x * 4.0, z * 4.0) * 1.5)
	return h


func _terrain_material() -> Material:
	var mat := super()
	mat.set_shader_parameter("sand_albedo", load("res://arte/texture_dipinte/coast_sand_01_alb_ht.png"))
	mat.set_shader_parameter("sand_top", SEA + 2.2)
	mat.set_shader_parameter("sea_level", SEA)
	mat.set_shader_parameter("grass_tint", Vector3(0.8, 0.92, 0.55))
	return mat


func _build_sea() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(7000, 7000)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/sea.gdshader")
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(pts[start_i].x, SEA, pts[start_i].z)
	add_child(mi)


# ---------- Vegetation ----------

## Pines and birches only up in the hills; the shore gets palms.
func _plant_ok(x: float, z: float, h: float) -> bool:
	return h > SEA + 2.5 and (h > SEA + 10.0 or _rng.randf() < 0.15) and z < _shore_z(x) - 5.0 and not _nel_paese(x, z)


func _build_trees() -> void:
	super()
	if palme:
		_build_palms()


## Palm: a curved trunk and a crown of drooping fronds, all procedural and low-poly.
func _palm_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 9
	var sides := 7
	var height := 9.0
	var rings: Array = []
	for i in segs + 1:
		var t := float(i) / segs
		var c := Vector3(1.4 * t * t, height * t, 0)  # leans and bends a little
		var r := lerpf(0.3, 0.17, t)
		var ring: Array[Vector3] = []
		for j in sides:
			var a := TAU * j / sides
			ring.append(c + Vector3(cos(a) * r, 0, sin(a) * r))
		rings.append(ring)
	for i in segs:
		var shade := 0.8 if i % 2 == 0 else 1.0  # bands of old leaf scars
		for j in sides:
			var j2 := (j + 1) % sides
			var a: Vector3 = rings[i][j]
			var b: Vector3 = rings[i][j2]
			var c: Vector3 = rings[i + 1][j]
			var d: Vector3 = rings[i + 1][j2]
			for v in [a, c, b, b, c, d]:
				st.set_color(Color(0.5 * shade, 0.4 * shade, 0.29 * shade))
				st.add_vertex(v)
	st.generate_normals()
	var bark := StandardMaterial3D.new()
	bark.vertex_color_use_as_albedo = true
	bark.roughness = 0.95
	st.set_material(bark)
	st.commit(mesh)

	# Fronds: a folded strip along a drooping spine, wide in the middle, pointed at the tip.
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(1.4, height, 0)
	var fronds := 9
	for f in fronds:
		var a := TAU * f / fronds + 0.3 * sin(f * 2.3)
		var dir := Vector3(cos(a), 0, sin(a))
		var side := dir.cross(Vector3.UP)
		var lift := 0.9 + 0.5 * sin(f * 1.7)
		var steps := 8
		var prev_c := top
		var prev_l := top
		var prev_r := top
		for s in range(1, steps + 1):
			var t := float(s) / steps
			var c := top + dir * 4.8 * t + Vector3(0, lift * t - 3.2 * t * t, 0)
			var w := 1.05 * sin(PI * minf(t * 1.15, 1.0))
			var droop := Vector3(0, -0.45 * w, 0)  # V fold, edges hang lower than the spine
			var l := c - side * w + droop
			var r := c + side * w + droop
			var col := Color(0.16, 0.42, 0.13).lerp(Color(0.38, 0.62, 0.18), t)
			for v in [prev_c, c, prev_l, prev_l, c, l, prev_c, prev_r, c, prev_r, r, c]:
				st.set_color(col)
				st.add_vertex(v)
			prev_c = c
			prev_l = l
			prev_r = r
	st.generate_normals()
	var leaves := StandardMaterial3D.new()
	leaves.vertex_color_use_as_albedo = true
	leaves.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaves.roughness = 0.8
	st.set_material(leaves)
	st.commit(mesh)
	return mesh


func _build_palms() -> void:
	var mesh := _palm_mesh()
	var xfs: Array[Transform3D] = []
	var trunks: Array[Vector3] = []
	var n := pts.size()
	# A row along the sea side of the road wherever it runs near the beach.
	for k in range(0, n, 9):
		var p := pts[k]
		if _shore_z(p.x) - p.z > SHORE_GAP + 45.0:
			continue
		var r := _right(k)
		var side := 1.0 if r.z > 0.0 else -1.0  # towards the sea
		var q := p + r * side * (rail_offset + _rng.randf_range(2.5, 5.0)) + tangents[k] * _rng.randf_range(-3.0, 3.0)
		var h := ground_height(q.x, q.z)
		if h < SEA + 0.3 or _nel_paese(q.x, q.z):
			continue
		xfs.append(_palm_xf(Vector3(q.x, h - 0.1, q.z)))
		trunks.append(Vector3(q.x, h, q.z))
	# Clumps on the beaches and the low ground behind them.
	var size := (_gw - 1) * cella
	for i in 5000:
		var x := _min.x + _rng.randf() * size
		var z := _min.y + _rng.randf() * size
		var h := ground_height(x, z)
		if h < SEA + 0.6 or h > SEA + 14.0:
			continue
		var d := _road_dist_at(x, z)
		if d < rail_offset + 5.0 or d > 260.0:
			continue
		if _noise.get_noise_2d(x * 2.0, z * 2.0 + 300.0) < 0.0 or _nel_paese(x, z):
			continue
		xfs.append(_palm_xf(Vector3(x, h - 0.1, z)))
		if d < 40.0:
			trunks.append(Vector3(x, h, z))
	if Scenery.exists("coast_coconut_palm"):
		# Real palms (Sketchfab, CC-BY): double coconut palms and tall single date palms.
		var a: Array = []
		var b: Array = []
		for i in xfs.size():
			(a if i % 3 != 0 else b).append(xfs[i])
		Scenery.scatter(self, "coast_coconut_palm", 10.5, a, 650.0)
		Scenery.scatter(self, "coast_arabic_palm", 13.0, b, 650.0)
	else:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		add_child(mmi)
	var body := StaticBody3D.new()
	add_child(body)
	for t in trunks:
		var shape := CylinderShape3D.new()
		shape.radius = 0.4
		shape.height = 3.0
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position = t + Vector3(0, 1.5, 0)
		body.add_child(col)


func _palm_xf(at: Vector3) -> Transform3D:
	var s := _rng.randf_range(0.85, 1.3)
	return Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s, s)), at)


# ---------- Houses and lighthouse ----------

func _build_village() -> void:
	if not paesini.is_empty():
		# 8/12: no more scattered houses, the houses are in the villages (streets, access roads, gardens: see Paesino)
		var case := 0
		for pa in paesini:
			case += Paesino.costruisci(self, pa[3], pa[0], TIPI_CASE, _rng)
		print("[coast] houses in the villages: ", case)
		_build_lighthouse()
		_build_isolotti()
		return
	var walls := [
		CarModel.mat(Color(0.96, 0.94, 0.9), Color.BLACK, 0.0, 0.0, 0.9),
		CarModel.mat(Color(0.98, 0.86, 0.62), Color.BLACK, 0.0, 0.0, 0.9),
		CarModel.mat(Color(0.95, 0.72, 0.6), Color.BLACK, 0.0, 0.0, 0.9),
		CarModel.mat(Color(0.75, 0.86, 0.95), Color.BLACK, 0.0, 0.0, 0.9),
	]
	var roof := CarModel.mat(Color(0.75, 0.32, 0.18), Color.BLACK, 0.0, 0.0, 0.8)
	var shutters := CarModel.mat(Color(0.15, 0.45, 0.4), Color.BLACK, 0.0, 0.0, 0.8)
	var body := StaticBody3D.new()
	add_child(body)
	var placed := 0
	var tries := 0
	while placed < 40 and tries < 4000:
		tries += 1
		var k := _rng.randi_range(0, pts.size() - 1)
		var side := 1.0 if _rng.randf() < 0.5 else -1.0
		var off := rail_offset + _rng.randf_range(12.0, 70.0)
		var p := pts[k] + _right(k) * side * off
		var h := ground_height(p.x, p.z)
		if h < SEA + 3.0 or _road_dist_at(p.x, p.z) < rail_offset + 9.0:
			continue
		# Tropical Race (4/12): the houses are OUR OWN (modular library), no longer coloured boxes
		var mod := EdificiNostri.scegli(_rng, ["casa_pescatori", "bungalow", "casa", "negozio", "ristorante_hotel"])
		if mod.is_empty(): break
		var w: float = mod.misure.x
		var dpt: float = mod.misure.z
		var hgt: float = mod.misure.y
		# Tropical Race (4/12): the whole house (not just its centre) must stay away from the road
		if _road_dist_at(p.x, p.z) < rail_offset + 4.0 + Vector2(w, dpt).length() / 2.0:
			(mod.nodo as Node).free()
			continue
		var corners := [Vector2(-w, -dpt), Vector2(w, -dpt), Vector2(-w, dpt), Vector2(w, dpt)]
		var lo := INF
		var hi := -INF
		var basis := Basis.looking_at(-_right(k) * side, Vector3.UP)  # front faces the road
		for c in corners:
			var q := p + basis * Vector3(c.x / 2.0, 0, c.y / 2.0)
			var g := ground_height(q.x, q.z)
			lo = minf(lo, g)
			hi = maxf(hi, g)
		if hi - lo > 2.5:
			continue  # too steep to build on
		var house := Node3D.new()
		add_child(house)
		house.transform = Transform3D(basis, Vector3(p.x, lo, p.z))
		var base := hi - lo
		if base > 0.15: CarModel.box(house, Vector3(w, base + 0.3, dpt), Vector3(0, (base + 0.3) / 2.0, 0), walls[0])   # plinth on the slope
		var casa: Node3D = mod.nodo; casa.position = Vector3(0, base, 0); house.add_child(casa)
		var shape := BoxShape3D.new()
		shape.size = Vector3(w, hgt + base, dpt)
		var col := CollisionShape3D.new()
		col.shape = shape
		col.transform = Transform3D(basis, Vector3(p.x, lo + (hgt + base) / 2.0, p.z))
		body.add_child(col)
		for g in house.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visibility_range_end = 320.0   # 4/12 (FPS): it was 700
		placed += 1
	_build_lighthouse()


func _build_lighthouse() -> void:
	var g := ground_height(_cape.x, _cape.y)
	if Scenery.exists("coast_lighthouse_2"):
		var lhm := Scenery.instance("coast_lighthouse_2", 26.0)
		lhm.position = Vector3(_cape.x, g - 0.8, _cape.y)
		lhm.rotation.y = _rng.randf() * TAU
		add_child(lhm)
		var lbody := StaticBody3D.new()
		var lshape := CylinderShape3D.new()
		lshape.radius = 6.0
		lshape.height = 20.0
		var lcol := CollisionShape3D.new()
		lcol.shape = lshape
		lcol.position = lhm.position + Vector3(0, 10, 0)
		lbody.add_child(lcol)
		add_child(lbody)
		_build_beach()
		return
	var lh := Node3D.new()
	lh.position = Vector3(_cape.x, g - 0.5, _cape.y)
	add_child(lh)
	var white := CarModel.mat(Color(0.97, 0.97, 0.95), Color.BLACK, 0.0, 0.0, 0.8)
	var red := CarModel.mat(Color(0.85, 0.12, 0.1), Color.BLACK, 0.0, 0.0, 0.8)
	for i in 6:
		var cyl := CylinderMesh.new()
		cyl.height = 3.5
		cyl.bottom_radius = 3.0 - i * 0.3
		cyl.top_radius = 3.0 - (i + 1) * 0.3
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.material_override = red if i % 2 == 1 else white
		mi.position.y = 1.75 + i * 3.5
		lh.add_child(mi)
	var lamp := CylinderMesh.new()
	lamp.height = 2.4
	lamp.top_radius = 1.3
	lamp.bottom_radius = 1.3
	var lmi := MeshInstance3D.new()
	lmi.mesh = lamp
	lmi.material_override = CarModel.mat(Color(1, 0.95, 0.7), Color(1, 0.9, 0.5), 2.5)
	lmi.position.y = 22.2
	lh.add_child(lmi)
	var cap := CylinderMesh.new()
	cap.height = 1.4
	cap.top_radius = 0.2
	cap.bottom_radius = 1.8
	var cmi := MeshInstance3D.new()
	cmi.mesh = cap
	cmi.material_override = red
	cmi.position.y = 24.1
	lh.add_child(cmi)


## Palms and rocks on the islets (the lighthouse one and the two new ones).
func _build_isolotti() -> void:
	var palme_qui := []
	var scogli := []
	for l in lobi:
		var c: Vector2 = l[0]
		for i in int(float(l[1]) * 0.5):
			var q := c + Vector2.from_angle(_rng.randf() * TAU) * float(l[1]) * sqrt(_rng.randf())
			var h := ground_height(q.x, q.y)
			if h < SEA + 0.8 or q.distance_to(_cape) < 13.0:
				continue
			if _rng.randf() < 0.6:
				palme_qui.append(_palm_xf(Vector3(q.x, h - 0.1, q.y)))
			else:
				var sc := _rng.randf_range(0.7, 1.8)
				scogli.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * sc), Vector3(q.x, h - 0.2, q.y)))
	if Scenery.exists("coast_coconut_palm"):
		Scenery.scatter(self, "coast_coconut_palm", 10.5, palme_qui, 650.0)
	Paesino._semina(self, "nostro_roccia", 1.6, scogli, 500.0)


## Life on the beaches: rowing boats pulled up on the sand, umbrellas, and a wooden pier out
## into the sea near the most seaward stretch of road.
func _build_beach() -> void:
	var size := (_gw - 1) * cella
	var boats := []
	var umbrellas := []
	for i in 4000:
		var x := _min.x + _rng.randf() * size
		var z := _min.y + _rng.randf() * size
		var h := ground_height(x, z)
		if h < SEA + 0.2 or h > SEA + 1.6:
			continue
		var d := _road_dist_at(x, z)
		if d < rail_offset + 4.0 or d > 220.0:
			continue
		var xf := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), Vector3(x, h - 0.05, z))
		if _rng.randf() < 0.25:
			if boats.size() < 14:
				boats.append(xf)
		elif umbrellas.size() < 70 and _noise.get_noise_2d(x * 3.0, z * 3.0) > 0.05:
			umbrellas.append(xf)
	if Scenery.exists("coast_rowboat"):
		var half := boats.size() / 2
		Scenery.scatter(self, "coast_rowboat", 1.2, boats.slice(0, half), 300.0)
		Scenery.scatter(self, "coast_wooden_boat", 1.0, boats.slice(half), 300.0)
	if Scenery.exists("coast_beach_umbrella"):
		Scenery.scatter(self, "coast_beach_umbrella", 2.6, umbrellas, 260.0)
	# Pier: dock pieces in a line straight out to sea from the shore below the road.
	if Scenery.exists("coast_old_pier"):
		var best := 0
		for k in pts.size():
			if pts[k].z > pts[best].z:
				best = k
		var x := pts[(best + pts.size() / 6) % pts.size()].x
		var z0 := _shore_z(x) - 6.0
		var xfs := []
		var box: AABB = Scenery.pieces("coast_old_pier")[0]["box"]
		var s := 3.2 / box.size.x
		var step := box.size.z * s
		var zz := z0
		while zz < z0 + 70.0:
			xfs.append(Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3(x, SEA - 1.2, zz)))
			zz += step * 0.98
		Scenery.scatter_piece(self, "coast_old_pier", 0, xfs, 500.0)


# ---------- Track interface ----------

func setup_environment(parent: Node) -> void:
	super(parent)
	for c in parent.get_children():
		if c is WorldEnvironment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy = 0.95
			env.fog_light_color = Color(0.62, 0.76, 0.9)
			env.fog_density = 0.0004
			env.adjustment_saturation = 1.2
			env.adjustment_brightness = 1.05
		elif c is DirectionalLight3D:
			var sun := c as DirectionalLight3D
			# High over the sea, so the water shines while driving along the beach.
			sun.rotation_degrees = Vector3(-50, 160, 0)
			sun.light_color = Color(1.0, 0.95, 0.84)
			sun.light_energy = 1.35


func menu_camera(t: float) -> Array:
	var c := pts[start_i]
	return [c + Vector3(sin(t) * 380, 120, cos(t) * 380), c + Vector3(0, 10, 0)]
