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
    # симулируем ЗАЖАТУЮ кнопку: parse_input_event обновляет маску
    var press_ev := InputEventMouseButton.new()
    press_ev.button_index = MOUSE_BUTTON_LEFT
    press_ev.pressed = true
    Input.parse_input_event(press_ev)
    await get_tree().process_frame # flush
    print("mask after parse press=", Input.get_mouse_button_mask())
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
    # курсор уводим в сторону — удержание должно вести героя за ним
    var cursor2: Vector2 = cursor + Vector2(60, 30)
    d._aim_override = cursor2
    var updates := 0
    var last_goal: Vector2 = d._cmd_goal
    for i in range(500):
        await get_tree().physics_frame
        if d._cmd_goal != last_goal:
            updates += 1
            last_goal = d._cmd_goal
        if d._cmd_mode == "":
            print("STOP t=", i, " pos=", d.player.position.round(),
                " cursor2=", cursor2.round(), " goal_updates=", updates)
            break
    # отпускаем кнопку
    var rel_ev := InputEventMouseButton.new()
    rel_ev.button_index = MOUSE_BUTTON_LEFT
    rel_ev.pressed = false
    Input.parse_input_event(rel_ev)
    await get_tree().process_frame # flush
    print("mask after release=", Input.get_mouse_button_mask())
    HeroNav.release(d)
    print("after release: mode=", d._cmd_mode, " hold=", d._cmd_hold)
    get_tree().quit()
