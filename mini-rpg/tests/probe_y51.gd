## Проба Y-SORT: игровая иерархия (y_sort _level_root + TileMapLayer
## y_sort) + узел двери на клетке стены. Проверяем: рисуется ли дверь
## ПОВЕРХ тайла своей клетки, и как это починить (z_index / y_sort_origin).
extends Node

const OUT := "/home/z/my-project/download/probe_y51.png"

func _ready() -> void:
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
	var wcoord := Vector2i(0, 0)
	wall_src.create_tile(wcoord)
	var wdata := wall_src.get_tile_data(wcoord, 0)
	wdata.texture_origin = Vector2i(0, 32)

	var root := Node2D.new()
	root.y_sort_enabled = true
	add_child(root)
	var ground := TileMapLayer.new()
	ground.tile_set = tileset
	ground.scale = Vector2(0.5, 0.5)
	ground.y_sort_enabled = true
	root.add_child(ground)
	for y in range(0, 7):
		for x in range(0, 7):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	# стена-линия по X (y=3) с дверной клеткой (3,3)
	for x in range(1, 6):
		ground.set_cell(Vector2i(x, 3), 1, wcoord)

	var door_tex: Texture2D = load("res://assets/sprites/props/door_ew_locked.png")
	var center: Vector2 = ground.map_to_local(Vector2i(3, 3)) * 0.5
	# вариант 1: как сейчас (node на C, спрайт внутри) — ОЖИДАНИЕ: скрыта
	var n1 := Node2D.new()
	n1.position = center
	var s1 := Sprite2D.new()
	s1.texture = door_tex
	s1.scale = Vector2(0.5, 0.5)
	s1.position = Vector2(4, 17.5)
	n1.add_child(s1)
	root.add_child(n1)
	# вариант 2: z_index=1 на спрайте — ОЖИДАНИЕ: поверх тайла
	var n2 := Node2D.new()
	n2.position = ground.map_to_local(Vector2i(5, 5)) * 0.5
	var s2 := Sprite2D.new()
	s2.texture = door_tex
	s2.scale = Vector2(0.5, 0.5)
	s2.position = Vector2(4, 17.5)
	s2.z_index = 1
	n2.add_child(s2)
	root.add_child(n2)
	# вариант 3: y_sort_origin узла +40 — ОЖИДАНИЕ: поверх тайла
	var n3 := Node2D.new()
	n3.position = ground.map_to_local(Vector2i(3, 5)) * 0.5
	var s3 := Sprite2D.new()
	s3.texture = door_tex
	s3.scale = Vector2(0.5, 0.5)
	s3.position = Vector2(4, 17.5)
	n3.add_child(s3)
	root.add_child(n3)

	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	add_child(cam)
	cam.position = Vector2(24, 20)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT)
	print("PROBE Y51 saved ", OUT)
	get_tree().quit()
