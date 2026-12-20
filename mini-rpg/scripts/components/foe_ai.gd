## FoeAi — компонент спавна и ИИ врагов (шаг 28, декомпозиция).
## Раньше логика врагов лежала копиями в dungeon.gd (~450 строк) и
## world.gd (демон, ~40 строк). Поведение не менялось: тела перенесены
## дословно, различия сцен — через параметры:
##  - d/w — сцена-хост: из неё берутся player, массивы _foes/_npcs,
##    константы баланса (CHAR_H, ELITE_*, TENTACLE_*, DEMON_*) и методы
##    _tile_is_solid/_add_shadow/_make_frames/_feet_pos/_shake_camera;
##  - тактика боссов — отдельный компонент BossAi (boss_ai.gd);
##  - визуальные эффекты — StrikeFx, HUD-подсказки — HudBuilder.
class_name FoeAi
extends RefCounted

## Шаг 31: безумие Некроманта — дальность, с которой безумый моб видит
## собратьев, и цвет безумия (спрайт краснеет на все 10 секунд).
const MADNESS_SIGHT := 180.0
const MAD_TINT := Color(1.0, 0.5, 0.45)

## Противник этажа: спрайт 24x32 (тот же формат листов, что у героев),
## маленькое тело (блокирует героя). Враги не говорят — зоны клика нет.
## elite (шаг 15): «элитный чемпион» — крупнее (1.25x), вдвое жилистей,
## больнее и втрое богаче; имя — с приставкой «Элитный ».
static func spawn_foe(d, def: Dictionary, tile: Vector2i,
                elite: bool = false) -> Dictionary:
        var pos: Vector2 = d._feet_pos(Vector2(tile))
        # ШАГ 42: враг появляется ТОЛЬКО на валидной точке пола — тело целиком
        # на проходимой клетке (спираль вокруг клетки, без «парения»).
        var safe := FoeNav.free_spot_near(d, pos)
        if safe.is_finite():
                pos = safe
        var node := Node2D.new()
        node.name = "Foe_%s" % String(def["id"])
        node.position = pos
        d._add_shadow(node, 1.1 if elite else 0.9)
        # шаг 40: объёмная кукла врага (элита — массивнее); при переполнении
        # диорамы — прежний плоский спрайт
        var spr = CharDoll.make_visual(d, String(def["sheet"]),
                d.CHAR_W, d.CHAR_H,
                d.ELITE_SIZE_MULT if elite else d.FOE_SIZE_MULT,
                {"elite": elite})
        if spr == null:
                var legacy := AnimatedSprite2D.new()
                legacy.sprite_frames = d._make_frames(load(String(def["sheet"])))
                # ШАГ 58 (work4-конвенция): низ кадра — на Node2D-origin
                # (ступни на нуле ноды; раньше +3 «втапливал» кадр в пол)
                legacy.position = Vector2(0, -d.CHAR_H / 2.0)
                # шаг 19: враги чуть крупнее, элита — заметно крупнее
                legacy.scale = Vector2(d.ELITE_SIZE_MULT, d.ELITE_SIZE_MULT) if elite \
                        else Vector2(d.FOE_SIZE_MULT, d.FOE_SIZE_MULT)
                legacy.play("idle_down")
                spr = legacy
        node.add_child(spr)
        var body := StaticBody2D.new()
        body.collision_layer = 1
        body.collision_mask = 0
        var body_shape := CollisionShape2D.new()
        var circle := CircleShape2D.new()
        circle.radius = 6.0 if elite else 5.0
        body_shape.shape = circle
        body_shape.position = Vector2(0, -2)
        body.add_child(body_shape)
        node.add_child(body)
        var hp := maxi(1, int(def["hp"]))
        var dmg := maxi(1, int(def["damage"]))
        if elite:
                hp = maxi(2, int(round(float(hp) * 1.9)))
                dmg = maxi(1, int(round(float(dmg) * 1.5)))
        var hp_bar := hp_bar_for(d, hp, 1.25 if elite else 1.0)
        node.add_child(hp_bar)
        d._entities.add_child(node)
        var title := String(def.get("name", "Враг"))
        if elite:
                title = String(d.ELITE_PREFIX) + title
        var foe := {"id": String(def["id"]), "def": def, "node": node,
                "sprite": spr, "hp": hp, "max_hp": hp, "hp_bar": hp_bar,
                "body": body, "aggro": false, "atk_cd": 0.0,
                "bolt_cd": 0.0, "boss": false, "dead": false,
                "elite": elite, "dmg": dmg, "title": title,
                "gold_mult": 3 if elite else 1, "flash_tween": null,
                # шаг 39: зрение и навигация — см. update_foes/move_towards
                "home": pos, "face_dir": Vector2(0, 1),
                "sight_t": randf_range(0.0, 0.12), "sight_stagger": 0.0,
                "sees_now": false, "seen_pos": pos, "lost_at": 0,
                "path": [], "path_t": 0.0, "path_goal": Vector2.INF,
                "no_path_t": 0.0, "nudge_t": 0.0, "nudge_dir": Vector2(0, 1),
                "recover_t": 0.0,
                "check_t": 0.5, "check_pos": pos, "stuck_streak": 0,
                # шаг 42: последняя подтверждённая позиция пола (fail-safe)
                "last_good": pos}
        d._foes.append(foe)
        return foe

## Босс последнего этажа: Таинственный демон — тот же лист 72x96, что у
## демона с юга карты (втрое крупнее врагов). Дерётся только после диалога.
static func spawn_boss(d, tile: Vector2i) -> void:
        var def: Dictionary = DungeonBestiary.boss_for(d._dungeon_id)
        var s := maxi(1, int(def.get("scale", 3)))
        var node := Node2D.new()
        node.name = "Boss"
        # шаг 42: босс тоже появляется только на валидной точке пола
        var pos: Vector2 = d._feet_pos(Vector2(tile))
        var safe := FoeNav.free_spot_near(d, pos, 8.0)
        if safe.is_finite():
                pos = safe
        node.position = pos
        # шаг 41: тень-эллипс под боссом не раздувается в «тёмное озеро»:
        # масштаб ограничен (было 0.9*s — до 2.7x при s=3)
        d._add_shadow(node, 0.9 * minf(float(s), 1.6))
        # шаг 40: объёмная кукла босса (лист 72x96 — та же «фигура», крупнее)
        var spr = CharDoll.make_visual(d, String(def["sheet"]),
                d.CHAR_W * s, d.CHAR_H * s, d.BOSS_SIZE_MULT)
        if spr is CharDoll:
                (spr as CharDoll).set_speed_hint(0.6)
        if spr == null:
                var legacy := AnimatedSprite2D.new()
                legacy.sprite_frames = d._make_frames(load(String(def["sheet"])),
                        d.CHAR_W * s, d.CHAR_H * s)
                # ШАГ 58 (work4): ступни — на origin ноды (без +3)
                legacy.position = Vector2(0, -(d.CHAR_H * s) / 2.0)
                legacy.scale = Vector2(d.BOSS_SIZE_MULT, d.BOSS_SIZE_MULT)   # шаг 19
                legacy.play("idle_down")
                spr = legacy
        node.add_child(spr)
        var body := StaticBody2D.new()
        body.collision_layer = 1
        body.collision_mask = 0
        var body_shape := CollisionShape2D.new()
        var circle := CircleShape2D.new()
        circle.radius = 5.0 * s
        body_shape.shape = circle
        body_shape.position = Vector2(0, -2)
        body.add_child(body_shape)
        node.add_child(body)
        var hp := maxi(1, int(def["hp"]))
        var hp_bar := hp_bar_for(d, hp, float(s))
        node.add_child(hp_bar)
        d._entities.add_child(node)
        var boss := {"id": String(def["id"]), "def": def, "node": node,
                "sprite": spr, "hp": hp, "max_hp": hp, "hp_bar": hp_bar,
                "body": body, "aggro": false, "atk_cd": 0.0, "bolt_cd": 0.0,
                "boss": true, "dead": false, "flash_tween": null,
                "last_good": node.position}
        if String(def["id"]) == "boss_cthulhu":
                BossAi.decorate_cthulhu(d, boss)   # шаг 21: глаза-угли, аура, дыхание
        elif String(def["id"]) == "boss_shub":
                BossAi.decorate_shub(d, boss)      # шаг 24: три глаза, аура спор, дыхание
        d._foes.append(boss)

