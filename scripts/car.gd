class_name Car
extends RigidBody3D
## Car shared by the player and the AI racers.
## A rigid body carried by four wheels. Each wheel is a short cylinder cast down from its mount
## (so it rolls up onto a kerb instead of hitting it), with a spring-damper suspension and a tyre
## that pushes along and across the road, limited by the load on that wheel. The engine pushes
## through the driven wheels (front, rear or all four) and the front wheels turn by the steering
## angle, so the car goes where its wheels point. Jumps, landings and crashes come out of the
## physics engine; a light yaw assist keeps it fun to drive.
## Each frame a controller fills the in_* inputs; _physics_process turns them into forces.

signal crashed(impact: float, other: Object)
## 10/12/2026 (Stefano): danni. quanto = punti percentuali appena presi, totale = danni dell'auto (0-100)
signal danneggiata(quanto: float, totale: float)
## Emitted once the car has been off the ground for JUMP_MIN_AIR seconds (bumps don't count).
signal took_off
## Emitted when a wheel touches down after a jump; impact_speed is the downward speed in m/s.
signal landed(air_time: float, impact_speed: float)

enum Driver { PLAYER, RACER }

const WHEEL_X := 0.86
const WHEEL_Z := 1.35
const MOUNT_Y := 0.55
const JUMP_MIN_AIR := 0.15
## Tyre width, for the wheel cylinder.
const TYRE_WIDTH := 0.18
## A contact whose normal is flatter than this is the side of a wall or a guardrail, not ground:
## the wheel ignores it and the body collides instead.
const MIN_GROUND_NORMAL := 0.25
## Engine and gearbox, for the dashboard and the gear changes. Each gear tops out at this share of
## max_speed (the last one a little past it, for nitro). Long gears: on a 220 km/h car first runs
## to about 70 km/h and sixth cruises at 150 km/h near 5500 rpm.
const GEAR_TOPS := [0.32, 0.5, 0.66, 0.8, 0.92, 1.04]
## Pull in the higher gears drops like a real gearbox (force ~ ratio^GEAR_PULL), so each gear lasts.
const GEAR_PULL := 0.55
## Steering narrows from walking pace up to this speed (m/s), then stays at max_steer_high.
const STEER_FADE_SPEED := 45.0
const IDLE_RPM := 900.0
const REDLINE_RPM := 7800.0
const SHIFT_TIME := 0.12
## The wheel cast starts this far above the mount.
const CAST_LIFT := 0.25
## Car the player picked in the garage (CarCatalog id); it keeps its own colours.
static var player_body := "phoenix_455"
## Model of an AI racer, set before setup(): one of rival_bodies().
var racer_body := ""

## The rivals drive the garage cars (Stefano, 2026-11-05), all but the one the player picked.
static func rival_bodies() -> Array:
	var out := CarCatalog.GARAGE.filter(func(id: String) -> bool: return id != player_body)
	return out if not out.is_empty() else CarCatalog.GARAGE.duplicate()


var driver: Driver = Driver.PLAYER
var frozen := true:
	set(value):
		frozen = value
		freeze = value

# ---- Tuning (SI units: kg, m, s, N). 60 m/s is about 215 km/h. ----
## v0.22 (Stefano: "più peso, più chili"): the cars weigh 1.5 times what they did (1800 kg).
## Engine, brakes, springs, dampers, drag and downforce grew by the same factor, so the car
## accelerates, corners and rides as before, but in a crash it gets pushed around much less.
const WEIGHT := 1.5
var max_speed := 60.0
var engine_force := 11000.0 * WEIGHT
## Tyre brake (v0.22: +20%), plus BRAKE_ASSIST below.
var brake_force := 18000.0 * WEIGHT
var reverse_max := 10.0
## Nitro (v0.22, Stefano: "da aumentare tantissimo"): higher top speed, stronger engine, and a
## push of NITRO_PUSH m/s² straight from the bottle that does not care about the gear.
var nitro_mult := 1.3
var nitro_force_mult := 2.6
const NITRO_PUSH := 5.5
var gravity_mult := 1.5
## Extra gravity while the car rises in the air (in g), so a car thrown by a crash or a ramp
## doesn't fly as high or as far.
const AIR_GRAVITY := 0.8
## Brake help on top of the tyres (m/s² at full pedal): the tyres share their grip between
## braking and turning, so in a bend the pedal alone did almost nothing (Stefano: "il freno non
## lavora minimamente"). With it a full stop from 200 km/h takes about 2.5 s.
const BRAKE_ASSIST := 9.0
var spring_rest := 0.3
var wheel_radius := 0.35
var spring_k := 45000.0 * WEIGHT
var damper := 4200.0 * WEIGHT
## Extension is damped harder than compression, like a real shock absorber, so hard landings
## don't throw the car back into the air.
var rebound_ratio := 1.8
var bump_stop := 0.08
var grip := 1.15
## Rear grip with the handbrake pulled (front 1.15). v0.22: 0.5 -> 0.75, the car slides
## instead of spinning round (Stefano: "il freno a mano manda l'auto fuori controllo").
var handbrake_rear_grip := 0.75
## Share of the engine force on the front wheels: 0 rear-wheel drive, 1 front-wheel drive.
var front_drive := 0.35
## Front wheel angle at full lock, at walking pace and at top speed.
var max_steer_low := deg_to_rad(38)
var max_steer_high := deg_to_rad(9)
## The player's steering is 30% gentler than the AI's (Stefano found it too twitchy).
const PLAYER_STEER := 0.7
## 4/12/2026 (Stefano: "sopra i 100 all'ora non curva"): misurato con tools/sterzo_test.gd, a 160 km/h con il TCS
## la curva piu' stretta era di 109 m di raggio, piu' larga delle curve dei circuiti (50-100 m). Per il giocatore la
## tenuta di strada cresce con la velocita' (aria che schiaccia, come nei giochi arcade): da 70 km/h in su fino a
## +HIGH_SPEED_GRIP a 180 km/h.
const HIGH_SPEED_GRIP := 1.0
## Rivals take the corners at this share of the speed the level advises (fewer crashes).
const RACER_CORNER_MARGIN := 0.96   # 6/12 sera: era 0.92
## v0.29 (Stefano: "il pilota in quarta posizione si butta contro l'auto del giocatore"):
## for this many seconds after the green light a rival keeps the lane it started in and only
## then eases over to its own line on the road, so it doesn't cut across the grid.
const LAUNCH_TIME := 6.0
## Sideways room (m, centre to centre) a rival leaves to a car driving alongside it before it
## moves over towards it.
const SIDE_GAP := 3.3
## Sliding (angle between nose and travel, in radians) past which an AI driver catches the slide:
## steers into it and eases off the pedals instead of flooring them.
const SLIDE_CATCH := 0.12
var steer_rate := 4.0
var yaw_assist := 0.55
var downforce := 1.0 * WEIGHT
var drag := 0.42 * WEIGHT
var roll_reduction := 0.75
## Air control (player only): brake lifts the nose, handbrake drops it. Steering does nothing in
## the air: a car has nothing to turn against.
var air_pitch_rate := 3.0
var air_response := 3.0
## Kept for the AI corner-speed estimate: roughly the deceleration of a full brake.
var brake_decel := 11.0

var nitro := 1.0
var nitro_drain := 0.35
var nitro_refill := 0.05

## Driving aids of the player's car (v0.28, Stefano 22/11/2026), switched with R and T; off they
## leave the car exactly as before.
## ABS: braking, each tyre keeps the grip it needs to steer and the brake gets what is left, so a
## full stop in a bend still turns instead of sliding straight on.
## TCS: traction and stability. The engine never asks a tyre for more than the grip left after
## the turn (no wheelspin out of a bend); the turn asked by the steering is held to what the tyres
## can give at that speed (at 180 km/h a full-lock tap used to swing the tail out by 20-25 degrees); a
## car that starts to slide gets its throttle cut and is turned back in line. The handbrake
## switches the stability part off only while it is held (v0.32: no pause after letting go).
var abs_on := false
var tcs_on := false
## How hard each aid is working right now, 0..1 (the HUD shows it).
var abs_active := 0.0
var tcs_active := 0.0
## Sideways slide (degrees between nose and travel) the aids let go before they step in, and the
## extra slide over which the TCS cuts the throttle completely.
const TCS_SLIP_DEG := 4.0
const TCS_SLIP_RANGE := 4.0
## How much harder than usual the aids turn a sliding car back in line.
const AID_YAW_GAIN := 2.5

