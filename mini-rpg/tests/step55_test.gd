## ШАГ 55 — приёмочный тест правдоподобной физики ходьбы.
## Герой больше не «летает»: скорость нарастает (разгон), гаснет
## (короткий юз), разворот — юзом; походка куклы согласована с факти-
## ческой скоростью; на постановке стопы — пыль и звук; упор в стену
## на скорости — пыль у контакта (и НЕ проход сквозь стену).
## Запуск: godot --headless --path . res://tests/step55_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func load_dungeon(hero := "warrior", sd := 4321) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in dungeon._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    return dungeon

## Точка чистого пола с запасом вокруг (для коротких пробежек теста).
func free_spot(d, from: Vector2, clearance := 30.0) -> Vector2:
    if not d._tile_is_solid(from) and FoeNav.clear_at(d, from, clearance):
        return from
    for r in range(6, 200, 4):
        for i in range(24):
            var p := from + Vector2(r, 0).rotated(TAU * i / 24.0)
            if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, clearance):
                return p
    return from

func _ready() -> void:
    print("=== STEP55 TEST: правдоподобная физика ходьбы ===")
    var d: Node2D = await load_dungeon()
    d.player.position = free_spot(d, d.player.position)
    d.player.velocity = Vector2.ZERO
    await frames(4)

    # ============ 1. разгон: скорость нарастает, не мгновенная ==========
    Input.action_press("move_up")
    await frames(2)
    var v2: float = d.player.velocity.length()
    await frames(2)
    var v4: float = d.player.velocity.length()
    check("1а. старт не мгновенный: v(2к)=%.1f < v(4к)=%.1f < 95" % [v2, v4],
            v2 < v4 and v4 < 95.0)
    await frames(10)
    check("1б. полная скорость достигнута: v=%.1f ≥ 90" % d.player.velocity.length(),
            d.player.velocity.length() >= 90.0)

    # ============ 2. торможение: скорость гаснет, скольжение ≤ 6 px ====
    var pos_stop: Vector2 = d.player.position
    var v_release: float = d.player.velocity.length()
    Input.action_release("move_up")
    await frames(2)
    var v_decay: float = d.player.velocity.length()
    check("2а. инерция: скорость падает постепенно (%.1f -> %.1f, не в ноль)"
            % [v_release, v_decay], v_decay > 0.0 and v_decay < v_release)
    await frames(25)
    check("2б. остановился: v=%.2f ≈ 0" % d.player.velocity.length(),
            d.player.velocity.length() < 1.0)
    check("2в. юз короткий: путь %.2f px ≤ 6" % d.player.position.distance_to(pos_stop),
            d.player.position.distance_to(pos_stop) < 6.0)

    # ============ 3. разворот на 180° — юз (скорость проседает) =========
    Input.action_press("move_up")
    await frames(12)
    Input.action_release("move_up")
    Input.action_press("move_down")
    var min_v: float = d.player.velocity.length()
    for i in range(14):
        await frames(1)
        min_v = minf(min_v, d.player.velocity.length())
    Input.action_release("move_down")
    await frames(16)
    check("3. разворот юзом: скорость просела до %.1f (<45)" % min_v,
            min_v < 45.0)

    # ============ 4. походка куклы: темп = фактическая скорость =======
    if d._player_sprite is CharDoll:
        var doll := d._player_sprite as CharDoll
        Input.action_press("move_up")
        await frames(10)
        var hint_walk: float = doll._speed_hint
        Input.action_press("run")
        await frames(10)
        var hint_run: float = doll._speed_hint
        Input.action_release("run")
        Input.action_release("move_up")
        await frames(16)
        check("4а. темп куклы растёт с бегом (%.2f -> %.2f > 1.2)"
                % [hint_walk, hint_run], hint_run > 1.2 and hint_run > hint_walk)
        # постановки стопы → пыль: за ~0.25 с бега (≈2 шага) в _fx
        # добавляются пуфы (2 на шаг, живут 0.35 с — окно без истечения)
        var fx0: int = d._fx.get_child_count()
        var puffs := 0
        Input.action_press("move_up")
        Input.action_press("run")
        for i in range(15):
            await frames(1)
            var now_fx: int = d._fx.get_child_count()
            if now_fx > fx0 + puffs:
                puffs = now_fx - fx0
        Input.action_release("run")
        Input.action_release("move_up")
        await frames(10)
        check("4б. постановки стопы: пыль из-под ног (пуфов: %d ≥ 2 за 0.25 с)"
                % puffs, puffs >= 2)
    else:
        print("    (герой — легаси-спрайт: боб по фазе пути, см. 6)")

    # ============ 5. упор в стену: стена держит, у контакта пыль ========
    # ищем по спирали пол с СОСЕДНЕЙ стеной (в комнате старта стены может
    # не быть рядом) и переносим героя туда
    var hero_tile: Vector2i = FoeNav.tile_of(d, d.player.position)
    var wall_dir := Vector2.ZERO
    var wall_tile := hero_tile
    for r in range(1, 80):
        var found := false
        for i in range(maxi(1, r * 8)):
            var ang := TAU * i / float(maxi(1, r * 8))
            var cand: Vector2i = hero_tile + Vector2i(
                    int(round(cos(ang) * r)), int(round(sin(ang) * r)))
            if not FoeNav.walkable(d, cand):
                continue
            for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
                if d._tile_is_solid(d._feet_pos(Vector2(cand + off))):
                    wall_tile = cand
                    wall_dir = Vector2(off)
                    found = true
                    break
            if found:
                break
        if found:
            break
    if wall_dir != Vector2.ZERO:
        d.player.position = d._feet_pos(Vector2(wall_tile))
        d.player.velocity = Vector2.ZERO
        d._wall_bump_gate = 0.0
        await frames(2)
        var fx_before: int = d._fx.get_child_count()
        # разгон В стену: с шагом физики (120 px/с ~ 2 px/тик) до касания
        d.player.velocity = wall_dir * 120.0
        var pos0_wall: Vector2 = d.player.position
        for i in range(24):
            d.player.move_and_slide()
            if d.player.get_slide_collision_count() > 0:
                break
        d._wall_bump(1.0 / 60.0, wall_dir * 120.0)
        var fx_after: int = d._fx.get_child_count()
        var shift: float = d.player.position.distance_to(pos0_wall)
        check("5а. стена держит: сдвиг %.1f px < 20 (сквозь не прошли)" % shift,
                shift < 20.0)
        check("5б. пыль упора: _fx %d -> %d (пуф у контакта)"
                % [fx_before, fx_after], fx_after > fx_before)
        d.player.velocity = Vector2.ZERO
    else:
        print("    (рядом нет стены — проверка упора пропущена)")

    # ============ 6. звук шага зарегистрирован и файл на месте =========
    check("6а. Sfx: 'step' в библиотеке", Sfx.SOUNDS.has("step"))
    check("6б. файл sfx_step.wav существует",
            FileAccess.file_exists("res://assets/audio/sfx/"
                    + String(Sfx.SOUNDS["step"])))

    # ============ 7. враги: походка от фактической скорости ============
    var gait_ok := false
    var gait_kind := ""
    for f in d._foes:
        if bool(f.get("boss", false)):
            continue
        var spr = f["sprite"]
        var fnode: Node2D = f["node"]
        if spr is CharDoll:
            FoeAi.tick_foe_bob(d, f, spr, 1.0 / 60.0)   # базовый тик (idle)
            fnode.position += Vector2(40.0, 0.0)
            FoeAi.tick_foe_bob(d, f, spr, 1.0 / 60.0)
            gait_ok = (spr as CharDoll)._speed_hint > 1.0
            gait_kind = "кукла: темп %.2f" % (spr as CharDoll)._speed_hint
            fnode.position -= Vector2(40.0, 0.0)
        elif spr is AnimatedSprite2D:
            FoeAi.tick_foe_bob(d, f, spr, 1.0 / 60.0)   # фиксируем базу
            var base_y: float = f["bob_base_y"]
            fnode.position += Vector2(40.0, 0.0)
            FoeAi.tick_foe_bob(d, f, spr, 1.0 / 60.0)
            gait_ok = (spr as AnimatedSprite2D).position.y < base_y - 0.3
            gait_kind = "легаси: боб %.2f px" % (base_y
                    - (spr as AnimatedSprite2D).position.y)
            fnode.position -= Vector2(40.0, 0.0)
        if gait_ok:
            break
    check("7. враг: походка от реальной скорости (%s)" % gait_kind,
            gait_ok or d._foes.is_empty())

    d.queue_free()
    print("STEP55 TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(0)
