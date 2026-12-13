class_name DanniVisivi
extends Node3D
## Nitro-Races (11/12/2026, Stefano): the damage shows on the body of every car (player, rivals, traffic).
## - Dents at the point of impact: light at the first hits, deeper and wider if the same area is hit again
##   (up to 8 areas per car). The shader arte/shader/toon_danni.gdshader does them (and contorno_danni for the black line),
##   pushing the sheet metal inwards: no new models, no CPU work during the race.
## - Scratches and chipped paint in the same areas (also in the shader).
## - Smoke from the hood: a light wisp from 50%, black and dense from 90%.
## - The hood: it dents with front hits; beyond CofanoSoglia of damage on the nose it comes off, flies and rolls.
##   The piece is cut out of the model itself (the upward-facing surfaces above the engine, see _trova_cofano); the models
##   where no believable hood is found (vans, buses) do not lose it.
## It is added to the car's node: DanniVisivi.applica(auto, modello). colpo() at every hit, totale() when the damage changes.

const MAX_AMMACCATURE := 8
## damage taken on the nose (sum of the front hits) beyond which the hood flies off
const COFANO_SOGLIA := 20.0   # 11/12: damage halved, threshold halved
const FUMO_CHIARO := 50.0
const FUMO_NERO := 90.0

static var _toon_danni: Shader
static var _contorno_danni: Shader
## body mesh -> {"box": AABB of the hood, "mesh": ArrayMesh of the piece, "centro": Vector3} or {} if there is none
static var _cofani := {}
## the automatic tests can turn them off (--senzavisivi) to measure the FPS without them
static var attivi := true

var modello: Node3D
var _mats: Array[ShaderMaterial] = []
var _carrozzeria: Array[MeshInstance3D] = []
var _attivo := false
var _pos := PackedVector4Array()   # centre (xyz) and radius (w) of the dents, model space
var _dir := PackedVector4Array()   # direction (xyz) and depth (w)
var _box := AABB()                 # box of the body
var _fronte := 0.0
var _totale := 0.0
var _cofano: Dictionary = {}
var _cofano_via := false
var _vano: MeshInstance3D
var _fumo: CPUParticles3D
var _fumo_mat: StandardMaterial3D


static func applica(auto: Node3D, mod: Node3D) -> DanniVisivi:
	if not attivi:
		return null
	var d := DanniVisivi.new()
	d.name = "DanniVisivi"
	d.modello = mod
	auto.add_child(d)
	d._prepara()
	return d


func _prepara() -> void:
	if _toon_danni == null:
		_toon_danni = load("res://arte/shader/toon_danni.gdshader")
		_contorno_danni = load("res://arte/shader/contorno_danni.gdshader")
	var corpo: MeshInstance3D = null
	var prima := true
	for n in modello.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var ruota := String(mi.get_parent().name).begins_with("Wheel") or String(mi.name).begins_with("Wheel")
		if not ruota:
			var bb: AABB = CarModel._xf_in(mi, modello) * mi.get_aabb()
			_box = bb if prima else _box.merge(bb)
			prima = false
		if ruota:
			continue
		if StileB2._toon:
			StileB2._converti(mi)   # first the B2 material (otherwise it would do it later, after the frame)
		_carrozzeria.append(mi)
		if String(mi.name) == "Body" and (corpo == null or _tris(mi.mesh) > _tris(corpo.mesh)):
			corpo = mi
	_prepara_fumo()
	_scalda_shader()
	if corpo:
		var vetri: Array[Mesh] = []
		for n in modello.find_children("Body", "MeshInstance3D", true, false):
			if n != corpo: vetri.append((n as MeshInstance3D).mesh)
		_cofano = _trova_cofano(corpo.mesh, vetri)


## At the first hit the damage shader would be compiled at that moment (a stutter): a 1 cm square makes it draw
## once at the start of the race, then disappears.
static var _scena_scaldata: Node
func _scalda_shader() -> void:
	var scena := get_tree().current_scene if get_tree() else null
	if scena == null or _scena_scaldata == scena:
		return
	_scena_scaldata = scena
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = Vector2(0.01, 0.01)
	var m := ShaderMaterial.new(); m.shader = _toon_danni
	var o := ShaderMaterial.new(); o.shader = _contorno_danni; m.next_pass = o
	qm.material = m; q.mesh = qm
	q.position = Vector3(0, _box.end.y * 0.5, _box.position.z - 0.3)
	modello.add_child(q)
	get_tree().create_timer(1.5).timeout.connect(q.queue_free)


