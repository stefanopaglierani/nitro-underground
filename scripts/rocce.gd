class_name Rocce
extends RefCounted
## ROCCE NOSTRE IN 3D (8/12/2026, Stefano: "rocce e sassi che sono piatti, in 2D, vanno sostituiti con rocce 3D... lo sto
## rilevando su tutti i circuiti"). I modelli scaricati di pareti e scogliere erano lastre scansionate aperte dietro:
## di taglio o da dietro sembravano cartone. Qui ogni roccia e' una sfera deformata col rumore, chiusa da tutti i lati,
## a facce piatte. 8 forme: da 0 a 4 sassi e massi, da 5 a 7 rocce grandi con la cima piatta. Raggio circa 1, appoggiate
## a terra e un po' piantate dentro.
## Uso: var per_forma := {}; Rocce.aggiungi(per_forma, forma, xf); ...; Rocce.semina(livello, per_forma, tinta)
const PICCOLE := 5
const GRANDI := 3
## I modelli dei kit di bordo strada (roadside.gd) che diventano rocce nostre: nome -> grande?
const KIT := {"rock_face": true, "rock_scan": true, "cliff_rock": true, "cliffs": true,
	"boulders": false, "rock_moss": false, "stump": false}
const PEZZO := 256.0      # le rocce si disegnano a pezzi di mappa, cosi' quelle lontane non costano

static var _forme := {}
static var _materiali := {}


static func forma(i: int) -> ArrayMesh:
	if _forme.has(i):
		return _forme[i]
	var r := RandomNumberGenerator.new()
	r.seed = 7700 + i
	var grande := i >= PICCOLE
	var allunga := Vector3(r.randf_range(0.9, 1.4), r.randf_range(1.0, 1.5), r.randf_range(0.9, 1.4)) if grande \
			else Vector3(r.randf_range(0.8, 1.3), r.randf_range(0.6, 0.9), r.randf_range(0.8, 1.3))
	_forme[i] = _fai(100 + i * 17, 0.75 if grande else 1.0, allunga)
	return _forme[i]


static func scegli(rng: RandomNumberGenerator, grande: bool) -> int:
	return (PICCOLE + rng.randi() % GRANDI) if grande else rng.randi() % PICCOLE


static func _fai(seme: int, piatta: float, allunga: Vector3) -> ArrayMesh:
	var rumore := FastNoiseLite.new()
	rumore.seed = seme
	rumore.noise_type = FastNoiseLite.TYPE_CELLULAR
	rumore.frequency = 0.9
	var fine := FastNoiseLite.new()
	fine.seed = seme + 7
	fine.frequency = 2.3
	var sfera := SphereMesh.new()
	sfera.radius = 1.0; sfera.height = 2.0
	sfera.radial_segments = 12; sfera.rings = 7
	var dati := sfera.get_mesh_arrays()
	var punti: PackedVector3Array = dati[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = dati[Mesh.ARRAY_TEX_UV]
	var indici: PackedInt32Array = dati[Mesh.ARRAY_INDEX]
	for i in punti.size():
		var d := punti[i].normalized()
		var r := 1.0 + rumore.get_noise_3d(d.x, d.y, d.z) * 0.38 + fine.get_noise_3d(d.x, d.y, d.z) * 0.12
		var p := d * r * allunga
		p.y = minf(p.y, piatta * allunga.y * (0.9 + fine.get_noise_2d(d.x * 2.0, d.z * 2.0) * 0.1))
		p.y = maxf(p.y, -0.35 * allunga.y)      # sotto e' tagliata: sta piantata nel terreno
		punti[i] = p + Vector3(0, 0.25 * allunga.y, 0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, indici.size(), 3):
		var a := punti[indici[i]]; var b := punti[indici[i + 1]]; var c := punti[indici[i + 2]]
		var n := (c - a).cross(b - a)
		if n.length() < 0.00001: continue
		n = n.normalized()
		for j in 3:
			st.set_normal(n)
			st.set_uv(uv[indici[i + j]] * Vector2(4.0, 2.0))
			st.add_vertex(punti[indici[i + j]])
	return st.commit()


static func materiale(tinta: Color) -> StandardMaterial3D:
	if not _materiali.has(tinta):
		var m := StandardMaterial3D.new()
		m.albedo_color = tinta
		m.albedo_texture = load("res://arte/texture_dipinte/rock_face_03_alb_ht.png")
		m.roughness = 1.0
		_materiali[tinta] = m
	return _materiali[tinta]


static func aggiungi(per_forma: Dictionary, i: int, xf: Transform3D) -> void:
	var chiave := [i, Vector2i(floori(xf.origin.x / PEZZO), floori(xf.origin.z / PEZZO))]
	if not per_forma.has(chiave):
		per_forma[chiave] = []
	per_forma[chiave].append(xf)


## Disegna le rocce raccolte con aggiungi(); torna quante sono.
static func semina(t: Node3D, per_forma: Dictionary, tinta: Color, vista_piccole := 420.0, vista_grandi := 900.0) -> int:
	var tot := 0
	for chiave in per_forma:
		var lista: Array = per_forma[chiave]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = forma(chiave[0])
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = materiale(tinta)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = (vista_grandi if int(chiave[0]) >= PICCOLE else vista_piccole) + PEZZO
		mmi.name = "Rocce_%d" % int(chiave[0])
		t.add_child(mmi)
		tot += lista.size()
	return tot
