## Диагностика п.2 (математика): rects слотов DollStage и экранные AABB
## 3D-моделей (кукол врагов и пропов) — ищем попадание чужой геометрии
## в спрайт-окно врага.
extends Node

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4811)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    await frames(12)   # дать калибровке слотов пройти
    var stage = d._doll_stage
    print("== SLOT RECTS ==")
    for i in range(stage._slots.size()):
        var s = stage._slots[i]
        var r: Rect2 = s["rect"]
        var who := "empty"
        if s["doll"] != null:
            if s["doll"] is CharDoll:
                who = "doll"
            else:
                who = "prop"
        print("SLOT %d %s %.1f %.1f %.1f %.1f" % [i, who,
            r.position.x, r.position.y, r.size.x, r.size.y])
    # Пересечения соседних окон
    print("== WINDOW OVERLAPS ==")
    var rects: Array = []
    for i in range(stage._slots.size()):
        rects.append(stage._slots[i]["rect"])
    for i in range(rects.size()):
        for j in range(i + 1, rects.size()):
            if rects[i].intersects(rects[j]):
                var a := who_is(stage, i)
                var b := who_is(stage, j)
                if a != "empty" and b != "empty":
                    print("OVERLAP slots %d(%s) x %d(%s): %s" % [i, a, j, b,
                        rects[i].intersection(rects[j])])
    # Экранные AABB моделей пропов: проецируем глобальные AABB через камеру
    print("== PROP MODEL AABBs ==")
    var cam: Camera3D = stage._cam
    for i in range(stage._slots.size()):
        var s = stage._slots[i]
        var doll = s["doll"]
        if doll == null or doll is CharDoll:
            continue
        var anchor: Node3D = s["anchor"]
        if anchor.get_child_count() == 0:
            continue
        var model: Node3D = anchor.get_child(0)
        var aabb: AABB = model.get_aabb() if model is Node3D else AABB()
        # мировой AABB: модель не повёрнута на верхнем уровне — берём
        # позиции углов в глобальных координатах
        var corners: Array = []
        var mn: Vector3 = aabb.position
        var mx: Vector3 = aabb.end
        for x in [mn.x, mx.x]:
            for y in [mn.y, mx.y]:
                for z in [mn.z, mx.z]:
                    corners.append(model.to_global(Vector3(x, y, z)))
        var pmin := Vector2(INF, INF)
        var pmax := Vector2(-INF, -INF)
        for c in corners:
            var p: Vector2 = cam.unproject_position(c)
            pmin = pmin.min(p)
            pmax = pmax.max(p)
        print("PROP %d screen aabb %.1f %.1f %.1f %.1f" % [i,
            pmin.x, pmin.y, pmax.x, pmax.y])
        # пересечение с окнами СОСЕДЕЙ (обоих видов)
        for j in range(rects.size()):
            if j == i:
                continue
            var rj: Rect2 = rects[j]
            var inter := rj.intersection(Rect2(pmin, pmax - pmin))
            if inter.get_area() > 1.0:
                var whoj := who_is(stage, j)
                if whoj != "empty":
                    print("  PROP %d LEAKS into slot %d (%s) area %.1f" % [
                        i, j, whoj, inter.get_area()])
    print("PROBE_P2B DONE")
    get_tree().quit(0)

func who_is(stage, i: int) -> String:
    var doll = stage._slots[i]["doll"]
    if doll == null:
        return "empty"
    if doll is CharDoll:
        return "doll"
    return "prop"