## 11/12 (FPS): the damage materials are given to the car only at the first hit. With 10 cars and the traffic all with
## their own materials (and the shader that moves the vertices in the shadows too) USA City dropped from 28 to 18 FPS; intact
## cars keep the usual shared materials.
func _attiva() -> void:
	if _attivo:
		return
	_attivo = true
	for mi in _carrozzeria:
		if not is_instance_valid(mi):
			continue
		if mi.material_override is ShaderMaterial and (mi.material_override as ShaderMaterial).shader == StileB2._toon:
			mi.material_override = _copia(mi.material_override)
			continue
		for s in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(s)
			if m == null:
				m = mi.mesh.surface_get_material(s)
			if m is ShaderMaterial and (m as ShaderMaterial).shader == StileB2._toon:
				mi.set_surface_override_material(s, _copia(m))
	if not _cofano.is_empty():
		for m in _mats:
			m.set_shader_parameter("cofano_min", _cofano["box"].position)
			m.set_shader_parameter("cofano_max", _cofano["box"].end)


static func _tris(m: Mesh) -> int:
	var n := 0
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		n += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	return n


func _copia(m: Material) -> ShaderMaterial:
	var c := (m as ShaderMaterial).duplicate() as ShaderMaterial
	c.shader = _toon_danni
	_mats.append(c)
	if c.next_pass is ShaderMaterial:
		var o := (c.next_pass as ShaderMaterial).duplicate() as ShaderMaterial
		o.shader = _contorno_danni
		c.next_pass = o
		_mats.append(o)
	return c


## A hit at `punto` (world coordinates) worth `p` damage points.
func colpo(punto: Vector3, p: float) -> void:
	if p <= 0.0 or _box.size == Vector3.ZERO:
		return
	_attiva()
	var q := modello.global_transform.affine_inverse() * punto
	var h := _box.end.y
	# the sheet metal takes the hit: inside the car's box, at the height of the sides
	q.x = clampf(q.x, _box.position.x + 0.15, _box.end.x - 0.15)
	q.z = clampf(q.z, _box.position.z + 0.1, _box.end.z - 0.1)
	q.y = clampf(q.y, h * 0.35, h * 0.72)
	var centro := _box.get_center()
	var verso := Vector3(centro.x - q.x, 0.0, centro.z - q.z)
	# front and back it squashes lengthwise, on the sides inwards
	if absf(q.z - centro.z) > _box.size.z * 0.38:
		verso = Vector3(0, 0, signf(centro.z - q.z))
	elif absf(q.x - centro.x) > _box.size.x * 0.3:
		verso = Vector3(signf(centro.x - q.x), 0, 0)
	verso = verso.normalized() if verso.length() > 0.01 else Vector3.BACK
	if q.z < _box.position.z + _box.size.z * 0.3:
		_fronte += p
	# same area: the dent widens and goes deeper
	var vicina := -1
	var dmin := 0.55
	for i in _pos.size():
		var dd := Vector3(_pos[i].x, _pos[i].y, _pos[i].z).distance_to(q)
		if dd < dmin:
			dmin = dd; vicina = i
	if vicina < 0 and _pos.size() >= MAX_AMMACCATURE:
		dmin = INF
		for i in _pos.size():
			var dd := Vector3(_pos[i].x, _pos[i].y, _pos[i].z).distance_to(q)
			if dd < dmin:
				dmin = dd; vicina = i
	if vicina >= 0:
		var v := _pos[vicina]; var d := _dir[vicina]
		var prof := minf(0.28, d.w + p * 0.016)
		var r := minf(0.95, v.w + p * 0.016)
		var c := Vector3(v.x, v.y, v.z).lerp(q, 0.3)
		var dv := Vector3(d.x, d.y, d.z).lerp(verso, 0.3).normalized()
		_pos[vicina] = Vector4(c.x, c.y, c.z, r)
		_dir[vicina] = Vector4(dv.x, dv.y, dv.z, prof)
	else:
		_pos.append(Vector4(q.x, q.y, q.z, clampf(0.4 + p * 0.024, 0.4, 0.7)))
		_dir.append(Vector4(verso.x, verso.y, verso.z, minf(0.24, 0.03 + p * 0.016)))
	_aggiorna_shader()
	_controlla_cofano()


