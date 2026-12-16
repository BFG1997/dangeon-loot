## ШАГ 55 — съёмка правдоподобной ходьбы.
##   1) шаг: боб корпуса на переносе + пыль из-под стопы;
##   2) бег (Shift): боб крупнее, пыль чаще;
##   3) упор в стену: пыльная крошка у точки контакта.
## Окна короткие: герой идёт ≤0.4 с (≈25-35 px) и НЕ успевает упереться
## в стену (площадка подбирается с запасом чистого пола).
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step55.tscn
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
                f["sees_now"] = false
        return d

## Открытая площадка: точка пола с запасом чистоты вокруг (28 px —
## комната данжа держит, 60 не находилось и проба падала на fallback).
## Вдали от лестниц: на тёмном колодце тень героя не читается — кадр
## выглядел бы «парением», хотя физика корректна.
func open_spot(d, from: Vector2, clearance := 28.0) -> Vector2:
        var stairs: Array[Vector2] = []
        for key in ["_stairs_down", "_stairs_up"]:
                var rec: Dictionary = d.get(key)
                if rec != null and rec.get("pos", Vector2.INF) is Vector2:
                        stairs.append(rec["pos"])
        # границы камеры: у края карты Camera2D зажимается limit_*, и герой
        # оказывается у кромки кадра — для съёмки нужна середина карты
        var cam: Camera2D = d._camera
        var lim := Rect2(float(cam.limit_left) + 150.0,
                float(cam.limit_top) + 170.0,
                float(cam.limit_right) - float(cam.limit_left) - 300.0,
                float(cam.limit_bottom) - float(cam.limit_top) - 340.0)
        for spot in [from] + _ring_candidates(from):
                if not d._tile_is_solid(spot) \
                                and FoeNav.clear_at(d, spot, clearance) \
                                and lim.has_point(spot):
                        var far_enough := true
                        for st in stairs:
                                if spot.distance_to(st) < 110.0:
                                        far_enough = false
                                        break
                        if far_enough:
                                return spot
        return from

func _ring_candidates(from: Vector2) -> Array[Vector2]:
        var out: Array[Vector2] = []
        for r in range(6, 300, 6):
                for i in range(32):
                        out.append(from + Vector2(r, 0).rotated(TAU * i / 32.0))
        return out

## Клетка пола, СОСЕДНЯЯ со стеной (куда упираться).
func wall_spot(d, from: Vector2i) -> Vector2i:
        for r in range(1, 90):
                for i in range(maxi(8, r * 8)):
                        var ang := TAU * i / float(maxi(8, r * 8))
                        var cand: Vector2i = from + Vector2i(
                                int(round(cos(ang) * r)),
                                int(round(sin(ang) * r)))
                        if not FoeNav.walkable(d, cand):
                                continue
                        for off in [Vector2i(1, 0), Vector2i(-1, 0),
                                        Vector2i(0, 1), Vector2i(0, -1)]:
                                if d._tile_is_solid(
                                                d._feet_pos(Vector2(cand + off))):
                                        return cand
        return from

func aim_camera(d, zoom: float, at: Vector2) -> void:
        var cam: Camera2D = d._camera
        cam.zoom = Vector2(zoom, zoom)
        cam.position = at
        d._cam_anchor = at
        cam.reset_smoothing()
        await frames(2)

## Серия шагов: жмём move_down, кадры считаем; snap в момент постановки
## стопы (fx вырос) — пыль в кадре; страховка — snap не позже n кадров.
func walk_window(d, shots_path: String, run: bool, max_frames: int) -> void:
        Input.action_press("move_down")
        if run:
                Input.action_press("run")
        var fx_prev: int = d._fx.get_child_count()
        var done := false
        for i in range(max_frames):
                await frames(1)
                if d._fx.get_child_count() > fx_prev:
                        # пыль пошла: клеим камеру на героя (сглаживание
                        # не успевает) и снимаем следующий кадр
                        var cam: Camera2D = d._camera
                        d._cam_anchor = d.player.position
                        cam.position = d.player.position
                        cam.reset_smoothing()
                        await frames(1)
                        await snap(shots_path)
                        done = true
                        break
        if not done:
                var cam2: Camera2D = d._camera
                d._cam_anchor = d.player.position
                cam2.position = d.player.position
                cam2.reset_smoothing()
                await frames(1)
                await snap(shots_path)   # середина шага без пыли — всё равно боб
        if run:
                Input.action_release("run")
        Input.action_release("move_down")
        await frames(30)   # пыль истекла, герой встал

func _ready() -> void:
        print("=== SHOT STEP55 ===")
        var d: Node2D = await load_dungeon(7012)

        # 1. шаг: площадка с запасом, взгляд на юг — герой идёт СЕВЕР
        # (S = назад); камера центрируется с упреждением: через ~12 кадров
        # герой войдёт в центр кадра, и кроп по центру найдет его.
        d.player.position = open_spot(d, d.player.position, 28.0)
        d.player.velocity = Vector2.ZERO
        d._aim_override = d.player.position + Vector2(0, 120)
        await aim_camera(d, 3.0, d.player.position + Vector2(0, -22))
        await frames(4)
        await walk_window(d, SHOT_DIR + "/step55_walk_bob.png", false, 60)

        # 2. бег: новая площадка (герой сместился), Shift — боб крупнее
        d.player.position = open_spot(d, d.player.position, 28.0)
        d.player.velocity = Vector2.ZERO
        await aim_camera(d, 3.0, d.player.position + Vector2(0, -30))
        await frames(4)
        await walk_window(d, SHOT_DIR + "/step55_run.png", true, 40)

        # 3. упор в стену: герой у стены, разгон в неё — пыль у контакта
        var hero_tile: Vector2i = FoeNav.tile_of(d, d.player.position)
        var spot: Vector2i = wall_spot(d, hero_tile)
        var wall_dir := Vector2.ZERO
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
                if d._tile_is_solid(d._feet_pos(Vector2(spot + off))):
                        wall_dir = Vector2(off)
                        break
        if wall_dir != Vector2.ZERO:
                d.player.position = d._feet_pos(Vector2(spot))
                d.player.velocity = Vector2.ZERO
                d._wall_bump_gate = 0.0
                d._cam_anchor = d.player.position
                (d._camera as Camera2D).reset_smoothing()
                await frames(3)
                for press in ["move_left", "move_right", "move_up", "move_down"]:
                        Input.action_press(press)
                        var bumped := false
                        for i in range(30):
                                await frames(1)
                                if d._wall_bump_gate > 0.0:
                                        bumped = true
                                        break
                        Input.action_release(press)
                        if bumped:
                                await snap(SHOT_DIR + "/step55_wall_bump.png")
                                break
        else:
                print("    (стена не найдена — упор пропущен)")

        d.queue_free()
        get_tree().quit(0)
