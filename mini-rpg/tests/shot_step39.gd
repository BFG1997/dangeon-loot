## Шаг 39 — контрольные скриншоты верификации:
##   меню (старый 2D-сундук), хаб (старые 2D-пропы), данж:
##   лестница ВВЕРХ и ВНИЗ крупным планом, комната с HD-реквизитом.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 \
##         res://tests/shot_step39.tscn
extends Node

const OUT := "/home/z/my-project/download/"

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func _ready() -> void:
    # ---------- 1. главное меню: старый 2D-сундук ----------
    Game.new_run(1, "warrior")
    var menu: Node = (load("res://scenes/main/main.tscn")
        as PackedScene).instantiate()
    add_child(menu)
    await get_tree().create_timer(0.9).timeout
    await snap(OUT + "step39_1_menu_old_chest.png")
    menu.queue_free()
    await get_tree().process_frame

    # ---------- 2. хаб: старые 2D-пропы улицы/замка ----------
    var world: Node2D = (load("res://scenes/world/world.tscn")
        as PackedScene).instantiate()
    add_child(world)
    await get_tree().create_timer(1.2).timeout
    await snap(OUT + "step39_2_hub_old_props.png")
    world.queue_free()
    await get_tree().process_frame

    # ---------- 3-5. данж: лестницы и реквизит ----------
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3917)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.2).timeout

    # лестница ВВЕРХ крупно (стоит на 1-м этаже всегда)
    if not dungeon._stairs_up.is_empty():
        var upos: Vector2 = dungeon._stairs_up["pos"]
        dungeon.player.position = upos + Vector2(0, 46)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.8).timeout
        await snap(OUT + "step39_3_stairs_up.png")

    # лестница ВНИЗ крупно (игрок далеко снизу — маркер в центре кадра)
    if not dungeon._stairs_down.is_empty():
        var dpos: Vector2 = dungeon._stairs_down["pos"]
        dungeon.player.position = dpos + Vector2(6, 60)
        dungeon.player.velocity = Vector2.ZERO
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.8).timeout
        await snap(OUT + "step39_4_stairs_down.png")

    # обе лестницы в кадре, если возможно
    if not dungeon._stairs_up.is_empty() and not dungeon._stairs_down.is_empty():
        var mid: Vector2 = (dungeon._stairs_up["pos"] as Vector2).lerp(
            dungeon._stairs_down["pos"], 0.5)
        dungeon.player.position = mid
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.8).timeout
        await snap(OUT + "step39_5_stairs_both.png")

    # комната с HD-реквизитом: телепорт к первому факелу
    var prop_spot := Vector2.INF
    for ch in dungeon._level_root.get_children():
        if ch is Node2D and ch.get_child_count() > 0:
            for sub in ch.get_children():
                if sub is CPUParticles2D:
                    prop_spot = (ch as Node2D).position
                    break
        if prop_spot.is_finite():
            break
    if not prop_spot.is_finite() and dungeon._chests.size() > 0:
        prop_spot = dungeon._chests[0]["pos"]
    if prop_spot.is_finite():
        dungeon.player.position = prop_spot + Vector2(0, 40)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(0.8).timeout
        await snap(OUT + "step39_6_dungeon_props.png")

    # враг рядом (для вида и агрессии)
    if dungeon._foes.size() > 0:
        var fnode: Node2D = dungeon._foes[0]["node"]
        dungeon.player.position = fnode.position + Vector2(0, 60)
        if dungeon._camera != null:
            dungeon._camera.reset_smoothing()
        await get_tree().create_timer(1.1).timeout
        await snap(OUT + "step39_7_foe.png")

    get_tree().quit(0)
