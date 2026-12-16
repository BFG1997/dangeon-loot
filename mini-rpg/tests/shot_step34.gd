## Съёмка шага 34: подземелье 112x84 с ЗАПЕРТОЙ ДВЕРЬЮ и ключами в HUD,
## а также отскейленный зал босса. Запуск под Xvfb:
##   xvfb-run godot --path . --rendering-driver opengl3 res://tests/shot_step34.tscn
extends Node

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    # --- данж: герой с ключами у запертой двери ---
    Game.new_run(1, "barbarian")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3401)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.0).timeout
    Game.add_key()
    Game.add_key()
    if dungeon._doors.size() > 0:
        var door: Dictionary = dungeon._doors[0]
        var dpos: Vector2 = door["pos"]
        # ставим героя чуть ниже двери (снаружи комнаты, дверь в кадре)
        dungeon.player.position = dpos + Vector2(0, 34)
        await get_tree().create_timer(0.6).timeout
    await snap("/tmp/step34_dungeon_door.png")

    # --- этаж босса: большой зал с ковровой дорожкой ---
    dungeon.queue_free()
    await get_tree().process_frame
    await get_tree().process_frame
    Game.dungeon_floor = DungeonBestiary.FLOORS
    seed(3402)
    var boss_floor: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(boss_floor)
    await get_tree().create_timer(1.0).timeout
    await snap("/tmp/step34_boss_hall.png")

    get_tree().quit(0)
