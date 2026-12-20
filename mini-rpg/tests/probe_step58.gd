## Отладка work4-проверок: низ модели и проекция ступней героя.
extends Node

func _min_y_nodes(node: Node3D, parent: Transform3D = Transform3D.IDENTITY,
        acc: Array = [], path: String = "") -> Array:
    var xf := parent * node.transform
    if node is MeshInstance3D:
        var box: AABB = (node as MeshInstance3D).get_aabb()
        for i in range(8):
            var p: Vector3 = xf * box.get_endpoint(i)
            acc.append([p.y, path + "/" + node.name])
    for child in node.get_children():
        if child is Node3D:
            _min_y_nodes(child as Node3D, xf, acc, path + "/" + node.name)
    return acc

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7123)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().process_frame
    await get_tree().process_frame
    if not d._doll_stage._rects_ready:
        await d._doll_stage.rects_ready
    var doll: Variant = d._player_sprite
    print("doll type: ", doll.get_class() if doll != null else "null")
    if doll is CharDoll:
        doll._set_anim("idle")
        doll._pose(0.0)
        var acc: Array = _min_y_nodes(doll._model)
        acc.sort_custom(func(a, b): return a[0] < b[0])
        print("=== 5 самых низких точек модели ===")
        for i in range(mini(5, acc.size())):
            print("  y=%.4f  %s" % [acc[i][0], acc[i][1]])
        print("min_y=%.4f" % acc[0][0])
        var spr: Sprite2D = doll.get_node_or_null("DollSprite")
        if spr != null:
            var rect: Rect2 = spr.region_rect
            var s: float = spr.scale.x
            var feet_tex: float = d._doll_stage.slot_feet_y(doll._slot)
            var feet_local: float = (feet_tex - rect.position.y
                    - rect.size.y * 0.5) * s
            print("doll.scale.y=", doll.scale.y, " spr.pos.y=", spr.position.y,
                    " feet_local=", feet_local)
            print("check2 value=", absf(doll.scale.y * spr.position.y
                    + feet_local))
    await get_tree().process_frame
    get_tree().quit(0)
