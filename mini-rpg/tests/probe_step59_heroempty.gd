## Зонд 59: как часто путь героя (спавн -> лестница вниз) ПУСТ по сидам.
## Запуск: godot --headless --path . res://tests/probe_step59_heroempty.tscn
extends Node

func _ready() -> void:
	print("=== PROBE 59: пустые пути героя (спавн->вниз) ===")
	var bad := 0
	var total := 0
	var bad_list := []
	for sd in [4123, 777, 9001, 315, 8080, 5150, 2600, 1999, 3333, 4444]:
		for fl_num in [1, 2, 3]:
			Game.new_run(1, "warrior")
			Game.dungeon_floor = fl_num
			seed(sd)
			var dn: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
				as PackedScene).instantiate()
			add_child(dn)
			await get_tree().physics_frame
			await get_tree().physics_frame
			total += 1
			# открыть все обычные двери (как игрок): лестница за «d» —
			# не изолят, дверь открывается бесплатно
			for rec in dn._doors:
				if not bool(rec.get("locked", false)) \
						and not bool(rec.get("opened", false)):
					dn._try_open_door(rec)
			await get_tree().physics_frame
			await get_tree().physics_frame
			var p: Array = HeroNav.find_path(dn, dn.player.position,
				dn._stairs_down["pos"])
			if p.is_empty():
				bad += 1
				bad_list.append([sd, fl_num])
			dn.free()
			await get_tree().process_frame
	print("этажей: ", total, " пустых путей героя: ", bad)
	print("плохие (seed, этаж): ", bad_list)
	get_tree().quit(0)