## Полоска хп врага над головой (скрыта до первого удара).
static func hp_bar_for(d, hp: int, s: float) -> ProgressBar:
        var hp_bar := ProgressBar.new()
        hp_bar.min_value = 0
        hp_bar.max_value = hp
        hp_bar.value = hp
        hp_bar.show_percentage = false
        hp_bar.custom_minimum_size = Vector2(24.0 * s, 4)
        hp_bar.size = Vector2(24.0 * s, 4)
        hp_bar.position = Vector2(-12.0 * s, -float(d.CHAR_H) * s - 4)
        hp_bar.visible = false
        hp_bar.add_theme_stylebox_override("background",
                HudBuilder.bar_style(Color(0.09, 0.08, 0.1), Color(0.4, 0.18, 0.18)))
        hp_bar.add_theme_stylebox_override("fill",
                HudBuilder.bar_style(Color(0.72, 0.26, 0.26), Color(0.72, 0.26, 0.26)))
        return hp_bar

## Живой враг в точке (прямоугольник тела с учётом масштаба босса).
static func foe_at_point(d, pos: Vector2) -> Dictionary:
        for foe in d._foes:
                if bool(foe.get("dead", false)):
                        continue
                var node: Node2D = foe["node"]
                var s := maxi(1, int((foe["def"] as Dictionary).get("scale", 1)))
                if pos.x < node.position.x - 10.0 * s or pos.x > node.position.x + 10.0 * s:
                        continue
                if pos.y < node.position.y - float(d.CHAR_H * s) - 6.0 \
                                or pos.y > node.position.y + 4.0:
                        continue
                return foe
        return {}

## Ближайший живой враг перед героем в конусе удара (шаг 18).
## range_px: своя дальность поиска (шаг 29 — пинок варвара бьёт дальше
## меча); по умолчанию — дальность удара сцены (STRIKE_RANGE).
static func living_foe_in_front(d, dir: Vector2, range_px: float = -1.0) -> Dictionary:
        var reach: float = range_px if range_px > 0.0 else d.STRIKE_RANGE
        var best: Dictionary = {}
        var best_d: float = reach
        for foe in d._foes:
                if bool(foe.get("dead", false)):
                        continue
                var node: Node2D = foe["node"]
                var to: Vector2 = node.position - d.player.position
                var dist := to.length()
                if dist > best_d:
                        continue
                if dist > 1.0 and dir.dot(to.normalized()) < 0.2:
                        continue
                best_d = dist
                best = foe
        return best

