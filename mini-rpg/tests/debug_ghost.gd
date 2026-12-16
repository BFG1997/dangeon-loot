## Отладка шага 38: у каких стен нет призрачной альтернативы?
extends Node

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3601)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame
    var ground: TileMapLayer = dungeon._ground
    var atlas: TileSetAtlasSource = ground.tile_set.get_source(
        dungeon._wall_source_id) as TileSetAtlasSource
    var missing := {}
    var ok := 0
    for cell: Vector2i in dungeon._wall_cells:
        var coords: Vector2i = dungeon._wall_cells[cell]
        if atlas.has_alternative_tile(coords, 1):
            ok += 1
        else:
            missing[coords] = missing.get(coords, 0) + 1
    print("ghost alts ok=", ok, " missing=", missing)
    # есть ли тайл вообще для каждой coords
    var notile := {}
    for coords: Vector2i in missing:
        notile[coords] = atlas.has_tile(coords)
    print("has_tile for missing:", notile)
    get_tree().quit(0)
