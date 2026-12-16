## Temp: снимки широких дверных проёмов (шаг 57). Удаляется после проверки.
extends Node

const SHOT_DIR := "C:/Users/Uber/AppData/Local/Temp/opencode"

func snap(name: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(SHOT_DIR + "/" + name + ".png")
    print("SHOT ", name)

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func load_dungeon(sd: int) -> Node2D:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(d)
    await get_tree().create_timer(1.0).timeout
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
    return d

func focus(d, zoom: float, world: Vector2, hero_off: Vector2) -> void:
    d.player.position = world + hero_off
    d.set_physics_process(false)
    var cam: Camera2D = d._camera
    cam.zoom = Vector2(zoom, zoom)
    cam.position = world
    d._cam_anchor = world
    cam.reset_smoothing()
    await frames(3)

func _ready() -> void:
    print("=== SHOT GATE ===")
    var d: Node2D = null
    for sd in [4321, 7012, 7013, 7014, 7015, 7016]:
        if d != null:
            d.queue_free()
            await frames(2)
        d = await load_dungeon(sd)
        var ns := {}
        var ew := {}
        var lock := {}
        for rec in d._doors:
            if String(rec.get("orient", "")) == "ns" and ns.is_empty():
                ns = rec
            if String(rec.get("orient", "")) == "ew" and ew.is_empty():
                ew = rec
            if bool(rec["locked"]) and lock.is_empty():
                lock = rec
        if not ns.is_empty() and not ew.is_empty() and not lock.is_empty():
            print("seed ", sd, " gates=", d._doors.size(),
                " two=", (ns["tiles"] as Array).size(),
                " ", (ew["tiles"] as Array))
            break
    await frames(10)
    # закрытые проёмы
    if not ns.is_empty():
        await focus(d, 3.0, ns["pos"], Vector2(-4, 24))
        await snap("gate_ns_closed")
        d._finish_door_open(ns)
        await frames(4)
        await snap("gate_ns_open")
    if not ew.is_empty():
        await focus(d, 3.0, ew["pos"], Vector2(24, 8))
        await snap("gate_ew_closed")
        d._finish_door_open(ew)
        await frames(4)
        await snap("gate_ew_open")
    if not lock.is_empty():
        await focus(d, 3.0, lock["pos"], Vector2(-16, 20))
        await snap("gate_locked")
    # герой идёт в проём (NS): три кадра пути
    if not ns.is_empty():
        var t: Vector2i = (ns["tiles"] as Array)[0]
        var out: Vector2i = t + Vector2i(0, 1)
        await focus(d, 3.0, ns["pos"], Vector2(-4, 26))
        var p: CharacterBody2D = d.player
        p.position = d._feet_pos(Vector2(out))
        var goal: Vector2 = d._feet_pos(Vector2(t) + Vector2(0, -1))
        for i in range(30):
            var dir: Vector2 = (goal - p.position).normalized()
            p.velocity = dir * 90.0
            p.move_and_slide()
            if i == 12:
                await snap("gate_hero_in")
            await get_tree().physics_frame
        await snap("gate_hero_past")
        print("hero tile=", d._tile_at(p.position), " goal_in=",
            t + Vector2i(0, -1))
    get_tree().quit(0)
