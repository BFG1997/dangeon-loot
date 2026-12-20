## FoeNav — навигация врагов по сетке тайлов (шаг 39).
##
## В проекте нет NavigationAgent2D/разметки: движение врагов всегда было
## прямолинейным с проверкой стен (move_foe), из-за чего враги упирались
## в стены и застревали в углах. Компонент строит A* (Godot AStar2D) по
## ТОЙ ЖЕ сетке тайлов, что порождает коллизии уровня:
##  - данж: d._grid + DungeonBestiary.SOLID, ромбы изометрии через
##    d._tile_at / d.iso_pos (клетка<->мир);
##  - мир (хаб): WorldMap.MAP + WorldMap.SOLID_TILES, клетка 16 px.
## Враги ОБХОДЯТ стены, а не проходят сквозь них: коллизии не трогаем,
## слои physics не меняем, телепортов нет.
##
## Кэш графа живёт на сцене: host._nav_astar/_nav_w/_nav_h; при смене
## этажа или открытии запертой двери сцена перезаписывает _grid и зовёт
## FoeNav.build(host) заново. Следование по пути, восстановление после
## застревания и лёгкое разделение врагов — в FoeAi (move_towards).
class_name FoeNav
extends RefCounted

const DIAG_OK := true          # разрешаем диагонали (с запретом среза угла)
const WAYPOINT_EPS := 7.0      # «дошёл до путевой точки», px
const REPATH_TICK := 0.45     # период пересчёта пути врага, сек
const REPATH_SLIP := 24.0     # цель ушла от цели пути — пересчитать, px
## ШАГ 58: цель НЕДОСТИЖИМА (за стеной/запертой дверью) — пустой путь
## перепроверяется не чаще раза в NO_PATH_RETRY секунд, а не каждый кадр:
## враг не «пилит» A* ежекадрово и не дрожит у препятствия. Открытие
## двери сбрасывает таймер (notify_nav_changed) — путь ищется сразу.
const NO_PATH_RETRY := 0.7
## ШАГ 58: счётчик вызовов find_path — приёмочные тесты проверяют,
## что недостижимая цель не запускает поиск каждый кадр.
static var DEBUG_FIND_CALLS := 0

## Шаг 42: «тело» движущейся точки. Позиция ноды — точка ног; у врага есть
## visible-корпус (спрайт/кукла ~11 px в ширину), поэтому центр не должен
## подходить к твёрдой клетке вплотную: корпус не «въезжает» в фасад стены.
## Радиус 3 px: половина высоты изо-ромба — 4 px, поэтому точки на 4 px от
## центра попадают ровно на КРОМКУ клетки и «съедают» тайлы у стен (враг
## не мог встать в центр клетки рядом со стеной). 3 px оставляют запас.
const BODY_R := 3.0
## Подвыборка шага (px): крупный delta физического кадра не перепрыгивает
## тонкую стену — точка всегда проверяется каждые SUBSTEP пикселей пути.
const SUBSTEP := 3.0

## ШАГ 58: точка «свободна телом» — центр и восемь точек круга радиуса r
## лежат на проходимых клетках (не только центр, как раньше). Клетка с
## ТВЁРДЫМ реквизитом (бочка/ящик/кристалл: StaticBody2D на сцене) для
## тела закрыта так же, как стена — враг не стоит внутри бочки.
static func clear_at(host, pos: Vector2, r: float = BODY_R) -> bool:
    if host._tile_is_solid(pos) or _prop_solid(host, pos):
        return false
    for off in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r),
            Vector2(r * 0.7, r * 0.7), Vector2(-r * 0.7, r * 0.7),
            Vector2(r * 0.7, -r * 0.7), Vector2(-r * 0.7, -r * 0.7)]:
        if host._tile_is_solid(pos + off) or _prop_solid(host, pos + off):
            return false
    return true

## ШАГ 58: клетка занята твёрдым реквизитом (только данж; в мире-хабе
## словаря _prop_cells нет — get() вернёт null, метод честно скажет «нет»).
static func _prop_solid(host, pos: Vector2) -> bool:
    var props: Variant = host.get("_prop_cells")
    if props == null or (props as Dictionary).is_empty():
        return false
    return (props as Dictionary).has(tile_of(host, pos))

