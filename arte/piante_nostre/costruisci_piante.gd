extends SceneTree
## PIANTE NOSTRE (29/11/2026) - geometria costruita da zero con SurfaceTool, texture di disegna_texture_piante.py.
## Sostituiscono le piante di prova (arte/stile/pronti, fatte con modelli scaricati: licenza incerta).
## Salva arte/piante_nostre/<specie>.tscn (MeshInstance3D con le superfici e i materiali toon dello stile B2):
## palma, albero, cespuglio, felce, roccia. Stessa scala delle vecchie (palma ~9,5 m).
## Uso: Godot_console.exe --headless --path <Isola-Tropicale> -s res://arte/piante_nostre/costruisci_piante.gd
const TEX := "res://arte/piante_nostre/texture/"
var rng := RandomNumberGenerator.new()

func _initialize():
	if _solo(): quit(); return
	rng.seed = 2911
	_salva("palma", _palma())
	_salva("albero", _albero())
	_salva("cespuglio", _cespuglio())
	_salva("felce", _felce())
	_salva("roccia", _roccia())
	_salva("pino", _pino())
	print("[PIANTE] 5 piante nostre salvate in res://arte/piante_nostre/")
	quit()

## Nitro-Races 4/12/2026: "-- --solo=abete_neve,betulla_neve" ricostruisce solo quelle (le altre restano come sono)
const SOLO := {"abete_neve": "_abete_neve", "betulla_neve": "_betulla_neve", "catasta": "_catasta",
	"neem": "_neem", "banyan": "_banyan", "tempietto": "_tempietto", "serbatoio": "_serbatoio",
	"abete_alpino": "_abete_alpino", "larice": "_larice", "fiori": "_fiori", "fontana": "_fontana", "staccionata": "_staccionata",
	"cipresso": "_cipresso", "ulivo": "_ulivo", "oleandro": "_oleandro", "limone_vaso": "_limone_vaso", "barca": "_barca",
	"pontile": "_pontile", "lampione": "_lampione",
	"abete_nero": "_abete_nero", "faggio": "_faggio", "cartello_autobahn": "_cartello_autobahn", "paletto": "_paletto",
	"barriera_antirumore": "_barriera_antirumore",
	"pino_domestico": "_pino_domestico", "lavanda": "_lavanda", "muretto": "_muretto",
	"ginestrone": "_ginestrone", "frassino": "_frassino", "siepe": "_siepe", "muretto_grigio": "_muretto_grigio",
	"pecora": "_pecora", "balla_fieno": "_balla_fieno",
	"partenone": "_partenone", "colonna_rovina": "_colonna_rovina",
	"torii": "_torii", "lanterna_pietra": "_lanterna_pietra", "ciliegio": "_ciliegio", "pagoda": "_pagoda",
	"eucalipto": "_eucalipto", "opera_house": "_opera_house", "torre_dubai": "_torre_dubai"}
func _solo() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--solo="):
			rng.seed = 412
			for nome in a.substr(7).split(","):
				_salva(nome, call(SOLO[nome]))
			return true
	return false

# ---------------------------------------------------------------- materiali
func _mat_tronco(tex: String, col := Color.WHITE) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://arte/shader/toon.gdshader")
	m.set_shader_parameter("colore", col); m.set_shader_parameter("lucido", 0.0)
	if tex != "":
		m.set_shader_parameter("usa_tex", true); m.set_shader_parameter("tex_albedo", load(TEX + tex))
	return m

func _mat_foglie(tex: String, ritaglio := 0.4) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://arte/shader/toon_foglie.gdshader")
	m.set_shader_parameter("colore", Color.WHITE); m.set_shader_parameter("tex_albedo", load(TEX + tex))
	m.set_shader_parameter("ritaglio", ritaglio)
	return m

# ---------------------------------------------------------------- pezzi
## tubo lungo una polilinea, raggi per punto, `lati` lati, v ripetuta ogni `metri_v` m
func _tubo(st: SurfaceTool, pts: Array, raggi: Array, lati := 7, metri_v := 1.0):
	var v_acc := 0.0
	var anelli := []
	for i in pts.size():
		var a: Vector3 = pts[maxi(i - 1, 0)]; var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var dir := (b - a).normalized()
		var x := dir.cross(Vector3.FORWARD if absf(dir.y) > 0.9 else Vector3.UP).normalized(); var z := dir.cross(x).normalized()
		if i > 0: v_acc += (pts[i] - pts[i - 1]).length() / metri_v
		var anello := []
		for k in lati + 1:
			var ang := TAU * k / lati
			var n := x * cos(ang) + z * sin(ang)
			anello.append([pts[i] + n * float(raggi[i]), n, Vector2(float(k) / lati, v_acc)])
		anelli.append(anello)
	for i in anelli.size() - 1:
		for k in lati:
			var q := [anelli[i][k], anelli[i][k + 1], anelli[i + 1][k + 1], anelli[i + 1][k]]
			for t in [[0, 1, 2], [0, 2, 3]]:
				for j in t:
					st.set_normal(q[j][1]); st.set_uv(q[j][2]); st.add_vertex(q[j][0])

## nastro (fronda) lungo una polilinea: larghezze per punto, piegato a V (piega = quanto scende il bordo), v 1 -> 0
func _nastro(st: SurfaceTool, pts: Array, larg: Array, laterale: Vector3, piega := 0.15):
	var n := pts.size()
	for i in n - 1:
		var righe := []
		for ii in [i, i + 1]:
			var p: Vector3 = pts[ii]; var w: float = larg[ii]; var v := 1.0 - float(ii) / (n - 1)
			var giu := Vector3.DOWN * w * piega
			righe.append([[p - laterale * w + giu, Vector2(0, v)], [p, Vector2(0.5, v)], [p + laterale * w + giu, Vector2(1, v)]])
		for s in 2:
			var q := [righe[0][s], righe[0][s + 1], righe[1][s + 1], righe[1][s]]
			var e1: Vector3 = q[1][0] - q[0][0]; var e2: Vector3 = q[3][0] - q[0][0]
			var nor: Vector3 = e1.cross(e2).normalized()
			if nor.y < 0: nor = -nor
			nor = (nor + Vector3.UP * 0.6).normalized()
			for t in [[0, 1, 2], [0, 2, 3]]:
				for j in t:
					st.set_normal(nor); st.set_uv(q[j][1]); st.add_vertex(q[j][0])

## carta quadrata (per chiome e cespugli): centro, lato, rotazione attorno a Y, inclinazione; normale verso fuori
func _carta(st: SurfaceTool, c: Vector3, lato: float, rot: float, incl: float, centro_pianta: Vector3):
	var b := Basis(Vector3.UP, rot) * Basis(Vector3.RIGHT, incl)
	var x := b.x * lato / 2; var y := b.y * lato / 2
	var v := [c - x - y, c + x - y, c + x + y, c - x + y]
	var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	for t in [[0, 1, 2], [0, 2, 3]]:
		for j in t:
			var pv: Vector3 = v[j]
			var nor: Vector3 = (pv - centro_pianta + Vector3.UP * 0.8).normalized()
			st.set_normal(nor); st.set_uv(uv[j]); st.add_vertex(v[j])

func _sfera(st: SurfaceTool, c: Vector3, r: float, scala := Vector3.ONE, rumore := 0.0, seg := 8):
	for i in seg:
		for k in seg * 2:
			var q := []
			for d in [[0, 0], [0, 1], [1, 1], [1, 0]]:
				var th := PI * float(i + d[0]) / seg; var ph := TAU * float(k + d[1]) / (seg * 2)
				var n := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				var rr := r * (1.0 + rumore * (sin(ph * 3.0 + th * 2.0) * 0.5 + sin(ph * 7.0 - th * 5.0) * 0.3 + cos(th * 9.0) * 0.2))
				q.append([c + n * rr * scala, n, Vector2(ph / TAU * 2.0, th / PI)])
			for t in [[0, 1, 2], [0, 2, 3]]:
				for j in t:
					st.set_normal(q[j][1]); st.set_uv(q[j][2]); st.add_vertex(q[j][0])

# ---------------------------------------------------------------- specie
func _palma() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	# tronco curvo: inclinato e poi raddrizzato, 9 m
	var pts := []; var raggi := []
	for i in 13:
		var t := i / 12.0
		pts.append(Vector3(1.1 * t * t - 0.2 * t, 9.0 * t, 0.25 * t * t)); raggi.append(lerpf(0.26, 0.15, t))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, pts, raggi, 8, 1.2)
	# noci di cocco sotto la chioma
	var cima: Vector3 = pts.back()
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		_sfera(st, cima + Vector3(cos(a) * 0.28, -0.35, sin(a) * 0.28), 0.16, Vector3.ONE, 0.0, 5)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_palma.png"))
	# chioma: 11 fronde arcuate
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 12:
		var az := TAU * k / 12.0 + rng.randf_range(-0.15, 0.15)
		var d := Vector3(cos(az), 0, sin(az)); var lat := Vector3.UP.cross(d).normalized()
		var su := rng.randf_range(0.6, 1.3); var L := rng.randf_range(3.0, 3.6)
		var fp := []; var fl := []
		for i in 9:
			var t := i / 8.0
			fp.append(cima + d * L * t + Vector3.UP * (su * t * 1.6 - 2.0 * t * t)); fl.append(0.8 * sin(PI * minf(t * 1.05 + 0.1, 1.0)) + 0.06)
		_nastro(st, fp, fl, lat, 0.25)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("fronda_palma.png", 0.45))
	return mesh

