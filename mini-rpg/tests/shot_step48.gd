## ШАГ 48 — съёмка НОВОГО в РЕАЛЬНОЙ игре (opengl3): экипировка на модели
## героя (оружие в руке + одеяния), луч мага из посоха, бросок топора
## варвара на 360°, ОБЪЁМНЫЕ 3D-двери (обычная/запертая/открытая),
## ОБЪЁМНЫЕ 3D-лестницы со ступенями.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step48.tscn
extends Node

const SHOT_DIR := "/home/z/my-project/download"

func snap(path: String) -> void:
        await RenderingServer.frame_post_draw
        var img := get_viewport().get_texture().get_image()
        img.save_png(path)
        print("SHOT ", path)

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func load_dungeon(hero := "warrior", sd := 4811) -> Node2D:
        Game.new_run(1, hero)
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(sd)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(d)
        await get_tree().physics_frame
        await get_tree().physics_frame
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
        return d

func calm_all(d) -> void:
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false

func center_camera_on(d, pos: Vector2) -> void:
        d._cam_anchor = pos
        d.player.position = pos
        await frames(3)

func _ready() -> void:
        # ============ A. ЭКИПИРОВКА ВОИНА: меч (золото) + латный доспех ====
        var d: Node2D = await load_dungeon("warrior", 4811)
        Game.add_item({"item_id": "sword", "title": "Меч", "quality": "gold"})
        Game.try_equip_weapon("sword")
        Game.add_item({"item_id": "armor_plate",
                "title": "Латный доспех", "quality": "gold"})
        Game.equip_armor("armor_plate")
        await frames(6)
        var hall: Vector2 = d.player.position
        await center_camera_on(d, hall)
        await frames(10)
        await snap(SHOT_DIR + "/step48_equip_warrior_sword_plate.png")

        # смена оружия: двуручник (двуручный хват)
        Game.add_item({"item_id": "royal_greatsword",
                "title": "Королевский двуручник", "quality": "violet"})
        Game.try_equip_weapon("royal_greatsword")
        await frames(6)
        await snap(SHOT_DIR + "/step48_equip_warrior_greatsword.png")

        # топор варвара: варвар с секирой
        d.queue_free()
        await frames(3)
        var b: Node2D = await load_dungeon("barbarian", 4812)
        Game.add_item({"item_id": "great_axe", "title": "Двуручный топор",
                "quality": "green"})
        Game.try_equip_weapon("great_axe")
        Game.add_item({"item_id": "dragon_scale",
                "title": "Драконья чешуя", "quality": "gold"})
        Game.equip_armor("dragon_scale")
        await frames(6)
        await center_camera_on(b, b.player.position)
        await frames(10)
        await snap(SHOT_DIR + "/step48_equip_barbarian_axe_dragon.png")

        # бросок топора по курсору под нестандартным углом (~33°)
        b._aim_override = b.player.position + Vector2(80, -52)
        b._q_cd = 0.0
        b._throw_axe(Game.ability_info("q"))
        await frames(4)
        await snap(SHOT_DIR + "/step48_axe_throw_33deg.png")
        b._aim_override = Vector2.INF
        b.queue_free()
        await frames(3)

        # ============ B. МАГ: посох углей + мантия звёздочёта + ЛУЧ =======
        var m: Node2D = await load_dungeon("mage", 4813)
        Game.add_item({"item_id": "staff_embers",
                "title": "Посох углей", "quality": "violet"})
        Game.try_equip_weapon("staff_embers")
        Game.add_item({"item_id": "robe_stars",
                "title": "Мантия звёздочёта", "quality": "violet"})
        Game.equip_armor("robe_stars")
        await frames(6)
        await center_camera_on(m, m.player.position)
        await frames(10)
        await snap(SHOT_DIR + "/step48_equip_mage_staff_robe.png")

        # луч из посоха под нестандартным углом (~-20°), прицел-точка
        m._aim_override = m.player.position + Vector2(100, -36)
        m._f_cd = 0.0
        Game.mana = 100
        m._cast_f_attack(Game.f_attack_info())
        await frames(2)
        await snap(SHOT_DIR + "/step48_mage_beam_cursor.png")
        m._aim_override = Vector2.INF

        # маг со скипетром кометы и другим одеянием (визуально другой)
        Game.add_item({"item_id": "scepter_comet",
                "title": "Скипетр кометы", "quality": "gold"})
        Game.try_equip_weapon("scepter_comet")
        Game.add_item({"item_id": "robe_void",
                "title": "Одеяние Пустоты", "quality": "gold"})
        Game.equip_armor("robe_void")
        await frames(6)
        await snap(SHOT_DIR + "/step48_equip_mage_scepter_void.png")
        m.queue_free()
        await frames(3)

        # ============ C. ТЁМНЫЙ КОЛДУН: череп шептунов + плащ бездны ====
        var nc: Node2D = await load_dungeon("necromancer", 4814)
        Game.add_item({"item_id": "skull_whispers",
                "title": "Череп шептунов", "quality": "gold"})
        Game.try_equip_weapon("skull_whispers")
        Game.add_item({"item_id": "abyss_cloak",
                "title": "Плащ бездны", "quality": "violet"})
        Game.equip_armor("abyss_cloak")
        await frames(6)
        await center_camera_on(nc, nc.player.position)
        await frames(10)
        await snap(SHOT_DIR + "/step48_equip_necromancer_skull_cloak.png")
        nc.queue_free()
        await frames(3)

        # ============ D. ДВЕРИ: закрытая обычная, запертая, открытие ====
        var dd: Node2D = await load_dungeon("warrior", 4815)
        var plain: Dictionary = {}
        var locked: Dictionary = {}
        for rec in dd._doors:
                if not bool(rec["locked"]) and plain.is_empty():
                        plain = rec
                elif bool(rec["locked"]) and locked.is_empty():
                        locked = rec
        # подойти к обычной двери и снять закрытую
        if not plain.is_empty():
                var dp: Vector2 = plain["pos"]
                dd.player.position = dp + Vector2(0, 44)
                dd._cam_anchor = dp + Vector2(0, 20)   # дверь в центре кадра
                await frames(14)
                await snap(SHOT_DIR + "/step48_door_closed_plain.png")
                # открыть — анимация на петлях (кадр ~57° поворота)
                dd._try_open_door(plain)
                await frames(13)
                await snap(SHOT_DIR + "/step48_door_opening_swing.png")
                await frames(30)
                await snap(SHOT_DIR + "/step48_door_opened_passable.png")
        if not locked.is_empty():
                var lp: Vector2 = locked["pos"]
                dd.player.position = lp + Vector2(0, 52)
                dd._cam_anchor = dd.player.position
                await frames(12)
                await snap(SHOT_DIR + "/step48_door_locked.png")
        # ============ E. ЛЕСТНИЦЫ 3D: вверх и вниз ======================
        var sup: Vector2 = dd._stairs_up.get("pos", dd.player.position)
        dd.player.position = sup + Vector2(0, 44)
        dd._cam_anchor = sup
        await frames(14)
        await snap(SHOT_DIR + "/step48_stairs_up_3d.png")
        var sdown: Vector2 = dd._stairs_down.get("pos", dd.player.position)
        dd.player.position = sdown + Vector2(0, 44)
        dd._cam_anchor = sdown
        await frames(14)
        await snap(SHOT_DIR + "/step48_stairs_down_3d.png")
        dd.queue_free()
        await frames(3)

        print("SHOT48 DONE")
        get_tree().quit(0)