# Inputs, -1..1 or 0..1.
var in_throttle := 0.0
var in_brake := 0.0
var in_steer := 0.0
var in_handbrake := false
var in_nitro := false

# Read by the game and the AI.
var speed := 0.0
var lateral := 0.0
var drifting := false
var gear := 1  # -1 reverse, 0 neutral, 1..6
var rpm := IDLE_RPM
var using_nitro := false
var wheels_on_ground := 0
var airborne_time := 0.0
var jumping := false
## Position and velocity on the last frame with a wheel on the ground before the current jump.
var takeoff_position := Vector3.ZERO
var takeoff_velocity := Vector3.ZERO
## Rotation in degrees since the wheels left the ground (x pitch, y yaw, z roll, signed), kept
## after landing until the next jump. A backflip is about +360 on x, a full spin to the right -360 on y.
var air_rotation := Vector3.ZERO
## How the last jump ended: tilt of the body from upright and angle between the nose and the
## direction of travel, in degrees. Small values mean a clean landing.
var landing_tilt := 0.0
var landing_slip := 0.0
var velocity: Vector3:
	get:
		return linear_velocity

# AI state
var city: Track
var waypoints: Array[Vector3] = []
var wp_index := 0
var lane_offset := 0.0
## Extra sideways shift a racer takes to get round a traffic car, eased in and out.
var _dodge := 0.0
## Speed limit set by a traffic car blocking both sides of the road (INF when the road is clear).
var _traffic_limit := INF
## 11/12 (Stefano: "aumentiamo la IA che governa gli avversari per fargli evitare gli ostacoli"): spostamento di lato e
## velocita' massima per non finire contro muri, case e oggetti fissi visti coi "baffi" (vedi _evita_ostacoli)
var _ostacolo_shift := 0.0
var _ostacolo_limit := INF
var _baffi_t := 0
## spenti finche' non sono provati (--baffi nelle prove automatiche li accende)
static var baffi_attivi := true
var finished := false
var _stuck := 0.0
var _reverse_t := 0.0
## Racer: sideways place (m from the race path) it stood on the grid, and seconds since the green light.
var _grid_lane := INF
var _race_t := 0.0
## Racer: a car is wheel to wheel with it this frame, too close (see _keep_side_gap).
var _side_lift := false

var _wheel_pos: Array[Vector3] = [
	Vector3(-WHEEL_X, MOUNT_Y, -WHEEL_Z), Vector3(WHEEL_X, MOUNT_Y, -WHEEL_Z),
	Vector3(-WHEEL_X, MOUNT_Y, WHEEL_Z), Vector3(WHEEL_X, MOUNT_Y, WHEEL_Z),
]
var _casts: Array[ShapeCast3D] = []
var _wheel_nodes: Array[Node3D] = []
var _wheel_base_y: Array[float] = []  # height of each wheel pivot in the model (its tyre radius)
var _susp_len: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _steer := 0.0
var _shift_t := 0.0
var _prev_velocity := Vector3.ZERO
var _ray_query := PhysicsRayQueryParameters3D.new()
var _upside_down_t := 0.0
## 6/12 sera (Stefano: "non dobbiamo rimettere in strada l'auto da sola in automatico"): per il giocatore il ripristino
## e' manuale (tasto B, vedi Main._reset_player); l'auto ribaltata non si raddrizza piu' da sola.
## 10/12/2026 (Stefano): DANNI di ogni auto in gara, da 0 a 100 (%). Oggetto distruttibile (guardrail, pali): DANNO_ROTTO.
## Oggetto fisso (case, rocce, muri, scarpate): danno_urto() sulla velocita' contro l'ostacolo. Tra due auto: la stessa
## formula sulla velocita' relativa, meta' a testa. Da DANNI_LENTA in su non supera VEL_DANNEGGIATA; a 100 si ritira.
## Il tasto B non ripara; ogni gara comincia da 0 (auto nuove).
## 11/12 (Stefano: "i danni alle auto sono eccessivi, non sono riuscito a finire nemmeno una gara su 3"): tutto circa a
## meta'. Guardrail 2%; oggetti fissi 7% a 60 km/h + 1,5% ogni 20 km/h (niente sotto 30); tra auto (anche il traffico)
## un quarto della formula per ciascuna. Coni, cartelli e barili che si buttano giu' (corpi rigidi leggeri) non fanno
## danno: prima contavano come un'auto ferma (meta' della formula a ogni cono), e costavano piu' di un muro.
## Un solo danno per urto: un oggetto che resta a contatto (strisciamento) non conta di nuovo.
const DANNO_ROTTO := 2.0
const DANNI_LENTA := 90.0
const VEL_DANNEGGIATA := 40.0 / 3.6
## secondi minimi tra due danni (niente danni a ogni fotogramma mentre si striscia)
const DANNO_PAUSA := 0.5
## gli oggetti toccati al passo di fisica prima: se il contatto continua non e' un urto nuovo
var _a_contatto := {}
## 11/12: registro di ogni urto con danno (user://registro_danni.log, si riscrive a ogni gara)
static var _registro: FileAccess
var danni := 0.0
var ritirata := false
## le prove automatiche che misurano solo gli FPS li spengono (--senzadanni), per arrivare sempre in fondo alla gara
static var danni_attivi := true
var _danno_cd := 0.0
## 10/12: posizione da dare all'auto al prossimo passo di fisica (vedi place)
var _da_mettere: Variant = null
var manual_recovery := false
var _body_on_ground := false

var _model: Node3D
## 11/12: ammaccature, graffi, fumo e cofano che vola (scripts/danni_visivi.gd)
var visivi: DanniVisivi
var _smoke: CPUParticles3D
var _flame: CPUParticles3D
var _fiamma: FiammaNitro
var _tail_mat: StandardMaterial3D
## Player only: the coloured glow under the car. Off in the driver's seat view, where it would
## light up the inside of the car (Main._update_inside_camera).
var _hit_cooldown := 0.0
## AI only: seconds left with the driver thrown by a hit from another car. Meanwhile the tyres
## grip less and the yaw assist is off, so the car is pushed, slides and spins like a real one.
var _knocked := 0.0
var _time := 0.0


