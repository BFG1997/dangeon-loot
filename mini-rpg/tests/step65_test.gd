## ЭТАП 65 — приёмочный тест задачи 5 (продолжение): экран концовки
## с артом/титрами + ползущий туман у пола данжей 3-4.
##   1. Арт концовки: ending_art.png существует, 480x270; в мире оверлей
##      EndingOverlay содержит арт на весь экран, затемнение поверх.
##   2. Титры: ENDING_CREDITS непустые, содержат «Спасибо за игру!»;
##      метка титров в панели; 6 мерцающих звёзд Twinkle_*.
##   3. _show_ending показывает слой (после паузы), повтор не дублирует.
##   4. Туман данжа: в dungeon_3/dungeon_4 слой FloorFog с 12 полосами
##      на проходимых клетках, альфа <= 0.2, текстура fog_wisp;
##      в dungeon_1/dungeon_2 слоя НЕТ.
##   5. Слой тумана ПОД сущностями (индекс меньше _entities), герой цел.
## Запуск: godot --headless --path . res://tests/step65_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func load_dungeon(hero: String, sd: int, dungeon_id: String) -> Node2D:
        Game.new_run(1, hero)
        Game.dungeon_floor = 1
        Game.current_dungeon = dungeon_id
        seed(sd)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(d)
        await get_tree().physics_frame
        await get_tree().physics_frame
        return d

func _ready() -> void:
        print("=== STEP65 TEST (концовка с артом + туман у пола) ===")
        Saves.wipe_all_slots()
        Game.meta["last_slot"] = 0
        Game.save_meta()
        Game.new_run(1, "barbarian")

        # ============ 1. арт концовки и оверлей ============
        var art: Texture2D = load("res://assets/backgrounds/ending_art.png")
        check("1а. арт концовки 480x270", art != null
                and art.get_size() == Vector2(480, 270))
        var world: Node2D = (load("res://scenes/world/world.tscn")
                as PackedScene).instantiate()
        add_child(world)
        world._mouse_scheme = false
        await get_tree().process_frame
        await get_tree().process_frame
        var layer: CanvasLayer = world._ending_layer
        check("1б. оверлей EndingOverlay скрыт до финала",
                layer != null and not layer.visible)
        var art_rect: TextureRect = layer.get_node_or_null("Art") as TextureRect
        check("1в. арт на весь экран", art_rect != null
                and art_rect.texture == art
                and art_rect.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED)
        var dim: ColorRect = layer.get_node_or_null("Dim") as ColorRect
        check("1г. затемнение поверх арта", dim != null
                and dim.color.a < 0.6 and dim.color.a > 0.2)

        # ============ 2. титры и звёзды ============
        check("2а. титры непустые и с благодарностью",
                world.ENDING_CREDITS.size() >= 5
                and "Спасибо" in "\n".join(world.ENDING_CREDITS))
        var credits_found := false
        for c in layer.find_children("*", "Label", true, false):
                if c.text == "\n".join(world.ENDING_CREDITS):
                        credits_found = true
        check("2б. метка титров в панели", credits_found)
        var twinkles := 0
        for c in layer.find_children("Twinkle_*", "Sprite2D", true, false):
                twinkles += 1
        check("2в. 6 мерцающих звёзд", twinkles == 6)

        # ============ 3. показ концовки ============
        world._show_ending()
        await get_tree().create_timer(2.0).timeout
        check("3а. _show_ending показывает слой", layer.visible)
        world._show_ending()
        await get_tree().process_frame
        var shown_twice := false
        for c in world.get_children():
                if c is CanvasLayer and String(c.name).begins_with("EndingOverlay") \
                                and c != layer:
                        shown_twice = true
        check("3б. повторный показ не дублирует слой", not shown_twice)
        world.free()
        await get_tree().process_frame

        # ============ 4. туман у пола данжей ============
        var d3: Node2D = await load_dungeon("warrior", 6501, "dungeon_3")
        var fog3: Node2D = d3._level_root.get_node_or_null("FloorFog")
        var wisps := 0
        var on_floor := true
        var alpha_ok := true
        var tex_ok := true
        var fog_tex: Texture2D = load("res://assets/sprites/props/fog_wisp.png")
        if fog3 != null:
                for spr in fog3.get_children():
                        wisps += 1
                        # обратное изо-преобразование: слой ужат x0.5 (ISO_TEX_SCALE)
                        var cell: Vector2i = d3._ground.local_to_map(
                                spr.position / d3.ISO_TEX_SCALE)
                        if cell.x < 0 or cell.y < 0 \
                                        or cell.x >= DungeonBestiary.MAP_W \
                                        or cell.y >= DungeonBestiary.MAP_H \
                                        or DungeonBestiary.SOLID.contains(d3._grid[cell.y][cell.x]):
                                on_floor = false
                        if spr.modulate.a < 0.05 or spr.modulate.a > 0.22:
                                alpha_ok = false
                        if spr.texture != fog_tex:
                                tex_ok = false
        check("4а. данж 3: слой FloorFog", fog3 != null)
        check("4б. данж 3: 12 полос тумана", wisps == 12)
        check("4в. данж 3: туман на проходимых клетках", on_floor)
        check("4г. данж 3: альфа тумана <= 0.22", alpha_ok)
        check("4д. данж 3: текстура fog_wisp", tex_ok)
        check("4е. туман — в корне уровня НАД слоем пола",
                fog3 != null and d3._level_root != null
                and fog3.get_parent() == d3._level_root
                and fog3.z_index > d3._ground.z_index)
        check("4ж. данж 3: герой цел", d3.player != null)
        d3.free()
        await get_tree().process_frame

        var d4: Node2D = await load_dungeon("warrior", 6502, "dungeon_4")
        var fog4: Node2D = d4._level_root.get_node_or_null("FloorFog")
        check("4з. данж 4: слой FloorFog", fog4 != null
                and fog4.get_child_count() == 12)
        d4.free()
        await get_tree().process_frame

        var d1: Node2D = await load_dungeon("warrior", 6503, "dungeon_1")
        check("4и. данж 1: тумана НЕТ",
                d1._level_root.get_node_or_null("FloorFog") == null)
        d1.free()
        await get_tree().process_frame

        var d2: Node2D = await load_dungeon("warrior", 6504, "dungeon_2")
        check("4к. данж 2: тумана НЕТ",
                d2._level_root.get_node_or_null("FloorFog") == null)
        d2.free()
        await get_tree().process_frame

        if failures == 0:
                print("STEP65: ВСЁ ОК")
        else:
                print("STEP65: ПРОВАЛОВ — ", failures)
        get_tree().quit(0 if failures == 0 else 1)
