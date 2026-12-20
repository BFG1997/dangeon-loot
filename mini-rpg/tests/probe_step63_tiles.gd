## Пробник ЭТАПА 63: какие координаты create_tile отклоняются.
## Запуск: godot --headless --path . res://tests/probe_step63_tiles.tscn
extends Node

func _ready() -> void:
    var atlas_tex: Texture2D = load("res://assets/tilesets/world_tiles.png")
    print("texture size: ", atlas_tex.get_size())
    var tileset := TileSet.new()
    tileset.tile_size = Vector2i(16, 16)
    var source := TileSetAtlasSource.new()
    source.texture = atlas_tex
    source.texture_region_size = Vector2i(16, 16)
    var sid := tileset.add_source(source)
    var coords := [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
        Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(0, 3), Vector2i(1, 3),
        Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3),
        Vector2i(7, 3), Vector2i(0, 4), Vector2i(3, 4), Vector2i(5, 4)]
    var created := 0
    for c in coords:
        var before_n := source.get_tiles_count()
        source.create_tile(c)
        if source.get_tiles_count() > before_n:
            created += 1
            print("ok: ", c)
        else:
            print("FAILED: ", c)
    print("created ", created, "/", coords.size())
    get_tree().quit()