func setup(kind: Driver, paint: Color, the_city: Track) -> void:
	add_to_group("cars")
	driver = kind
	city = the_city
	mass = 1200.0 * WEIGHT
	gravity_scale = gravity_mult
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, 0.15, 0)
	# Air drag and rolling resistance are modelled in _apply_vehicle_forces; no engine damping.
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp = 0.8
	can_sleep = false
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 6
	collision_layer = TrafficCar.WORLD_LAYER | TrafficCar.CARS_LAYER
	collision_mask = TrafficCar.WORLD_LAYER | TrafficCar.TRAFFIC_LAYER
	var phys := PhysicsMaterial.new()
	phys.friction = 0.35
	phys.bounce = 0.15
	physics_material_override = phys

	var shape := BoxShape3D.new()
	# Covers the body from the sills to the roof, so a car on its roof rests on it.
	shape.size = Vector3(1.9, 1.15, 4.2)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 1.0
	add_child(col)

	var tyre := CylinderShape3D.new()
	tyre.radius = wheel_radius
	tyre.height = TYRE_WIDTH
	for i in 4:
		# The cylinder lies along the axle and drops from CAST_LIFT above the mount down to full
		# extension. Starting higher lets a very hard landing push the wheel past full travel.
		var cast := ShapeCast3D.new()
		cast.shape = tyre
		cast.rotation.z = PI / 2.0
		# A little inboard of the wheel, so the cylinder stays inside the body's width and a
		# guardrail along the side touches the body, not the tyre.
		cast.position = _wheel_pos[i] + Vector3(-signf(_wheel_pos[i].x) * 0.08, CAST_LIFT, 0)
		cast.target_position = cast.basis.inverse() * Vector3(0, -(spring_rest + CAST_LIFT), 0)
		cast.max_results = 1
		cast.margin = 0.0
		cast.add_exception(self)
		cast.enabled = false  # updated by hand in _apply_vehicle_forces
		add_child(cast)
		_casts.append(cast)
		_susp_len[i] = spring_rest

	var body := player_body
	# Every car keeps its own colours; the player's gets the colour chosen at the dealer below.
	var model_paint := Color(0, 0, 0, 0)
	if kind == Driver.RACER:
		var pool := rival_bodies()
		body = racer_body if racer_body != "" else pool[absi(hash(paint)) % pool.size()]
	set_drivetrain(CarCatalog.drivetrain(body))
	if kind == Driver.PLAYER:
		# Air drag holds the car under max_speed, so aim a little higher (4/12/2026: 1.05 -> 1.08, with the
		# 250-270 km/h cars the drag cost them 2-3% and they stopped short of the number shown at the dealer).
		max_speed = CarCatalog.top_speed(body) / 3.6 * 1.08
	_model = CarModel.build(model_paint, body)
	if kind == Driver.PLAYER:
		CarModel.keep_detailed(_model)  # always close to the camera
		CarModel.paint_model(_model, body, SaveGame.color_of(body))
	add_child(_model)
	for n in ["WheelFL", "WheelFR", "WheelRL", "WheelRR"]:
		_wheel_nodes.append(_model.get_node(n))
		_wheel_base_y.append((_model.get_node(n) as Node3D).position.y)
	_tail_mat = _model.get_meta("tail_mat")
	visivi = DanniVisivi.applica(self, _model)

	_smoke = _make_particles(Color(0.75, 0.75, 0.8, 0.35), Vector3(0, 0.3, 1.6), 0.9, 48)
	_smoke.direction = Vector3(0, 1, 0.3)
	_smoke.initial_velocity_min = 1.0
	_smoke.initial_velocity_max = 2.5
	_smoke.scale_amount_min = 0.6
	_smoke.scale_amount_max = 1.4
	_smoke.local_coords = false
	_flame = _make_particles(Color(0.3, 0.7, 1.0), Vector3(0, 0.45, 2.2), 0.18, 24, true)
	_flame.direction = Vector3(0, 0, 1)
	_flame.initial_velocity_min = 6.0
	_flame.initial_velocity_max = 9.0
	_flame.local_coords = true
	# Tropical Race (3/12, Stefano): il nitro e' una fiamma ossidrica blu dai terminali di scarico, non piu' la nuvola
	# di sfere. Gli scarichi si mettono in fondo al modello (dalla sua scatola), due terminali ai lati del centro.
	var scatola := AABB()
	var prima := true
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		bb = global_transform.affine_inverse() * bb
		scatola = bb if prima else scatola.merge(bb); prima = false
	var dietro := scatola.end.z if not prima else 2.1
	var basso := (scatola.position.y + 0.3) if not prima else 0.4
	var largo := clampf(scatola.size.x * 0.22, 0.25, 0.5) if not prima else 0.4
	_fiamma = FiammaNitro.new(); add_child(_fiamma)
	_fiamma.prepara([Vector3(-largo, basso, dietro - 0.05), Vector3(largo, basso, dietro - 0.05)])

	match kind:
		Driver.PLAYER:
			# Phone: every lamp redraws what it touches once more, so the headlight is lit only at
			# night. 5/12 (Stefano): no more coloured glow under the car (it also lit the cabin).
			if not Perf.mobile or Perf.night_level:
				_add_headlight()
		Driver.RACER:
			max_speed = 57.0
			# 6/12 notte (Stefano: "fuori citta' e' molto buio durante la notte, mettiamo i fari alle auto degli
			# avversari"): di notte anche i rivali hanno il fascio dei fari (senza ombre, piu' corto) e i fanali accesi.
			if Perf.night_level:
				_add_headlight(true)
	if kind == Driver.PLAYER:
		Tuning.apply(self, body)  # parts bought at the dealer
	var audio := CarAudio.new()
	add_child(audio)
	audio.setup(self)
	freeze = frozen


