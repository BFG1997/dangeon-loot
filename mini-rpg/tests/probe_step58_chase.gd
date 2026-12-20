## Пробник погони: почему герой не атакует выбранного врага.
extends Node

var d: Node2D

func click(pos: Vector2, pressed := true, shift := false) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = pressed
    ev.shift_pressed = shift
    ev.position = d._walk_view.get_canvas_transform() * (d._world.global_transform * pos)
    d._on_walk_click(ev)

func floor_target(min_dist := 100.0, max_dist := 180.0) -> Vector2:
    for i in range(1000):
        var p: Vector2 = d.player.position + Vector2.from_angle(randf() * TAU) * randf_range(min_dist, max_dist)
        if HeroNav.hero_clear(d, p) \
                and d._foe_click_at(p).is_empty() \
                and d._interactive_click_at(p).is_empty() \
                and not HeroNav.find_path(d, d.player.position, p).is_empty():
            return p
    return Vector2.INF

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7123)
    d = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    var foe: Dictionary = {}
    for f in d._foes:
        if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
            foe = f
            break
    var target := floor_target(100.0, 180.0)
    print("target=", target, " finite=", target.is_finite(),
            " foe=", (foe["node"] as Node2D).position if not foe.is_empty() else "?")
    if not foe.is_empty() and target.is_finite():
        var fnode := foe["node"] as Node2D
        fnode.position = target
        foe["home"] = target
        var hp_before := int(foe["hp"])
        click(target)
        click(target, false)
        print("mode=", d._cmd_mode, " cmd_foe empty=", d._cmd_foe.is_empty())
        for i in range(600):
            await get_tree().physics_frame
            if i % 90 == 0:
                print("f%03d hero=%s foe=%s dist=%.1f hp=%d/%d mode=%s path=%d aggro=%s stun=%d sees=%s kb=%s" % [
                    i, d.player.position, fnode.position,
                    d.player.position.distance_to(fnode.position),
                    int(foe["hp"]), hp_before, d._cmd_mode,
                    d._cmd_path.size(), foe.get("aggro", false),
                    int(foe.get("stun_until", 0)) > Time.get_ticks_msec(),
                    foe.get("sees_now", false),
                    foe.get("kb_vel", Vector2.ZERO)])
            if int(foe["hp"]) < hp_before:
                print("HIT! hp %d -> %d at frame %d" % [hp_before, int(foe["hp"]), i])
                break
        if int(foe["hp"]) >= hp_before:
            print("NO HIT after 600 frames: hero=", d.player.position,
                    " foe=", fnode.position, " dist=", d.player.position.distance_to(fnode.position),
                    " mode=", d._cmd_mode, " hp_hero=", Game.hp)
    await get_tree().process_frame
    get_tree().quit(0)