func _albero() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.1, 1.5, 0), Vector3(0.05, 3.2, 0.1)], [0.32, 0.26, 0.2], 7, 1.0)
	var grappoli := [Vector3(0, 7.2, 0)]
	for k in 4:
		var a := TAU * k / 4.0 + 0.5
		var fine := Vector3(cos(a) * 2.2, rng.randf_range(4.8, 6.2), sin(a) * 2.2)
		_tubo(st, [Vector3(0.05, 3.0, 0.1), Vector3(0.05, 3.0, 0.1).lerp(fine, 0.5) + Vector3.UP * 0.4, fine], [0.17, 0.12, 0.07], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.6)
	_tubo(st, [Vector3(0.05, 3.0, 0.1), Vector3(0, 5.5, 0), Vector3(0, 6.8, 0)], [0.16, 0.11, 0.07], 5, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 5.8, 0)
	for g in grappoli:
		for k in 3: _carta(st, g, 2.8, PI * k / 3.0 + rng.randf(), rng.randf_range(-0.25, 0.25), centro)
		_carta(st, g + Vector3.UP * 0.5, 2.6, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_albero.png", 0.4))
	return mesh

func _cespuglio() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 0.3, 0)
	for k in 5: _carta(st, Vector3(rng.randf_range(-0.2, 0.2), 0.7, rng.randf_range(-0.2, 0.2)), 1.7, PI * k / 5.0, rng.randf_range(-0.2, 0.2), centro)
	_carta(st, Vector3(0, 1.1, 0), 1.5, 0.3, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("cespuglio.png", 0.45))
	return mesh

func _felce() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 12:
		var az := TAU * k / 12.0 + rng.randf_range(-0.2, 0.2)
		var d := Vector3(cos(az), 0, sin(az)); var lat := Vector3.UP.cross(d).normalized()
		var L := rng.randf_range(0.9, 1.25); var su := rng.randf_range(0.9, 1.4)
		var fp := []; var fl := []
		for i in 7:
			var t := i / 6.0
			fp.append(Vector3.UP * 0.05 + d * L * t + Vector3.UP * (su * t - 1.1 * t * t)); fl.append(0.16 * (1.0 - t * 0.8) + 0.02)
		_nastro(st, fp, fl, lat, 0.1)
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("felce.png", 0.45))
	return mesh

func _roccia() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3(0, 0.25, 0), 0.8, Vector3(1.0, 0.65, 0.85), 0.18, 7)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png"))
	return mesh

## pino (4/12/2026, per i circuiti di montagna): tronco dritto di 11 m e sei palchi di rami a cono, dal largo in basso
## allo stretto in cima; la chioma usa la stessa texture del cespuglio, scurita verso il verde abete.
func _pino() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 5.0, 0), Vector3(0, 11.0, 0)], [0.3, 0.22, 0.06], 7, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.75, 0.62, 0.5)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 6:
		var y := 2.4 + k * 1.55; var r := lerpf(3.0, 0.9, k / 5.0); var h := 2.6
		var lati := 10
		for i in lati:
			var a0 := TAU * i / lati + k * 0.3; var a1 := TAU * (i + 1) / lati + k * 0.3
			var b0 := Vector3(cos(a0) * r, y, sin(a0) * r); var b1 := Vector3(cos(a1) * r, y, sin(a1) * r)
			var cima := Vector3(0, y + h, 0)
			var n0 := Vector3(cos(a0), 0.7, sin(a0)).normalized(); var n1 := Vector3(cos(a1), 0.7, sin(a1)).normalized()
			for v in [[b0, n0, Vector2(0, 1)], [cima, Vector3.UP, Vector2(0.5, 0)], [b1, n1, Vector2(1, 1)]]:
				st.set_normal(v[1]); st.set_uv(v[2]); st.add_vertex(v[0])
	st.commit(mesh)
	var m := _mat_foglie("cespuglio.png", 0.05); m.set_shader_parameter("colore", Color(0.55, 0.78, 0.55))
	mesh.surface_set_material(1, m)
	return mesh

# ---------------------------------------------------------------- kit Rally Finland (Nitro-Races, 4/12/2026)
## abete innevato: tronco dritto di 12 m e sette palchi a cono; ogni palco ha la neve sopra e la frangia di punte
## sotto (tutto nella texture abete_neve.png: v = 0 in punta, 1 sul bordo del palco)
func _abete_neve() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 5.0, 0), Vector3(0, 12.0, 0)], [0.32, 0.24, 0.06], 7, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.7, 0.58, 0.48)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 8:
		var t := k / 7.0
		var y := 1.6 + k * 1.4; var r := lerpf(3.3, 0.55, t); var h := lerpf(2.7, 1.9, t)
		var lati := 11
		var giro := rng.randf() * TAU
		for i in lati:
			var a0 := TAU * i / lati + giro; var a1 := TAU * (i + 1) / lati + giro
			var r0 := r * rng.randf_range(0.9, 1.08); var r1 := r * rng.randf_range(0.9, 1.08)
			var b0 := Vector3(cos(a0) * r0, y - 0.25, sin(a0) * r0); var b1 := Vector3(cos(a1) * r1, y - 0.25, sin(a1) * r1)
			var cima := Vector3(0, y + h, 0)
			var n0 := Vector3(cos(a0), 0.9, sin(a0)).normalized(); var n1 := Vector3(cos(a1), 0.9, sin(a1)).normalized()
			for v in [[b0, n0, Vector2(0, 1)], [cima, Vector3.UP, Vector2(0.5, 0)], [b1, n1, Vector2(1, 1)]]:
				st.set_normal(v[1]); st.set_uv(v[2]); st.add_vertex(v[0])
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("abete_neve.png", 0.45))
	return mesh

## betulla d'inverno: tronco bianco a strisce nere, qualche ramo, chioma di rametti spogli con fiocchi di neve
func _betulla_neve() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tronco := [Vector3.ZERO, Vector3(0.15, 3.0, 0.05), Vector3(0.1, 6.5, -0.1), Vector3(0.3, 10.0, 0)]
	_tubo(st, tronco, [0.24, 0.19, 0.13, 0.05], 7, 1.6)
	for k in 4:
		var a := TAU * k / 4.0 + 0.7
		var da := Vector3(0.12, rng.randf_range(4.0, 7.0), 0)
		var fine := da + Vector3(cos(a) * 1.8, rng.randf_range(1.5, 2.4), sin(a) * 1.8)
		_tubo(st, [da, da.lerp(fine, 0.5) + Vector3.UP * 0.2, fine], [0.09, 0.06, 0.03], 5, 1.6)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_betulla.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 7.0, 0)
	for k in 4: _carta(st, Vector3(0.1, 6.8, 0), 6.6, PI * k / 4.0 + rng.randf_range(-0.1, 0.1), rng.randf_range(-0.12, 0.12), centro)
	for k in 2: _carta(st, Vector3(0.2, 8.6, 0), 4.0, PI * k / 2.0 + 0.4, 0.0, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("rametti_betulla.png", 0.5))
	return mesh

## quadrilatero piatto (per scatole): angoli in ordine, UV = coordinate nel piano / metri_uv
func _quad(st: SurfaceTool, v: Array, nor: Vector3, uv: Array):
	for t in [[0, 1, 2], [0, 2, 3]]:
		for j in t:
			st.set_normal(nor); st.set_uv(uv[j]); st.add_vertex(v[j])