func _make_particles(color: Color, pos: Vector3, life: float, amount: int, emissive := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.emitting = false
	p.position = pos
	p.spread = 25
	p.gravity = Vector3.ZERO
	var mesh := SphereMesh.new()
	mesh.radius = 0.35
	mesh.height = 0.7
	mesh.radial_segments = 6
	mesh.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	if emissive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mesh.material = m
	p.mesh = mesh
	add_child(p)
	return p


func place(pos: Vector3, facing: Vector3) -> void:
	var flat := Vector3(facing.x, 0, facing.z).normalized()
	global_transform = Transform3D(Basis.looking_at(flat, Vector3.UP), pos + Vector3(0, 0.1, 0))
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	jumping = false
	# 10/12/2026 (Stefano: col tasto B "non e' successo niente"): con Jolt, un'auto ferma (ribaltata, contro un muro)
	# ignorava la posizione data da fuori e al passo di fisica dopo tornava dov'era. La si rimette anche dentro
	# _integrate_forces, al prossimo passo di fisica: cosi' vale sempre.
	_da_mettere = global_transform
	_upside_down_t = 0.0


## Yaw angle of the car's nose on the ground plane (ignores pitch and roll).
func heading() -> float:
	var f := -global_transform.basis.z
	return atan2(-f.x, -f.z)


func _physics_process(delta: float) -> void:
	_time += delta
	if frozen:
		_update_visuals(delta)
		return
	if _knocked > 0.0:
		_knocked -= delta
		in_throttle = 0.0
		in_brake = 0.0
		in_handbrake = false
		in_nitro = false
	else:
		match driver:
			Driver.RACER:
				_drive_racer(delta)
	# 10/12 danni: ritirata = ferma; dal 90% non oltre 40 km/h
	if ritirata:
		in_throttle = 0.0; in_nitro = false; in_brake = 1.0
	elif danni >= DANNI_LENTA and speed > VEL_DANNEGGIATA:
		in_throttle = 0.0; in_nitro = false
	_apply_vehicle_forces(delta)
	_check_recovery(delta)
	_update_visuals(delta)


func _apply_vehicle_forces(delta: float) -> void:
	var b := global_transform.basis
	var fwd := -b.z
	var up := b.y
	var right := b.x
	var v := linear_velocity
	speed = v.dot(fwd)
	lateral = v.dot(right)

	using_nitro = in_nitro and nitro > 0.02 and in_throttle > 0.1
	if using_nitro:
		nitro = maxf(0.0, nitro - nitro_drain * delta)
	else:
		nitro = minf(1.0, nitro + nitro_refill * delta + (0.15 * delta if drifting else 0.0))

	# Steering gets smaller as speed grows, like an arcade racer.
	var speed_t := clampf((absf(speed) - 8.0) / (STEER_FADE_SPEED - 8.0), 0.0, 1.0)
	var max_steer := lerpf(max_steer_low, max_steer_high, pow(speed_t, 0.75))
	if driver == Driver.PLAYER:
		max_steer *= PLAYER_STEER
	_steer = move_toward(_steer, in_steer * max_steer, steer_rate * max_steer * delta)
	_update_gearbox(delta)

	var top := max_speed * (nitro_mult if using_nitro else 1.0)
	var drive := 0.0
	var braking := 0.0
	if in_brake > 0.0 and speed > 1.0:
		braking = in_brake
	elif in_brake > 0.0:
		drive = -in_brake * 0.6 if speed > -reverse_max else 0.0
	else:
		drive = in_throttle * (nitro_force_mult if using_nitro else 1.0)
		drive *= clampf(1.0 - pow(maxf(speed, 0.0) / top, 6.0), 0.0, 1.0)
		drive *= pow(GEAR_TOPS[0] / GEAR_TOPS[clampi(gear, 1, GEAR_TOPS.size()) - 1], GEAR_PULL)
		if _shift_t > 0.0:
			drive *= 0.6  # clutch slipping through the gear change

	# Stability: how far the car slides sideways (signed, degrees) and the throttle it may keep.
	# The TCS looks after it when accelerating or coasting, the ABS when braking.
	var aid_braking := braking > 0.0 and abs_on
	var stability := (tcs_on or aid_braking) and not in_handbrake and absf(speed) > 8.0
	var slip_deg := 0.0
	var flat_v := Vector3(v.x, 0, v.z)
	if stability and flat_v.length() > 8.0 and speed > 0.0:
		slip_deg = rad_to_deg(Vector3(fwd.x, 0, fwd.z).signed_angle_to(flat_v, Vector3.UP))
	var abs_raw := 0.0
	var tcs_raw := 0.0
	if stability and tcs_on and drive > 0.0 and absf(slip_deg) > TCS_SLIP_DEG:
		var cut := clampf((absf(slip_deg) - TCS_SLIP_DEG) / TCS_SLIP_RANGE, 0.0, 1.0)
		drive *= 1.0 - cut
		tcs_raw = maxf(tcs_raw, cut)

	wheels_on_ground = 0
	for i in 4:
		var cast := _casts[i]
		cast.force_shapecast_update()
		var mount := global_transform * _wheel_pos[i]
		var hit: Vector3
		var n: Vector3
		var susp: float
		if cast.is_colliding() and cast.get_collision_normal(0).dot(up) >= MIN_GROUND_NORMAL:
			hit = cast.get_collision_point(0)
			n = cast.get_collision_normal(0)
			# How far the wheel centre dropped below the mount before touching. Below zero the
			# wheel has been pushed past full travel (hard landing at a low tick rate): the bump
			# stop keeps pushing harder instead of the force topping out.
			susp = cast.get_closest_collision_safe_fraction() * (spring_rest + CAST_LIFT) - CAST_LIFT
		else:
			# Nothing under the tyre, or the cylinder only touches the side of something: look
			# straight down from the wheel centre, like a plain raycast wheel.
			_ray_query.from = mount
			_ray_query.to = mount - up * (spring_rest + wheel_radius)
			_ray_query.exclude = [get_rid()]
			var ray := get_world_3d().direct_space_state.intersect_ray(_ray_query)
			if ray.is_empty():
				_susp_len[i] = spring_rest
				continue
			hit = ray["position"]
			n = ray["normal"]
			susp = mount.distance_to(hit) - wheel_radius
		wheels_on_ground += 1
		susp = minf(susp, spring_rest)
		var compression := spring_rest - maxf(susp, 0.0)
		# Compression speed from the body's motion against the surface under the wheel, which
		# stays right at any tick rate (also when the road tilts, like on a ramp). On the edge of
		# a kerb the normal leans forward, and the wheel climbs it.
		var mount_v := v + angular_velocity.cross(mount - global_position)
		var susp_speed := -mount_v.dot(n) / maxf(n.dot(up), 0.2)
		_susp_len[i] = maxf(susp, 0.0)
		var spring := spring_k * compression
		var damping := damper * susp_speed * (rebound_ratio if susp_speed < 0.0 else 1.0)
		if susp < bump_stop:
			# Rubber bump stop: stiff, and it soaks up energy instead of giving it back.
			spring += spring_k * 4.0 * (bump_stop - susp)
			damping += damper * 2.0 * maxf(susp_speed, 0.0)
		# Never damp harder than what stops this corner within one step: on a hard landing at a
		# low tick rate a bigger force would overshoot and throw the car back up.
		var max_damp := (mass / 4.0) * absf(susp_speed) / delta
		var load := spring + clampf(damping, -max_damp, max_damp)
		load = maxf(load, 0.0)
		apply_force(up * load, mount - global_position)

		# Tyre forces in the wheel's own frame.
		var front := i < 2
		var wheel_basis := b.rotated(up, -_steer) if front else b
		var w_fwd := -wheel_basis.z
		var w_right := wheel_basis.x
		var contact := hit - global_position
		var pv := v + angular_velocity.cross(contact)
		var v_long := pv.dot(w_fwd)
		var v_lat := pv.dot(w_right)

		var mu := grip * _grip_boost() * (0.35 if _knocked > 0.0 else 1.0)
		if in_handbrake and not front:
			mu = handbrake_rear_grip * Meteo.aderenza
		var max_f := mu * load
		# Lateral: the force that would cancel sideways sliding this step, capped by grip.
		var f_lat := -v_lat * (mass / 4.0) / delta
		# Longitudinal: engine, brake, handbrake, rolling resistance.
		# The engine pushes only through the driven wheels.
		var share := front_drive if front else (1.0 - front_drive)
		var f_long := drive * engine_force * share * 0.5
		if braking > 0.0:
			f_long -= signf(v_long) * brake_force * braking * 0.25
		if in_handbrake and not front:
			f_long -= signf(v_long) * minf(absf(v_long) * mass / 4.0 / delta, max_f * 0.5)
		if drive == 0.0 and braking == 0.0:
			f_long -= v_long * 30.0 * WEIGHT
		var f := Vector2(f_long, f_lat)
		if f.length() > max_f:
			# Driving aids: the turn keeps its grip, the brake (ABS) or the engine (TCS) get what is left.
			if abs_on and braking > 0.0 and not (in_handbrake and not front):
				var g := _aid_share(f, max_f)
				abs_raw = maxf(abs_raw, _aid_work(f, g, max_f))
				f = g
			elif tcs_on and drive > 0.0 and share > 0.0 and f_long * v_long >= 0.0:
				var g := _aid_share(f, max_f)
				tcs_raw = maxf(tcs_raw, _aid_work(f, g, max_f))
				f = g
		if f.length() > max_f:
			f = f.normalized() * max_f
		# Push a little above the contact point to limit body roll (arcade).
		var com := b * center_of_mass
		var at := Vector3(contact.x, lerpf(contact.y, com.y, roll_reduction), contact.z)
		apply_force(w_fwd * f.x + w_right * f.y, at)

	drifting = absf(lateral) > 4.0 and absf(speed) > 8.0 and wheels_on_ground >= 2

	# Touching down on the roof or a side also ends a jump.
	var on_ground := wheels_on_ground > 0 or _body_on_ground
	if on_ground:
		if jumping:
			jumping = false
			landing_tilt = rad_to_deg(acos(clampf(up.dot(Vector3.UP), -1.0, 1.0)))
			var flat := Vector3(v.x, 0, v.z)
			landing_slip = rad_to_deg(flat.angle_to(Vector3(fwd.x, 0, fwd.z))) if flat.length() > 3.0 else 0.0
			landed.emit(airborne_time, maxf(-v.y, 0.0))
		airborne_time = 0.0
		takeoff_position = global_position
		takeoff_velocity = v
	if wheels_on_ground > 0:
		# Yaw assist: pull the spin rate towards what the steering asks for.
		var target_yaw := -speed * tan(_steer) / (WHEEL_Z * 2.0)
		var yaw := angular_velocity.dot(up)
		var assist := yaw_assist * (0.8 if in_handbrake else 1.0) * (0.0 if _knocked > 0.0 else 1.0)
		if stability:
			# No faster turn than the tyres can follow at this speed (sideways grip plus downforce,
			# over the speed), and a slide gets turned back towards the direction of travel.
			var a_max := grip * _grip_boost() * gravity_mult * 9.8 + downforce * v.length_squared() / mass
			var yaw_max := a_max / maxf(absf(speed), 1.0)
			var work := 0.0
			if absf(target_yaw) > yaw_max:
				# Shown as full when the steering asks for five times the turn the tyres can give.
				work = clampf((absf(target_yaw) / yaw_max - 1.0) / 4.0, 0.0, 1.0)
				target_yaw = signf(target_yaw) * yaw_max
			if absf(slip_deg) > TCS_SLIP_DEG:
				# Travel to the left of the nose (slip > 0): turn the nose left, and the other way round.
				var over := (absf(slip_deg) - TCS_SLIP_DEG) / TCS_SLIP_RANGE
				target_yaw += signf(slip_deg) * minf(over, 1.5) * yaw_max
				assist = maxf(assist, yaw_assist * AID_YAW_GAIN)
				work = maxf(work, clampf(over, 0.0, 1.0))
			if aid_braking:
				abs_raw = maxf(abs_raw, work)
			else:
				tcs_raw = maxf(tcs_raw, work)
		apply_torque(up * (target_yaw - yaw) * assist * mass * 1.5 * float(wheels_on_ground) / 4.0)
		apply_central_force(-up * downforce * v.length_squared())
		var ground_share := float(wheels_on_ground) / 4.0
		if braking > 0.0:
			# Brake help, never more than what stops the car in this step.
			var dec := minf(BRAKE_ASSIST * braking, absf(speed) / delta) * ground_share
			apply_central_force(-fwd * signf(speed) * dec * mass)
		if using_nitro and speed > 0.0:
			var push := NITRO_PUSH * clampf(1.0 - pow(speed / top, 4.0), 0.0, 1.0) * ground_share
			apply_central_force(fwd * push * mass)
	elif not on_ground:
		if airborne_time == 0.0:
			air_rotation = Vector3.ZERO
		airborne_time += delta
		if v.y > 0.0:
			# Only on the way up: shorter, lower flights, but no harder landings.
			apply_central_force(Vector3.DOWN * AIR_GRAVITY * 9.8 * mass)
		air_rotation += rad_to_deg(1.0) * (b.inverse() * angular_velocity) * delta
		if driver == Driver.PLAYER:
			_air_control(b)
		if not jumping and airborne_time >= JUMP_MIN_AIR:
			jumping = true
			took_off.emit()

	apply_central_force(-v * v.length() * drag)
	abs_active = abs_raw if wheels_on_ground > 0 else 0.0
	tcs_active = tcs_raw if wheels_on_ground > 0 else 0.0


## Driving aids, on a tyre asked for more than its grip `max_f`: the turn is served first and the
## brake or the engine get what is left, but never less than half of what they would get without
## the aid (and never more), so the tyre always keeps at least as much sideways grip as before.
func _aid_share(f: Vector2, max_f: float) -> Vector2:
	var plain := absf(f.x) * max_f / f.length()  # the brake or the engine without the aid
	var lat := minf(absf(f.y), max_f)
	var x := minf(absf(f.x), maxf(sqrt(maxf(max_f * max_f - lat * lat, 0.0)), plain * 0.5))
	x = minf(x, plain)
	var y := signf(f.y) * minf(absf(f.y), sqrt(maxf(max_f * max_f - x * x, 0.0)))
	return Vector2(signf(f.x) * x, y)


## How hard an aid worked on one tyre, 0..1: the share of brake or engine it held back (at most
## half, shown as full).
func _aid_work(f: Vector2, g: Vector2, max_f: float) -> float:
	var plain := absf(f.x) * max_f / f.length()
	if plain < 1.0:
		return 0.0
	return clampf(2.0 * (1.0 - absf(g.x) / plain), 0.0, 1.0)


func _air_control(b: Basis) -> void:
	# No steering and no pedals in the air (braking used to pitch the nose up until the car
	# flipped over). Instead the car gently levels itself, so it lands on its wheels.
	var torque_k := mass * 1.8 * air_response
	var tilt := b.y.cross(Vector3.UP)  # axis that brings the roof back up
	var spin := angular_velocity - b.y * angular_velocity.dot(b.y)  # pitch and roll, not yaw
	apply_torque((tilt * 2.5 - spin * 0.8) * torque_k)


## Front-, rear- or four-wheel drive: "FWD", "RWD" or "AWD".
func set_drivetrain(kind: String) -> void:
	match kind:
		"FWD":
			front_drive = 1.0
		"RWD":
			front_drive = 0.0
		_:
			front_drive = 0.4


## Six-speed automatic gearbox: picks the gear from the speed and works out the engine revs.
## A gear change cuts the drive for SHIFT_TIME, like a real shift.
func _update_gearbox(delta: float) -> void:
	_shift_t = maxf(_shift_t - delta, 0.0)
	var v := absf(speed)
	if speed < -0.5 and in_brake > 0.0:
		gear = -1
	elif gear <= 0:
		gear = 1 if (in_throttle > 0.0 or v > 0.5) else 0
	elif gear < GEAR_TOPS.size() and v > max_speed * GEAR_TOPS[gear - 1] * 0.94 and in_throttle > 0.0:
		gear += 1
		_shift_t = SHIFT_TIME
	elif gear > 1 and v < max_speed * GEAR_TOPS[gear - 2] * 0.7:
		gear -= 1
	var top: float = max_speed * (GEAR_TOPS[maxi(gear, 1) - 1] if gear != -1 else 0.3)
	var want := IDLE_RPM + (REDLINE_RPM - IDLE_RPM) * clampf(v / top, 0.0, 1.0)
	if wheels_on_ground == 0 or drifting:
		want = maxf(want, IDLE_RPM + (REDLINE_RPM - IDLE_RPM) * 0.8 * in_throttle)  # wheels spinning free
	if gear == 0:
		want = IDLE_RPM + 2500.0 * in_throttle
	rpm = lerpf(rpm, want, clampf(12.0 * delta, 0.0, 1.0))


func _check_recovery(delta: float) -> void:
	# Lying on its roof or side: put the car back on its wheels after 1.5 s once it has nearly
	# stopped, or after 3 s if it is still sliding.
	var upright := global_transform.basis.y.dot(Vector3.UP)
	if upright < 0.4 and wheels_on_ground == 0 and airborne_time == 0.0:
		_upside_down_t += delta
	else:
		_upside_down_t = 0.0
	if manual_recovery:
		return
	if _upside_down_t > 3.0 or (_upside_down_t > 1.5 and linear_velocity.length() < 6.0):
		_upside_down_t = 0.0
		var f := -global_transform.basis.z
		f.y = 0
		if f.length() < 0.1:
			f = Vector3.FORWARD
		place(global_position + Vector3(0, 1.0, 0), f)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	_body_on_ground = false
	for i in state.get_contact_count():
		if state.get_contact_local_normal(i).y > 0.7:
			_body_on_ground = true
			break
	_hit_cooldown -= state.step
	if _da_mettere != null:
		state.transform = _da_mettere
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
		_prev_velocity = Vector3.ZERO
		_da_mettere = null
	if frozen:
		return
	# Breakable things (guardrail sections): a hard hit tears them off and the car carries on
	# through with most of its speed instead of stopping dead.
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i)
		if other == null or not other.has_meta("breakable"):
			continue
		var impact := state.get_contact_impulse(i).length() / mass
		var breaker: Object = other.get_meta("breakable")
		if breaker.smash(other, state.get_contact_collider_shape(i), impact, _prev_velocity):
			state.linear_velocity = _prev_velocity * 0.75
			break
	_danni_urti(state)
	if driver != Driver.PLAYER:
		for i in state.get_contact_count():
			var other := state.get_contact_collider_object(i)
			if other is RigidBody3D and state.get_contact_local_normal(i).y < 0.7:
				var knock := state.get_contact_impulse(i).length() / mass
				if knock > 2.5:
					_knocked = maxf(_knocked, clampf(knock * 0.15, 0.6, 1.8))
	# Car against car: Jolt pushes overlapping bodies apart in one step and sometimes throws them
	# into the air (Stefano: "vola per diversi metri"). Keep only a small hop and little roll.
	for i in state.get_contact_count():
		if state.get_contact_collider_object(i) is RigidBody3D and state.get_contact_local_normal(i).y < 0.7:
			var lv := state.linear_velocity
			if lv.y > maxf(_prev_velocity.y, 0.0) + 1.0:
				lv.y = maxf(_prev_velocity.y, 0.0) + 1.0
				state.linear_velocity = lv
			var bb := state.transform.basis
			var av := state.angular_velocity
			var yaw_part := bb.y * av.dot(bb.y)
			var tilt_part := av - yaw_part
			if tilt_part.length() > 1.5:
				state.angular_velocity = yaw_part + tilt_part.normalized() * 1.5
			break
	if _hit_cooldown <= 0.0:
		for i in state.get_contact_count():
			var n := state.get_contact_local_normal(i)
			if n.y > 0.7:
				continue  # ground
			var impact := state.get_contact_impulse(i).length() / mass
			if impact > 5.0:
				_hit_cooldown = 0.6
				crashed.emit(impact, state.get_contact_collider_object(i))
				break
	_prev_velocity = state.linear_velocity


