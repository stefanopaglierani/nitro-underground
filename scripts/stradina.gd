extends RefCounted
## 9/12/2026: strade secondarie dei circuiti (tagli, stradine dei paesi) costruite su una linea qualunque, appoggiate
## sul terreno gia' sagomato: nastro d'asfalto con banchine di ghiaia, segnaletica bianca facoltativa, collisione a
## due facce. Dove la linea entra nell'asfalto del circuito non si disegna. Usata da Italian Lakes (il taglio sul
## lungolago e le stradine del paese); Alpine ha la sua copia (scripts/alpine.gd), fatta prima.

## Costruisce la strada lungo `linea` (punti ogni 2 m circa), larga 2 x `mezza` m. Con `mezzeria` disegna la riga
## tratteggiata in mezzo e le righe continue ai bordi (due corsie, una per senso). Torna il corpo della collisione.
static func costruisci(t: Mountain, linea: PackedVector3Array, mezza: float, nome: String, mezzeria := false, tinta := Color.WHITE) -> StaticBody3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bordo := SurfaceTool.new(); bordo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var righe := SurfaceTool.new(); righe.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := linea.size()
	var prima := []
	var lungo := 0.0
	for i in n:
		var c := linea[i]
		var avanti := linea[mini(i + 1, n - 1)] - linea[maxi(i - 1, 0)]
		avanti.y = 0.0
		var dx := Vector3(-avanti.z, 0, avanti.x).normalized()
		var d_strada := t._dist_strada_vera(c.x, c.z)
		if d_strada < t.road_half - 0.5:
			prima = []
			continue
		var y := c.y
		for o: float in [-mezza, 0.0, mezza]:
			y = maxf(y, t.ground_height(c.x + dx.x * o, c.z + dx.z * o) + 0.06)
		var kk := t.nearest(c)
		y = lerpf(t.pts[kk].y + 0.015, y, smoothstep(t.rail_offset, t.rail_offset + 8.0, d_strada))
		var su := Vector3(0, y - c.y, 0)
		var riga := [c + su - dx * mezza, c + su + dx * mezza]
		var erba := [riga[0] - dx * 0.9 + Vector3(0, -0.03, 0), riga[1] + dx * 0.9 + Vector3(0, -0.03, 0)]
		var mezzo := c + su + Vector3(0, 0.02, 0)
		if not prima.is_empty():
			var u0 := lungo / 6.0; var l0 := lungo; lungo += 2.0; var u1 := lungo / 6.0
			# tutte e due le facce: l'asfalto manga taglia il retro, e il verso dei triangoli cambia col verso della linea
			for v in [[prima[0][0], 0.0, u0], [prima[0][1], 1.0, u0], [riga[1], 1.0, u1], [prima[0][0], 0.0, u0], [riga[1], 1.0, u1], [riga[0], 0.0, u1],
					[prima[0][0], 0.0, u0], [riga[1], 1.0, u1], [prima[0][1], 1.0, u0], [prima[0][0], 0.0, u0], [riga[0], 0.0, u1], [riga[1], 1.0, u1]]:
				st.set_normal(Vector3.UP); st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
			for lato in 2:
				var a0: Vector3 = prima[0][lato]; var a1: Vector3 = riga[lato]; var b0: Vector3 = prima[1][lato]; var b1: Vector3 = erba[lato]
				for v in [a0, b0, b1, a0, b1, a1, a0, b1, b0, a0, a1, b1]:   # due versi: lo stile B2 rifa' il materiale a una faccia
					bordo.set_normal(Vector3.UP); bordo.add_vertex(v)
			if mezzeria:
				var dx0: Vector3 = prima[3]
				# bordi continui (larghi 15 cm, 25 cm dentro l'asfalto)
				for s: float in [-1.0, 1.0]:
					_riga(righe, prima[2] + dx0 * s * (mezza - 0.25), mezzo + dx * s * (mezza - 0.25), dx0, dx, 0.15)
				# mezzeria tratteggiata: 3 m si', 3 m no
				if fmod(l0, 6.0) < 2.9:
					_riga(righe, prima[2], mezzo, dx0, dx, 0.15)
		prima = [riga, erba, mezzo, dx]
	var asfalto := materiale_asfalto(tinta)
	var mesh := st.commit()
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = asfalto
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.name = nome
	t.add_child(mi)
	var ghiaia := CarModel.mat(Color(0.36, 0.33, 0.27), Color.BLACK, 0.0, 0.0, 1.0)
	ghiaia.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bm := MeshInstance3D.new(); bm.mesh = bordo.commit(); bm.material_override = ghiaia
	bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bm.name = nome + "Banchina"
	t.add_child(bm)
	if mezzeria:
		var bianco := CarModel.mat(Color(0.92, 0.92, 0.88), Color.BLACK, 0.0, 0.0, 0.6)
		var rm := MeshInstance3D.new(); rm.mesh = righe.commit(); rm.material_override = bianco
		rm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rm.name = nome + "Righe"
		t.add_child(rm)
	var corpo := StaticBody3D.new(); corpo.name = "Collisione" + nome; t.add_child(corpo)
	if mesh.get_surface_count() > 0:
		var forma := mesh.create_trimesh_shape(); forma.backface_collision = true
		var col := CollisionShape3D.new(); col.shape = forma; corpo.add_child(col)
	# Segnaposto senza urti (strato 0): Roadside li vede come "occupato" e non ci pianta niente sopra.
	var posto := StaticBody3D.new(); posto.name = "Segnaposto" + nome; posto.collision_layer = 0; posto.collision_mask = 0
	t.add_child(posto)
	for i in range(0, n - 4, 4):
		var a := linea[i]; var b := linea[i + 4]
		var dir := Vector3(b.x - a.x, 0, b.z - a.z)
		if dir.length() < 0.1: continue
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3((mezza + 2.5) * 2.0, 1.0, 8.0)
		cs.shape = bx
		cs.transform = Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP), (a + b) / 2.0)
		posto.add_child(cs)
	return corpo