## catasta di legna (2,4 x 1,1 x 0,9 m): testate dei ciocchi sui lati lunghi, corteccia sui fianchi, neve sopra
func _catasta() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var L := 1.2; var H := 1.1; var P := 0.45; var m := 1.28   # mezze misure; la texture delle testate = 1,28 m
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: float in [1.0, -1.0]:
		var z := P * s
		var v := [Vector3(-L * s, 0, z), Vector3(L * s, 0, z), Vector3(L * s, H, z), Vector3(-L * s, H, z)]
		_quad(st, v, Vector3(0, 0, s), [Vector2(0, H / m), Vector2(2 * L / m, H / m), Vector2(2 * L / m, 0), Vector2(0, 0)])
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("catasta_testate.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: float in [1.0, -1.0]:
		var x := L * s
		var v := [Vector3(x, 0, P * s), Vector3(x, 0, -P * s), Vector3(x, H, -P * s), Vector3(x, H, P * s)]
		_quad(st, v, Vector3(s, 0, 0), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("catasta_lato.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3(0, H - 0.02, 0), 1.0, Vector3(L + 0.08, 0.22, P + 0.08), 0.12, 6)
	_quad(st, [Vector3(-L, H + 0.01, -P), Vector3(L, H + 0.01, -P), Vector3(L, H + 0.01, P), Vector3(-L, H + 0.01, P)], Vector3.UP, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	st.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(0.93, 0.95, 0.98)))
	return mesh

# ---------------------------------------------------------------- kit New Delhi (Nitro-Races, 4/12/2026)
## neem: tronco corto e storto, chioma tonda e fitta di foglioline (alto circa 9 m)
func _neem() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.25, 1.6, 0.1), Vector3(0.1, 3.0, -0.1)], [0.36, 0.3, 0.24], 7, 1.0)
	var grappoli := [Vector3(0, 7.0, 0)]
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		var fine := Vector3(cos(a) * 2.6, rng.randf_range(4.6, 6.0), sin(a) * 2.6)
		_tubo(st, [Vector3(0.1, 2.8, -0.1), Vector3(0.1, 2.8, -0.1).lerp(fine, 0.5) + Vector3.UP * 0.5, fine], [0.18, 0.12, 0.07], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.5)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.62, 0.56, 0.5)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 5.6, 0)
	for g in grappoli:
		for k in 3: _carta(st, g, 3.2, PI * k / 3.0 + rng.randf(), rng.randf_range(-0.25, 0.25), centro)
		_carta(st, g + Vector3.UP * 0.4, 3.0, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_neem.png", 0.4))
	return mesh

## banyan (ficus del Bengala): tronco grosso, rami larghi quasi orizzontali, radici aeree che scendono, chioma larga
func _banyan() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 2.0, 0), Vector3(0, 3.6, 0)], [0.9, 0.7, 0.55], 9, 1.2)
	var grappoli := [Vector3(0, 7.4, 0)]
	for k in 6:
		var a := TAU * k / 6.0 + rng.randf_range(-0.2, 0.2)
		var d := Vector3(cos(a), 0, sin(a))
		var fine := d * rng.randf_range(4.2, 5.2) + Vector3.UP * rng.randf_range(5.0, 6.0)
		_tubo(st, [Vector3(0, 3.4, 0), d * 2.2 + Vector3.UP * 4.6, fine], [0.32, 0.2, 0.1], 6, 1.2)
		grappoli.append(fine + Vector3.UP * 0.6)
		grappoli.append(d * 2.6 + Vector3.UP * 6.4)
		# due radici aeree che scendono dal ramo fino a terra
		for j in 2:
			var da := (d * 2.2 + Vector3.UP * 4.6).lerp(fine, 0.35 + 0.4 * j)
			_tubo(st, [da, Vector3(da.x, da.y * 0.5, da.z), Vector3(da.x, -0.1, da.z)], [0.05, 0.06, 0.09], 4, 1.2)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.72, 0.66, 0.58)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 6.0, 0)
	for g in grappoli:
		for k in 2: _carta(st, g, 3.6, PI * k / 2.0 + rng.randf(), rng.randf_range(-0.2, 0.2), centro)
		_carta(st, g + Vector3.UP * 0.4, 3.4, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_banyan.png", 0.4))
	return mesh

## tempietto di quartiere: base bianca a gradini, cella, torre (shikhara) a spicchi color zafferano, pinnacolo dorato
## e bandierina. Niente scritte. Alto circa 7 m.
func _tempietto() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:   # gradini e cella: prismi a 4 lati (tubi a 4 lati ruotati di 45 gradi = quadrati)
		var r := 2.4 - k * 0.35
		_tubo(st, [Vector3(0, k * 0.3, 0), Vector3(0, k * 0.3 + 0.3, 0)], [r, r], 4, 1.0)
	_tubo(st, [Vector3(0, 0.9, 0), Vector3(0, 3.0, 0)], [1.45, 1.45], 4, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.94, 0.92, 0.86)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []; var raggi := []
	for i in 9:
		var t := i / 8.0
		pts.append(Vector3(0, 3.0 + t * 3.6, 0)); raggi.append(1.5 * (1.0 - t * t * 0.85) * (1.0 if i % 2 == 0 else 0.93))
	_tubo(st, pts, raggi, 8, 0.6)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.95, 0.55, 0.18)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3(0, 6.75, 0), 0.32, Vector3(1, 0.8, 1), 0.0, 6)
	_tubo(st, [Vector3(0, 6.9, 0), Vector3(0, 7.9, 0)], [0.03, 0.03], 4, 1.0)
	var bandiera := [Vector3(0, 7.9, 0), Vector3(0.9, 7.65, 0), Vector3(0, 7.4, 0)]
	for v in [bandiera, [bandiera[0], bandiera[2], bandiera[1]]]:
		for p in v:
			st.set_normal(Vector3.BACK); st.set_uv(Vector2.ZERO); st.add_vertex(p)
	st.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(1.0, 0.72, 0.2)))
	return mesh

## serbatoio dell'acqua sul tetto: cilindro nero a coste con coperchio (1 m di diametro, 1,2 m)
func _serbatoio() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []; var raggi := []
	for i in 7:
		pts.append(Vector3(0, i * 0.18, 0)); raggi.append(0.5 if i % 2 == 0 else 0.46)
	pts.append(Vector3(0, 1.2, 0)); raggi.append(0.3)
	pts.append(Vector3(0, 1.26, 0)); raggi.append(0.02)
	_tubo(st, pts, raggi, 10, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.16, 0.16, 0.17)))
	return mesh

# ---------------------------------------------------------------- kit Alpine Circuit (Nitro-Races, 4/12/2026)
## scatola: centro della base, mezze misure; UV in metri (per le texture ripetibili)
func _scatola(st: SurfaceTool, c: Vector3, m: Vector3):
	var x := m.x; var y := m.y * 2.0; var z := m.z
	var b := c
	_quad(st, [b + Vector3(-x, 0, z), b + Vector3(x, 0, z), b + Vector3(x, y, z), b + Vector3(-x, y, z)], Vector3.BACK, [Vector2(0, y), Vector2(2 * x, y), Vector2(2 * x, 0), Vector2.ZERO])
	_quad(st, [b + Vector3(x, 0, -z), b + Vector3(-x, 0, -z), b + Vector3(-x, y, -z), b + Vector3(x, y, -z)], Vector3.FORWARD, [Vector2(0, y), Vector2(2 * x, y), Vector2(2 * x, 0), Vector2.ZERO])
	_quad(st, [b + Vector3(x, 0, z), b + Vector3(x, 0, -z), b + Vector3(x, y, -z), b + Vector3(x, y, z)], Vector3.RIGHT, [Vector2(0, y), Vector2(2 * z, y), Vector2(2 * z, 0), Vector2.ZERO])
	_quad(st, [b + Vector3(-x, 0, -z), b + Vector3(-x, 0, z), b + Vector3(-x, y, z), b + Vector3(-x, y, -z)], Vector3.LEFT, [Vector2(0, y), Vector2(2 * z, y), Vector2(2 * z, 0), Vector2.ZERO])
	_quad(st, [b + Vector3(-x, y, z), b + Vector3(x, y, z), b + Vector3(x, y, -z), b + Vector3(-x, y, -z)], Vector3.UP, [Vector2(0, 2 * z), Vector2(2 * x, 2 * z), Vector2(2 * x, 0), Vector2.ZERO])

## conifera a palchi (abete rosso alpino, larice): come l'abete innevato ma con la texture del palco data
func _conifera(alto: float, palchi: int, raggio: float, tex: String, ritaglio: float, tronco_col: Color) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, alto * 0.4, 0), Vector3(0, alto, 0)], [0.32, 0.24, 0.05], 7, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", tronco_col))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var passo := (alto - 2.6) / palchi
	for k in palchi:
		var t := k / float(palchi - 1)
		var y := 1.4 + k * passo; var r := lerpf(raggio, 0.5, t); var h := lerpf(2.8, 1.8, t)
		var lati := 11
		var giro := rng.randf() * TAU
		for i in lati:
			var a0 := TAU * i / lati + giro; var a1 := TAU * (i + 1) / lati + giro
			var r0 := r * rng.randf_range(0.88, 1.1); var r1 := r * rng.randf_range(0.88, 1.1)
			var b0 := Vector3(cos(a0) * r0, y - 0.3, sin(a0) * r0); var b1 := Vector3(cos(a1) * r1, y - 0.3, sin(a1) * r1)
			var cima := Vector3(0, y + h, 0)
			var n0 := Vector3(cos(a0), 0.8, sin(a0)).normalized(); var n1 := Vector3(cos(a1), 0.8, sin(a1)).normalized()
			for v in [[b0, n0, Vector2(0, 1)], [cima, Vector3.UP, Vector2(0.5, 0)], [b1, n1, Vector2(1, 1)]]:
				st.set_normal(v[1]); st.set_uv(v[2]); st.add_vertex(v[0])
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie(tex, ritaglio))
	return mesh

## abete rosso delle Alpi: alto e scuro (14 m, nove palchi)
func _abete_alpino() -> ArrayMesh:
	return _conifera(14.0, 9, 3.2, "abete_alpino.png", 0.45, Color(0.66, 0.54, 0.44))

## larice: chioma verde chiaro e leggera, rada (si vede attraverso), tronco rossiccio
func _larice() -> ArrayMesh:
	return _conifera(13.0, 8, 3.0, "larice.png", 0.5, Color(0.8, 0.56, 0.42))