## Oggetti fissi (11/12, a meta' dei valori del 10/12): sotto 30 km/h niente, da 30 a 60 km/h da 0 a 7%, poi +1,5% ogni
## 20 km/h. kmh = velocita' contro l'ostacolo.
static func danno_urto(kmh: float) -> float:
	if kmh < 30.0: return 0.0
	if kmh < 60.0: return 7.0 * (kmh - 30.0) / 30.0
	return 7.0 + 1.5 * (kmh - 60.0) / 20.0


## Una riga nel registro dei danni (apre il file alla prima riga della gara: Main.nuova_gara_registro lo chiude).
static func registra_danno(riga: String) -> void:
	if _registro == null:
		_registro = FileAccess.open("user://registro_danni.log", FileAccess.WRITE)
		if _registro == null:
			return
		_registro.store_line("# Nitro-Racers - registro danni (secondi dall'avvio, auto, oggetto, km/h d'urto, danno, totale, punto x,y,z)")
	_registro.store_line(riga)
	_registro.flush()


## Il primo urto di questo passo di fisica che fa danno (vedi DANNO_ROTTO, danno_urto).
func _danni_urti(state: PhysicsDirectBodyState3D) -> void:
	_danno_cd -= state.step
	var ora := {}
	for i in state.get_contact_count():
		var o := state.get_contact_collider_object(i)
		if o: ora[o.get_instance_id()] = true
	var prima := _a_contatto
	_a_contatto = ora
	if _danno_cd > 0.0 or ritirata or not danni_attivi:
		return
	for i in state.get_contact_count():
		var n := state.get_contact_local_normal(i)
		if n.y > 0.7:
			continue  # strada e terreno sotto le ruote
		var other := state.get_contact_collider_object(i)
		if other == null or prima.has(other.get_instance_id()):
			continue  # niente oggetto, o lo stava gia' toccando (strisciamento)
		var auto := other is Car or other is TrafficCar
		if other is RigidBody3D and not auto:
			continue  # coni, cartelli, barili: si buttano giu', nessun danno
		var vrel := _prev_velocity
		if other is RigidBody3D:
			vrel -= (other as RigidBody3D).linear_velocity
		var kmh := absf(vrel.dot(n.normalized())) * 3.6
		var p := 0.0
		if other.has_meta("breakable"):
			p = DANNO_ROTTO if kmh >= 15.0 else 0.0
		else:
			p = danno_urto(kmh)
			if auto:
				p *= 0.25   # tra due auto: un quarto a testa (la sua parte la conta l'altra, o la diamo noi al traffico)
		if p <= 0.0:
			continue
		_danno_cd = DANNO_PAUSA
		var punto := state.get_contact_local_position(i)   # nel mondo
		if visivi: visivi.colpo(punto, p)
		aggiungi_danno(p)
		var chi := "GIOCATORE" if driver == Driver.PLAYER else "rivale %d" % int(get_meta("pilota", 0))
		var cosa := "guardrail" if other.has_meta("breakable") else ("traffico" if other is TrafficCar else ("auto" if auto else "oggetto fisso"))
		var nome_o := String(other.name)
		var su := other as Node
		while nome_o.begins_with("@") and su and su.get_parent():
			su = su.get_parent(); nome_o = String(su.name)
		registra_danno("%.1f\t%s\t%s (%s)\t%.0f\t%.1f\t%.1f\t%.0f,%.0f,%.0f" % [Time.get_ticks_msec() / 1000.0, chi, cosa, nome_o, kmh, p, danni,
			punto.x, punto.y, punto.z])
		if other is TrafficCar:
			(other as TrafficCar).aggiungi_danno(p, punto)
		return