## Шаг 42: движение СО СКОЛЬЖЕНИЕМ ВОЛЬ СТЕН и подвыборкой пути.
## Ось X и ось Y шагают отдельно (как раньше), но каждая — порциями
## <= SUBSTEP с проверкой «тела»; заблокированная ось просто останавливается,
## вторая продолжает — враг скользит вдоль фасада, а не пропадает в стене.
## dirv — направление (нормализуется), dist — длина пути за тик, px.
## Возвращает фактический вектор перемещения (для гашения импульса).
static func slide_move(host, node: Node2D, dirv: Vector2, dist: float,
        r: float = BODY_R) -> Vector2:
    if dirv == Vector2.ZERO or dist <= 0.0:
        return Vector2.ZERO
    var dirn := dirv.normalized()
    var moved := Vector2.ZERO
    for a in range(2):
        var comp: float = dirn.x if a == 0 else dirn.y
        if absf(comp) <= 0.0005:
            continue
        var dir_axis := Vector2(signf(comp), 0.0) if a == 0 \
            else Vector2(0.0, signf(comp))
        var left := absf(comp) * dist
        while left > 0.001:
            var step := minf(SUBSTEP, left)
            var target: Vector2 = node.position + dir_axis * step
            if clear_at(host, target, r):
                node.position = target
                moved += dir_axis * step
                left -= step
            else:
                break   # стена по этой оси: остановились, скользим другой
    return moved

## Шаг 42: валидная точка появления/приземления: тело целиком на полу.
## Спираль поиска вокруг желаемой позиции (без постоянного парения).
static func free_spot_near(host, pos: Vector2, r: float = BODY_R) -> Vector2:
    if clear_at(host, pos, r):
        return pos
    var t0 := tile_of(host, pos)
    for ring in range(1, 6):
        for dy in range(-ring, ring + 1):
            for dx in range(-ring, ring + 1):
                if absi(dx) != ring and absi(dy) != ring:
                    continue
                var t := t0 + Vector2i(dx, dy)
                var p := tile_center(host, t)
                if clear_at(host, p + Vector2(0, 2), r):
                    return p + Vector2(0, 2)
    return Vector2.INF

## Точка решётки по мировой позиции (данж: ромб изометрии; мир: 16 px).
static func tile_of(host, pos: Vector2) -> Vector2i:
    if host.has_method("_tile_at"):
        return host._tile_at(pos)
    return Vector2i(floori(pos.x / float(WorldMap.TILE_SIZE)),
        floori(pos.y / float(WorldMap.TILE_SIZE)))

## Центр клетки в мировых координатах (данж: центр ромба; мир: центр 16px).
static func tile_center(host, t: Vector2i) -> Vector2:
    if host.has_method("iso_pos"):
        return host.iso_pos(Vector2(t))
    return Vector2(float(t.x * 16 + 8), float(t.y * 16 + 8))

## Проходима ли клетка (та же геометрия, что у _tile_is_solid).
## ШАГ 58: props_block — клетка с твёрдым реквизитом (бочка/ящик/
## кристалл/жаровня/трон: у них на сцене StaticBody2D) для навигации
## закрыта, как стена. Сундуки ПРОХОДИМЫ по дизайну (шаг 35) и не
## попадают в _prop_cells. Связность гарантирована отдельно:
## props_connectivity_ok() при сборке этажа.
static func walkable(host, t: Vector2i, props_block: bool = true) -> bool:
    if t.x < 0 or t.y < 0:
        return false
    var grid: Variant = host.get("_grid")
    if grid != null and host.get("_dungeon_id") != null:
        if t.y >= DungeonBestiary.MAP_H or t.x >= DungeonBestiary.MAP_W:
            return false
        if DungeonBestiary.SOLID.contains(String(grid[t.y][t.x])):
            return false
        if props_block:
            var props: Variant = host.get("_prop_cells")
            if props != null and (props as Dictionary).has(t):
                return false
        return true
    if t.y >= WorldMap.MAP_H or t.x >= WorldMap.MAP_W:
        return false
    return not WorldMap.SOLID_TILES.contains(String(WorldMap.MAP[t.y][t.x]))