## Total damage of the car (0-100): smoke and hood.
func totale(t: float) -> void:
	_totale = t
	if _fumo:
		_fumo.emitting = t >= FUMO_CHIARO
		if t >= FUMO_NERO:
			_fumo_mat.albedo_color = Color(0.06, 0.06, 0.06, 0.75)
			_fumo.amount = 28
			_fumo.scale_amount_min = 0.9; _fumo.scale_amount_max = 1.8
			_fumo.initial_velocity_min = 1.8; _fumo.initial_velocity_max = 3.0
		else:
			_fumo_mat.albedo_color = Color(0.82, 0.82, 0.84, 0.28)
			_fumo.amount = 12
			_fumo.scale_amount_min = 0.35; _fumo.scale_amount_max = 0.8
			_fumo.initial_velocity_min = 1.0; _fumo.initial_velocity_max = 1.8
	_controlla_cofano()


## New car (traffic coming back on the road).
func azzera() -> void:
	_pos.clear(); _dir.clear(); _fronte = 0.0; _totale = 0.0
	_cofano_via = false
	if _vano: _vano.visible = false
	for m in _mats:
		m.set_shader_parameter("cofano_via", 0.0)
	_aggiorna_shader()
	totale(0.0)


func _aggiorna_shader() -> void:
	var pos: Array[Vector4] = []; var dir: Array[Vector4] = []
	for i in MAX_AMMACCATURE:
		pos.append(_pos[i] if i < _pos.size() else Vector4.ZERO)
		dir.append(_dir[i] if i < _dir.size() else Vector4.ZERO)
	for m in _mats:
		m.set_shader_parameter("n_ammacche", _pos.size())
		m.set_shader_parameter("ammacca_pos", pos)
		m.set_shader_parameter("ammacca_dir", dir)


func _prepara_fumo() -> void:
	if _box.size == Vector3.ZERO:
		return
	_fumo = CPUParticles3D.new()
	_fumo.name = "FumoMotore"
	_fumo.emitting = false
	_fumo.amount = 12
	_fumo.lifetime = 1.4
	_fumo.local_coords = false
	_fumo.position = Vector3(_box.get_center().x, _box.end.y * 0.78, _box.position.z + _box.size.z * 0.2)
	_fumo.direction = Vector3(0, 1, 0.4)
	_fumo.spread = 18
	_fumo.gravity = Vector3(0, 1.2, 0)
	_fumo.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_fumo.emission_box_extents = Vector3(_box.size.x * 0.2, 0.05, 0.25)
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.4)); curva.add_point(Vector2(1, 1.6))
	_fumo.scale_amount_curve = curva
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.9, 0.9)
	_fumo_mat = StandardMaterial3D.new()
	_fumo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fumo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fumo_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_fumo_mat.albedo_texture = _nuvola()
	_fumo_mat.albedo_color = Color(0.82, 0.82, 0.84, 0.28)
	mesh.material = _fumo_mat
	_fumo.mesh = mesh
	modello.add_child(_fumo)


## Round, soft smoke blot (64 px, made once).
static var _tex_nuvola: ImageTexture
static func _nuvola() -> ImageTexture:
	if _tex_nuvola:
		return _tex_nuvola
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a * (0.8 + 0.2 * sin(x * 0.7) * sin(y * 0.6))))
	_tex_nuvola = ImageTexture.create_from_image(img)
	return _tex_nuvola


