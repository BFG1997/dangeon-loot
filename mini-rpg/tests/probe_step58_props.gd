## Проба: как часто guard реквизита отключает пропсы (критерий критических
## точек). Печатает статистику по seed/этажам.
extends Node

func _ready() -> void:
    var runs := 0
    var cleared := 0
    var kept_runs := 0
    var total_props := 0
    var kept_props := 0
    for sd in [11, 22, 33, 44, 55, 66, 77, 88, 99, 4123, 7012, 4812,
            1234, 5150, 7777, 246, 8123, 9017]:
        for fl in [1, 2, 3]:
            Game.new_run(1, "warrior")
            Game.dungeon_floor = fl
            Game.current_dungeon = "dungeon_1"
            seed(sd)
            var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                    as PackedScene).instantiate()
            add_child(d)
            await get_tree().physics_frame
            await get_tree().physics_frame
            runs += 1
            var props_spawned: int = (d._level_info.get("prop_tiles",
                    []) as Array).size()
            total_props += props_spawned
            if props_spawned > 0:
                kept_runs += 1
            if d._prop_cells.is_empty() and props_spawned > 0:
                cleared += 1
            # кто из POI стоит на реквизите?
            var info: Dictionary = d._level_info
            var pois: Dictionary = {"spawn": info.get("spawn", Vector2i(-1, -1)),
                    "up": info.get("up", Vector2i(-1, -1)),
                    "down": info.get("down", Vector2i(-1, -1)),
                    "boss": info.get("boss_tile", Vector2i(-1, -1)),
                    "exit": info.get("exit_tile", Vector2i(-1, -1))}
            for fs in info.get("foe_spawns", []):
                pois["foe:" + String((fs as Dictionary).get("id", "?"))] =                         (fs as Dictionary).get("tile", Vector2i(-1, -1))
            for ct in info.get("chest_tiles", []):
                pois["chest"] = ct
            for k in pois:
                var pt: Vector2i = pois[k]
                var on_prop := false
                for prec in info.get("prop_tiles", []):
                    if (prec as Dictionary).get("tile", Vector2i(-9, -9)) == pt:
                        on_prop = true
                if pt.x >= 0 and on_prop:
                    print("CONFLICT seed=", sd, " floor=", fl, " ", k, " @", pt)
            kept_props += d._prop_cells.size()
            d.free()
            await get_tree().process_frame
    print("PROPS guard: runs=", runs, " floors_with_props=", kept_runs,
            " guard_cleared=", cleared,
            " props_kept=", kept_props, "/", total_props)
    await get_tree().process_frame
    get_tree().quit(0)
