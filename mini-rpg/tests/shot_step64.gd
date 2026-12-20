## Кадр ЭТАПА 64: диалог с 128-портретом Лиры в увеличенной рамке.
## Запуск (OpenGL/Xvfb): run_godot.sh res://tests/shot_step64.tscn
extends Node

func _ready() -> void:
	Game.new_run(1, "warrior")
	Game.meta["last_slot"] = 0
	Game.save_meta()
	var world: Node2D = (load("res://scenes/world/world.tscn")
		as PackedScene).instantiate()
	add_child(world)
	world._mouse_scheme = false
	await get_tree().process_frame
	await get_tree().process_frame
	var lira_npc: Dictionary = {}
	for npc in WorldMap.NPCS:
		if npc["id"] == "lira":
			lira_npc = npc
	world._dialogue.open(lira_npc)
	# дождаться конца пружины портрета и печатной машинки
	for i in range(40):
		await get_tree().process_frame
	var img: Image = (get_viewport() as Viewport).get_texture().get_image()
	img.save_png("res://test-screenshots/step64_dialogue.png")
	print("saved step64_dialogue")

	world._dialogue.close()
	var demon_npc: Dictionary = {}
	for npc in WorldMap.NPCS:
		if npc["id"] == "demon":
			demon_npc = npc
	world._dialogue.open(demon_npc)
	for i in range(40):
		await get_tree().process_frame
	var img2: Image = (get_viewport() as Viewport).get_texture().get_image()
	img2.save_png("res://test-screenshots/step64_dialogue_demon.png")
	print("saved step64_dialogue_demon")
	get_tree().quit(0)