func aggiungi_danno(p: float) -> void:
	if ritirata:
		return
	danni = minf(100.0, danni + p)
	if danni >= 100.0:
		ritirata = true
	if visivi: visivi.totale(danni)
	danneggiata.emit(p, danni)


func _update_visuals(delta: float) -> void:
	for i in 4:
		var w := _wheel_nodes[i]
		# The physics wheel has radius wheel_radius; models with bigger or smaller tyres keep
		# their own height and only follow the suspension travel.
		w.position.y = _wheel_base_y[i] + MOUNT_Y - _susp_len[i] - wheel_radius
		if i < 2:
			w.rotation.y = -_steer
	_smoke.emitting = drifting and not frozen
	_flame.emitting = false
	if _fiamma: _fiamma.accesa = using_nitro and not frozen
	_tail_mat.emission_energy_multiplier = 5.0 if (in_brake > 0.0 or in_handbrake) else 1.5


# ---------- AI ----------

func _steer_towards(target: Vector3, delta: float, after := Vector3.INF) -> float:
	var to := target - global_position
	to.y = 0
	var dist := to.length()
	var fwd := -global_transform.basis.z
	var ang := fwd.signed_angle_to(to.normalized(), Vector3.UP)
	in_steer = clampf(-ang * 2.2, -1.0, 1.0)
	in_throttle = 1.0
	in_brake = 0.0
	in_handbrake = false
	if absf(ang) > 0.45 and speed > 17.0:
		in_throttle = 0.0
		in_brake = 0.7
	# The AI never uses the handbrake: with real tyre physics it spins the car.
	if absf(ang) > 1.0 and speed > 10.0:
		in_throttle = 0.0
		in_brake = 1.0
	in_nitro = absf(ang) < 0.12 and nitro > 0.5 and dist > 60.0
	# Slow down before a corner so the car can make the turn at the intersection.
	if after != Vector3.INF:
		var next := after - target
		next.y = 0
		var turn_ang := absf(to.signed_angle_to(next, Vector3.UP))
		if turn_ang > 0.5:
			var corner_speed := lerpf(22.0, 9.5, clampf((turn_ang - 0.5) / 1.0, 0.0, 1.0))
			var brake_dist := maxf(0.0, (speed * speed - corner_speed * corner_speed) / (2.0 * brake_decel * 0.75)) + 10.0
			if dist < brake_dist + 40.0:
				in_nitro = false
			if dist < brake_dist and speed > corner_speed:
				in_throttle = 0.0
				in_brake = 1.0
	# On winding roads the level knows the corners ahead better than the next point does.
	# Rivals keep a safety margin under it, so they don't arrive too fast and hit the rails.
	var margin := RACER_CORNER_MARGIN if driver == Driver.RACER else 1.0
	if city:
		# meteo parte 2: con meno aderenza le curve si fanno piu' piano (la velocita' in curva va con la radice dell'aderenza)
		var advised := city.advised_speed(global_position, -global_transform.basis.z) * margin * sqrt(Meteo.aderenza)
		if driver == Driver.RACER:
			# 6/12 sera: la velocita' consigliata e' calcolata con l'aderenza di base; i rivali sfruttano anche la tenuta
			# in piu' che l'auto ha andando forte (come fa il giocatore), percio' passano le curve veloci piu' forte.
			advised *= sqrt(1.0 + HIGH_SPEED_GRIP * clampf((advised - 19.5) / (50.0 - 19.5), 0.0, 1.0))
		if driver == Driver.PLAYER:
			if speed > advised:
				in_throttle = 0.0
				in_brake = 1.0
				in_nitro = false
		elif speed > advised - 2.0:
			# AI: lift off just under the advised speed and brake as hard as it is over it, like a
			# driver squeezing the pedal, instead of stamping on it and unsettling the car.
			in_nitro = false
			in_throttle = minf(in_throttle, clampf((advised - speed) / 2.0, 0.0, 1.0))
			if speed > advised:
				in_brake = maxf(in_brake, clampf((speed - advised) / 4.0, 0.35, 1.0))
	if driver != Driver.PLAYER:
		_catch_slide()
	_handle_stuck(delta)
	return dist


