## Проба ШАГ 51: изо-двери на стенах + лестницы. Клетки, атласы, спрайты —
## как в dungeon.gd. Снимаем кадр и сверяем: наклоны рёбер двери совпадают
## с наклонами фасада стены (изо 2:1), лестница вверх — блоки-ступени.
extends Node

const OUT := "/home/z/my-project/download/probe_iso51.png"

func _ready() -> void:
	# --- тайлсет как в dungeon.gd
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(32, 16)
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	var floor_src := TileSetAtlasSource.new()
	floor_src.texture = load("res://assets/tilesets/dungeon_tiles_iso_floor.png")
	floor_src.texture_region_size = Vector2i(32, 16)
	tileset.add_source(floor_src)
	var wall_src := TileSetAtlasSource.new()
	wall_src.texture = load("res://assets/tilesets/dungeon_tiles_iso_wall.png")
	wall_src.texture_region_size = Vector2i(32, 80)
	tileset.add_source(wall_src)
	var diamond := PackedVector2Array([
		Vector2(-16, 0), Vector2(0, -8), Vector2(16, 0), Vector2(0, 8)])
	var wcoord := Vector2i(0, 0)
	wall_src.create_tile(wcoord)
	var wdata := wall_src.get_tile_data(wcoord, 0)
	wdata.texture_origin = Vector2i(0, 32)

	var ground := TileMapLayer.new()
	ground.tile_set = tileset
	ground.scale = Vector2(0.5, 0.5)
	add_child(ground)
	# --- карта 9x9: пол, две стены-линии: горизонталь y=4 (x=2..6),
	# вертикаль x=7 (y=1..7); лестница вверх (2,2), вниз (4,7)
	for y in range(0, 9):
		for x in range(0, 9):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	for x in range(2, 7):
		ground.set_cell(Vector2i(x, 4), 1, wcoord)
	for y in range(1, 8):
		ground.set_cell(Vector2i(7, y), 1, wcoord)
	ground.set_cell(Vector2i(2, 2), 0, Vector2i(0, 2))   # лестница вверх (тайл)
	ground.set_cell(Vector2i(4, 7), 0, Vector2i(0, 26))   # дыра (лестница вниз)

	# --- изо-двери: EW на горизонтальной стене (клетка 4,4), NS на
	# вертикальной (клетка 7,4). Офсеты из расчёта ШАГ 51.
	var cam_pos_cell := Vector2i(4, 4)
	var door_ew := Sprite2D.new()
	door_ew.texture = load("res://assets/sprites/props/door_ew_locked.png")
	var c_ew: Vector2 = ground.map_to_local(Vector2i(4, 4)) * 0.5
	door_ew.scale = Vector2(0.5, 0.5)
	door_ew.position = c_ew + Vector2(4, 17.5)
	add_child(door_ew)
	var door_ns := Sprite2D.new()
	door_ns.texture = load("res://assets/sprites/props/door_ns_closed.png")
	var c_ns: Vector2 = ground.map_to_local(Vector2i(7, 4)) * 0.5
	door_ns.scale = Vector2(0.5, 0.5)
	door_ns.position = c_ns + Vector2(-4, 17.5)
	add_child(door_ns)
	# лестница вверх (изо-спрайт) над тайлом (2,2)
	var stair := Sprite2D.new()
	stair.texture = load("res://assets/sprites/props/stairs_up_iso.png")
	var c_st: Vector2 = ground.map_to_local(Vector2i(2, 2)) * 0.5
	stair.scale = Vector2(0.5, 0.5)
	stair.position = c_st + Vector2(0, -24)
	add_child(stair)

	var cam := Camera2D.new()
	cam.zoom = Vector2(4.5, 4.5)
	add_child(cam)
	cam.position = ground.map_to_local(Vector2i(4, 4)) * 0.5
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT)
	print("PROBE51 saved ", OUT)
	get_tree().quit()
