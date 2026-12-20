## ЭТАП 64 — приёмочный тест задачи 5 (продолжение): портреты 128x128
## ключевых NPC/боссов + укрупнённая рамка диалога.
##   1. Активы: lira/demon/boss_cthulhu/boss_shub/queen_night/cultist_overlord
##      — 128x128; прочие (герои, обычные NPC) — прежние 64x64.
##   2. Рамка диалога: слот портрета 160, кайма 4, PANEL_MIN_H 208,
##      шрифты 17/11/15/11, кнопка ТОРГОВАТЬ 120x32.
##   3. Диалог открывается с 128-портретом: текстура 128, слот >= 160,
##      панель >= 208 и не уходит за низ (offset_bottom == -reserve).
##   4. Пути портретов боссов из DungeonBestiary загружаются (все).
##   5. Мир цел: 6 NPC, игрок.
## Запуск: godot --headless --path . res://tests/step64_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func _ready() -> void:
        print("=== STEP64 TEST (портреты 128 + рамка диалога) ===")
        Saves.wipe_all_slots()
        Game.meta["last_slot"] = 0
        Game.save_meta()
        Game.new_run(1, "barbarian")

        # ============ 1. размеры активов ============
        var big := ["lira", "demon", "boss_cthulhu", "boss_shub",
                "queen_night", "cultist_overlord"]
        var sizes_ok := true
        for cid in big:
                var tex: Texture2D = load("res://assets/sprites/portraits/%s.png" % cid)
                if tex == null or tex.get_size() != Vector2(128, 128):
                        sizes_ok = false
        check("1а. 6 ключевых портретов — 128x128", sizes_ok)
        var small := ["warrior", "mage", "gura", "zlus", "glot", "zoran", "door"]
        var small_ok := true
        for cid in small:
                var tex: Texture2D = load("res://assets/sprites/portraits/%s.png" % cid)
                if tex == null or tex.get_size() != Vector2(64, 64):
                        small_ok = false
        check("1б. прочие портреты — прежние 64x64", small_ok)

        # ============ 2. рамка диалога ============
        var world: Node2D = (load("res://scenes/world/world.tscn")
                as PackedScene).instantiate()
        add_child(world)
        world._mouse_scheme = false
        await get_tree().process_frame
        await get_tree().process_frame
        var d: CanvasLayer = world._dialogue
        check("2а. слот портрета 160", d.PORTRAIT_SLOT == 160.0
                and d._portrait.custom_minimum_size == Vector2(160, 160))
        check("2б. минимальная высота панели 208", d.PANEL_MIN_H == 208.0)
        check("2в. шрифт имени 17",
                d._name_label.get_theme_font_size("font_size") == 17)
        check("2г. шрифт роли 11",
                d._role_label.get_theme_font_size("font_size") == 11)
        check("2д. шрифт текста 15",
                d._text_label.get_theme_font_size("font_size") == 15)
        check("2е. кнопка ТОРГОВАТЬ 120x32",
                d._trade_button.custom_minimum_size == Vector2(120, 32))

        # ============ 3. диалог с 128-портретом ============
        var lira_npc: Dictionary = {}
        for npc in WorldMap.NPCS:
                if npc["id"] == "lira":
                        lira_npc = npc
        d.open(lira_npc)
        await get_tree().process_frame
        await get_tree().process_frame
        check("3а. текстура портрета 128", d._portrait.texture != null
                and d._portrait.texture.get_size() == Vector2(128, 128))
        check("3б. портрет занимает слот >= 158",
                d._portrait.size.x >= 158.0 and d._portrait.size.y >= 158.0)
        check("3в. панель не ниже минимума",
                d._panel.size.y >= 206.0)
        check("3г. низ панели на резерве консоли",
                absf(d._panel.offset_bottom + d.bottom_reserve) < 0.5)
        # длинная реплика не ломает рамку
        d.open({"name": "Тест", "role": "роль", "portrait":
                "res://assets/sprites/portraits/demon.png",
                "lines": ["Длинная проверочная реплика, чтобы текстовая колонка "
                        + "переносилась на несколько строк и панель выросла вверх, "
                        + "но не уехала за нижний край экрана и не накрыла консоль."] })
        await get_tree().process_frame
        await get_tree().process_frame
        var view_h: float = d.get_viewport().get_visible_rect().size.y
        check("3д. длинный текст: панель в пределах экрана",
                d._panel.size.y <= 462.0
                and d._panel.get_rect().position.y >= 0.0
                and d._panel.get_rect().end.y <= view_h)
        check("3е. демон: портрет 128 в диалоге", d._portrait.texture != null
                and d._portrait.texture.get_size() == Vector2(128, 128))
        d.close()

        # ============ 4. пути боссов загружаются ============
        var boss_ok := true
        var all_foes: Array = []
        all_foes.append_array(DungeonBestiary.FOES)
        all_foes.append_array(DungeonBestiary.FOES_2)
        all_foes.append_array(DungeonBestiary.FOES_3)
        all_foes.append_array(DungeonBestiary.FOES_4)
        for foe in all_foes:
                if foe.has("portrait"):
                        var tex: Texture2D = load(String(foe["portrait"]))
                        if tex == null:
                                boss_ok = false
        check("4. все портреты боссов из бестиария загружаются", boss_ok)

        # ============ 5. мир цел ============
        check("5а. игрок создан", world.player != null)
        check("5б. 6 NPC", world._npcs.size() == 6)

        world.free()
        await get_tree().process_frame
        if failures == 0:
                print("STEP64: ВСЁ ОК")
        else:
                print("STEP64: ПРОВАЛОВ — ", failures)
        get_tree().quit(0 if failures == 0 else 1)