## ciuffo di prato fiorito (3 x 3 m, alto mezzo metro): carte verticali incrociate
func _fiori() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var c := Vector3(rng.randf_range(-1.2, 1.2), 0.25, rng.randf_range(-1.2, 1.2))
		var a := rng.randf() * PI
		var x := Vector3(cos(a), 0, sin(a)) * 0.6
		_quad(st, [c - x - Vector3.UP * 0.25, c + x - Vector3.UP * 0.25, c + x + Vector3.UP * 0.25, c - x + Vector3.UP * 0.25], Vector3.UP, [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("fiori.png", 0.5))
	return mesh

## fontana di paese: vasca di pietra con l'acqua, colonnina col cannello (2,4 x 1 m, alta 1,6 m)
func _fontana() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0, 0), Vector3(1.2, 0.35, 0.5))
	_scatola(st, Vector3(-1.05, 0.7, 0), Vector3(0.15, 0.45, 0.25))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.66, 0.64, 0.6)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(st, [Vector3(-1.08, 0.72, 0.42), Vector3(1.08, 0.72, 0.42), Vector3(1.08, 0.72, -0.42), Vector3(-1.08, 0.72, -0.42)], Vector3.UP, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	_tubo(st, [Vector3(-0.9, 1.35, 0), Vector3(-0.6, 1.3, 0)], [0.03, 0.03], 5, 1.0)
	_tubo(st, [Vector3(-0.6, 1.3, 0), Vector3(-0.55, 0.72, 0)], [0.02, 0.05], 5, 1.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.45, 0.66, 0.82)))
	return mesh

## staccionata alpina di legno: 4 m, pali ogni 2 m e due correnti (alta 1,1 m)
func _staccionata() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-2.0, 0.0, 2.0]:
		_tubo(st, [Vector3(x, 0, 0), Vector3(x, 1.1, 0)], [0.07, 0.06], 5, 1.0)
	for y in [0.45, 0.9]:
		_tubo(st, [Vector3(-2.05, y, 0.05), Vector3(2.05, y + 0.04, 0.05)], [0.05, 0.05], 5, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.78, 0.66, 0.54)))
	return mesh

# ---------------------------------------------------------------- kit Italian Lakes (Nitro-Races, 4/12/2026)
## cipresso: fuso stretto e alto (11 m) verde scuro, con ciuffi sulla superficie
func _cipresso() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 1.2, 0)], [0.22, 0.2], 6, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []; var raggi := []
	for i in 12:
		var t := i / 11.0
		pts.append(Vector3(0, 0.8 + t * 10.2, 0)); raggi.append(1.05 * sin(PI * pow(t, 0.75)) + 0.04)
	_tubo(st, pts, raggi, 9, 2.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.2, 0.4, 0.25)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 5.5, 0)
	for k in 10:
		var y := 1.6 + k * 0.9; var t := (y - 0.8) / 10.2; var rr := 1.05 * sin(PI * pow(t, 0.75))
		var a := rng.randf() * TAU
		_carta(st, Vector3(cos(a) * rr * 0.7, y, sin(a) * rr * 0.7), 1.4, a + PI / 2, 0.0, centro)
		_carta(st, Vector3(cos(a + PI) * rr * 0.7, y + 0.4, sin(a + PI) * rr * 0.7), 1.4, a - PI / 2, 0.0, centro)
	st.commit(mesh); mesh.surface_set_material(2, _mat_foglie("chioma_cipresso.png", 0.45))
	return mesh

## ulivo: tronco basso, contorto e grosso, rami aperti, chioma argentata a ciuffi (6 m)
func _ulivo() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.3, 0.8, 0.1), Vector3(-0.1, 1.5, 0.2), Vector3(0.1, 2.0, 0)], [0.42, 0.34, 0.3, 0.24], 7, 0.8)
	var grappoli := [Vector3(0, 4.8, 0)]
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var fine := Vector3(cos(a) * 2.2, rng.randf_range(3.4, 4.4), sin(a) * 2.2)
		_tubo(st, [Vector3(0.1, 1.9, 0), Vector3(0.1, 1.9, 0).lerp(fine, 0.5) + Vector3(0.2, 0.2, -0.1), fine], [0.18, 0.11, 0.06], 5, 0.8)
		grappoli.append(fine + Vector3.UP * 0.4)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.78, 0.74, 0.66)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 3.8, 0)
	for g in grappoli:
		for k in 3: _carta(st, g, 2.4, PI * k / 3.0 + rng.randf(), rng.randf_range(-0.25, 0.25), centro)
		_carta(st, g + Vector3.UP * 0.3, 2.2, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_ulivo.png", 0.4))
	return mesh

## oleandro: cespuglione fiorito rosa e bianco (2,6 m)
func _oleandro() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 1.0, 0)
	for k in 6:
		var c := Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(1.2, 1.7), rng.randf_range(-0.5, 0.5))
		_carta(st, c, 2.4, PI * k / 6.0, rng.randf_range(-0.2, 0.2), centro)
	_carta(st, Vector3(0, 2.0, 0), 2.2, 0.5, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("chioma_oleandro.png", 0.42))
	return mesh

## limone in vaso di cotto (1,7 m): vaso a tronco di cono, fusto, chioma tonda coi limoni
func _limone_vaso() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 0.55, 0), Vector3(0, 0.62, 0)], [0.3, 0.42, 0.45], 10, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.76, 0.42, 0.28)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3(0, 0.55, 0), Vector3(0, 1.1, 0)], [0.05, 0.04], 5, 1.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("corteccia_albero.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 1.3, 0)
	for k in 3: _carta(st, Vector3(0, 1.3, 0), 1.0, PI * k / 3.0, 0.0, centro)
	_carta(st, Vector3(0, 1.45, 0), 0.9, 0.2, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(2, _mat_foglie("chioma_limone.png", 0.42))
	return mesh

## barca a remi di legno (4,5 m): scafo bianco a sezioni, bordo azzurro, fondo e panche di legno
func _barca() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var sezioni := []   # [z, mezza larghezza, altezza del bordo, profondita' della chiglia]
	for i in 9:
		var t := i / 8.0
		var w := 0.8 * pow(sin(PI * clampf(t * 0.92 + 0.04, 0.0, 1.0)), 0.7)
		sezioni.append([lerpf(-2.25, 2.25, t), w, 0.55 + 0.15 * absf(t - 0.5) * 2.0, 0.0])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a: Array = sezioni[i]; var b: Array = sezioni[i + 1]
		for s: float in [1.0, -1.0]:
			var q := [Vector3(0, 0, a[0]), Vector3(0, 0, b[0]), Vector3(b[1] * s, b[2], b[0]), Vector3(a[1] * s, a[2], a[0])]
			if s < 0: q = [q[1], q[0], q[3], q[2]]
			_quad(st, q, Vector3(s, -0.3, 0).normalized(), [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.95, 0.94, 0.9)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a: Array = sezioni[i]; var b: Array = sezioni[i + 1]
		for s: float in [1.0, -1.0]:
			var q := [Vector3(a[1] * s, a[2] - 0.12, a[0]), Vector3(b[1] * s, b[2] - 0.12, b[0]), Vector3(b[1] * s * 1.03, b[2] + 0.02, b[0]), Vector3(a[1] * s * 1.03, a[2] + 0.02, a[0])]
			if s < 0: q = [q[1], q[0], q[3], q[2]]
			_quad(st, q, Vector3(s, 0, 0), [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.22, 0.5, 0.7)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(st, [Vector3(-0.5, 0.2, 1.6), Vector3(0.5, 0.2, 1.6), Vector3(0.5, 0.2, -1.6), Vector3(-0.5, 0.2, -1.6)], Vector3.UP, [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for z in [-0.9, 0.5]:
		_scatola(st, Vector3(0, 0.4, z), Vector3(0.72, 0.03, 0.14))
	st.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(0.6, 0.42, 0.26)))
	return mesh

## pontile di legno: passerella di 12 x 2 m su pali, alta 1 m sull'acqua (in -z verso il lago)
func _pontile() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 24:
		var z := -0.25 - k * 0.5
		_scatola(st, Vector3(0, 0.95, z), Vector3(1.0 + rng.randf_range(-0.03, 0.03), 0.04, 0.23))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.62, 0.46, 0.3)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		for x in [-0.9, 0.9]:
			_tubo(st, [Vector3(x, -2.0, -0.4 - k * 2.8), Vector3(x, 1.3, -0.4 - k * 2.8)], [0.11, 0.1], 6, 1.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("corteccia_albero.png", Color(0.6, 0.5, 0.42)))
	return mesh

## lampione di ghisa del lungolago (4,2 m): base, palo scanalato, braccio a ricciolo e lanterna
func _lampione() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0, 0.5, 0), Vector3(0, 0.7, 0), Vector3(0, 3.5, 0), Vector3(0, 3.6, 0)], [0.2, 0.14, 0.08, 0.06, 0.09], 8, 1.0)
	var braccio := []
	for i in 7:
		var a := PI * i / 6.0
		braccio.append(Vector3(sin(a) * 0.35, 3.55 + (1.0 - cos(a)) * 0.2 - i * 0.02, 0))
	_tubo(st, braccio, [0.035, 0.035, 0.035, 0.035, 0.035, 0.035, 0.035], 5, 1.0)
	_tubo(st, [Vector3(0.7, 3.95, 0), Vector3(0.7, 4.2, 0)], [0.22, 0.02], 6, 1.0)
	_tubo(st, [Vector3(0.7, 3.42, 0), Vector3(0.7, 3.5, 0)], [0.08, 0.16], 6, 1.0)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.16, 0.18, 0.17)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3(0.7, 3.5, 0), Vector3(0.7, 3.95, 0)], [0.15, 0.2], 6, 1.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(1.0, 0.92, 0.7)))
	return mesh

