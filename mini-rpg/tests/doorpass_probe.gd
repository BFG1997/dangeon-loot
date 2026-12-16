## Temp probe (шаг 57): герой физически проходит сквозь дверной проём.
## Проверяются РЕАЛЬНЫЕ проёмы сгенерированного этажа: открываем запись
## целиком (_finish_door_open), ведём коллайдер героя из наружной клетки
## внутрь комнаты и обратно. Удаляется после проверки.
extends Node

var d: Node2D

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

## Провести героя из клетки a в клетку b (физика, обычный коллайдер).
func walk(a: Vector2i, b: Vector2i, tag: String) -> bool:
    var p: CharacterBody2D = d.player
    p.position = d._feet_pos(Vector2(a))
    p.velocity = Vector2.ZERO
    var goal: Vector2 = d._feet_pos(Vector2(b))
    var best := 1.0e9
    for i in range(400):
        var dir: Vector2 = (goal - p.position).normalized()
        p.velocity = dir * 90.0
        p.move_and_slide()
        var dist: float = p.position.distance_to(goal)
        best = minf(best, dist)
        var tile: Vector2i = d._tile_at(p.position)
        if tile == b:
            print("  ", tag, " REACHED f", i, " tile=", tile, " dist=", dist)
            return true
        await get_tree().physics_frame
    print("  ", tag, " FAILED end_tile=", d._tile_at(p.position),
            " pos=", p.position, " best=", best)
    return false

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4321)
    d = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().create_timer(1.5).timeout
    d.set_physics_process(false)
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
    var two := 0
    var ns_rec: Dictionary = {}
    var ew_rec: Dictionary = {}
    for rec in d._doors:
        var tiles: Array = rec["tiles"]
        if tiles.size() == 2:
            two += 1
        var orient := String(rec.get("orient", ""))
        if orient == "ns" and ns_rec.is_empty():
            ns_rec = rec
        if orient == "ew" and ew_rec.is_empty():
            ew_rec = rec
    print("GATES total=", d._doors.size(), " two-cell=", two)
    var ok := {"ns": false, "ew": false}
    for pair in [["ns", ns_rec], ["ew", ew_rec]]:
        var tag := String(pair[0])
        var rec: Dictionary = pair[1]
        if rec.is_empty():
            print("  ", tag, " NO GATE")
            continue
        var t: Vector2i = rec["tile"]
        var n := Vector2i(0, -1) if tag == "ns" else Vector2i(-1, 0)
        var out: Vector2i = t - n
        var inn: Vector2i = t + n
        var tiles: Array = rec["tiles"]
        print("DOOR ", tag, " tiles=", tiles, " out=", out, " in=", inn)
        d._finish_door_open(rec)
        await frames(2)
        print("  cells solid door=", d._tile_is_solid(d.iso_pos(Vector2(t))),
                " partner=", d._tile_is_solid(
                    d.iso_pos(Vector2(tiles[1])) if tiles.size() > 1 else Vector2.ZERO))
        var a := await walk(out, inn, tag + " in")
        var b := await walk(inn, out, tag + " out")
        ok[tag] = a and b
    print("RESULT ns=", ok["ns"], " ew=", ok["ew"])
    get_tree().quit(0)
