## HeroNav — управление героем мышью в стиле Diablo 2 (шаг 45).
##
## Схема (взамен «W = бег вперёд по взгляду»):
##   - ЛКМ по полу    — команда «добежать до точки»: маршрут A* по ТОЙ ЖЕ
##                      сетке, что и у врагов (FoeNav), стены обходятся;
##                      клик по стене/недостижимому — ближайшая достижимая
##                      клетка, иначе герой остаётся на месте;
##   - удержание ЛКМ  — герой следует за курсором: цель обновляется не чаще
##                      HOLD_TICK и только при смещении курсора от цели
##                      больше HOLD_DIST (пересчёта каждый кадр нет);
##                      после отпускания — стоп сразу (короткий клик < CLICK_KEEP_MS
##                      доводит команду до конца);
##   - ЛКМ по врагу   — сближение по маршруту до дистанции удара и атака
##                      (прицел — на цель; удержание ЛКМ — серии ударов
##                      с темпом оружия; смерть/исчезновение цели отменяет
##                      погоню; клик по земле отменяет погоню тоже);
##   - ЛКМ по интерактиву — подойти на дистанцию взаимодействия USE_R
##                      и выполнить действие (действие — Callable сцены);
##   - Shift+ЛКМ      — удар/способность на месте, без движения (сцена).
##
## Движение остаётся ФИЗИЧЕСКИМ: HeroNav только выдаёт направление и цель,
## скорость и move_and_slide — в сцене; коллизии, скольжение вдоль стен
## и навигация врагов не трогаются.
##
## ШАГ 46 — гибрид: WASD и мышь работают ОДНОВРЕМЕННО, без переключения
## режимов; приоритет у последнего осмысленного действия игрока:
##   - нажатие WASD/джойстика немедленно снимает маршрут мыши и погоню;
##   - пока WASD удерживается — рулит WASD (направления в стабильных
##     координатах фиксированного ракурса: W всегда «вверх по экрану»);
##   - явный клик ЛКМ отбирает управление у WASD до следующего изменения
##     ручного ввода (новое нажатие или заметный поворот направления);
##   - отпускание WASD при удерживаемой ЛКМ на полу возобновляет
##     следование за курсором НОВОЙ командой (старый маршрут не
##     восстанавливается); без зажатой ЛКМ герой останавливается;
##   - движение мыши без клика WASD не отменяет и героя не вертит.
## Единый контроллер: steer() выдаёт итоговое мировое направление и для
## WASD, и для мыши — два обработчика скорость не перезаписывают.
## Диалог/сумка/смерть/полёт/этаж сбрасывают ОБЕ схемы (reset_all).
## Легаси-схема (_mouse_scheme=false) читает WASD сама, как прежде.
## Поля состояния живут на сцене (как _nav_astar у FoeNav): reset()
## вызывается при смене этажа, диалоге/сумке, смерти и полёте.
class_name HeroNav
extends RefCounted

const CLICK_KEEP_MS := 180   # столько мс нажатие считается «кликом», не удержанием
const HOLD_TICK := 0.12      # обновление цели при удержании — не чаще, сек
const HOLD_DIST := 12.0      # курсор сместился от цели сильнее — обновить цель, px
const CHASE_TICK := 0.35     # пересчёт пути до движущегося врага, сек
const CHASE_SLIP := 20.0     # враг ушёл от цели пути сильнее — пересчитать, px
const USE_R := 24.0          # дистанция взаимодействия (как у клавиши E), px
const HERO_R := 5.0          # радиус корпуса героя (коллайдер), px
const HERO_BODY_OFF := Vector2.ZERO  # коллайдер и origin совпадают с точкой ног
const STUCK_TICK := 0.5      # проверка «не застряли ли», сек
const STUCK_MIN_MOVE := 1.2  # меньше такого пути за тик при живой команде — пересчёт
const STUCK_CANCEL_TICKS := 4  # столько тиков без движения в «move» — отмена
const NUDGE_T := 0.3         # длительность дёрганого шага-сдвига при застревании, сек
const WP_DEADLINE := 0.5      # сек на путевую точку: ползём по фасаду в лоб —
                              # снимаем точку, следующая даст тангенциальный ход
