class_name Main
extends Node3D
## The race scene: builds the circuit chosen on the title screen (scenes/menu.tscn), loads only
## the cars it needs, then runs the sprint race against 3 rivals (no police since 4/12/2026, Stefano).
## 6/12/2026 (Stefano): no more checkpoints and countdown clock. Circuits (CIRCUITS) are raced over LAPS
## laps, the other tracks are routes (one run from start to finish). The first one past the finish wins.
## Levels (circuits): "mountain" (daytime mountain pass, default), "coast" (seaside road),
## "night" (lit-up night city circuit) and the old grid "city" (tests only), see Track.

static var level := "mountain"
## Circuits offered on the title screen: [id, name, short description].
const TRACKS := [
	["mountain", "ALPINE CIRCUIT", "Alpine pass: hairpins and peaks"],
	["coast", "CARIBBEAN", "Caribbean seafront: palms and lighthouse"],
	["night", "USA CITY", "Downtown at night between the towers"],
	["desert", "ROAD 66", "Route 66: canyons and motels"],
]
## The races of the campaign, in order: [circuit id, name on the garage button]. Finishing a race
## moves on to the next; after the last it starts again. v0.30 (Stefano 22/11/2026): the tropical
## island first, then the Isola X5, then every other circuit made so far (the four hand-made ones in
## the v0.19 order, the Costa ring on the big island and the first small island).
## Tropical Race (4/12, Stefano): only the 4 circuits, and the player chooses the race from the menu (START RACE).
## Nomi nuovi (Stefano 4/12): Puerto Rico, Chicago Night, Road 66, Alpine Circuit.
## 4 new circuits (Stefano 4/12): the New York - Chicago motorway, the northern Italian lakes, New Delhi and Rally
## Finland (instead of the square test circuit).
const CAMPAIGN := [["coast", "CARIBBEAN"], ["night", "USA CITY"], ["desert", "ROAD 66"], ["mountain", "ALPINE CIRCUIT"],
	["highway", "AUTOBAHN BLACK FOREST"], ["lakes", "ITALIAN LAKES"], ["delhi", "NEW DELHI"], ["finland", "SCANDINAVIAN ROAD"],
	["riviera", "FRENCH RIVIERA"], ["isleofman", "ISLE OF MAN"], ["greece", "GREECE"], ["tokyo", "TOKYO"],
	["sydney", "KANGAROO CANYON"], ["dubai", "DUBAI"]]
## Map file of each circuit (tracks/<name>.txt), drawn on its button in the menu.
const TRACK_MAPS := {"mountain": "montagna", "coast": "costa", "night": "citta_notte", "desert": "deserto",
	"highway": "autostrada", "lakes": "lago", "delhi": "delhi", "finland": "finlandia", "riviera": "riviera",
	"isleofman": "isola_man", "greece": "grecia", "tokyo": "tokyo", "sydney": "sydney", "dubai": "dubai"}
## 4/12 evening (Stefano): the first 3 circuits are open; the 4th opens by winning all 3, then each one opens
## by winning the one before (win = first place, SaveGame.wins).
static func unlocked(i: int) -> bool:
	if i < 3:
		return true
	if i == 3:
		for k in 3:
			if not SaveGame.wins.has(CAMPAIGN[k][0]): return false
		return true
	return SaveGame.wins.has(CAMPAIGN[i - 1][0])


## The level object for a circuit id (not built yet).
static func make_level(id: String) -> Track:
	match id:
		"city":
			return City.new()
		"coast":
			return Coast.new()
		"night":
			return NightCity.new()
		"desert":
			return Desert.new()
		"isola":
			return BakedWorld.new()
		"x5":
			return TiledWorld.new()
		"x5costa":
			return TiledWorld.new(1)
		"tropicale":
			return TropicalIsland.new()
		"highway":
			return Interstate.new()
		"lakes":
			return ItalianLakes.new()
		"delhi":
			return NewDelhi.new()
		"finland":
			return FinlandRally.new()
		"riviera":
			return Riviera.new()
		"isleofman":
			return IsleOfMan.new()
		"greece":
			return Greece.new()
		"tokyo":
			return JapanTokyo.new()
		"sydney":
			return Sydney.new()
		"dubai":
			return Dubai.new()
	# 9/12/2026: Alpine Circuit with the shortcut and the two farms (scripts/alpine.gd)
	return load("res://scripts/alpine.gd").new()


const MENU_SCENE := "res://scenes/menu.tscn"
## Longest wait per loading step for the garage door of the loading page to slide up (seconds).
const DOOR_WAIT := 0.12
## Rivals' top speed and engine pull compared to v0.11 (Stefano: +20%).
const RIVAL_BOOST := 1.2
## 4/12 evening (Stefano): 6-car races, i.e. 5 rivals. 10/12 (Stefano): 10 cars, the player and 9 rivals.
const RIVALS := 9
## 10/12: rivals of this race; the automatic tests can change them with --rivali=N (FPS comparison)
var rivali := RIVALS
const RIVAL_COLORS := [Color(0.1, 0.85, 0.3), Color(1, 0.55, 0.05), Color(0.1, 0.55, 1), Color(0.95, 0.85, 0.1), Color(0.6, 0.2, 0.9),
	Color(0.05, 0.8, 0.8), Color(0.95, 0.95, 0.95), Color(0.55, 0.35, 0.15), Color(0.9, 0.2, 0.15)]
## Each rival's own line on the road (m right of the racing line); the grid puts the even rivals on
## the left, the odd ones and the player (last, 10th) on the right.
const RIVAL_LANES := [-1.8, 1.6, -0.9, 0.9, -1.4, 1.3, -0.6, 0.5, -1.1]
## 10/12/2026 (Stefano): the drivers have a name, no longer the car's. Common, classic, invented names (not
## real drivers): 3 Americans, 2 Japanese, 2 Spanish, 2 Italians (the French one removed by Stefano).
## [full name, short name for the standings]
const RIVAL_NAMES := [["Mike Johnson", "M. JOHNSON"], ["Tom Miller", "T. MILLER"], ["Steve Wilson", "S. WILSON"],
	["Hiroshi Tanaka", "H. TANAKA"], ["Takeshi Suzuki", "T. SUZUKI"], ["Carlos Garcia", "C. GARCIA"],
	["Javier Martinez", "J. MARTINEZ"], ["Marco Rossi", "M. ROSSI"], ["Luca Bianchi", "L. BIANCHI"]]


## Name of rival driver number i (0-8): full for the end of the race, short for the standings.
static func nome_pilota(i: int, intero: bool) -> String:
	return String(RIVAL_NAMES[i % RIVAL_NAMES.size()][0 if intero else 1])
const CHECKPOINT_RADIUS := 16.0
## 6/12/2026 (Stefano): circuit races are LAPS laps long; every other track is a route (point to point).
const CIRCUITS := ["mountain", "lakes", "delhi", "coast", "night", "isleofman", "greece", "tokyo", "sydney", "dubai"]
const LAPS := 3
const AI_ADVANCE_RADIUS := 12.0
## How many race-path points ahead the player's progress looks for (a skipped stretch).
const PLAYER_WP_LOOKAHEAD := 8
## Seconds a rival may go without reaching its next race-path point before it is put back on it.
const RACER_STALL_TIME := 8.0
## Wrong way: the player drives against the race above this speed (m/s) for this many seconds.
const WRONG_WAY_SPEED := 8.0
const WRONG_WAY_TIME := 1.5
## Money by finishing place (Stefano 4/12 evening: "a fairer method"). 10/12 (Stefano, 10-car races): 1st 8000,
## 2nd 5000, 3rd 3000, 4th 1000; from 5th on nothing. A race lost on time pays nothing.
const PRIZES := [8000, 5000, 3000, 1000]
## Reputation (Stefano): a win and drifts (v0.19 combo): every drift
## is worth REP_DRIFT; drifts in a row (each started within REP_COMBO_TIME seconds of the end of the
## one before) make a combo: at the 5th the combo total doubles, from the 6th each drift is worth
## REP_DRIFT_LATE, at the 10th the total triples; after that drifts stay at REP_DRIFT_LATE.
## Drifts shorter than REP_DRIFT_MIN seconds do not count.
const REP_WIN := 1000
const REP_DRIFT := 20
const REP_DRIFT_LATE := 30
const REP_COMBO_TIME := 3.0
const REP_DRIFT_MIN := 0.5
const OFF_TRACK_WARN := 1.0
const OFF_TRACK_LIMIT := 3.0
const OFF_TRACK_TIME := 3.0
const OFF_TRACK_FAR := 45.0

var city: Track
var hud: Hud
var camera: Camera3D
var player: Car
var racers: Array[Car] = []
var race_path: Array[Vector3] = []
var cp_marker: Node3D
var cp_beam: Node3D
var arrow: Node3D
var rng := RandomNumberGenerator.new()
## Garage cars the three rivals drive in this race.
var _rivals: Array = []

