extends Node
func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4123)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    var foe: Dictionary = {}
    for f in d._foes:
        if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
            foe = f
            break
    # достижимая точка в 150px от героя
    var hall := Vector2.INF
    for attempt in range(400):
        var x := randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0)
        var y := randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0)
        var p := Vector2(x, y)
        if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                and p.distance_to(d.player.position) > 150.0 \
                and not FoeNav.find_path(d, d.player.position, p).is_empty():
            hall = p
            break
    print("hall=", hall, " hero=", d.player.position)
    (foe["node"] as Node2D).position = hall
    foe["home"] = hall
    HeroNav.cmd_foe(d, foe)
    for i in range(600):
        await get_tree().physics_frame
        if i % 60 == 0:
            print("t=", i, " mode=", d._cmd_mode, " hero=", d.player.position,
                " foe=", (foe["node"] as Node2D).position,
                " dist=", d.player.position.distance_to((foe["node"] as Node2D).position),
                " path=", d._cmd_path.size(), " hp=", foe["hp"], " aim=", d._chase_aim)
        if int(foe["hp"]) < int(foe["max_hp"]) and foe["hp"] > 0:
            pass
    get_tree().quit()
