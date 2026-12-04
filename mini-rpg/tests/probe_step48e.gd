## Зонд: применяется ли set_deferred("disabled") к телам врагов.
extends Node

func _ready() -> void:
	Game.new_run(1, "mage")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(4123)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for f in d._foes:
		var body: StaticBody2D = f.get("body")
		if body != null and is_instance_valid(body):
			for sh in body.get_children():
				if sh is CollisionShape2D:
					sh.set_deferred("disabled", true)
	print("probe48e: сразу после вызова")
	for i in range(5):
		await get_tree().physics_frame
	var off := 0
	var total := 0
	for f in d._foes:
		var body: StaticBody2D = f.get("body")
		if body == null:
			continue
		total += 1
		for sh in body.get_children():
			if sh is CollisionShape2D and sh.disabled:
				off += 1
	print("probe48e: отключено ", off, " из ", total, " тел")
	get_tree().quit(0)
