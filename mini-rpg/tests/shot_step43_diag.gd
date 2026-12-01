## Шаг 43 (диагностика «до») — контрольные скриншоты ВИЗУАЛЬНОГО состояния:
##   1) герой у стены при углах камеры 0/90/180/270/45° — перекрытие стенами;
##   2) крупный план пола/стены (зум камеры) — шум текстур;
##   3) комната с факелом — пересветы и оттенок;
##   4) полный кадр с HUD — посторонние элементы.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3
##         res://tests/shot_step43_diag.tscn
extends Node

const OUT := "/home/z/my-project/download/"

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func settle(dungeon, pos: Vector2, secs: float = 0.8) -> void:
    dungeon.player.position = pos
    dungeon.player.velocity = Vector2.ZERO
    dungeon._cam_anchor = pos
    if dungeon._camera != null:
        dungeon._camera.reset_smoothing()
    await get_tree().create_timer(secs).timeout

func load_dungeon(floor_num: int = 1, hero := "warrior", sd := 771) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.2).timeout
    return dungeon

func set_cam(dungeon, angle: float) -> void:
    dungeon._cam_yaw = angle
    dungeon._cam_yaw_to = angle
    dungeon._world.rotation = angle
    dungeon._world.position = dungeon._cam_anchor \
        - dungeon._cam_anchor.rotated(angle)

## Горизонтальная стена с полом и с севера и с юга — герой к северу:
## стена «в рост» стоит перед героем со стороны камеры по умолчанию.
func find_wall(dungeon) -> Vector2i:
    for y in range(3, DungeonBestiary.MAP_H - 3):
        for x in range(4, DungeonBestiary.MAP_W - 4):
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y - 1][x])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 1][x])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y - 1][x - 1])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y - 1][x + 1])):
                return Vector2i(x, y)
    return Vector2i(-1, -1)

func _ready() -> void:
    var dungeon: Node2D = await load_dungeon(1, "warrior", 771)

    # ===== 1. герой у СТЕНЫ, разные углы камеры =========================
    var wall_t := find_wall(dungeon)
    print("wall tile: ", wall_t)
    if wall_t.x >= 0:
        var behind: Vector2 = dungeon.iso_pos(
            Vector2(wall_t.x, wall_t.y - 1)) + Vector2(0, 2)
        await settle(dungeon, behind, 1.0)
        var angles := [0.0, PI * 0.5, PI, PI * 1.5, PI * 0.25]
        for i in range(angles.size()):
            set_cam(dungeon, angles[i])
            await get_tree().create_timer(0.5).timeout
            await snap(OUT + "step43_after_cam_%d.png" % (i + 1))
        set_cam(dungeon, 0.0)

    # ===== 2. крупный план пола и стены (зум) ============================
    if dungeon._camera != null:
        var old_zoom: float = dungeon._camera.zoom.x
        dungeon._camera.zoom = Vector2(old_zoom * 2.2, old_zoom * 2.2)
        await get_tree().create_timer(0.5).timeout
        await snap(OUT + "step43_after_floor_zoom.png")
        dungeon._camera.zoom = Vector2(old_zoom, old_zoom)
        await get_tree().create_timer(0.3).timeout

    # ===== 3. у факела =====================================================
    var torch: Node2D = null
    for ch in dungeon._level_root.get_children():
        if ch.name.begins_with("Torch"):
            torch = ch
            break
    if torch != null:
        await settle(dungeon, torch.position + Vector2(0, 30), 0.9)
        await snap(OUT + "step43_after_torch.png")

    # ===== 4. общий кадр ====================================================
    await settle(dungeon, dungeon.player.position, 0.5)
    await snap(OUT + "step43_after_full.png")

    print("DIAG FAILURES: ", failures)
    get_tree().quit(0)
