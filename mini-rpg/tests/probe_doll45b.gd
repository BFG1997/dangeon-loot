extends Node
func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4123)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(dungeon)
    dungeon._mouse_scheme = false
    await get_tree().physics_frame
    await get_tree().physics_frame
    var doll = dungeon._player_sprite
    # имитируем контекст: 60 кадров (как секция 4 теста)
    for i in range(60):
        await get_tree().physics_frame
    for i in range(60):
        await get_tree().physics_frame
    var yaw0: float = doll._model.rotation.y
    dungeon._aim_override = dungeon.player.position + Vector2(0, 90)
    for i in range(60):
        await get_tree().physics_frame
    print("idle delta=", absf(angle_difference(doll._model.rotation.y, yaw0)))
    var p0: Vector2 = dungeon.player.position
    dungeon.player.position += Vector2(40, 0)
    for i in range(60):
        await get_tree().physics_frame
    print("after east: yaw=", doll._model.rotation.y, " east=", atan2(1.0,0.0),
        " aim_window=", dungeon._aim_window, " pending=", dungeon._pending_strike.is_empty(),
        " chase=", dungeon._chase_aim, " pos_delta=", dungeon.player.position - p0)
    get_tree().quit()
