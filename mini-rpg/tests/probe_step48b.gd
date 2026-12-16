## Зонд шага 48: двери (обычные/запертые), лестницы 3D, экипировка куклы,
## гарантированные ключи, лут-таблицы. Headless-проверка сборки этажа.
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
	var plain := 0
	var locked := 0
	var prop_doors := 0
	for rec in d._doors:
		if bool(rec["locked"]):
			locked += 1
		else:
			plain += 1
		if rec.get("prop") != null:
			prop_doors += 1
	print("probe48: doors plain=%d locked=%d with_3d=%d" % [plain, locked, prop_doors])
	var gk := 0
	for rec in d._interactives:
		if bool(rec.get("guaranteed_key", false)):
			gk += 1
	print("probe48: guaranteed keys in props=%d (locked doors=%d)" % [gk, locked])
	# экипировка куклы: надеть оружие+робу и проверить узлы
	Game.add_item({"item_id": "staff_embers", "title": "Посох углей",
		"quality": "gold"})
	Game.try_equip_weapon("staff_embers")
	Game.add_item({"item_id": "robe_stars", "title": "Мантия звёздочёта",
		"quality": "violet"})
	Game.equip_armor("robe_stars")
	await get_tree().physics_frame
	var doll = d._player_sprite
	print("probe48: doll kind=", doll.weapon_kind(), " garment=", doll.garment_kind(),
		" weapon_holder=", doll._parts.has("weapon_holder"),
		" garment_holder=", doll._parts.has("garment_holder"))
	# смена оружия: старое исчезает, новое появляется (без дублей)
	Game.add_item({"item_id": "sword", "title": "Меч", "quality": "green"})
	Game.try_equip_weapon("sword")
	await get_tree().physics_frame
	var wh: Node3D = doll._parts.get("weapon_holder")
	print("probe48: after swap kind=", doll.weapon_kind(),
		" holder_children=", wh.get_child_count() if wh != null else -1)
	# лестницы: PropDoll у обеих?
	print("probe48: stairs_up prop=%s stairs_down prop=%s"
		% [d._stairs_up.get("pos", Vector2.INF) != Vector2.INF,
			d._stairs_down.get("pos", Vector2.INF) != Vector2.INF])
	var stair_props := 0
	for node in d._level_root.get_children():
		for c in node.get_children():
			if c is PropDoll:
				stair_props += 1
	print("probe48: PropDoll nodes on floor=%d (двери+лестницы)" % stair_props)
	# лут-таблицы
	print("probe48: loot: foe_gear=%d%% prop_gear=%d%% keys prop/chest/foe=%s"
		% [Loot.FOE_GEAR_CHANCE, Loot.PROP_GEAR_CHANCE,
			[Loot.KEY_DROPS.get("prop"), Loot.KEY_DROPS.get("chest"),
			Loot.KEY_DROPS.get("foe")]])
	get_tree().quit(0)
