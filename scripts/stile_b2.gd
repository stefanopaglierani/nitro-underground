class_name StileB2
## TROPICAL RACE - tutto il gioco nello stile B2 "manga tropicale" (Stefano 30/11/2026: "trasforma tutto in design B2
## cartoon come da regole"; 4/12: riportato nella v0.31 in OpenGL). Ogni materiale standard (StandardMaterial3D) diventa
## toon B2 (arte/shader/toon.gdshader: luce a fasce) con il contorno nero (arte/shader/contorno.gdshader); i materiali
## con ritaglio (foglie, erba: alpha scissor) diventano toon_foglie, senza contorno. I vetri trasparenti restano come sono.
## Si convertono: le mesh (materiale della superficie, override della superficie e material_override, che e' quello che
## usano le auto verniciate) e le MultiMesh (alberi, erba, rocce dei circuiti). I materiali gia' shader non si toccano.
## install(get_tree(), dir_sole) si chiama all'avvio di ogni scena: converte quello che c'e' e tutto quello che arriva dopo.
const StileManga := preload("res://arte/stile_manga.gd")
const LINEA_AUTO := 1.0
const LUCIDO_AUTO := 0.8

static var _cache := {}        # materiale originale -> materiale B2
static var _mesh_cache := {}   # mesh delle MultiMesh -> copia con i materiali B2
static var _toon: Shader
static var _foglie: Shader
static var _contorno: Shader

static func install(tree: SceneTree, dir_sole := Vector3(0.5, 0.7, 0.5)) -> void:
	var g: Dictionary = StileManga.PRESET["B2"].globali.duplicate()
	g["manga_dir_sole"] = dir_sole
	if StileFumetto.attivo(): StileFumetto.globali(g, Main.level)   # 11/12: prova fumetto moderno (-- --fumetto)
	StileManga.registra(g)
	if _toon == null:
		_toon = load("res://arte/shader/toon.gdshader"); _contorno = load("res://arte/shader/contorno.gdshader")
		_foglie = load("res://arte/shader/toon_foglie.gdshader")
	_scan(tree.root)
	if not tree.node_added.is_connected(_aggiunto):
		tree.node_added.connect(_aggiunto)

static func _aggiunto(n: Node) -> void:
	if n is MeshInstance3D or n is MultiMeshInstance3D: _converti.call_deferred(n)

static func _scan(n: Node) -> void:
	if n is MeshInstance3D or n is MultiMeshInstance3D: _converti(n)
	for c in n.get_children(): _scan(c)

## materiale B2 per un materiale standard (null se va lasciato com'e')
static func _b2(m: Material, contorno := true) -> Material:
	if not (m is StandardMaterial3D): return null
	var sm: StandardMaterial3D = m
	var chiave := [sm, contorno]
	if _cache.has(chiave): return _cache[chiave]
	var tm: ShaderMaterial = null
	if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_HASH:
		if sm.albedo_texture == null: return null
		tm = ShaderMaterial.new(); tm.shader = _foglie
		tm.set_shader_parameter("colore", sm.albedo_color); tm.set_shader_parameter("tex_albedo", sm.albedo_texture)
		tm.set_shader_parameter("ritaglio", sm.alpha_scissor_threshold)
	elif sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
		tm = ShaderMaterial.new(); tm.shader = _toon
		tm.set_shader_parameter("colore", sm.albedo_color)
		if sm.albedo_texture:
			tm.set_shader_parameter("tex_albedo", sm.albedo_texture); tm.set_shader_parameter("usa_tex", true)
		var lucido := LUCIDO_AUTO * (1.0 - sm.roughness * 0.5) if (sm.metallic > 0.2 or sm.roughness < 0.5) else 0.0
		tm.set_shader_parameter("lucido", lucido)
		if contorno and not Perf.prova("nocontorno"):
			var c := ShaderMaterial.new(); c.shader = _contorno; c.set_shader_parameter("fattore", LINEA_AUTO)
			tm.next_pass = c
	if tm: tm.set_meta("b2_src", sm)   # 4/12: la verniciatura del Dealer risale al materiale originale
	_cache[chiave] = tm
	return tm

static func _converti(g: GeometryInstance3D) -> void:
	if not is_instance_valid(g): return
	var ct := not _grande(g)
	# material_override (auto verniciate): vale per tutte le superfici
	if g.material_override is StandardMaterial3D:
		var o := _b2(g.material_override, ct)
		if o: g.material_override = o
		return
	if g.material_override != null: return
	if g is MultiMeshInstance3D:
		var mmi := g as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null: return
		var mesh: Mesh = mmi.multimesh.mesh
		if not _mesh_cache.has(mesh):
			var copia: Mesh = mesh.duplicate()
			if copia is ArrayMesh:
				for s in copia.get_surface_count():
					var nm := _b2(copia.surface_get_material(s), ct)
					if nm: (copia as ArrayMesh).surface_set_material(s, nm)
			elif copia is PrimitiveMesh:
				var nm := _b2((copia as PrimitiveMesh).material, ct)
				if nm: (copia as PrimitiveMesh).material = nm
			_mesh_cache[mesh] = copia
		mmi.multimesh.mesh = _mesh_cache[mesh]
		return
	var mi := g as MeshInstance3D
	if mi.mesh == null: return
	for s in mi.mesh.get_surface_count():
		var m: Material = mi.get_surface_override_material(s)
		if m == null: m = mi.mesh.surface_get_material(s)
		var nm := _b2(m, ct)
		if nm: mi.set_surface_override_material(s, nm)

## pareti di roccia, scogliere, montagne: oggetti piu' grandi di 14 m (con la loro scala) non hanno il contorno
## (4/12: le mesh aperte e grandi col guscio rovesciato facevano grandi macchie nere)
static func _grande(g: GeometryInstance3D) -> bool:
	var box := AABB(); var sc := 1.0
	if g is MultiMeshInstance3D:
		var mm := (g as MultiMeshInstance3D).multimesh
		if mm == null or mm.mesh == null: return false
		box = mm.mesh.get_aabb()
		if mm.instance_count > 0: sc = mm.get_instance_transform(0).basis.get_scale().x
		# oggetti sparsi lungo la strada (rocce scansionate, pareti): sopra i 4 m niente contorno; le nostre case si'
		if mm.mesh.resource_path.contains("edifici_nostri"): return false
		# 4/12 (FPS): gli oggetti sparsi a migliaia (rocce, cespugli, cartelli) restano senza contorno
		return true
	elif g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
		box = (g as MeshInstance3D).mesh.get_aabb()
		# 5/12: le pareti di roccia scansionate (assets/props/rock_face_*) sono mesh aperte: il contorno le copriva di nero
		if (g as MeshInstance3D).mesh.resource_path.contains("rock_face"): return true
		if g.is_inside_tree(): sc = g.global_transform.basis.get_scale().x
	return box.get_longest_axis_size() * absf(sc) > 14.0