## Ходы противников (шаг 39 — ЗРЕНИЕ + НАВИГАЦИЯ):
## - враг замечает героя, только УВИДЕВ его: дальность def["aggro"],
##   конус FOV_DEG вокруг направления взгляда и ЧИСТАЯ прямая видимость
##   (стены закрывают — Combat.line_clear). Проверка зрения идёт по
##   таймеру SIGHT_TICK (не каждый кадр), со сдвигом по врагам;
## - пока не увидел — мирное поведение: стоит на месте/возвращается
##   на исходную позицию (home);
## - потерял героя — идёт к ПОСЛЕДНЕЙ ИЗВЕСТНОЙ позиции (seen_pos),
##   SEARCH_MS ищет, потом успокаивается и возвращается домой;
## - преследование — по пути A* (FoeNav) по сетке тайлов: враги ОБХОДЯТ
##   стены и углы, а не упираются; застревание лечится пересчёта пути
##   и возвратом в центр своей клетки; близкие враги мягко разводятся.
## Колдуны (ranged) держат дистанцию и швыряют болты (только видя),
## остальные бьются вплотную. Босс ждёт диалога — и только потом дерётся.
## Состояния яда/горения/страха/слепоты/безумия/телеграфа — прежние.
static func update_foes(d, delta: float) -> void:
        if d.player == null:
                return
        var now_ms := Time.get_ticks_msec()
        for foe in d._foes:
                if bool(foe.get("dead", false)):
                        continue
                if bool(foe.get("thrown", false)):
                        continue   # варвар кинул врага — им управляет полёт (шаг 18)
                var def: Dictionary = foe["def"]
                var node: Node2D = foe["node"]
                var spr = foe["sprite"]
                # ШАГ 55: правдоподобный шаг — темп анимации куклы и боб
                # легаси-спрайта согласованы с ФАКТИЧЕСКОЙ скоростью врага
                # (включая отбрасывание импульсом).
                tick_foe_bob(d, foe, spr, delta)
                # ШАГ 42 (проваливание под пол — аварийный fail-safe).
                # Основная защита — скользящее движение (FoeNav.slide_move)
                # и импульсы отбрасывания вместо телепортов: центр врага
                # физически НЕ МОЖЕТ попасть в твёрдую клетку. Если же это
                # всё же случилось (редкий выброс эффекта/скриптовый сдвиг),
                # враг возвращается на ПОСЛЕДНЮЮ ПОДТВЕРЖДЁННУЮ позицию пола
                # (last_good обновляется каждый кадр, пока он стоит на полу) —
                # не «ближайшую проходимую», которая могла бы быть за стеной.
                # Проверка — по КЛЕТКЕ центра (как в шаге 41): строгая проверка
                # «тела» здесь ломала врагов, стоящих вплотную к стенам.
                # Мёртвые к игроку не телепортируются и не воскрешаются.
                if FoeNav.walkable(d, FoeNav.tile_of(d, node.position)):
                        foe["last_good"] = node.position
                elif foe.has("last_good") \
                                and FoeNav.walkable(d,
                                FoeNav.tile_of(d, foe["last_good"])):
                        node.position = foe["last_good"]
                else:
                        var fix := FoeNav.nearest_walkable(d,
                                FoeNav.tile_of(d, node.position))
                        if fix != Vector2i(-1, -1):
                                node.position = FoeNav.tile_center(d, fix)
                                foe["last_good"] = node.position
                # шаг 32: яд и горение тикают всегда (даже оглушённые горят)
                FoeFx.tick_effects(d, foe, delta)
                # ШАГ 42: отбрасывание импульсом — физический толчок со
                # скольжением вдоль стен. Пока импульс жив, обычная навигация
                # не перебивает его (и не обнуляет мгновенно); удар/навигация
                # возобновляются сразу после затухания (path_t уже сброшен).
                if FoeAi.tick_impulse(d, foe, delta):
                        foe_anim(spr, foe.get("kb_vel", Vector2.ZERO))
                        continue
                if int(foe.get("stun_until", 0)) > now_ms:
                        spr.play("idle_down")
                        continue   # оглушён броском варвара (шаг 18)
                # шаг 32: страх — враг бросает бой и бежит от героя
                if FoeFx.flee_from_hero(d, foe, delta):
                        continue
                if int(foe.get("blind_until", 0)) > now_ms:
                        foe["aggro"] = false
                        spr.play("idle_down")
                        continue   # ослеплён пылью бомжа: не видит и не бьёт (шаг 18)
                # шаг 32: замедление тёмным оружием — скорость режется
                var speed_mult := FoeFx.speed_mult(foe, now_ms)
                # шаг 31: безумие Некроманта — моб бьёт СВОИХ (других мобов этажа)
                if int(foe.get("mad_until", 0)) > now_ms:
                        update_mad_foe(d, foe, delta)
                        continue
                if foe.has("mad_until"):
                        foe.erase("mad_until")
                        spr.modulate = Color.WHITE   # безумие кончилось — к норме
                foe["atk_cd"] = maxf(0.0, float(foe["atk_cd"]) - delta)
                foe["bolt_cd"] = maxf(0.0, float(foe["bolt_cd"]) - delta)
                # босс мирен, пока не прозвучали его реплики
                if bool(foe.get("boss", false)) and not d._boss_hostile:
                        var to_boss: Vector2 = d.player.position - node.position
                        if absf(to_boss.x) >= absf(to_boss.y):
                                spr.play("idle_side")
                                spr.flip_h = to_boss.x < 0.0
                        else:
                                spr.play("idle_down" if to_boss.y > 0.0 else "idle_up")
                        continue
                if String(foe.get("id", "")) == "boss_cthulhu":
                        BossAi.update_cthulhu(d, foe, def, delta)   # шаг 21: тактика Ктулху
                elif String(foe.get("id", "")) == "boss_shub":
                        BossAi.update_shub(d, foe, def, delta)      # шаг 24: тактика Шуб-Ниггурат
                var to: Vector2 = d.player.position - node.position
                var dist := to.length()
                # --- шаг 39: ЗРЕНИЕ (дальность + конус + прямая видимость) ---
                _tick_sight(d, foe, dist, to, delta, now_ms)
                if not bool(foe["aggro"]):
                        _return_home(d, foe, delta, speed_mult)   # мирно: домой/стоять
                        continue
                if Game.hp <= 0 or d._player_dead:
                        spr.play("idle_down")
                        continue
                # цель погони: видит — герой; потерял — последняя известная
                var sees_now := bool(foe.get("sees_now", false))
                var goal: Vector2 = d.player.position if sees_now \
                        else (foe.get("seen_pos", d.player.position) as Vector2)
                var to_goal: Vector2 = goal - node.position
                var goal_dist := to_goal.length()
                if bool(def.get("ranged", false)):
                        # колдун: держит дистанцию, швыряет болты (видя героя)
                        var keep := float(def.get("keep_distance", 90.0))
                        var moved := false
                        if goal_dist > keep + 24.0:
                                move_towards(d, foe, goal,
                                        float(def["speed"]) * speed_mult, delta)
                                foe_anim(spr, to_goal)
                                moved = true
                        elif sees_now and dist < keep - 24.0:
                                move_foe(d, node, -to.normalized(),
                                        float(def["speed"]) * 0.7 * speed_mult, delta)
                                foe_anim(spr, -to)
                                moved = true
                        if moved:
                                pass
                        elif absf(to.x) >= absf(to.y):
                                spr.play("idle_side")
                                spr.flip_h = to.x < 0.0
                        else:
                                spr.play("idle_down" if to.y > 0.0 else "idle_up")
                        if sees_now and dist <= float(def["attack_range"]) \
                                        and float(foe["bolt_cd"]) <= 0.0:
                                foe["bolt_cd"] = float(def.get("attack_cd", 1.8))
                                # шаг 40/41: кукла колдуна ВЫБРАСЫВАЕТ оружие к
                                # цели (анимация выстрела/броска — не каст и не
                                # обычный замах мечом)
                                if foe["sprite"] is CharDoll:
                                        (foe["sprite"] as CharDoll).face_to(
                                                d.player.position)
                                        (foe["sprite"] as CharDoll).shoot()
                                StrikeFx.spawn_foe_bolt(d, d._fx, foe, def)
                else:
                        # ближний бой: догнать и бить
                        # шаг 27: во время телеграфа враг замирает — удар читается
                        if Combat.telegraph_pending(foe):
                                spr.play("idle_down")
                                continue
                        if goal_dist > float(def["attack_range"]) * 0.8:
                                move_towards(d, foe, goal, float(foe.get(
                                        "speed_override", float(def["speed"]))) * speed_mult,
                                        delta)
                                foe_anim(spr, to_goal)
                        else:
                                spr.play("idle_down")
                        if sees_now and dist <= float(def["attack_range"]) \
                                        and float(foe["atk_cd"]) <= 0.0:
                                # шаг 27: телеграф атаки — приседание/замах за 0.35-0.45 с
                                if not Combat.telegraph_ready(foe):
                                        Combat.begin_telegraph(d, foe, bool(foe.get("elite", false)))
                                        continue
                                Combat.end_telegraph(d, foe)
                                foe["atk_cd"] = float(foe.get("attack_cd_override",
                                        def.get("attack_cd", 1.1)))
                                foe_attack(d, foe)

## Тик зрения (шаг 39): не каждый кадр, а раз в SIGHT_TICK. Увидел —
## агро + свежая seen_pos; потерял — отсчёт поиска SEARCH_MS, после —
## враг успокаивается и идёт домой. Конус FOV_DEG вокруг face_dir
## (направление последнего движения врага), стена закрывает обзор.
const FOV_DEG := 160.0
const SIGHT_TICK := 0.12
const SEARCH_MS := 5000

static func _tick_sight(d, foe: Dictionary, dist: float, to: Vector2,
                delta: float, now_ms: int) -> void:
        foe["sight_t"] = maxf(0.0, float(foe.get("sight_t", 0.0)) - delta)
        if float(foe["sight_t"]) > 0.0:
                return
        var def: Dictionary = foe["def"]
        foe["sight_t"] = SIGHT_TICK + float(foe.get("sight_stagger", 0.0))
        var node: Node2D = foe["node"]
        var seen := false
        if Game.hp > 0 and not d._player_dead and dist < float(def["aggro"]):
                var in_fov := true   # вплотную (dist<=1) — чувствует и за спиной
                if dist > 1.0:
                        var face: Vector2 = foe.get("face_dir", Vector2(0, 1))
                        in_fov = face.dot(to.normalized()) \
                                >= cos(deg_to_rad(FOV_DEG * 0.5))
                seen = in_fov and Combat.line_clear(d, node.position,
                        d.player.position)
        var was_aggro := bool(foe["aggro"])
        if seen:
                foe["sees_now"] = true
                foe["aggro"] = true
                foe["seen_pos"] = d.player.position
                foe["lost_at"] = 0
                if not was_aggro:
                        HudBuilder.show_hint(d, String(d.AGGRO_HINT) % String(foe.get("title",
                                def.get("name", "Враг"))), 2.2)
        else:
                foe["sees_now"] = false
                if was_aggro:
                        var lost_at := int(foe.get("lost_at", 0))
                        if lost_at == 0:
                                foe["lost_at"] = now_ms   # начал поиск последней позиции
                        elif now_ms - lost_at > SEARCH_MS:
                                foe["aggro"] = false     # поиск кончился — домой
                                foe["lost_at"] = 0
                                foe["path"] = []
                                foe.erase("sees_now")

