## ЗОНД 54b: ПОСАДКА ДВЕРИ НА ФАСАД (контролируемый рендер).
## Полоса стен вдоль X: (3..7, 2) с дверью «ns» в клетке (5,2);
## колонна стен вдоль Y: (2, 4..8) с дверью «ew» в клетке (2,6).
## Жёлтые маркеры: нижняя кромка фасада клетки двери (расчёт геомодуля).
## Двери рисуются теми же константами, что в dungeon.gd (DOOR_FACADE_OFF,
## DOOR_SORT_DY). Ждём: низ полотна лежит РОВНО на жёлтой кромке, рама —
## в плоскости фасада, ничего не висит над полом.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/probe_geom54.tscn
extends Node2D

const OUT := "/home/z/my-project/download/probe_geom54.png"
const ISO_WALL_H := 32
const ISO_TEX_SCALE := 0.5
const ISO_WALL_ORIGIN := Vector2i(0, 32)
const FLOOR_TEX := "res://assets/tilesets/dungeon_tiles_iso_floor.png"
const WALL_TEX := "res://assets/tilesets/dungeon_tiles_iso_wall.png"
const DOOR_TEX := {
    "ew": "res://assets/sprites/props/door_ew_closed.png",
    "ns": "res://assets/sprites/props/door_ns_closed.png",
    "ew_locked": "res://assets/sprites/props/door_ew_locked.png",
    "ns_locked": "res://assets/sprites/props/door_ns_locked.png",
}
## — те же значения, что в dungeon.gd (шаг 54) —
const DOOR_SCALE := 0.5
const DOOR_FACADE_OFF_NS := Vector2(-6.0, -13.5)
const DOOR_FACADE_OFF_EW := Vector2(6.0, -13.5)
const DOOR_SORT_DY := 3.9
const ISO_TILE_HW := 8.0
const ISO_TILE_HH := 4.0

var ground: TileMapLayer
var floor_src: TileSetAtlasSource
var wall_src: TileSetAtlasSource

func _ready() -> void:
    var ts := TileSet.new()
    ts.tile_size = Vector2i(32, 16)
    ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    floor_src = TileSetAtlasSource.new()
    floor_src.texture = load(FLOOR_TEX)
    floor_src.texture_region_size = Vector2i(32, 16)
    var fid := ts.add_source(floor_src)
    wall_src = TileSetAtlasSource.new()
    wall_src.texture = load(WALL_TEX)
    wall_src.texture_region_size = Vector2i(32, 2 * (8 + ISO_WALL_H))
    var wid := ts.add_source(wall_src)
    if wall_src.get_tile_at_coords(Vector2i(0, 0)) == Vector2i(-1, -1):
        wall_src.create_tile(Vector2i(0, 0))
        wall_src.get_tile_data(Vector2i(0, 0), 0).texture_origin = \
            ISO_WALL_ORIGIN
    if floor_src.get_tile_at_coords(Vector2i(0, 1)) == Vector2i(-1, -1):
        floor_src.create_tile(Vector2i(0, 1))
    ground = TileMapLayer.new()
    ground.tile_set = ts
    ground.scale = Vector2(ISO_TEX_SCALE, ISO_TEX_SCALE)
    add_child(ground)
    for y in range(10):
        for x in range(12):
            ground.set_cell(Vector2i(x, y), fid, Vector2i(0, 1))
    for x in range(3, 8):
        ground.set_cell(Vector2i(x, 2), wid, Vector2i(0, 0))
    for y in range(4, 9):
        ground.set_cell(Vector2i(2, y), wid, Vector2i(0, 0))
    # двери: обычная на полосе X (южный фасад), запертая на полосе Y
    # (восточный фасад) — посадка как в dungeon.gd
    _door("ns", Vector2i(5, 2), false)
    _door("ew", Vector2i(2, 6), true)
    # маркеры: нижняя кромка фасада клетки двери (из геомодуля)
    _facade_edge("ns", Vector2i(5, 2))
    _facade_edge("ew", Vector2i(2, 6))
    var cam := Camera2D.new()
    cam.zoom = Vector2(7, 7)
    cam.position = iso(Vector2(4.0, 3.5))
    add_child(cam)
    cam.make_current()
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(OUT)
    print("SHOT ", OUT)
    get_tree().quit(0)

func iso(tile: Vector2) -> Vector2:
    return ground.map_to_local(Vector2i(roundi(tile.x), roundi(tile.y))) \
        * ISO_TEX_SCALE

func _facade_bottom_y(side: String, x: float) -> float:
    return (0.5 if side == "ns" else -0.5) * x + ISO_TILE_HH

func _door(orient: String, tile: Vector2i, locked: bool) -> void:
    var center := iso(Vector2(tile))
    var node := Node2D.new()
    node.position = center + Vector2(0, DOOR_SORT_DY)
    var spr := Sprite2D.new()
    spr.texture = load(String(DOOR_TEX[
            orient + ("_locked" if locked else "")]))
    spr.scale = Vector2(DOOR_SCALE, DOOR_SCALE)
    spr.position = (DOOR_FACADE_OFF_EW if orient == "ew"
        else DOOR_FACADE_OFF_NS) - Vector2(0, DOOR_SORT_DY)
    node.add_child(spr)
    add_child(node)

func _facade_edge(side: String, tile: Vector2i) -> void:
    # жёлтая линия вдоль нижней кромки фасада клетки двери
    var c := iso(Vector2(tile))
    var ln := Line2D.new()
    var x0 := -ISO_TILE_HW if side == "ns" else 0.0
    var x1 := 0.0 if side == "ns" else ISO_TILE_HW
    ln.add_point(c + Vector2(x0, _facade_bottom_y(side, x0)))
    ln.add_point(c + Vector2(x1, _facade_bottom_y(side, x1)))
    ln.width = 1.0
    ln.default_color = Color(1, 1, 0, 0.95)
    ln.z_index = 12
    add_child(ln)