const UNREACHABLE_S := 2.5   # цель всё ещё без пути столько — отменить команду
const ATTACK_STOP := 30.0    # база стоп-дистанции погони (STRIKE_RANGE + 2), px
const TIGHT_COST := 4.0      # вес «тесной» клетки у стен в A* героя (обход ниш)
const WASD_RETAKE_RAD := 0.39  # шаг 46: ~22.5° — заметная смена направления WASD
const JOY_DEAD := 0.15        # шаг 46: порог отклонения тач-джойстика (как в сцене)

# -------------------------------------------------- A* героя (двухуровневый)

static func hero_clear(host, pos: Vector2) -> bool:
        return FoeNav.clear_at(host, pos + HERO_BODY_OFF, HERO_R + 0.5)

## Свой A* для ГЕРОЯ: та же сетка, что у врагов, но с ВЕСОМ клеток —
## «тесные» (корпус r5 у центра клетки не помещается: стены-соседи
## смыкаются ромбами) дороже. Маршрут обходит ниши/фасады, где тело
## прижимается радиально и ползёт 0.006 px/кадр; в узком коридоре
## выбора нет — идём и тесным (там ход вдоль оси, скольжение легально).
## Перестраивается вместе с FoeNav.build (этаж/открытая дверь).
static func build(host) -> void:
        var dungeon_map: bool = host.get("_grid") != null \
                        and host.get("_dungeon_id") != null
        var w: int = DungeonBestiary.MAP_W if dungeon_map else WorldMap.MAP_W
        var h: int = DungeonBestiary.MAP_H if dungeon_map else WorldMap.MAP_H
        var astar := AStar2D.new()
        # ШАГ 60: ДВУХУРОВНЕВЫЙ граф. Прежний строгий отбор (тело r5.5
        # чисто в 8 точках вокруг центра клетки) вырезал клетки у любых
        # стен/колонн — на плотном декоре граф РВАЛСЯ, и клик-маршрут
        # спавн->лестницы не строился (замер: 16/30 этажей на карте 59;
        # на карте x3 — ещё чаще). Теперь:
        #   уровень A — полный hero_clear, вес 1 (простор) / TIGHT_COST
        #   (тесно, но тело r7.0 свободно);
        #   уровень B — тесный фолбэк: тело r3.9 чисто (запас 0.1 px
        #   до грани ромба — парные каналы ~11 px покрыты, одиночная
        #   клетка с вписанным радиусом 3.58 — нет), вес TIGHT_COST*3:
        #   A* проходит теснины только когда просторного пути нет.
        var fallback_r := 3.9
        for y in range(h):
                for x in range(w):
                        var t := Vector2i(x, y)
                        if not FoeNav.walkable(host, t):
                                continue
                        var center: Vector2 = FoeNav.tile_center(host, t)
                        var pid := FoeNav._id(t, w)
                        if hero_clear(host, center):
                                astar.add_point(pid, center)
                                var tight: bool = dungeon_map \
                                                and not FoeNav.clear_at(host, center, HERO_R + 2.0)
                                astar.set_point_weight_scale(pid,
                                                TIGHT_COST if tight else 1.0)
                        elif dungeon_map:
                                # ШАГ 60: уровень B — ЛЮБАЯ проходимая клетка:
                                # связность клик-маршрута важнее комфорта;
                                # вес TIGHT_COST*3 уводит маршруты в простор,
                                # а теснины остаются крайним случаем
                                astar.add_point(pid, center)
                                astar.set_point_weight_scale(pid, TIGHT_COST * 3.0)
        for y in range(h):
                for x in range(w):
                        var here := Vector2i(x, y)
                        var here_id := FoeNav._id(here, w)
                        if not astar.has_point(here_id):
                                continue
                        for off: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
                                var n: Vector2i = here + off
                                var nid := FoeNav._id(n, w)
                                if astar.has_point(nid) and _edge_passable(
                                                astar, here_id, nid, host, here, n):
                                        astar.connect_points(here_id, nid, true)
                        # диагональ без среза угла: оба ортогональных соседа проходимы
                        for off: Vector2i in [Vector2i(1, 1), Vector2i(1, -1)]:
                                var dd: Vector2i = here + off
                                var did := FoeNav._id(dd, w)
                                if astar.has_point(did) \
                                                and astar.has_point(FoeNav._id(Vector2i(here.x, dd.y), w)) \
                                                and astar.has_point(FoeNav._id(Vector2i(dd.x, here.y), w)) \
                                                and _edge_passable(
                                                astar, here_id, did, host, here, dd):
                                        astar.connect_points(here_id, did, true)
        host.set("_hero_astar", astar)

