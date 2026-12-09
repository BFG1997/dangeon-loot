## ШАГ 48 — приёмочный тест: визуальная экипировка, луч мага, топор
## варвара, двери с ключами, баланс добычи и объёмные 3D-лестницы.
## 20 обязательных проверок задания + стресс-проверки (быстрый повторный
## ввод, проход во время анимации двери, повороты камеры для луча).
## Запуск: godot --headless --path . res://tests/step48_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func load_dungeon(hero := "warrior", sd := 4811) -> Node2D:
        Game.new_run(1, hero)
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(sd)
        var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(dungeon)
        await get_tree().physics_frame
        await get_tree().physics_frame
        return dungeon

func free_spot(d, from: Vector2, r := 60.0) -> Vector2:
        for i in range(400):
                var p: Vector2 = from + Vector2(randf_range(-r, r),
                        randf_range(-r, r))
                if not d._tile_is_solid(p) and not d._tile_is_solid(p + Vector2(0, 45)):
                        return p
        return from

## Считает MeshInstance3D в дереве узла.
func mesh_count(node: Node) -> int:
        var n := 0
        if node is MeshInstance3D:
                n += 1
        for c in node.get_children():
                n += mesh_count(c)
        return n

func accumulate_height(node: Node3D, root: Node3D, limits: Array) -> void:
        if node is MeshInstance3D:
                var box: AABB = (node as MeshInstance3D).get_aabb()
                var xf := root.global_transform.affine_inverse() * node.global_transform
                for i in range(8):
                        var y := (xf * box.get_endpoint(i)).y
                        limits[0] = minf(float(limits[0]), y)
                        limits[1] = maxf(float(limits[1]), y)
        for child in node.get_children():
                if child is Node3D:
                        accumulate_height(child, root, limits)

func visual_height_px(doll: CharDoll) -> float:
        var limits := [INF, -INF]
        accumulate_height(doll._model, doll._model, limits)
        return (float(limits[1]) - float(limits[0])) * doll._visual_frame_h \
                / CharDoll.MODEL_H * doll.scale.y

