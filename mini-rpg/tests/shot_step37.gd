## Шаг 37: съёмка ИЗОМЕТРИЧЕСКИХ ОБЪЕКТОВ на 1920x1080: окна на стенах,
## факелы-стойки, бочки/ящики/сундуки на ромбах, дверь-накладка, лестница.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 res://tests/shot_step37.tscn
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
    var ground: TileMapLayer = dungeon._ground
    await snap("/home/z/my-project/download/step37_iso_spawn.png")

    # --- вид на стену с окнами: телепорт героя к стене с окном
    var win_cell := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            if String(dungeon._grid[y][x]) == "#" \
                    and ground.get_cell_atlas_coords(Vector2i(x, y)).y >= 26:
                var n := Vector2i(x, y + 1)
                if not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[n.y][n.x])):
                    win_cell = Vector2i(x, y)
                    break
        if win_cell.x >= 0:
            break
    if win_cell.x >= 0:
        var wpos: Vector2 = ground.map_to_local(win_cell) \
            * dungeon.ISO_TEX_SCALE   # шаг 38: слой ужат — координаты мира
        dungeon.player.position = wpos + Vector2(0, 30)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step37_iso_windows.png")

    # --- сундук + факелы: рядом с первым сундуком
    if dungeon._chests.size() > 0:
        var cpos: Vector2 = dungeon._chests[0]["pos"]
        dungeon.player.position = cpos + Vector2(-26, -12)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step37_iso_chest.png")

    # --- запертая дверь (если есть на этаже): рядом с ней
    if dungeon._doors.size() > 0:
        var dpos: Vector2 = dungeon._doors[0]["pos"]
        dungeon.player.position = dpos + Vector2(-20, 24)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step37_iso_door.png")

    # --- лестница вниз
    if not dungeon._stairs_down.is_empty():
        var spos: Vector2 = dungeon._stairs_down["pos"]
        dungeon.player.position = spos + Vector2(10, -30)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.9).timeout
        await snap("/home/z/my-project/download/step37_iso_stairs.png")

    get_tree().quit(0)
