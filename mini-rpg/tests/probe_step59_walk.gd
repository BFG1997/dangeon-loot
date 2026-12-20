## Зонд 59: где герой застревает в walkthrough (seed 4123, этаж 2)
## на новой генерации. Запуск: godot --headless --path . res://tests/probe_step59_walk.tscn
extends Node

func _ready() -> void:
	print("=== PROBE 59: walkthrough seed 4123 этаж 2 ===")
	for fl_num in [1]:
		Game.new_run(1, "warrior")
		Game.dungeon_floor = fl_num
		seed(4123)
		var dn: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
			as PackedScene).instantiate()
		add_child(dn)
		await get_tree().physics_frame
		await get_tree().physics_frame
		for f in dn._foes:
			if not bool(f.get("dead", false)):
				f["stun_until"] = Time.get_ticks_msec() + 3600000
				f["speed_override"] = 0.0
				(f["node"] as Node2D).position += Vector2(0, 3000)
				f.erase("last_good")
		for prop_node in dn._entities.get_children():
			for pc in prop_node.get_children():
				if pc is StaticBody2D and pc.get_parent().name.begins_with("Prop_"):
					pc.set_deferred("monitorable", false)
					pc.collision_layer = 0
		var goal: Vector2 = dn._stairs_down["pos"]
		var hp: Array = HeroNav.find_path(dn, dn.player.position, goal)
		var fp: Array = FoeNav.find_path(dn, dn.player.position, goal)
		print("путь героя: ", hp.size(), " путь врага: ", fp.size())
		var path := hp
		var used := "hero"
		if path.is_empty():
			path = fp
			used = "foe"
		print("используется: ", used, " сегментов: ", path.size())
		if path.is_empty():
			print("ПУТЬ ПУСТ")
			get_tree().quit(0)
			return
		var body := dn.player as CharacterBody2D
		var blocked_t := 0.0
		var side_dir := 0.0
		var side_left := 0
		var tries := {}
		for wp_i in range(path.size()):
			var wp: Vector2 = path[wp_i]
			var guard_i := 0
			var stall_reported := false
			while body.position.distance_to(wp) > 6.0 and guard_i < 900:
				var stepv: Vector2 = (wp - body.position).normalized()
				if side_left > 0:
					stepv = stepv.rotated(side_dir * 0.9)
					side_left -= 1
				body.velocity = stepv * 95.0
				var before_step: Vector2 = body.position
				body.move_and_slide()
				if body.position.distance_to(before_step) < 0.3:
					blocked_t += 1.0 / 60.0
					if blocked_t > 0.15 and side_left <= 0:
						var key := str(wp_i)
						var n := int(tries.get(key, 0)) + 1
						tries[key] = n
						side_dir = 1.0 if n % 2 == 1 else -1.0
						side_left = 46
						blocked_t = 0.0
						if not stall_reported:
							print("ЗАСТРЯЛ wp#", wp_i, " at=", body.position,
								" цель=", wp, " клетка=",
								dn._tile_at(body.position), " символ='",
								String(dn._grid[dn._tile_at(body.position).y]
									[dn._tile_at(body.position).x]), "'",
								" путь=", used)
							stall_reported = true
				else:
					blocked_t = 0.0
				guard_i += 1
				await get_tree().physics_frame
			if guard_i >= 900:
				print("ГАРАНТ wp#", wp_i, " at=", body.position, " цель=", wp,
					" dist=", body.position.distance_to(wp))
		print("итог: dist до лестницы=", body.position.distance_to(goal))
	get_tree().quit(0)