func _controlla_cofano() -> void:
	if _cofano_via or _cofano.is_empty():
		return
	if _fronte < COFANO_SOGLIA:
		return
	_cofano_via = true
	for m in _mats:
		m.set_shader_parameter("cofano_via", 1.0)
	var box: AABB = _cofano["box"]
	# the engine bay: a dark slab under the hood that is no longer there
	if _vano == null:
		_vano = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(box.size.x * 0.9, 0.04, box.size.z * 0.8)
		var vm := StandardMaterial3D.new()
		vm.albedo_color = Color(0.05, 0.05, 0.055)
		vm.roughness = 0.9
		bm.material = vm
		_vano.mesh = bm
		_vano.position = Vector3(box.get_center().x, float(_cofano["base"]) - 0.06, box.get_center().z)
		modello.add_child(_vano)
	_vano.visible = true
	# the piece flies off: a rigid body that only collides with the terrain and disappears after a few seconds
	var pezzo := RigidBody3D.new()
	pezzo.name = "CofanoStaccato"
	pezzo.collision_layer = 0
	pezzo.collision_mask = TrafficCar.WORLD_LAYER
	pezzo.mass = 14.0
	var mi := MeshInstance3D.new()
	mi.mesh = _cofano["mesh"]
	var corpo_mat: Material = null
	for m in _mats:
		if m.shader == _toon_danni:
			corpo_mat = m.duplicate(); break
	if corpo_mat:
		(corpo_mat as ShaderMaterial).set_shader_parameter("cofano_via", 0.0)
		(corpo_mat as ShaderMaterial).set_shader_parameter("n_ammacche", 0)
		corpo_mat.next_pass = null
		for s in mi.mesh.get_surface_count():
			var mm := _mat_per_superficie(String(mi.mesh.surface_get_name(s)))
			if String(mi.mesh.surface_get_name(s)) == "sotto":
				continue   # the underside has its own dark material
			mi.set_surface_override_material(s, mm if mm else corpo_mat)
	pezzo.add_child(mi)
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(maxf(box.size.x, 0.4), 0.08, maxf(box.size.z, 0.4))
	col.shape = sh
	pezzo.add_child(col)
	get_tree().current_scene.add_child(pezzo)
	var c: Vector3 = _cofano["centro"]
	pezzo.global_transform = modello.global_transform * Transform3D(Basis(), c)
	var auto := get_parent() as RigidBody3D
	var v := auto.linear_velocity if auto else Vector3.ZERO
	var su := modello.global_transform.basis.y
	var avanti := -modello.global_transform.basis.z
	pezzo.linear_velocity = v * 0.75 + su * 4.0 + avanti * 1.0
	pezzo.angular_velocity = modello.global_transform.basis.x * -7.0 + su * randf_range(-2.0, 2.0)
	get_tree().create_timer(7.0).timeout.connect(pezzo.queue_free)


## The hood surface gets the same material (a copy without dents) as the surface it comes from.
func _mat_per_superficie(nome: String) -> Material:
	# name "s<k>": the k-th surface of the body
	if not nome.begins_with("s"):
		return null
	var k := nome.substr(1).to_int()
	var corpo := _corpo()
	if corpo == null or k >= corpo.mesh.get_surface_count():
		return null
	var m := corpo.get_surface_override_material(k)
	if m == null:
		m = corpo.mesh.surface_get_material(k)
	if m is ShaderMaterial:
		var c := (m as ShaderMaterial).duplicate() as ShaderMaterial
		c.set_shader_parameter("cofano_via", 0.0)
		c.set_shader_parameter("n_ammacche", 0)
		c.next_pass = null   # the hull outline on an open piece of sheet metal would cover it in black
		return c
	return m


func _corpo() -> MeshInstance3D:
	var best: MeshInstance3D = null
	for n in modello.find_children("Body", "MeshInstance3D", true, false):
		if best == null or _tris((n as MeshInstance3D).mesh) > _tris(best.mesh):
			best = n
	return best