var state := "loading"  # loading, countdown, race, end
var countdown := 0.0
var race_time := 0.0
## Laps of this race (1 on a route) and race-path points in one lap (race_path holds every lap in a row).
var laps := 1
var lap_points := 1
## car -> race_time at the end of each lap it completed
var _lap_ends := {}
var _auto_fermo := 0.0
## 6/12/2026: seconds of driving after the finish line before the menu, and the result to show.
const FINISH_ROLL := 2.5
var _fine_t := 0.0
var _fine_gara := []
var player_wp := 1  # index in race_path, for the race position
var _wrong_way_t := 0.0
var finish_order: Array[Car] = []
## 10/12/2026 (Stefano): gaps in the standings without checkpoints. Measuring points on the race_path (indices): on
## circuits at 33%, 66% and 100% of each lap, on routes at 30%, 60%, 90% and at the finish. _intertempi: car -> race
## times at which it passed each of those points, in order.
var _punti_intertempo: Array[int] = []
var _ultimo_ordine := []   # 10/12: cars in the order of the last standings (for the end-of-race screen)
var _intertempi := {}
var _arrivi := {}   # car -> finishing time (standings, 5/12)
var _off_track_t := {}
var _racer_stall := {}  # racer -> [wp_index, seconds without reaching the next point]
var _warn_t := 0.0
## Reputation earned in this race, and the drift combo: seconds of the drift going on, seconds
## since the last one ended, drifts in the combo and its total.
var rep_gained := 0
var _drift_t := 0.0
var _since_drift := INF
var _combo := 0
var _combo_total := 0
var cam_yaw := 0.0
var _cam_dist := CAM_DIST
var _cam_y := 0.0
var _cam_ray := PhysicsRayQueryParameters3D.new()
# Chase camera: behind the car and a little above it, looking down the road.
## Raised and pulled back 20% in v0.12 (Stefano: big pickups hid the road).
const CAM_DIST := 8.16
const CAM_HEIGHT := 3.0
## Closest the camera may come when a wall is in the way: still behind the tail of a long pickup.
const CAM_MIN_DIST := 4.0
const CAM_LOOK_AHEAD := 8.0
## Always the same distance and the same field of view: only nitro widens the view a little.
## Civilian cars on the road (they are real rigid bodies, so they can be shoved and wrecked).
## v0.29 (Stefano): 25% less traffic, 24 -> 18 cars. 4/12/2026 (Stefano): another 50% less, 18 -> 9.
const TRAFFIC_CARS := 9
const CAM_FOV := 70.0
const CAM_FOV_NITRO := 76.0
## Camera views (v0.27, Stefano 22/11/2026): the usual chase camera, a closer chase camera, on the
## bonnet and (v0.31) low on the ground just in front of the bumper. The V key goes round them.
## v0.31 (Stefano 22/11/2026): the driver's seat view is gone (it needed every car's interior
## redone by hand) and so are the arrow keys, sideways look included.
enum CamView { CHASE, CLOSE, HOOD, BUMPER }
const CAM_VIEW_NAMES := ["CHASE CAMERA", "CLOSE CAMERA", "HOOD CAMERA", "BUMPER CAMERA"]
const CAM_CLOSE_DIST := 5.4
const CAM_CLOSE_HEIGHT := 2.2
## Field of view from the bonnet and the bumper: a little wider, to feel the speed.
const CAM_FOV_INSIDE := 75.0
## Bumper view: this high above the bottom of the car model (the ground under the wheels) and this
## far ahead of its front, so the bumper itself stays out of the picture.
const CAM_BUMPER_HEIGHT := 0.3
const CAM_BUMPER_AHEAD := 0.15
var cam_view: int = CamView.CHASE
## The player's car body, in its own space (from the model's meshes): where the bonnet and the
## driver's seat are for that car.
var _car_box := AABB(Vector3(-0.95, 0.4, -2.1), Vector3(1.9, 1.15, 4.2))

var autotest := false
var screenshot_dir := ""
var _test_t := 0.0
## 10/12/2026 (New Delhi test, Stefano: "at least 30 cars per lap must cross our players"): traffic cars
## passed within 15 m of the player, per lap (only in the automatic tests).
var _incrociate := {}
var _incrociate_giri: Array[int] = []
var _shots_taken := 0
var _aidshot_t := 0.0
var _auto_wp := 1
var _taglio_provato := false
## 10/12 test of the B key (--provareset=tetto|muso): 0 to do, 1 car thrown off the road, 2 B pressed, 3 done
var _prova_reset := 0
var _foto_fine := 0.0
## 10/12/2026 (Stefano): countdown bells (assets/audio/conto_*.wav, tools/suoni/campanelle_partenza.py)
var _campanella: AudioStreamPlayer
## 10/12 damage tests (--provaurti, --provadanni): step, time, test wall, top speed seen
var _prova_danni := 0
var _prova_danni_t := 0.0
var _muro: StaticBody3D
var _vel_max_danni := 0.0
const URTI_PROVA := [30.0, 40.0, 60.0, 80.0, 100.0, 120.0, 160.0, 200.0]
var _ultimo_conto := -1
var _suoni_conto := {}
var _conto_orologio := -1
var _prova_reset_t := 0.0
## Autotest contact count (v0.29): pairs touching now, and the totals at the start and in the race.
var _touching := {}
var _contacts := {"start_car": 0, "race_car": 0, "player_car": 0, "traffic": 0}
var _hold_lat := INF
var _max_push := 0.0


func _ready() -> void:
	StileB2.install(get_tree())   # Tropical Race: B2 parameters registered before the circuit loads our own plants
	rng.seed = Time.get_ticks_usec()
	DisplayServer.screen_set_keep_on(true)
	var args := OS.get_cmdline_user_args()
	autotest = args.has("--autotest")
	for a in args:
		if a.begins_with("--rivali=") and autotest: rivali = clampi(int(a.substr(9)), 0, RIVALS)
		if a == "--senzadanni" and autotest: Car.danni_attivi = false
		if a == "--baffi" and autotest: Car.baffi_attivi = true   # 11/12: test of the rivals' whiskers
		if a == "--senzavisivi" and autotest: DanniVisivi.attivi = false   # 11/12: FPS without the visible damage
	if autotest:
		rng.seed = 1234  # same city traffic and rivals on every test run
	for a in args:
		if a.begins_with("--seed="):
			rng.seed = int(a.substr(7))
		if a.begins_with("--shots="):
			screenshot_dir = a.substr(8)
		if a.begins_with("--level="):
			level = a.substr(8)
		if a.begins_with("--car="):
			Car.player_body = a.substr(6)
		if a.begins_with("--camview="):
			# Test aid: start the race with this camera view (0 base ... 3 bumper).
			cam_view = clampi(int(a.substr(10)), CamView.CHASE, CamView.BUMPER)

	SaveGame.load_game()
	_setup_input()
	hud = Hud.new()
	add_child(hud)
	hud.show_controls(false)
	hud.pause.visible = false
	hud.restart_pressed.connect(_restart)
	hud.menu_pressed.connect(_to_menu)
	hud.pause_pressed.connect(pause_race)
	hud.resume_pressed.connect(resume_race)
	hud.exit_pressed.connect(_quit_game)
	camera = Camera3D.new()
	camera.fov = CAM_FOV
	camera.near = 0.1
	add_child(camera)
	# Nothing to see until the level is complete: drawing the half-built world behind the loading
	# page at every step only slows the phone down.
	get_viewport().disable_3d = true

	# Start reading the car models from disk now, in the background, while the level is built.
	var car_paths := _request_car_models()

	# Build the level one step at a time, drawing the loading bar in between.
	city = make_level(level)
	add_child(city)
	var steps := city.build_steps()
	var total := steps.size() + 6.0
	for i in steps.size():
		await _loading(steps[i][0], i / total)
		(steps[i][1] as Callable).call()
	await _loading("Sky and sun", steps.size() / total)
	city.setup_environment(self)
	ComicStyle.setup_environment(self, city.night)
	Luce.tara(self, city.night)   # 5/12: sole, cielo ed esposizione a valori realistici (scripts/luce.gd)
	Ora.leggi_argomenti()
	Meteo.applica(self, level, city.night or Ora.e_notte())   # 5/12: weather dice, sky and light (scripts/meteo.gd)
	Ora.applica(self, city.night)   # 6/12 night: day, dawn, sunset or night chosen in the menu (scripts/ora.gd)
	ComicStyle.add_stylize_pass(camera)
	if StileFumetto.attivo():   # 11/12: "modern American comic" style, on by default (-- --stileb2 to turn it off)
		StileFumetto.ambiente(self, level, Ora.buio(city.night))
		StileFumetto.inchiostro(camera)
	camera.far = city.view_distance
	Perf.apply(self, camera, city)
	Perf.night_level = Ora.buio(city.night)   # 6/12 night: headlights on in the nights chosen from the menu too
	await _loading("Final touches", (steps.size() + 1) / total)
	ComicStyle.install(get_tree())
	# Tropical Race (4/12): everything in style B2 (banded toon + outline), with the level's sun direction
	var dir_sole := Vector3(0.5, 0.7, 0.5)
	for n in find_children("*", "DirectionalLight3D", true, false):
		dir_sole = (n as DirectionalLight3D).global_transform.basis.z.normalized(); break
	StileB2.install(get_tree(), dir_sole)
	await _loading("Traffic", (steps.size() + 2) / total)
	var traffic: Array[TrafficCar] = []
	var grid_front: Vector3 = city.start_grid(1)[0][0]
	for i in (0 if OS.get_cmdline_user_args().has("--notraffic") else (Perf.TRAFFIC if Perf.mobile else (city.traffico if city is Mountain and city.traffico > 0 else TRAFFIC_CARS))):
		var t := TrafficCar.new()
		add_child(t)
		t.setup(city, rng)
		t.place_clear(rng, traffic, grid_front)
		traffic.append(t)
	TrafficCar.link_lanes(traffic)
	race_path = city.race_path()
	hud.minimap.set_track(race_path)
	lap_points = race_path.size() - 1
	if CIRCUITS.has(level) and not OS.get_cmdline_user_args().has("--onelap"):
		# One lap after the other: the rivals, the race position and the finish need nothing else.
		laps = LAPS
		var one := race_path.duplicate()
		for l in range(1, laps):
			race_path.append_array(one.slice(1))
	var quote := [0.33, 0.66, 1.0] if CIRCUITS.has(level) else [0.3, 0.6, 0.9, 1.0]
	for g in laps:
		for q: float in quote:
			_punti_intertempo.append(mini(g * lap_points + roundi(q * lap_points), race_path.size() - 1))
	_build_markers()
	_scritta_finish()
	# The car models were loading in the background: wait for the last ones.
	var from := (steps.size() + 3) / total
	var span := 1.0 / total
	while true:
		var done := 0.0
		for path in car_paths:
			var progress := []
			var status := ResourceLoader.load_threaded_get_status(path, progress)
			done += 1.0 if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS else float(progress[0])
		await _loading("Cars", from + span * (done / maxf(car_paths.size(), 1.0)))
		if done >= car_paths.size():
			break
	for path in car_paths:
		ResourceLoader.load_threaded_get(path)
	await _loading("Starting grid", (steps.size() + 4) / total)
	_start()
	# First frames of the finished level, still under the loading page: the phone prepares the
	# shaders, lights and shadows here instead of stuttering at the start of the race.
	await _loading("Lights and shadows", (steps.size() + 5) / total)
	get_viewport().disable_3d = false
	var warm := _warm_effects()
	for i in 4:
		await get_tree().process_frame
	for node in warm:
		node.queue_free()
	await _loading("Ready", 1.0)
	hud.hide_loading()
	hud.show_race_hud()
	_crea_hud_guida()
	state = "countdown"


