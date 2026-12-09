extends Node
## CONTROLLO TERRENO/STRADA (6/12/2026): costruisce tracciato e terreno di un circuito e misura, per ogni punto della
## strada, quanto il terreno sta sopra (dossi) o sotto (vuoti/ponti) la carreggiata e i marciapiedi.
## Uso: Godot.exe --headless --path <progetto> res://tools/controlla_terreno.tscn -- --level=riviera [--largo=7.5]
func _ready() -> void:
	var livello := "riviera"; var largo := -1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
		if a.begins_with("--largo="): largo = float(a.substr(8))
	var t: Mountain = Main.make_level(livello)
	add_child(t)
	var passi := t.build_steps()
	for i in 2: (passi[i][1] as Callable).call()
	if t.has_method("_centri_templi"): t.call("_centri_templi")
	if largo < 0.0: largo = t.rail_offset
	var sopra := 0; var peggio := -INF; var sotto := 0; var tratti := []; var dentro := false
	for k in t.pts.size():
		var r: Vector3 = t._right(k); var mx := -INF; var mn := INF
		for j in 9:
			var o := lerpf(-largo, largo, j / 8.0)
			var q: Vector3 = t.pts[k] + r * o
			var dh := t.ground_height(q.x, q.z) - t.pts[k].y
			mx = maxf(mx, dh); mn = minf(mn, dh)
		if mx > 0.0: sopra += 1
		peggio = maxf(peggio, mx)
		if mn < -1.0:
			sotto += 1
			if not dentro: tratti.append([k, k, mn]); dentro = true
			tratti[-1][1] = k; tratti[-1][2] = minf(tratti[-1][2], mn)
		else: dentro = false
	print("[TERRENO] %s: punti %d, cella %.1f, terreno sopra la strada in %d punti (peggio %+.2f m), vuoto sotto in %d punti" % [livello, t.pts.size(), t.cella, sopra, peggio, sotto])
	for tr in tratti: print("  vuoto da k=%d a k=%d (%.2f..%.2f del giro), fino a %.1f m" % [tr[0], tr[1], float(tr[0]) / t.pts.size(), float(tr[1]) / t.pts.size(), tr[2]])
	get_tree().quit()