## (yh > 1.5 m: the cab of flat-nosed trucks, the "hood" would be the roof)
## Finds the hood in the body (model space, nose towards -Z): the upward-facing surfaces in the front
## part, at the most extensive height between the bumper and the roof. Once per model.
static func _trova_cofano(mesh: Mesh, vetri: Array[Mesh] = []) -> Dictionary:
	if _cofani.has(mesh):
		return _cofani[mesh]
	var out := {}
	var box := mesh.get_aabb()
	var L := box.size.z; var W := box.size.x; var H := box.end.y
	var davanti := box.position.z + L * 0.42
	# 1) hood height: the largest area of upward surfaces, at the front, in the middle, above 40% of the height
	var fasce := {}
	var tris := []   # [centro, normale, area, superficie, i0, i1, i2]
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
		var nv: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] else PackedVector3Array()
		for t in range(0, idx.size(), 3):
			var p0 := v[idx[t]]; var p1 := v[idx[t + 1]]; var p2 := v[idx[t + 2]]
			var c := (p0 + p1 + p2) / 3.0
			if c.z > davanti:
				continue
			var cr := (p1 - p0).cross(p2 - p0)
			var ar := cr.length() * 0.5
			if ar <= 0.0:
				continue
			var nn := cr / (ar * 2.0)
			# the right direction is given by the vertex normals (the vertex order changes from model to model)
			if nv.size() > 0 and nn.dot(nv[idx[t]] + nv[idx[t + 1]] + nv[idx[t + 2]]) < 0.0:
				nn = -nn
			if nn.y < 0.55:
				continue
			tris.append([c, ar, s, idx[t], idx[t + 1], idx[t + 2]])
			if absf(c.x - box.get_center().x) < W * 0.3 and c.y > H * 0.4:
				var f := int(c.y / 0.05)
				fasce[f] = fasce.get(f, 0.0) + ar
	var miglior := -1; var area := 0.0
	for f in fasce:
		# nearby bands count together (the hood is slightly tilted)
		var somma: float = fasce[f] + fasce.get(f - 1, 0.0) + fasce.get(f + 1, 0.0)
		if somma > area:
			area = somma; miglior = f
	var yh := (miglior + 0.5) * 0.05
	# no hood: van roofs (too high), or too little surface
	if miglior < 0 or yh > H * 0.82 or yh > 1.5 or area < 0.25:
		_cofani[mesh] = out
		return out
	# 2) the box: between yh - 0.12 and yh + 0.22, as wide as the surfaces found (at most 0.45 W per side)
	# the hood ends where the windscreen starts (the frontmost glass above the hood height)
	var parabrezza := box.position.z + L * 0.4
	for vm in vetri:
		for s in vm.get_surface_count():
			for v: Vector3 in vm.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				if v.y > yh + 0.05 and absf(v.x - box.get_center().x) < W * 0.25 and v.z > box.position.z + L * 0.15:
					parabrezza = minf(parabrezza, v.z)
	var lato := W * 0.36
	var x0 := INF; var x1 := -INF; var z1 := -INF
	for tr in tris:
		var c: Vector3 = tr[0]
		if c.y > yh - 0.1 and c.y < yh + 0.2 and absf(c.x - box.get_center().x) < lato and c.z < parabrezza:
			x0 = minf(x0, c.x); x1 = maxf(x1, c.x); z1 = maxf(z1, c.z)
	var cbox := AABB(Vector3(maxf(x0, box.get_center().x - lato) - 0.02, yh - 0.1, box.position.z - 0.05), Vector3.ZERO)
	cbox.end = Vector3(minf(x1, box.get_center().x + lato) + 0.02, yh + 0.2, minf(z1, parabrezza) + 0.02)
	# 3) the piece: the upward triangles inside the box, moved around their centre
	var per_sup := {}
	var somma := Vector3.ZERO; var conta := 0; var base := INF
	for tr in tris:
		var c: Vector3 = tr[0]
		if cbox.has_point(c):
			if not per_sup.has(tr[2]): per_sup[tr[2]] = []
			per_sup[tr[2]].append(tr)
			somma += c; conta += 1; base = minf(base, c.y)
	if conta < 20:
		_cofani[mesh] = out
		return out
	var centro := somma / conta
	var pezzo := ArrayMesh.new()
	for s in per_sup:
		var a := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] else PackedVector3Array()
		var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] else PackedVector2Array()
		var nv := PackedVector3Array(); var nn := PackedVector3Array(); var nu := PackedVector2Array()
		for tr in per_sup[s]:
			for k in [3, 4, 5]:
				var i: int = tr[k]
				nv.append(v[i] - centro)
				if nrm.size() > 0: nn.append(nrm[i])
				if uv.size() > 0: nu.append(uv[i])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = nv
		if nn.size() == nv.size(): arr[Mesh.ARRAY_NORMAL] = nn
		if nu.size() == nv.size(): arr[Mesh.ARRAY_TEX_UV] = nu
		pezzo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		pezzo.surface_set_name(pezzo.get_surface_count() - 1, "s%d" % s)
		pezzo.surface_set_material(pezzo.get_surface_count() - 1, mesh.surface_get_material(s))
	# the underside (when the hood flips over): the same triangles reversed, dark grey
	var sv := PackedVector3Array(); var sn := PackedVector3Array()
	for s in pezzo.get_surface_count():
		var a := pezzo.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for t in range(0, v.size(), 3):
			for k in [0, 2, 1]:
				sv.append(v[t + k] - Vector3(0, 0.01, 0)); sn.append(Vector3.DOWN)
	var arr2 := []
	arr2.resize(Mesh.ARRAY_MAX)
	arr2[Mesh.ARRAY_VERTEX] = sv; arr2[Mesh.ARRAY_NORMAL] = sn
	pezzo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
	pezzo.surface_set_name(pezzo.get_surface_count() - 1, "sotto")
	var scuro := StandardMaterial3D.new(); scuro.albedo_color = Color(0.16, 0.16, 0.17); scuro.roughness = 0.8
	pezzo.surface_set_material(pezzo.get_surface_count() - 1, scuro)
	out = {"box": cbox, "mesh": pezzo, "centro": centro, "base": base}
	_cofani[mesh] = out
	return out
