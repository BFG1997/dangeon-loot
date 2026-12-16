## Шаг 36: съёмка изометрии данжа на 1920x1080: спавн, лестница вниз,
## сундук. Проверяем: ромбы пола, стены-блоки с фасадами, Y-sort героя
## у стен, проекция сущностей.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 res://tests/shot_step36.tscn
extends Node

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3601)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.0).timeout
    await snap("/home/z/my-project/download/step36_iso_spawn.png")

    # лестница вниз: телепорт героя рядом (в 3 ромбах выше по экрану)
    if not dungeon._stairs_down.is_empty():
        var spos: Vector2 = dungeon._stairs_down["pos"]
        dungeon.player.position = spos + Vector2(10, -30)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step36_iso_stairs.png")

    # сундук: рядом с ним (проверка прохода сундуков и Y-sort)
    if dungeon._chests.size() > 0:
        var cpos: Vector2 = dungeon._chests[0]["pos"]
        dungeon.player.position = cpos + Vector2(-24, -10)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step36_iso_chest.png")

    get_tree().quit(0)