## ШАГ 60: правило ребра. Пара СОСЕДНИХ ПРОХОДИМЫХ клеток — канал ~11 px
## (осова дверей-пар, шаг 57): тело героя r5 проходит его скольжением.
## Если ОБЕ вершины тесного уровня B (вес TIGHT_COST*3) — середину не
## проверяем вовсе (проверка бочки/тесноты у середины РЕЗАЛА граф пополам
## на 15 из 30 этажей). Для уровня A середина чиста как раньше — простор
## предпочитается и маршрутом, и геометрией ребра.
static func _edge_passable(astar: AStar2D, a_id: int, b_id: int,
                host, a: Vector2i, b: Vector2i) -> bool:
        var wsb := TIGHT_COST * 3.0
        if astar.get_point_weight_scale(a_id) >= wsb \
                        and astar.get_point_weight_scale(b_id) >= wsb:
                return true   # обе вершины уровня B — канал пары
        return _mid_passable(host, FoeNav.tile_center(host, a).lerp(
                        FoeNav.tile_center(host, b), 0.5))

## ШАГ 60: середина ребра проходна, если чиста полным hero_clear (как
## раньше) ИЛИ тесным фолбэком r3.9 (парные каналы ~11 px) — иначе рёбра
## уровня B вообще не строились, и фолбэк-вершины повисали изолированными.
static func _mid_passable(host, mid: Vector2) -> bool:
        if hero_clear(host, mid):
                return true
        return FoeNav.clear_at(host, mid, 3.9)

## Путь по графу ГЕРОЯ (весённый A*; геометрия проходов — как у врагов).
## Пустой путь — цели нет. Последняя точка — сама to (герой — не центр клетки).
static func find_path(host, from: Vector2, to: Vector2) -> Array:
        var astar: AStar2D = host.get("_hero_astar")
        if astar == null:
                build(host)
                astar = host.get("_hero_astar")
                if astar == null:
                        return []
        var w: int = host.get("_nav_w")
        var start := _nearest_hero_cell(host, FoeNav.tile_of(host, from))
        var goal := _nearest_hero_cell(host, FoeNav.tile_of(host, to))
        if start.x < 0 or goal.x < 0:
                return []
        var ids := astar.get_id_path(FoeNav._id(start, w), FoeNav._id(goal, w))
        if ids.is_empty():
                return []
        var path: Array = []
        for i in ids:
                path.append(FoeNav.tile_center(host, FoeNav._tid(int(i), w)))
        path.append(to)
        return path

static func _nearest_hero_cell(host, tile: Vector2i) -> Vector2i:
        var astar: AStar2D = host.get("_hero_astar")
        if astar == null:
                return Vector2i(-1, -1)
        var w: int = host.get("_nav_w")
        for r in range(0, 6):
                for dy in range(-r, r + 1):
                        for dx in range(-r, r + 1):
                                if r > 0 and absi(dx) != r and absi(dy) != r:
                                        continue
                                var t := tile + Vector2i(dx, dy)
                                if astar.has_point(FoeNav._id(t, w)):
                                        return t
        return Vector2i(-1, -1)

## Снять команду мыши, СОХРАВИВ флаг удержания ЛКМ (шаг 46: WASD отбирает
## управление, но физически зажатая кнопка продолжает учитываться — при
## отпускании клавиш следование возобновится новой командой).
static func cancel(host) -> void:
        host._cmd_mode = ""
        host._cmd_path = []
        host._cmd_goal = Vector2.INF
        host._cmd_foe = {}
        host._cmd_use = {}
        host._cmd_foe_t = 0.0
        host._cmd_foe_hit = false
        host._cmd_unreach_t = 0.0
        host._cmd_stuck_cycles = 0
        host._cmd_nudge_t = 0.0
        host._cmd_nudge_dir = Vector2.ZERO
        host._cmd_wp_t = 0.0
        host._cmd_wp_last = Vector2.INF
        host._cmd_hold_t = 0.0
        host._chase_aim = Vector2.INF