# ---------------------------------------------------------------- kit Foresta Nera / Autobahn (Nitro-Races, 6/12/2026)
## abete rosso della Foresta Nera: altissimo (19 m) e quasi nero, palchi fitti
func _abete_nero() -> ArrayMesh:
	return _conifera(19.0, 12, 3.6, "abete_nero.png", 0.45, Color(0.5, 0.42, 0.36))

## faggio: tronco liscio grigio, chioma tonda e larga di foglie verde fresco (13 m)
func _faggio() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.05, 2.5, 0), Vector3(0, 5.0, 0.05)], [0.4, 0.32, 0.24], 8, 1.0)
	var grappoli := [Vector3(0, 11.5, 0)]
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		var fine := Vector3(cos(a) * 3.4, rng.randf_range(7.2, 9.6), sin(a) * 3.4)
		_tubo(st, [Vector3(0, 4.6, 0), Vector3(0, 4.6, 0).lerp(fine, 0.5) + Vector3.UP * 0.7, fine], [0.2, 0.14, 0.07], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.8)
		grappoli.append(Vector3(cos(a + 0.5) * 2.0, rng.randf_range(10.0, 11.0), sin(a + 0.5) * 2.0))
		grappoli.append(Vector3(cos(a + 0.2) * 1.6, rng.randf_range(6.4, 7.2), sin(a + 0.2) * 1.6))   # cupola piena fino in basso
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.62, 0.62, 0.6)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 9.0, 0)
	for g in grappoli:
		for k in 3: _carta(st, g, 3.4, PI * k / 3.0 + rng.randf(), rng.randf_range(-0.25, 0.25), centro)
		_carta(st, g + Vector3.UP * 0.5, 3.0, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_faggio.png", 0.4))
	return mesh

## cartello blu di direzione: due pali grigi, tabella 4,5 x 2,5 m col fondo a 2,6 m (alto 5,1 m). Faccia verso +Z.
func _cartello_autobahn() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-1.6, 1.6]:
		_tubo(st, [Vector3(x, 0, -0.1), Vector3(x, 5.0, -0.1)], [0.09, 0.09], 8, 1.0)
	_scatola(st, Vector3(0, 2.6, -0.06), Vector3(2.25, 1.25, 0.04))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.6, 0.62, 0.64)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# in senso orario visto da +Z (Godot: facce davanti in senso orario, lo shader toon scarta il retro)
	_quad(st, [Vector3(-2.25, 5.1, -0.015), Vector3(2.25, 5.1, -0.015), Vector3(2.25, 2.6, -0.015), Vector3(-2.25, 2.6, -0.015)], Vector3.BACK, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	st.commit(mesh)
	# materiale normale (non toon): il toon sfuoca la texture (manga_semplifica) e le scritte non si leggerebbero
	var tab := StandardMaterial3D.new(); tab.albedo_texture = load(TEX + "cartello_autobahn.png"); tab.roughness = 0.8
	tab.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mesh.surface_set_material(1, tab)
	return mesh

## paletto segnaletico tedesco (Leitpfosten): bianco, alto 1 m, fascia nera in cima col catarifrangente
func _paletto() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3.ZERO, Vector3(0.06, 0.375, 0.05))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.95, 0.95, 0.93)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0.75, 0), Vector3(0.062, 0.125, 0.052))
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.08, 0.08, 0.08)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0.82, 0.055), Vector3(0.025, 0.05, 0.004))
	st.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(1.0, 0.95, 0.85)))
	return mesh

## barriera antirumore: pannelli verdi grigi lunghi 12 m, alti 4 m, montanti d'acciaio ogni 4 m
func _barriera_antirumore() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0, 0), Vector3(6.0, 2.0, 0.06))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("barriera_antirumore.png"))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-6.0, -2.0, 2.0, 6.0]:
		_scatola(st, Vector3(x, 0, 0), Vector3(0.1, 2.08, 0.12))
	_scatola(st, Vector3(0, 0, 0), Vector3(6.05, 0.25, 0.14))
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.5, 0.52, 0.54)))
	return mesh

# ---------------------------------------------------------------- kit Costa Azzurra e Provenza (Nitro-Races, 6/12/2026)
## pino domestico (a ombrello): tronco alto e inclinato, chioma piatta e larga in cima (14 m)
func _pino_domestico() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cima := Vector3(rng.randf_range(-1.2, 1.2), 10.5, rng.randf_range(-1.2, 1.2))
	_tubo(st, [Vector3.ZERO, Vector3(cima.x * 0.3, 5.0, cima.z * 0.3), cima], [0.38, 0.3, 0.2], 8, 1.0)
	var rami := []
	for k in 5:
		var a := TAU * k / 5.0 + 0.4
		var fine := cima + Vector3(cos(a) * 3.6, rng.randf_range(1.2, 2.0), sin(a) * 3.6)
		_tubo(st, [cima, cima.lerp(fine, 0.5) + Vector3.UP * 0.4, fine], [0.18, 0.12, 0.06], 5, 1.0)
		rami.append(fine)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.82, 0.6, 0.46)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := cima + Vector3.UP * 2.5
	_carta(st, cima + Vector3.UP * 2.4, 9.0, 0.0, PI / 2, centro)        # la "tettoia" piatta
	_carta(st, cima + Vector3.UP * 3.1, 7.0, 0.7, PI / 2, centro)
	for f in rami:
		_carta(st, f + Vector3.UP * 0.4, 4.2, rng.randf() * TAU, PI / 2, centro)
		_carta(st, f + Vector3.UP * 0.2, 3.6, rng.randf() * TAU, rng.randf_range(-0.3, 0.3), centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_pino_domestico.png", 0.4))
	return mesh

## filare di lavanda: 6 m di cespugli viola alti 70 cm (carte verticali in fila, piu' una di traverso ogni 2 m)
func _lavanda() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var x0 := -3.0 + k * 2.0
		for c in [[Vector3(x0, 0, 0), Vector3(x0 + 2.0, 0, 0)], [Vector3(x0 + 1.0, 0, -0.5), Vector3(x0 + 1.0, 0, 0.5)]]:
			var a: Vector3 = c[0]; var b: Vector3 = c[1]; var u := Vector3.UP * 0.7
			_quad(st, [a + u, b + u, b, a], Vector3.UP, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
			_quad(st, [b + u, a + u, a, b], Vector3.UP, [Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)])
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("lavanda.png", 0.5))
	return mesh

## muretto a secco di pietra chiara: 4 m, alto 80 cm
## 6/12 sera (Stefano: "i muretti sparsi in giro... sono bidimensionali... bisogna che li facciamo tridimensionali"): il
## muretto a secco non e' piu' una scatola liscia (di taglio sembrava un cartone) ma due file di sassi grossi e tondi,
## sfalsati, larghi quasi un metro: lungo 4 m, alto 2 * `mezzo`.
func _muro_secco(st: SurfaceTool, mezzo: float) -> void:
	for fila in 2:
		var y := -mezzo * 0.45 + fila * mezzo * 0.95
		var quanti := 5 - fila
		for i in quanti:
			var x := -1.6 + (3.2 / (quanti - 1)) * i + rng.randf_range(-0.08, 0.08)
			var r := mezzo * rng.randf_range(0.62, 0.74)
			_sfera(st, Vector3(x, y, rng.randf_range(-0.06, 0.06)), r, Vector3(rng.randf_range(1.45, 1.75) * (1.0 if fila == 0 else 1.15), 1.0, rng.randf_range(1.25, 1.5)), 0.08, 5)


func _muretto() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_muro_secco(st, 0.42)
	st.generate_normals()
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png", Color(0.98, 0.9, 0.76)))
	return mesh

# ---------------------------------------------------------------- kit Isle of Man / Irlanda (Nitro-Races, 6/12/2026)
## ginestrone (gorse): cespuglio spinoso verde scuro coperto di fiori gialli, alto 1,5 m
func _ginestrone() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 0.4, 0)
	for k in 6: _carta(st, Vector3(rng.randf_range(-0.4, 0.4), 0.8, rng.randf_range(-0.4, 0.4)), 1.9, PI * k / 6.0, rng.randf_range(-0.2, 0.2), centro)
	_carta(st, Vector3(0, 1.3, 0), 1.8, 0.4, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("chioma_ginestrone.png", 0.45))
	return mesh

