## Пробник: физический обход этажа героем (как step41 секция 12).
extends Node

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4123)
    var dn: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(dn)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in dn._foes:
        if not bool(f.get("dead", false)):
            f["stun_until"] = Time.get_ticks_msec() + 3600000
            f["speed_override"] = 0.0
            (f["node"] as Node2D).position += Vector2(0, 3000)
            f.erase("last_good")
    # отключить пропсы в навигации — диагностика разрыва графа
    dn._prop_cells.clear()
    FoeNav.build(dn)
    HeroNav.build(dn)
    var goal: Vector2 = dn._stairs_down["pos"]
    var path: Array = HeroNav.find_path(dn, dn.player.position, goal)
    print("path points=", path.size(), " goal=", goal,
            " start=", dn.player.position)
    if path.is_empty():
        print("EMPTY PATH")
        get_tree().quit(1)
        return
    var body := dn.player as CharacterBody2D
    var t0 := Time.get_ticks_msec()
    for wp_i in range(path.size()):
        var wp: Vector2 = path[wp_i]
        var guard_i := 0
        while body.position.distance_to(wp) > 6.0 and guard_i < 900:
            var stepv: Vector2 = (wp - body.position).normalized()
            body.velocity = stepv * 95.0
            var before: Vector2 = body.position
            body.move_and_slide()
            if guard_i % 120 == 0 and wp_i % 5 == 0:
                print("wp %d/%d guard %d pos=%s -> %s dist_to_wp=%.1f moved=%.2f" % [
                        wp_i, path.size(), guard_i, before, body.position,
                        body.position.distance_to(wp),
                        body.position.distance_to(before)])
            guard_i += 1
            await get_tree().physics_frame
        if Time.get_ticks_msec() - t0 > 420000:
            print("TIMEOUT at wp %d/%d pos=%s" % [wp_i, path.size(),
                    body.position])
            break
        if guard_i >= 899:
            print("STUCK at wp %d/%d pos=%s wp_pos=%s" % [wp_i,
                    path.size(), body.position, wp])
    print("final dist to goal=", body.position.distance_to(goal),
            " elapsed_ms=", Time.get_ticks_msec() - t0)
    await get_tree().process_frame
    get_tree().quit(0)
