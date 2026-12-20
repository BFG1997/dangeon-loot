## Кадр этапа 58: герой в окружении врагов (навигация/разделение).
extends Node

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7012)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().process_frame
    await get_tree().process_frame
    if not d._doll_stage._rects_ready:
        await d._doll_stage.rects_ready
    Game.hp = 999
    var hall: Vector2 = d.player.position
    var group: Array = []
    for f in d._foes:
        if group.size() < 5 and not bool(f.get("boss", false)) \
                        and not bool(f.get("dead", false)):
            group.append(f)
    for i in range(group.size()):
        var gf: Dictionary = group[i]
        var gnode: Node2D = gf["node"]
        gnode.position = hall + Vector2.from_angle(TAU * i / 5.0 + 0.4) * 110.0
        gf["home"] = gnode.position
        gf["stun_until"] = 0
        gf["aggro"] = true
        gf["sees_now"] = true
        gf["seen_pos"] = d.player.position
    for i in range(240):
        await get_tree().process_frame
    var img: Image = (get_viewport() as Viewport).get_texture().get_image()
    img.save_png("res://test-screenshots/step58_foe_group.png")
    print("saved step58_foe_group")
    await get_tree().process_frame
    get_tree().quit(0)