## Полный сброс ОБЕИХ схем (шаг 46): маршрут мыши И ручной ввод гаснут
## вместе; клавиши придётся нажать заново (диалог/сумка/смерть/полёт/этаж).
## Маска клавиш синхронизируется, чтобы нажатие «сквозь» UI не ожило
## после закрытия окна.
static func reset_all(host) -> void:
        reset(host)
        host._wasd_active = false
        host._wasd_snapshot = Vector2.INF
        host._wasd_prev_mask = _wasd_mask(host)

## Сбросить команду (этаж/диалог/сумка/смерть/полёт/новая команда).
static func reset(host) -> void:
        host._cmd_mode = ""
        host._cmd_path = []
        host._cmd_goal = Vector2.INF
        host._cmd_foe = {}
        host._cmd_use = {}
        host._cmd_foe_t = 0.0
        host._cmd_foe_hit = false
        host._cmd_hold = false
        host._cmd_hold_t = 0.0
        host._cmd_hold_goal = Vector2.INF
        host._cmd_unreach_t = 0.0
        host._cmd_stuck_t = 0.0
        host._cmd_stuck_pos = Vector2.INF
        host._cmd_stuck_cycles = 0
        host._cmd_nudge_t = 0.0
        host._cmd_nudge_dir = Vector2.ZERO
        host._cmd_wp_t = 0.0
        host._cmd_wp_last = Vector2.INF
        host._chase_aim = Vector2.INF

## Нажатие ЛКМ (запоминаем время — «клик» или «удержание»).
static func press(host) -> void:
        host._cmd_hold = true
        host._cmd_hold_t = 0.0
        host._cmd_hold_goal = host._cmd_goal
        host._cmd_press_ms = Time.get_ticks_msec()

## Отпускание ЛКМ: короткий клик — команда живёт (доведёт до точки /
## добежит и ударит), долгое удержание — стоп сразу (как в Diablo 2).
## Отпускание БЕЗ активного удержания (клик начат на HUD и протянут
## в мир) — пусто: чужую команду не снимает и не запускает.
static func release(host) -> void:
        if not host._cmd_hold:
                return
        host._cmd_hold = false
        var held_ms := Time.get_ticks_msec() - int(host._cmd_press_ms)
        if held_ms > CLICK_KEEP_MS:
                reset(host)

## Команда «добежать до точки мира» (клик по полу). Возвращает true, если
## команда принята. Точка на стене/пустоте заменяется ближайшей ДОСТИЖИМОЙ
## клеткой (спираль вокруг точки); недостижимо — герой остаётся на месте.
static func cmd_ground(host, world_pos: Vector2, marker := true) -> bool:
        if host.player == null or not world_pos.is_finite():
                return false
        var path := _reachable_path(host, host.player.position, world_pos)
        if path.is_empty():
                return false
        _mouse_priority(host)   # шаг 46: явный клик важнее WASD-ручного ввода
        host._cmd_mode = "move"
        host._cmd_foe = {}
        host._cmd_use = {}
        host._cmd_foe_hit = false
        host._cmd_unreach_t = 0.0
        host._cmd_path = path
        host._cmd_goal = path[path.size() - 1]
        host._cmd_hold_goal = host._cmd_goal
        if marker:
                host._spawn_click_marker(host._cmd_goal)
        return true

## Команда «добежать и атаковать врага» (клик по врагу).
static func cmd_foe(host, foe: Dictionary) -> void:
        _mouse_priority(host)   # шаг 46: новый клик по врагу — снова сближение
        host._cmd_mode = "foe"
        host._cmd_foe = foe
        host._cmd_foe_t = 0.0
        host._cmd_foe_hit = false
        host._cmd_unreach_t = 0.0
        host._cmd_path = []
        host._cmd_goal = Vector2.INF
        host._cmd_use = {}
        host._spawn_click_marker((foe["node"] as Node2D).position)