## Shows the loading page and waits for it to be drawn before the next (blocking) step.
func _loading(text: String, progress: float) -> void:
	print("[loading] %5d ms  %3d%%  %s" % [Time.get_ticks_msec(), roundi(progress * 100.0), text])
	hud.show_loading(text, progress)
	await get_tree().process_frame
	await get_tree().process_frame
	# Let the garage door slide up to the new percentage (at most DOOR_WAIT seconds per step).
	var t0 := Time.get_ticks_msec()
	while not hud.door_settled() and Time.get_ticks_msec() - t0 < DOOR_WAIT * 1000.0:
		await get_tree().process_frame
	if screenshot_dir != "":
		# Test aid: a picture of the loading page at every step.
		get_viewport().get_texture().get_image().save_png("%s/loading_%03d.png" % [screenshot_dir, roundi(progress * 100.0)])


## Starts reading (in background threads) the models of the player's car, the rivals and the
## rivals. Returns the paths being read.
func _request_car_models() -> Array[String]:
	var paths: Array[String] = []
	# Three rivals picked at random among the garage cars the player did not take.
	var pool := Car.rival_bodies()
	_rivals.clear()
	while _rivals.size() < rivali and not pool.is_empty():
		_rivals.append(pool.pop_at(rng.randi() % pool.size()))
	for id in [Car.player_body] + _rivals:
		var entry := CarCatalog.find(id)
		var path: String = CarModel.baked_path(id)
		if not ResourceLoader.exists(path) and not entry.is_empty():
			path = CarCatalog.model_path(entry)
		if ResourceLoader.exists(path) and not ResourceLoader.has_cached(path) and not paths.has(path):
			paths.append(path)
			ResourceLoader.load_threaded_request(path)
	return paths


## Freezes the race (countdown included) behind the "PAUSED" panel. Called by the MENU
## button and when the game window loses focus, so the clock never runs while the player can't drive.
func pause_race() -> void:
	if state != "countdown" and state != "race":
		return
	if get_tree().paused:
		return
	get_tree().paused = true
	hud.show_pause(true)


func resume_race() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	hud.show_pause(false)
	_conto_orologio = -1


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not autotest:
		pause_race()


