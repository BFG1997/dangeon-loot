## ШАГ 61 — приёмочный тест задачи 4 «Перекат (воин/бомж/варвар)»:
##   - двойной тап направления = ПЕРЕКАТ у воина/варвара/бомжа (человеческая
##     форма): кувырок ~47 px со своими i-frames и кулдауном;
##   - приём ПРОБЕЛА не тратится (Рывок воина / Пинок варвара / Хмель бомжа
##     остаются на своих кнопках);
##   - маг: двойной тап — телепорт (blink) как прежде; колдуны — нет;
##   - оборотень (форма бомжа) не перекатывается;
##   - кулдаун переката не даёт спамить; в стену перекат не проваливается;
##   - подсказка HUD упоминает перекат у физклассов.
## Запуск: godot --headless --path . res://tests/step61_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
	print("[OK] " if ok else "[FAIL] ", label)
	if not ok:
		failures += 1

func frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func load_dungeon(hero: String, sd: int) -> Node2D:
	Game.new_run(1, hero)
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(sd)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	return d

func _ready() -> void:
	print("=== STEP61 TEST (задача 4: перекат воин/бомж/варвар) ===")
	# свежая сессия: прошлые прогоны тестов оставляют сейв (hero_id и пр.)
	Saves.wipe_all_slots()

	# ============ 1. доступность по классам (без сцены) ============
	var werewolf_saved: bool = Game.werewolf_active
	Game.werewolf_active = false
	Game.hero_id = "warrior"   # из сейва прошлого прогона может быть любой класс
	check("1а. воин перекатывается", Combat.can_roll())
	Game.hero_id = "barbarian"
	check("1б. варвар перекатывается", Combat.can_roll())
	Game.hero_id = "bum"
	check("1в. бомж перекатывается", Combat.can_roll())
	Game.werewolf_active = true
	check("1г. оборотень НЕ перекатывается", not Combat.can_roll())
	Game.werewolf_active = false
	Game.hero_id = "mage"
	check("1д. маг НЕ перекатывается", not Combat.can_roll())
	Game.hero_id = "necromancer"
	check("1е. некромант НЕ перекатывается", not Combat.can_roll())
	Game.hero_id = "demonologist"
	check("1ж. демоноолог НЕ перекатывается", not Combat.can_roll())
	Game.werewolf_active = werewolf_saved

	# ============ 2. физика переката (воин) ============
	var d: Node2D = await load_dungeon("warrior", 7231)
	check("2а. воин загружен", Game.hero_id == "warrior")
	# враги не должны помешать замерам (герой не должен умереть)
	Game.hp = 999
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 1000000
		f["aggro"] = false
		f["speed_override"] = 0.0
	var spot := Vector2.INF
	for scan in range(1500):
		var t := Vector2i(randi_range(6, DungeonBestiary.MAP_W - 7),
			randi_range(6, DungeonBestiary.MAP_H - 7))
		if DungeonBestiary.SOLID.contains(String(d._grid[t.y][t.x])):
			continue
		var c: Vector2 = d.iso_pos(Vector2(t)) + Vector2(0, 2)
		if d._tile_is_solid(c) or d._tile_is_solid(c + Vector2(60, 0)) \
				or d._tile_is_solid(c + Vector2(-60, 0)):
			continue
		if Combat.line_clear(d, c, c + Vector2(60, 0)) \
				and Combat.line_clear(d, c, c + Vector2(-60, 0)):
			spot = c
			break
	check("2б. чистая площадка найдена", spot.is_finite())
	if spot.is_finite():
		d.player.position = spot
		d._last_dir_taps.clear()
		# одиночный тап — ничего
		var solo := Combat.on_direction_tap(d, &"move_right")
		check("2в. одиночный тап — не перекат", not solo \
			and float(d._dash_time) <= 0.0)
		# двойной тап вправо — перекат
		var rolled := Combat.on_direction_tap(d, &"move_right")
		var t0: float = d._dash_time
		var ifr: float = Game.hero_iframes_left()
		check("2г. двойной тап — перекат стартовал", rolled \
			and t0 > 0.0 and bool(d._dash_is_roll))
		check("2д. i-frames переката выданы", ifr >= 0.25)
		var before: Vector2 = d.player.position
		await frames(20)
		var moved: float = d.player.position.distance_to(before)
		check("2е. перекат сместил героя (%.0f px, план ~47 + юз)" % moved,
			moved >= 25.0 and moved <= 95.0)
		check("2ж. после переката герой на полу",
			not d._tile_is_solid(d.player.position))
		check("2з. перекат идёт вправо (по тапу)",
			d.player.position.x > before.x + 20.0)
		# кулдаун 1.2 c = 72 кадра; после кувырка уже 20 — ждём ещё 40
		await frames(40)
		# кулдаун: сразу второй — нельзя
		d._last_dir_taps.clear()
		var too_soon := Combat.on_direction_tap(d, &"move_right")
		check("2и. по кулдауну второй перекат не стартует",
			not too_soon and float(d._roll_cd) > 0.0)
		await frames(90)
		d._last_dir_taps.clear()
		var t1 := Combat.on_direction_tap(d, &"move_right")
		var again := Combat.on_direction_tap(d, &"move_right")
		check("2к. после кулдауна перекат снова готов", again \
			and float(d._dash_time) > 0.0)
		await frames(20)

		# приём пробела НЕ потрачен перекатом
		check("2л. приём пробела не потрачен (Рывок готов)",
			float(d._dash_cd) <= 0.0)
		var dash_started := Combat.start_dash(d, Vector2(1, 0))
		check("2м. Рывок воина по-прежнему работает", dash_started \
			and not bool(d._dash_is_roll))
		await frames(20)

		# перекат в стену: не проваливается, замедляется
		var wall_t := Vector2i(-1, -1)
		for y in range(2, DungeonBestiary.MAP_H - 2):
			for x in range(3, DungeonBestiary.MAP_W - 3):
				if DungeonBestiary.SOLID.contains(String(d._grid[y][x])) \
						and not DungeonBestiary.SOLID.contains(
						String(d._grid[y + 1][x])):
					wall_t = Vector2i(x, y)
					break
			if wall_t.x >= 0:
				break
		if wall_t.x >= 0:
			var wall_pos: Vector2 = d.iso_pos(Vector2(wall_t))
			d.player.position = wall_pos + Vector2(0, 12)
			d._roll_cd = 0.0
			d._dash_time = 0.0
			d._last_dir_taps.clear()
			var wall_roll := Combat.on_direction_tap(d, &"move_up")
			await frames(25)
			check("2н. перекат в стену: герой не в стене",
				not d._tile_is_solid(d.player.position))
			check("2о. перекат в стену: кувырок завершился",
				float(d._dash_time) <= 0.0)

	# ============ 3. подсказка HUD ============
	var hint := Controls.get_hud_hint(false, "", "", "")
	check("3а. подсказка упоминает перекат", hint.contains("перекат"))

	# ============ 4. маг: двойной тап = телепорт (как прежде) ============
	var m: Node2D = await load_dungeon("mage", 7232)
	check("4а. маг загружен", Game.hero_id == "mage")
	var mspot: Vector2 = m.player.position
	m._last_dir_taps.clear()
	Combat.on_direction_tap(m, &"move_right")
	var blinked := Combat.on_direction_tap(m, &"move_right")
	await frames(3)
	var mdist: float = m.player.position.distance_to(mspot)
	check("4б. двойной тап мага — телепорт (~48 px, не перекат)",
		blinked and not bool(m._dash_is_roll) \
		and mdist > 20.0 and mdist < 80.0)

	print("STEP61 TEST: ПРОВАЛОВ: ", failures)
	get_tree().quit(0 if failures == 0 else 1)
