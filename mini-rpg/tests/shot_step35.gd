## Съёмка шага 35: новые текстуры (варианты стен/полов), камера ближе (zoom 2),
## крупные сундуки (проходимые), крупный реквизит, новые лестницы-спрайты,
## разнообразие тем (данж 1 катакомбы и данж 3 гроты). Запуск под Xvfb:
##   godot --path . --rendering-driver opengl3 res://tests/shot_step35.tscn
extends Node

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    # --- кадр 1: данж 1, этаж 1 (катакомбы) — спавн, новая кладка, реквизит
    Game.new_run(1, "barbarian")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3501)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.0).timeout
    await snap("/tmp/step35_dungeon_spawn.png")

    # --- кадр 2: у сундука (крупный, проходимый) и реквизита
    if dungeon._chests.size() > 0:
        var cpos: Vector2 = dungeon._chests[0]["pos"]
        dungeon.player.position = cpos + Vector2(26, 10)
        await get_tree().create_timer(0.8).timeout
    await snap("/tmp/step35_dungeon_chest.png")

    # --- кадр 3: новая лестница вниз (спрайт, свет, искры)
    if dungeon._stairs_down.has("pos"):
        var spos: Vector2 = dungeon._stairs_down["pos"]
        dungeon.player.position = spos + Vector2(0, 30)
        await get_tree().create_timer(0.8).timeout
    await snap("/tmp/step35_dungeon_stairs.png")
    dungeon.queue_free()
    await get_tree().process_frame
    await get_tree().process_frame

    # --- кадр 4: данж 3, этаж 1 (затопленные гроты) — другая тема/палитра
    Game.new_run(1, "mage")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_3"
    seed(3503)
    var grotto: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(grotto)
    await get_tree().create_timer(1.0).timeout
    if grotto._stairs_down.has("pos"):
        var spos3: Vector2 = grotto._stairs_down["pos"]
        grotto.player.position = spos3 + Vector2(-14, 26)
        await get_tree().create_timer(0.8).timeout
    await snap("/tmp/step35_dungeon3_grottos.png")

    print("SHOTS DONE")
    get_tree().quit(0)
