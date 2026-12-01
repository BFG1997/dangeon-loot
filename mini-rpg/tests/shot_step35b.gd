## Съёмка шага 35 (доб.): портал выхода на этаже босса после победы.
extends Node

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = DungeonBestiary.FLOORS
    Game.current_dungeon = "dungeon_1"
    Game.demon_defeated = true   # босс повержен — портал выхода есть
    seed(3510)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.0).timeout
    if dungeon._stairs_exit.has("pos"):
        dungeon.player.position = (dungeon._stairs_exit["pos"] as Vector2) \
            + Vector2(0, 30)
        await get_tree().create_timer(0.8).timeout
    await snap("/tmp/step35_portal.png")
    print("SHOTS DONE")
    get_tree().quit(0)