## Команда «подойти и использовать» (клик по интерактиву издалека).
## call — подготовленный Callable сцены (сундук/лестница/дверь/реквизит).
## Недостижимый объект не вызывает бесконечного преследования.
static func cmd_use(host, use_call: Callable, pos: Vector2) -> bool:
        if host.player == null or not pos.is_finite():
                return false
        var path := _reachable_path(host, host.player.position, pos)
        if path.is_empty():
                reset(host)
                return false
        _mouse_priority(host)   # шаг 46: клик по интерактиву важнее WASD
        host._cmd_mode = "use"
        host._cmd_foe = {}
        host._cmd_foe_hit = false
        host._cmd_unreach_t = 0.0
        host._cmd_use = {"call": use_call, "pos": pos}
        host._cmd_path = path
        host._cmd_goal = path[path.size() - 1]
        host._spawn_click_marker(pos)
        return true

## Клик по интерактиву: рядом — выполнить действие сразу, издалека —
## подойти на USE_R и выполнить (единая логика для клика и физпикинга).
static func try_use_near(host, use_call: Callable, pos: Vector2) -> void:
        if host.player != null and host.player.position.distance_to(pos) <= USE_R:
                use_call.call()
        else:
                cmd_use(host, use_call, pos)

## Главный тик (каждый физический кадр из _physics_process сцены):
## возвращает направление движения (нормализованный вектор мира) или
## ZERO, если стоять. Здесь же — следование за курсором при удержании,
## пересчёт пути до движущегося врага, автостоп у цели и автоатака.
static func steer(host, delta: float) -> Vector2:
        # страховка потери фокуса: кнопка уже не зажата — «отпустили».
        # В headless-тестах маски мыши нет — удержание управляется явно.
        if host._cmd_hold and not _host_is_test(host) \
                        and not (Input.get_mouse_button_mask()
                                & MOUSE_BUTTON_MASK_LEFT):
                host._cmd_hold = false
        # ШАГ 46: ручной ввод (WASD/джойстик) против мыши — приоритет у
        # последнего осмысленного действия. Пока рулит WASD, маршрут мыши
        # не исполняется и не пересчитывается (он снят при взятии управления).
        var wv := wasd_vector(host)
        if _wasd_update(host, wv):
                return _wasd_dir(host, wv)
        _reset_stuck(host, delta)
        # ШАГ 45: тело прижато к нише между ромбами стен (4 симметричных
        # контакта, нулевой ход) — короткий шаг ПЕРПЕНДИКУЛЯРНО маршруту
        # дает move_and_slide тангенциальную составляющую и сползание с ниши
        if float(host._cmd_nudge_t) > 0.0:
                host._cmd_nudge_t = float(host._cmd_nudge_t) - delta
                if String(host._cmd_mode) == "move":
                        return host._cmd_nudge_dir
        match String(host._cmd_mode):
                "move":
                        return _steer_move(host, delta)
                "foe":
                        return _steer_foe(host, delta)
                "use":
                        return _steer_use(host)
        return Vector2.ZERO

# ------------------------------------------------ ручной ввод WASD (шаг 46)

## Сырой вектор ручного ввода в ЭКРАННЫХ осях (W=(0,-1), D=(1,0), ...):
## клавиши WASD + тач-джойстик; диагональ нормализована Input.get_vector,
## длина <= 1. Курсор мыши и разрешение экрана на него не влияют.
static func wasd_vector(host) -> Vector2:
        var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
        var joy: Vector2 = host._joystick_output()
        if joy.length() > JOY_DEAD:
                v = (v + joy).limit_length(1.0)
        return v

## Маска удерживаемых клавиш направления (+16 — джойстик отклонён):
## по ней ловится НОВОЕ нажатие между кадрами (не зависит от FPS).
static func _wasd_mask(host) -> int:
        var mask := 0
        if Input.is_action_pressed("move_left"):
                mask |= 1
        if Input.is_action_pressed("move_right"):
                mask |= 2
        if Input.is_action_pressed("move_up"):
                mask |= 4
        if Input.is_action_pressed("move_down"):
                mask |= 8
        if host._joystick_output().length() > JOY_DEAD:
                mask |= 16
        return mask

