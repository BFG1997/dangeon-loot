## Probe: проверка технических допущений шага 38.
## 1) map_to_local при tile_size 32x16 + scale 0.5 == map_to_local при 16x8;
## 2) физика scaled TileMapLayer (move_and_slide упирается в ромб-коллизию);
## 3) alternative tile наследует texture_origin и коллизию базового тайла.
extends Node

var fails := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        fails += 1

func _ready() -> void:
    # ---------- 1. проекция ----------
    var ts1 := TileSet.new()
    ts1.tile_size = Vector2i(16, 8)
    ts1.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    ts1.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    var l1 := TileMapLayer.new()
    l1.tile_set = ts1
    add_child(l1)
    var ts2 := TileSet.new()
    ts2.tile_size = Vector2i(32, 16)
    ts2.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    ts2.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    var l2 := TileMapLayer.new()
    l2.tile_set = ts2
    l2.scale = Vector2(0.5, 0.5)
    add_child(l2)
    var proj_ok := true
    for t in [Vector2i.ZERO, Vector2i(2, 3), Vector2i(31, 23), Vector2i(5, 40)]:
        var a: Vector2 = l1.map_to_local(t)
        var b: Vector2 = l2.map_to_local(t) * 0.5
        if (a - b).length() > 0.01:
            proj_ok = false
            print("  ! проекция: ", t, " 16x8=", a, " 32x16*0.5=", b)
    check("проекция 32x16*scale0.5 == 16x8", proj_ok)
    var rt := l2.local_to_map(l2.map_to_local(Vector2i(7, 9))) == Vector2i(7, 9)
    check("local_to_map в локальном пространстве слоя работает", rt)

    # ---------- 2. alternative tile наследование ----------
    var ts_alt := TileSet.new()
    ts_alt.add_physics_layer()
    var src := TileSetAtlasSource.new()
    var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
    img.fill(Color(1, 0, 1, 1))
    src.texture = ImageTexture.create_from_image(img)
    src.texture_region_size = Vector2i(32, 48)
    ts_alt.add_source(src)
    src.create_tile(Vector2i.ZERO)
    var td := src.get_tile_data(Vector2i.ZERO, 0)
    td.texture_origin = Vector2i(0, 16)
    td.add_collision_polygon(0)
    td.set_collision_polygon_points(0, 0, PackedVector2Array([
        Vector2(-16, 0), Vector2(0, -8), Vector2(16, 0), Vector2(0, 8)]))
    td.modulate = Color(0.5, 1.0, 0.5, 1.0)
    var alt_id: int = src.create_alternative_tile(Vector2i.ZERO, 1)
    var agd: TileData = src.get_tile_data(Vector2i.ZERO, 1)
    print("  alt_id=", alt_id, " origin=", agd.texture_origin,
        " poly_n=", agd.get_collision_polygon_points(0, 0).size(),
        " modulate=", agd.modulate)
    var inherits_origin: bool = agd.texture_origin == Vector2i(0, 16)
    var inherits_poly: bool = agd.get_collision_polygon_points(0, 0).size() == 4
    var inherits_mod: bool = agd.modulate == Color(0.5, 1.0, 0.5, 1.0)
    check("альтернатива наследует texture_origin базового тайла",
        inherits_origin)
    check("альтернатива наследует коллизию базового тайла", inherits_poly)
    check("альтернатива наследует modulate базового тайла", inherits_mod)
    agd.modulate = Color(1, 1, 1, 0.35)
    check("альтернативе можно задать свой modulate (прозрачность)",
        agd.modulate.a == 0.35)

    # ---------- 3. физика scaled TileMapLayer ----------
    var phys_ts := TileSet.new()
    phys_ts.tile_size = Vector2i(32, 16)
    phys_ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    phys_ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    phys_ts.add_physics_layer()
    phys_ts.set_physics_layer_collision_layer(0, 1)
    var wsrc := TileSetAtlasSource.new()
    var wimg := Image.create(32, 48, false, Image.FORMAT_RGBA8)
    wimg.fill(Color(0, 1, 0, 1))
    wsrc.texture = ImageTexture.create_from_image(wimg)
    wsrc.texture_region_size = Vector2i(32, 48)
    phys_ts.add_source(wsrc, 7)
    var diamond := PackedVector2Array([
        Vector2(-16, 0), Vector2(0, -8), Vector2(16, 0), Vector2(0, 8)])
    wsrc.create_tile(Vector2i.ZERO)
    var wtd := wsrc.get_tile_data(Vector2i.ZERO, 0)
    wtd.texture_origin = Vector2i(0, 16)
    wtd.add_collision_polygon(0)
    wtd.set_collision_polygon_points(0, 0, diamond)
    var ground := TileMapLayer.new()
    ground.tile_set = phys_ts
    ground.scale = Vector2(0.5, 0.5)
    # стена из блока 3x3 вокруг клетки (0,0)
    for y in range(-1, 2):
        for x in range(-1, 2):
            ground.set_cell(Vector2i(x, y), 7, Vector2i.ZERO)
    add_child(ground)
    var body := CharacterBody2D.new()
    body.collision_mask = 1
    var cs := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 5.0
    cs.shape = circle
    body.add_child(cs)
    add_child(body)
    # центр ромба (0,0) в мире = (0,0); ставим тело ЮЖЕ стены и толкаем на север
    var south_center: Vector2 = ground.map_to_local(Vector2i(1, 1)) * 0.5
    body.global_position = south_center + Vector2(0, 14)
    await get_tree().physics_frame
    body.velocity = Vector2(0, -400)
    for i in range(30):
        body.velocity = Vector2(0, -400)
        body.move_and_slide()
        await get_tree().physics_frame
    var penetrated := false
    # ромб (0,0): нижний угол в мире (0, 4); тело не должно зайти выше, чем
    # его радиус до нижней грани ромба
    var allowed_y := 4.0 + 5.0
    if body.global_position.y < allowed_y - 1.5:
        penetrated = true
    print("  body_y=", body.global_position.y, " allowed=", allowed_y,
        " south_center=", south_center)
    check("scaled TileMapLayer: стена БЛОКИРУЕТ move_and_slide", not penetrated)
    # и не падает с ошибок физики
    check("тело остановилось рядом с ромбом",
        body.global_position.y >= allowed_y - 1.6)

    print("ПРОВАЛОВ: %d" % fails)
    get_tree().quit(1 if fails > 0 else 0)
