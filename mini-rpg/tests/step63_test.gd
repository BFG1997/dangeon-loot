## ЭТАП 63 — приёмочный тест задачи 5 (продолжение): мир —
## варьирование тайлов + свет + туман космоса.
##   1. Атлас world_tiles.png: 11 вариантов в рядах 3-4 непустые и
##      отличаются от базовых тайлов; ряды 0-2 прежние (по .import-хэшу
##      не проверить headless — проверяем сравнением с эталонами из
##      генератора: варианты должны существовать и не совпадать с базой).
##   2. Покраска Ground: пулы вариантов по хэшу клетки — у больших
##      поверхностей (мрамор c, земля запятая, трава, брусчатка d)
##      встречаются >= 3 разных атлас-координат; покраска клетки
##      совпадает с расчётной (детерминизм: coord = pool[hash % size]).
##   3. Твёрдые символы вариантов НЕ имеют: покрашены ровно базой.
##   4. Все координаты пулов существуют в источнике тайлсета.
##   5. Вечерний тон: CanvasModulate «Air» в контенте мира, цвет
##      AIR_TINT (не белый); «Хмель» бомжа создаёт свой DrinkAir и
##      цвет Air не трогает.
##   6. Свет пропов: у 26 источников (факелы 5, жаровни 2, горн, фонари 6,
##      кристаллы 9, фонтан, луна, планета) есть дочерний Glow с
##      аддитивным материалом; факел — тёплый, кристалл Зорана —
##      фиолетовый, обычный кристалл — голубой.
##   7. Окна замка (W на карте): по свечению на каждое, позиции совпадают.
##   8. Свет героя: Glow за спрайтом (ниже по z), аддитивный.
##   9. Туман космоса: 10 полос, каждая над клеткой космоса (V/1-6),
##      альфа в пределах дыхания, своя текстура fog_wisp.
##  10. Мир цел: 6 NPC, игрок, тайлмап полный.
## Запуск: godot --headless --path . res://tests/step63_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func _ready() -> void:
        print("=== STEP63 TEST (задача 5: мир — вариации, свет, туман) ===")
        Saves.wipe_all_slots()
        Game.meta["last_slot"] = 0
        Game.save_meta()
        Game.new_run(1, "barbarian")

        # ============ 1. атлас: варианты непустые и отличаются от базы ============
        var atlas: Texture2D = load("res://assets/tilesets/world_tiles.png")
        var img: Image = atlas.get_image()
        var pairs := {
                Vector2i(0, 3): Vector2i(0, 1), Vector2i(1, 3): Vector2i(1, 1),
                Vector2i(2, 3): Vector2i(2, 1), Vector2i(3, 3): Vector2i(3, 1),
                Vector2i(4, 3): Vector2i(4, 1), Vector2i(5, 3): Vector2i(5, 1),
                Vector2i(6, 3): Vector2i(5, 1), Vector2i(7, 3): Vector2i(6, 1),
                Vector2i(0, 4): Vector2i(0, 1), Vector2i(3, 4): Vector2i(3, 1),
                Vector2i(5, 4): Vector2i(5, 1),
        }
        var variants_ok := true
        var variants_diff := true
        for v in pairs:
                var src := Rect2i(v.x * 16, v.y * 16, 16, 16)
                var timg := img.get_region(src)
                var nonempty := false
                for yy in range(16):
                        for xx in range(16):
                                if timg.get_pixel(xx, yy).a > 0.0:
                                        nonempty = true
                                        break
                        if nonempty:
                                break
                if not nonempty:
                        variants_ok = false
                var b := img.get_region(Rect2i(pairs[v].x * 16, pairs[v].y * 16, 16, 16))
                if timg.get_data() == b.get_data():
                        variants_diff = false
        check("1а. все 11 вариантов тайлов непустые", variants_ok)
        check("1б. каждый вариант отличается от базового", variants_diff)

        # ============ 2-4. покраска мира ============
        var world: Node2D = (load("res://scenes/world/world.tscn")
                as PackedScene).instantiate()
        add_child(world)
        world._mouse_scheme = false
        await get_tree().process_frame
        await get_tree().process_frame

        var ground: TileMapLayer = world.get_node(
                "WalkScreen/WalkViewport/WorldContent/Ground")
        check("2а. тайлмап полный", ground.get_used_cells().size()
                == WorldMap.MAP_W * WorldMap.MAP_H)

        var distinct := {"c": {}, ",": {}, ".": {}, "d": {}}
        for y in range(WorldMap.MAP_H):
                for x in range(WorldMap.MAP_W):
                        var symbol: String = WorldMap.MAP[y][x]
                        if distinct.has(symbol):
                                distinct[symbol][ground.get_cell_atlas_coords(
                                        Vector2i(x, y))] = true
        check("2б. мрамор замка: >= 3 вариантов", distinct["c"].size() >= 3)
        check("2в. земля двора: >= 2 вариантов", distinct[","].size() >= 2)
        check("2г. трава: >= 3 вариантов", distinct["."].size() >= 3)
        check("2д. брусчатка: >= 3 вариантов", distinct["d"].size() >= 3)

        # детерминизм: покраска клетки == pool[hash % size]
        var paint_ok := true
        var solid_ok := true
        for y in range(0, WorldMap.MAP_H, 7):
                for x in range(0, WorldMap.MAP_W, 5):
                        var symbol: String = WorldMap.MAP[y][x]
                        var coord: Vector2i = ground.get_cell_atlas_coords(Vector2i(x, y))
                        if WorldMap.SOLID_TILES.contains(symbol):
                                if coord != WorldMap.TILE_ATLAS[symbol]:
                                        solid_ok = false
                        elif world.TILE_VARIANTS.has(symbol):
                                var pool: Array = world.TILE_VARIANTS[symbol]
                                if coord != pool[world._world_cell_hash(x, y) % pool.size()]:
                                        paint_ok = false
                        elif coord != WorldMap.TILE_ATLAS[symbol]:
                                paint_ok = false
        check("2е. покраска детерминирована (пул по хэшу клетки)", paint_ok)
        check("3. твёрдые символы — ровно базовые тайлы", solid_ok)

        # все координаты пулов существуют в источнике
        var source: TileSetAtlasSource = ground.tile_set.get_source(0) \
                as TileSetAtlasSource
        var pool_ok := true
        for symbol in world.TILE_VARIANTS:
                for coord in world.TILE_VARIANTS[symbol]:
                        if not source.has_tile(coord):
                                pool_ok = false
        check("4. все тайлы пулов есть в источнике", pool_ok)

        # ============ 5. вечерний тон ============
        var air: CanvasModulate = world._world.get_node_or_null("Air") \
                as CanvasModulate
        check("5а. CanvasModulate «Air» в контенте мира", air != null)
        check("5б. тон Air — приглушённый (не белый)", air != null
                and air.color == world.AIR_TINT and air.color != Color.WHITE)
        # Хмель бомжа: свой DrinkAir, Air не трогает
        world._ctrl_drink_visual(1.0)
        await get_tree().process_frame
        check("5в. Хмель создаёт свой DrinkAir", world._drink_air != null
                and world._drink_air.name == "DrinkAir")
        check("5г. Air при Хмеле не меняется", air != null
                and air.color == world.AIR_TINT)

        # ============ 6. свет пропов ============
        var prop_glows := 0
        for child in world._entities.get_children():
                if String(child.name).begins_with("Prop_") \
                                and child.get_node_or_null("Glow") != null:
                        prop_glows += 1
        check("6а. у 26 пропов-источников есть Glow", prop_glows == 26)
        var torch_glow: Sprite2D = world._entities.get_node_or_null(
                "Prop_torch_0/Glow") as Sprite2D
        check("6б. факел: тёплое аддитивное свечение", torch_glow != null
                and torch_glow.material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD
                and torch_glow.modulate.r > torch_glow.modulate.b)
        var zoran_glow: Sprite2D = world._entities.get_node_or_null(
                "Prop_crystal_zoran_l/Glow") as Sprite2D
        check("6в. кристалл Зорана: фиолетовый", zoran_glow != null
                and zoran_glow.modulate.b > zoran_glow.modulate.r)
        var cyan_glow: Sprite2D = world._entities.get_node_or_null(
                "Prop_crystal_0/Glow") as Sprite2D
        check("6г. обычный кристалл: голубой", cyan_glow != null
                and cyan_glow.modulate.b > cyan_glow.modulate.r)
        var lantern_glow: Sprite2D = world._entities.get_node_or_null(
                "Prop_lantern_0/Glow") as Sprite2D
        check("6д. фонарь со свечением", lantern_glow != null)

        # ============ 7. окна замка ============
        var w_count := 0
        for y in range(WorldMap.MAP_H):
                for x in range(WorldMap.MAP_W):
                        if WorldMap.MAP[y][x] == "W":
                                w_count += 1
        var windows := 0
        var windows_on_w := true
        for child in world._world.get_children():
                if String(child.name).begins_with("WindowGlow_"):
                        windows += 1
                        var tile: Vector2 = (child.position / float(WorldMap.TILE_SIZE)).floor()
                        if not (tile.x >= 0 and tile.y >= 0
                                        and tile.x < WorldMap.MAP_W and tile.y < WorldMap.MAP_H
                                        and WorldMap.MAP[tile.y][tile.x] == "W"):
                                windows_on_w = false
        check("7а. по свече­нию на каждое окно (%d)" % w_count,
                windows == w_count and w_count > 0)
        check("7б. свечения окон стоят на клетках W", windows_on_w)

        # ============ 8. свет героя ============
        var hero_glow: Sprite2D = world.player.get_node_or_null("Glow") \
                as Sprite2D
        check("8а. у героя есть Glow", hero_glow != null)
        check("8б. свет героя аддитивный и за спрайтом",
                hero_glow != null
                and hero_glow.material.blend_mode
                == CanvasItemMaterial.BLEND_MODE_ADD
                and hero_glow.get_index() < world._player_sprite.get_index())

        # ============ 9. туман космоса ============
        var fog: Node2D = world._world.get_node_or_null("VoidFog")
        check("9а. слой VoidFog существует", fog != null)
        var wisps := 0
        var over_void := true
        var alpha_ok := true
        if fog != null:
                for spr in fog.get_children():
                        wisps += 1
                        var tile: Vector2 = (spr.position / float(WorldMap.TILE_SIZE)).floor()
                        var s: String = WorldMap.MAP[tile.y][tile.x]
                        if not (s == "V" or (s >= "1" and s <= "6")):
                                over_void = false
                        if spr.modulate.a < 0.1 or spr.modulate.a > 0.45:
                                alpha_ok = false
        check("9б. 10 полос тумана", wisps == 10)
        check("9в. весь туман над клетками космоса", over_void)
        check("9г. альфа тумана в рамках дыхания", alpha_ok)

        # ============ 10. мир цел ============
        check("10а. игрок создан", world.player != null)
        check("10б. 6 NPC", world._npcs.size() == 6)

        world.free()
        await get_tree().process_frame
        if failures == 0:
                print("STEP63: ВСЁ ОК")
        else:
                print("STEP63: ПРОВАЛОВ — ", failures)
        get_tree().quit(0 if failures == 0 else 1)
