## Зонд: сценарий «после барьера удар проходит (кулаки мага)» с детализацией.
extends Node

func _ready() -> void:
	Game.new_run(1, "mage")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(4123)
	var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(dungeon)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var foe: Dictionary = {}
	for f in dungeon._foes:
		if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
			foe = f
			break
	dungeon.player.position = (foe["node"] as Node2D).position + Vector2(0, -22)
	dungeon._on_special_pressed()
	print("probe: barrier on, hero_immune=", Game.hero_immune)
	await get_tree().create_timer(1.2).timeout
	var foe_hp0 := int(foe["hp"])
	dungeon._strike()
	print("probe: strike under barrier hp=", int(foe["hp"]), " (want ", foe_hp0, ")")
	dungeon._on_special_released()
	print("probe: barrier off, hero_immune=", Game.hero_immune)
	for other in dungeon._foes:
		if not bool(other.get("dead", false)) \
				and (other["node"] as Node2D) != (foe["node"] as Node2D):
			other["speed_override"] = 0.0
			(other["node"] as Node2D).position += Vector2(0, -800)
	dungeon.player.position = (foe["node"] as Node2D).position + Vector2(0, -22)
	for k in range(8):
		if dungeon._tile_is_solid(dungeon.player.position) \
				or not Combat.line_clear(dungeon, dungeon.player.position,
						(foe["node"] as Node2D).position):
			dungeon.player.position += Vector2(0, 6)
	dungeon._facing = "down"
	dungeon._player_sprite.flip_h = false
	dungeon._strike_cd = 0.0
	print("probe: pre-strike aim=", dungeon._aim_vector(), " chase_aim_finite=",
		dungeon._chase_aim.is_finite(), " cmd=", dungeon._cmd_mode,
		" wasd_active=", dungeon._wasd_active, " hero_pos=", dungeon.player.position,
		" foe_pos=", (foe["node"] as Node2D).position, " hp0=", foe_hp0)
	dungeon._strike()
	print("probe: strike done, strike_cd=", dungeon._strike_cd,
		" pending=", dungeon._pending_strike.is_empty() == false)
	for i in range(20):
		await get_tree().physics_frame
		if i == 5 or i == 10 or i == 19:
			print("probe f", i, " hp=", int(foe["hp"]), " hero_pos=",
				dungeon.player.position, " pending_empty=",
				dungeon._pending_strike.is_empty(),
				" aim=", dungeon._aim_vector())
	print("probe: FINAL hp=", int(foe["hp"]), " want=", foe_hp0 - Game.strike_damage(),
		" strike_dmg=", Game.strike_damage())
	get_tree().quit(0)
