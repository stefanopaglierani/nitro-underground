extends Node3D
## Preview of our own plants (old ones on the left, new ones on the right) in style B2. Saves anteprima_piante.png and quits.
const StileManga := preload("res://arte/stile_manga.gd")
var f := 0
func _ready():
	var g: Dictionary = StileManga.PRESET["B2"].globali.duplicate(); g["manga_dir_sole"] = Vector3(0.5, 0.7, 0.5); StileManga.registra(g)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.55, 0.78, 1.0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.8, 0.85, 0.95); e.ambient_light_energy = 0.6; env.environment = e; add_child(env)
	var sole := DirectionalLight3D.new(); sole.rotation_degrees = Vector3(-50, -35, 0); sole.shadow_enabled = true; add_child(sole)
	var suolo := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 40); suolo.mesh = pm
	var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.85, 0.78, 0.55); suolo.material_override = sm; add_child(suolo)
	var specie := ["palma", "albero", "cespuglio", "felce", "roccia"]
	for i in specie.size():
		for nuovo in [false, true]:
			var p := ("res://arte/piante_nostre/%s.tscn" if nuovo else "res://arte/stile/pronti/%s.tscn") % specie[i]
			var n: Node3D = (load(p) as PackedScene).instantiate(); add_child(n)
			n.position = Vector3(-26 + i * 6.5 + (0 if not nuovo else 0), 0, -6 if not nuovo else 6)
			if specie[i] in ["cespuglio", "felce", "roccia"]: n.scale = Vector3.ONE * 2.0
	var cam := Camera3D.new(); cam.position = Vector3(-13, 5, 22); add_child(cam); cam.look_at(Vector3(-13, 3.5, 3)); cam.fov = 60
	var l := Label3D.new(); l.text = "test (downloaded)"; l.position = Vector3(-30, 1, -6); l.font_size = 96; l.pixel_size = 0.02; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(l)
	var l2 := Label3D.new(); l2.text = "OUR OWN"; l2.position = Vector3(-30, 1, 6); l2.font_size = 96; l2.pixel_size = 0.02; l2.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(l2)
func _process(_d):
	f += 1
	if f == 30:
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://arte/piante_nostre/anteprima_piante.png")); get_tree().quit()