## Мирное поведение (шаг 39): пока враг не увидел героя, он стоит;
## после погони, закончившейся ничем, возвращается на исходную позицию.
static func _return_home(d, foe: Dictionary, delta: float, speed_mult: float) -> void:
        var node: Node2D = foe["node"]
        var spr = foe["sprite"]
        var home: Vector2 = foe.get("home", node.position)
        var to_home := home - node.position
        if to_home.length() > 6.0:
                move_towards(d, foe, home,
                        float(foe["def"]["speed"]) * 0.6 * speed_mult, delta)
                foe_anim(spr, to_home)
        else:
                spr.play("idle_down")

## Движение врага к цели ПО ПУТИ A* (шаг 39): FoeNav строит маршрут по
## сетке тайлов, враг обходит стены и углы. Пути нет (цель недостижима) —
## враг не скребётся об камень, а стоит/ждёт. Путь пересчитывается по
## таймеру REPATH_TICK и при уходе цели. ШАГ 58: НЕДОСТИЖИМАЯ цель
## (пустой путь) перепроверяется раз в FoeNav.NO_PATH_RETRY секунд, а не
## каждый кадр — A* не дёргается ежекадрово, враг не дрожит у стены.
## Застревание (позиция почти не меняется при попытке идти) — пересчёт
## пути; при повторе — короткий шаг ПЕРПЕНДИКУЛЯРНО курсу (выскальзывание
## из ниш между ромбами, как у союзников); ещё хуже — возврат в центр
## собственной клетки; после STUCK_GIVE_UP серий без продвижения —
## восстановление ограничено: пауза recover_t, при потерянной цели —
## отбой погони (домой). Близкие враги мягко разводятся (пуш вбок).
static func move_towards(d, foe: Dictionary, goal: Vector2, speed: float,
                delta: float) -> void:
        var node: Node2D = foe["node"]
        foe["path_t"] = maxf(0.0, float(foe.get("path_t", 0.0)) - delta)
        foe["no_path_t"] = maxf(0.0, float(foe.get("no_path_t", 0.0)) - delta)
        # пауза восстановления (после серии неудачных попыток): стоим,
        # не скребёмся об стену; таймер истёк — навигация возобновится
        if float(foe.get("recover_t", 0.0)) > 0.0:
                foe["recover_t"] = float(foe["recover_t"]) - delta
                return
        var path: Array = foe.get("path", [])
        var path_goal: Vector2 = foe.get("path_goal", Vector2.INF)
        if path.is_empty() and float(foe["no_path_t"]) > 0.0:
                return   # недавно проверяли: недостижимо — не ищем каждый кадр
        if path.is_empty() or float(foe["path_t"]) <= 0.0 \
                        or (path_goal.is_finite() and path_goal.distance_to(goal) \
                        > FoeNav.REPATH_SLIP):
                path = FoeNav.find_path(d, node.position, goal)
                foe["path"] = path
                foe["path_goal"] = goal
                foe["path_t"] = FoeNav.REPATH_TICK
                if path.is_empty():
                        foe["no_path_t"] = FoeNav.NO_PATH_RETRY
                        return   # недостижимо (запертая дверь/за стеной) — стоим
        # шаг-выскальзывание из ниши: ПЕРПЕНДИКУЛЯРНО курсу на цель,
        # стороны чередуются — скольжению даётся тангенциальный ход
        if float(foe.get("nudge_t", 0.0)) > 0.0:
                foe["nudge_t"] = float(foe["nudge_t"]) - delta
                var nd: Vector2 = foe.get("nudge_dir", Vector2(0, 1))
                move_foe(d, node, nd, speed, delta)
                foe["face_dir"] = nd
                _stuck_check(d, foe, delta)
                return
        # лёгкое разведение близких врагов — не слипаемся в одну точку
        var sep := _separation(d, foe)
        var wp: Vector2 = path[0]
        var dirv := (wp - node.position)
        if dirv.length() < 0.5:
                path.remove_at(0)
                if path.is_empty():
                        return
                wp = path[0]
                dirv = wp - node.position
        if sep != Vector2.ZERO:
                dirv = (dirv.normalized() + sep * 0.35).normalized()
        if dirv != Vector2.ZERO:
                var dir_n := dirv.normalized()
                # шаг 39: шаг не длиннее остатка пути до текущей цели —
                # крупный delta не перелетает путевую точку, и враг
                # не дёргается к ней на следующем тике
                var step_len: float = minf(speed * delta, dirv.length())
                var speed_eff: float = step_len / maxf(delta, 0.0001)
                move_foe(d, node, dir_n, speed_eff, delta)
                foe["face_dir"] = dir_n
        if node.position.distance_to(wp) <= FoeNav.WAYPOINT_EPS:
                path.remove_at(0)
        _stuck_check(d, foe, delta)

## Мягкое разведение (шаг 39): врагов ближе SEPARATION_DIST расталкивает
## лёгкий боковой пуш — стая не слипается в одну точку.
const SEPARATION_DIST := 12.0

static func _separation(d, foe: Dictionary) -> Vector2:
        var node: Node2D = foe["node"]
        var sep := Vector2.ZERO
        for other in d._foes:
                if other == foe or bool(other.get("dead", false)) \
                                or bool(other.get("thrown", false)):
                        continue
                var o: Vector2 = (other["node"] as Node2D).position - node.position
                var l := o.length()
                if l > 0.5 and l < SEPARATION_DIST:
                        sep -= o / l * (1.0 - l / SEPARATION_DIST)
        return sep

## Контроль застревания (шаг 39 + ШАГ 58): раз в STUCK_CHECK сек; если
## враг почти не сдвинулся при попытке идти — пересчёт пути, при второй
## серии — шаг-выскальзывание ПЕРПЕНДИКУЛЯРНО курсу (стороны чередуются),
## при третьей — возврат в центр своей (проходимой) клетки — микро-
## выравнивание в пределах собственной клетки, НЕ телепорт сквозь стену.
## ШАГ 58: после STUCK_GIVE_UP серий попытки восстановления ОГРАНИЧЕНЫ —
## пауза recover_t; если цель при этом не видна (погоня по последней
## известной позиции) — отбой погони: враг успокаивается и идёт домой,
## а не дёргается у камня бесконечно. Телепорта к игроку нет.
const STUCK_CHECK := 0.5
const STUCK_MIN_MOVE := 1.5
const STUCK_NUDGE_AT := 2      # серия, с которой — шаг вбок
const STUCK_GIVE_UP := 5       # серия-лимит попыток восстановления
const STUCK_RECOVER := 1.0     # пауза после исчерпания попыток, сек
const NUDGE_T := 0.35          # длительность шага-выскальзывания, сек

