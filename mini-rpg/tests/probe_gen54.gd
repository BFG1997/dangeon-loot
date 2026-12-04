## ЗОНД 54c: ДИАГНОСТИКА ГЕНЕРАЦИИ — сколько помещений получают двери
## и по каким причинам остальные откатываются. 100 этажей, средние числа.
## Запуск: godot --headless --path . res://tests/probe_gen54.tscn
extends Node

const N_SEEDS := 100

func _ready() -> void:
    print("=== PROBE 54c: генерация ===")
    var total_rooms := 0
    var total_locked := 0
    var total_plain := 0
    var no_spot := 0
    var connect_fail := 0
    var interior_fail := 0
    for seed_i in range(N_SEEDS):
        seed(10000 + seed_i)
        var boss_present := false
        var level := DungeonBestiary.generate_floor(
            1 + (seed_i % 3), boss_present, "dungeon_1")
        var rooms: Array[Rect2i] = level["rooms"]
        total_rooms += rooms.size()
        total_locked += (level["door_tiles"] as Array).size()
        total_plain += (level["plain_doors"] as Array).size()
        # сколько комнат ВООБЩЕ имеют валидное место под дверь (юг/восток,
        # снаружи коридор) — диагностика через прямой пересчёт
        var grid: Array[String] = level["grid"]
        for room in rooms:
            var has_spot := false
            for y in range(room.position.y, room.end.y):
                for x in range(room.position.x, room.end.x):
                    var edge := x == room.position.x \
                        or x == room.end.x - 1 \
                        or y == room.position.y or y == room.end.y - 1
                    if not edge:
                        continue
                    var t := Vector2i(x, y)
                    if String(grid[t.y][t.x]) != "#":
                        continue
                    var n := DungeonBestiary._ring_normal(t, room)
                    if n == Vector2i.ZERO:
                        continue
                    if n != Vector2i(0, -1) and n != Vector2i(-1, 0):
                        continue
                    var inward: Vector2i = t + n
                    var outward: Vector2i = t - n
                    if not DungeonBestiary._open_floor(grid, inward) \
                            or not DungeonBestiary._open_floor(grid, outward):
                        continue
                    if DungeonBestiary._in_any_room(rooms, outward):
                        continue
                    has_spot = true
                    break
                if has_spot:
                    break
            if not has_spot:
                no_spot += 1
    print("этажей: ", N_SEEDS)
    print("комнат на этаж: ", float(total_rooms) / N_SEEDS)
    print("дверей D на этаж: ", float(total_locked) / N_SEEDS)
    print("дверей d на этаж: ", float(total_plain) / N_SEEDS)
    print("комнат без места под дверь: ", float(no_spot) / N_SEEDS)
    get_tree().quit(0)
