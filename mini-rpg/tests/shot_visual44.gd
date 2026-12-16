## Визуальные пробы данжа (шаг 44): обычный ракурс, повёрнутая камера,
## участок с факелом, герой за стеной (occlusion). Не часть регресса.
extends Node

var out_dir := "user://shots44"

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    DirAccess.make_dir_recursive_absolute(out_dir)
    Game.new_run(1, "barbarian")
    Platform.calls.clear()
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn") \
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(2.0).timeout

    # 1) обычный ракурс у спавна
    await snap(out_dir + "/v1_normal.png")

    # 2) герой за стеной: ищем клетку пола сразу к северу от стены
    var grid: Array = dungeon._grid
    var spot := Vector2i(-1, -1)
    for y in range(2, grid.size() - 2):
        for x in range(2, (grid[y] as String).length() - 2):
            if (grid[y] as String)[x] == "." \
                    and (grid[y + 1] as String)[x] == "#" \
                    and (grid[y] as String)[x + 1] == ".":
                spot = Vector2i(x, y)
                break
        if spot.x >= 0:
            break
    if spot.x >= 0:
        dungeon.player.position = dungeon._feet_pos(Vector2(spot))
        await get_tree().create_timer(1.6).timeout
        await snap(out_dir + "/v2_occlusion.png")

    # 3) противоположный ракурс (камера повёрнута на 180°)
    dungeon._cam_yaw_to = PI
    dungeon._cam_yaw = PI
    await get_tree().create_timer(1.2).timeout
    await snap(out_dir + "/v3_opposite.png")
    dungeon._cam_yaw_to = 0.0
    dungeon._cam_yaw = 0.0

    # 4) участок с факелом
    var torch: Node2D = null
    for child in dungeon._level_root.get_children():
        if String(child.name).begins_with("Torch_"):
            torch = child
            break
    if torch != null:
        dungeon.player.position = torch.position + Vector2(24, 10)
        await get_tree().create_timer(1.4).timeout
        await snap(out_dir + "/v4_torch.png")

    get_tree().quit(0)
