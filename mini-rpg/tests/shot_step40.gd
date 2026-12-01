## Шаг 40 — контрольные скриншоты 3D-персонажей в подземельях:
##   меню (2D не тронуто), хаб (2D не тронуто), данж: герой-кукла в бою
##   с врагами, элита, колдун с болтом, босс, союзники-призыв (Некромант),
##   труп (упавшая кукла). Плюс ходьба героя к лестнице.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 \
##         res://tests/shot_step40.tscn
extends Node

const OUT := "/home/z/my-project/download/"

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func settle(dungeon, pos: Vector2, secs: float = 0.8) -> void:
    dungeon.player.position = pos
    dungeon.player.velocity = Vector2.ZERO
    if dungeon._camera != null:
        dungeon._camera.reset_smoothing()
    await get_tree().create_timer(secs).timeout

func _ready() -> void:
    # ---------- 1. главное меню: старые 2D-модели не тронуты ----------
    Game.new_run(1, "warrior")
    var menu: Node = (load("res://scenes/main/main.tscn")
        as PackedScene).instantiate()
    add_child(menu)
    await get_tree().create_timer(0.9).timeout
    await snap(OUT + "step40_1_menu_2d_untouched.png")
    menu.queue_free()
    await get_tree().process_frame

    # ---------- 2. хаб: старые 2D-пропы не тронуты ----------
    var world: Node2D = (load("res://scenes/world/world.tscn")
        as PackedScene).instantiate()
    add_child(world)
    await get_tree().create_timer(1.2).timeout
    await snap(OUT + "step40_2_hub_2d_untouched.png")
    world.queue_free()
    await get_tree().process_frame

    # ---------- 3. данж: герой-кукла среди врагов ----------
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3917)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.6).timeout

    # ближайший живой враг: герой стоит прямо перед ним (кадр «лоб в лоб»)
    var foe: Dictionary = {}
    for f in dungeon._foes:
        if not bool(f.get("dead", false)):
            foe = f
            break
    if not foe.is_empty():
        var fnode: Node2D = foe["node"]
        await settle(dungeon, fnode.position + Vector2(0, 34))
        # агрим врага и бьём — кадр боя с замахом куклы
        foe["aggro"] = true
        foe["sees_now"] = true
        dungeon._strike_cd = 0.0
        dungeon._combo_left = 0.0
        dungeon._strike()
        await get_tree().create_timer(0.14).timeout
        await snap(OUT + "step40_3_hero_foe_melee.png")

        # враги нападают: кадр толпы объёмных кукол вокруг героя
        for f in dungeon._foes:
            if not bool(f.get("dead", false)):
                f["aggro"] = true
                f["sees_now"] = true
                f["atk_cd"] = 0.0
        await get_tree().create_timer(0.5).timeout
        await snap(OUT + "step40_4_foe_crowd.png")

        # труп: убиваем одного врага — кукла заваливается
        dungeon._hit_foe(foe, 10000)
        await get_tree().create_timer(0.6).timeout
        await snap(OUT + "step40_5_dead_foe.png")

    # ---------- 5. ходьба героя к лестнице (движение куклы) ----------
    if not dungeon._stairs_up.is_empty():
        await settle(dungeon, (dungeon._stairs_up["pos"] as Vector2)
            + Vector2(0, 40))
        await snap(OUT + "step40_7_walk_stairs.png")

    dungeon.queue_free()
    await get_tree().process_frame

    # ---------- 4. колдун с болтом (этаж 3: дальнобойные есть) ----------
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 3
    Game.current_dungeon = "dungeon_1"
    seed(4405)
    var cast_scene: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(cast_scene)
    await get_tree().create_timer(1.6).timeout
    var caster: Dictionary = {}
    for f in cast_scene._foes:
        if not bool(f.get("dead", false)) \
                and bool((f["def"] as Dictionary).get("ranged", false)):
            caster = f
            break
    if not caster.is_empty():
        var cnode: Node2D = caster["node"]
        await settle(cast_scene, cnode.position + Vector2(0, -90))
        caster["aggro"] = true
        caster["sees_now"] = true
        caster["bolt_cd"] = 0.0
        await get_tree().create_timer(0.45).timeout
        await snap(OUT + "step40_6_caster.png")
    cast_scene.queue_free()
    await get_tree().process_frame

    # ---------- 6. босс: объёмная кукла демона ----------
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 4
    Game.current_dungeon = "dungeon_1"
    seed(4404)
    var boss_scene: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(boss_scene)
    await get_tree().create_timer(1.6).timeout
    # рядовых врагов этажа замораживаем — снимаем именно босса
    for f in boss_scene._foes:
        if not bool(f.get("boss", false)):
            f["stun_until"] = Time.get_ticks_msec() + 60000
            f["speed_override"] = 0.0
    Game.hero_immune = true
    var boss: Dictionary = {}
    for f in boss_scene._foes:
        if bool(f.get("boss", false)):
            boss = f
            break
    # диалог босса не стартует (мирный стоящий босс для кадра)
    boss_scene.set("_boss_dialog_done", true)
    if not boss.is_empty():
        var bnode: Node2D = boss["node"]
        print("BOSS at ", bnode.position, " hero-> ",
            bnode.position + Vector2(0, 80))
        await settle(boss_scene, bnode.position + Vector2(0, 96), 1.0)
        # камера смотрит на босса (она привязана к герою со смещением)
        if boss_scene._camera != null:
            boss_scene._camera.position = Vector2(0, -58)
        await get_tree().create_timer(0.5).timeout
        var dlg = boss_scene.get("_dialogue")
        if dlg != null:
            dlg.visible = false
        await snap(OUT + "step40_8_boss.png")
        if boss_scene._camera != null:
            boss_scene._camera.position = Vector2.ZERO
    Game.hero_immune = false
    boss_scene.queue_free()
    await get_tree().process_frame

    # ---------- 7. союзники Некроманта (армия мертвецов) ----------
    Game.new_run(1, "necromancer")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3918)
    var ally_scene: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(ally_scene)
    await get_tree().create_timer(1.6).timeout
    Minions.spawn_ally(ally_scene, Minions.build_undead_rec(
        DungeonBestiary.FOES[0], 24))
    Minions.spawn_ally(ally_scene, Minions.build_undead_rec(
        DungeonBestiary.FOES[1], 30))
    await get_tree().create_timer(0.4).timeout
    # ряд союзников перед героем — читаемый кадр
    for i in range(ally_scene._minions.size()):
        var a: Dictionary = ally_scene._minions[i]
        (a["node"] as Node2D).position = ally_scene.player.position                 + Vector2(-30.0 + 30.0 * i, 26.0)
    await get_tree().create_timer(0.5).timeout
    await snap(OUT + "step40_9_allies.png")
    ally_scene.queue_free()
    await get_tree().process_frame

    get_tree().quit()