## Правила приоритета (шаг 46). Возвращает true, если сейчас рулит
## ручной ввод WASD/джойстика; false — рулит мышь (или никто).
static func _wasd_update(host, wv: Vector2) -> bool:
        var mask := _wasd_mask(host)
        var newly: int = mask & ~int(host._wasd_prev_mask)
        host._wasd_prev_mask = mask
        var held := wv.length() > 0.05
        if held and not bool(host._wasd_active):
                # клавиши удерживаются, но НЕ рулят: управление вернут новое
                # нажатие ИЛИ заметная смена направления — после явного клика
                # мышь приоритетна до следующего изменения WASD-ввода
                var snap: Vector2 = host._wasd_snapshot
                var significant: bool = snap.is_finite() \
                        and absf(angle_difference(wv.angle(),
                                snap.angle())) > WASD_RETAKE_RAD
                if newly != 0 or significant:
                        _wasd_take(host)
        elif not held and bool(host._wasd_active):
                _wasd_release(host)
        return bool(host._wasd_active)

## WASD берёт штурвал: маршрут/погоня мыши снимаются НЕМЕДЛЕННО (старый
## маршрут после ручного движения не восстанавливается никогда).
static func _wasd_take(host) -> void:
        cancel(host)
        host._wasd_active = true
        host._wasd_snapshot = Vector2.INF

## Отпускание WASD: без мыши — герой останавливается; если ЛКМ ещё
## удерживается на полу — следование за курсором возобновляется НОВОЙ
## командой от текущего положения (враг/интерактив под курсором погоню
## не возобновляет — нужен новый явный клик).
static func _wasd_release(host) -> void:
        host._wasd_active = false
        host._wasd_snapshot = Vector2.INF
        if not bool(host._cmd_hold):
                return
        var m: Vector2 = host._mouse_world()
        if not m.is_finite():
                return
        if host.has_method("_foe_click_at") \
                        and not (host._foe_click_at(m) as Dictionary).is_empty():
                return
        if host.has_method("_interactive_click_at") \
                        and not (host._interactive_click_at(m) as Dictionary).is_empty():
                return
        cmd_ground(host, m, false)

## Направление бега в МИРЕ: стабильные оси фиксированного ракурса —
## W всегда «вверх по экрану», без зависимости от FPS/разрешения.
static func _wasd_dir(host, wv: Vector2) -> Vector2:
        return host._screen_dir_to_world(wv.limit_length(1.0))

## Явный клик мыши получил приоритет: если клавиши/стик сейчас удерживаются,
## WASD уступает ДО следующего изменения ручного ввода (новое нажатие или
## заметный поворот направления вернут управление клавишам — _wasd_update).
static func _mouse_priority(host) -> void:
        if not bool(host._wasd_active):
                return
        var v := wasd_vector(host)
        host._wasd_active = false
        host._wasd_snapshot = v if v.length() > 0.05 else Vector2.INF

## Признак тестового прогона (тот же критерий, что Game.under_test):
## предки сцены лежат в res://tests/.
static func _host_is_test(host) -> bool:
        var node: Node = host as Node
        while node != null:
                var scr: Script = node.get_script()
                if scr != null and String(scr.resource_path).begins_with("res://tests/"):
                        return true
                node = node.get_parent()
        return false

# ------------------------------------------------------------ режим «движение»

static func _steer_move(host, delta: float) -> Vector2:
        if host._cmd_hold:
                _hold_follow(host, delta)
        _wp_deadline(host, delta)
        var dir := _follow(host)
        if host._cmd_path.is_empty():
                reset(host)   # приехали до конца — команда исполнена
                return Vector2.ZERO
        return dir

## Дедлайн путевой точки (только «move»): точка у фасада, тело прижато
## радиально — ползём 0.006 px/кадр. Полсекунды без достижения — точка
## снимается, следующая ведёт под другим углом (тангенциальный съезд).
## Финальная точка дедлайна не имеет: дистанция команды может быть любой.
static func _wp_deadline(host, delta: float) -> void:
        var path: Array = host._cmd_path
        if path.is_empty():
                host._cmd_wp_t = 0.0
                host._cmd_wp_last = Vector2.INF
                return
        if path.size() == 1:
                # Финальная точка не имеет времени на «прибытие»: расстояние
                # может быть любым. Застревание обрабатывает _reset_stuck.
                host._cmd_wp_last = path[0]
                host._cmd_wp_t = 0.0
                return
        var wp0: Vector2 = path[0]
        if wp0 != host._cmd_wp_last:
                host._cmd_wp_last = wp0
                host._cmd_wp_t = 0.0
                return
        host._cmd_wp_t = float(host._cmd_wp_t) + delta
        if host._cmd_wp_t > WP_DEADLINE:
                path.remove_at(0)
                host._cmd_wp_t = 0.0
                host._cmd_wp_last = Vector2.INF if path.is_empty() else path[0]

