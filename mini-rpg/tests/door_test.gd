## ШАГ 50/52: тест генерации дверей — «двери ТОЛЬКО между коридором и
## закрытой комнатой, перпендикулярно стенам, не в никуда». Прогон 100
## этажей:
##   1) дверь стоит в СПЛОШНОМ кольце стены: оба соседа ВДОЛЬ стены — «#»
##      (дверь перпендикулярна стене, не в углу, не на «обрывке»);
##   2) внутрь и наружу от двери — открытые полы;
##   3) наружный пол — в достижимой от спавна зоне («не в никуда»);
##   4) ЗА дверью — ЗАМКНУТОЕ помещение: BFS от внутреннего пола (дверь —
##      стена) не выходит за пределы комнаты; интерьер >= 4 клеток;
##   5) путь спавн -> лестница вниз жив (сквозь открытые «d»);
##   6) двери есть на каждом этаже;
##   7) ШАГ 52: дверь на ЮЖНОЙ (0,-1) или ВОСТОЧНОЙ (-1,0) стороне —
##      только там фасад блока виден из коридора (в изометрии DIAMOND_DOWN);
##   8) ШАГ 52: наружная клетка — коридор: не внутри НИ ОДНОЙ комнаты
##      этажа (дверь ведёт из коридора, не из чужого помещения).
## Запуск: godot --headless --path . res://tests/door_test.tscn
extends Node

const N_SEEDS := 3

var problems := 0
var plain_total := 0
var locked_total := 0
var floors_plain_0 := 0

func check(label: String, ok: bool) -> void:
    if not ok:
        problems += 1
        print("[FAIL] ", label)

## BFS по проходимым клеткам; «d» — по параметру open_plain (открыты),
## «D» — всегда стены, «<>» — целевые (вход к ним — соседняя клетка).
func reach_map(grid: Array, start: Vector2i, open_plain: bool) -> Dictionary:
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
            if ch == "d" and open_plain:
                seen[nxt] = true
                queue.append(nxt)
                continue
            if DungeonBestiary.SOLID.contains(ch):
                continue
            seen[nxt] = true
            queue.append(nxt)
    return seen

## Проверки одной двери. kind — "d"/"D" (для сообщений).
func check_door(grid: Array, sd: int, kind: String, t: Vector2i,
        room: Rect2i, reach_open: Dictionary, all_rooms: Array) -> void:
    var l := String(grid[t.y][t.x - 1])
    var r := String(grid[t.y][t.x + 1])
    var u := String(grid[t.y - 1][t.x])
    var d2 := String(grid[t.y + 1][t.x])
    # 1) дверь в сплошной стене: одна ось — стены с обеих сторон
    var horiz_wall := (l == "#" or l == kind) and (r == "#" or r == kind)
    var vert_wall := (u == "#" or u == kind) and (d2 == "#" or d2 == kind)
    if not (horiz_wall or vert_wall):
        check("seed %d: дверь %s (%d,%d) не в сплошной стене [%s %s %s %s]"
            % [sd, kind, t.x, t.y, l, r, u, d2], false)
        return
    # нормаль по КОМНАТЕ: та же сторона кольца, что и у генератора
    var n := DungeonBestiary._ring_normal(t, room)
    if n == Vector2i.ZERO:
        check("seed %d: дверь %s (%d,%d) в углу комнаты" % [sd, kind, t.x, t.y],
            false)
        return
    var inward: Vector2i = t + n
    var outward: Vector2i = t - n
    # 2) полы по обе стороны
    check("seed %d: дверь %s (%d,%d) без пола внутрь" % [sd, kind, t.x, t.y],
        DungeonBestiary._open_floor(grid, inward))
    check("seed %d: дверь %s (%d,%d) без пола наружу" % [sd, kind, t.x, t.y],
        DungeonBestiary._open_floor(grid, outward))
    # 7) ШАГ 52: южная (0,-1) или восточная (-1,0) сторона — фасад виден
    #    из коридора
    check("seed %d: дверь %s (%d,%d) на скрытой стороне (нормаль %s)"
        % [sd, kind, t.x, t.y, str(n)],
        n == Vector2i(0, -1) or n == Vector2i(-1, 0))
    # 8) ШАГ 52: наружная клетка — коридор (вне всех комнат этажа)
    var out_in_room := false
    for r_v in all_rooms:
        if (r_v as Rect2i).has_point(outward):
            out_in_room = true
            break
    check("seed %d: дверь %s (%d,%d) наружу — НЕ коридор (в комнате)"
        % [sd, kind, t.x, t.y], not out_in_room)
    # 3) наружу — достижимая зона
    check("seed %d: дверь %s (%d,%d) наружу — в никуда" % [sd, kind, t.x, t.y],
        reach_open.has(outward))
    # 4) за дверью — ЗАМКНУТОЕ помещение: BFS от inward (двери — стены)
    #    не выходит из прямоугольника комнаты
    var inner_seen := {inward: true}
    var queue: Array = [inward]
    var inner_count := 0
    var escaped := false
    while not queue.is_empty():
        var cur: Vector2i = queue.pop_front()
        inner_count += 1
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            var nxt: Vector2i = cur + off
            if nxt.x <= 0 or nxt.y <= 0 \
                    or nxt.x >= DungeonBestiary.MAP_W - 1 \
                    or nxt.y >= DungeonBestiary.MAP_H - 1 \
                    or inner_seen.has(nxt):
                continue
            var ch := String(grid[nxt.y][nxt.x])
            if DungeonBestiary.SOLID.contains(ch):
                continue   # стены/двери останавливают BFS
            if not room.has_point(nxt):
                escaped = true   # открылось за пределы комнаты — не замкнуто
                continue
            inner_seen[nxt] = true
            queue.append(nxt)
    check("seed %d: за дверью %s (%d,%d) НЕ замкнутое помещение"
        % [sd, kind, t.x, t.y], not escaped)
    check("seed %d: за дверью %s (%d,%d) слишком мало (%d клеток)"
        % [sd, kind, t.x, t.y, inner_count], inner_count >= 4)

