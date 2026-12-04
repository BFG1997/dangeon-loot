## Шаг 40 — ОБЪЁМНЫЕ ПЕРСОНАЖИ ДАНАЖА (3D-куклы в 2D-изометрии):
##   1) герой и все враги — CharDoll (Node2D c API AnimatedSprite2D);
##   2) слоты диорамы: счёт, занятость, освобождение при queue_free;
##   3) ёмкость: 80 кукол, 81-я — откат на AnimatedSprite2D;
##   4) поворот куклы в сторону движения/цели (без дёргания — плавный
##      доворот, без обратного «спина»);
##   5) авто-поза: движение -> walk, стоп -> idle;
##   6) смерть: кукла заваливается и ОСТАЁТСЯ лежать;
##   7) оборотень: смена стиля куклы + масштаб;
##   8) смена этажа: куклы пересоздаются, слоты не текут;
##   9) API совместимости: play/flip_h/scale/modulate не падают.
## Запуск: godot --headless --path . res://tests/step40_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func load_dungeon(floor_num: int = 1, hero := "warrior", sd := 3917) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame
    return dungeon

func _ready() -> void:
    var dungeon: Node2D = await load_dungeon()
    check("данж построен", dungeon._ground != null and dungeon.player != null)
    var stage: DollStage = dungeon._doll_stage
    check("сцена кукол создана", stage != null)
    var expected_dolls := 1     # герой
    for f in dungeon._foes:
        if not bool(f.get("dead", false)):
            expected_dolls += 1
    check("герой — CharDoll", dungeon._player_sprite is CharDoll)
    var all_dolls := true
    for f in dungeon._foes:
        if not bool(f.get("dead", false)) and not (f["sprite"] is CharDoll):
            all_dolls = false
    check("все живые враги — CharDoll", all_dolls)
    # РАБОТА НАД ОШИБКАМИ (п.2): в диораме теперь и ПРОПЫ (двери/лестницы)
    # — свой ряд слотов; куклы считаем по куклам, пропы — отдельно
    var dolls_in_slots := 0
    for s in stage._slots:
        if s["doll"] != null and s["doll"] is CharDoll:
            dolls_in_slots += 1
    check("слоты заняты по числу персонажей (герой+враги)",
        dolls_in_slots == expected_dolls)
    check("ёмкость достаточна (80 > занятых)",
        stage.capacity() >= stage.used_slots() + 1)

    # ---------- 2. освобождение слота при queue_free ----------
    # (как истёкший союзник: узел с куклой уходит из сцены)
    var holder := Node2D.new()
    holder.position = dungeon.player.position + Vector2(0, 40)
    dungeon._entities.add_child(holder)
    var probe = CharDoll.make_visual(dungeon,
            "res://assets/sprites/dungeon/spider.png", 24, 32, 1.0)
    holder.add_child(probe)
    await get_tree().process_frame
    var used_before: int = stage.used_slots()
    check("пробная кукла заняла слот", used_before >= expected_dolls + 1)
    holder.queue_free()
    await get_tree().process_frame
    await get_tree().process_frame
    check("слот освободился после queue_free узла с куклой",
        stage.used_slots() == used_before - 1)

    # ---------- 3. поворот к цели; плавность (без спины) ----------
    var foe2: Dictionary = {}
    for f in dungeon._foes:
        if not bool(f.get("dead", false)):
            foe2 = f
            break
    if not foe2.is_empty():
        var doll := foe2["sprite"] as CharDoll
        var node: Node2D = foe2["node"]
        node.position = dungeon.player.position + Vector2(60, 0)
        await get_tree().process_frame
        doll.face_to(dungeon.player.position)   # цель слева от врага
        await get_tree().create_timer(0.05).timeout
        var yaw_mid: float = doll._model.rotation.y
        await get_tree().create_timer(0.4).timeout
        var yaw_end: float = doll._model.rotation.y
        # ожидание: смотрит влево (atan2(-1, 0) = -PI/2)
        check("кукла повернулась к цели (yaw ~ -PI/2)",
            absf(absf(angle_difference(yaw_end, -PI * 0.5))) < 0.15)
        check("поворот ПЛАВНЫЙ (промежуточный ближе к нулю, чем старт)",
            absf(angle_difference(yaw_mid, 0.0)) <
                    absf(angle_difference(yaw_end, 0.0)) + 0.01
                and absf(angle_difference(yaw_mid, 0.0)) > 0.001)

    # ---------- 4. авто-поза от перемещения ----------
    if not foe2.is_empty():
        var doll2 := foe2["sprite"] as CharDoll
        var node2: Node2D = foe2["node"]
        foe2["stun_until"] = Time.get_ticks_msec() + 600000
        foe2["speed_override"] = 0.0
        var p0 := node2.position
        # шаг 41: детерминированная проверка авто-позы — прямые вызовы
        # _process с подсунутым перемещением (раньше ловили позу по кадрам —
        # гонка с телепортом страховки пола и ИИ)
        doll2._last_pos = p0
        node2.position = p0 + Vector2(10, 0)
        doll2._process(0.016)
        check("движение -> поза walk", doll2._anim == "walk")
        node2.position = p0
        doll2._process(0.016)   # возврат = тоже движение
        # шаг 45: гистерезис MOVE_HOLD — «считаемся движущимися» ещё 0.16с;
        # прогоняем его ДО нуля, потом кадр покоя
        for k in range(12):
            doll2._process(0.016)
        doll2._process(0.016)   # стоим на месте
        check("стоп -> поза idle", doll2._anim == "idle")

    # ---------- 5. смерть: заваливается и остаётся ----------
    if not foe2.is_empty():
        var doll3 := foe2["sprite"] as CharDoll
        dungeon._hit_foe(foe2, 100000)
        await get_tree().create_timer(0.7).timeout
        check("смерть: поза die", doll3._anim == "die")
        # шаг 41: у архетипов СВОЙ дизайн падения (змей «оседает» под
        # меньшим углом, ужас ссыхается) — важен сам факт позы смерти
        check("смерть: модель лежит (поза падения по архетипу)",
                doll3._model.rotation.x <= -0.7
                        or doll3._model.scale.x <= 0.9)
        await get_tree().create_timer(0.3).timeout
        check("кукла остаётся лежать (не сброс позы)",
            doll3._anim == "die")
        check("серый оттенок трупа применён (modulate)",
            (doll3.modulate as Color) != Color.WHITE)

    # ---------- 6. API совместимости ----------
    if not foe2.is_empty():
        var doll4 := foe2["sprite"] as CharDoll
        doll4.play("walk_side")
        doll4.flip_h = true
        doll4.scale = Vector2(1.25, 1.25)
        doll4.modulate = Color(1.0, 0.5, 0.5)
        doll4.stop()
        check("API AnimatedSprite2D (play/flip_h/scale/modulate/stop) не падает",
            doll4.scale.x == 1.25)
        var head_px: float = (dungeon._player_sprite as CharDoll).head_px
        check("head_px куклы осмысленна (отрицательная, у головы)",
            head_px < -5.0 and head_px > -60.0)

    # ---------- 7. оборотень (только герой-бомж; hero_id подменяем) ----------
    var hero_doll := dungeon._player_sprite as CharDoll
    var keep_hero := Game.hero_id
    Game.hero_id = "bum"
    Game.werewolf_active = true
    dungeon._update_werewolf_visual()
    await get_tree().process_frame
    check("оборотень: стиль куклы сменился на werewolf",
        String(hero_doll._sheet).ends_with("werewolf.png"))
    check("оборотень: масштаб куклы x1.5",
        absf(dungeon._player_sprite.scale.x - dungeon.WEREWOLF_SCALE) < 0.01)
    Game.werewolf_active = false
    dungeon._update_werewolf_visual()
    await get_tree().process_frame
    check("обратное превращение возвращает стиль героя-бомжа",
        String(hero_doll._sheet).ends_with("bum.png"))
    Game.hero_id = keep_hero

    # ---------- 8. ёмкость: 81-я кукла -> откат на AnimatedSprite2D ----------
    var extra: Array = []
    var used_prior: int = stage.used_slots()
    for i in range(85):
        var d := CharDoll.make_visual(dungeon,
                "res://assets/sprites/dungeon/spider.png", 24, 32, 1.0)
        if d != null:
            add_child(d)
            extra.append(d)
    check("куклы сверх ёмкости не создаются (откат на спрайт)",
        used_prior + extra.size() <= stage.capacity()
                and stage.used_slots() <= stage.capacity())
    for d in extra:
        (d as Node).queue_free()
    await get_tree().process_frame

    # ---------- 9. смена этажа: куклы пересоздаются, слоты не текут ----------
    dungeon._goto_floor(3)
    await get_tree().create_timer(0.6).timeout
    check("после смены этажа сцена кукол жива", is_instance_valid(stage))
    var expect2 := 1
    for f in dungeon._foes:
        if not bool(f.get("dead", false)):
            expect2 += 1
    var dolls2 := 0
    for s in stage._slots:
        if s["doll"] != null and s["doll"] is CharDoll:
            dolls2 += 1
    check("после смены этажа слоты заняты по числу персонажей",
        dolls2 == expect2)
    check("слоты не утекли (нет дублей)",
        dolls2 == expect2 and expect2 > 0)

    dungeon.queue_free()
    await get_tree().process_frame
    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
