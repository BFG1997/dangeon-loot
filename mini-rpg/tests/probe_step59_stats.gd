## Зонд 59: статистика генерации комнат/коридоров (ДО и ПОСЛЕ шага 59).
## Запуск: godot --headless --path . res://tests/probe_step59_stats.tscn
extends Node

const N_SEEDS := 30

func _ready() -> void:
	print("=== PROBE 59: генерация (комнаты/площади) ===")
	var rooms_n := 0
	var area_sum := 0
	var w_sum := 0
	var h_sum := 0
	var rooms_cnt := 0
	var walk_sum := 0
	var big_cnt := 0
	var floors := 0
	var plain_sum := 0
	var locked_sum := 0
	for s in range(N_SEEDS):
		seed(5900 + s)
		for f in range(1, 4):
			var fl: Dictionary = DungeonBestiary.generate_floor(f,
				false, "dungeon_1")
			var rooms: Array[Rect2i] = fl["rooms"]
			rooms_n += rooms.size()
			plain_sum += (fl["plain_doors"] as Array).size()
			locked_sum += (fl["door_tiles"] as Array).size()
			for r in rooms:
				area_sum += r.size.x * r.size.y
				w_sum += r.size.x
				h_sum += r.size.y
				rooms_cnt += 1
				if r.size.x >= 22 and r.size.y >= 14:
					big_cnt += 1
			var g: Array[String] = fl["grid"]
			var w := 0
			for y in range(DungeonBestiary.MAP_H):
				for x in range(DungeonBestiary.MAP_W):
					if not DungeonBestiary.SOLID.contains(String(g[y][x])):
						w += 1
			walk_sum += w
			floors += 1
	print("этажей: ", floors)
	print("комнат на этаж: ", float(rooms_n) / floors)
	print("средняя площадь комнаты: ", float(area_sum) / rooms_cnt)
	print("средние размеры: ", float(w_sum) / rooms_cnt, " x ",
		float(h_sum) / rooms_cnt)
	print("просторных (w>=22 и h>=14) на этаж: ",
		float(big_cnt) / floors)
	print("проходимых клеток на этаж: ", float(walk_sum) / floors)
	print("обычных дверей на этаж: ", float(plain_sum) / floors)
	print("запертых дверей на этаж: ", float(locked_sum) / floors)
	get_tree().quit()
