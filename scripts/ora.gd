class_name Ora
## ORA DEL GIORNO (6/12/2026 notte, Stefano: "dopo la scelta del circuito, prima di iniziare la gara, mettere 4 opzioni:
## giorno, notte, tramonto e alba, e vedere su tutte le gare... per il momento mettiamolo manuale, cosi' facciamo i
## nostri test"). Il menu mette `scelta`; in gara, dopo Luce e Meteo e PRIMA dello stile B2 (che legge la direzione del
## sole), `applica` cambia sole, cielo, luce diffusa e foschia. "day" non tocca i circuiti di giorno; Chicago (nata di
## notte) con "night" resta com'e' e con le altre tre riceve cielo e sole nuovi.
## Con pioggia o neve il cielo coperto del meteo resta: cambiano solo colore e forza della luce.
## Prove senza menu: -- --ora=day|dawn|sunset|night
const GIORNO := "day"
const ALBA := "dawn"
const TRAMONTO := "sunset"
const NOTTE := "night"
const ORE := [GIORNO, ALBA, TRAMONTO, NOTTE]
const NOMI := {GIORNO: "DAY", ALBA: "DAWN", TRAMONTO: "SUNSET", NOTTE: "NIGHT"}

## "" = l'ora propria del circuito (prove senza menu: Chicago di notte, gli altri di giorno)
static var scelta := ""

## altezza del sole (gradi), giro rispetto al sole del circuito (gradi), colore e forza del sole, colore e forza della
## luce diffusa, colore della foschia e fattore di densita', esposizione, cielo [zenit, orizzonte, nuvole in luce,
## nuvole in ombra, copertura, forza del disco del sole]
const TABELLA := {
	GIORNO: [42.0, 0.0, Color(1.0, 0.96, 0.88), 0.95, Color(0.75, 0.83, 1.0), 0.38, Color(0.55, 0.66, 0.82), 1.0, 0.85,
		[Color(0.10, 0.42, 0.93), Color(0.62, 0.82, 1.0), Color(1.0, 1.0, 1.0), Color(0.80, 0.86, 0.96), 0.62, 1.0]],
	ALBA: [11.0, 180.0, Color(1.0, 0.78, 0.66), 0.72, Color(0.78, 0.74, 0.95), 0.36, Color(0.92, 0.78, 0.80), 2.2, 0.85,
		[Color(0.30, 0.44, 0.82), Color(1.0, 0.74, 0.70), Color(1.0, 0.86, 0.84), Color(0.60, 0.55, 0.78), 0.56, 1.0]],
	TRAMONTO: [8.0, 0.0, Color(1.0, 0.52, 0.26), 0.85, Color(0.80, 0.56, 0.62), 0.34, Color(0.95, 0.55, 0.36), 1.4, 0.85,
		[Color(0.16, 0.18, 0.50), Color(1.0, 0.52, 0.22), Color(1.0, 0.68, 0.46), Color(0.42, 0.26, 0.44), 0.56, 1.0]],
	NOTTE: [48.0, 60.0, Color(0.56, 0.66, 1.0), 0.22, Color(0.34, 0.42, 0.80), 0.36, Color(0.05, 0.07, 0.17), 1.3, 0.95, []],
}


static func e_notte() -> bool:
	return scelta == NOTTE


## La gara e' al buio? (fari accesi): l'ora scelta, oppure quella propria del circuito se non si e' scelto.
static func buio(livello_di_notte: bool) -> bool:
	return livello_di_notte if scelta == "" else scelta == NOTTE


static func leggi_argomenti() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ora=") and a.substr(6) in ORE:
			scelta = a.substr(6)


static func applica(parent: Node, livello_di_notte: bool) -> void:
	leggi_argomenti()
	print("[ora] %s" % (scelta if scelta != "" else "(del circuito)"))
	if scelta == "":
		return
	if scelta == NOTTE and livello_di_notte:
		return   # Chicago di notte e' gia' fatta
	if scelta == GIORNO and not livello_di_notte:
		return   # i circuiti di giorno restano come sono
	var env: Environment = null
	var sole: DirectionalLight3D = null
	for c in parent.get_children():
		if c is WorldEnvironment: env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D and sole == null: sole = c
	if env == null or sole == null:
		return
	var t: Array = TABELLA[scelta]
	var coperto := Meteo.tempo != Meteo.SERENO
	var meno := 0.35 if coperto else 1.0   # sotto le nuvole del meteo il sole passa poco
	sole.rotation_degrees = Vector3(-float(t[0]), sole.rotation_degrees.y + float(t[1]), 0.0)
	sole.light_color = (t[2] as Color).lerp(Color(0.9, 0.93, 1.0), 0.6 if coperto else 0.0)
	sole.light_energy = float(t[3]) * meno
	sole.shadow_opacity = 0.4 if coperto else (0.75 if scelta == NOTTE else 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = t[4]
	env.ambient_light_energy = float(t[5])
	env.tonemap_exposure = float(t[8])
	env.fog_enabled = true
	if not coperto:
		env.fog_light_color = t[6]
		env.fog_density = maxf(env.fog_density, 0.0005) * float(t[7])
	elif scelta == NOTTE:
		env.fog_light_color = Color(0.07, 0.07, 0.10)
	else:
		env.fog_light_color = env.fog_light_color.lerp(t[6], 0.35)
	if scelta == NOTTE:
		env.glow_enabled = true
		env.glow_intensity = 0.7
		env.glow_hdr_threshold = 0.95
	if coperto:
		return   # resta il cielo coperto del meteo
	if env.sky == null:
		env.sky = Sky.new(); env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	var mat := ShaderMaterial.new()
	if scelta == NOTTE:
		mat.shader = load("res://shaders/night_sky.gdshader")
	else:
		var k: Array = t[9]
		mat.shader = load("res://shaders/cielo_meteo.gdshader")
		mat.set_shader_parameter("zenith", k[0]); mat.set_shader_parameter("horizon", k[1])
		mat.set_shader_parameter("cloud_lit", k[2]); mat.set_shader_parameter("cloud_shade", k[3])
		mat.set_shader_parameter("cover", k[4]); mat.set_shader_parameter("sun_strength", k[5])
	env.sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