static func _stuck_check(d, foe: Dictionary, delta: float) -> void:
        var node: Node2D = foe["node"]
        foe["check_t"] = maxf(0.0, float(foe.get("check_t", 0.0)) - delta)
        if float(foe["check_t"]) > 0.0:
                return
        foe["check_t"] = STUCK_CHECK
        var last: Vector2 = foe.get("check_pos", node.position)
        var moved := node.position.distance_to(last)
        foe["check_pos"] = node.position
        if moved < STUCK_MIN_MOVE:
                foe["stuck_streak"] = int(foe.get("stuck_streak", 0)) + 1
                var streak := int(foe["stuck_streak"])
                foe["path"] = []          # путь пересчитается на след. тике
                foe["path_t"] = 0.0
                foe["no_path_t"] = 0.0
                if streak >= STUCK_GIVE_UP:
                        # лимит попыток: пауза; слепая погоня — отбой
                        foe["stuck_streak"] = 0
                        foe["recover_t"] = STUCK_RECOVER
                        if not bool(foe.get("sees_now", false)):
                                foe["aggro"] = false
                                foe["lost_at"] = 0
                                foe["path"] = []
                        return
                if streak >= STUCK_NUDGE_AT:
                        # выскальзывание из ниши между ромбами стен
                        var route: Vector2 = (foe.get("path_goal",
                                node.position + Vector2(0, 1)) as Vector2) \
                                - node.position
                        if route.length() < 1.0:
                                route = Vector2(0, 1)
                        foe["nudge_sign"] = -int(foe.get("nudge_sign", 1))
                        foe["nudge_dir"] = route.normalized().rotated(
                                PI * 0.5 * float(foe["nudge_sign"]))
                        foe["nudge_t"] = NUDGE_T
                if streak >= 3:
                        # микро-выравнивание в центр СВОЕЙ проходимой клетки
                        # (в пределах одной клетки — не телепорт сквозь стену);
                        # счётчик НЕ сбрасываем: до STUCK_GIVE_UP ещё попытки
                        var t := FoeNav.tile_of(d, node.position)
                        if FoeNav.walkable(d, t):
                                node.position = FoeNav.tile_center(d, t)   # последняя валидная
        else:
                foe["stuck_streak"] = 0

## ШАГ 58: геометрия проходов изменилась (открылась дверь — FoeNav.open_cell).
## Враги/союзники и герой НЕ ждут таймеров репаса (REPATH_TICK до 0,45 с,
## NO_PATH_RETRY до 0,7 с): маршруты сбрасываются — путь ищется сразу.
static func notify_nav_changed(d) -> void:
        for foe in d._foes:
                foe["path"] = []
                foe["path_t"] = 0.0
                foe["no_path_t"] = 0.0
                foe["stuck_streak"] = 0
                foe["nudge_t"] = 0.0
        if d.get("_minions") != null:
                Minions.notify_nav_changed(d)
        # герой: активная команда мыши пересчитается ближайшим тиком,
        # форсируем без ожидания CHASE_TICK
        d.set("_cmd_path", [])
        d.set("_cmd_foe_t", 0.0)

static func foe_anim(spr, to: Vector2) -> void:
        if absf(to.x) >= absf(to.y):
                spr.play("walk_side")
                spr.flip_h = to.x < 0.0
        else:
                spr.play("walk_down" if to.y > 0.0 else "walk_up")

## Безумый моб (шаг 31, T Некроманта): 10 секунд бьёт СОБРАТЬЕВ — ближайшего
## другого живого моба этажа. Боссов и союзников не трогает; награда за
## убийство идёт как обычно (через _hit_foe хоста).
static func update_mad_foe(d, foe: Dictionary, delta: float) -> void:
        var node: Node2D = foe["node"]
        var spr = foe["sprite"]
        foe["atk_cd"] = maxf(0.0, float(foe["atk_cd"]) - delta)
        if spr.modulate != MAD_TINT:
                spr.modulate = MAD_TINT   # краснеет от безумия
        var target: Dictionary = {}
        var best_d := MADNESS_SIGHT
        var foe_node: Node2D = foe["node"]
        for other in d._foes:
                if (other["node"] as Node2D) == foe_node \
                                or bool(other.get("dead", false)) \
                                or bool(other.get("thrown", false)):
                        continue
                var dist: float = (other["node"] as Node2D).position \
                        .distance_to(node.position)
                if dist < best_d:
                        best_d = dist
                        target = other
        if target.is_empty():
                spr.play("idle_down")
                return
        var tnode: Node2D = target["node"]
        var to := tnode.position - node.position
        var reach := float((foe["def"] as Dictionary).get("attack_range", 16.0))
        if to.length() > reach * 0.8:
                # шаг 39: безумец тоже ходит по пути A* (не застревает в стенах)
                move_towards(d, foe, tnode.position, float(foe["def"]["speed"]), delta)
                foe_anim(spr, to)
        else:
                spr.play("idle_down")
                spr.flip_h = tnode.position.x < node.position.x
        if to.length() <= reach and float(foe["atk_cd"]) <= 0.0:
                # шаг 39: безумец не рубит собратьев сквозь стены
                if not Combat.line_clear(d, node.position, tnode.position):
                        return
                foe["atk_cd"] = float((foe["def"] as Dictionary).get("attack_cd", 1.1))
                StrikeFx.swing(d, d._fx, tnode.position + Vector2(0, -10),
                        Color(0.9, 0.35, 0.25))
                Sfx.play("swing", -4.0)
                d._hit_foe(target, maxi(1, int(foe.get("dmg", 1))), false)

## Движение врага по осям со скольжением вдоль стен (шаг 42).
## Раньше — точечная проверка только ЦЕНТРА: на стыках и при большом delta
## корпус заезжал в стену/за угол, враг «проваливался». Теперь тело
## (радиус FoeNav.BODY_R) не входит в твёрдые клетки, путь подвыбирается
## (шаг <= 3 px), заблокированная ось гасится — враг скользит по фасаду.
static func move_foe(d, node: Node2D, dirv: Vector2, speed: float,
                delta: float) -> void:
        if dirv == Vector2.ZERO or speed <= 0.0:
                return
        FoeNav.slide_move(d, node, dirv, speed * delta)

## ---------- шаг 55: согласование походки врага с его скоростью ----------
## Враги больше не «плывут» над полом: 3D-кукла получает точный темп
## (set_speed_hint по факту перемещения за кадр), а легаси-спрайт —
## покачивание корпуса и speed_scale. Боб лёгкий (≤1.5 px), ноги
## «касаются» пола на постановке — считаем от пройденного пути.
const FOE_STRIDE_CYCLE := 52.0   # px пути на полный цикл (2 шага)

static func tick_foe_bob(d, foe: Dictionary, spr, delta: float) -> void:
        if spr == null or not (spr is Node2D):
                return
        var node: Node2D = foe["node"]
        var prev: Vector2 = foe.get("bob_prev", node.position)
        var speed := (node.position - prev).length() / maxf(delta, 0.0001)
        foe["bob_prev"] = node.position
        if spr is CharDoll:
                # 3D-кукла: темп её собственного цикла ходьбы (боб внутри куклы)
                (spr as CharDoll).set_speed_hint(
                        clampf(speed / 95.0, 0.4, 2.0) if speed > 12.0 else 1.0)
                return
        # легаси-спрайт: базовая высота + покачивание вверх на переносе
        var base_y: float = foe.get("bob_base_y", spr.position.y)
        foe["bob_base_y"] = base_y
        if speed < 12.0:
                # остановился — корпус мягко опускается на пол
                spr.position.y = lerpf(spr.position.y, base_y,
                        1.0 - exp(-14.0 * delta))
                return
        var phase := fmod(float(foe.get("bob_phase", 0.0))
                + speed * delta / FOE_STRIDE_CYCLE, 1.0)
        foe["bob_phase"] = phase
        spr.position.y = base_y - 1.5 * absf(sin(TAU * phase))
        if spr is AnimatedSprite2D:
                (spr as AnimatedSprite2D).speed_scale = clampf(
                        speed / 95.0, 0.55, 1.9)

## ---------- отбрасывание импульсом (шаг 42) ----------
## Попадание СВЕСИЛО физический толчок: враг уходит от удара скольжением
## вдоль стен (не телепортом), импульс затухает, навигация восстанавливается.
const KB_DECAY := 5.0          # экспоненциальное затухание, 1/с
const KB_LINEAR := 110.0       # линейное гашение, px/с²
const KB_MIN_VEL := 30.0       # ниже — импульс закончился
const KB_CAP := 320.0          # потолок скорости отбрасывания, px/с
const KB_MAX_TIME := 0.7       # предохранитель длительности, сек

