## Кадр посадки героя для проверки формулы ступней (OpenGL).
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
    for foe in d._foes:
        foe["stun_until"] = Time.get_ticks_msec() + 1000000
        foe["aggro"] = false
    d.player.position = d._feet_pos(Vector2(60, 60)) \
            if not FoeNav.walkable(d, Vector2i(60, 60)) \
            else d.iso_pos(Vector2(60, 60)) + Vector2(0, 0)
    await get_tree().process_frame
    for i in range(30):
        await get_tree().process_frame
    var img: Image = (get_viewport() as Viewport).get_texture().get_image()
    img.save_png("res://test-screenshots/step58_feet_probe_B.png")
    print("saved")
    await get_tree().process_frame
    get_tree().quit(0)
