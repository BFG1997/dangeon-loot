## ЗОНД 52b: распределение дверей по СТОРОНАМ кольца комнаты.
## В изометрии DIAMOND_DOWN видимые фасады блока смотрят ВНИЗ-экрана:
##   южная сторона (нормаль (0,-1), наружу (0,+1)) — фасад Y+ к коридору;
##   восточная сторона (нормаль (-1,0), наружу (+1,0)) — фасад X+ к коридору;
##   северная/западная — фасады смотрят В КОМНАТУ, от коридора видна только
##   крышка блока: дверь там «висит в воздухе» (ведёт в никуда визуально).
extends Node

const N_SEEDS := 200

func _ready() -> void:
    print("=== PROBE 52b: стороны дверей ===")
    var stat := {"N": 0, "S": 0, "E": 0, "W": 0, "corner": 0}
    var orient_stat := {"ew": 0, "ns": 0}
    var orient_by_side := {"N": {"ew": 0, "ns": 0}, "S": {"ew": 0, "ns": 0},
        "E": {"ew": 0, "ns": 0}, "W": {"ew": 0, "ns": 0}}
    for s in range(1, N_SEEDS + 1):
        seed(3000 + s * 17)
        var lvl: Dictionary = DungeonBestiary.generate_floor(2, false,
            "dungeon_1")
        var rect_of_door := {}
        for rec in lvl.get("plain_door_rooms", []):
            rect_of_door[rec["door"] as Vector2i] = rec["rect"]
        for rec in lvl.get("locked_rooms", []):
            rect_of_door[rec["door"] as Vector2i] = rec["rect"]
        var all_doors: Array = []
        all_doors.append_array(lvl.get("plain_doors", []))
        all_doors.append_array(lvl.get("door_tiles", []))
        for t_v in all_doors:
            var t: Vector2i = t_v
            var room: Rect2i = rect_of_door.get(t, Rect2i(-1, -1, 0, 0))
            var n: Vector2i = DungeonBestiary._ring_normal(t, room)
            var side := "?"
            if n == Vector2i(1, 0):
                side = "W"
            elif n == Vector2i(-1, 0):
                side = "E"
            elif n == Vector2i(0, 1):
                side = "N"
            elif n == Vector2i(0, -1):
                side = "S"
            else:
                side = "corner"
            stat[side] += 1
            # ориентация как в _spawn_doors (dungeon.gd)
            var solid := func(d: Vector2i) -> bool:
                var q := t + d
                if q.x < 0 or q.y < 0 or q.x >= DungeonBestiary.MAP_W \
                        or q.y >= DungeonBestiary.MAP_H:
                    return true
                return DungeonBestiary.SOLID.contains(
                    String(lvl["grid"][q.y][q.x]))
            var ew: bool = solid.call(Vector2i(1, 0)) \
                and solid.call(Vector2i(-1, 0))
            var ns: bool = solid.call(Vector2i(0, 1)) \
                and solid.call(Vector2i(0, -1))
            var orient := "ew" if ew or not ns else "ns"
            orient_stat[orient] += 1
            if orient_by_side.has(side):
                orient_by_side[side][orient] += 1
    print("стороны: ", stat)
    print("ориентации: ", orient_stat)
    print("ориентация по сторонам: ", orient_by_side)
    get_tree().quit(0)
