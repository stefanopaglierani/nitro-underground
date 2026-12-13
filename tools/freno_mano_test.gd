extends SceneTree
## HANDBRAKE TEST (4/12/2026, Stefano: the handbrake works only while the key is held down, "no more,
## no less"). On a flat square the car goes straight at a fixed speed, steers, pulls the handbrake for
## 0.7 s, releases it and keeps steering with the throttle for 1.5 s, then straightens up. Prints the slide (degrees between nose and
## driving direction) while the brake is pulled, 0.3 s after the release and the maximum after the release, the total
## rotation of the car and whether it spun (a spin, a slide beyond 90 degrees).
## Uso: Godot_console.exe --headless --path <progetto> --script res://tools/freno_mano_test.gd -- --body=phoenix_455
##      [--steer=0.6] [--hb=0.7] (steering 0..1, seconds of handbrake)
func _slip(car: Car) -> float:
	var v := Vector3(car.linear_velocity.x, 0, car.linear_velocity.z)
	if v.length() < 3.0: return 0.0
	var f := -car.global_transform.basis.z
	return absf(rad_to_deg(Vector3(f.x, 0, f.z).signed_angle_to(v, Vector3.UP)))

func _initialize() -> void:
	await process_frame
	for a in ["steer_left", "steer_right", "throttle", "brake", "handbrake", "nitro"]:
		if not InputMap.has_action(a): InputMap.add_action(a)
	var steer := 0.6
	var hb := 0.7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--body="): Car.player_body = a.substr(7)
		if a.begins_with("--steer="): steer = float(a.substr(8))
		if a.begins_with("--hb="): hb = float(a.substr(5))
	var floor := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4000, 1, 4000)
	cs.shape = box
	cs.position.y = -0.5
	floor.add_child(cs)
	root.add_child(floor)
	for tcs in [true, false]:
		for kmh in [60.0, 100.0, 140.0, 180.0]:
			var v: float = kmh / 3.6
			var car := Car.new()
			root.add_child(car)
			car.setup(Car.Driver.PLAYER, Color.RED, null)
			car.abs_on = tcs; car.tcs_on = tcs
			car.global_position = Vector3(0, 0.6, 0)
			car.frozen = false
			for i in 20: await physics_frame
			car.linear_velocity = -car.global_transform.basis.z * v
			var yaw0 := car.global_rotation.y
			var yaw_acc := 0.0; var last := yaw0
			var slip_hb := 0.0; var slip_03 := 0.0; var slip_after := 0.0; var v_rel := 0.0
			# 0,2 s dritto, 0,3 s sterzo, 0,7 s freno a mano + sterzo, 1,5 s gas + sterzo, 1,5 s gas dritto
			for i in 252:
				var t := i / 60.0
				car.in_steer = 0.0 if t < 0.2 or t >= 2.7 else steer
				car.in_handbrake = t >= 0.5 and t < 0.5 + hb
				car.in_throttle = 0.0 if car.in_handbrake else (1.0 if car.speed < v else 0.0)
				car.in_brake = 0.0
				await physics_frame
				var y := car.global_rotation.y
				yaw_acc += wrapf(y - last, -PI, PI); last = y
				var s := _slip(car)
				if car.in_handbrake: slip_hb = maxf(slip_hb, s)
				if t >= 0.5 + hb:
					slip_after = maxf(slip_after, s)
					if absf(t - 0.8 - hb) < 0.009: slip_03 = s
					if absf(t - 0.5 - hb) < 0.009: v_rel = car.speed * 3.6
			print("[FRENO A MANO] %s tcs=%s %3d km/h -> slide with the brake %.0f degrees, at release %3d km/h, 0.3 s later %.0f degrees, max afterwards %.0f degrees, total rotation %.0f degrees%s" % [Car.player_body, tcs, kmh, slip_hb, v_rel, slip_03, slip_after, absf(rad_to_deg(yaw_acc)), "  SPIN" if slip_after > 90.0 else ""])
			car.queue_free()
			await physics_frame
	quit()