## Same race again: the scene is built anew (with the loading page).
func _restart() -> void:
	SaveGame.save_game()  # the reputation earned so far is kept
	get_tree().paused = false
	hud.show_loading("Restarting", 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().reload_current_scene()


## EXIT on the pause panel: keeps what was earned so far (like going back to the garage) and closes the game.
func _quit_game() -> void:
	SaveGame.save_game()
	get_tree().quit()


## Back to the garage. The race scene and its models are freed.
func _to_menu() -> void:
	SaveGame.save_game()
	get_tree().paused = false
	hud.show_pause(false)
	hud.show_controls(false)
	hud.show_loading("Menu", 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	CarModel.clear_cache()
	get_tree().change_scene_to_file(MENU_SCENE)


## PC keyboard (v0.27, Stefano 22/11/2026): WASD drives, Space is the handbrake, left Shift the
## nitro; V changes the camera view (v0.31, see _update_camera). Physical keys, so WASD stays in
## the same place on any keyboard layout.
func _setup_input() -> void:
	var keys := {
		"steer_left": [KEY_A],
		"steer_right": [KEY_D],
		"throttle": [KEY_W],
		"brake": [KEY_S],
		"handbrake": [KEY_SPACE],
		"nitro": [KEY_SHIFT],
		"cam_next": [KEY_V],
		"aid_abs": [KEY_R],
		"aid_tcs": [KEY_T],
		"reset_car": [KEY_B],   # 6/12 evening: manual car reset (R is already the ABS)
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for k in keys[action]:
				var ev := InputEventKey.new()
				ev.physical_keycode = k
				if k == KEY_SHIFT:
					ev.location = KEY_LOCATION_LEFT  # only the left Shift
				InputMap.action_add_event(action, ev)


## V: the next camera view, and after the last one back to the first.
func _unhandled_input(event: InputEvent) -> void:
	if player == null or event.is_echo():
		return
	if event.is_action_pressed("reset_car") and state == "race":
		_reset_player()
		get_viewport().set_input_as_handled()
		return
	# R and T switch the ABS and the TCS on and off (v0.28); the choice is kept for the next races.
	if event.is_action_pressed("aid_abs") or event.is_action_pressed("aid_tcs"):
		var is_abs := event.is_action_pressed("aid_abs")
		if is_abs:
			SaveGame.abs_on = not SaveGame.abs_on
		else:
			SaveGame.tcs_on = not SaveGame.tcs_on
		_apply_aids()
		var on: bool = SaveGame.abs_on if is_abs else SaveGame.tcs_on
		hud.flash("%s %s" % ["ABS" if is_abs else "TCS", "ON" if on else "OFF"], 1.2)
		SaveGame.save_game()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("cam_next"):
		return
	cam_view = (cam_view + 1) % CAM_VIEW_NAMES.size()
	hud.flash(CAM_VIEW_NAMES[cam_view], 1.2)
	get_viewport().set_input_as_handled()


func _build_markers() -> void:
	cp_marker = Node3D.new()
	add_child(cp_marker)
	var ring := TorusMesh.new()
	ring.inner_radius = CHECKPOINT_RADIUS - 1.2
	ring.outer_radius = CHECKPOINT_RADIUS
	ring.rings = 32
	var ring_mi := MeshInstance3D.new()
	ring_mi.mesh = ring
	ring_mi.material_override = CarModel.mat(Color(1, 0.8, 0.1), Color(1, 0.75, 0.1), 3.0)
	ring_mi.position.y = 0.2
	cp_marker.add_child(ring_mi)
	var beam := CylinderMesh.new()
	beam.top_radius = 0.6
	beam.bottom_radius = 0.6
	beam.height = 40
	var beam_mat := CarModel.mat(Color(1, 0.8, 0.1, 0.35), Color(1, 0.75, 0.1), 2.0)
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var beam_mi := MeshInstance3D.new()
	beam_mi.mesh = beam
	beam_mi.material_override = beam_mat
	beam_mi.position.y = 20
	cp_marker.add_child(beam_mi)
	cp_beam = beam_mi
	cp_marker.visible = false

	arrow = Node3D.new()
	add_child(arrow)
	var prism := PrismMesh.new()
	prism.size = Vector3(1.8, 2.6, 0.35)
	var arrow_mi := MeshInstance3D.new()
	arrow_mi.mesh = prism
	arrow_mi.material_override = CarModel.mat(Color(1, 0.85, 0.2), Color(1, 0.8, 0.1), 2.5)
	arrow_mi.rotation_degrees.x = -90
	arrow.add_child(arrow_mi)
	arrow.visible = false


func _make_car(kind: Car.Driver, paint: Color, body := "") -> Car:
	var c := Car.new()
	c.racer_body = body
	add_child(c)
	c.setup(kind, paint, city)
	c.crashed.connect(_on_crash.bind(c))
	c.danneggiata.connect(_on_danni.bind(c))
	return c


## 10/12/2026 (Stefano): damage. At 100% forced retirement: for the player the race ends without a prize, a rival
## stops and is DNF in the standings.
func _on_danni(quanto: float, totale: float, c: Car) -> void:
	if autotest:
		print("[autotest] DANNI %s +%.1f%% -> %.1f%% at %.0f km/h" % ["player" if c == player else nome_pilota(int(c.get_meta("pilota", 0)), false), quanto, totale, absf(c.speed) * 3.6])
	if c == player and state == "race":
		if totale >= 100.0:
			finish_order.erase(player)
			_fine_gara = [false, "WRECKED", "Forced retirement (DNF)
Prize: 0 $"]
			hud.flash("WRECKED!", 2.0)
			_fine_t = FINISH_ROLL
			state = "finish"
			arrow.visible = false
		elif totale >= Car.DANNI_LENTA and totale - quanto < Car.DANNI_LENTA:
			hud.flash("Heavy damage: 40 km/h max", 2.0)


func _start() -> void:
	countdown = 3.5
	# 11/12 evening (Stefano, NR_Countdown_V2): the same "tick" on 3, 2 and 1 and the "go" at the start, played one at a time
	# at the exact instant the number changes (instead of the stadium horns)
	for nome in ["countdown_tick", "countdown_go"]:
		_suoni_conto[nome] = load("res://assets/audio/%s.wav" % nome)
	Car._registro = null   # 11/12: the damage log starts again at every race (user://registro_danni.log)
	var grid := city.start_grid(rivali + 1)
	var rivals := _rivals if not _rivals.is_empty() else Car.rival_bodies()
	for i in rivali:
		var r := _make_car(Car.Driver.RACER, RIVAL_COLORS[i], rivals[i % rivals.size()])
		r.place(grid[i][0], grid[i][1])
		r.waypoints = race_path
		r.wp_index = 1
		# Close to the racing line, each a little to one side so they don't all queue on it, on the
		# same side it starts on (v0.29: the rival beside the player used to aim across its lane).
		r.lane_offset = RIVAL_LANES[i] + rng.randf_range(-0.4, 0.4)
		# 4/12/2026: the garage cars went from 210-265 to 250-270 km/h; the rivals rise by the same share (+9%)
		# 6/12 evening (Stefano: rivals "far behind"): faster on the straights and with more thrust (before 62 + i and x1.2)
		# 10/12: with 9 rivals the same range as before (64-68.8 m/s), in smaller steps
		r.max_speed = (64.0 + i * 0.6) * RIVAL_BOOST
		r.set_meta("pilota", i)
		r.engine_force *= RIVAL_BOOST * 1.2
		racers.append(r)
	player = _make_car(Car.Driver.PLAYER, Color(0.95, 0.1, 0.5))
	player.place(grid[rivali][0], grid[rivali][1])
	player.manual_recovery = not autotest   # the automatic tests keep the automatic reset
	_apply_aids()
	# The racing line on the road shows the way; the floating arrow only where there is none.
	if city.guide:
		city.guide.visible = true
		cp_beam.visible = false
	else:
		arrow.visible = true
	_car_box = _measure_car(player)
	cam_yaw = player.heading()
	_snap_camera()


## The player's driving aids as saved (--abs=0/1, --tcs=0/1 override them for tests).
func _apply_aids() -> void:
	player.abs_on = SaveGame.abs_on
	player.tcs_on = SaveGame.tcs_on
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--abs="):
			player.abs_on = a.substr(6) == "1"
		if a.begins_with("--tcs="):
			player.tcs_on = a.substr(6) == "1"


## The car's size from its meshes, in the car's own space (the bonnet and seat views use it).
func _measure_car(car: Car) -> AABB:
	var inv := car.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var bb: AABB = inv * mi.global_transform * mi.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	return _car_box if first else box


func _process(delta: float) -> void:
	match state:
		"loading":
			return
		"countdown":
			# 11/12 (Stefano: different pauses between the 2, the 1 and the go): the countdown follows the real clock, not the
			# frames; game pauses (menu, inactive window) do not count.
			var adesso := Time.get_ticks_usec()
			countdown -= delta if _conto_orologio < 0 else (adesso - _conto_orologio) / 1e6
			_conto_orologio = adesso
			var n := ceili(countdown - 0.5)
			hud.message_label.text = str(n) if n > 0 else "GO!"
			if n != _ultimo_conto:
				_ultimo_conto = n
				_suona_conto(n)
			hud.message_label.modulate.a = 1.0
			if countdown <= 0.5:
				_go()
		"race":
			race_time += delta
			_race_logic(delta)
			_segna_intertempi()
			_check_wrong_way(delta)
		"finish":
			_fine_t -= delta
			if _fine_t <= 0.0:
				_end(_fine_gara[0], _fine_gara[1], _fine_gara[2])
	if player:
		_update_camera(delta)
		_update_hud()
	if autotest:
		_autotest_tick(delta)


## Red warning when the player drives against the race: the car moves opposite to the race path
## around the last point it passed.
func _check_wrong_way(delta: float) -> void:
	var wrong := false
	if player_wp > 0 and player_wp < race_path.size() and not finish_order.has(player):
		# The race-path segment nearest to the car, around the last point it passed.
		var dir := Vector3.ZERO
		var best := INF
		for k in range(maxi(player_wp - 2, 1), mini(player_wp + 2, race_path.size())):
			var p := Geometry3D.get_closest_point_to_segment(player.global_position, race_path[k - 1], race_path[k])
			var d := p.distance_to(player.global_position)
			if d < best:
				best = d
				dir = race_path[k] - race_path[k - 1]
		dir.y = 0.0
		var v := player.linear_velocity
		v.y = 0.0
		if dir.length() > 0.1 and v.length() > WRONG_WAY_SPEED and best < 25.0:   # 8/12: not on the shortcuts and the inner roads
			wrong = v.normalized().dot(dir.normalized()) < -0.5
	_wrong_way_t = clampf(_wrong_way_t + (delta if wrong else -2.0 * delta), 0.0, WRONG_WAY_TIME)
	if wrong and _wrong_way_t >= WRONG_WAY_TIME:
		if autotest and not hud.wrong_way_label.visible:
			print("[autotest] WRONG WAY at wp %d" % player_wp)
		hud.set_wrong_way(true)
	elif _wrong_way_t <= 0.0:
		hud.set_wrong_way(false)


## 10/12: a chime at every second of the countdown, each with its own note, and a higher, longer one at the start.
func _suona_conto(n: int) -> void:
	var nome := "countdown_tick" if n >= 1 and n <= 3 else "countdown_go"
	# 11/12 (Stefano: "different pauses between the 2, the 1 and the go"): the sounds are all loaded before the countdown
	# (_prepara_conto), not from disk at the moment they must play
	var stream: AudioStream = _suoni_conto.get(nome) if _suoni_conto.has(nome) else load("res://assets/audio/%s.wav" % nome)
	if stream == null:
		return
	if _campanella == null:
		_campanella = AudioStreamPlayer.new()
		_campanella.volume_db = -4.0
		add_child(_campanella)
	_campanella.stream = stream
	_campanella.play()
	if autotest: print("[autotest] bell %s at %.2f s from the start (clock %.3f s)" % [nome, countdown - 0.5, Time.get_ticks_usec() / 1e6])


func _go() -> void:
	if _ultimo_conto != 0:
		_ultimo_conto = 0
		_suona_conto(0)
	state = "race"
	hud.flash("GO!", 1.0)
	player.frozen = false
	for r in racers:
		r.frozen = false


func _physics_process(_delta: float) -> void:
	if player == null or player.frozen:
		return
	if state == "finish":
		_dopo_traguardo()
		return
	if autotest:
		if _prova_danni > 0 and _prova_danni < 99:
			player.in_throttle = 0.0; player.in_brake = 0.0; player.in_steer = 0.0; player.in_handbrake = false
			if OS.get_cmdline_user_args().has("--provadanni") and _prova_danni >= 2:
				player.in_throttle = 1.0   # 90% test: full throttle, it must not go past 40 km/h
			return
		if _prova_reset == 1 or _prova_reset == 2:
			player.in_throttle = 0.0; player.in_brake = 0.0; player.in_steer = 0.0; player.in_handbrake = false
			return
		_autopilot()
		return
	player.in_steer = Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	player.in_brake = Input.get_action_strength("brake")
	player.in_throttle = 0.0 if player.in_brake > 0.0 else Input.get_action_strength("throttle")
	player.in_handbrake = Input.is_action_pressed("handbrake")
	player.in_nitro = Input.is_action_pressed("nitro")


func _race_logic(delta: float) -> void:
	_off_track_logic(delta)
	_racer_stall_logic(delta)
	# Automatic tests (6/12): the autopilot cannot reverse; if it stays stuck against the guardrail it is put back on the road.
	if autotest:
		_auto_fermo = _auto_fermo + delta if absf(player.speed) < 1.0 else 0.0
		if _auto_fermo > 5.0 and player_wp < race_path.size() - 1:
			_auto_fermo = 0.0
			player.place(race_path[player_wp] + Vector3(0, 0.6, 0), race_path[player_wp + 1] - race_path[player_wp])
			_auto_wp = player_wp + 1
			print("[autotest] player unstuck at wp %d" % player_wp)
	_checkpoints_logic()
	if state != "race":
		return
	# _drift_logic(delta)   # 4/12 evening (Stefano): reputation is no longer needed (no points for drifting)


## Keeps every car inside the level: past OFF_TRACK_WARN metres beyond the guardrail the player
## gets a warning, and a car that stays past OFF_TRACK_LIMIT for OFF_TRACK_TIME seconds (or goes
## much further, or falls down the mountain) is put back on the road.
## Direction of the race at `pos`: along race_path, near the player's progress (the path may pass
## close to itself, e.g. both carriageways of a street).
func _race_direction(pos: Vector3) -> Vector3:
	var best := -1
	var best_d := INF
	var lo := clampi(player_wp - 4, 0, race_path.size() - 2)
	var hi := clampi(player_wp + 8, lo + 1, race_path.size() - 1)
	for k in range(lo, hi):
		var d := _segment_distance(pos, race_path[k], race_path[k + 1])
		if d < best_d:
			best_d = d
			best = k
	if best_d > 60.0:
		# Progress index lost (far shortcut): look at the whole path.
		for k in race_path.size() - 1:
			var d := _segment_distance(pos, race_path[k], race_path[k + 1])
			if d < best_d:
				best_d = d
				best = k
	var dir := race_path[best + 1] - race_path[best]
	dir.y = 0.0
	return dir.normalized()


static func _segment_distance(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## 6/12 evening (Stefano: "a key for the manual car reset. We must not put the car back on the road by itself
## automatically, we let the player do it manually"): B puts the player's car back on the road, stopped, at the
## nearest point and in the race direction. It also works when rolled over or stuck.
func _reset_player() -> void:
	var spot := city.recovery_point(player.global_position)
	var facing: Vector3 = spot[1]
	if race_path.size() > 1 and facing.dot(_race_direction(spot[0])) < 0.0:
		facing = -facing
	player.place(spot[0], facing)
	_off_track_t[player] = 0.0
	hud.flash("Back on track", 1.2)
	if autotest: print("[autotest] B pressed: car placed at %s (after: %s)" % [spot[0].round(), player.global_position.round()])
	cam_yaw = player.heading()
	_snap_camera()


func _off_track_logic(delta: float) -> void:
	for c: Car in [player] + racers:
		if c.ritirata:
			continue   # 10/12: a retired car stays where it stopped
		var d := city.off_track_distance(c.global_position)
		var t: float = _off_track_t.get(c, 0.0)
		t = t + delta if d > OFF_TRACK_LIMIT else 0.0
		_off_track_t[c] = t
		if c == player and d > OFF_TRACK_WARN and t == 0.0 and not player.manual_recovery:
			if _warn_t <= 0.0:
				hud.flash("Back on track!", 1.0)
				_warn_t = 1.0
		if c == player and player.manual_recovery:
			# no automatic return to the road: only the key reminder
			# 8/12 evening: off the road you can drive around freely (inner roads, shortcuts); the reminder only when the car is stopped
			if (t > OFF_TRACK_TIME or d > OFF_TRACK_FAR) and _warn_t <= 0.0 and player.linear_velocity.length() < 1.5:
				hud.flash("Press B to reset the car", 1.5)
				_warn_t = 3.0
			continue
		if t > OFF_TRACK_TIME or d > OFF_TRACK_FAR:
			_off_track_t[c] = 0.0
			var spot := city.recovery_point(c.global_position)
			var facing: Vector3 = spot[1]
			if c == player and race_path.size() > 1:
				# Towards the next checkpoint, not the way the car happened to point when it left
				# the road (Stefano: "9 times out of 10 it puts us back facing the wrong way").
				var ahead := _race_direction(spot[0])
				if facing.dot(ahead) < 0.0:
					facing = -facing
			elif c.driver != Car.Driver.RACER and facing.dot(-c.global_transform.basis.z) < 0.0:
				facing = -facing
			c.place(spot[0], facing)
			if c == player:
				hud.flash("Back on track", 1.5)
				cam_yaw = player.heading()
				_snap_camera()
	_warn_t -= delta


## A rival that makes no progress for RACER_STALL_TIME seconds (stuck against a wall or a wreck,
## going back and forth) is put back on the race path, on the point it was heading to.
func _racer_stall_logic(delta: float) -> void:
	for r in racers:
		if r.finished or r.ritirata:
			continue
		var s: Array = _racer_stall.get(r, [r.wp_index, 0.0])
		if s[0] != r.wp_index:
			s = [r.wp_index, 0.0]
		s[1] += delta
		if s[1] > RACER_STALL_TIME and r.wp_index + 1 < race_path.size():
			# Onto the point it was heading to, past whatever held it up there.
			var at := race_path[r.wp_index]
			r.place(at + Vector3(0, 0.6, 0), race_path[r.wp_index + 1] - at)
			r.wp_index += 1
			if autotest:
				print("[autotest] racer unstuck at wp %d %s" % [r.wp_index, r.global_position.round()])
			s = [r.wp_index, 0.0]
		_racer_stall[r] = s


func _checkpoints_logic() -> void:
	for r in racers:
		if r.finished:
			continue
		var d := r.global_position.distance_to(race_path[r.wp_index])
		# Also move on if the racer went past the point without touching it.
		var passed := d < 40.0 and r.wp_index + 1 < race_path.size() and r.global_position.distance_to(race_path[r.wp_index + 1]) < race_path[r.wp_index].distance_to(race_path[r.wp_index + 1])
		if d < AI_ADVANCE_RADIUS or passed:
			r.wp_index += 1
			if r.wp_index >= race_path.size():
				r.finished = true
				finish_order.append(r)
	# The player may skip points (a cut through a broken guardrail, a long jump, a recovery
	# further on): look a few points ahead too, or the race position would freeze.
	for j in PLAYER_WP_LOOKAHEAD:
		var k := player_wp + j
		if k >= race_path.size() - 1:
			break
		if player.global_position.distance_to(race_path[k]) < CHECKPOINT_RADIUS:
			player_wp = k + 1
			break
	# 8/12 evening (Stefano: "if I go through the villages and come out on the other side of the circuit the system tells me
	# the lap is not valid... if a player wants to cut, they are free to do it"): whoever leaves the circuit and
	# rejoins it further on (up to 6 tenths of a lap) carries on from there, as long as they are going in the race direction.
	if player_wp < race_path.size() - 1 and player.global_position.distance_to(race_path[player_wp]) > 30.0:
		var vel := player.linear_velocity; vel.y = 0.0
		for k in range(player_wp + PLAYER_WP_LOOKAHEAD, mini(player_wp + int(lap_points * 0.6), race_path.size() - 1)):
			if player.global_position.distance_to(race_path[k]) < CHECKPOINT_RADIUS:
				var avanti := race_path[k + 1] - race_path[k]; avanti.y = 0.0
				if vel.length() > 2.0 and vel.normalized().dot(avanti.normalized()) > 0.2:
					if autotest: print("[autotest] SHORTCUT from wp %d to wp %d" % [player_wp, k + 1])
					player_wp = k + 1
					break
	for c: Car in [player] + racers:
		_count_laps(c)
	var last := race_path.size() - 1
	if player_wp >= last and player.global_position.distance_to(race_path[last]) < CHECKPOINT_RADIUS:
		player_wp = race_path.size()
		_count_laps(player)
		finish_order.append(player)
		var pos := finish_order.find(player) + 1
		var won := pos == 1
		var prize: int = PRIZES[pos - 1] if pos <= PRIZES.size() else 0
		SaveGame.money += prize
		if won and not SaveGame.wins.has(level):
			SaveGame.wins.append(level)   # wins unlock the next circuits (Main.unlocked)
		SaveGame.save_game()
		# 6/12/2026 (Stefano): past the finish line the car keeps driving for a couple of seconds, then the end-of-race menu.
		_fine_gara = [won, "%d%s PLACE" % [pos, ["ST", "ND", "RD"][pos - 1] if pos <= 3 else "TH"], "Time %s\nPrize: %d $" % [_fmt_time(race_time), prize]]
		_fine_t = FINISH_ROLL
		state = "finish"
		arrow.visible = false
		hud.flash("FINISH!", FINISH_ROLL)
		return


## Laps the car has completed (race-path index it is heading to: a lap ends on point lap_points, 2*lap_points...).
func _laps_done(c: Car) -> int:
	var wp := player_wp if c == player else (race_path.size() if c.finished else c.wp_index)
	return clampi((wp - 1) / lap_points, 0, laps)


## Notes the time of every lap the car has just completed, and tells the player about his.
func _count_laps(c: Car) -> void:
	var ends: Array = _lap_ends.get(c, [])
	var done := _laps_done(c)
	if done <= ends.size():
		return
	while ends.size() < done:
		ends.append(race_time)
	_lap_ends[c] = ends
	if c == player and done < laps:
		hud.flash("FINAL LAP" if done == laps - 1 else "LAP %d/%d" % [done + 1, laps], 1.5)
		if autotest:
			print("[autotest] LAP %d done at %.1f s" % [done, race_time])


## Durations of the laps the car has completed.
func _lap_times(c: Car) -> Array:
	var out := []
	var prev := 0.0
	for t in _lap_ends.get(c, []):
		out.append(t - prev); prev = t
	return out


## Copies of the effects that first appear during the race (tyre smoke, nitro flame, checkpoint
## ring), shown in front of the camera under the loading page: the phone prepares their drawing
## here instead of stopping for a second or two in the first race (v0.25).
func _warm_effects() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var ahead := camera.global_position - camera.global_transform.basis.z * 8.0
	for source: Node in [player.get("_smoke"), player.get("_flame")]:
		if source is CPUParticles3D:
			var copy := (source as CPUParticles3D).duplicate() as CPUParticles3D
			add_child(copy)
			copy.global_position = ahead
			copy.emitting = true
			out.append(copy)
	var ring := cp_marker.duplicate() as Node3D
	add_child(ring)
	ring.global_position = ahead + Vector3.DOWN * 2.0
	ring.visible = true
	out.append(ring)
	return out


func _on_crash(impact: float, other: Object, car: Car) -> void:
	if autotest:
		print("[autotest] crash %s impact=%.1f other=%s %s at %s" % ["player" if car == player else str(car.driver), impact, other, (other.get_child(1).name if other is Node and other.get_child_count() > 1 else ""), car.global_position.round()])


## Reputation for drifts: counted when a drift ends, see REP_DRIFT.
func _drift_logic(delta: float) -> void:
	if player.drifting:
		_drift_t += delta
		return
	_since_drift += delta
	if _since_drift > REP_COMBO_TIME:
		_combo = 0  # too long since the last drift: the combo is over
		_combo_total = 0
	if _drift_t >= REP_DRIFT_MIN:
		# _since_drift stopped while this drift went on: the gap before it decided the combo above.
		_combo += 1
		var value := REP_DRIFT if _combo <= 5 else REP_DRIFT_LATE
		_combo_total += value
		var bonus := 0
		if _combo == 5:
			bonus = _combo_total  # doubles
		elif _combo == 10:
			bonus = _combo_total * 2  # triples
		_combo_total += bonus
		if bonus > 0:
			_add_rep(value + bonus, "Combo x%d! (%d derapate)" % [2 if _combo == 5 else 3, _combo])
		else:
			_add_rep(value, "Derapata" if _combo == 1 else "Derapata %d" % _combo)
		_since_drift = 0.0
	_drift_t = 0.0


func _add_rep(amount: int, why: String) -> void:
	rep_gained += amount
	SaveGame.reputation += amount
	hud.rep_popup("%s  +%d REP" % [why, amount])
	if autotest:
		print("[autotest] REP +%d %s at %.1f s (race total %d)" % [amount, why, race_time, rep_gained])


func _end(won: bool, title: String, text: String) -> void:
	SaveGame.save_game()
	state = "end"
	player.frozen = true
	arrow.visible = false
	hud.show_end(won, title, text, _risultati())


func _snap_camera() -> void:
	_update_camera(1.0)


func _update_camera(delta: float) -> void:
	if cam_view == CamView.HOOD or cam_view == CamView.BUMPER:
		_update_inside_camera(delta)
		return
	camera.near = 0.1
	var dist := CAM_DIST if cam_view == CamView.CHASE else CAM_CLOSE_DIST
	var height := CAM_HEIGHT if cam_view == CamView.CHASE else CAM_CLOSE_HEIGHT
	var car_pos := player.global_position
	var flat_v := Vector3(player.velocity.x, 0, player.velocity.z)
	# Follow the nose, leaning towards the direction of travel in a drift; hold still when the car
	# is in the air or on its roof so spins and flips stay readable.
	var want := player.heading()
	if flat_v.length() > 8.0 and player.speed > 0.0:
		want = lerp_angle(want, atan2(-flat_v.x, -flat_v.z), 0.35)
	if player.wheels_on_ground > 0 and player.speed > -2.0:
		cam_yaw = lerp_angle(cam_yaw, want, clampf(5.0 * delta, 0.0, 1.0))
	var back := Basis(Vector3.UP, cam_yaw) * Vector3(0, 0, 1)
	# Only the height is smoothed, so bumps in the road don't shake the picture.
	_cam_y = car_pos.y if delta >= 1.0 else lerpf(_cam_y, car_pos.y, clampf(10.0 * delta, 0.0, 1.0))
	var pivot := Vector3(car_pos.x, _cam_y + 1.2, car_pos.z)
	var desired := pivot + back * dist + Vector3(0, height - 1.2, 0)
	# Keep the camera out of buildings: stop it short of anything between it and the car.
	_cam_ray.from = pivot
	_cam_ray.to = desired
	_cam_ray.exclude = [player.get_rid()]
	# Only the world (walls, rocks, buildings) pulls the camera in: a car behind the player used to
	# drag it right up against the boot.
	_cam_ray.collision_mask = TrafficCar.WORLD_LAYER
	var hit := player.get_world_3d().direct_space_state.intersect_ray(_cam_ray)
	var max_dist := pivot.distance_to(desired)
	if not hit.is_empty():
		max_dist = maxf(pivot.distance_to(hit.position) - 0.4, CAM_MIN_DIST)
	_cam_dist = minf(lerpf(_cam_dist, max_dist, clampf(4.0 * delta, 0.0, 1.0)), max_dist)
	# Placed straight from the car's position every frame (only the angle is smoothed), so the
	# camera never lags further behind as the speed grows.
	camera.global_position = pivot + (desired - pivot).normalized() * _cam_dist
	var look := car_pos + Vector3(0, 1.0, 0) - back * CAM_LOOK_AHEAD
	camera.look_at(look, Vector3.UP)
	var fov := CAM_FOV_NITRO if player.using_nitro else CAM_FOV
	camera.fov = lerpf(camera.fov, fov, clampf(3.0 * delta, 0.0, 1.0))


## Bonnet and bumper views: fixed to the car (they tilt and roll with it), placed from the size of
## the car model, so a pickup and a sports car both put the eye in a sensible spot.
func _update_inside_camera(delta: float) -> void:
	var b := _car_box
	var eye: Vector3
	if cam_view == CamView.HOOD:
		# Over the middle of the bonnet, a little above it, so the road starts right past the nose.
		eye = Vector3(b.get_center().x, b.position.y + b.size.y * 0.74, b.position.z + b.size.z * 0.2)
	else:
		# Low on the ground, in the middle, just in front of the bumper.
		eye = Vector3(b.get_center().x, b.position.y + CAM_BUMPER_HEIGHT, b.position.z - CAM_BUMPER_AHEAD)
	camera.near = 0.05
	camera.global_transform = player.global_transform * Transform3D(Basis(), eye)
	var fov := CAM_FOV_INSIDE + (CAM_FOV_NITRO - CAM_FOV if player.using_nitro else 0.0)
	camera.fov = lerpf(camera.fov, fov, 1.0 if delta >= 1.0 else clampf(3.0 * delta, 0.0, 1.0))
	# The chase camera starts from here if the player goes back to it.
	cam_yaw = player.heading()
	_cam_y = player.global_position.y


func _update_hud() -> void:
	var fast := clampf((absf(player.speed) - 24.0) / 18.0, 0.0, 1.0)
	hud.speed_lines.material.set_shader_parameter("amount", 1.0 if player.using_nitro else fast * 0.8)
	hud.dashboard.set_values(absf(player.speed) * 3.6, player.rpm, Car.REDLINE_RPM + 200.0, player.gear, player.nitro, player.using_nitro)
	hud.aids.set_values(player.abs_on, player.tcs_on, player.abs_active, player.tcs_active, get_process_delta_time())
	var lines := PackedStringArray()
	lines.append("POSITION %d/%d" % [_player_position(), racers.size() + 1])
	lines.append("LAP %d/%d" % [mini(_laps_done(player) + 1, laps), laps])
	lines.append("RACE %s" % _fmt_time(race_time))
	hud.info_label.text = "\n".join(lines)
	hud.minimap.set_cars(player, racers)
	_aggiorna_classifica()
	if arrow.visible:
		var t := race_path[mini(player_wp + 2, race_path.size() - 1)]
		var to := t - player.global_position
		to.y = 0
		if to.length() > 1.0:
			arrow.global_position = player.global_position + to.normalized() * 9.0 + Vector3(0, 3.4, 0)
			arrow.look_at(arrow.global_position + to, Vector3.UP)


func _player_position() -> int:
	var mine := _progress(player_wp if not finish_order.has(player) else race_path.size(), player)
	var pos := 1
	for r in racers:
		if r.finished and not finish_order.has(player):
			pos += 1
		elif not r.finished and _progress(r.wp_index, r) > mine:
			pos += 1
	return pos


func _progress(wp: int, car: Car) -> float:
	if wp >= race_path.size():
		return 1e9
	return wp * 10000.0 - car.global_position.distance_to(race_path[wp])


func _fmt_time(t: float) -> String:
	return "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)]


# ---------- Automated test run (headless or screenshots) ----------

func _autopilot() -> void:
	# Drive the player like a racer, along the race path, to exercise every system.
	var dt := get_physics_process_delta_time()
	if _auto_wp < race_path.size():
		if player.global_position.distance_to(race_path[_auto_wp]) < AI_ADVANCE_RADIUS and _auto_wp + 1 < race_path.size():
			_auto_wp += 1
		var after := race_path[_auto_wp + 1] if _auto_wp + 1 < race_path.size() else Vector3.INF
		var aim := race_path[_auto_wp]
		var prev := race_path[_auto_wp - 1]
		var dir := (aim - prev).normalized()
		var side := Vector3(-dir.z, 0, dir.x)
		if _hold_lat == INF:
			_hold_lat = (player.global_position - prev).dot(side)
		# Like a person at the start: keep the grid lane for the first 8 s (that is when the rivals
		# used to push the player aside), then follow the racing line. The push is how far the
		# player ends up from that lane meanwhile.
		if race_time < 8.0:
			aim += side * _hold_lat
			_max_push = maxf(_max_push, absf((player.global_position - prev).dot(side) - _hold_lat))
		player._steer_towards(aim, dt, after)
	_count_contacts()


## Counts every new touch between two racing cars (in the first 10 s of the race and over the
## whole race, and those against the player) and between a racing car and a driving traffic car.
func _count_contacts() -> void:
	if state != "race":
		return
	var now := {}
	for c: Car in [player] + racers:
		for o in c.get_colliding_bodies():
			if not (o is Car or o is TrafficCar):
				continue
			if o is TrafficCar and (o as TrafficCar).crashed and not _touching.has([c, o]):
				continue  # a wreck lying on the road is not traffic driving into the race
			var key := [c, o] if o is TrafficCar or c.get_instance_id() < o.get_instance_id() else [o, c]
			if now.has(key):
				continue  # the same touch seen from the other car
			now[key] = true
			if _touching.has(key):
				continue
			if o is TrafficCar:
				_contacts["traffic"] += 1
			else:
				_contacts["race_car"] += 1
				if race_time < 10.0:
					_contacts["start_car"] += 1
				if c == player or o == player:
					_contacts["player_car"] += 1
				var rel: Vector3 = c.global_transform.basis.inverse() * (o.global_position - c.global_position)
				print("[autotest] CONTACT car-car at %.1f s: %s / %s  rel(x=%.1f z=%.1f) v=%.1f/%.1f steer=%.2f/%.2f brake=%.1f/%.1f" % [race_time, _car_name(c), _car_name(o), rel.x, rel.z, c.speed, o.speed, c.in_steer, o.in_steer, c.in_brake, o.in_brake])
	_touching = now


## Seconds the autotest runs (--testtime=N, 150 by default).
func _test_limit() -> float:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--testtime="):
			return float(a.substr(11))
	return 220.0  # v0.30: the race on the tropical island lasts up to 2:25


func _car_name(c: Car) -> String:
	return "player" if c == player else ("rival %d" % racers.find(c) if c.driver == Car.Driver.RACER else "?")


## Test of the crash physics (--ram): throws the player sideways into the nearest driving
## traffic car at 25 m/s and prints how both move off.
func _ram_traffic() -> void:
	var best: TrafficCar
	for tc: TrafficCar in get_tree().get_nodes_in_group("traffic"):
		if not tc.crashed and (best == null or tc.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position)):
			best = tc
	if best == null:
		return
	var side := best.global_transform.basis.x
	# Traffic keeps right, so the open road is on its left.
	player.place(best.global_position - side * 9.0, side)
	player.linear_velocity = side * 25.0
	print("[autotest] RAM traffic at %s mass=%.0f" % [best.global_position.round(), best.mass])
	await get_tree().create_timer(0.6).timeout
	print("[autotest] RAM after 0.6s: traffic v=%.1f crashed=%s up=%.2f | player v=%.1f up=%.2f" % [best.linear_velocity.length(), best.crashed, best.global_transform.basis.y.y, player.linear_velocity.length(), player.global_transform.basis.y.y])


## 10/12/2026 test of the B key (Stefano: "I was almost vertical against a wall and nothing happened"): throws
## the car off the road upside down (tetto) or nose up (muso), waits for it to stop, really presses B (a keyboard
## event, like the player) and measures where and how it ended up. With --shots it takes photos before and after.
func _prova_reset_passo(tipo: String, delta: float) -> void:
	_prova_reset_t += delta
	var m := city as Mountain
	if _prova_reset == 0:
		_prova_reset = 1; _prova_reset_t = 0.0
		player.manual_recovery = true
		var k := m.nearest(player.global_position)
		var f: Vector3 = m.tangents[k]
		var b := Basis.looking_at(Vector3(f.x, 0, f.z).normalized(), Vector3.UP)
		b = b.rotated(b.z, PI) if tipo == "tetto" else b.rotated(b.x, PI * 0.47)
		var p: Vector3 = m.pts[k] + m._right(k) * (m.rail_offset + 6.0)
		player.global_transform = Transform3D(b, Vector3(p.x, m.ground_height(p.x, p.z) + 2.5, p.z))
		player.linear_velocity = Vector3.ZERO; player.angular_velocity = Vector3.ZERO
		print("[autotest] RESET TEST %s: car thrown off the road at %s" % [tipo, player.global_position.round()])
	elif _prova_reset == 1 and _prova_reset_t > 3.0:
		print("[autotest] RESET TEST before B: %s" % _stato_reset())
		if screenshot_dir != "": get_viewport().get_texture().get_image().save_png("%s/reset_%s_prima.png" % [screenshot_dir, tipo])
		for giu in [true, false]:
			var ev := InputEventKey.new(); ev.physical_keycode = KEY_B; ev.keycode = KEY_B; ev.pressed = giu
			Input.parse_input_event(ev)
		_prova_reset = 2; _prova_reset_t = 0.0
	elif _prova_reset == 2 and _prova_reset_t > 0.5:
		print("[autotest] RESET TEST after B: %s" % _stato_reset())
		if screenshot_dir != "": get_viewport().get_texture().get_image().save_png("%s/reset_%s_dopo.png" % [screenshot_dir, tipo])
		_prova_reset = 3
		player.manual_recovery = false


## 10/12/2026 crash test: a fixed wall in front of the car, the car launched straight at the wall at URTI_PROVA km/h,
## one every 3 s. The damage is printed by _on_danni ([autotest] DANNI ...): it is compared with Car.danno_urto().
func _prova_urti_passo(delta: float) -> void:
	_prova_danni_t += delta
	if _prova_danni == 0:
		for r in racers: r.frozen = true
		_prova_danni = 1; _prova_danni_t = 99.0
	var k := (_prova_danni - 1) / 2
	if k >= URTI_PROVA.size():
		print("[autotest] CRASH TEST over: total damage %.1f%%" % player.danni)
		_prova_danni = 99
		return
	var m := city as Mountain
	if _prova_danni % 2 == 1 and _prova_danni_t > 3.0:
		# put the car stopped on the road and the wall 12 m ahead
		player.danni = 0.0
		var kk := m._k(m.nearest(player.global_position) + 40)
		var f: Vector3 = m.tangents[kk]; f.y = 0.0; f = f.normalized()
		player.place(m.pts[kk] + Vector3(0, 0.5, 0), f)
		if _muro == null:
			_muro = StaticBody3D.new(); _muro.collision_layer = 1; _muro.collision_mask = 0
			var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(14, 6, 1); cs.shape = bx
			_muro.add_child(cs); add_child(_muro)
		_muro.global_transform = Transform3D(Basis.looking_at(f, Vector3.UP), m.pts[kk] + f * 14.0 + Vector3(0, 2.5, 0))
		_prova_danni += 1; _prova_danni_t = 0.0
	elif _prova_danni % 2 == 0 and _prova_danni_t > 0.1 and _prova_danni_t < 0.2:
		player.linear_velocity = -player.global_transform.basis.z * URTI_PROVA[k] / 3.6
		print("[autotest] CRASH TEST: launched at %.0f km/h, expected %.1f%%" % [URTI_PROVA[k], Car.danno_urto(URTI_PROVA[k])])
		_prova_danni_t = 0.2
	elif _prova_danni % 2 == 0 and _prova_danni_t > 2.5:
		# 11/12: photo after every hit (the visible damage adds up: player.danni goes back to 0, the sheet metal does not)
		if screenshot_dir != "":
			get_viewport().get_texture().get_image().save_png("%s/urto_%d_%03d.png" % [screenshot_dir, k, int(URTI_PROVA[k])])
		_prova_danni += 1; _prova_danni_t = 99.0


## 10/12 test of 90% and 100%: damage at 89 + a light hit, then full throttle for 8 s (no more than 40 km/h), then more
## damage up to 100: race over by retirement (WRECKED), no prize.
func _prova_danni_passo(delta: float) -> void:
	_prova_danni_t += delta
	if _prova_danni == 0:
		for r in racers: r.frozen = true
		player.place(player.global_position + Vector3(0, 0.5, 0), -player.global_transform.basis.z)
		player.danni = 89.0
		_prova_danni = 1; _prova_danni_t = 0.0
	elif _prova_danni == 1 and _prova_danni_t > 1.0:
		player.aggiungi_danno(2.0)
		_prova_danni = 2; _prova_danni_t = 0.0; _vel_max_danni = 0.0
	elif _prova_danni == 2:
		_vel_max_danni = maxf(_vel_max_danni, player.speed * 3.6)
		if _prova_danni_t > 8.0:
			print("[autotest] 90%% TEST: damage %.0f%%, top speed in 8 s of full throttle %.1f km/h" % [player.danni, _vel_max_danni])
			if screenshot_dir != "": get_viewport().get_texture().get_image().save_png("%s/danni_91.png" % screenshot_dir)
			player.aggiungi_danno(20.0)
			_prova_danni = 3; _prova_danni_t = 0.0
	elif _prova_danni == 3 and _prova_danni_t > 0.3:
		print("[autotest] 100%% TEST: damage %.0f%%, retired=%s, state=%s, prize on arrival=%s" % [player.danni, player.ritirata, state, _fine_gara])
		_prova_danni = 99


func _stato_reset() -> String:
	var m := city as Mountain
	var k := m.nearest(player.global_position)
	var dal_centro := absf((player.global_position - m.pts[k]).dot(m._right(k)))
	var dir := _race_direction(player.global_position)
	return "from the road centre %.1f m (asphalt up to %.1f), above the road %.1f m, upright %.2f, towards the race %.2f, speed %.1f" % [
		dal_centro, m.road_half, player.global_position.y - m.pts[k].y, player.global_transform.basis.y.y,
		(-player.global_transform.basis.z).normalized().dot(dir.normalized()), player.linear_velocity.length()]


func _autotest_tick(delta: float) -> void:
	_test_t += delta
	if screenshot_dir != "" and _shots_taken < 6 and _test_t > 1.0 + _shots_taken * 6.0:
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/shot_%s_%d.png" % [screenshot_dir, level, _shots_taken])
		_shots_taken += 1
	if int(_test_t * 2.0) != int((_test_t - delta) * 2.0):
		print("[autotest] t=%.1f state=%s speed=%.1f wp=%d lap=%d pos=%s wheels=%d up=%.2f in=(%.1f,%.1f,%.1f,%s)" % [_test_t, state, player.speed, player_wp, _laps_done(player), player.global_position.round(), player.wheels_on_ground, player.global_transform.basis.y.y, player.in_throttle, player.in_brake, player.in_steer, player.in_handbrake])
	for a in OS.get_cmdline_user_args():
		# 10/12: --fotoa=40,90,150 photos of the race at those seconds (standings with the gaps)
		if a.begins_with("--fotoa=") and screenshot_dir != "":
			for v in a.substr(8).split(","):
				if _test_t >= float(v) and _test_t - delta < float(v):
					get_viewport().get_texture().get_image().save_png("%s/gara_%s_%03d.png" % [screenshot_dir, level, int(float(v))])
		# 8/12 evening, shortcut test: --provataglio=N after 8 seconds moves the car N hundredths of a lap further on,
		# as if it had rejoined the circuit from an inner road; the lap must still count.
		if a.begins_with("--provataglio=") and state == "race" and _test_t > 8.0 and not _taglio_provato:
			_taglio_provato = true
			var kk := mini(player_wp + int(lap_points * float(a.substr(14)) / 100.0), race_path.size() - 3)
			player.place(race_path[kk] + Vector3(0, 0.6, 0), race_path[kk + 1] - race_path[kk])
			_auto_wp = kk + 1
			print("[autotest] shortcut test: car moved from wp %d to wp %d" % [player_wp, kk])
		if a == "--provaurti" and state == "race" and _test_t > 6.0 and _prova_danni < 99:
			_prova_urti_passo(delta)
		if a == "--provadanni" and (state == "race" or state == "finish") and _test_t > 6.0 and _prova_danni < 99:
			_prova_danni_passo(delta)
		if a.begins_with("--provareset=") and state == "race" and _test_t > 10.0 and _prova_reset < 3:
			_prova_reset_passo(a.substr(13), delta)
		if a.begins_with("--aidshot=") and screenshot_dir != "" and state == "race" and _shots_taken < 99:
			# Test aid: a picture of the ABS/TCS keys and tag while an aid is correcting the car.
			# --aidshot=<name>@<n>: after the n-th intervention, once it has been on screen a moment.
			var working := maxf(hud.aids.abs_level, hud.aids.tcs_level) > 0.4 and hud.aids.abs_count + hud.aids.tcs_count >= int(a.get_slice("@", 1))
			_aidshot_t = _aidshot_t + delta if working else 0.0
			if _aidshot_t > 0.12:
				get_viewport().get_texture().get_image().save_png("%s/aid_%s.png" % [screenshot_dir, a.substr(10).get_slice("@", 0)])
				_shots_taken = 99
	if OS.get_cmdline_user_args().has("--ram") and int(_test_t / 4.0) != int((_test_t - delta) / 4.0):
		_ram_traffic()
	if state == "race":
		while _incrociate_giri.size() <= _laps_done(player): _incrociate_giri.append(0)
		for tc: TrafficCar in get_tree().get_nodes_in_group("traffic"):
			var chiave := "%d/%d" % [tc.get_instance_id(), _laps_done(player)]
			if not _incrociate.has(chiave) and tc.global_position.distance_to(player.global_position) < 15.0:
				_incrociate[chiave] = true; _incrociate_giri[_laps_done(player)] += 1
	if int(_test_t / 5.0) != int((_test_t - delta) / 5.0):
		print("[autotest]   render: %d triangles, %d draw calls, %.0f fps" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), Engine.get_frames_per_second()])
		var wrecks := 0
		for tc: TrafficCar in get_tree().get_nodes_in_group("traffic"):
			wrecks += 1 if tc.crashed else 0
		print("[autotest]   traffic %d cars, %d wrecked" % [get_tree().get_nodes_in_group("traffic").size(), wrecks])
		for r in racers:
			print("[autotest]   racer wp=%d speed=%.1f pos=%s up=%.2f" % [r.wp_index, r.speed, r.global_position.round(), r.global_transform.basis.y.y])
	if state == "end" and screenshot_dir != "" and _foto_fine < 0.5:
		# 10/12: the photo of the end-of-race screen (standings with the names), half a second after it appeared
		_foto_fine += delta
		if _foto_fine >= 0.5:
			get_viewport().get_texture().get_image().save_png("%s/fine_%s.png" % [screenshot_dir, level])
		return
	if state == "end" or _test_t > _test_limit():
		print("[autotest] END state=%s title=%s text=%s" % [state, hud.end_title.text, hud.end_text.text.replace("\n", " | ")])
		print("[autotest] traffic cars crossed per lap: %s" % [_incrociate_giri])
		print("[autotest] RISULTATI %s" % [_risultati()])
		print("[autotest] SPLIT TIMES player %s" % [_intertempi.get(player, [])])
		# 11/12: the rivals too (to compare the times before/after the changes to their driving)
		for r in racers:
			var it: Array = _intertempi.get(r, [])
			print("[autotest] SPLIT TIMES rival %d %s" % [int(r.get_meta("pilota", 0)), "%d points, last %.1f s" % [it.size(), it[-1]] if not it.is_empty() else "none"])
		print("[autotest] aids abs=%s tcs=%s interventions abs=%d tcs=%d" % [player.abs_on, player.tcs_on, hud.aids.abs_count, hud.aids.tcs_count])
		print("[autotest] CONTACTS start(10s) car-car=%d, race car-car=%d (player %d), racer-traffic=%d, player pushed %.1f m off its lane in the first 8 s" % [_contacts["start_car"], _contacts["race_car"], _contacts["player_car"], _contacts["traffic"], _max_push])
		for r in racers:
			print("[autotest] racer wp=%d finished=%s pos=%s" % [r.wp_index, r.finished, r.global_position.round()])
		get_tree().quit()


# ---------- Tropical Race: new driving interface (4/12, designed by Stefano on 3/12) ----------
var hud_guida: HudGuida
var _t_classifica := 0.0

## Hexagonal minimap, mirror, neon dashboard and standings (hud_guida.gd) instead of the speedometer,
## ABS/TCS buttons, map and texts at the top left of the old HUD. The time at the top, the messages and the pause stay.
func _crea_hud_guida() -> void:
	hud.interfaccia_nuova = true   # 8/12: the old dashboard must not come back after the pause
	for n in [hud.dashboard, hud.aids, hud.aid_tag, hud.minimap, hud.info_label, hud.pause]: n.visible = false
	# the time left at the top centre (5/12: the mirror is gone)
	var k := get_viewport().get_visible_rect().size.y / 1080.0
	hud.clock_label.visible = false; hud.clock_bonus_label.visible = false   # 6/12: no more countdown stopwatch
	hud.message_label.offset_top = 160 * k; hud.message_label.offset_bottom = 240 * k
	var strato := CanvasLayer.new(); strato.layer = 0; add_child(strato)
	hud_guida = HudGuida.new(); strato.add_child(hud_guida); hud_guida.collega(player)
	hud_guida.minimappa.avversari = racers   # 5/12: red arrows of the rivals on the minimap
	# circuit map: the top-down photo (tools/fotografa_circuito.tscn -> assets/minimappe/<circuit>.png/.json);
	# if it is missing, the drawing of the track
	var foto := "res://assets/minimappe/%s.png" % level
	if ResourceLoader.exists(foto) and FileAccess.file_exists("res://assets/minimappe/%s.json" % level):
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/minimappe/%s.json" % level))
		hud_guida.minimappa.imposta(load(foto), Vector2(float(info.centro[0]), float(info.centro[1])), float(info.lato))
		return
	var lo := Vector2(INF, INF); var hi := Vector2(-INF, -INF)
	for p in race_path: lo = lo.min(Vector2(p.x, p.z)); hi = hi.max(Vector2(p.x, p.z))
	var centro := (lo + hi) / 2.0; var lato := maxf(hi.x - lo.x, hi.y - lo.y) + 1200.0
	var N := 1024
	var img := Image.create(N, N, false, Image.FORMAT_RGB8); img.fill(Color(0.24, 0.42, 0.22))
	var pts := PackedVector2Array()
	for p in race_path: pts.append((Vector2(p.x, p.z) - centro + Vector2(lato, lato) / 2.0) / lato * N)
	for raggio_col in [[7.0, Color(0.08, 0.08, 0.1)], [4.5, Color(0.92, 0.92, 0.9)]]:
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]; var b: Vector2 = pts[i + 1]; var n := int(a.distance_to(b)) + 1
			for j in n + 1:
				var q := a.lerp(b, float(j) / n); var r: float = raggio_col[0]
				img.fill_rect(Rect2i(int(q.x - r / 2), int(q.y - r / 2), int(r), int(r)), raggio_col[1])
	img.generate_mipmaps()
	hud_guida.minimappa.imposta(ImageTexture.create_from_image(img), centro, lato)

## 10/12 (Stefano): standings of the end-of-race screen, with the drivers' full names. Whoever has not arrived yet
## stays in the order they are racing in, without a time.
func _risultati() -> Array:
	var out := []
	for i in _ultimo_ordine.size():
		var c: Car = _ultimo_ordine[i]
		var nome := SaveGame.nome_giocatore(true) if c == player else nome_pilota(int(c.get_meta("pilota", 0)), true)
		var arrivato := finish_order.has(c)
		out.append([i + 1, nome, "DNF" if c.ritirata else (_fmt_time(_arrivi[c]) if arrivato and _arrivi.has(c) else "RACING"), c == player])
	return out


## 10/12: records the time of every car at every measuring point it has passed (see _punti_intertempo).
func _segna_intertempi() -> void:
	for c: Car in [player] + racers:
		var wp: int
		if c == player: wp = race_path.size() if finish_order.has(player) else player_wp
		else: wp = race_path.size() if c.finished else c.wp_index
		var lista: Array = _intertempi.get(c, [])
		while lista.size() < _punti_intertempo.size() and wp > _punti_intertempo[lista.size()]:
			lista.append(race_time)
		_intertempi[c] = lista


## 10/12 (Stefano): gap of every driver in the standings, measured at the last point they passed: for the leader the
## lead over the second, for the others the gap to the leader. [text, arrow]: arrow 1 = gained since the previous
## point (green up), -1 = lost (red down), 0 = no arrow.
func _distacchi(ordine: Array) -> Array:
	var out := []
	for i in ordine.size():
		out.append(["", 0])
	if ordine.size() < 2: return out
	var primo: Array = _intertempi.get(ordine[0], [])
	for i in ordine.size():
		var c: Car = ordine[i]
		if c.ritirata:
			out[i] = ["DNF", 0]   # 10/12: retired because of damage
			continue
		if i == 0:
			continue   # 10/12 (Stefano): the leader has no gap, we start from the second
		# the leader is measured against the second (at the points the second has passed), the others against the leader
		var mio: Array = _intertempi.get(ordine[1] if i == 0 else c, [])
		var s := mio.size() - 1
		if s < 0 or primo.size() <= s: continue
		var d: float = mio[s] - primo[s]
		var testo := ("-" if i == 0 else "+") + (("%.1fs" % d) if d < 60.0 else ("%d:%04.1f" % [int(d) / 60, fmod(d, 60.0)]))
		var freccia := 0
		if s >= 1:
			var prima: float = mio[s - 1] - primo[s - 1]
			# for the leader a growing lead = gaining; for the others a shrinking gap = gaining
			var meglio := d - prima if i == 0 else prima - d
			freccia = 1 if meglio > 0.05 else (-1 if meglio < -0.05 else 0)
		out[i] = [testo, freccia]
	return out


## Standings on the right: the real race positions (player and rivals), updated 4 times a second.
func _aggiorna_classifica() -> void:
	if hud_guida == null: return
	# 5/12: times at the top left, every frame. For now every race is a single lap: when the lap is over, its
	# time stays and the lap 2 stopwatch waits (the real laps come with the number of laps per circuit).
	var arrivato := finish_order.has(player)
	var tempo: float = _arrivi.get(player, race_time)
	if laps > 1:
		hud_guida.tempi.imposta(tempo, _lap_times(player))
	else:
		hud_guida.tempi.imposta(tempo, [], true, 1.0 if arrivato else clampf(float(player_wp - 1) / maxf(race_path.size() - 1, 1.0), 0.0, 1.0))
	_t_classifica += get_process_delta_time()
	if _t_classifica < 0.25: return
	_t_classifica = 0.0
	# 5/12: everyone's lap time (for now a single lap: it runs until they arrive, then stays still)
	for c in finish_order:
		if not _arrivi.has(c): _arrivi[c] = race_time
	var righe := []
	righe.append([_progress(player_wp if not finish_order.has(player) else race_path.size(), player), SaveGame.nome_giocatore(false), true, _arrivi.get(player, race_time), player])
	for r in racers:
		var nome: String = nome_pilota(int(r.get_meta("pilota", 0)), false)
		righe.append([_progress(r.wp_index, r) if not r.finished else 1e9 - finish_order.find(r), nome, false, _arrivi.get(r, race_time), r])
	if finish_order.has(player): righe[0][0] = 1e9 - finish_order.find(player)
	# 10/12: whoever retired because of damage drops to the bottom (DNF)
	for rg in righe:
		if (rg[4] as Car).ritirata: rg[0] = -1e12 + rg[0]
	righe.sort_custom(func(a, b): return a[0] > b[0])
	var nomi := []; var io := 0; var tempi := []; var ordine := []
	_ultimo_ordine = ordine
	for i in righe.size():
		nomi.append(righe[i][1])
		ordine.append(righe[i][4])
		var t: float = righe[i][3]
		var auto: Car = righe[i][4]
		if laps > 1 and not finish_order.has(auto):
			var ends: Array = _lap_ends.get(auto, [])
			t = race_time - (ends[-1] if not ends.is_empty() else 0.0)   # time of the current lap
		tempi.append("DNF" if auto.ritirata else "%d:%05.2f" % [int(t) / 60, fmod(t, 60.0)])
		if righe[i][2]: io = i
	var titolo := "LAP %d/%d" % [mini(_laps_done(player) + 1, laps), laps] if laps > 1 else "ROUTE"
	hud_guida.classifica.imposta(titolo, nomi, io, tempi, _distacchi(ordine))


## 6/12/2026 (Stefano): after the finish line the car goes on by itself, without throttle, following the road.
func _dopo_traguardo() -> void:
	var m := city as Mountain
	var avanti := player.global_position - player.global_transform.basis.z * 20.0
	if m:
		avanti = m.pts[m._k(m.nearest(player.global_position) + 12)]
	var verso := avanti - player.global_position
	verso.y = 0.0
	player.in_throttle = 0.15
	player.in_brake = 0.0
	player.in_nitro = false
	player.in_handbrake = false
	player.in_steer = clampf(player.global_transform.basis.x.dot(verso.normalized()) * 2.5, -1.0, 1.0)


## 6/12/2026 (Stefano: "a FINISH sign on the ground... in the circuits too... and on routes"): a band of white
## and black chequers across the road, with FINISH painted just before it, on the finish line (on circuits it is the start line).
func _scritta_finish() -> void:
	if race_path.size() < 2:
		return
	var p := race_path[race_path.size() - 1]
	var dir := p - race_path[race_path.size() - 2]
	dir.y = 0.0
	dir = dir.normalized()
	var m := city as Mountain
	var largo := 2.0 * (m.road_half if m else 6.0)
	if m:
		var k := m.nearest(p)
		p = m.pts[k]
		dir = Vector3(m.tangents[k].x, 0, m.tangents[k].z).normalized()
	var base := Transform3D(Basis.looking_at(dir, Vector3.UP), p + Vector3(0, 0.06, 0))
	# chequers: 2 rows of squares
	var img := Image.create(256, 32, false, Image.FORMAT_RGB8)   # large: stays sharp even when filtered
	for x in 256:
		for y in 32:
			img.set_pixel(x, y, Color(0.92, 0.92, 0.92) if (x / 16 + y / 16) % 2 == 0 else Color(0.05, 0.05, 0.05))
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var pm := PlaneMesh.new()
	pm.size = Vector2(largo, largo / 8.0)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = base
	add_child(mi)
	var scritta := Label3D.new()
	scritta.text = "FINISH"
	scritta.font_size = 256
	scritta.pixel_size = largo / 2400.0
	scritta.outline_size = 24
	scritta.outline_modulate = Color(0.05, 0.05, 0.05)
	scritta.double_sided = true
	scritta.shaded = false
	# lying on the road, readable when arriving: 6 m before the line, in the race direction
	scritta.transform = base * Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.0, 6.0))
	add_child(scritta)
