## ШАГ 62 — приёмочный тест задачи 5 (графика): кувырок куклы на перекате.
##   - roll() запускает позу кувырка: торс складывается (rotation.x растёт
##     до ~1.15 rad), руки/ноги поджимаются, КОРЕНЬ строго вертикален и
##     низ модели остаётся в Y=0 (ШАГ 58 — вертикаль у стен);
##   - поза мягко разворачивается по синусу и исчезает за ~0.22 с;
##   - в сцене перекат (двойной тап) запускает кувырок у куклы героя.
## Запуск: godot --headless --path . res://tests/step62_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
	print("[OK] " if ok else "[FAIL] ", label)
	if not ok:
		failures += 1

func frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _ready() -> void:
	print("=== STEP62 TEST (кувырок куклы на перекате) ===")
	Saves.wipe_all_slots()
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(62)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Game.hp = 999
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 1000000
		f["aggro"] = false
		f["speed_override"] = 0.0

	var doll := d._player_sprite as CharDoll
	check("1а. кукла героя — CharDoll", doll != null)
	if doll == null:
		print("STEP62 TEST: ПРОВАЛОВ: ", failures)
		get_tree().quit(1)
		return
	var torso: Node3D = doll._parts.get("torso")
	check("1б. у куклы есть торс", torso != null)

	# --- прямой вызов позы ---
	var torso_x0: float = torso.rotation.x
	doll.roll()
	check("2а. roll() запустил кувырок", doll._roll_t > 0.0)
	doll._pose(0.11)   # середина кувырка: fold = sin(PI/2) = 1
	var torso_mid: float = torso.rotation.x
	check("2б. торс складывается (%.2f rad)" % torso_mid,
		torso_mid > 0.5)
	var root: Node3D = doll._model
	check("2в. корень вертикален в кувырке",
		absf(root.rotation.z) < 0.001)
	doll._pose(0.5)
	check("2г. после выхода торс вернулся (%.3f)" % torso.rotation.x,
		absf(torso.rotation.x - torso_x0) < 0.001 or absf(torso.rotation.x) < 0.001)

	# --- в сцене: перекат дергает кувырок ---
	d._roll_cd = 0.0
	d._dash_time = 0.0
	d._last_dir_taps.clear()
	var rolled := Combat.start_roll(d, Vector2(1, 0))
	var doll_roll: float = doll._roll_t
	check("3а. перекат запустил кувырок куклы", rolled \
		and doll_roll > 0.0)
	await frames(20)
	check("3б. после переката кувырок погашен", doll._roll_t <= 0.0)

	print("STEP62 TEST: ПРОВАЛОВ: ", failures)
	get_tree().quit(0 if failures == 0 else 1)
