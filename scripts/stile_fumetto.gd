class_name StileFumetto
## STILE "FUMETTO AMERICANO MODERNO" (11/12/2026, Stefano: "NITRO RACERS - ART DIRECTION UPDATE"). Riferimento: le
## nuove pagine di caricamento (assets/ui/loading). Dallo stile B2 (manga, colori tenui) a colori pieni e saturi,
## ombre piu' scure e nette, contorni neri decisi, punti luce stilizzati sulle superfici lucide, vegetazione viva.
## Non tocca geometrie, fisica o gameplay: solo i valori globali degli shader (arte/shader/toon_luce e compagni),
## sole, cielo e regolazioni dell'ambiente, piu' (a scelta) un passaggio di inchiostro sui bordi (shaders/inchiostro).
## Provato su Alpine e approvato da Stefano (11/12: "perfetto cosi' come l'hai lavorato... su tutto il resto dei
## circuiti"): ACCESO di base su tutti i circuiti. Per tornare al B2 di prima: ATTIVO = false, oppure per una prova
## -- --stileb2. Prova senza il passaggio d'inchiostro: -- --senzainchiostro
const ATTIVO := true

## Palette di ogni ambientazione: stessa direzione artistica, colori propri, presi dalle pagine di caricamento.
## Ogni circuito cambia solo le voci che gli servono; il resto viene da DEFAULT.
##   ombra: tinta aggiunta nelle zone in ombra; forza_ombra: quanta (piu' bassa = ombre piu' scure)
##   foglie / terreno: spinta di colore delle chiome e del prato; verde: spinta del verde del terreno
##   zenit / orizzonte: cielo sereno di giorno; sat / contrasto: regolazione finale dell'immagine
const DEFAULT := {
	"ombra": Color(0.20, 0.26, 0.62), "forza_ombra": 0.24,
	"foglie": Color(0.86, 1.10, 0.66), "terreno": Color(1.0, 1.02, 0.98), "verde": 1.12,
	"ambiente": Color(0.64, 0.66, 0.78),
	"zenit": Color(0.02, 0.24, 0.86), "orizzonte": Color(0.42, 0.72, 1.0),
	"sat": 1.06, "contrasto": 1.1, "sole": Color(1.0, 0.97, 0.92),
}
const PALETTE := {
	# Alpi: blu cobalto del cielo, prati verde smeraldo, rocce grigio-blu, ombre fredde blu-viola
	"mountain": {
		"ombra": Color(0.18, 0.24, 0.62), "forza_ombra": 0.22,
		"foglie": Color(0.80, 1.04, 0.66), "terreno": Color(1.0, 1.02, 0.98), "verde": 1.18,
		"ambiente": Color(0.62, 0.66, 0.80),
		"zenit": Color(0.0, 0.20, 0.84), "orizzonte": Color(0.40, 0.70, 1.0),
		"sat": 1.06, "contrasto": 1.12, "sole": Color(1.0, 0.98, 0.95),
	},
	# Caraibi (Porto Rico): mare turchese, facciate colorate, palme verde pieno, luce calda
	"coast": {"ombra": Color(0.22, 0.26, 0.64), "foglie": Color(0.84, 1.08, 0.60), "verde": 1.14,
		"zenit": Color(0.0, 0.28, 0.90), "orizzonte": Color(0.45, 0.80, 1.0), "ambiente": Color(0.66, 0.68, 0.80),
		"sole": Color(1.0, 0.96, 0.88)},
	# Chicago di notte: neon e ombre blu, il cielo stellato resta
	"night": {"ombra": Color(0.20, 0.20, 0.55), "foglie": Color(0.84, 1.02, 0.72), "verde": 1.04},
	# Route 66 (Arizona): rocce rosse, ombre viola, cielo profondo
	"desert": {"ombra": Color(0.32, 0.22, 0.58), "forza_ombra": 0.26, "foglie": Color(0.90, 1.02, 0.60),
		"terreno": Color(1.04, 1.0, 0.94), "verde": 1.0, "zenit": Color(0.02, 0.26, 0.86),
		"orizzonte": Color(0.55, 0.78, 1.0), "ambiente": Color(0.72, 0.66, 0.74), "sole": Color(1.0, 0.95, 0.86)},
	# Autobahn Foresta Nera: abeti scuri, verdi profondi, luce fresca
	"highway": {"ombra": Color(0.16, 0.24, 0.52), "foglie": Color(0.78, 1.0, 0.66), "verde": 1.12,
		"zenit": Color(0.04, 0.26, 0.82), "ambiente": Color(0.60, 0.66, 0.76)},
	# Laghi italiani: acqua blu, ville chiare, giardini verdi
	"lakes": {"ombra": Color(0.20, 0.26, 0.62), "foglie": Color(0.82, 1.04, 0.64), "verde": 1.14,
		"zenit": Color(0.02, 0.24, 0.88)},
	# Nuova Delhi: colori caldi e polverosi, ombre viola calde
	# (semplifica 0.72: le facciate scansionate di Delhi con piu' dettaglio sembravano sporche)
	"delhi": {"semplifica": 0.72, "ombra": Color(0.32, 0.24, 0.52), "forza_ombra": 0.26, "foglie": Color(0.88, 1.04, 0.62),
		"terreno": Color(1.04, 1.0, 0.92), "verde": 1.04, "zenit": Color(0.06, 0.30, 0.84),
		"orizzonte": Color(0.70, 0.82, 0.95), "ambiente": Color(0.72, 0.66, 0.70), "sole": Color(1.0, 0.94, 0.84)},
	# Finlandia: luce fredda e pulita, betulle e abeti, laghi blu scuro
	"finland": {"ombra": Color(0.18, 0.26, 0.62), "foglie": Color(0.78, 1.0, 0.70), "verde": 1.08,
		"terreno": Color(0.98, 1.0, 1.02), "zenit": Color(0.04, 0.28, 0.84), "ambiente": Color(0.60, 0.66, 0.80),
		"sole": Color(1.0, 0.98, 0.96)},
	# Costa Azzurra: mare blu intenso, pini marittimi, luce mediterranea
	"riviera": {"ombra": Color(0.24, 0.24, 0.62), "foglie": Color(0.84, 1.06, 0.62),
		"zenit": Color(0.0, 0.26, 0.88), "orizzonte": Color(0.45, 0.75, 1.0), "sole": Color(1.0, 0.96, 0.88)},
	# Isola di Man: prati verdissimi, muretti di pietra, cielo atlantico
	"isleofman": {"ombra": Color(0.18, 0.24, 0.58), "foglie": Color(0.80, 1.06, 0.68), "verde": 1.16,
		"zenit": Color(0.06, 0.30, 0.82), "orizzonte": Color(0.55, 0.76, 0.95), "ambiente": Color(0.62, 0.66, 0.78)},
	# Grecia: case bianche, mare e cielo blu pieno, ulivi grigio-verdi
	# (terreno piu' chiaro: con le ombre nuove l'erba secca diventava marrone scuro)
	"greece": {"ombra": Color(0.22, 0.28, 0.66), "forza_ombra": 0.30, "foglie": Color(0.86, 1.02, 0.60),
		"terreno": Color(1.12, 1.08, 0.94), "verde": 1.10, "zenit": Color(0.0, 0.24, 0.90), "orizzonte": Color(0.42, 0.72, 1.0), "sole": Color(1.0, 0.97, 0.90)},
	# Tokyo: citta' moderna, ciliegi, ombre blu-viola
	# (ombre meno viola: le case bianche in ombra diventavano lilla; chiome neutre: i ciliegi restano rosa)
	"tokyo": {"ombra": Color(0.20, 0.25, 0.52), "forza_ombra": 0.26, "foglie": Color(1.0, 0.98, 0.92), "zenit": Color(0.04, 0.28, 0.86),
		"ambiente": Color(0.64, 0.66, 0.80)},
	# Kangaroo Canyon: terra rossa, eucalipti, cielo profondo
	"sydney": {"ombra": Color(0.30, 0.22, 0.58), "forza_ombra": 0.26, "foglie": Color(0.86, 1.0, 0.60),
		"terreno": Color(1.04, 0.98, 0.92), "verde": 1.0, "zenit": Color(0.0, 0.26, 0.88),
		"orizzonte": Color(0.50, 0.76, 1.0), "ambiente": Color(0.72, 0.66, 0.74), "sole": Color(1.0, 0.95, 0.86)},
	# Dubai: sabbia dorata, vetro e acciaio, cielo terso
	"dubai": {"ombra": Color(0.24, 0.26, 0.58), "foglie": Color(0.88, 1.04, 0.62), "terreno": Color(1.04, 1.0, 0.92),
		"verde": 1.0, "zenit": Color(0.04, 0.30, 0.86), "orizzonte": Color(0.62, 0.80, 0.98),
		"ambiente": Color(0.72, 0.68, 0.74), "sole": Color(1.0, 0.95, 0.86)},
}