## Пусковой импульс отбрасывания. dir — направление удара (полёт снаряда
## или вектор «от источника к врагу»), strength — сила в px/с ДО сопротивления.
## Боссы/крупные/элита сопротивляются: у них остаётся лёгкая реакция
## (вздрагивание куклы), а полного отбрасывания нет.
static func launch_impulse(d, foe: Dictionary, dir: Vector2,
                strength: float) -> void:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
                return
        if dir == Vector2.ZERO or strength <= 0.0:
                return
        var resist := 1.0
        if bool(foe.get("boss", false)):
                resist = 0.10   # босс: только микрореакция (ниже порога старта)
        else:
                var def: Dictionary = foe.get("def", {})
                var s := maxi(1, int(def.get("scale", 1)))
                if bool(foe.get("elite", false)):
                        resist = 0.55
                if s >= 3:
                        resist = minf(resist, 0.14)
                elif s == 2:
                        resist = minf(resist, 0.45)
        var v := dir.normalized() * strength * resist
        var old: Vector2 = foe.get("kb_vel", Vector2.ZERO)
        # серия попаданий не разгоняет бесконечно: смешиваем и режем потолок
        v = (old * 0.45 + v).limit_length(KB_CAP)
        if v.length() < KB_MIN_VEL:
                return   # слишком слабо (босс/крупный) — только вздрагивание
        foe["kb_vel"] = v
        foe["kb_left"] = KB_MAX_TIME
        foe["path"] = []            # после толчка путь пересчитается
        foe["path_t"] = 0.0

## Тик импульса: скользящее движение вдоль стен + затухание.
## true — импульс ещё активен (обычный ИИ движения пропускает тик).
static func tick_impulse(d, foe: Dictionary, delta: float) -> bool:
        if not foe.has("kb_vel"):
                return false
        var v: Vector2 = foe["kb_vel"]
        var node: Node2D = foe["node"]
        v = v.move_toward(Vector2.ZERO,
                maxf(v.length() * KB_DECAY * delta, KB_LINEAR * delta))
        foe["kb_vel"] = v
        foe["kb_left"] = maxf(0.0, float(foe.get("kb_left", 0.0)) - delta)
        var moved := Vector2.ZERO
        if v.length() > 0.5:
                moved = FoeNav.slide_move(d, node, v, v.length() * delta)
        var spent := float(foe["kb_left"]) <= 0.0 or v.length() < KB_MIN_VEL
        # враг упёрся в стену всем телом: импульс гасится сразу (без дребезга)
        var wall_blocked := moved.length() < 0.5 and v.length() >= KB_MIN_VEL
        if spent or wall_blocked:
                foe.erase("kb_vel")
                foe.erase("kb_left")
                foe["path_t"] = 0.0      # навигация восстанавливается сразу
                foe["stuck_streak"] = 0
                return false
        foe["face_dir"] = v.normalized()
        return true

## Атака вплотную: урон герою, взмах, вспышка (как когти демона в мире).
## Урон берётся из записи врага: у элиты он усилен (шаг 15).
## Шаг 27: удар уважает i-frames героя; герой ушёл за время замаха —
## враг промахивается (награда за рывок/внимательность).
## Шаг 39: удар НЕ проходит сквозь стены — видимость перепроверяется в
## момент нанесения (если стена встала за время телеграфа, урона нет).
## Шаг 31: если рядом с врагом стоит союзник-призыв (демон/мертвец) и он
## БЛИЖЕ героя — удар принимает союзник: демоны дерутся за героя телом.
static func foe_attack(d, foe: Dictionary) -> void:
        if Combat.attack_missed(d, foe):
                Sfx.play("swing", -4.0)   # враг бьёт воздух
                return
        var damage := maxi(1, int(foe.get("dmg", 1)))
        # шаг 41: кукла врага РАЗМАХИВАЕТСЯ (обычный удар виден как удар)
        if foe.has("sprite") and foe["sprite"] is CharDoll:
                (foe["sprite"] as CharDoll).attack()
        # шаг 39: стена между врагом и героем (в т.ч. вставшая после
        # начала замаха) — удар в камень, урона нет
        var fnode: Node2D = foe.get("node")
        if fnode != null and d.player != null and not Combat.line_clear(d,
                        fnode.position, d.player.position):
                Sfx.play("swing", -6.0, 0.03, 0.7)
                StrikeFx.swing(d, d._fx, Combat.wall_point(d, fnode.position,
                        d.player.position) + Vector2(0, -12), Color(0.9, 0.3, 0.25))
                return
        # шаг 31: перехват удара союзником; синтетические записи тестов
        # без "def"/"node" бьют героя как раньше (дальности по умолчанию)
        # шаг 40: объёмная кукла врага замахивается в сторону героя
        if foe.has("sprite") and foe["sprite"] is CharDoll and fnode != null \
                        and d.player != null:
                (foe["sprite"] as CharDoll).face_to(d.player.position)
                (foe["sprite"] as CharDoll).attack()
        var fdef: Dictionary = foe.get("def", {})
        if fnode != null:
                var reach: float = float(fdef.get("attack_range", 16.0)) * 1.2
                if Minions.intercept(d, fnode.position, reach, damage):
                        return
        Game.damage_hp(damage, true)
        Sfx.play_variant("hurt")
        StrikeFx.swing(d, d._fx, d.player.position + Vector2(0, -10),
                Color(0.9, 0.3, 0.25))
        StrikeFx.damage_label(d, d._fx, d.player.position + Vector2(0, -40),
                damage, true)
        StrikeFx.poof(d, d._fx, d.player.position + Vector2(0, -14),
                Color(0.85, 0.3, 0.25))
        StrikeFx.hit_impact(d, d._fx, d.player.position + Vector2(0, -14),
                Color(0.9, 0.35, 0.3))
        d._flash_player()

## Отброс врага от удара (шаг 20 -> шаг 42): прежний мгновенный телепорт
## «endpoint-проверкой» перепрыгивал углы стен и позволял врагу оказаться
## за стеной/в твёрдой клетке. Теперь — импульс со скольжением: distance
## трактуется как путь разгона (сила = путь * 3.2), стены останавливают.
static func knockback_foe(d, foe: Dictionary, distance: float) -> void:
        if bool(foe.get("boss", false)) or bool(foe.get("thrown", false)):
                return
        var node: Node2D = foe["node"]
        var away: Vector2 = node.position - (d.player as Node2D).position
        if away.length() < 1.0:
                away = Vector2(0, 1)
        launch_impulse(d, foe, away.normalized(), distance * 3.2)

# ------------------------------------ щупальца из стен (данжи 3-4, шаг 22)

