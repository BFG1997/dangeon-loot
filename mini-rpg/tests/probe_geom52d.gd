## ЗОНД 52d: по ОДНОЙ двери на снимок — 4 комбинации «полоса x ориентация».
extends Node2D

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
    for combo in [["x", "ew", "probe52_x_ew.png"],
            ["x", "ns", "probe52_x_ns.png"],
            ["y", "ew", "probe52_y_ew.png"],
            ["y", "ns", "probe52_y_ns.png"]]:
        await shoot(combo[0], combo[1], "/home/z/my-project/download/"
            + combo[2])
    get_tree().quit(0)

func shoot(strip: String, orient: String, path: String) -> void:
    for c in get_children():
        c.queue_free()
    await get_tree().process_frame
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
    for y in range(10):
        for x in range(10):
            _ensure(floor_src, Vector2i(0, 1))
            ground.set_cell(Vector2i(x, y), fid, Vector2i(0, 1))
    var door_tile := Vector2i.ZERO
    if strip == "x":
        for x in range(3, 8):
            _ensure(wall_src, Vector2i(0, 0))
            ground.set_cell(Vector2i(x, 2), wid, Vector2i(0, 0))
        door_tile = Vector2i(5, 2)
    else:
        _ensure(wall_src, Vector2i(0, 0))
        for y in range(4, 9):
            ground.set_cell(Vector2i(2, y), wid, Vector2i(0, 0))
        door_tile = Vector2i(2, 6)
    var node := Node2D.new()
    node.position = iso(Vector2(door_tile))
    var spr := Sprite2D.new()
    spr.texture = load(String(DOOR_TEX[orient]))
    spr.scale = Vector2(0.5, 0.5)
    spr.position = OFF[orient]
    spr.z_index = 2
    node.add_child(spr)
    add_child(node)
    var cam := Camera2D.new()
    cam.zoom = Vector2(7, 7)
    cam.position = iso(Vector2(4.5, 4.5))
    add_child(cam)
    cam.make_current()
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)
    for c in get_children():
        c.queue_free()
    await get_tree().process_frame

func iso(tile: Vector2) -> Vector2:
    return ground.map_to_local(Vector2i(roundi(tile.x), roundi(tile.y))) \
        * ISO_TEX_SCALE

func _ensure(src: TileSetAtlasSource, coords: Vector2i) -> void:
    if src.get_tile_at_coords(coords) == Vector2i(-1, -1):
        src.create_tile(coords)
        if src == wall_src:
            (src.get_tile_data(coords, 0) as TileData).texture_origin \
                = ISO_WALL_ORIGIN
