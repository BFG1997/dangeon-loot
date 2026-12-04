## Зонд: анимация открытия 3D-двери — поворот полотна на петлях.
extends Node

func _ready() -> void:
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(4815)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var plain: Dictionary = {}
	for rec in d._doors:
		if not bool(rec["locked"]):
			plain = rec
			break
	if plain.is_empty():
		print("probe48f: обычных дверей нет")
		get_tree().quit(0)
		return
	var prop: PropDoll = plain["prop"]
	print("probe48f: дверь tile=", plain["tile"], " panel=", prop._panel != null,
		" rotation.y=", prop._panel.rotation.y)
	d._try_open_door(plain)
	for i in range(30):
		await get_tree().physics_frame
		if i % 6 == 5:
			print("probe48f: кадр ", i, " panel rot=",
				prop._panel.rotation.y, " opening=",
				bool(plain.get("opening", false)),
				" opened=", bool(plain.get("opened", false)))
	print("probe48f: итого rot=", prop._panel.rotation.y,
		" opened=", bool(plain.get("opened", false)),
		" тайл пол=", not d._tile_is_solid(plain["pos"]))
	get_tree().quit(0)
