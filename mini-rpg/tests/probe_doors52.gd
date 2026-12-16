## ЗОНД ШАГА 52: куда выходят двери?
## Проверяем для каждой двери (d/D) на 200 этажах:
##   1) наружный сосед — ВНУТРИ какого-нибудь прямоугольника комнаты?
##   2) сколько открытых соседей у наружной клетки (ширина «коридора»);
##   3) наружный коридор — узкая щель между двумя кольцами (обе стороны
##      на 2 клетки — кольца запертых/обычных комнат)?
##   4) сосед наружной клетки ВДОЛЬ стены — тоже пол (коридор идёт вдоль)?
## Печатаем статистику и до 10 примеров «подозрительных» дверей ASCII.
## Запуск: godot --headless --path . res://tests/probe_doors52.tscn
extends Node

const N_SEEDS := 200

func reach_map(grid: Array, start: Vector2i) -> Dictionary:
    var seen := {start: true}
    var queue: Array = [start]
    while not queue.is_empty():
        var cur: Vector2i = queue.pop_front()
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            var nxt: Vector2i = cur + off
            if nxt.x <= 0 or nxt.y <= 0 \
                    or nxt.x >= DungeonBestiary.MAP_W - 1 \
                    or nxt.y >= DungeonBestiary.MAP_H - 1 \
                    or seen.has(nxt):
                continue
            var ch := String(grid[nxt.y][nxt.x])
            if ch == "d":
                seen[nxt] = true
                queue.append(nxt)
                continue
            if DungeonBestiary.SOLID.contains(ch):
                continue
            seen[nxt] = true
            queue.append(nxt)
    return seen

func _ready() -> void:
    print("=== PROBE 52: куда выходят двери ===")
    var stat := {
        "doors": 0, "out_in_own_room": 0, "out_in_other_room": 0,
        "out_nbr_open_0": 0, "out_nbr_open_1": 0, "out_nbr_open_2": 0,
        "out_nbr_open_3p": 0, "slot_between_rings": 0, "along_wall_floor": 0,
    }
    var examples: Array[String] = []
    for s in range(1, N_SEEDS + 1):
        var sd := 2000 + s * 13
        seed(sd)
        var lvl: Dictionary = DungeonBestiary.generate_floor(2, false,
            "dungeon_1")
        var grid: Array = lvl["grid"]
        var spawn: Vector2i = lvl["spawn"]
        var reach := reach_map(grid, spawn)
        # все прямоугольники комнат (в т.ч. с дверями)
        var rects: Array[Rect2i] = []
        var rect_of_door := {}
        for rec in lvl.get("plain_door_rooms", []):
            rects.append(rec["rect"] as Rect2i)
            rect_of_door[rec["door"] as Vector2i] = rec["rect"]
        for rec in lvl.get("locked_rooms", []):
            rects.append(rec["rect"] as Rect2i)
            rect_of_door[rec["door"] as Vector2i] = rec["rect"]
        var all_doors: Array = []
        all_doors.append_array(lvl.get("plain_doors", []))
        all_doors.append_array(lvl.get("door_tiles", []))
        for t_v in all_doors:
            var t: Vector2i = t_v
            stat["doors"] += 1
            var room: Rect2i = rect_of_door.get(t, Rect2i(-1, -1, 0, 0))
            var n: Vector2i = DungeonBestiary._ring_normal(t, room)
            if n == Vector2i.ZERO:
                continue
            var outward: Vector2i = t - n
            # 1) внутри своей комнаты?
            if room.has_point(outward):
                stat["out_in_own_room"] += 1
            # 2) внутри ДРУГОЙ комнаты?
            var in_other := false
            for r in rects:
                if (r as Rect2i).has_point(outward):
                    in_other = true
                    break
            if in_other:
                stat["out_in_other_room"] += 1
                if examples.size() < 10:
                    examples.append("seed %d дверь (%d,%d): наружу (%d,%d) В ДРУГОЙ КОМНАТЕ" % [sd, t.x, t.y, outward.x, outward.y])
            # 3) открытые соседи наружной клетки (без самой двери)
            var open_nbrs := 0
            for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                    Vector2i(0, -1)]:
                var nb: Vector2i = outward + off
                if nb == t:
                    continue
                if DungeonBestiary._open_floor(grid, nb):
                    open_nbrs += 1
            if open_nbrs == 0:
                stat["out_nbr_open_0"] += 1
            elif open_nbrs == 1:
                stat["out_nbr_open_1"] += 1
            elif open_nbrs == 2:
                stat["out_nbr_open_2"] += 1
            else:
                stat["out_nbr_open_3p"] += 1
            # 4) узкая щель: по обе стороны поперёк нормали — кольца (сосед
            # наружной клетки вдоль стены — стена, и с той стороны на 2 — стена)
            var along := Vector2i(n.y, n.x) if n.x == 0 else Vector2i(n.y, n.x)
            var s1: Vector2i = outward + along
            var s2: Vector2i = outward - along
            var w1 := not DungeonBestiary._open_floor(grid, s1)
            var w2 := not DungeonBestiary._open_floor(grid, s2)
            if w1 and w2 and open_nbrs <= 1:
                stat["slot_between_rings"] += 1
                if examples.size() < 10:
                    examples.append("seed %d дверь (%d,%d): наружу (%d,%d) — УЗКАЯ ЩЕЛЬ (соседей открытых: %d)" % [sd, t.x, t.y, outward.x, outward.y, open_nbrs])
            # 5) коридор идёт ВДОЛЬ стены (сосед вдоль стены — пол)
            if DungeonBestiary._open_floor(grid, s1) \
                    and DungeonBestiary._open_floor(grid, s2):
                stat["along_wall_floor"] += 1
    print("статистика: ", stat)
    for e in examples:
        print("  ", e)
    get_tree().quit(0)
