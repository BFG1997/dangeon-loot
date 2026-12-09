## Шаг 41 — контрольные скриншоты и проверки в РЕНДЕРЕННОМ прогоне:
##   1) герой/враги без тёмных кругов над головами; 2) герой за стеной
##   скрыт блоком стены (Y-sort); 3) удар по курсору мыши (warp мыши);
##   4) неизменность камеры при зажатом колесике; 5) оружие в руке (меч/посох);
##   6) лестницы и широкие коридоры; 7) босс на полу зала.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3
##         res://tests/shot_step41.tscn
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

func _ready() -> void:
    # ============ 1. общий кадр боя: нет тёмных кругов над головами ====
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3917)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.8).timeout

    # враг перед героем — «лоб в лоб»
    var foe: Dictionary = {}
    for f in dungeon._foes:
        if not bool(f.get("dead", false)):
            foe = f
            break
    if not foe.is_empty():
        await settle(dungeon, (foe["node"] as Node2D).position + Vector2(0, 34))
        foe["aggro"] = true
        foe["sees_now"] = true
        dungeon._strike_cd = 0.0
        dungeon._combo_left = 0.0
        dungeon._strike()
        await get_tree().create_timer(0.16).timeout
        await snap(OUT + "step41_1_melee_no_circles.png")

    # ============ 2. герой ЗА стеной — скрыт блоком стены ================
    var wall_t := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(3, DungeonBestiary.MAP_W - 3):
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y - 1][x])) \
                    and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 1][x])):
                wall_t = Vector2i(x, y)
                break
        if wall_t.x >= 0:
            break
    if wall_t.x >= 0:
        # герой СЕВЕРНЕЙ стены: стена должна его перекрыть (не «на стене»)
        var behind: Vector2 = dungeon.iso_pos(Vector2(wall_t.x, wall_t.y - 1)) \
                + Vector2(0, 2)
        await settle(dungeon, behind, 1.0)
        await get_tree().create_timer(0.4).timeout
        await snap(OUT + "step41_2_hero_behind_wall.png")

    # ============ 3. удар ЗА КУРСОРОМ мыши (настоящий ввод) ==============
    if not foe.is_empty():
        var target_pos: Vector2 = (foe["node"] as Node2D).position
        await settle(dungeon, target_pos - Vector2(0, 20), 0.6)
        var foe2: Dictionary = foe
        foe2["aggro"] = true
        foe2["sees_now"] = true
        # курсор прямо на враге через warp мыши (экран = окно)
        var cam_xform: Transform2D = (dungeon._walk_view as Viewport) \
                .get_canvas_transform()
        var view_pt: Vector2 = cam_xform * target_pos
        var holder_rect: Rect2 = (dungeon._walk_view.get_parent() as Control) \
                .get_global_rect()
        var mouse_pt: Vector2 = holder_rect.position + view_pt
        Input.warp_mouse(mouse_pt)
        await get_tree().create_timer(0.3).timeout
        var hp_before: int = int(foe2["hp"])
        dungeon._strike_cd = 0.0
        dungeon._pending_strike = {}
        dungeon._strike()
        await get_tree().create_timer(0.35).timeout
        check("удар по настоящему курсору мыши попал", int(foe2["hp"]) < hp_before)
        await snap(OUT + "step41_3_mouse_aim_strike.png")

    # ============ 4. фиксированная камера при зажатом колесике ==========
    var ev_down := InputEventMouseButton.new()
    ev_down.button_index = MOUSE_BUTTON_MIDDLE
    ev_down.pressed = true
    ev_down.position = get_viewport().get_mouse_position()
    dungeon._input(ev_down)
    for i in range(70):
        var ev_move := InputEventMouseMotion.new()
        ev_move.button_mask = MOUSE_BUTTON_MASK_MIDDLE
        ev_move.relative = Vector2(9.0, 0.0)
        ev_move.position = get_viewport().get_mouse_position()
        dungeon._input(ev_move)
    var ev_up := InputEventMouseButton.new()
    ev_up.button_index = MOUSE_BUTTON_MIDDLE
    ev_up.pressed = false
    dungeon._input(ev_up)
    await get_tree().create_timer(1.2).timeout
    check("камера и мир остались в фиксированном ракурсе",
        dungeon._camera.rotation == 0.0 and dungeon._world.rotation == 0.0)
    await snap(OUT + "step41_4_camera_fixed.png")
    await get_tree().create_timer(1.4).timeout

    # ============ 5. оружие в руке: меч и посох =========================
    Game.add_item({"item_id": "sword", "title": "Меч", "quality": "gray"})
    Game.equip_weapon("sword")
    await get_tree().create_timer(0.3).timeout
    await snap(OUT + "step41_5_sword_in_hand.png")
    Game.add_item({"item_id": "staff_embers", "title": "Посох углей",
        "quality": "gray"})
    Game.equip_weapon("staff_embers")
    await get_tree().create_timer(0.3).timeout
    await snap(OUT + "step41_6_staff_in_hand.png")
    Game.unequip_weapon()
    await get_tree().create_timer(0.2).timeout

    # ============ 6. лестницы и широкие коридоры =========================
    if not dungeon._stairs_up.is_empty():
        await settle(dungeon, (dungeon._stairs_up["pos"] as Vector2) + Vector2(0, 44))
        await snap(OUT + "step41_7_stairs_anchored.png")
    var corridor_t := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 3):
        for x in range(3, DungeonBestiary.MAP_W - 3):
            var ok := true
            for w in range(-2, 3):
                if DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 1][x + w])) \
                        or DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 2][x + w])):
                    ok = false
                    break
            if ok and DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])):
                corridor_t = Vector2i(x, y)
                break
        if corridor_t.x >= 0:
            break
    if corridor_t.x >= 0:
        await settle(dungeon, dungeon.iso_pos(Vector2(corridor_t.x + 2,
                corridor_t.y + 3)) + Vector2(0, 2), 1.0)
        await snap(OUT + "step41_8_wide_corridor.png")

    dungeon.queue_free()
    await get_tree().process_frame

    # ============ 7. босс: стоит на полу зала, кукла на месте ===========
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 4
    Game.current_dungeon = "dungeon_1"
    seed(4404)
    var boss_scene: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(boss_scene)
    await get_tree().create_timer(1.8).timeout
    for f in boss_scene._foes:
        if not bool(f.get("boss", false)):
            f["stun_until"] = Time.get_ticks_msec() + 60000
            f["speed_override"] = 0.0
    var boss: Dictionary = {}
    for f in boss_scene._foes:
        if bool(f.get("boss", false)):
            boss = f
            break
    boss_scene.set("_boss_dialog_done", true)
    if not boss.is_empty():
        var bnode: Node2D = boss["node"]
        await settle(boss_scene, bnode.position + Vector2(0, 84), 1.2)
        await get_tree().create_timer(0.4).timeout
        await snap(OUT + "step41_9_boss_grounded.png")
    boss_scene.queue_free()
    await get_tree().process_frame

    print("SHOT41: ПРОВАЛОВ: ", failures)
    get_tree().quit()