## AI: when the rear steps out, steer into the slide and feed the throttle gently; hard braking
## or full throttle in a slide is what spun the rivals round.
func _catch_slide() -> void:
	if speed < 8.0 or _reverse_t > 0.0:
		return
	var slip := atan2(lateral, speed)
	if absf(slip) < SLIDE_CATCH:
		return
	var over := absf(slip) - SLIDE_CATCH
	in_steer = clampf(in_steer + slip * 1.6, -1.0, 1.0)
	in_throttle *= clampf(1.0 - over * 3.0, 0.25, 1.0)
	in_brake = minf(in_brake, 0.5 if over > 0.1 else in_brake)
	in_nitro = false


func _handle_stuck(delta: float) -> void:
	if _reverse_t > 0.0:
		_reverse_t -= delta
		in_throttle = 0.0
		in_brake = 1.0
		in_steer = -in_steer
		in_nitro = false
		in_handbrake = false
		return
	if absf(speed) < 1.5 and in_throttle > 0.0:
		_stuck += delta
	else:
		_stuck = 0.0
	if _stuck > 1.2:
		_stuck = 0.0
		_reverse_t = 1.1


func _drive_racer(delta: float) -> void:
	if finished or wp_index >= waypoints.size():
		in_throttle = 0.0
		in_brake = 1.0
		in_steer = 0.0
		in_nitro = false
		return
	var target := waypoints[wp_index]
	var after := waypoints[wp_index + 1] if wp_index + 1 < waypoints.size() else Vector3.INF
	var prev := waypoints[wp_index - 1] if wp_index > 0 else global_position
	var dir := (target - prev).normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	var my_lat := (global_position - prev).dot(side)
	# Off the grid: keep the starting lane, then ease over to the racer's own line.
	_race_t += delta
	if _grid_lane == INF:
		_grid_lane = my_lat
	var lane := lane_offset
	if _race_t < LAUNCH_TIME:
		lane = lerpf(_grid_lane, lane_offset, smoothstep(0.0, LAUNCH_TIME, _race_t))
	var want := _avoid_traffic(prev, dir, side, lane)
	_dodge = move_toward(_dodge, want, 9.0 * delta)
	_side_lift = false
	var goal := _keep_side_gap(dir, side, my_lat, lane + _dodge)
	_evita_ostacoli(target + side * goal, side, delta)
	goal += _ostacolo_shift
	_steer_towards(target + side * goal, delta, after)
	if speed > _ostacolo_limit:
		# un muro o una casa proprio davanti: frena quanto basta per non arrivarci addosso
		in_throttle = 0.0
		in_nitro = false
		in_brake = maxf(in_brake, clampf((speed - _ostacolo_limit) / 4.0, 0.3, 1.0))
	if _side_lift:
		# Side by side too close: back off a little rather than lean on the other car.
		in_throttle = minf(in_throttle, 0.4)
		in_nitro = false
	if speed > _traffic_limit:
		# Close in on the car in front gently instead of braking flat out.
		in_throttle = 0.0
		in_brake = maxf(in_brake, clampf((speed - _traffic_limit) / 5.0, 0.25, 1.0))
		in_nitro = false


## AI (11/12): tre "baffi" (raggi) davanti, verso dove l'auto sta puntando, lunghi quanto la strada che fa in ~1,3 s.
## Vedono solo gli oggetti fissi (case, muri, rocce, pali): auto e traffico li gestisce _avoid_traffic, guardrail e coni
## si ignorano (si sfiorano o si buttano giu'). Se un baffo laterale tocca, l'auto si sposta dall'altra parte; se tocca
## quello centrale quasi di fronte, rallenta quanto serve per fermarsi in tempo. Ogni 2 passi di fisica (costa poco).
func _evita_ostacoli(mira: Vector3, side: Vector3, delta: float) -> void:
	if not baffi_attivi:
		return
	_baffi_t += 1
	if _baffi_t % 2 == 1 and _baffi_t > 1:
		return
	var verso := mira - global_position
	verso.y = 0.0
	if verso.length() < 0.5 or speed < 6.0:
		_ostacolo_shift = move_toward(_ostacolo_shift, 0.0, 3.0 * delta)
		_ostacolo_limit = INF
		return
	verso = verso.normalized()
	var lungo := clampf(speed * 1.3 + 8.0, 12.0, 60.0)
	var spazio := get_world_3d().direct_space_state
	var da := global_position + Vector3.UP * 0.7
	var dist := [lungo, lungo, lungo]   # sinistra, centro, destra
	var testa := 0.0                    # quanto il colpo al centro e' di fronte (1 = muro perpendicolare)
	for i in 3:
		var d := verso.rotated(Vector3.UP, [0.22, 0.0, -0.22][i])
		var q := PhysicsRayQueryParameters3D.create(da, da + d * lungo, TrafficCar.WORLD_LAYER, [get_rid()])
		var hit := spazio.intersect_ray(q)
		if hit.is_empty():
			continue
		var o: Object = hit["collider"]
		var n: Vector3 = hit["normal"]
		if o is RigidBody3D or (o and o.has_meta("breakable")) or n.y > 0.6:
			continue  # auto, coni, guardrail, o la strada in salita
		if _lontano_dalla_strada(hit["position"]):
			continue  # alberi e rocce oltre il bordo: ci passerebbe accanto comunque (rallentava per niente)
		dist[i] = (hit["position"] - da).length()
		if i == 1:
			testa = -n.dot(d)
	# 11/12: due raggi paralleli dagli spigoli del muso nella direzione in cui l'auto va davvero (anche in derapata): i
	# pali sottili a bordo strada (New Delhi) passavano fra i baffi larghi
	var vv := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	if vv.length() > 6.0:
		vv = vv.normalized()
		var dx := vv.cross(Vector3.UP).normalized()   # destra
		for k in 2:
			var lato := -1.0 if k == 0 else 1.0
			var da2 := da + dx * lato * 1.1
			var q2 := PhysicsRayQueryParameters3D.create(da2, da2 + vv * lungo * 0.8, TrafficCar.WORLD_LAYER, [get_rid()])
			var h2 := spazio.intersect_ray(q2)
			if h2.is_empty():
				continue
			var o2: Object = h2["collider"]
			if o2 is RigidBody3D or (o2 and o2.has_meta("breakable")) or (h2["normal"] as Vector3).y > 0.6:
				continue
			if _lontano_dalla_strada(h2["position"]):
				continue
			var d2: float = ((h2["position"] as Vector3) - da2).length()
			var i2 := 0 if k == 0 else 2
			dist[i2] = minf(dist[i2], d2 * 0.8)
			if d2 < speed * 0.7 and d2 < dist[1]:
				dist[1] = d2; testa = 1.0   # ci arriva addosso entro 0,7 s: frena
	var vicino_sx: float = 1.0 - dist[0] / lungo
	var vicino_dx: float = 1.0 - dist[2] / lungo
	var vuole := 0.0
	if vicino_sx > 0.0 or vicino_dx > 0.0 or dist[1] < lungo:
		# verso il lato con piu' spazio (side positivo = destra)
		var spinta := maxf(maxf(vicino_sx, vicino_dx), 1.0 - dist[1] / lungo)
		vuole = (1.0 if dist[0] < dist[2] else -1.0) * spinta * 4.5
	_ostacolo_shift = move_toward(_ostacolo_shift, vuole, 8.0 * delta * 2.0)
	_ostacolo_limit = INF
	if dist[1] < lungo and testa > 0.6:
		_ostacolo_limit = sqrt(2.0 * brake_decel * 0.7 * maxf(dist[1] - 5.0, 0.0)) + 3.0