## frassino: tronco grigio chiaro, chioma ariosa verde chiaro (12 m), l'albero delle siepi irlandesi
func _frassino() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.1, 2.5, 0), Vector3(0, 5.5, 0.1)], [0.32, 0.26, 0.18], 7, 1.0)
	var grappoli := [Vector3(0, 10.5, 0)]
	for k in 5:
		var a := TAU * k / 5.0 + 0.2
		var fine := Vector3(cos(a) * 2.8, rng.randf_range(7.0, 9.4), sin(a) * 2.8)
		_tubo(st, [Vector3(0, 5.0, 0), Vector3(0, 5.0, 0).lerp(fine, 0.5) + Vector3.UP * 0.8, fine], [0.15, 0.1, 0.05], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.6)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.72, 0.72, 0.68)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 8.5, 0)
	for g in grappoli:
		for k in 2: _carta(st, g, 3.2, PI * k / 2.0 + rng.randf(), rng.randf_range(-0.25, 0.25), centro)
		_carta(st, g + Vector3.UP * 0.4, 2.8, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_frassino.png", 0.45))
	return mesh

## siepe di campagna: 4 m di cespugli fitti, alta 1,6 m (carte in fila sui due lati e sopra)
func _siepe() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var x := -1.4 + k * 1.4
		for z in [-0.35, 0.35]:
			_carta(st, Vector3(x, 0.8, z), 1.7, 0.0, 0.0, Vector3(x, 0.8, 0))
		_carta(st, Vector3(x, 1.45, 0), 1.6, rng.randf() * 0.4, PI / 2, Vector3(x, 0.8, 0))
	st.commit(mesh); mesh.surface_set_material(0, _mat_foglie("siepe.png", 0.35))
	return mesh

## muretto a secco di pietra grigia dei campi dell'isola: 4 m, alto 1 m
func _muretto_grigio() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_muro_secco(st, 0.5)
	st.generate_normals()
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png", Color(0.66, 0.68, 0.7)))
	return mesh

## pecora: corpo di lana bianca, testa e zampe scure (alta 0,9 m, lunga 1,2 m)
func _pecora() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3(0, 0.62, 0), 0.45, Vector3(1.4, 0.85, 0.95), 0.06, 8)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.94, 0.93, 0.88)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sfera(st, Vector3(0.68, 0.78, 0), 0.17, Vector3(1.3, 1.0, 0.85), 0.0, 6)
	for p in [Vector3(0.35, 0, 0.2), Vector3(0.35, 0, -0.2), Vector3(-0.35, 0, 0.2), Vector3(-0.35, 0, -0.2)]:
		_tubo(st, [p, p + Vector3.UP * 0.4], [0.05, 0.05], 5, 1.0)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.16, 0.14, 0.13)))
	return mesh

## balla di fieno tonda (i bordi strada delle corse dell'isola): diametro 1,5 m, larga 1,2 m
func _balla_fieno() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3(0.6, 0.75, 0), Vector3(0.58, 0.75, 0), Vector3(-0.58, 0.75, 0), Vector3(-0.6, 0.75, 0)], [0.6, 0.75, 0.75, 0.6], 12, 1.0)
	# tappi alle due facce piatte (la balla e' un tubo aperto): ventaglio di triangoli, uno per lato
	for lato in [1.0, -1.0]:
		var c := Vector3(0.6 * lato, 0.75, 0)
		for k in 12:
			var a1 := TAU * k / 12.0; var a2 := TAU * (k + 1) / 12.0
			var p1 := c + Vector3(0, cos(a1), sin(a1)) * 0.6; var p2 := c + Vector3(0, cos(a2), sin(a2)) * 0.6
			var tri := [c, p1, p2] if lato > 0 else [c, p2, p1]
			for v in tri:
				st.set_normal(Vector3(lato, 0, 0)); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(v)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.9, 0.78, 0.46)))
	return mesh

# ---------------------------------------------------------------- kit Grecia (Nitro-Races, 6/12/2026)
const MARMO := Color(0.96, 0.88, 0.72)   # tinta sulla texture marmo.png (marmo del Pentelico color miele)

## colonna dorica: fusto a 12 lati che si stringe in alto, echino che si allarga, abaco quadrato
func _colonna(st: SurfaceTool, base: Vector3, alto: float, r: float):
	var pts := []; var raggi := []
	for i in 5:
		var t := i / 4.0
		pts.append(base + Vector3(0, t * (alto - 0.9), 0)); raggi.append(r * (1.0 - 0.2 * t))
	pts.append(base + Vector3(0, alto - 0.6, 0)); raggi.append(r * 1.15)
	_tubo(st, pts, raggi, 12, 2.0)
	_scatola(st, base + Vector3(0, alto - 0.6, 0), Vector3(r * 1.3, 0.3, r * 1.3))

## frontone: prisma triangolare da z0 a z1 (z1 = faccia verso +z se davanti, verso -z se dietro)
func _frontone(st: SurfaceTool, y0: float, w: float, h: float, z0: float, z1: float):
	var avanti := z1 > z0
	var zf := z1; var zb := z0
	if avanti:
		_tri(st, [Vector3(w, y0, zf), Vector3(-w, y0, zf), Vector3(0, y0 + h, zf)], Vector3.BACK)
	else:
		_tri(st, [Vector3(-w, y0, zf), Vector3(w, y0, zf), Vector3(0, y0 + h, zf)], Vector3.FORWARD)
	var za := maxf(z0, z1); var zi := minf(z0, z1)
	var nd := Vector3(h, w, 0).normalized(); var ns := Vector3(-h, w, 0).normalized()
	_quad(st, [Vector3(w, y0, za), Vector3(w, y0, zi), Vector3(0, y0 + h, zi), Vector3(0, y0 + h, za)], nd, [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2.ZERO])
	_quad(st, [Vector3(-w, y0, zi), Vector3(-w, y0, za), Vector3(0, y0 + h, za), Vector3(0, y0 + h, zi)], ns, [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2.ZERO])

func _tri(st: SurfaceTool, v: Array, nor: Vector3):
	for j in 3:
		st.set_normal(nor); st.set_uv(Vector2(v[j].x, v[j].y) * 0.25); st.add_vertex(v[j])

## il Partenone (nostro, a grandezza vera: 31 x 70 m, colonne di 10,4 m): tre gradini, 8 x 17 colonne doriche,
## trabeazione tutto intorno, i due frontoni; senza tetto, come e' oggi. L'asse lungo e' z.
func _partenone() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mx := 15.5; var mz := 35.0
	for k in 3:   # crepidoma: tre gradini da 0,5 m
		_scatola(st, Vector3(0, k * 0.5, 0), Vector3(mx - k * 0.5, 0.25, mz - k * 0.5))
	var y := 1.5; var alto := 10.4; var r := 0.95
	var cx := 13.6; var cz := 33.4
	for i in 8:
		var x := -cx + i * (2.0 * cx / 7.0)
		_colonna(st, Vector3(x, y, cz), alto, r); _colonna(st, Vector3(x, y, -cz), alto, r)
	for j in range(1, 16):
		var z := -cz + j * (2.0 * cz / 16.0)
		_colonna(st, Vector3(cx, y, z), alto, r); _colonna(st, Vector3(-cx, y, z), alto, r)
	# cella: muri bassi e rovinati dentro il colonnato
	_scatola(st, Vector3(0, y, 0), Vector3(9.5, 1.2, 0.6))
	_scatola(st, Vector3(9.0, y, 0), Vector3(0.6, 2.5, 22.0)); _scatola(st, Vector3(-9.0, y, 0), Vector3(0.6, 1.6, 22.0))
	# trabeazione (architrave + fregio + cornice), larga quanto l'abaco
	var ye := y + alto
	_scatola(st, Vector3(0, ye, cz), Vector3(cx + 1.3, 1.6, 1.3)); _scatola(st, Vector3(0, ye, -cz), Vector3(cx + 1.3, 1.6, 1.3))
	_scatola(st, Vector3(cx, ye, 0), Vector3(1.3, 1.6, cz - 1.3)); _scatola(st, Vector3(-cx, ye, 0), Vector3(1.3, 1.6, cz - 1.3))
	_scatola(st, Vector3(0, ye + 3.2, cz), Vector3(cx + 1.6, 0.2, 1.6)); _scatola(st, Vector3(0, ye + 3.2, -cz), Vector3(cx + 1.6, 0.2, 1.6))
	_scatola(st, Vector3(cx, ye + 3.2, 0), Vector3(1.6, 0.2, cz - 1.6)); _scatola(st, Vector3(-cx, ye + 3.2, 0), Vector3(1.6, 0.2, cz - 1.6))
	var yf := ye + 3.6
	_frontone(st, yf, cx + 1.6, 4.2, cz - 1.6, cz + 1.6)
	_frontone(st, yf, cx + 1.6, 4.2, -cz + 1.6, -cz - 1.6)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("marmo.png", MARMO))
	# 6/12 sera (Stefano: "darei, come per Sydney, dei contorni decisamente piu' marcati, perche' si nota poco"): una
	# seconda superficie scura che disegna il tempio: la cella in ombra dietro le colonne, le righe fra i gradini e
	# sotto architrave e cornice, gli anelli a base e capitello e le scanalature di ogni colonna.
	var sc := SurfaceTool.new(); sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(sc, Vector3(0, y + alto * 0.5 - 0.3, 0), Vector3(10.4, alto * 0.5 - 0.3, 26.0))   # la cella in ombra
	for k in 3:
		_scatola(sc, Vector3(0, k * 0.5 - 0.22, 0), Vector3(mx - k * 0.5 + 0.05, 0.05, mz - k * 0.5 + 0.05))
	for yy: float in [ye - 1.62, ye + 1.0, ye + 2.95]:
		var piu := 0.06 if yy < ye + 2.0 else 0.36
		_scatola(sc, Vector3(0, yy, cz), Vector3(cx + 1.3 + piu, 0.09, 1.3 + piu)); _scatola(sc, Vector3(0, yy, -cz), Vector3(cx + 1.3 + piu, 0.09, 1.3 + piu))
		_scatola(sc, Vector3(cx, yy, 0), Vector3(1.3 + piu, 0.09, cz - 1.3)); _scatola(sc, Vector3(-cx, yy, 0), Vector3(1.3 + piu, 0.09, cz - 1.3))
	var colonne := []
	for i in 8:
		var x := -cx + i * (2.0 * cx / 7.0)
		colonne.append(Vector3(x, y, cz)); colonne.append(Vector3(x, y, -cz))
	for j in range(1, 16):
		var z := -cz + j * (2.0 * cz / 16.0)
		colonne.append(Vector3(cx, y, z)); colonne.append(Vector3(-cx, y, z))
	for c: Vector3 in colonne:
		_tubo_fuori(sc, [c + Vector3(0, 0.0, 0), c + Vector3(0, 0.22, 0)], [r + 0.1, r + 0.1], 10)
		_tubo_fuori(sc, [c + Vector3(0, alto - 0.95, 0), c + Vector3(0, alto - 0.75, 0)], [r * 0.82 + 0.08, r * 0.82 + 0.08], 10)
		for f in 6:   # scanalature: righe scure verticali appena fuori dal fusto
			var a := TAU * f / 6.0 + 0.26
			for pezzo in [[0.97, 0.13, 0.12], [0.915, 0.37, 0.12], [0.86, 0.61, 0.12], [0.82, 0.8, 0.07]]:   # il fusto si stringe salendo
				var rr: float = r * float(pezzo[0])
				_scatola(sc, c + Vector3(cos(a) * rr, alto * float(pezzo[1]), sin(a) * rr), Vector3(0.05, alto * float(pezzo[2]), 0.05))
	sc.generate_normals()
	sc.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.2, 0.17, 0.15)))
	return mesh