static var _letto := false
static var _attivo := false

static func attivo() -> bool:
	if not _letto:
		_letto = true
		var args := OS.get_cmdline_user_args()
		_attivo = (ATTIVO or args.has("--fumetto")) and not args.has("--stileb2")
	return _attivo

static func palette(livello: String) -> Dictionary:
	var p: Dictionary = DEFAULT.duplicate()
	p.merge(PALETTE.get(livello, {}), true)
	return p

## Valori globali degli shader (li registra StileB2.install): parte dal B2 e lo spinge verso il fumetto moderno.
static func globali(g: Dictionary, livello: String) -> void:
	var p := palette(livello)
	g["manga_saturazione"] = 1.36          # B2 1.15: colori pieni, niente pastello
	g["manga_contrasto"] = 1.22            # nuovo: chiari piu' chiari, scuri piu' scuri dentro la texture
	g["manga_semplifica"] = p.get("semplifica", 0.55)   # B2 0.75: piu' carattere della texture (mattoni, legno, roccia)
	g["manga_soglia"] = 0.12
	g["manga_morbidezza"] = 0.008          # bordo luce/ombra netto, da cel shading
	g["manga_mezzatinta"] = 0.45           # B2 0.7: meno fascia intermedia, piu' stacco
	g["manga_tinta_ombra"] = p.ombra
	g["manga_forza_ombra"] = p.forza_ombra # B2 0.28: ombre piu' profonde
	g["manga_rim"] = 0.16                  # filo di luce sui bordi (B2 0.1)
	g["manga_spec"] = 1.0                  # nuovo: punti luce netti su carrozzerie e metalli
	g["manga_linea"] = Color(0.02, 0.015, 0.03)
	g["manga_spessore"] = 0.0015           # B2 0.0013: contorni un filo piu' marcati, non grossi
	g["manga_tinta_foglie"] = p.foglie
	g["manga_tinta_terreno"] = p.terreno
	g["manga_verde"] = p.verde