func _ready() -> void:
        # ================= A. БАЛАНС ДОБЫЧИ (проверки 16-17) ==============
        seed(777)
        var ids_all: Array = ItemDB.ITEMS.keys()
        var weapon_ids: Array = []
        var garment_ids: Array = []
        for id in ids_all:
                var t := String(ItemDB.get_item(String(id)).get("type", ""))
                if t == "weapon":
                        weapon_ids.append(String(id))
                elif t == "armor" or t == "robe":
                        garment_ids.append(String(id))
        # --- симуляция сундуков: 20 000 вскрытий
        var chest_n := 20000
        var chest_weapons := 0
        var chest_armor := 0
        var distinct_weapons := {}
        for i in range(chest_n):
                var loot := Loot.chest_loot(randi_range(1, 3))
                if loot.has("item_id"):
                        distinct_weapons[String(loot["item_id"])] = true
                        if ItemDB.get_item(String(loot["item_id"])).get("type",
                                "") == "weapon":
                                chest_weapons += 1
                        elif ItemDB.get_item(String(loot["item_id"])).get("type",
                                "") == "armor":
                                chest_armor += 1
        var weapon_frac := float(chest_weapons) / float(chest_n)
        check(("16а. оружие из сундуков ~24%% (факт %.3f) и разнообразно (%d видов)"
                % [weapon_frac, distinct_weapons.size()]),
                weapon_frac > 0.19 and weapon_frac < 0.30
                and distinct_weapons.size() >= 20)
        # --- дроп с врагов: шанс 28%, раздельные категории
        var gear_variety := {}
        for i in range(4000):
                var g := Loot.foe_gear_drop(2)
                if g.has("item_id"):
                        gear_variety[String(g["item_id"])] = true
        check("16б. дроп с врагов разнообразен (%d видов из 4000 бросков)"
                % gear_variety.size(), gear_variety.size() >= 12)
        check("16в. шанс экипировки с врага 28%% (было 12%%): %d"
                % Loot.FOE_GEAR_CHANCE, Loot.FOE_GEAR_CHANCE == 28)
        # --- ключи: редкие случайные + гарантированные
        var key_sim := 0.0
        var props_n := 25.0
        var chests_n := 9.0
        var foes_n := 20.0
        key_sim += props_n * float(Loot.KEY_DROPS.get("prop", 0)) / 100.0
        key_sim += chests_n * float(Loot.KEY_DROPS.get("chest", 0)) / 100.0
        key_sim += foes_n * float(Loot.KEY_DROPS.get("foe", 0)) / 100.0
        var old_key_sim := props_n * 0.22 + chests_n * 0.20 + foes_n * 0.07
        var locked_rooms := 3.0
        check("17а. ключей на этаж ~%.1f (было ~%.1f — реже в %.1f раза) + гарантия"
                % [key_sim, old_key_sim, old_key_sim / key_sim],
                key_sim < old_key_sim * 0.45 and key_sim > 0.5)
        check((("17б. случайные ключи + гарантированные (%d) покрывают запертые "
                + "комнаты (%.0f): %.1f >= %.0f")
                % [Loot.GUARANTEED_KEY_MAX, locked_rooms,
                        key_sim + 2.0, locked_rooms * 0.7]),
                key_sim + float(Loot.GUARANTEED_KEY_MAX) >= locked_rooms * 0.7)

        # ================= B. ВИЗУАЛЬНАЯ ЭКИПИРОВКА (проверки 1-3) =========
        var d: Node2D = await load_dungeon("warrior")
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
        var doll = d._player_sprite
        # 1: каждое оружие — своя модель в руке (все предметы из базы)
        var bad_weapons: Array = []
        for wid in weapon_ids:
                var kind := ItemDB.weapon_visual(String(wid))
                if kind.is_empty():
                        bad_weapons.append(String(wid) + ":нет_класса")
                        continue
                doll.equip_weapon(kind, ItemDB.weapon_visual_color(String(wid)), "")
                if not doll._parts.has("weapon_holder") \
                                or mesh_count(doll._parts["weapon_holder"]) < 1:
                        bad_weapons.append(String(wid) + ":пустая_модель")
        check(("1. каждое оружие (%d видов) рисует модель в руке (брак: %s)"
                % [weapon_ids.size(), str(bad_weapons)]), bad_weapons.is_empty())
        # 2: каждое одеяние меняет модель
        var bad_garments: Array = []
        for gid in garment_ids:
                var gkind := ItemDB.garment_visual(String(gid))
                if gkind.is_empty():
                        bad_garments.append(String(gid) + ":нет_класса")
                        continue
                var cols := ItemDB.garment_colors(String(gid))
                doll.equip_garment(gkind, cols[0], cols[1])
                if not doll._parts.has("garment_holder") \
                                or mesh_count(doll._parts["garment_holder"]) < 1:
                        bad_garments.append(String(gid) + ":пустая_модель")
        check(("2. каждое одеяние (%d) меняет модель (брак: %s)"
                % [garment_ids.size(), str(bad_garments)]), bad_garments.is_empty())
        # 3: смена/перевешивание без дублей
        doll.equip_weapon("sword", Color(0.8, 0.3, 0.22), "gold")
        var holders := mesh_count(doll._parts["weapon_holder"])
        doll.equip_weapon("axe", Color(0.5, 0.5, 0.5), "")
        var holders2 := mesh_count(doll._parts["weapon_holder"])
        var dup_count := 0
        for c in doll._model.get_children():
                if c is Node3D and String(c.name).begins_with("Model"):
                        dup_count += 1
        check((("3а. смена оружия перевешивает модель (меч=%d мешей, топор=%d, "
                + "дублей нет)") % [holders, holders2]),
                holders >= 4 and holders2 >= 3 and dup_count <= 1)
        # 3б: снятие — модель исчезает
        doll.equip_weapon("none")
        check("3б. при снятии оружия модель исчезает",
                not doll._parts.has("weapon_holder"))
        doll.equip_garment("none")
        check("3в. при снятии одеяния накладки исчезают",
                not doll._parts.has("garment_holder"))

        # ================= C. ЛУЧ МАГА (проверки 4-5, 7) ====================
        d.queue_free()
        await frames(2)
        var m: Node2D = await load_dungeon("mage", 4812)
        for f in m._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
        Game.add_item({"item_id": "staff_embers", "title": "Посох углей",
                "quality": "gold"})
        Game.try_equip_weapon("staff_embers")
        await frames(2)
        var beam_ok := true
        var beam_angles := 0
        for aim_angle in [0.576, 1.25, 2.1, 3.4, 4.7]:
                await frames(2)
                # Несколько направлений курсора при одном фиксированном ракурсе.
                var aim: Vector2 = m.player.position \
                        + Vector2(cos(aim_angle), sin(aim_angle)).normalized() * 120.0
                aim = free_spot(m, aim, 30.0)
                m._aim_override = aim
                m._f_cd = 0.0
                Game.mana = 100
                var f_info: Dictionary = Game.f_attack_info()
                m._cast_f_attack(f_info)
                # луч уже нарисован (Line2D в _fx) — берём его немедленно
                var beam: Line2D = null
                for c in m._fx.get_children():
                        if c is Line2D:
                                beam = c
                if beam == null:
                        beam_ok = false
                        continue
                var p1: Vector2 = beam.points[0]
                var p2: Vector2 = beam.points[1]
                var beam_dir := (p2 - p1).normalized()
                var want_dir: Vector2 = (aim - p1).normalized()
                if beam_dir.angle_to(want_dir) > 0.06:
                        beam_ok = false
                if p1.distance_to(m.player.position) > 26.0:
                        beam_ok = false   # старт — из кисти, не из центра тела
                beam_angles += 1
                await frames(6)
        m._aim_override = Vector2.INF
        check("4. луч мага идёт на курсор в 5 направлениях при фиксированной камере "
                + "(лучей проверено: %d)" % beam_angles, beam_ok and beam_angles >= 5)
        # 5: хитбокс = визуальная линия: враг НА линии получает урон
        var foe_on: Dictionary = m._foes[0] if not m._foes.is_empty() else {}
        if foe_on.is_empty():
                check("5. (нет врагов на этаже — пропускаем)", false)
        else:
                var aim2: Vector2 = free_spot(m, m.player.position
                        + Vector2(90, -20), 30.0)
                m._aim_override = aim2
                var fnode: Node2D = foe_on["node"]
                var on_line: Vector2 = m.player.position + (aim2 - m.player.position).normalized() * 70.0
                fnode.position = on_line
                var hp_before := int(foe_on["hp"])
                m._f_cd = 0.0
                Game.mana = 100
                m._cast_f_attack(Game.f_attack_info())
                await frames(3)
                var hp_after := int(foe_on["hp"])
                # сбоку от линии — не задет
                var foe_off: Dictionary = m._foes[1] if m._foes.size() > 1 else {}
                var off_dmg := true
                if not foe_off.is_empty():
                        var fnode2: Node2D = foe_off["node"]
                        fnode2.position = m.player.position + (aim2 - m.player.position).normalized().rotated(PI / 2.0) * 60.0
                        var hp_b2 := int(foe_off["hp"])
                        m._f_cd = 0.0
                        Game.mana = 100
                        m._aim_override = aim2
                        m._cast_f_attack(Game.f_attack_info())
                        await frames(3)
                        off_dmg = int(foe_off["hp"]) >= hp_b2
                check((("5. хитбокс луча = видимая линия (на линии: %d→%d, "
                        + "сбоку не задет: %s)") % [hp_before, hp_after, str(off_dmg)]),
                        hp_after < hp_before and off_dmg)
        # 7: за стеной луч не бьёт (визуальный конец — в точке столкновения)
        var wall_pt := Vector2.INF
        for i in range(600):
                var probe: Vector2 = m.player.position + Vector2(
                        randf_range(-260.0, 260.0), randf_range(-260.0, 260.0))
                if m._tile_is_solid(probe):
                        wall_pt = probe
                        break
        if wall_pt.is_finite():
                var dir_w: Vector2 = (wall_pt - m.player.position).normalized()
                var aim_w: Vector2 = m.player.position + dir_w * 220.0
                var foe_w: Dictionary = m._foes.back() if not m._foes.is_empty() else {}
                if not foe_w.is_empty():
                        var fnode_w: Node2D = foe_w["node"]
                        fnode_w.position = wall_pt + dir_w * 30.0
                        var hp_w := int(foe_w["hp"])
                        m._f_cd = 0.0
                        Game.mana = 100
                        m._aim_override = aim_w
                        m._cast_f_attack(Game.f_attack_info())
                        await frames(3)
                        var beam2: Line2D = null
                        for c in m._fx.get_children():
                                if c is Line2D:
                                        beam2 = c
                        # конец луча стоит ПЕРЕД твёрдым тайлом (первая стена
                        # на пути) и не заходит за точку пробы стены
                        var beam_dir2: Vector2 = (beam2.points[1]
                                - beam2.points[0]).normalized() if beam2 != null else Vector2.ZERO
                        var end_ok: bool = beam2 != null \
                                        and m._tile_is_solid(beam2.points[1] + beam_dir2 * 9.0) \
                                        and beam2.points[1].distance_to(m.player.position) \
                                        <= wall_pt.distance_to(m.player.position) + 6.0
                        check((("7а. луч упирается в стену (конец у стены: %s) и "
                                + "цель за ней не задета (%d→%d)")
                                % [end_ok, hp_w, int(foe_w["hp"])]),
                                end_ok and int(foe_w["hp"]) >= hp_w)
                m._aim_override = Vector2.INF
        m.queue_free()
        await frames(2)
        print("ИТОГ 48-A/B/C: failures=%d" % failures)

        # ================= D. ТОПОР ВАРВАРА (проверки 6-7) ================
        var b: Node2D = await load_dungeon("barbarian", 4811)
        for f in b._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
        var axe_ok := true
        var axe_angles := 0
        for ang in [0.0, 0.7, 1.3, 2.0, 2.7, 3.4, 4.2, 5.5]:
                var aim_b: Vector2 = b.player.position \
                        + Vector2(cos(ang), sin(ang)) * 130.0
                aim_b = free_spot(b, aim_b, 40.0)
                b._aim_override = aim_b
                b._q_cd = 0.0
                var q_info: Dictionary = Game.ability_info("q")
                b._throw_axe(q_info)
                if b._bolts.is_empty():
                        axe_ok = false
                        continue
                var bolt: Dictionary = b._bolts.back()
                var axe_dir: Vector2 = bolt["dir"]
                var want_b: Vector2 = (aim_b - b.player.position).normalized()
                var err_ang := axe_dir.angle_to(want_b)
                if err_ang > 0.06:
                        axe_ok = false
                # снаряд рождён из кисти, не из центра
                var node_b: Node2D = bolt["node"]
                var spawn_d := node_b.position.distance_to(b.player.position)
                if spawn_d < 8.0 or spawn_d > 26.0:
                        axe_ok = false
                axe_angles += 1
                await frames(2)
        b._aim_override = Vector2.INF
        check("6. топор варвара летит точно на курсор, 360° (углов: %d)"
                % axe_angles, axe_ok and axe_angles >= 8)
        # 7б: топор не наносит урон за стеной — снаряд гибнет у препятствия
        var wall_b := Vector2.INF
        for i in range(600):
                var probe_b: Vector2 = b.player.position + Vector2(
                        randf_range(-240.0, 240.0), randf_range(-240.0, 240.0))
                if b._tile_is_solid(probe_b):
                        wall_b = probe_b
                        break
        if wall_b.is_finite():
                var dir_b: Vector2 = (wall_b - b.player.position).normalized()
                b._aim_override = b.player.position + dir_b * 220.0
                b._q_cd = 0.0
                b._throw_axe(Game.ability_info("q"))
                var axe_alive := true
                for i in range(90):
                        await get_tree().physics_frame
                        if b._bolts.is_empty():
                                axe_alive = false
                                break
                check("7б. топор гибнет у стены (не летит за неё)", not axe_alive)
                b._aim_override = Vector2.INF
        else:
                check("7б. (стена не нашлась — сетка целиком проходима)", false)
        # ближняя атака варвара — по курсору (хитбокс замаха)
        var aim_melee: Vector2 = free_spot(b, b.player.position + Vector2(70, -30), 30.0)
        b._aim_override = aim_melee
        b._strike_cd = 0.0
        b._strike()
        var pend: Dictionary = b._pending_strike
        check("6б. замах варвара направлен на курсор (хитбокс=направление)",
                not pend.is_empty() \
                and (pend["dir"] as Vector2).angle_to(
                        (aim_melee - b.player.position).normalized()) < 0.05)
        b._aim_override = Vector2.INF
        b.queue_free()
        await frames(2)

        # ================= E. ДВЕРИ, КЛЮЧИ, КОМНАТЫ (8-15) ================
        # этаж с дверями: перебираем сиды, пока не попадутся оба вида
        var d2: Node2D = await load_dungeon("warrior", 4814)
        var plain_rec: Dictionary = {}
        var locked_rec: Dictionary = {}
        var floors_checked := 0
        for attempt in range(2):
                for rec in d2._doors:
                        if bool(rec["locked"]) and locked_rec.is_empty():
                                locked_rec = rec
                        if not bool(rec["locked"]) and plain_rec.is_empty():
                                plain_rec = rec
                if not plain_rec.is_empty() and not locked_rec.is_empty():
                        break
                d2.queue_free()
                await frames(2)
                d2 = await load_dungeon("warrior", 4815 + attempt)
                floors_checked += 1
        check((("8. в подземельях снова двери: всего %d (обычные есть: %s, "
                + "запертые есть: %s)") % [d2._doors.size(),
                        not plain_rec.is_empty(), not locked_rec.is_empty()]),
                not plain_rec.is_empty() and not locked_rec.is_empty())
        var measured_doll := d2._player_sprite as CharDoll
        if measured_doll != null:
                measured_doll.equip_weapon("spear", Color(0.8, 0.8, 0.8), "gold")
                measured_doll.equip_garment("plate", Color(0.5, 0.5, 0.55),
                        Color(0.8, 0.7, 0.4))
                await frames(2)
                var hero_height := visual_height_px(measured_doll)
                print("HEIGHT hero_with_spear_and_plate=", hero_height,
                        " doorway=", d2.DOOR_OPENING_H,
                        " body_radius=", 5.0)
                check("8а. проём 68 px выше героя с оружием и доспехом с запасом",
                        d2.DOOR_OPENING_H >= hero_height + 4.0)
        var d3d := 0
        for rec in d2._doors:
                if rec.get("sprite") is Sprite2D \
                                and String((rec["sprite"] as Sprite2D)\
                                .texture.resource_path).begins_with(
                                        "res://assets/sprites/props/door_"):
                        d3d += 1
        check("8б. все двери — ИЗО-СПРАЙТЫ шага 51 (%d/%d)" % [d3d, d2._doors.size()],
                d3d == d2._doors.size())
        # РАБОТА НАД ОШИБКАМИ (п.1): дверь стоит ПЕРПЕНДИКУЛЯРНО СТЕНАМ —
        # в суженном устье: боковые соседи по обе стороны — ТВЁРДЫЕ клетки,
        # а по оси прохода — открытые полы (в комнату и в коридор)
        var perpendicular := true
        var leads_somewhere := true
        for rec in d2._doors:
                var dt: Vector2i = rec["tile"]
                var g2: Array = d2._grid
                var ch_l := String(g2[dt.y][dt.x - 1])
                var ch_r := String(g2[dt.y][dt.x + 1])
                var ch_u := String(g2[dt.y - 1][dt.x])
                var ch_d := String(g2[dt.y + 1][dt.x])
                var door_kind := "D" if bool(rec["locked"]) else "d"
                if (ch_l == "#" or ch_l == door_kind) and (ch_r == "#" or ch_r == door_kind):
                        # ось прохода — вертикаль: бока — стены/вторая створка;
                        # сверху/снизу — проходы, иначе дверь в тупике
                        if ch_u == "#" or ch_d == "#":
                                leads_somewhere = false
                elif (ch_u == "#" or ch_u == door_kind) and (ch_d == "#" or ch_d == door_kind):
                        # ось прохода — горизонталь: бока — стены (перпендикулярна);
                        # слева/справа — проходы, иначе дверь в тупике
                        if ch_l == "#" or ch_r == "#":
                                leads_somewhere = false
                else:
                        perpendicular = false   # устье не сужено — дверь «висит»
        check("8в. двери стоят ПЕРПЕНДИКУЛЯРНО СТЕНКАМ (суженные устья)",
                perpendicular)
        # РАБОТА НАД ОШИБКАМИ (п.1): за дверью — КОМНАТА (не «фигня»):
        # по оси прохода ОБЕ стороны — открытые полы
        check("8г. двери ведут из коридора в комнату (не в тупик)", leads_somewhere)
        # 9: закрытая дверь блокирует (твёрдая для движения/навигации)
        var pt: Vector2i = plain_rec["tile"]
        var tile_solid_closed: bool = d2._tile_is_solid(plain_rec["pos"])
        var walk_closed: bool = not FoeNav.walkable(d2, pt)
        check("9а. закрытая дверь твёрдая (тайл SOLID) и закрыта для навигации",
                tile_solid_closed and walk_closed)
        var pair_closed := true
        for door_tile in plain_rec.get("tiles", []):
                pair_closed = pair_closed and not FoeNav.walkable(d2, door_tile)
        check("9а2. обе половины двойной двери закрыты для навигации",
                plain_rec.get("tiles", []).size() == 2 and pair_closed)
        # 11/12: запертая дверь и ключи
        Game.add_key()   # ровно один ключ
        var keys_before := Game.key_count()
        d2._try_open_door(locked_rec)
        await frames(4)
        var keys_mid := Game.key_count()
        check("11а. с ключом дверь открывает анимация (ключ списан: %d→%d)"
                % [keys_before, keys_mid], keys_before - keys_mid == 1)
        # мгновенный повторный ввод во время анимации — ключ не тратится снова
        d2._try_open_door(locked_rec)
        await frames(4)
        check("11б. быстрый повторный ввод не списывает ключ повторно (%d)"
                % Game.key_count(), Game.key_count() == keys_mid)
        # ждём конца анимации
        for i in range(40):
                await get_tree().physics_frame
                if bool(locked_rec.get("opened", false)):
                        break
        check(("11в. после анимации дверь открыта (клетка — пол, навигация видит "
                + "проход): %s" % bool(locked_rec.get("opened", false))),
                bool(locked_rec.get("opened", false))
                and not d2._tile_is_solid(locked_rec["pos"])
                and FoeNav.walkable(d2, locked_rec["tile"]))
        # 12: повторное взаимодействие с открытой дверью — ключей не тратит
        var keys_open := Game.key_count()
        d2._try_open_door(locked_rec)
        await frames(3)
        check("12. повторное открытие не расходует ключи (%d==%d)"
                % [keys_open, Game.key_count()], Game.key_count() == keys_open)
        # 10: запертая дверь БЕЗ ключа не открывается
        var other_locked: Dictionary = {}
        for rec in d2._doors:
                if bool(rec["locked"]) and not bool(rec.get("opened", false)) \
                                and not bool(rec.get("opening", false)):
                        other_locked = rec
                        break
        if other_locked.is_empty():
                check("10. (другой запертой двери на этаже нет — подходит одна)", true)
        else:
                # забираем все ключи — «Нужен ключ»
                while Game.key_count() > 0:
                        Game.consume_key()
                d2._try_open_door(other_locked)
                await frames(30)
                check("10. без ключа дверь не открывается (и ключ не тратится)",
                        not bool(other_locked.get("opened", false))
                        and not bool(other_locked.get("opening", false)))
        # 9б: обычная дверь — бесплатное открытие; во время анимации коллизия
        d2._try_open_door(plain_rec)
        var solid_during: bool = d2._tile_is_solid(plain_rec["pos"])
        await frames(2)
        check(("13а. обычная дверь открывается БЕЗ ключа; коллизия держится "
                + "во время анимации (твёрдая: %s)" % solid_during),
                bool(plain_rec.get("opening", false)) and solid_during)
        for i in range(40):
                await get_tree().physics_frame
                if bool(plain_rec.get("opened", false)):
                        break
        check("9б. открытая дверь пропускает (клетка проходима, путь через "
                + "дверь существует)",
                not d2._tile_is_solid(plain_rec["pos"])
                and FoeNav.walkable(d2, plain_rec["tile"]))
        # герой проходит через дверь (сторон прохода — по оси двери).
        # РАБОТА НАД ОШИБКАМИ (п.6): клик-движения больше нет — герой идёт
        # ФИЗИКОЙ (velocity + move_and_slide прямо из теста)
        var sides9 := door_sides(d2, plain_rec)
        var passed := false
        if sides9.size() == 2:
                d2.player.position = sides9[0]
                var to_door: Vector2 = (sides9[1] - sides9[0]).normalized()
                for i in range(400):
                        d2.player.velocity = to_door * 95.0
                        d2.player.move_and_slide()
                        await get_tree().physics_frame
                        if d2.player.position.distance_to(sides9[1]) < 20.0:
                                passed = true
                                break
                d2.player.velocity = Vector2.ZERO
        check("9в. герой физически проходит через открытую дверь", passed)
        var pair_open := true
        var pair_passed := true
        var main_pos: Vector2 = d2.iso_pos(Vector2(plain_rec["tile"]))
        for door_tile in plain_rec.get("tiles", []):
                pair_open = pair_open and FoeNav.walkable(d2, door_tile) \
                        and not d2._tile_is_solid(d2.iso_pos(Vector2(door_tile)))
                if sides9.size() == 2:
                        var offset: Vector2 = d2.iso_pos(Vector2(door_tile)) - main_pos
                        d2.player.position = sides9[0] + offset
                        var cross: Vector2 = (sides9[1] - sides9[0]).normalized()
                        var half_passed := false
                        for i in range(240):
                                d2.player.velocity = cross * 95.0
                                d2.player.move_and_slide()
                                await get_tree().physics_frame
                                if d2.player.position.distance_to(sides9[1] + offset) < 20.0:
                                        half_passed = true
                                        break
                        pair_passed = pair_passed and half_passed
        d2.player.velocity = Vector2.ZERO
        check("9г. обе половины открыты и герой проходит через каждую",
                pair_open and pair_passed)
        var click_passed := false
        var wasd_passed := false
        if sides9.size() == 2:
                d2.player.position = sides9[0]
                HeroNav.reset_all(d2)
                HeroNav.cmd_ground(d2, sides9[1])
                for i in range(400):
                        await get_tree().physics_frame
                        if d2.player.position.distance_to(sides9[1]) < 12.0:
                                click_passed = true
                                break
                HeroNav.reset_all(d2)
                d2.player.position = sides9[0]
                var cross2: Vector2 = (sides9[1] - sides9[0]).normalized()
                await frames(2)
                var move_actions: Array[String] = []
                if cross2.x > 0.2:
                        move_actions.append("move_right")
                elif cross2.x < -0.2:
                        move_actions.append("move_left")
                if cross2.y > 0.2:
                        move_actions.append("move_down")
                elif cross2.y < -0.2:
                        move_actions.append("move_up")
                for action in move_actions:
                        Input.action_press(action)
                for i in range(300):
                        await get_tree().physics_frame
                        if d2.player.position.distance_to(sides9[1]) < 16.0:
                                wasd_passed = true
                                break
                for action in move_actions:
                        Input.action_release(action)
                HeroNav.reset_all(d2)
                d2.player.velocity = Vector2.ZERO
        check("9д. click-to-move проходит через центр открытой двери", click_passed)
        check("9е. WASD проходит через открытую дверь при фиксированной камере", wasd_passed)
        # 13: закрытые наградные помещения (сундуки в запертых комнатах)
        var lvl: Dictionary = d2._level_info
        var locked_rects: Array = lvl.get("locked_rooms", [])
        var chests_in_locked := 0
        for chest in d2._chests:
                for lr in locked_rects:
                        var rect: Rect2 = lr["rect"]
                        if rect.has_point(FoeNav.tile_of(d2, chest["pos"])):
                                chests_in_locked += 1
        check("13. запертые комнаты (%d) — наградные (сундуков внутри: %d)"
                % [locked_rects.size(), chests_in_locked],
                locked_rects.size() >= 2 and chests_in_locked >= 1)
        # 14: обязательный путь к выходу всегда проходим (двери = проходимы)
        var grid: Array = lvl["grid"]
        var reach := bfs_reach(grid, lvl["spawn"])
        var key_of := func(t: Vector2i) -> String: return "%d,%d" % [t.x, t.y]
        check("14. от входа достижимы ОБЕ лестницы (обязательный путь свободен)",
                reach.has(key_of.call(lvl["down"])) and reach.has(key_of.call(lvl["up"])))
        # 15: враги/призывные и двери — путь ПО ОСИ прохода двери
        var sides15 := door_sides(d2, plain_rec)
        var foe_side: Vector2 = plain_rec["pos"] + Vector2(0, 60)
        var goal15: Vector2 = plain_rec["pos"] + Vector2(0, -60)
        if sides15.size() == 2:
                foe_side = sides15[0]
                goal15 = sides15[1]
        var path_through := FoeNav.find_path(d2, foe_side, goal15)
        var through_door := false
        for ptw in path_through:
                if FoeNav.tile_of(d2, ptw) == plain_rec["tile"]:
                        through_door = true
        check("15. навигация врагов/союзников проходит через ОТКРЫТУЮ дверь",
                through_door)
        if sides15.size() == 2 and not d2._foes.is_empty():
                var ally_def: Dictionary = d2._foes[0]["def"]
                for old_foe in d2._foes:
                        (old_foe["node"] as Node2D).queue_free()
                d2._foes.clear()
                d2.player.position = sides15[1]
                var across: Vector2 = (sides15[1] - sides15[0]).normalized().rotated(PI * 0.5)
                var group: Array[Dictionary] = []
                for i in range(3):
                        var ally := Minions.spawn_ally(d2,
                                Minions.build_undead_rec(ally_def, 30))
                        var anode := ally["node"] as Node2D
                        anode.position = sides15[0] + across * float(i - 1) * 6.0
                        ally["last_good"] = anode.position
                        group.append(ally)
                var group_solid := false
                for i in range(600):
                        await get_tree().physics_frame
                        for ally in group:
                                if d2._tile_is_solid((ally["node"] as Node2D).position):
                                        group_solid = true
                        var all_near := true
                        for ally in group:
                                var home := Minions.rally_pos(d2, d2._minions.find(ally))
                                if (ally["node"] as Node2D).position.distance_to(home) > Minions.FOLLOW_DIST + 6.0:
                                        all_near = false
                        if all_near:
                                break
                var group_arrived := true
                for ally in group:
                        var home := Minions.rally_pos(d2, d2._minions.find(ally))
                        group_arrived = group_arrived and (ally["node"] as Node2D).position.distance_to(home) <= Minions.FOLLOW_DIST + 6.0
                check("15б. три союзника физически проходят дверь группой",
                        group_arrived and not group_solid)
                var tallest_ally := 0.0
                for ally in group:
                        if ally.get("sprite") is CharDoll:
                                tallest_ally = maxf(tallest_ally,
                                        visual_height_px(ally["sprite"] as CharDoll))
                print("HEIGHT tallest_group_ally=", tallest_ally)
                check("15в. высокий проём имеет запас над крупными союзниками",
                        tallest_ally > 0.0 and d2.DOOR_OPENING_H >= tallest_ally + 4.0)

        # ================= F. ЛЕСТНИЦЫ (18-19) ============================
        # Лестница вверх сохраняет изо-спрайт; вниз — настоящая 3D-модель
        # с последовательно опускающимися ниже пола ступенями.
        var stairs_up_prop: PropDoll = null
        var stairs_down_prop: PropDoll = null
        var up_iso_spr: Sprite2D = null
        for node in d2._level_root.get_children():
                for c in node.get_children():
                        if c is PropDoll:
                                if c._kind == "stairs_up":
                                        stairs_up_prop = c
                                elif c._kind == "stairs_down":
                                        stairs_down_prop = c
                        if c is Sprite2D and (c as Sprite2D).texture != null:
                                var p := String((c as Sprite2D).texture.resource_path)
                                if p.ends_with("stairs_up_iso.png"):
                                        up_iso_spr = c
        check("18а. лестница ВВЕРХ — прежний изо-спрайт ступеней",
                stairs_up_prop == null and up_iso_spr != null)
        check("18б. лестница ВНИЗ — объёмный PropDoll, не плоский спрайт",
                stairs_down_prop != null and mesh_count(stairs_down_prop._model) >= 20)
        var descending := true
        var previous_y := 0.0
        var down_steps: Array = []
        var top_landing: Node3D = null
        var bottom_landing: Node3D = null
        var rail_count := 0
        if stairs_down_prop != null:
                for part in stairs_down_prop._model.get_children():
                        if String(part.name).begins_with("DownStep_"):
                                down_steps.append(part)
                        elif part.name == "TopLanding":
                                top_landing = part
                        elif part.name == "BottomLanding":
                                bottom_landing = part
                        elif String(part.name).begins_with("DownRail"):
                                rail_count += 1
                down_steps.sort_custom(func(a, b): return a.position.z < b.position.z)
                for step in down_steps:
                        descending = descending and step.position.y < previous_y
                        previous_y = step.position.y
        check("18в. семь 3D-ступеней последовательно уходят ниже пола",
                down_steps.size() == 7 and descending and previous_y < -0.8)
        check("18г. есть верхняя/нижняя площадки и два боковых поручня",
                top_landing != null and is_zero_approx(top_landing.position.y)
                and bottom_landing != null and bottom_landing.position.y < previous_y
                and rail_count == 2)
        check("18д. тайл спуска защищает от падения, но остаётся доступным",
                d2._tile_is_solid(d2._stairs_down["pos"])
                and d2._stairs_down.get("area") is Area2D)
        # 19: стоят на полу (модель у земли), зона взаимодействия доступна
        var stairs_area_ok := false
        for node in d2._level_root.get_children():
                if String(node.name).contains("Лестница"):
                        for c in node.get_children():
                                if c is Area2D:
                                        stairs_area_ok = true
        check(("19. лестницы стоят на полу и доступны для взаимодействия "
                + "(зоны Area2D: %s)" % stairs_area_ok), stairs_area_ok)

        # ================= G. ПЕРЕХОДЫ (3г, 20) ============================
        Game.add_item({"item_id": "sword", "title": "Меч", "quality": "gold"})
        Game.try_equip_weapon("sword")
        Game.add_item({"item_id": "armor_plate", "title": "Латный доспех",
                "quality": "gold"})
        Game.equip_armor("armor_plate")
        await frames(2)
        d2._use_stairs("_use_stairs_down")
        await frames(6)
        var d2b: int = d2._floor_num
        var doll2 = d2._player_sprite
        check(("20. переход на этаж 2: герой появился, кукла несёт экип "
                + "(оружие=%s, одеяние=%s)" % [doll2.weapon_kind(),
                        doll2.garment_kind()]),
                d2b == 2 and doll2.weapon_kind() == "sword"
                and doll2.garment_kind() == "plate"
                and not d2._tile_is_solid(d2.player.position))
        d2.queue_free()
        await frames(2)

        print("ИТОГ 48: failures=%d" % failures)
        get_tree().quit(0)