## L'asfalto "manga" della strada del circuito (arte/stile/asfalto_manga.tres), senza le righe del Road Generator
## (la texture delle righe e' un grigio uniforme): stessa grana, stesso colore, stessa luce a fasce.
static func materiale_asfalto(tinta := Color.WHITE) -> ShaderMaterial:
	var m := (load("res://arte/stile/asfalto_manga.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	var img := Image.create(4, 4, false, Image.FORMAT_RGB8); img.fill(Color(0.1, 0.1, 0.1))
	m.set_shader_parameter("linee", ImageTexture.create_from_image(img))
	var c: Color = m.get_shader_parameter("colore_asfalto")
	m.set_shader_parameter("colore_asfalto", Color(c.r * tinta.r, c.g * tinta.g, c.b * tinta.b))
	return m


static func _riga(st: SurfaceTool, a: Vector3, b: Vector3, dxa: Vector3, dxb: Vector3, largo: float) -> void:
	var h := largo / 2.0
	# due versi: lo stile B2 rifa' il materiale bianco a una faccia, e il verso cambia col verso della linea
	for v in [a - dxa * h, a + dxa * h, b + dxb * h, a - dxa * h, b + dxb * h, b - dxb * h,
			a - dxa * h, b + dxb * h, a + dxa * h, a - dxa * h, b - dxb * h, b + dxb * h]:
		st.set_normal(Vector3.UP); st.add_vertex(v)


## Il guardrail del circuito con le aperture dove `salta.call(k, lato)` e' vero. Alle aperture non finisce di testa:
## negli ultimi 16 m prima e dopo si allarga verso l'esterno fino a 2,5 m (terminale svasato), cosi' un'auto che lo
## tocca scivola via invece di incastrarsi.
static func guardrail_svasati(t: Mountain, salta: Callable) -> void:
	var steel := CarModel.mat(Color(0.72, 0.74, 0.76), Color.BLACK, 0.0, 0.85, 0.35)
	var n := t.pts.size()
	var sections := []
	for side: float in [-1.0, 1.0]:
		var saltati := PackedInt32Array()
		for k in range(0, n, 2):
			if salta.call(k, side): saltati.append(k)
		var fuori := func(e: int) -> float:
			var vicino := 99
			for s in saltati:
				var d := absi(e - s); d = mini(d, n - d)
				vicino = mini(vicino, d)
			return 2.5 * pow(1.0 - vicino / 8.0, 2.0) if vicino <= 8 else 0.0
		for k in range(0, n, 2):
			if saltati.has(k): continue
			var k2 := t._k(k + 2)
			if k2 == k: continue
			sections.append([t.pts[k] + t._right(k) * side * (t.rail_offset + fuori.call(k)), t.pts[k2] + t._right(k2) * side * (t.rail_offset + fuori.call(k2))])
	var rails := GuardRails.new()
	t.add_child(rails)
	rails.build(sections, steel)
