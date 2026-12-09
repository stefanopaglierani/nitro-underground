extends SceneTree
## PROVA DELLO STERZO (4/12/2026, Stefano: "sopra i 100 all'ora non curva"). Su un piazzale piatto l'auto del
## giocatore viene lanciata dritta a una velocita' fissa, poi gira con lo sterzo tutto da una parte tenendo la
## velocita' (gas quando scende sotto). Dopo 2,5 s stampa velocita', raggio della curva e accelerazione laterale.
## Uso: Godot_console.exe --headless --path <progetto> --script res://tools/sterzo_test.gd -- --body=phoenix_455 --tcs=1
func _initialize() -> void:
	await process_frame
	for a in ["steer_left", "steer_right", "throttle", "brake", "handbrake", "nitro"]:
		if not InputMap.has_action(a): InputMap.add_action(a)
	var tcs := true
	var steer := 1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--body="): Car.player_body = a.substr(7)
		if a.begins_with("--tcs="): tcs = a.substr(6) == "1"
		if a.begins_with("--steer="): steer = float(a.substr(8))
	var floor := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4000, 1, 4000)
	cs.shape = box
	cs.position.y = -0.5
	floor.add_child(cs)
	root.add_child(floor)
	for kmh in [60.0, 100.0, 130.0, 160.0, 190.0]:
		var v: float = kmh / 3.6
		var car := Car.new()
		root.add_child(car)
		car.setup(Car.Driver.PLAYER, Color.RED, null)
		car.abs_on = tcs; car.tcs_on = tcs
		car.global_position = Vector3(0, 0.6, 0)
		car.frozen = false
		for i in 20: await physics_frame
		car.linear_velocity = -car.global_transform.basis.z * v
		var yaw_sum := 0.0; var n := 0; var vs := 0.0; var slip := 0.0
		for i in 150:
			car.in_steer = steer if i > 10 else 0.0
			car.in_throttle = 1.0 if car.speed < v else 0.0
			car.in_brake = 0.0
			await physics_frame
			if i > 60:
				yaw_sum += absf(car.angular_velocity.y); vs += car.speed; n += 1
				slip = maxf(slip, absf(car.lateral))
		var yaw: float = yaw_sum / n; var sp: float = vs / n
		print("[STERZO] %s tcs=%s %3d km/h -> velocita' %3d km/h, giro %.2f rad/s, raggio %.0f m, laterale %.1f m/s2 (%.2f g), scivolata max %.1f m/s" % [Car.player_body, tcs, kmh, sp * 3.6, yaw, sp / maxf(yaw, 0.001), sp * yaw, sp * yaw / 9.8, slip])
		car.queue_free()
		await physics_frame
	quit()