## Удержание ЛКМ: курсор ведёт героя. Обновление цели — только при
## смещении курсора от последней цели больше HOLD_DIST и не чаще HOLD_TICK.
static func _hold_follow(host, delta: float) -> void:
        host._cmd_hold_t = float(host._cmd_hold_t) - delta
        if host._cmd_hold_t > 0.0:
                return
        host._cmd_hold_t = HOLD_TICK
        var m: Vector2 = host._mouse_world()
        if not m.is_finite():
                return
        if not host._cmd_goal.is_finite() or m.distance_to(host._cmd_goal) > HOLD_DIST:
                if not cmd_ground(host, m, false):
                        reset(host)

static func _steer_foe(host, delta: float) -> Vector2:
        var foe: Dictionary = host._cmd_foe
        if foe.is_empty() or bool(foe.get("dead", false)) \
                        or bool(foe.get("thrown", false)) \
                        or not is_instance_valid(foe.get("node") as Node):
                reset(host)   # цель умерла/исчезла — погоня отменена
                return Vector2.ZERO
        var fnode: Node2D = foe["node"]
        var dist: float = host.player.position.distance_to(fnode.position)
        host._chase_aim = fnode.position   # прицел и разворот куклы — на цель
        if dist <= ATTACK_STOP:
                # дистанция атаки: стоим и бьём с темпом оружия (кулдаун — в _strike)
                if float(host._strike_cd) <= 0.0:
                        host._strike()
                        host._cmd_foe_hit = true
                # клик (удержание уже отпущено) — после первого удара погоне конец;
                # при удержании ЛКМ — серии ударов, пока цель жива и рядом
                if not host._cmd_hold and bool(host._cmd_foe_hit):
                        reset(host)
                return Vector2.ZERO
        # далеко: подбегаем по маршруту, путь — не каждый кадр
        host._cmd_foe_t = float(host._cmd_foe_t) - delta
        var slipped: bool = host._cmd_goal.is_finite() \
                        and host._cmd_goal.distance_to(fnode.position) > CHASE_SLIP
        if float(host._cmd_foe_t) <= 0.0 or slipped or host._cmd_path.is_empty():
                host._cmd_path = find_path(host, host.player.position,
                        fnode.position)
                host._cmd_goal = fnode.position if host._cmd_path.is_empty() \
                        else host._cmd_path[host._cmd_path.size() - 1]
                host._cmd_foe_t = CHASE_TICK
        if host._cmd_path.is_empty():
                host._cmd_unreach_t = float(host._cmd_unreach_t) + delta
                if host._cmd_unreach_t >= UNREACHABLE_S:
                        reset(host)   # враг недостижим (за стеной без прохода) — отбой
                return Vector2.ZERO
        host._cmd_unreach_t = 0.0
        var dir := _follow(host)
        if host._cmd_path.is_empty():
                reset(host)   # путь кончился, а дистанция не набралась — приехали
        return return_zero_if_dead(host, dir)

# --------------------------------------------------------- режим «использовать»

static func _steer_use(host) -> Vector2:
        var rec: Dictionary = host._cmd_use
        if rec.is_empty() or host.player == null:
                reset(host)
                return Vector2.ZERO
        var pos: Vector2 = rec["pos"]
        var use_call: Callable = rec["call"]
        if host.player.position.distance_to(pos) <= USE_R:
                reset(host)        # команда снята ДО действия (этаж/лут меняют сцену)
                use_call.call()
                return Vector2.ZERO
        var dir := _follow(host)
        if host._cmd_path.is_empty():
                # путь кончился, но до объекта не дошли (его сдвинули/открыли дверь)
                var again := cmd_use(host, use_call, pos)
                if not again:
                        return Vector2.ZERO
                dir = _follow(host)
        return dir

# ------------------------------------------------------- общее следование пути