## Вылазка щупальца: НЕУЯЗВИМЫЙ и незаблокирующий хазард — не в _foes,
## кликом не выделяется, бьёт с предупреждением и прячется обратно.
static func update_wall_tentacles(d, delta: float) -> void:
        if d.player == null or d._player_dead:
                return
        # спавн по таймеру: только в данжах 3 и 4 (в 4-м — чаще: они «дома»)
        if d._dungeon_id != "dungeon_3" and d._dungeon_id != "dungeon_4":
                return
        d._tentacle_timer -= delta
        if d._tentacle_timer <= 0.0:
                spawn_wall_tentacle(d)
                d._tentacle_timer = randf_range(d.TENTACLE_MIN_INTERVAL_4, d.TENTACLE_MAX_INTERVAL_4) \
                        if d._dungeon_id == "dungeon_4" \
                        else randf_range(d.TENTACLE_MIN_INTERVAL, d.TENTACLE_MAX_INTERVAL)
        # жизнь активных щупалец: предупреждение -> удар -> отступление
        var now_ms := Time.get_ticks_msec()
        for i in range(d._wall_tentacles.size() - 1, -1, -1):
                var rec: Dictionary = d._wall_tentacles[i]
                var node: Node2D = rec["node"]
                var t := float(now_ms - int(rec["born"])) / 1000.0
                # выдвижение: рост из стены
                var grow := clampf(t / 0.5, 0.0, 1.0)
                (node.get_child(1) as Sprite2D).scale = \
                        (rec["base_scale"] as Vector2) * grow
                if t >= float(rec["slam_in"]) and not bool(rec["slammed"]):
                        rec["slammed"] = true
                        wall_tentacle_slam(d, rec)
                if t >= d.TENTACLE_LIFE:
                        # отступление: щупальце уходит обратно в камень
                        var tw: Tween = d.create_tween()
                        tw.tween_property(node, "scale", Vector2(0.05, 0.05), 0.45) \
                                .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
                        tw.tween_callback(func() -> void:
                                if is_instance_valid(node):
                                        node.queue_free())
                        d._wall_tentacles.remove_at(i)

## Спавн щупальца у стены рядом с героем (2..8 тайлов, из стены в пол).
static func spawn_wall_tentacle(d) -> void:
        var ptile: Vector2i = d._tile_at(d.player.position)   # шаг 36: изометрия
        var best := Vector2i(-1, -1)
        var wall_t := Vector2i(-1, -1)
        for attempt in range(40):
                var dx := randi_range(-8, 8)
                var dy := randi_range(-8, 8)
                var t: Vector2i = ptile + Vector2i(dx, dy)
                var dist := float(Vector2(t - ptile).length())
                if dist < 2.5 or dist > 8.0:
                        continue
                if t.x < 1 or t.y < 1 or t.x >= DungeonBestiary.MAP_W - 1 \
                                or t.y >= DungeonBestiary.MAP_H - 1:
                        continue
                if d._tile_is_solid(d.iso_pos(Vector2(t))):
                        continue
                # ищем стену-соседа: щупальце лезет ИЗ стены
                for off: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
                        var n: Vector2i = t + off
                        if n.x < 0 or n.y < 0 or n.x >= DungeonBestiary.MAP_W \
                                        or n.y >= DungeonBestiary.MAP_H:
                                continue
                        if String(d._grid[n.y][n.x]) == "#":
                                best = t
                                wall_t = n
                                break
                if best.x >= 0:
                        break
        if best.x < 0:
                return
        var center: Vector2 = d.iso_pos(Vector2(best))   # шаг 36
        var node := Node2D.new()
        node.name = "WallTentacle_%d_%d" % [best.x, best.y]
        node.position = center
        node.z_index = 9
        var spr := Sprite2D.new()
        spr.texture = load(d.TENTACLE_TEX_PATH)
        # ориентация: жало торчит ОТ стены в пол (в ЭКРАННЫХ координатах —
        # шаг 36: направление стены в изометрии отличается от сетки)
        var toward: Vector2 = d.iso_pos(Vector2(best)) \
                - d.iso_pos(Vector2(wall_t))
        spr.rotation = Vector2(0, -1).angle_to(Vector2(toward))
        spr.position = Vector2(0, -10)
        spr.modulate = Color(0.85, 0.95, 0.8)
        node.add_child(spr)
        var glow := Sprite2D.new()
        glow.texture = d._glow_tex
        glow.material = d._glow_mat
        glow.scale = Vector2(1.4, 1.4)
        glow.modulate = Color(0.35, 0.7, 0.4, 0.4)
        node.add_child(glow)
        node.move_child(glow, 0)
        node.scale = Vector2(0.05, 0.05)
        d._level_root.add_child(node)
        var warn := Sprite2D.new()
        warn.texture = d._glow_tex
        warn.material = d._glow_mat
        warn.position = center
        warn.scale = Vector2(0.6, 0.6)
        warn.modulate = Color(0.85, 0.3, 0.12, 0.35)
        warn.z_index = 8
        d._fx.add_child(warn)
        var wt: Tween = warn.create_tween().set_loops()
        wt.tween_property(warn, "modulate:a", 0.75, 0.2)
        wt.tween_property(warn, "modulate:a", 0.3, 0.2)
        d._wall_tentacles.append({"node": node, "pos": center,
                "born": Time.get_ticks_msec(),
                "slam_in": d.TENTACLE_TELL + 0.4, "slammed": false, "warn": warn,
                "base_scale": Vector2(1.5, 1.5)})
        if not d._tentacle_hint_shown:
                d._tentacle_hint_shown = true
                HudBuilder.show_hint(d, d.TENTACLE_HINT_FIRST, 4.5)
        else:
                HudBuilder.show_hint(d, d.TENTACLE_HINT, 2.0)
        Sfx.play("slam", -10.0)

