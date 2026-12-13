extends SceneTree
func _init():
	for f in DirAccess.get_files_at("res://assets/edifici_nostri/"):
		if not f.ends_with(".glb"): continue
		var n: Node = (load("res://assets/edifici_nostri/" + f) as PackedScene).instantiate()
		var tri := 0; var surf := 0
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var m: Mesh = (mi as MeshInstance3D).mesh
			for s in m.get_surface_count():
				surf += 1
				var a := m.surface_get_arrays(s)
				tri += (a[Mesh.ARRAY_INDEX].size() / 3) if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size() / 3
		print("%s %d tris %d surfaces" % [f, tri, surf])
		n.free()
	quit()
