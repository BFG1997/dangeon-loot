extends Node
func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4123)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
    var cursor := Vector2.INF
    for attempt in range(400):
        var x := randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0)
        var y := randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0)
        var p := Vector2(x, y)
        if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                and p.distance_to(d.player.position) > 120.0 \
                and not FoeNav.find_path(d, d.player.position, p).is_empty():
            cursor = p
            break
    d._aim_override = cursor
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    ev.position = d._walk_view.get_canvas_transform() * cursor
    d._on_walk_click(ev)
    print("after press: hold=", d._cmd_hold, " mode=", d._cmd_mode,
        " goal=", d._cmd_goal, " mask=", Input.get_mouse_button_mask())
    for i in range(300):
        await get_tree().physics_frame
        if i % 40 == 0:
            print("t=", i, " hold=", d._cmd_hold, " mode=", d._cmd_mode,
                " pos=", d.player.position.round(), " goal=", d._cmd_goal.round(),
                " path=", d._cmd_path.size(), " dist=", int(d.player.position.distance_to(cursor)))
        if d._cmd_mode == "":
            print("ARRIVED at t=", i)
            break
    get_tree().quit()