## Построить A* по текущей сетке сцены. Вызывается при сборке этажа/мира
## и после открытия запертой двери (геометрия проходов изменилась).
static func build(host) -> void:
    var w: int = DungeonBestiary.MAP_W
    var h: int = DungeonBestiary.MAP_H
    if host.get("_grid") == null or host.get("_dungeon_id") == null:
        w = WorldMap.MAP_W
        h = WorldMap.MAP_H
    var astar := AStar2D.new()
    for y in range(h):
        for x in range(w):
            if walkable(host, Vector2i(x, y)):
                var t := Vector2i(x, y)
                astar.add_point(_id(t, w), tile_center(host, t))
    for y in range(h):
        for x in range(w):
            if not walkable(host, Vector2i(x, y)):
                continue
            var here := Vector2i(x, y)
            for off: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
                var n: Vector2i = here + off
                if walkable(host, n):
                    astar.connect_points(_id(here, w), _id(n, w), true)
            if not DIAG_OK:
                continue
            # диагональ без среза угла: оба ортогональных соседа проходимы
            for off: Vector2i in [Vector2i(1, 1), Vector2i(1, -1)]:
                var dd: Vector2i = here + off
                if walkable(host, dd) and walkable(host, Vector2i(here.x, dd.y)) \
                        and walkable(host, Vector2i(dd.x, here.y)):
                    astar.connect_points(_id(here, w), _id(dd, w), true)
    host.set("_nav_astar", astar)
    host.set("_nav_w", w)
    host.set("_nav_h", h)


## ШАГ 48: ТОЧЕЧНОЕ обновление навигации — клетка стала проходимой
## (дверь открылась). Добавляем точку и связываем с соседями в ОБЕИХ
## графах (врагов и героя) БЕЗ полной перестройки уровня. Безопасно
## при повторном вызове: точка уже есть — связи не дублируются
## (connect_points с bidirectional=true идемпотентен по паре).
## doorway (шаг 54/57): клетка — сам дверной ПРОЁМ: в графе ГЕРОЯ она
## добавляется как подтверждённый физический проход (вес 1, БЕЗ проверки
## «тесного тела» — створки уже ушли, герой сюда проходит). Прочие клетки
## (соседи 3×3 вокруг проёма) добавляются как обычно: с проверкой тесноты.
static func open_cell(host, t: Vector2i, doorway := false) -> void:
    if not walkable(host, t):
        return
    var w: int = host.get("_nav_w")
    var astar: AStar2D = host.get("_nav_astar")
    if astar != null and not astar.has_point(_id(t, w)):
        astar.add_point(_id(t, w), tile_center(host, t))
        _link_neighbors(astar, host, t, w)
    var hero: AStar2D = host.get("_hero_astar")
    if hero != null and not hero.has_point(_id(t, w)):
        hero.add_point(_id(t, w), tile_center(host, t))
        var tight: bool = not doorway and host.get("_dungeon_id") != null \
                        and not clear_at(host, tile_center(host, t), HeroNav.HERO_R)
        hero.set_point_weight_scale(_id(t, w),
                HeroNav.TIGHT_COST if tight else 1.0)
        _link_neighbors(hero, host, t, w)