## Un ostacolo conta solo se sta sull'asfalto o a bordo strada (entro 3 m dal bordo).
func _lontano_dalla_strada(p: Vector3) -> bool:
	var m := city as Mountain
	if m == null:
		return false
	return m._road_dist_at(p.x, p.z) > m.road_half + 3.0


## Sideways place to aim for, held back so the racer doesn't move over into a car driving
## alongside it (the gap it leaves is SIDE_GAP). A car already too close is given a little room.
func _keep_side_gap(dir: Vector3, side: Vector3, my_lat: float, goal: float) -> float:
	for c: Node3D in get_tree().get_nodes_in_group("cars"):
		if c == self:
			continue
		var rel := c.global_position - global_position
		if absf(rel.dot(dir)) > 7.0:
			continue
		var lat := rel.dot(side)
		var move := goal - my_lat
		if absf(lat) > SIDE_GAP + absf(move) or signf(lat) != signf(move if absf(move) > 0.05 else lat):
			continue
		# Stop SIDE_GAP short of it (if already closer, edge away, at most a metre).
		if absf(lat) < SIDE_GAP and rel.dot(dir) > -1.0:
			_side_lift = true  # wheel to wheel and not ahead: let the other car through
		var limit := my_lat + lat - signf(lat) * SIDE_GAP
		limit = clampf(limit, my_lat - 1.0, my_lat + 1.0) if absf(lat) < SIDE_GAP else limit
		goal = minf(goal, limit) if lat > 0.0 else maxf(goal, limit)
	return goal


## Looks for traffic and other cars (the player, the other racers) in the racer's way
## and returns the sideways shift (from the racing line) that takes it past them on the side with
## room. If there is no room, sets _traffic_limit so the racer follows behind instead of ramming.
func _avoid_traffic(prev: Vector3, dir: Vector3, side: Vector3, lane: float) -> float:
	_traffic_limit = INF
	var flat_v := Vector3(linear_velocity.x, 0, linear_velocity.z)
	var vdir := flat_v.normalized() if flat_v.length() > 3.0 else -global_transform.basis.z
	var vside := Vector3(-vdir.z, 0, vdir.x)
	var others := get_tree().get_nodes_in_group("traffic") + get_tree().get_nodes_in_group("cars")
	others.erase(self)
	var blocker: Node3D
	var blocker_along := INF
	var blocker_speed := 0.0
	for tc: Node3D in others:
		var rel: Vector3 = tc.global_position - global_position
		var along := rel.dot(vdir)
		if along < 2.0 or along > 120.0:
			continue
		var tc_v := _velocity_of(tc)
		var closing := flat_v.length() - tc_v.dot(vdir)
		# Look further ahead the faster we close in: about four seconds plus a margin.
		if closing <= 0.5 or along > closing * 4.0 + 20.0:
			continue
		# In the way if it is near the line we are driving along, or near the line we are steering to.
		var in_way := absf(rel.dot(vside)) < 2.8 or absf((tc.global_position - prev).dot(side) - (lane + _dodge)) < 2.8
		if in_way and along < blocker_along:
			blocker = tc
			blocker_along = along
			blocker_speed = tc_v.dot(vdir)
	if blocker == null:
		# Ease back to the racing line once the road ahead is clear.
		return 0.0
	var pass_off := 0.0
	if blocker is TrafficCar:
		# The traffic car's other lane: mirror it across the road centre (it drives `offset`
		# metres to the right of the centre line).
		var b_right := blocker.global_transform.basis.x
		var b_off: float = (blocker as TrafficCar).offset
		if absf(b_off) < 1.0:
			b_off = 3.0 * signf((global_position - blocker.global_position).dot(b_right) + 0.01) * -1.0
		pass_off = (blocker.global_position - b_right * 2.0 * b_off - prev).dot(side) - lane
	else:
		# Another racing car: go round it on the side we are already on, unless that runs out of
		# road, then the other side.
		var lat := (blocker.global_position - prev).dot(side)
		var mine := lane + _dodge
		var go := 3.2 if mine >= lat else -3.2
		if absf(lat + go) > 4.5:
			go = -go
		pass_off = lat + go - lane
	var pass_point := prev + side * (lane + pass_off) + dir * (blocker.global_position - prev).dot(dir)
	for tc: Node3D in others:
		if tc == blocker:
			continue
		# Only something ahead of us, on the line we would pass on, takes the room away. (v0.29:
		# it used to be anything within 12 m, so racers queued side by side behind a stopped car
		# took each other's room and all three waited there for ever.)
		var o_rel: Vector3 = tc.global_position - global_position
		var o_along := o_rel.dot(vdir)
		if o_along < 2.0 or o_along > blocker_along + 12.0:
			continue
		if absf((tc.global_position - pass_point).dot(side)) < 2.6:
			# No room to pass: follow until there is.
			_traffic_limit = maxf(blocker_speed - 1.0, 0.0) + maxf(blocker_along - 12.0, 0.0) * 0.5
			return _dodge
	return pass_off


func _velocity_of(n: Node3D) -> Vector3:
	if n is RigidBody3D:
		return (n as RigidBody3D).linear_velocity
	return -n.global_transform.basis.z * float(n.get("speed"))


## 6/12 sera, meteo parte 2: l'aderenza del tempo della gara (Meteo.aderenza: 1 sereno, meno con pioggia e neve) vale
## per tutti, giocatore e avversari.
func _grip_boost() -> float:
	# 6/12 sera (Stefano: "le abilita' degli avversari devono essere decuplicate... sono veramente indietrissimo"): i
	# rivali hanno ora la stessa tenuta alle alte velocita' del giocatore (prima solo lui: in curva li staccava sempre).
	if driver != Driver.PLAYER and driver != Driver.RACER:
		return Meteo.aderenza
	return Meteo.aderenza * (1.0 + HIGH_SPEED_GRIP * clampf((absf(speed) - 19.5) / (50.0 - 19.5), 0.0, 1.0))


func _add_headlight(rivale := false) -> void:
	if rivale:
		var fascio := SpotLight3D.new()
		fascio.position = Vector3(0, 0.8, -2.2)
		fascio.rotation_degrees.x = -9
		fascio.spot_range = 24
		fascio.spot_angle = 30
		fascio.light_energy = 3.0
		fascio.light_color = Color(1, 0.95, 0.85)
		fascio.shadow_enabled = false
		fascio.distance_fade_enabled = true
		fascio.distance_fade_begin = 120.0
		fascio.distance_fade_length = 40.0
		add_child(fascio)
		# fanali che si vedono da lontano: due punti chiari davanti e due rossi dietro, senza luce vera
		var punto := SphereMesh.new(); punto.radius = 0.11; punto.height = 0.22; punto.radial_segments = 8; punto.rings = 4
		for dati in [[Vector3(-0.62, 0.62, -2.05), Color(1.0, 0.97, 0.85)], [Vector3(0.62, 0.62, -2.05), Color(1.0, 0.97, 0.85)],
				[Vector3(-0.62, 0.68, 2.05), Color(1.0, 0.08, 0.05)], [Vector3(0.62, 0.68, 2.05), Color(1.0, 0.08, 0.05)]]:
			var mat := ShaderMaterial.new()
			mat.shader = load("res://arte/shader/neon.gdshader")
			mat.set_shader_parameter("tinta", Vector3(dati[1].r, dati[1].g, dati[1].b) * 1.6)
			var mi := MeshInstance3D.new()
			mi.mesh = punto
			mi.material_override = mat
			mi.position = dati[0]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
		return
	var head := SpotLight3D.new()
	head.position = Vector3(0, 0.8, -2.2)
	head.rotation_degrees.x = -8
	head.spot_range = 32
	head.spot_angle = 32
	head.light_energy = 4.0
	head.light_color = Color(1, 0.95, 0.85)
	add_child(head)
