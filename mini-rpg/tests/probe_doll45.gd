extends Node
func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4123)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().physics_frame
    await get_tree().physics_frame
    var doll = dungeon._player_sprite
    print("doll=", doll, " aiming=", doll._aiming, " yaw=", doll._model.rotation.y)
    var y0: float = doll._model.rotation.y
    dungeon._aim_override = dungeon.player.position + Vector2(0, 90)
    for i in range(60):
        await get_tree().physics_frame
    print("after idle 60f: yaw=", doll._model.rotation.y, " delta=", absf(angle_difference(doll._model.rotation.y, y0)))
    print("aim_window=", dungeon._aim_window, " pending=", dungeon._pending_strike, " chase=", dungeon._chase_aim)
    dungeon.player.position += Vector2(40, 0)
    for i in range(20):
        await get_tree().physics_frame
    print("after move east: yaw=", doll._model.rotation.y, " east_yaw=", atan2(1.0, 0.0))
    print("doll _yaw_to=", doll._yaw_to, " _yaw=", doll._yaw, " _anim=", doll._anim)
    get_tree().quit()
