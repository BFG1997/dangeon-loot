## Шаг 38: съёмка HD-текстур и ПОЛУПРОЗРАЧНЫХ БЛИЖНИХ СТЕН на 1920x1080:
## герой в коридоре — южные стены между камерой и героем/врагами гаснут.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 res://tests/shot_step38.tscn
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
    seed(3801)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.0).timeout
    await snap("/home/z/my-project/download/step38_hd_spawn.png")

    # --- коридор: телепорт в клетку пола, за которой стены (ghost-вид)
    var spot := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 6):
        for x in range(2, DungeonBestiary.MAP_W - 6):
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])):
                continue
            var walls := 0
            for off: Vector2i in dungeon.GHOST_OFFSETS:
                var w := Vector2i(x, y) + off
                if w.x < DungeonBestiary.MAP_W and w.y < DungeonBestiary.MAP_H \
                        and DungeonBestiary.SOLID.contains(
                            String(dungeon._grid[w.y][w.x])):
                    walls += 1
            if walls >= 3:
                spot = Vector2i(x, y)
                break
        if spot.x >= 0:
            break
    if spot.x >= 0:
        dungeon.player.position = dungeon.iso_pos(Vector2(spot)) \
            + Vector2(0, 2)
        dungeon.player.velocity = Vector2.ZERO
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step38_hd_ghost_walls.png")

    # --- сундук + реквизит: рядом с первым сундуком
    if dungeon._chests.size() > 0:
        var cpos: Vector2 = dungeon._chests[0]["pos"]
        dungeon.player.position = cpos + Vector2(-26, -12)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step38_hd_chest.png")

    # --- окна на стене
    var win_cell := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            if String(dungeon._grid[y][x]) == "#" \
                    and dungeon._ground.get_cell_atlas_coords(
                        Vector2i(x, y)).y >= 26:
                var n := Vector2i(x, y + 1)
                if not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[n.y][n.x])):
                    win_cell = Vector2i(x, y)
                    break
        if win_cell.x >= 0:
            break
    if win_cell.x >= 0:
        dungeon.player.position = dungeon.iso_pos(Vector2(win_cell)) \
            + Vector2(0, 30)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step38_hd_windows.png")

    # --- лестница вниз
    if not dungeon._stairs_down.is_empty():
        var spos: Vector2 = dungeon._stairs_down["pos"]
        dungeon.player.position = spos + Vector2(10, -30)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step38_hd_stairs.png")

    get_tree().quit(0)