## Удар щупальца: мокрый звук, тряска, урон в радиусе круга.
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — удар по КРУГУ-предупреждению (AoE
## по месту, стены не блокируют; см. Combat).
static func wall_tentacle_slam(d, rec: Dictionary) -> void:
        if rec.has("warn") and is_instance_valid(rec["warn"]):
                (rec["warn"] as Sprite2D).queue_free()
        var pos: Vector2 = rec["pos"]
        Sfx.play("slam", -4.0)
        d._shake_camera(2.6, 0.25)
        StrikeFx.ring(d, d._fx, pos, Color(0.35, 0.6, 0.4), 2.0)
        for k in range(5):
                var ang := TAU * float(k) / 5.0
                StrikeFx.poof(d, d._fx, pos + Vector2(cos(ang), sin(ang)) * 10.0,
                        Color(0.3, 0.52, 0.38))
        if Game.hp > 0 and not d._player_dead \
                        and d.player.position.distance_to(pos) <= d.TENTACLE_RADIUS + 6.0:
                Game.damage_hp(d.TENTACLE_DMG, true)   # шаг 27: i-frames
                Sfx.play_variant("hurt")
                d._flash_player()
                StrikeFx.hit_impact(d, d._fx, d.player.position + Vector2(0, -14),
                        Color(0.5, 0.75, 0.55))
                StrikeFx.damage_label(d, d._fx, d.player.position + Vector2(0, -40),
                        d.TENTACLE_DMG, true)

# ----------------------------------------------- демон мира (шаги 12/13/18)

## ИИ демона в мире (спит до ярости): преследует героя, бьёт когтями
## раз в DEMON_ATTACK_CD секунд. Ослеплён пылью бомжа — не видит и не бьёт.
## Шаг 27: телеграф — демон замахивается за 0.45 с до когтей, замирая;
## герой ушёл — когти бьют воздух; удар уважает i-frames.
static func update_demon(w, delta: float) -> void:
        if w.player == null or not Game.demon_enraged or Game.hp <= 0:
                return
        var demon: Dictionary = w._demon_record()
        if demon.is_empty():
                return
        var node: Node2D = demon["node"]
        var spr: AnimatedSprite2D = demon["sprite"]
        # шаг 32: яд и горение тикают и на демоне мира
        FoeFx.tick_effects(w, demon, delta)
        # шаг 32: оглушение (вой оборотня) — демон замирает
        if int(demon.get("stun_until", 0)) > Time.get_ticks_msec():
                spr.play("idle_down")
                return
        # шаг 32: страх — демон бросает погоню и убегает
        if FoeFx.flee_from_hero(w, demon, delta):
                return
        # шаг 18: ослеплён пылью бомжа — не видит героя, не гонится и не бьёт
        if int(demon.get("blind_until", 0)) > Time.get_ticks_msec():
                spr.play("idle_down")
                return
        # шаг 27: во время телеграфа демон замирает
        if Combat.telegraph_pending(demon):
                spr.play("idle_down")
                return
        var to: Vector2 = w.player.position - node.position
        demon["atk_cd"] = maxf(0.0, float(demon.get("atk_cd", 0.0)) - delta)
        if to.length() > w.DEMON_ATTACK_RANGE * 0.8:
                # шаг 39: демон идёт к герою ПО ПУТИ A* (обходит стены и
                # углы улицы, не застревает; ярость — его «знание» героя
                # по замыслу, но не сквозь камень — удар см. ниже)
                var moved := _move_demon_along_path(w, demon, delta)
                if moved:
                        var dirv: Vector2 = (w.player.position - node.position).normalized()
                        if absf(dirv.x) >= absf(dirv.y):
                                spr.play("walk_side")
                                spr.flip_h = dirv.x < 0.0
                        else:
                                spr.play("walk_down" if dirv.y > 0.0 else "walk_up")
        else:
                spr.play("idle_down")
        if to.length() <= w.DEMON_ATTACK_RANGE and float(demon.get("atk_cd", 0.0)) <= 0.0:
                # шаг 27: телеграф атаки — красный замах
                if not Combat.telegraph_ready(demon):
                        Combat.begin_telegraph(w, demon, true)
                        return
                Combat.end_telegraph(w, demon)
                demon["atk_cd"] = w.DEMON_ATTACK_CD
                if w.player.position.distance_to(node.position) > w.DEMON_ATTACK_RANGE * 1.45:
                        Sfx.play("swing", -4.0)   # герой отпрыгнул — промах
                        return
                # шаг 39: стена между демоном и героем (в т.ч. вставшая
                # после начала замаха) — когти бьют в камень, урона нет
                if not Combat.line_clear(w, node.position, w.player.position):
                        Sfx.play("swing", -6.0, 0.03, 0.7)
                        StrikeFx.swing(w, w._world, Combat.wall_point(w,
                                node.position, w.player.position) + Vector2(0, -12),
                                Color(0.9, 0.3, 0.25), 10)
                        return
                Game.damage_hp(w.DEMON_DAMAGE, true)
                Sfx.play_variant("hurt")
                StrikeFx.swing(w, w._world, w.player.position + Vector2(0, -10),
                        Color(0.9, 0.3, 0.25), 10)
                StrikeFx.damage_label(w, w._world, w.player.position + Vector2(0, -40),
                        w.DEMON_DAMAGE)
                StrikeFx.poof(w, w._world, w.player.position + Vector2(0, -14),
                        Color(0.85, 0.3, 0.25), 10)
                StrikeFx.hit_impact(w, w._world, w.player.position + Vector2(0, -14),
                        Color(0.9, 0.35, 0.3), 10)

## Шаг 39 + ШАГ 58: движение демона мира по пути A*. Демон — NPC, его нет
## в _foes, поэтому своё сопровождение пути (те же поля записи, что у
## врагов). Возвращает true, если шаг сделан. ШАГ 58: недостижимый герой
## перепроверяется раз в FoeNav.NO_PATH_RETRY (не каждый кадр); при
## застревании — пересчёт пути, шаг вбок, микро-выравнивание в центр
## своей клетки; после серии неудач — пауза (не дёргается у стены).
static func _move_demon_along_path(w, demon: Dictionary, delta: float) -> bool:
        var node: Node2D = demon["node"]
        demon["path_t"] = maxf(0.0, float(demon.get("path_t", 0.0)) - delta)
        demon["no_path_t"] = maxf(0.0, float(demon.get("no_path_t", 0.0)) - delta)
        if float(demon.get("recover_t", 0.0)) > 0.0:
                demon["recover_t"] = float(demon["recover_t"]) - delta
                return false
        var path: Array = demon.get("path", [])
        var path_goal: Vector2 = demon.get("path_goal", Vector2.INF)
        if path.is_empty() and float(demon.get("no_path_t", 0.0)) > 0.0:
                return false   # недавно проверяли: недостижимо — не ищем каждый кадр
        if path.is_empty() or float(demon["path_t"]) <= 0.0 \
                        or (path_goal.is_finite() and path_goal.distance_to(
                                w.player.position) > FoeNav.REPATH_SLIP):
                path = FoeNav.find_path(w, node.position, w.player.position)
                demon["path"] = path
                demon["path_goal"] = w.player.position
                demon["path_t"] = FoeNav.REPATH_TICK
                if path.is_empty():
                        demon["no_path_t"] = FoeNav.NO_PATH_RETRY
                        return false   # героя не достать (за глухой стеной) — стоит
        # шаг-выскальзывание из ниши (как у врагов/союзников)
        if float(demon.get("nudge_t", 0.0)) > 0.0:
                demon["nudge_t"] = float(demon["nudge_t"]) - delta
                var nd: Vector2 = demon.get("nudge_dir", Vector2(0, 1))
                return FoeNav.slide_move(w, node, nd, w.DEMON_SPEED * delta) \
                                != Vector2.ZERO
        var wp: Vector2 = path[0]
        var dirv := wp - node.position
        if dirv.length() < 0.5:
                path.remove_at(0)
                if path.is_empty():
                        return false
                wp = path[0]
                dirv = wp - node.position
        var step: float = w.DEMON_SPEED * delta
        # ШАГ 56: раньше сдвиг по каждой оси считался как dirv.x * step, где
        # dirv — ВЕКТОР ДО ПУТЕВОЙ ТОЧКИ (до 24 px), т.е. шаг раздувался в
        # разы и демон проскакивал углы/въезжал в стены. Теперь — скользящее
        # движение с нормализованным направлением и подвыборкой (FoeNav).
        var moved := FoeNav.slide_move(w, node, dirv, step)
        if node.position.distance_to(wp) <= FoeNav.WAYPOINT_EPS:
                path.remove_at(0)
        # ---- контроль застревания (раз в 0,5 с, без агрессии демона) ----
        demon["check_t"] = maxf(0.0, float(demon.get("check_t", 0.0)) - delta)
        if float(demon["check_t"]) <= 0.0:
                demon["check_t"] = 0.5
                var last_d: Vector2 = demon.get("check_pos", node.position)
                var moved_d := node.position.distance_to(last_d)
                demon["check_pos"] = node.position
                if moved_d < 1.5:
                        demon["stuck_streak"] = int(demon.get("stuck_streak", 0)) + 1
                        demon["path"] = []
                        demon["path_t"] = 0.0
                        demon["no_path_t"] = 0.0
                        var streak := int(demon["stuck_streak"])
                        if streak >= 5:
                                demon["stuck_streak"] = 0
                                demon["recover_t"] = 1.0
                        else:
                                if streak >= 2:
                                        var route: Vector2 = w.player.position - node.position
                                        if route.length() < 1.0:
                                                route = Vector2(0, 1)
                                        demon["nudge_sign"] = -int(demon.get("nudge_sign", 1))
                                        demon["nudge_dir"] = route.normalized().rotated(
                                                PI * 0.5 * float(demon["nudge_sign"]))
                                        demon["nudge_t"] = 0.35
                                if streak >= 3:
                                        var td := FoeNav.tile_of(w, node.position)
                                        if FoeNav.walkable(w, td):
                                                node.position = FoeNav.tile_center(w, td)
                else:
                        demon["stuck_streak"] = 0
        return moved != Vector2.ZERO