## Sole, cielo e regolazioni finali, dopo Luce / Meteo / Ora (main.gd).
static func ambiente(parent: Node, livello: String, notte := false) -> void:
	var p := palette(livello)
	# giorno sereno: palette piena. Di notte e col brutto tempo restano cielo, luce e colori del meteo/dell'ora:
	# si alzano solo saturazione, contrasto e ombre (valori globali degli shader).
	var sereno_giorno := not notte and Meteo.tempo == Meteo.SERENO
	for c in parent.get_children():
		if c is WorldEnvironment and (c as WorldEnvironment).environment:
			var env := (c as WorldEnvironment).environment
			env.adjustment_enabled = true
			env.adjustment_saturation *= p.sat
			env.adjustment_contrast = maxf(env.adjustment_contrast, 1.0) * p.contrasto
			# luce diffusa di un colore fisso della palette, non presa dal cielo: col cielo cobalto l'asfalto
			# grigio diventava blu. Un po' meno forte: piu' stacco fra sole e ombra.
			if sereno_giorno and (env.ambient_light_source == Environment.AMBIENT_SOURCE_SKY or env.ambient_light_source == Environment.AMBIENT_SOURCE_BG):
				env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
				env.ambient_light_color = p.ambiente
			if notte:
				continue
			env.ambient_light_energy *= 0.9
			if Meteo.tempo == Meteo.SERENO:
				env.fog_density *= 0.6           # meno foschia lattiginosa: colori puliti anche lontano
			env.glow_enabled = true              # leggero alone sui punti luce (Compatibility: costo basso)
			env.glow_intensity = maxf(env.glow_intensity, 0.35)
			env.glow_hdr_threshold = minf(env.glow_hdr_threshold, 1.1) if env.glow_hdr_threshold > 0.0 else 1.1
			if env.sky and env.sky.sky_material is ShaderMaterial:
				var m := env.sky.sky_material as ShaderMaterial
				if m.shader and m.shader.resource_path.ends_with("cielo_meteo.gdshader"):
					var z: Variant = m.get_shader_parameter("zenith")
					if z is Color and sereno_giorno and (Ora.scelta == "" or Ora.scelta == Ora.GIORNO):
						# sereno di giorno: il blu cobalto della palette
						m.set_shader_parameter("zenith", p.zenit)
						m.set_shader_parameter("horizon", p.orizzonte)
					elif z is Color and Meteo.tempo == Meteo.SERENO:
						# alba/tramonto/coperto: stessi colori, piu' saturi
						m.set_shader_parameter("zenith", _satura(z, 1.3))
						var h: Variant = m.get_shader_parameter("horizon")
						if h is Color: m.set_shader_parameter("horizon", _satura(h, 1.25))
		elif c is DirectionalLight3D and not notte:
			var s := c as DirectionalLight3D
			s.light_energy *= 1.12
			if sereno_giorno and (Ora.scelta == "" or Ora.scelta == Ora.GIORNO):
				s.light_color = p.sole   # luce bianca piena: la neve resta bianca, non color pesca
			s.shadow_opacity = maxf(s.shadow_opacity, 0.95)

static func _satura(c: Color, k: float) -> Color:
	var l := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	return Color(clampf(l + (c.r - l) * k, 0, 1), clampf(l + (c.g - l) * k, 0, 1), clampf(l + (c.b - l) * k, 0, 1))

## Passaggio d'inchiostro a tutto schermo (shaders/inchiostro.gdshader): linee scure dove la profondita' salta,
## cosi' anche montagne, rocce e terreno (che non hanno il contorno a guscio) prendono il tratto del fumetto.
static func inchiostro(camera: Camera3D) -> void:
	if OS.get_cmdline_user_args().has("--senzainchiostro"):
		return
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/inchiostro.gdshader")
	mat.render_priority = Material.RENDER_PRIORITY_MAX
	quad.material = mat
	var mi := MeshInstance3D.new()
	mi.name = "Inchiostro"
	mi.mesh = quad
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(mi)