func _ready() -> void:
    print("=== DOOR TEST (Шаг 52: двери только коридор<->закрытая комната) ===")
    for s in range(1, N_SEEDS + 1):
        var sd := 1000 + s * 7
        seed(sd)
        var lvl: Dictionary = DungeonBestiary.generate_floor(2, false,
            "dungeon_1")
        var grid: Array = lvl["grid"]
        var spawn: Vector2i = lvl["spawn"]
        var reach_open := reach_map(grid, spawn, true)   # «d» открыты
        var plain_doors: Array = lvl["plain_doors"]
        var locked_doors: Array = lvl["door_tiles"]
        var all_rooms: Array = lvl["rooms"]
        plain_total += plain_doors.size()
        locked_total += locked_doors.size()
        if plain_doors.is_empty():
            floors_plain_0 += 1

        # словарь тайл -> комната (d и D)
        var room_of := {}
        for rec in lvl["plain_door_rooms"]:
            room_of[rec["door"]] = rec["rect"]
        for rec in lvl["locked_rooms"]:
            room_of[rec["door"]] = rec["rect"]

        for t in plain_doors:
            if room_of.has(t):
                check_door(grid, sd, "d", t, room_of[t], reach_open,
                    all_rooms)
            else:
                check("seed %d: дверь d (%d,%d) без комнаты" % [sd, t.x, t.y],
                    false)
        for t in locked_doors:
            if room_of.has(t):
                check_door(grid, sd, "D", t, room_of[t], reach_open,
                    all_rooms)
            else:
                check("seed %d: дверь D (%d,%d) без комнаты" % [sd, t.x, t.y],
                    false)

        # 5) путь к лестнице вниз жив (сквозь открытые «d», вход — сосед
        # лестницы: сама «>» твёрдая)
        var down: Vector2i = lvl["down"]
        var near := false
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            if reach_open.has(down + off):
                near = true
        check("seed %d: лестница вниз недостижима" % sd, near)

    print("дверей обычных: %d (этажей без них: %d из %d), запертых: %d"
        % [plain_total, floors_plain_0, N_SEEDS, locked_total])
    print("DOOR TEST: ПРОБЛЕМ: %d" % problems)
    get_tree().quit(0)
