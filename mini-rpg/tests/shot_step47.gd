## ШАГ 47 — съёмка БЕЗОПАСНОСТИ СТЕН в РЕАЛЬНОЙ игре (opengl3):
## враг догоняет героя В ОБХОД стены (кадры маршрута), союзник-призыв
## обходит стену к врагу и к герою, отбрасывание гасится об стену.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step47.tscn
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

func calm_all(d, except: Dictionary = {}) -> void:
        for f in d._foes:
                if not except.is_empty() \
                                and (f["node"] as Node2D) == (except["node"] as Node2D):
                        continue
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
                f["speed_override"] = 0.0

func far_floor_point(d, from: Vector2, min_d: float) -> Vector2:
        for i in range(600):
                var p := Vector2(randf_range(40.0,
                        float(DungeonBestiary.MAP_W) * 16.0),
                        randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0))
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and p.distance_to(from) > min_d \
                                and not FoeNav.find_path(d, from, p).is_empty():
                        return p
        return from + Vector2(60, 20)

## Стена с полом по обе стороны; обе точки достижимы от from.
func find_wall(d, from: Vector2) -> Dictionary:
        for y in range(2, DungeonBestiary.MAP_H - 2):
                for x in range(2, DungeonBestiary.MAP_W - 2):
                        if String(d._grid[y][x]) != "#":
                                continue
                        var front_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x - 1]))
                        var back_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x + 1]))
                        if not front_free or not back_free:
                                continue
                        var fp: Vector2 = d.iso_pos(Vector2(x - 1, y)) + Vector2(0, 2)
                        var bp: Vector2 = d.iso_pos(Vector2(x + 1, y)) + Vector2(0, 2)
                        if FoeNav.find_path(d, from, fp).is_empty() \
                                        or FoeNav.find_path(d, from, bp).is_empty():
                                continue
                        if FoeNav.find_path(d, fp, bp).is_empty():
                                continue
                        return {"front": fp, "back": bp, "wall": Vector2i(x, y)}
        return {}

func _ready() -> void:
        print("=== SHOT STEP47 (wall safety, opengl3) ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(4711)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().create_timer(1.2).timeout
        print("hero: ", d.player.position)

        # ---------- 1. враг обходит стену к герою ----------
        var w := find_wall(d, d.player.position)
        print("wall: ", w)
        if not w.is_empty():
                calm_all(d)
                var foe: Dictionary = d._foes[0]
                var fnode: Node2D = foe["node"]
                fnode.position = w["back"]
                foe["home"] = fnode.position
                foe["aggro"] = true
                foe["seen_pos"] = d.player.position
                foe["sees_now"] = false
                d.player.position = w["front"]
                await frames(2)
                await snap(SHOT_DIR + "/step47_foe_detour_start.png")
                var frames_wait := 0
                for i in range(900):
                        await get_tree().physics_frame
                        frames_wait = i
                        if fnode.position.distance_to(d.player.position) <= 20.0:
                                break
                print("foe reached in ", frames_wait, " frames, dist=",
                        fnode.position.distance_to(d.player.position))
                await snap(SHOT_DIR + "/step47_foe_detour_arrived.png")

        # ---------- 2. союзник обходит стену к врагу ----------
        var w2 := find_wall(d, d.player.position)
        if not w2.is_empty():
                var foe2: Dictionary = d._foes[1] if d._foes.size() > 1 \
                        else d._foes[0]
                for other in d._foes:
                        if (other["node"] as Node2D) != (foe2["node"] as Node2D):
                                other["stun_until"] = Time.get_ticks_msec() + 1000000
                                other["aggro"] = false
                                other["sees_now"] = false
                                other["speed_override"] = 0.0
                                (other["node"] as Node2D).position = \
                                        far_floor_point(d, d.player.position, 400.0)
                var ally: Dictionary = Minions.spawn_ally(d,
                        Minions.build_undead_rec(foe2["def"], 60))
                var anode: Node2D = ally["node"]
                d.player.position = w2["front"]
                anode.position = w2["front"]
                ally["last_good"] = anode.position
                (foe2["node"] as Node2D).position = w2["back"]
                foe2["stun_until"] = Time.get_ticks_msec() + 1000000
                foe2["aggro"] = false
                foe2["sees_now"] = false
                foe2["speed_override"] = 0.0
                await frames(2)
                await snap(SHOT_DIR + "/step47_ally_detour_start.png")
                for i in range(900):
                        await get_tree().physics_frame
                        if anode.position.distance_to(
                                        (foe2["node"] as Node2D).position) \
                                        <= float(ally["attack_range"]) * 1.3:
                                break
                print("ally reached foe, dist=", anode.position.distance_to(
                        (foe2["node"] as Node2D).position))
                await snap(SHOT_DIR + "/step47_ally_detour_arrived.png")
                anode.queue_free()
                d._minions.erase(ally)

        # ---------- 3. отбрасывание гасится об стену ----------
        var foe3: Dictionary = d._foes[0]
        var fnode3: Node2D = foe3["node"]
        fnode3.position = d.player.position + Vector2(0, -26)
        foe3["stun_until"] = 0
        d.player.position = fnode3.position + Vector2(0, 30)
        FoeAi.knockback_foe(d, foe3, 90.0)
        await frames(4)
        await snap(SHOT_DIR + "/step47_knockback.png")
        await frames(50)
        await snap(SHOT_DIR + "/step47_knockback_settled.png")
        print("knockback done, foe on floor: ",
                not d._tile_is_solid(fnode3.position))
        print("SHOTS DONE")
        get_tree().quit(0)