## rocchi di colonna caduti e un moncone in piedi (rovine sparse intorno all'Acropoli), 3 m
func _colonna_rovina() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3(0, 0, 0), Vector3(0, 2.6, 0), Vector3(0, 2.9, 0)], [0.8, 0.74, 0.5], 12, 2.0)
	_tubo(st, [Vector3(1.6, 0.7, -0.6), Vector3(3.0, 0.7, 0.2)], [0.7, 0.7], 12, 2.0)
	_tubo(st, [Vector3(-1.4, 0.65, 1.2), Vector3(-2.4, 0.65, 2.0)], [0.65, 0.65], 12, 2.0)
	_scatola(st, Vector3(0.4, 0, 2.2), Vector3(0.9, 0.3, 0.9))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("marmo.png", MARMO))
	return mesh

# ---------------------------------------------------------------- kit Tokyo / Giappone antico (Nitro-Races, 6/12/2026)
const ROSSO_TORII := Color(0.86, 0.22, 0.12)
const NERO_LACCA := Color(0.12, 0.11, 0.1)

## torii rosso dei santuari (largo 6 m, alto 6,5 m): due pilastri, la trave dritta (nuki) e quella curva in alto (kasagi)
func _torii() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-2.4, 2.4]:
		_tubo(st, [Vector3(x, 0, 0), Vector3(x * 0.97, 5.6, 0)], [0.28, 0.24], 10, 1.0)
	_scatola(st, Vector3(0, 4.4, 0), Vector3(3.1, 0.18, 0.16))
	_scatola(st, Vector3(0, 5.6, 0), Vector3(3.4, 0.22, 0.3))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", ROSSO_TORII))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# kasagi nero che si alza alle punte: tre pezzi, quello centrale dritto e i due laterali inclinati
	_scatola(st, Vector3(0, 6.04, 0), Vector3(2.2, 0.16, 0.36))
	for lato in [-1.0, 1.0]:
		st.append_from(_scatola_ruotata(Vector3(lato * 3.1, 6.12, 0), Vector3(1.0, 0.16, 0.36), lato * 0.16), 0, Transform3D.IDENTITY)
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", NERO_LACCA))
	return mesh

## scatola ruotata attorno a z (per i pezzi inclinati): mesh a parte da accodare con append_from
func _scatola_ruotata(c: Vector3, m: Vector3, ang: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3.ZERO, m)
	var am := ArrayMesh.new(); st.commit(am)
	var out := SurfaceTool.new(); out.begin(Mesh.PRIMITIVE_TRIANGLES)
	out.append_from(am, 0, Transform3D(Basis(Vector3.BACK, ang), c))
	var res := ArrayMesh.new(); out.commit(res)
	return res

## lanterna di pietra (toro) da giardino e da tempio, alta 2 m
func _lanterna_pietra() -> ArrayMesh:
	var mesh := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0, 0), Vector3(0.4, 0.1, 0.4))
	_tubo(st, [Vector3(0, 0.2, 0), Vector3(0, 0.95, 0)], [0.16, 0.14], 8, 1.0)
	_scatola(st, Vector3(0, 0.95, 0), Vector3(0.36, 0.06, 0.36))
	_scatola(st, Vector3(0, 1.07, 0), Vector3(0.26, 0.2, 0.26))
	_tubo(st, [Vector3(0, 1.45, 0), Vector3(0, 1.62, 0), Vector3(0, 1.82, 0)], [0.62, 0.42, 0.05], 6, 1.0)
	_sfera(st, Vector3(0, 1.9, 0), 0.1, Vector3.ONE, 0.0, 6)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png", Color(0.95, 0.95, 0.92)))
	return mesh

## ciliegio in fiore (sakura): tronco scuro e storto, rami larghi, chioma rosa (8 m)
func _ciliegio() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.3, 1.6, 0), Vector3(0.1, 3.0, 0.2)], [0.3, 0.24, 0.17], 7, 1.0)
	var grappoli := [Vector3(0, 6.6, 0)]
	for k in 5:
		var a := TAU * k / 5.0 + 0.5
		var fine := Vector3(cos(a) * 3.2, rng.randf_range(4.8, 6.2), sin(a) * 3.2)
		_tubo(st, [Vector3(0.1, 2.8, 0.2), Vector3(0.1, 2.8, 0.2).lerp(fine, 0.5) + Vector3.UP * 0.4, fine], [0.14, 0.09, 0.04], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.4)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.42, 0.32, 0.3)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 5.2, 0)
	for g in grappoli:
		for k in 2: _carta(st, g, 3.4, PI * k / 2.0 + rng.randf(), rng.randf_range(-0.2, 0.2), centro)
		_carta(st, g + Vector3.UP * 0.3, 3.0, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_ciliegio.png", 0.45))
	return mesh

## tubo con le facce girate (il _tubo normale si vede da dentro: per i tetti larghi della pagoda serve il fuori)
func _tubo_fuori(st: SurfaceTool, pts: Array, raggi: Array, lati := 7):
	var tmp := SurfaceTool.new(); tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(tmp, pts, raggi, lati, 1.0)
	var a := tmp.commit_to_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	for t in range(0, v.size(), 3):
		for j in [0, 2, 1]:
			st.set_normal(nn[t + j]); st.set_uv(uv[t + j]); st.add_vertex(v[t + j])

## scatola con le facce girate (vedi _tubo_fuori)
func _scatola_fuori(st: SurfaceTool, c: Vector3, m: Vector3):
	var tmp := SurfaceTool.new(); tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(tmp, c, m)
	var a := tmp.commit_to_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	for t in range(0, v.size(), 3):
		for j in [0, 2, 1]:
			st.set_normal(nn[t + j]); st.set_uv(uv[t + j]); st.add_vertex(v[t + j])

## pagoda a cinque piani (nostra, 32 m): basamento di pietra, cinque piani di legno rosso che si stringono, ognuno
## col suo tetto largo di tegole scure, e la guglia di bronzo (sorin) in cima
func _pagoda() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var pietra := SurfaceTool.new(); pietra.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(pietra, Vector3.ZERO, Vector3(6.5, 0.6, 6.5))
	pietra.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png", Color(0.9, 0.88, 0.84)))
	var legno := SurfaceTool.new(); legno.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tetti := SurfaceTool.new(); tetti.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := 1.2
	for k in 5:
		var m := 4.2 - k * 0.55   # mezzo lato del piano
		var h := 3.4 if k == 0 else 3.0
		_scatola(legno, Vector3(0, y, 0), Vector3(m, h * 0.5, m))
		y += h
		# tetto: piramide tronca bassa e larga (4 lati, ruotata di 45 gradi = quadrata), poi il piano dopo
		var r := (m + 2.6) * 1.414
		_tubo_fuori(tetti, [Vector3(0, y - 0.3, 0), Vector3(0, y + 0.2, 0), Vector3(0, y + 1.1, 0)], [r, r * 0.92, m * 0.9 * 1.414], 4)
		# sotto del tetto (il tubo e' aperto): un cono piatto che scende verso il centro, le facce guardano in giu'
		_tubo_fuori(tetti, [Vector3(0, y - 0.3, 0), Vector3(0, y - 0.34, 0)], [r, 0.05], 4)
		y += 0.9
	_tubo_fuori(tetti, [Vector3(0, y, 0), Vector3(0, y + 1.0, 0)], [2.2, 0.3], 4)
	legno.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.72, 0.2, 0.12)))
	tetti.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(0.26, 0.28, 0.3)))
	var guglia := SurfaceTool.new(); guglia.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(guglia, [Vector3(0, y + 0.8, 0), Vector3(0, y + 9.0, 0)], [0.22, 0.12], 6, 1.0)
	for i in 9:
		_tubo(guglia, [Vector3(0, y + 2.0 + i * 0.6, 0), Vector3(0, y + 2.2 + i * 0.6, 0)], [0.6, 0.6], 8, 1.0)
	guglia.commit(mesh); mesh.surface_set_material(3, _mat_tronco("", Color(0.62, 0.5, 0.26)))
	return mesh