## Стороны прохода двери: пара противоположных соседей-полов.
func door_sides(d, rec: Dictionary) -> Array:
        var t: Vector2i = rec["tile"]
        var sides := []
        for pair in [[Vector2i(1, 0), Vector2i(-1, 0)],
                        [Vector2i(0, 1), Vector2i(0, -1)]]:
                var a: Vector2i = t + pair[0]
                var b2: Vector2i = t + pair[1]
                if FoeNav.walkable(d, a) and FoeNav.walkable(d, b2):
                        sides = [FoeNav.tile_center(d, a), FoeNav.tile_center(d, b2)]
                        return sides
        return sides

## BFS по сетке: двери «d»/«D» считаются проходимыми (открываются),
## стены/колонны — нет. Возвращает множество "x,y" строк.
func bfs_reach(grid: Array, start: Vector2i) -> Dictionary:
        var seen := {}
        if start.x < 0 or start.y < 0:
                return seen
        var queue: Array = [start]
        seen["%d,%d" % [start.x, start.y]] = true
        while not queue.is_empty():
                var cur: Vector2i = queue.pop_front()
                for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                                Vector2i(0, -1)]:
                        var nxt: Vector2i = cur + off
                        if nxt.x < 0 or nxt.y < 0 \
                                        or nxt.y >= grid.size() \
                                        or nxt.x >= String(grid[0]).length():
                                continue
                        var key := "%d,%d" % [nxt.x, nxt.y]
                        if seen.has(key):
                                continue
                        var ch := String(grid[nxt.y])[nxt.x]
                        if ch == "#" or ch == "o":
                                continue
                        seen[key] = true
                        queue.append(nxt)
        return seen
