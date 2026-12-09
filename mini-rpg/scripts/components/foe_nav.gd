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

## Шаг 42: точка «свободна телом» — центр и восемь точек круга радиуса r
## лежат на проходимых клетках (не только центр, как раньше).
static func clear_at(host, pos: Vector2, r: float = BODY_R) -> bool:
    if host._tile_is_solid(pos):
        return false
    for off in [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r),
            Vector2(r * 0.7, r * 0.7), Vector2(-r * 0.7, r * 0.7),
            Vector2(r * 0.7, -r * 0.7), Vector2(-r * 0.7, -r * 0.7)]:
        if host._tile_is_solid(pos + off):
            return false
    return true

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
                if clear_at(host, p, r):
                    return p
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
static func walkable(host, t: Vector2i) -> bool:
    if t.x < 0 or t.y < 0:
        return false
    var grid: Variant = host.get("_grid")
    if grid != null and host.get("_dungeon_id") != null:
        if t.y >= DungeonBestiary.MAP_H or t.x >= DungeonBestiary.MAP_W:
            return false
        return not DungeonBestiary.SOLID.contains(
            String(grid[t.y][t.x]))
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
## графах (врагов и героя) БЕЗ полной перестройки уровня. doorway=true
## подтверждает реальный проём двери, для которого выборка по восьми точкам
## слишком консервативна. Безопасно при повторном вызове: связи не дублируются
## (connect_points с bidirectional=true идемпотентен по паре).
static func open_cell(host, t: Vector2i, doorway := false) -> void:
    if not walkable(host, t):
        return
    var w: int = host.get("_nav_w")
    var astar: AStar2D = host.get("_nav_astar")
    if astar != null and not astar.has_point(_id(t, w)):
        astar.add_point(_id(t, w), tile_center(host, t))
        _link_neighbors(astar, host, t, w)
    var hero: AStar2D = host.get("_hero_astar")
    if hero != null and not hero.has_point(_id(t, w)) \
            and (doorway or HeroNav.hero_clear(host, tile_center(host, t))):
        hero.add_point(_id(t, w), tile_center(host, t))
        var tight: bool = host.get("_dungeon_id") != null \
                        and not clear_at(host, tile_center(host, t), HeroNav.HERO_R + 2.0)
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
## Пустой путь — цели нет (непроходима/недостижима). Последняя точка —
## сама цель to, чтобы враг дошёл до персонажа, а не до центра клетки.
static func find_path(host, from: Vector2, to: Vector2) -> Array:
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
    path.append(to)   # доводим до самой цели (герой/враг — не центр клетки)
    return path
