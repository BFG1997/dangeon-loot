## Шаг 42 — контрольные скриншоты в РЕНДЕРЕННОМ прогоне:
##   1) общий кадр боя (новые высокие стены, просторный зал);
##   2) отбрасывание: враг летит от удара (серия кадров);
##   3) стена у doors: запертая дверь на высоком фасаде;
##   4) обзор при повороте камеры (3 угла орбиты);
##   5) лестницы/коридоры на увеличенной карте;
##   6) зал босса (этаж 4).
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3
##         res://tests/shot_step42.tscn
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

func load_dungeon(floor_num: int = 1, hero := "warrior", sd := 4123) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.2).timeout
    return dungeon

## Свободная комната-площадка 9x9 как можно ближе к центру карты.
func open_hall_spot(dungeon) -> Vector2:
    var center := Vector2(DungeonBestiary.MAP_W, DungeonBestiary.MAP_H) * 0.5
    var best: Vector2 = dungeon.player.position
    var best_score := 1e12
    for attempt in range(4000):
        var t := Vector2i(randi_range(8, DungeonBestiary.MAP_W - 9),
            randi_range(8, DungeonBestiary.MAP_H - 9))
        if dungeon._tile_is_solid(dungeon.iso_pos(Vector2(t))):
            continue
        var open9 := true
        for dy in range(-4, 5):
            for dx in range(-4, 5):
                if dungeon._tile_is_solid(dungeon.iso_pos(
                        Vector2(t + Vector2i(dx, dy)))):
                    open9 = false
        if not open9:
            continue
        var score := float(Vector2(t).distance_to(center))
        if score < best_score:
            best_score = score
            best = dungeon.iso_pos(Vector2(t)) + Vector2(0, 2)
    return best

func _ready() -> void:
    # ============ 1. общий кадр: высокие стены, простор, оружие =========
    var dungeon: Node2D = await load_dungeon(1, "warrior", 4123)
    var center := Vector2(DungeonBestiary.MAP_W, DungeonBestiary.MAP_H) * 0.5
    var foe: Dictionary = {}
    var best_d := 1e12
    for f in dungeon._foes:
        if bool(f.get("dead", false)) or bool(f.get("boss", false)):
            continue
        var ft: Vector2i = dungeon._tile_at((f["node"] as Node2D).position)
        var dd := float(Vector2(ft).distance_to(center))
        if dd < best_d:
            best_d = dd
            foe = f
    var hall := open_hall_spot(dungeon)
    if not foe.is_empty():
        # герой и враг в просторном зале — вид на интерьер, не на край карты
        (foe["node"] as Node2D).position = hall + Vector2(0, -26)
        foe["home"] = hall + Vector2(0, -26)
        foe["aggro"] = true
        foe["sees_now"] = true
        foe["stun_until"] = Time.get_ticks_msec() + 4000
        await settle(dungeon, hall + Vector2(0, 30))
        dungeon._strike_cd = 0.0
        dungeon._combo_left = 0.0
        dungeon._aim_override = (foe["node"] as Node2D).position
        dungeon._strike()
        await get_tree().create_timer(0.14).timeout
        await snap(OUT + "step42_1_tall_walls_strike.png")
        # ============ 2. отбрасывание: до/во время/после ================
        var fnode: Node2D = foe["node"]
        foe["hp"] += 400
        foe["max_hp"] += 400
        foe["stun_until"] = Time.get_ticks_msec() + 5000
        fnode.position = hall + Vector2(0, -18)   # в радиусе удара (<=34 px)
        dungeon.player.position = hall + Vector2(0, 14)
        dungeon._cam_anchor = dungeon.player.position
        await get_tree().physics_frame
        var p0: Vector2 = fnode.position
        dungeon._aim_override = fnode.position
        dungeon._strike_cd = 0.0
        dungeon._pending_strike = {}
        # тяжёлый (комбо-третий) удар: серия + разброс включаются на время
        # кадра (в обычной игре боевой разброс включён всегда)
        Game.combat_variance = true
        dungeon._combo_idx = 2   # следующий удар — усиленный (тяжёлый)
        dungeon._combo_left = Combat.COMBO_WINDOW
        dungeon._strike()
        await get_tree().create_timer(0.05).timeout
        await snap(OUT + "step42_2_knockback_start.png")
        await get_tree().create_timer(0.18).timeout
        await snap(OUT + "step42_3_knockback_mid.png")
        await get_tree().create_timer(0.5).timeout
        var p1: Vector2 = fnode.position
        Game.combat_variance = false
        print("KNOCKBACK delta: ", p0.distance_to(p1))
        check("враг отлетел от удара (>24px)", p0.distance_to(p1) > 24.0)
        check("враг после отбрасывания на полу (не в стене)",
            not dungeon._tile_is_solid(p1))
        dungeon._aim_override = Vector2.INF

    # ============ 3. камера: три угла орбиты — обзор ====================
    var angles := [0.0, 2.1, 4.2]
    for i in range(angles.size()):
        dungeon._cam_yaw = angles[i]
        dungeon._cam_yaw_to = angles[i]
        dungeon._world.rotation = angles[i]
        dungeon._world.position = dungeon._cam_anchor \
            - dungeon._cam_anchor.rotated(angles[i])
        dungeon._cam_anchor = dungeon.player.position
        await get_tree().create_timer(0.5).timeout
        await snap(OUT + "step42_4_orbit_%d.png" % (i + 1))
    dungeon._cam_yaw = 0.0
    dungeon._cam_yaw_to = 0.0
    dungeon._world.rotation = 0.0
    dungeon._world.position = Vector2.ZERO

    dungeon.queue_free()
    await get_tree().process_frame

    # ============ 5. зал босса (этаж 4, простор + высокие стены) ========
    var boss_floor: Node2D = await load_dungeon(4, "warrior", 911)
    var boss: Dictionary = {}
    for f in boss_floor._foes:
        if bool(f.get("boss", false)):
            boss = f
            break
    if not boss.is_empty():
        var bnode: Node2D = boss["node"]
        await settle(boss_floor, bnode.position + Vector2(0, 120), 1.0)
        await snap(OUT + "step42_5_boss_hall.png")
        check("босс на полу зала",
            not boss_floor._tile_is_solid(bnode.position))
    boss_floor.queue_free()
    await get_tree().process_frame

    # ============ 6. запертая дверь на высоком фасаде ===================
    var d_floor: Node2D = await load_dungeon(1, "warrior", 315)
    if d_floor._doors.size() > 0:
        var door: Dictionary = d_floor._doors[0]
        var dpos: Vector2 = (door["node"] as Node2D).position
        var spot := FoeNav.free_spot_near(d_floor, dpos + Vector2(0, 26))
        if spot.is_finite():
            await settle(d_floor, spot, 0.7)
        await snap(OUT + "step42_6_door_tall_wall.png")
        # шаг 42: дверь на высоком фасаде — оффсет по ISO_WALL_H (клетка
        # двери — стена «D», твёрдая по замыслу; проверяем посадку спрайта)
        check("дверь посажена на высокий фасад (оффсет ISO_WALL_H-8)",
            (door["sprite"] as Sprite2D).position.y
            == float(d_floor.ISO_WALL_H) - 8.0)
    print("SHOT42 FAILURES: ", failures)
    get_tree().quit(1 if failures > 0 else 0)
