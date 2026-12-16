## ЗОНД 52c: ГЕОМЕТРИЯ ФАСАДОВ — контролируемый рендер.
## Строим мини-сетку как в игре (тот же TileSet: полы+стены, scale 0.5):
##   полоса стен ВДОЛЬ X (блоки (3..7, 2)); пол с юга (y=3) и севера (y=1);
##   полоса стен ВДОЛЬ Y (блоки (2, 4..8)); пол с востока (x=3) и запада (x=1).
## На каждую полосу ставим двери ОБОИХ ориентаций (текстуры/оффсеты —
## те же константы, что в dungeon.gd). Снимок 6x: видно, какая текстура
## ложится В ПЛОСКОСТЬ какой стены.
## Запуск: xvfb-run godot --path . --rendering-driver opengl3 res://tests/probe_geom52.tscn
extends Node2D

const OUT := "/home/z/my-project/download/probe_geom52.png"
const ISO_WALL_H := 32
const ISO_TEX_SCALE := 0.5
const ISO_WALL_ORIGIN := Vector2i(0, 32)
const FLOOR_TEX := "res://assets/tilesets/dungeon_tiles_iso_floor.png"
const WALL_TEX := "res://assets/tilesets/dungeon_tiles_iso_wall.png"
const DOOR_TEX := {
    "ew": "res://assets/sprites/props/door_ew_closed.png",
    "ns": "res://assets/sprites/props/door_ns_closed.png",
}
const OFF := {"ew": Vector2(4.0, 17.5), "ns": Vector2(-4.0, 17.5)}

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
    ground = TileMapLayer.new()
    ground.tile_set = ts
    ground.scale = Vector2(ISO_TEX_SCALE, ISO_TEX_SCALE)
    add_child(ground)
    # чистый пол 0..9 x 0..9 (вариант (0,1))
    for y in range(10):
        for x in range(10):
            _ensure_floor(Vector2i(0, 1))
            ground.set_cell(Vector2i(x, y), fid, Vector2i(0, 1))
    # полоса стен вдоль X: (3..7, 2)
    for x in range(3, 8):
        _ensure_wall(Vector2i(0, 0))
        ground.set_cell(Vector2i(x, 2), wid, Vector2i(0, 0))
    # полоса стен вдоль Y: (2, 4..8)
    for y in range(4, 9):
        ground.set_cell(Vector2i(2, y), wid, Vector2i(0, 0))
    # двери: на полосе X — обе ориентации в клетках (4,2) и (6,2);
    # на полосе Y — в клетках (2,5) и (2,7)
    _door("ew", Vector2i(4, 2))
    _door("ns", Vector2i(6, 2))
    _door("ew", Vector2i(2, 5))
    _door("ns", Vector2i(2, 7))
    # камера 6x на центр
    var cam := Camera2D.new()
    cam.zoom = Vector2(6, 6)
    cam.position = iso(Vector2(4.5, 4.5))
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

func _ensure_floor(coords: Vector2i) -> void:
    if floor_src.get_tile_at_coords(coords) == Vector2i(-1, -1):
        floor_src.create_tile(coords)

func _ensure_wall(coords: Vector2i) -> void:
    if wall_src.get_tile_at_coords(coords) == Vector2i(-1, -1):
        wall_src.create_tile(coords)
        var data := wall_src.get_tile_data(coords, 0)
        data.texture_origin = ISO_WALL_ORIGIN

func _door(orient: String, tile: Vector2i) -> void:
    var node := Node2D.new()
    node.position = iso(Vector2(tile))
    var spr := Sprite2D.new()
    spr.texture = load(String(DOOR_TEX[orient]))
    spr.scale = Vector2(0.5, 0.5)
    spr.position = OFF[orient]
    spr.z_index = 2
    node.add_child(spr)
    add_child(node)
