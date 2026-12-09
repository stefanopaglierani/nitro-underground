extends SceneTree
## Quali modelli di roccia sono lastre aperte (piatte o senza retro)? Per ogni mesh: quanto e' sottile (lato minimo /
## lato massimo) e quanti spigoli sono aperti (di un solo triangolo). Uso:
##   Godot --headless --path . -s tools/controlla_piatti.gd -- nome1,nome2 (nomi di Scenery, o percorsi res://)
func _init() -> void:
	var nomi: PackedStringArray = []
	for a in OS.get_cmdline_user_args(): nomi.append_array(a.split(","))
	for nome in nomi:
		var path: String = nome if nome.begins_with("res://") else Scenery._path(nome)
		if not ResourceLoader.exists(path):
			print("[PIATTI] %s: non trovato (%s)" % [nome, path]); continue
		var scena: Node = (load(path) as PackedScene).instantiate()
		var i := 0
		for mi in scena.find_children("*", "MeshInstance3D", true, false) + ([scena] if scena is MeshInstance3D else []):
			var m: Mesh = (mi as MeshInstance3D).mesh
			if m == null: continue
			var box := m.get_aabb()
			var lati := [box.size.x, box.size.y, box.size.z]; lati.sort()
			var spigoli := {}
			var tri := 0
			for s in m.get_surface_count():
				var arr := m.surface_get_arrays(s)
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				var n := idx.size() if idx.size() > 0 else v.size()
				for k in range(0, n, 3):
					tri += 1
					var p := []
					for j in 3:
						var q: Vector3 = v[idx[k + j]] if idx.size() > 0 else v[k + j]
						p.append(Vector3i((q * 2000.0).round()))
					for j in 3:
						var a: Vector3i = p[j]; var b: Vector3i = p[(j + 1) % 3]
						var chiave := [a, b] if (a.x < b.x or (a.x == b.x and (a.y < b.y or (a.y == b.y and a.z <= b.z)))) else [b, a]
						spigoli[chiave] = spigoli.get(chiave, 0) + 1
			var aperti := 0
			for c in spigoli:
				if spigoli[c] == 1: aperti += 1
			print("[PIATTI] %s #%d: %d triangoli, sottile %.2f, spigoli aperti %.1f%%" % [nome, i, tri, lati[0] / maxf(lati[2], 0.001), 100.0 * aperti / maxf(spigoli.size(), 1)])
			i += 1
		scena.free()
	quit()
