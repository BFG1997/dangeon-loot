## Зонд 59: разбор «вдоль стены скользит» (step41 секция 3б).
## Запуск: godot --headless --path . res://tests/probe_step59_slide.tscn
extends Node

func _ready() -> void:
        print("=== PROBE 59: скольжение вдоль стены (step41 3б) ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(4123)
        var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(dungeon)
        await get_tree().physics_frame
        await get_tree().physics_frame

        var wall_t := Vector2i(-1, -1)
        for y in range(1, DungeonBestiary.MAP_H - 2):
                for x in range(3, DungeonBestiary.MAP_W - 3):
                        var t := Vector2i(x, y)
                        var straight := true
                        for w in range(-3, 4):
                                if DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 1][x + w])) \
                                                or DungeonBestiary.SOLID.contains(String(dungeon._grid[y + 2][x + w])):
                                        straight = false
                                        break
                        if straight and DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])):
                                wall_t = t
                                break
                if wall_t.x >= 0:
                        break
        print("стена: ", wall_t, " символ='",
                String(dungeon._grid[wall_t.y][wall_t.x]), "'")
        var wall_pos: Vector2 = dungeon.iso_pos(Vector2(wall_t)) + Vector2(0, 2)
        print("wall_pos=", wall_pos, " prop на клетке=",
                dungeon._prop_cells.has(wall_t))
        # окружение точки старта героя
        var hero_start: Vector2 = wall_pos + Vector2(0, 12)
        var ht: Vector2i = dungeon._tile_at(hero_start)
        print("старт героя: ", hero_start, " клетка=", ht, " символ='",
                String(dungeon._grid[ht.y][ht.x]), "' prop=",
                dungeon._prop_cells.has(ht))
        for dy in range(-2, 3):
                var row := ""
                for dx in range(-3, 4):
                        var c := Vector2i(ht.x + dx, ht.y + dy)
                        var ch := String(dungeon._grid[c.y][c.x])
                        if c == ht:
                                row += "[H]"
                        else:
                                row += ch
                print("   ", row)
        dungeon.player.position = hero_start
        var before: Vector2 = dungeon.player.position
        for i in range(30):
                dungeon.player.velocity = Vector2(-95.0, -6.0)
                (dungeon.player as CharacterBody2D).move_and_slide()
        var moved: Vector2 = dungeon.player.position - before
        print("смещение: ", moved, " |x|=", absf(moved.x), " |y|=", absf(moved.y))
        get_tree().quit(0)