## Связать точку t с проходимыми соседями (те же правила, что в build:
## диагонали без среза угла — оба ортогональных соседа проходимы).
static func _link_neighbors(astar: AStar2D, host, t: Vector2i, w: int) -> void:
    var id := _id(t, w)
    for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
        var n: Vector2i = t + off
        if walkable(host, n) and astar.has_point(_id(n, w)):
            astar.connect_points(id, _id(n, w), true)
    if not DIAG_OK:
        return
    for off in [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
        var d: Vector2i = t + off
        if walkable(host, d) and astar.has_point(_id(d, w)) \
                        and walkable(host, Vector2i(t.x, d.y)) \
                        and walkable(host, Vector2i(d.x, t.y)):
            astar.connect_points(id, _id(d, w), true)
static func _id(t: Vector2i, w: int) -> int:
    return t.y * w + t.x

static func _tid(i: int, w: int) -> Vector2i:
    return Vector2i(i % w, int(i) / w)

## Ближайшая проходимая клетка к данной (спираль до радиуса 4).
static func nearest_walkable(host, t: Vector2i) -> Vector2i:
    if walkable(host, t):
        return t
    var w: int = host.get("_nav_w")
    for r in range(1, 5):
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if absi(dx) != r and absi(dy) != r:
                    continue
                var n := t + Vector2i(dx, dy)
                if walkable(host, n):
                    return n
    return Vector2i(-1, -1)

## Путь от from до to ПО СЕТКЕ (обход стен): мировые точки-путепункты.
## Пустой путь — цели нет (непроходима/недостижима). ШАГ 58: последняя
## точка — сама цель to — добавляется ТОЛЬКО если её клетка проходима
## (и не занята реквизитом): раньше точка в стене/на бочке порождала
## финальный сегмент «в упор к фасаду», и враг дрожал у стены, не
## дотягиваясь до последнего путепункта. Непроходимая цель — путь
## честно заканчивается центром ближайшей проходимой клетки
## (nearest_walkable выше уже это гарантирует).
static func find_path(host, from: Vector2, to: Vector2) -> Array:
    DEBUG_FIND_CALLS += 1
    var astar: AStar2D = host.get("_nav_astar")
    if astar == null:
        FoeNav.build(host)
        astar = host.get("_nav_astar")
        if astar == null:
            return []
    var w: int = host.get("_nav_w")
    var start := nearest_walkable(host, tile_of(host, from))
    var goal := nearest_walkable(host, tile_of(host, to))
    if start.x < 0 or goal.x < 0:
        return []
    var ids := astar.get_id_path(_id(start, w), _id(goal, w))
    if ids.is_empty():
        return []
    var path: Array = []
    for i in ids:
        var t := _tid(int(i), w)
        path.append(tile_center(host, t))
    if walkable(host, tile_of(host, to)):
        path.append(to)   # доводим до самой цели (герой/враг — не центр клетки)
    return path

## ШАГ 58: связность графа с твёрдым реквизитом. Клетки _prop_cells
## закрываются в навигации ТОЛЬКО если РАЗБИЕНИЕ критических точек не
## меняется (две BFS-разметки: без реквизита и с ним). Критические —
## лестницы/выход/спавн/босс/враги/сундуки и ПОЛ ПЕРЕД КАЖДОЙ ДВЕРЬЮ
## (проём после открытия должен оставаться входом в комнату). Тупиковая
## ниша без важных точек может потерять проходимость — это допустимо;
## если бочка перегораживает настоящий проход — весь этаж живёт без
## учёта реквизита (как до шага 58), достижимость важнее.
static func props_connectivity_ok(host, critical: Array = []) -> bool:
    var props: Variant = host.get("_prop_cells")
    if props == null or (props as Dictionary).is_empty():
        return true
    var grid: Variant = host.get("_grid")
    if grid == null:
        return true
    var w: int = DungeonBestiary.MAP_W
    var h: int = DungeonBestiary.MAP_H
    if host.get("_dungeon_id") == null:
        return true   # мир-хаб: реквизита нет
    var comp0 := _floor_labels(host, grid, w, h, false)
    var comp1 := _floor_labels(host, grid, w, h, true)
    # разбиение критических точек: точки одной компоненты без пропсов
    # обязаны оставаться в одной компоненте с пропсами (и быть проходимы)
    var group := {}
    for c in critical:
        var t: Vector2i = c
        if not comp0.has(t):
            continue   # не пол (дверь/стена): её соседи уже в списке
        if not comp1.has(t):
            return false   # критическая клетка заперта реквизитом
        var c0: int = comp0[t]
        if group.has(c0):
            if int(group[c0]) != int(comp1[t]):
                return false   # разрезали один район на два
        else:
            group[c0] = comp1[t]
    return true

## Разметка связных компонент пола: Vector2i -> номер компоненты
## (4-соседство + диагонали без среза угла, как в A*).
static func _floor_labels(host, grid, w: int, h: int,
        with_props: bool) -> Dictionary:
    var seen := {}
    var comps := 0
    var stack: Array[Vector2i] = []
    for y in range(h):
        for x in range(w):
            var t0 := Vector2i(x, y)
            if seen.has(t0) or not walkable(host, t0, with_props):
                continue
            comps += 1
            stack.clear()
            stack.append(t0)
            seen[t0] = comps
            while not stack.is_empty():
                var t: Vector2i = stack.pop_back()
                for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                        Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1),
                        Vector2i(-1, 1), Vector2i(-1, -1)]:
                    var n: Vector2i = t + off
                    if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h \
                                    or seen.has(n):
                        continue
                    if off.x != 0 and off.y != 0 \
                                    and not (walkable(host, Vector2i(t.x + off.x, t.y), with_props) \
                                    and walkable(host, Vector2i(t.x, t.y + off.y), with_props)):
                        continue   # диагональ без среза угла
                    if walkable(host, n, with_props):
                        seen[n] = comps
                        stack.append(n)
    return seen
