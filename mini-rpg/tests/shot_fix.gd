## РАБОТА НАД ОШИБКАМИ — съёмка в РЕАЛЬНОЙ игре (opengl3):
## двери в суженных устьях (закрытая/открытая), дыра-лестница вниз,
## 3D-лестница вверх, враги без «кусочков стен» в спрайтах.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_fix.tscn
extends Node

const SHOT_DIR := "/home/z/my-project/download"

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func load_dungeon(hero := "warrior", sd := 4911) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    await frames(14)   # калибровка диорамы + спрайты-окна пропов
    return d

func _ready() -> void:
    # ============ A. ДВЕРИ: закрытая обычная в суженном устье ==========
    var d: Node2D = await load_dungeon("warrior", 4911)
    # ШАГ 50: дверь анфас в сплошной стене закрытой комнаты — снимаем
    # закрытую, открытую, запертую (вид с юга, игрок перед дверью)
    var plain: Dictionary = {}
    var locked_rec: Dictionary = {}
    for rec in d._doors:
        if not bool(rec["locked"]) and plain.is_empty():
            plain = rec
        if bool(rec["locked"]) and locked_rec.is_empty():
            locked_rec = rec
    if not plain.is_empty():
        var dp: Vector2 = plain["pos"]
        d.player.position = dp + Vector2(0, 44)
        d._cam_anchor = dp + Vector2(0, 12)
        await frames(14)
        await snap(SHOT_DIR + "/fix50_door_closed.png")
        d._try_open_door(plain)
        await frames(16)
        await snap(SHOT_DIR + "/fix50_door_opened.png")
    if not locked_rec.is_empty():
        var dl: Vector2 = locked_rec["pos"]
        d.player.position = dl + Vector2(0, 44)
        d._cam_anchor = dl + Vector2(0, 12)
        await frames(14)
        await snap(SHOT_DIR + "/fix50_door_locked.png")
    # общий план этажа с несколькими дверями (обзор с высоты)
    d._cam_anchor = d.player.position
    await frames(10)
    await snap(SHOT_DIR + "/fix50_floor_overview.png")
    # ============ B. ЛЕСТНИЦА ВНИЗ — ДЫРА В ПОЛУ =======================
    var sdown: Vector2 = d._stairs_down.get("pos", d.player.position)
    d.player.position = sdown + Vector2(0, 40)
    d._cam_anchor = sdown
    await frames(14)
    await snap(SHOT_DIR + "/fix_stairs_down_hole.png")
    # ============ C. ЛЕСТНИЦА ВВЕРХ — 3D, ТВЁРДАЯ =======================
    var sup: Vector2 = d._stairs_up.get("pos", d.player.position)
    d.player.position = sup + Vector2(0, 44)
    d._cam_anchor = sup
    await frames(14)
    await snap(SHOT_DIR + "/fix_stairs_up_3d.png")
    # ============ D. ВРАГИ: спрайты без «кусочков стен» ================
    var foe: Dictionary = {}
    for f in d._foes:
        if not bool(f.get("dead", false)):
            foe = f
            break
    if not foe.is_empty():
        var fpos: Vector2 = (foe["node"] as Node2D).position
        d.player.position = fpos + Vector2(30, 36)
        d._cam_anchor = (fpos + d.player.position) * 0.5
        await frames(14)
        await snap(SHOT_DIR + "/fix_foe_sprite_clean.png")
    d.queue_free()
    await frames(3)
    print("SHOT FIX DONE")
    get_tree().quit(0)
