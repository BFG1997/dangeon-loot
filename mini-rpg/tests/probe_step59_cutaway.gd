## Зонд 59: диагностика отказа work4_geometry «Cutaway находит
## фактические перекрывающие стены» на новой генерации.
## Запуск: godot --headless --path . res://tests/probe_step59_cutaway.tscn
extends Node

func _ready() -> void:
        print("=== PROBE 59: cutaway у двери EW ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(7012)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().process_frame
        await get_tree().process_frame
        if not d._doll_stage._rects_ready:
                await d._doll_stage.rects_ready

        var door: Dictionary = {}
        var idx := 0
        for rec in d._doors:
                if String(rec.get("orient", "")) == "ew" and not bool(rec["locked"]):
                        door = rec
                        break
                idx += 1
        print("дверей всего: ", d._doors.size(), ", первая ew незапертая: #", idx)
        if door.is_empty():
                print("EW-дверь не найдена")
                get_tree().quit(0)
                return
        var t: Vector2i = door["tile"]
        var tiles: Array = door["tiles"]
        print("tile: ", t, " pair: ", tiles, " pos: ", door["pos"])
        for tt in tiles:
                var tt2: Vector2i = tt
                print("  соседи ", tt2, ": E=", String(d._grid[tt2.y][tt2.x + 1]),
                        " W=", String(d._grid[tt2.y][tt2.x - 1]),
                        " S=", String(d._grid[tt2.y + 1][tt2.x]),
                        " N=", String(d._grid[tt2.y - 1][tt2.x]),
                        " SE=", String(d._grid[tt2.y + 1][tt2.x + 1]))
        d._foes.clear()
        var hero: Vector2 = (door["pos"] as Vector2) + Vector2(22, 10)
        d.player.position = hero
        print("герой: ", hero, " клетка: ", d._tile_at(hero),
                " solid: ", d._tile_is_solid(hero))
        var expected: Dictionary = d._occluding_walls(hero, 64.0, 22.0)
        print("occluding: ", expected.keys())
        d._update_wall_ghosts(true)
        var bad := 0
        for cell in expected:
                var rung: int = int(d._wall_rung_shown.get(cell, 0))
                print("  клетка ", cell, " rung ", rung, " из ",
                        d.GHOST_RUNG_ALPHA.size() - 1,
                        " wall_body=", d._wall_body.get_cell_source_id(cell))
                if rung != d.GHOST_RUNG_ALPHA.size() - 1:
                        bad += 1
        var found := 0
        var occ_found := 0
        idx = 0
        for rec in d._doors:
                if String(rec.get("orient", "")) == "ew" and not bool(rec["locked"]):
                        found += 1
                        var hp: Vector2 = (rec["pos"] as Vector2) + Vector2(22, 10)
                        var exp: Dictionary = d._occluding_walls(hp, 64.0, 22.0)
                        if not exp.is_empty():
                                occ_found += 1
                        print("дверь #", idx, " tile ", rec["tile"], " occluding=",
                                exp.size())
                idx += 1
        print("ew-незапертых: ", found, ", с заслоном у +22/+10: ", occ_found)
        get_tree().quit(0)