## Направление к очередной путевой точке; пройденные точки снимаются
## (допуск WAYPOINT_EPS — герой не крутится вокруг конечной точки).
static func _follow(host) -> Vector2:
        var path: Array = host._cmd_path
        if path.is_empty():
                return Vector2.ZERO
        var pos: Vector2 = host.player.position
        # Безопасный lookahead: не возвращаемся к центру клетки, если
        # следующая точка достижима прямым физически чистым отрезком.
        while path.size() > 1 and _line_clear_body(host, pos, path[1]):
                path.remove_at(0)
        var wp: Vector2 = path[0]
        var to := wp - pos
        var guard := 0
        while to.length() <= FoeNav.WAYPOINT_EPS and guard < 64:
                guard += 1
                path.remove_at(0)
                if path.is_empty():
                        return Vector2.ZERO
                wp = path[0]
                to = wp - pos
        if to.length() < 0.001:
                return Vector2.ZERO
        return to.normalized()

static func _line_clear_body(host, from: Vector2, to: Vector2) -> bool:
        var distance := from.distance_to(to)
        var steps := maxi(1, int(ceil(distance / 2.0)))
        for i in range(1, steps + 1):
                if not hero_clear(host, from.lerp(to, float(i) / steps)):
                        return false
        return true

## Контроль застревания: при живой команде и почти нулевом продвижении
## путь пересчитывается (обход), без телепортов.
static func _reset_stuck(host, delta: float) -> void:
        host._cmd_stuck_t = float(host._cmd_stuck_t) - delta
        if host._cmd_stuck_t > 0.0:
                return
        host._cmd_stuck_t = STUCK_TICK
        var pos: Vector2 = host.player.position
        var last: Vector2 = host._cmd_stuck_pos
        host._cmd_stuck_pos = pos
        if not last.is_finite() or host._cmd_path.is_empty() \
                        or String(host._cmd_mode).is_empty():
                host._cmd_stuck_cycles = 0
                return
        if last.distance_to(pos) < STUCK_MIN_MOVE:
                host._cmd_stuck_cycles = int(host._cmd_stuck_cycles) + 1
                # погоня/подход к интерактиву «стоит» у цели законно (бьём/
                # открываем); движение к ТОЧКЕ пола, замершее на 4 тика — отмена
                if String(host._cmd_mode) == "move":
                        if host._cmd_stuck_cycles >= STUCK_CANCEL_TICKS:
                                reset(host)   # прижало к углу без движения — стоп
                                return
                        # дёрганый сдвиг вбок: физически выскользнуть из ниши
                        var route: Vector2 = host._cmd_goal - pos
                        if route.length() < 1.0:
                                route = Vector2(1.0, 0.0)
                        host._cmd_nudge_sign = -int(host._cmd_nudge_sign)
                        host._cmd_nudge_dir = route.normalized().rotated(
                                PI * 0.5 * float(host._cmd_nudge_sign))
                        host._cmd_nudge_t = NUDGE_T
                var goal: Vector2 = host._cmd_goal
                if String(host._cmd_mode) == "foe" and not host._cmd_foe.is_empty():
                        goal = (host._cmd_foe["node"] as Node2D).position
                host._cmd_path = find_path(host, pos, goal)
                host._cmd_foe_t = CHASE_TICK
        else:
                host._cmd_stuck_cycles = 0

## Вспомогательное: жив ли ещё герой (после действия сцены мог смениться).
static func return_zero_if_dead(host, dir: Vector2) -> Vector2:
        if host.player == null:
                return Vector2.ZERO
        return dir

# ------------------------------------------------------- геометрия достижимости

## Путь до точки; точка на стене/в пустоте — ближайшая ДОСТИЖИМАЯ клетка
## (спираль 1..5 вокруг точки). Пустой путь — ехать некуда.
static func _reachable_path(host, from: Vector2, to: Vector2) -> Array:
        if to.is_finite() and hero_clear(host, to):
                var direct := find_path(host, from, to)
                if not direct.is_empty():
                        return direct
        var t0 := FoeNav.tile_of(host, to)
        for r in range(1, 6):
                for dy in range(-r, r + 1):
                        for dx in range(-r, r + 1):
                                if absi(dx) != r and absi(dy) != r:
                                        continue
                                var t := t0 + Vector2i(dx, dy)
                                if not FoeNav.walkable(host, t):
                                        continue
                                var c := FoeNav.tile_center(host, t)
                                if not hero_clear(host, c):
                                        continue
                                var p := find_path(host, from, c)
                                if not p.is_empty():
                                        return p
        return []
