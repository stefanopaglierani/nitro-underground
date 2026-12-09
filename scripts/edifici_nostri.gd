class_name EdificiNostri
## TROPICAL RACE - EDIFICI NOSTRI (4/12/2026, Stefano: "teniamo il builder degli edifici e tutti i moduli").
## Le case fatte con la libreria modulare (Blender + Python, Kit-Tropical-Race/builder-edifici) sono in
## assets/edifici_nostri/<tipo>_<n>.glb: casa, casa_pescatori, bungalow, negozio, ristorante_hotel, palazzo_residenziale,
## hotel_torre, banca, casino, supermercato, magazzino_portuale. Qui si sceglie un modello di un tipo e se ne da' una
## copia gia' pronta (stile B2 lo applica StileB2 quando entra in scena) con le sue misure, per posarla e darle la
## collisione. Le mesh di ogni modello si caricano una volta sola.
const DIR := "res://assets/edifici_nostri/"
static var _elenco := {}       # tipo -> [file]
static var _scene := {}        # file -> PackedScene
static var _misure := {}       # file -> AABB (posato a terra)

static func _file_di(tipo: String) -> Array:
	if _elenco.is_empty():
		for f in DirAccess.get_files_at(DIR):
			var nome := f.trim_suffix(".import")
			if not nome.ends_with(".glb"): continue
			var t := nome.get_basename().rsplit("_", true, 1)[0]
			if not _elenco.has(t): _elenco[t] = []
			if not (_elenco[t] as Array).has(nome): _elenco[t].append(nome)
	return _elenco.get(tipo, [])

## un modello a caso fra i tipi dati: {"nodo": Node3D, "misure": Vector3}. Il nodo ha l'origine al centro della base.
static func scegli(rng: RandomNumberGenerator, tipi: Array) -> Dictionary:
	var tutti := []
	for t in tipi: tutti.append_array(_file_di(t))
	if tutti.is_empty(): return {}
	var f: String = tutti[rng.randi() % tutti.size()]
	if not _scene.has(f):
		_scene[f] = load(DIR + f)
		var prova := (_scene[f] as PackedScene).instantiate() as Node3D
		var box := AABB(); var primo := true
		for mi in prova.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb() if mi.is_inside_tree() else _xf(mi, prova) * (mi as MeshInstance3D).get_aabb()
			box = b if primo else box.merge(b); primo = false
		prova.free()
		_misure[f] = box
	var radice := Node3D.new()
	var m := (_scene[f] as PackedScene).instantiate() as Node3D
	var bx: AABB = _misure[f]
	m.position = -Vector3(bx.get_center().x, bx.position.y, bx.get_center().z)
	radice.add_child(m)
	return {"nodo": radice, "misure": bx.size}

static func _xf(n: Node, radice: Node) -> Transform3D:
	var xf := (n as Node3D).transform
	var p := n.get_parent()
	while p != null and p != radice:
		if p is Node3D: xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf
