## Быстрая съёмка данжа 2 (другая палитра) и пара контрольных углов.
extends Node

const OUT := "/home/z/my-project/download/"

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_2"
    seed(4321)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.5).timeout
    await snap(OUT + "step43_dungeon2.png")
    dungeon._cam_yaw = PI * 0.75
    dungeon._cam_yaw_to = dungeon._cam_yaw
    dungeon._world.rotation = dungeon._cam_yaw
    dungeon._world.position = dungeon._cam_anchor \
        - dungeon._cam_anchor.rotated(dungeon._cam_yaw)
    await get_tree().create_timer(0.5).timeout
    await snap(OUT + "step43_dungeon2_135.png")
    get_tree().quit(0)