func _salva(nome: String, mesh: ArrayMesh):
	var mi := MeshInstance3D.new(); mi.name = nome.capitalize(); mi.mesh = mesh
	var ps := PackedScene.new(); ps.pack(mi)
	ResourceSaver.save(mesh, "res://arte/piante_nostre/%s_mesh.res" % nome)
	mi.mesh = load("res://arte/piante_nostre/%s_mesh.res" % nome)
	ps.pack(mi)
	var err := ResourceSaver.save(ps, "res://arte/piante_nostre/%s.tscn" % nome)
	var tri := 0
	for s in mesh.get_surface_count(): tri += mesh.surface_get_array_len(s) / 3
	print("[PIANTE] %s: %d triangoli, alto %.1f m, errore %d" % [nome, tri, mesh.get_aabb().size.y, err])
	mi.free()


## eucalipto australiano (6/12 sera, kit Sydney): tronco alto e chiaro quasi senza rami in basso, pochi rami lunghi in
## alto, chiome rade grigio-verdi (alto circa 18 m)
func _eucalipto() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo(st, [Vector3.ZERO, Vector3(0.3, 5.0, 0), Vector3(-0.2, 10.0, 0.2), Vector3(0.1, 13.0, 0)], [0.42, 0.34, 0.26, 0.16], 7, 1.0)
	var grappoli := [Vector3(0.1, 16.5, 0)]
	for k in 4:
		var a := TAU * k / 4.0 + 0.5
		var da := Vector3(0, rng.randf_range(9.0, 12.0), 0)
		var fine := Vector3(cos(a) * 3.6, da.y + rng.randf_range(3.0, 4.5), sin(a) * 3.6)
		_tubo(st, [da, da.lerp(fine, 0.5) + Vector3(0, 0.6, 0), fine], [0.14, 0.09, 0.05], 5, 1.0)
		grappoli.append(fine + Vector3.UP * 0.5)
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("corteccia_albero.png", Color(0.95, 0.92, 0.86)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centro := Vector3(0, 14.0, 0)
	for g in grappoli:
		_carta(st, g, 3.0, rng.randf() * TAU, rng.randf_range(-0.2, 0.2), centro)
		_carta(st, g + Vector3.UP * 0.3, 2.6, rng.randf() * TAU, PI / 2, centro)
	st.commit(mesh); mesh.surface_set_material(1, _mat_foglie("chioma_eucalipto.png", 0.45))
	return mesh

## la Opera House di Sydney (nostra, circa 0,6 della grandezza vera: 110 x 70 m, la vela piu' alta 40 m): il podio di
## arenaria a gradoni e due sale fatte di vele bianche che si sovrappongono, rivolte verso il porto (+z), con la vela
## piccola di dietro rivolta verso la citta'. Le vele sono superfici curve a due facce.
var _bordi_vele := []   # [punti, raggio] raccolti da _vela per i bordi della Opera House

func _opera_house() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scatola(st, Vector3(0, 0, -4), Vector3(36.0, 2.0, 48.0))
	_scatola(st, Vector3(0, 4, -10), Vector3(30.0, 1.0, 36.0))
	for k in 6:   # la scalinata monumentale verso la citta' (-z)
		_scatola(st, Vector3(0, k * 0.65, -52.0 - k * 1.6), Vector3(26.0, 0.33, 1.0))
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("roccia.png", Color(0.93, 0.8, 0.62)))
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sala in [[-14.0, 1.0], [15.0, 0.82]]:
		var x: float = sala[0]; var k: float = sala[1]
		var vele := [[22.0, 40.0, 22.0], [6.0, 33.0, 18.0], [-9.0, 26.0, 14.0], [-22.0, 18.0, -10.0]]   # z della base, altezza, sporgenza
		for v in vele:
			_vela(st, Vector3(x, 6.0, float(v[0]) * k), 24.0 * k, float(v[1]) * k, float(v[2]) * k)
	_vela(st, Vector3(0, 6.0, -34.0), 14.0, 13.0, -4.0)   # il ristorante, piccolo, verso la scalinata
	st.commit(mesh); mesh.surface_set_material(1, _mat_tronco("", Color(0.72, 0.7, 0.64)))
	var spessi := SurfaceTool.new(); spessi.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sottili := SurfaceTool.new(); sottili.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bv in _bordi_vele:
		var r: float = bv[1]
		var dove: SurfaceTool = spessi if r > 0.3 else sottili
		var raggi := []
		for q in bv[0].size(): raggi.append(r)
		_tubo_fuori(dove, bv[0], raggi, 5)
	_bordi_vele.clear()
	spessi.generate_normals(); spessi.commit(mesh); mesh.surface_set_material(2, _mat_tronco("", Color(0.16, 0.16, 0.18)))
	sottili.generate_normals(); sottili.commit(mesh); mesh.surface_set_material(3, _mat_tronco("", Color(0.45, 0.45, 0.44)))
	return mesh

## una vela: base larga `w` sull'asse x in `b`, punta alta `h` spostata di `sporge` in z (la vela si sporge in avanti),
## fianchi curvi (come uno spicchio di sfera) e pancia all'indietro; due facce con le loro normali (lisce)
func _vela(st: SurfaceTool, b: Vector3, w: float, h: float, sporge: float) -> void:
	var nu := 12; var nv := 10
	var verso := signf(sporge)
	var griglia := []
	for i in nu + 1:
		var u := float(i) / nu
		var col := []
		for j in nv + 1:
			var v := float(j) / nv
			var largo := w * (1.0 - pow(v, 1.7))          # fianchi convessi
			var p := b + Vector3((u - 0.5) * largo, h * sin(v * PI / 2.0), sporge * v * v)
			p.z -= verso * (0.22 * w) * sin(PI * u) * sin(PI * minf(v * 1.2, 1.0))   # pancia all'indietro
			col.append(p)
		griglia.append(col)
	# 6/12 sera (Stefano: "la Opera House completamente in bianco si distingue a malapena, servono contorni decisi"):
	# bordi scuri lungo i due fianchi della vela e costole grigie (le file di piastrelle della vela vera)
	for i in [0, nu]:
		_bordi_vele.append([griglia[i], 0.85])
	for i in [3, 6, 9]:
		_bordi_vele.append([griglia[i], 0.28])
	var nor := []
	for i in nu + 1:
		var col := []
		for j in nv + 1:
			var a: Vector3 = griglia[mini(i + 1, nu)][j] - griglia[maxi(i - 1, 0)][j]
			var c: Vector3 = griglia[i][mini(j + 1, nv)] - griglia[i][maxi(j - 1, 0)]
			var n := a.cross(c).normalized()
			col.append(n if n.length() > 0.5 else Vector3.UP)
		nor.append(col)
	for i in nu:
		for j in nv:
			var q := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]
			for t in [[0, 1, 2], [0, 2, 3]]:
				for f: float in [1.0, -1.0]:
					var ord: Array = t if f > 0.0 else [t[0], t[2], t[1]]
					for o in ord:
						var ij: Array = q[o]
						var pp: Vector3 = griglia[ij[0]][ij[1]]
						st.set_normal(nor[ij[0]][ij[1]] * f); st.set_uv(Vector2(pp.x, pp.y) * 0.1); st.add_vertex(pp)


## la torre altissima di Dubai (6/12 sera, nostra, ispirata al Burj Khalifa ma non una copia): pianta a tre ali a Y,
## le ali si accorciano a gradoni salendo, nucleo centrale e guglia; vetro argento-azzurro (alta 300 m)
func _torre_dubai() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y := 0.0
	var gradoni := 14
	for g in gradoni:
		var f := float(g) / gradoni
		var alto := 17.0
		var ala := lerpf(26.0, 5.0, f)          # lunghezza di ogni ala
		var largo := lerpf(7.5, 3.5, f)
		for k in 3:
			var a := TAU * k / 3.0
			var b := Basis(Vector3.UP, a)
			var tmp := SurfaceTool.new(); tmp.begin(Mesh.PRIMITIVE_TRIANGLES)
			_scatola(tmp, Vector3(0, 0, ala * 0.5), Vector3(largo * 0.5, alto * 0.5, ala * 0.5))
			var am := ArrayMesh.new(); tmp.commit(am)
			st.append_from(am, 0, Transform3D(b, Vector3(0, y, 0)))
		_scatola(st, Vector3(0, y, 0), Vector3(largo * 0.7, alto * 0.5, largo * 0.7))
		y += alto
	_tubo_fuori(st, [Vector3(0, y, 0), Vector3(0, y + 62.0, 0)], [2.6, 0.25], 8)   # la guglia
	st.generate_normals()
	st.commit(mesh); mesh.surface_set_material(0, _mat_tronco("", Color(0.5, 0.58, 0.66)))
	return mesh
