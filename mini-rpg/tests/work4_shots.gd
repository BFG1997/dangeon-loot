extends Node

const SHOT_DIR := "res://test-screenshots"

var before := false

func snap(name: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    var path := "%s/work4_%s_%s.png" % [SHOT_DIR, "before" if before else "after", name]
    img.save_png(path)
    print("SHOT ", path)

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func focus(d: Node2D, cam_zoom: float, world: Vector2, hero_off: Vector2) -> void:
    d.player.position = world + hero_off
    d.player.velocity = Vector2.ZERO
    d.set_physics_process(false)
    d._camera.zoom = Vector2(cam_zoom, cam_zoom)
    d._camera.limit_left = -100000
    d._camera.limit_right = 100000
    d._camera.limit_top = -100000
    d._camera.limit_bottom = 100000
    d._camera.position = world
    d._cam_anchor = world
    d._camera.reset_smoothing()
    d._update_wall_ghosts(true)
    await frames(3)

func solid(d: Node2D, cell: Vector2i) -> bool:
    if cell.x < 0 or cell.y < 0 or cell.x >= DungeonBestiary.MAP_W \
            or cell.y >= DungeonBestiary.MAP_H:
        return true
    return DungeonBestiary.SOLID.contains(String(d._grid[cell.y][cell.x]))

func find_corner(d: Node2D, inner: bool) -> Vector2i:
    for y in range(3, DungeonBestiary.MAP_H - 3):
        for x in range(3, DungeonBestiary.MAP_W - 3):
            var c := Vector2i(x, y)
            if solid(d, c) or not HeroNav.hero_clear(d, d.iso_pos(Vector2(c))):
                continue
            var north := solid(d, c + Vector2i(0, -1))
            var west := solid(d, c + Vector2i(-1, 0))
            var east := solid(d, c + Vector2i(1, 0))
            var south := solid(d, c + Vector2i(0, 1))
            if inner and not north and not west and not east and not south \
                    and solid(d, c + Vector2i(0, -2)) \
                    and solid(d, c + Vector2i(-2, 0)):
                return c
            if not inner and not north and not west and not east and not south \
                    and solid(d, c + Vector2i(-2, -2)):
                return c
    return Vector2i(-1, -1)

func _ready() -> void:
    before = "--before" in OS.get_cmdline_user_args()
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7012)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await get_tree().create_timer(1.0).timeout
    if d._player_sprite is CharDoll:
        (d._player_sprite as CharDoll).equip_weapon("spear", Color(0.8, 0.8, 0.8), "gold")
        (d._player_sprite as CharDoll).equip_garment("plate", Color(0.5, 0.5, 0.55), Color(0.8, 0.7, 0.4))
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false

    var ns_rec: Dictionary = {}
    var ew_rec: Dictionary = {}
    for rec in d._doors:
        if String(rec.get("orient", "")) == "ns" and ns_rec.is_empty():
            ns_rec = rec
        if String(rec.get("orient", "")) == "ew" and ew_rec.is_empty() \
                and not bool(rec["locked"]):
            ew_rec = rec
    if not ew_rec.is_empty():
        await focus(d, 3.0, ew_rec["pos"], Vector2(22, 10))
        await snap("same")

    if not before and not "--same-only" in OS.get_cmdline_user_args():
        var inner := find_corner(d, true)
        if inner.x >= 0:
            var p: Vector2 = d.iso_pos(Vector2(inner))
            await focus(d, 4.0, p, Vector2.ZERO)
            await snap("inner_corner")
        var outer := find_corner(d, false)
        if outer.x >= 0:
            var p2: Vector2 = d.iso_pos(Vector2(outer))
            await focus(d, 4.0, p2, Vector2.ZERO)
            await snap("outer_corner")
        if not ns_rec.is_empty():
            await focus(d, 3.0, ns_rec["pos"], Vector2(-4, 22))
            await snap("door")
        var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
        if down_pos.is_finite():
            await focus(d, 4.0, down_pos, Vector2(28, 32))
            await snap("stairs")

    d.queue_free()
    await frames(2)
    get_tree().quit(0)
