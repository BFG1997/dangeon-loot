extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func model_min_y(node: Node3D, parent: Transform3D = Transform3D.IDENTITY) -> float:
    var xf := parent * node.transform
    var result := INF
    if node is MeshInstance3D:
        var box: AABB = (node as MeshInstance3D).get_aabb()
        for i in range(8):
            result = minf(result, (xf * box.get_endpoint(i)).y)
    for child in node.get_children():
        if child is Node3D:
            result = minf(result, model_min_y(child as Node3D, xf))
    return result

func find_cells(d: Node2D) -> Dictionary:
    var out := {"wall": Vector2i(-1, -1), "floor": Vector2i(-1, -1),
        "open": Vector2i(-1, -1)}
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            var c := Vector2i(x, y)
            var solid := DungeonBestiary.SOLID.contains(String(d._grid[y][x]))
            if solid and out.wall.x < 0:
                out.wall = c
            if not solid and out.floor.x < 0:
                out.floor = c
            if not solid and out.open.x < 0:
                var clear := true
                for dy in range(-2, 3):
                    for dx in range(-2, 3):
                        if DungeonBestiary.SOLID.contains(
                                String(d._grid[y + dy][x + dx])):
                            clear = false
                if clear and HeroNav.hero_clear(d, d.iso_pos(Vector2(c))):
                    out.open = c
    return out

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7012)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().process_frame
    await get_tree().process_frame
    if not d._doll_stage._rects_ready:
        await d._doll_stage.rects_ready
    for foe in d._foes:
        foe["stun_until"] = Time.get_ticks_msec() + 1000000
        foe["aggro"] = false

    var cells := find_cells(d)
    var wall: Vector2i = cells.wall
    var floor_cell: Vector2i = cells.floor
    check("Floor и WallBody — разные слои", d._ground != null \
        and d._wall_body != null and d._ground != d._wall_body \
        and d._ground.name == "Floor" and d._wall_body.name == "WallBody")
    check("Floor находится под сортируемым миром", d._ground.z_index < 0 \
        and not d._ground.y_sort_enabled and d._wall_body.y_sort_enabled \
        and d._level_root.y_sort_enabled)
    check("Floor содержит только пол", d._ground.get_cell_source_id(floor_cell) \
        == d._tile_source_id and d._ground.get_cell_source_id(wall) == -1)
    check("WallBody/WallTop не создают клетки Floor", \
        d._wall_body.get_cell_source_id(wall) == d._wall_source_id \
        and d._wall_body.get_cell_source_id(floor_cell) == -1)

    var atlas := d._ground.tile_set.get_source(d._wall_source_id) as TileSetAtlasSource
    var coords: Vector2i = d._wall_body.get_cell_atlas_coords(wall)
    var data := atlas.get_tile_data(coords, 0)
    check("Origin стены — нижняя передняя кромка +4 мировых px", \
        data.texture_origin == d.ISO_WALL_ORIGIN \
        and data.y_sort_origin == 8 and d.ISO_WALL_SORT_ORIGIN == 8)
    var poly := data.get_collision_polygon_points(0, 0)
    check("Стена имеет один непроходимый ромб", poly.size() == 4)
    var ghost_geometry := true
    for rung in range(1, d.GHOST_RUNG_ALPHA.size()):
        var ghost := atlas.get_tile_data(coords, rung)
        ghost_geometry = ghost_geometry and ghost.y_sort_origin == 8 \
            and ghost.get_collision_polygon_points(0, 0).size() == 4
    check("Прозрачные ступени сохраняют origin и коллизию", ghost_geometry)

    var nav_ok := true
    for y in range(DungeonBestiary.MAP_H):
        for x in range(DungeonBestiary.MAP_W):
            var c := Vector2i(x, y)
            if DungeonBestiary.SOLID.contains(String(d._grid[y][x])):
                var id: int = FoeNav._id(c, d._nav_w)
                if d._nav_astar.has_point(id) or d._hero_astar.has_point(id):
                    nav_ok = false
    check("Оба A* строятся только по реальному полу", nav_ok)

    var shape := d.player.get_child(0) as CollisionShape2D
    check("Компактный коллайдер совпадает с точкой ног", shape != null \
        and shape.position == Vector2.ZERO \
        and is_equal_approx((shape.shape as CircleShape2D).radius, 5.0) \
        and HeroNav.HERO_BODY_OFF == Vector2.ZERO)
    check("Корень героя находится на проходимом полу", \
        not d._tile_is_solid(d.player.position))
    var doll := d._player_sprite as CharDoll
    if doll != null:
        doll._set_anim("idle")
        doll._pose(0.0)
        var min_y := model_min_y(doll._model)
        check("Низ 3D-модели героя — локальный Y=0", absf(min_y) < 0.002)
        var spr := doll.get_node_or_null("DollSprite") as Sprite2D
        if spr != null:
            var rect: Rect2 = d._doll_stage.slot_rect(doll._slot)
            var s: float = doll._visual_frame_h / (CharDoll.MODEL_H * DollStage.PX_PER_UNIT)
            var feet_tex: float = d._doll_stage.slot_feet_y(doll._slot)
            var feet_local := (feet_tex - rect.position.y - rect.size.y * 0.5) * s
            check("Проекция ступней совпадает с Node2D-origin", \
                absf(doll.scale.y * spr.position.y + feet_local) < 0.01)
        else:
            check("Спрайт куклы готов для проверки origin", false)

    var door: Dictionary = {}
    var door_off := Vector2.ZERO
    # ШАГ 59/60: дверь с любым фасадом, у которой на одном из оффсетов
    # ФАКТИЧЕСКИЙ заслон (механизм cutaway проверяется на реальном
    # перекрытии; на крупной карте первый ew-фасад часто выходит в
    # широкий коридор, а геометрия снаружи дверей стала разнообразнее)
    for rec in d._doors:
        if bool(rec["locked"]):
            continue
        for off_v in [Vector2(22, 10), Vector2(-22, -10), Vector2(10, 22),
                        Vector2(-10, -22), Vector2(22, -6), Vector2(-22, 6),
                        Vector2(6, 22), Vector2(-6, -22)]:
            var probe_pos: Vector2 = (rec["pos"] as Vector2) + off_v
            if not d._occluding_walls(probe_pos, 64.0, 22.0).is_empty():
                door = rec
                door_off = off_v
                break
        if not door.is_empty():
            break
    check("Для cutaway найдена дверь с фактическим заслоном", not door.is_empty())
    if not door.is_empty():
        d._foes.clear()
        d.player.position = (door["pos"] as Vector2) + door_off
        var expected: Dictionary = d._occluding_walls(d.player.position, 64.0, 22.0)
        d._update_wall_ghosts(true)
        var cut_ok := not expected.is_empty()
        for cell in expected:
            cut_ok = cut_ok and int(d._wall_rung_shown.get(cell, 0)) \
                == d.GHOST_RUNG_ALPHA.size() - 1
        check("Cutaway находит фактические перекрывающие стены", cut_ok)
        check("Cutaway локален и не скрывает все стены", \
            d._ghost_cells.size() < d._wall_cells.size())
        var open: Vector2i = cells.open
        check("Найдена открытая площадка для восстановления стен", open.x >= 0)
        if open.x >= 0:
            d.player.position = d.iso_pos(Vector2(open))
            d._update_wall_ghosts(true)
            var restored := true
            for cell in expected:
                restored = restored and d._wall_body.get_cell_alternative_tile(cell) == 0 \
                    and d._wall_body.get_cell_atlas_coords(cell) == d._wall_cells[cell]
            check("Вне перекрытия стены восстанавливаются", restored)

    var plain: Dictionary = {}
    for rec in d._doors:
        if not bool(rec["locked"]):
            plain = rec
            break
    check("Найдена обычная дверь для проверки прохода", not plain.is_empty())
    if not plain.is_empty():
        var door_tiles: Array = plain.get("tiles", [plain["tile"]])
        d._try_open_door(plain)
        await get_tree().create_timer(d.DOOR_OPEN_SEC + 0.1).timeout
        var opened := bool(plain.get("opened", false))
        for tile in door_tiles:
            opened = opened and d._wall_body.get_cell_source_id(tile) == -1 \
                and d._ground.get_cell_source_id(tile) == d._tile_source_id \
                and d._nav_astar.has_point(FoeNav._id(tile, d._nav_w))
        check("Открытая дверь заменяет стену полом и обновляет навигацию", opened)

    d._use_stairs("_use_stairs_down")
    await get_tree().process_frame
    await get_tree().process_frame
    check("Лестница вниз ведёт на этаж 2", d._floor_num == 2)
    check("После перехода герой появляется на безопасном полу", \
        d.player != null and not d._tile_is_solid(d.player.position))

    d.queue_free()
    await get_tree().process_frame
    print("WORK4 GEOMETRY: ПРОВАЛОВ: ", failures)
    get_tree().quit(1 if failures else 0)
