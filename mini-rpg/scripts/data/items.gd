## База предметов «Dungeon Loot».
## Цены и эффекты, подтверждённые гейм-дизайном:
##   окорок 10 з. (+50 хп), пиво (+100 хп, -50 к попаданию на 2 хода),
##   меч 1000 з. (30 урона), большой меч 2000 з. (50 урона),
##   моргенштерн 5000 з. (100 урона).
## Напитки Глота (шаг 6): ряд растёт по цене И по лечению —
##   вода 5 з. (+20 хп) < морс 10 з. (+40 хп) < сок 15 з. (+60 хп) < пиво 25 з. (+100 хп).
## Магическое оружие Зорана (шаг 6): жезл 1200 з. (35), клинок инея 2500 з. (55),
##   скипетр кометы 6000 з. (110).
## Зелья Злуса (шаг 7): три размера, цена и эффект растут вместе с размером.
##   Лечение: малое 25 з. (+40 хп) < среднее 50 з. (+80) < большое 100 з. (+160).
##   Мана: малое 30 з. (+30) < среднее 60 з. (+60) < большое 120 з. (+120).
##   Мана-зелья пригодны только магу (проверяет Game.use_consumable).
## Шаг 12 (экипировка): новые типы "armor" (броня: +hp_bonus к максимуму ХП,
## носят все) и "robe" (магические одеяния: +mana_bonus к максимуму маны
## и немного +hp_bonus; надевает только маг). У оружия с ключом "magic": true
## есть "volley" — параметры магического залпа мага на Q (см. Game.spell_info).
## Шаг 19: видов оружия вдвое больше (7 -> 14). Обычная сталь: Ржавый
## кинжал, Ратная секира, Боевой молот. Магическое: Посох углей,
## Сфера бездны, Лунный чакрам (у мага — свои залпы на Q). Фиолетовый
## уник: Серп полумесяца (в ежедневном бонусе и эпических падениях).
## Шаг 22: видов оружия и брони ВТРОЕ больше: сталь 18, магическое 18,
## броня 9, одеяния 9, уников 6. Вся новая экипировка падает из сундуков
## и врагов (пулы — в loot.gd), а проданная торговцу попадает на его
## прилавок (см. Game.merchant_stock).
## Все значения подтверждены балансным проходом шага 25.
## icon — иконка для инвентаря, desc — короткое описание (тултип в сумке).
## Торговля (шаг 5): price — цена покупки у NPC, sell_price — половина цены
## (см. SELL_FACTOR). Предметы с price < 0 (фиолетовые уники) не продаются.
class_name ItemDB
extends RefCounted

const ICON_DIR := "res://assets/sprites/icons/"
## Доля цены покупки, за которую NPC готовы выкупить предмет у героя.
const SELL_FACTOR := 0.5

const ITEMS: Dictionary = {
		"ham": {
				"title": "Окорок", "type": "food",
				"price": 10, "heal": 50,
				"desc": "Восстанавливает 50 HP. Рецепт Гуры — пальчики оближешь.",
		},
		"water": {
				"title": "Вода", "type": "drink",
				"price": 5, "heal": 20,
				"desc": "Восстанавливает 20 HP. Ключница космоса, чистая и бодрая.",
		},
		"mors": {
				"title": "Морс", "type": "drink",
				"price": 10, "heal": 40,
				"desc": "Восстанавливает 40 HP. Брусника с поля за оградой мира.",
		},
		"juice": {
				"title": "Сок", "type": "drink",
				"price": 15, "heal": 60,
				"desc": "Восстанавливает 60 HP. Солнечный апельсин из оранжереи замка.",
		},
		"beer": {
				"title": "Пиво", "type": "drink",
				"price": 25,
				"heal": 100,
				"debuff": {"hit_chance": -50, "turns": 2},
				"desc": "Восстанавливает 100 HP, но -50 к попаданию на 2 хода.",
		},
		"sword": {
				"title": "Меч", "type": "weapon",
				"price": 1000, "damage": 30,
				"desc": "30 урона. Надёжный клинок для первых данжей.",
		},
		"greatsword": {
				"title": "Большой меч", "type": "weapon",
				"price": 2000, "damage": 50,
				"desc": "50 урона. Двуручный, рубит с плеча.",
		},
		"morgenstern": {
				"title": "Моргенштерн", "type": "weapon",
				"price": 5000, "damage": 100,
				"desc": "100 урона. Спорах не увернёшься.",
		},
		# --- шаг 19: обычная сталь, вдвое больше видов ---
		"rusty_dagger": {
				"title": "Ржавый кинжал", "type": "weapon",
				"price": 150, "damage": 12,
				"desc": "12 урона. Дешёвый, шаткий, но лучше кулаков. Кто-то держал его очень долго.",
		},
		"axe_war": {
				"title": "Ратная секира", "type": "weapon",
				"price": 1400, "damage": 40,
				"desc": "40 урона. Широкий полумесяц стали — рубит с размаха и застревает в костях.",
		},
		"warhammer": {
				"title": "Боевой молот", "type": "weapon",
				"price": 3200, "damage": 70,
				"desc": "70 урона. Тяжёлый боёк: брони не помогает даже та, что с человека снята.",
		},
		# --- шаг 22: обычной стали втрое больше (6 -> 18) ---
		"bone_chopper": {
				"title": "Костяной тесак", "type": "weapon",
				"price": 320, "damage": 18,
				"desc": "18 урона. Тяжёлый тесак с костяной рукоятью — разделывает всё, что дышит.",
		},
		"guard_spear": {
				"title": "Копьё стражи", "type": "weapon",
				"price": 550, "damage": 24,
				"desc": "24 урона. Оружие городской стражи: длинное, честное, скучное — как стража и любит.",
		},
		"great_axe": {
				"title": "Двуручный топор", "type": "weapon",
				"price": 1150, "damage": 36,
				"desc": "36 урона. Два полумесяца стали на долгом древке.",
		},
		"broadsword": {
				"title": "Палаш", "type": "weapon",
				"price": 1800, "damage": 45,
				"desc": "45 урона. Широкий и прямой: рубит так, что воздух звенит.",
		},
		"glaive": {
				"title": "Глефа", "type": "weapon",
				"price": 2500, "damage": 56,
				"desc": "56 урона. Полумесяц на шесте — достаёт дальше, чем кажется.",
		},
		"flail": {
				"title": "Цеп боевой", "type": "weapon",
				"price": 2900, "damage": 63,
				"desc": "63 урона. Голова на цепи гуляет сама — уклониться труднее, чем от меча.",
		},
		"claymore": {
				"title": "Клеймор", "type": "weapon",
				"price": 3600, "damage": 72,
				"desc": "72 урона. Шотландская классика: длинный клинок с ветвями навершия.",
		},
		"espadon": {
				"title": "Эспадон", "type": "weapon",
				"price": 4300, "damage": 84,
				"desc": "84 урона. Полтора метра стали — держат двумя руками и с уважением.",
		},
		"guisarme": {
				"title": "Гвизарма", "type": "weapon",
				"price": 4700, "damage": 92,
				"desc": "92 урона. Изогнутое остриё снимает всадника с седла вместе с седлом.",
		},
		"executioner_axe": {
				"title": "Топор палача", "type": "weapon",
				"price": 5400, "damage": 105,
				"desc": "105 урона. Один замах — одно решение. Точить его любят и боятся.",
		},
		"dragon_fang": {
				"title": "Драконий клык", "type": "weapon",
				"price": 6200, "damage": 118,
				"desc": "118 урона. Клык, выкованный в форме самого клыка. Металл помнит огонь.",
		},
		"royal_greatsword": {
				"title": "Королевский двуручник", "type": "weapon",
				"price": 7800, "damage": 135,
				"desc": "135 урона. На клинке выгравирован лев. Лев смотрит строго.",
		},
		# --- магическое оружие Зорана (шаг 6; шаг 12 — флаг magic и залп для мага);
		# цены и параметры залпов подтверждены (шаг 25) ---
		"wand_lightning": {
				"title": "Жезл молний", "type": "weapon", "magic": true,
				"price": 1200, "damage": 35,
				"volley": {
						"title": "Залп молний", "count": 3, "spread_deg": 14.0,
						"damage": 10, "mana": 15, "speed": 300.0, "range_px": 170.0,
						"cooldown": 0.45, "color": [1.0, 0.88, 0.4], "size": 1.0,
				},
				"desc": "35 урона. Бьёт искрой туда, куда смотрит хозяин. Залп молний на Q (у мага).",
		},
		"blade_frost": {
				"title": "Клинок инея", "type": "weapon", "magic": true,
				"price": 2500, "damage": 55,
				"volley": {
						"title": "Залп инея", "count": 3, "spread_deg": 12.0,
						"damage": 12, "mana": 16, "speed": 260.0, "range_px": 160.0,
						"cooldown": 0.5, "color": [0.62, 0.86, 1.0], "size": 1.0,
				},
				"desc": "55 урона. Лезвие всегда холодное, раны не греются. Залп инея на Q (у мага).",
		},
		"scepter_comet": {
				"title": "Скипетр кометы", "type": "weapon", "magic": true,
				"price": 6000, "damage": 110,
				"volley": {
						"title": "Кометный залп", "count": 1, "spread_deg": 0.0,
						"damage": 40, "mana": 25, "speed": 220.0, "range_px": 210.0,
						"cooldown": 0.6, "color": [0.78, 0.6, 1.0], "size": 1.8,
				},
				"desc": "110 урона. Осколок хвоста кометы на золотом древке. Кометный залп на Q (у мага).",
		},
		# --- шаг 19: магическое оружие, вдвое больше видов (залпы подтверждены) ---
		"staff_embers": {
				"title": "Посох углей", "type": "weapon", "magic": true,
				"price": 3000, "damage": 45,
				"volley": {
						"title": "Залп углей", "count": 2, "spread_deg": 10.0,
						"damage": 18, "mana": 14, "speed": 280.0, "range_px": 180.0,
						"cooldown": 0.5, "color": [1.0, 0.62, 0.32], "size": 1.1,
				},
				"desc": "45 урона. Древко тёплое всегда — наверху тлеет огонёк. Залп углей на Q (у мага).",
		},
		"orb_abyss": {
				"title": "Сфера бездны", "type": "weapon", "magic": true,
				"price": 4800, "damage": 80,
				"volley": {
						"title": "Сглаз бездны", "count": 1, "spread_deg": 0.0,
						"damage": 34, "mana": 26, "speed": 170.0, "range_px": 230.0,
						"cooldown": 0.7, "color": [0.55, 0.32, 0.85], "size": 2.2,
				},
				"desc": "80 урона. Внутри — зев в пустоту; он смотрит первым. Сглаз бездны на Q (у мага).",
		},
		"chakram_moon": {
				"title": "Лунный чакрам", "type": "weapon", "magic": true,
				"price": 3600, "damage": 65,
				"volley": {
						"title": "Лунный веер", "count": 4, "spread_deg": 24.0,
						"damage": 13, "mana": 18, "speed": 330.0, "range_px": 200.0,
						"cooldown": 0.5, "color": [0.72, 0.85, 1.0], "size": 0.9,
				},
				"desc": "65 урона. Кольцо светит по-разному каждую ночь. Лунный веер на Q (у мага).",
		},
		# --- шаг 22: магического оружия втрое больше (6 -> 18) ---
		"spark_wand": {
				"title": "Искряный жезл", "type": "weapon", "magic": true,
				"price": 700, "damage": 20,
				"volley": {
						"title": "Искры", "count": 2, "spread_deg": 10.0,
						"damage": 7, "mana": 12, "speed": 320.0, "range_px": 170.0,
						"cooldown": 0.45, "color": [1.0, 0.9, 0.5], "size": 0.9,
				},
				"desc": "20 урона. Кончик потрескивает искрами при каждом взмахе. Искры на Q (у мага).",
		},
		"storm_eye": {
				"title": "Око бури", "type": "weapon", "magic": true,
				"price": 1500, "damage": 30,
				"volley": {
						"title": "Вихрь бури", "count": 3, "spread_deg": 16.0,
						"damage": 9, "mana": 14, "speed": 280.0, "range_px": 180.0,
						"cooldown": 0.5, "color": [0.55, 0.75, 1.0], "size": 1.1,
				},
				"desc": "30 урона. Сфера внутри грозового облака, которое всё ещё злится. Вихрь бури на Q (у мага).",
		},
		"frost_needles": {
				"title": "Иглы мороза", "type": "weapon", "magic": true,
				"price": 2100, "damage": 40,
				"volley": {
						"title": "Веер игл", "count": 5, "spread_deg": 20.0,
						"damage": 7, "mana": 16, "speed": 340.0, "range_px": 160.0,
						"cooldown": 0.55, "color": [0.7, 0.92, 1.0], "size": 0.8,
				},
				"desc": "40 урона. Тонкие ледяные иглы — целая гроздь за один взмах. Веер игл на Q (у мага).",
		},
		"flame_rod": {
				"title": "Пламенный прут", "type": "weapon", "magic": true,
				"price": 2600, "damage": 50,
				"volley": {
						"title": "Огневые капли", "count": 2, "spread_deg": 12.0,
						"damage": 16, "mana": 15, "speed": 300.0, "range_px": 190.0,
						"cooldown": 0.5, "color": [1.0, 0.55, 0.3], "size": 1.2,
				},
				"desc": "50 урона. Древко всегда горячее — новичок держит его в рукавице. Огневые капли на Q (у мага).",
		},
		"thorn_staff": {
				"title": "Жезл шипов", "type": "weapon", "magic": true,
				"price": 3200, "damage": 60,
				"volley": {
						"title": "Шипы терна", "count": 4, "spread_deg": 18.0,
						"damage": 11, "mana": 17, "speed": 240.0, "range_px": 170.0,
						"cooldown": 0.55, "color": [0.45, 0.75, 0.4], "size": 1.0,
				},
				"desc": "60 урона. Лесной жезл: корень живой, шипы злые. Шипы терна на Q (у мага).",
		},
		"marsh_orb": {
				"title": "Сфера болот", "type": "weapon", "magic": true,
				"price": 3800, "damage": 70,
				"volley": {
						"title": "Болотный плевок", "count": 1, "spread_deg": 0.0,
						"damage": 30, "mana": 24, "speed": 180.0, "range_px": 220.0,
						"cooldown": 0.7, "color": [0.4, 0.62, 0.35], "size": 2.0,
				},
				"desc": "70 урона. Внутри плещется туманное болото. Болотный плевок на Q (у мага).",
		},
		"flame_blade": {
				"title": "Клинок пламени", "type": "weapon", "magic": true,
				"price": 4200, "damage": 76,
				"volley": {
						"title": "Огненный веер", "count": 3, "spread_deg": 14.0,
						"damage": 14, "mana": 18, "speed": 310.0, "range_px": 200.0,
						"cooldown": 0.5, "color": [1.0, 0.45, 0.25], "size": 1.2,
				},
				"desc": "76 урона. Лезвие из застывшего огня — жжёт и режет. Огненный веер на Q (у мага).",
		},
		"thunder_scepter": {
				"title": "Скипетр грома", "type": "weapon", "magic": true,
				"price": 4900, "damage": 85,
				"volley": {
						"title": "Громовые стрелы", "count": 2, "spread_deg": 8.0,
						"damage": 22, "mana": 20, "speed": 350.0, "range_px": 210.0,
						"cooldown": 0.55, "color": [1.0, 0.95, 0.35], "size": 1.3,
				},
				"desc": "85 урона. Навершие трещит перед каждым ударом. Громовые стрелы на Q (у мага).",
		},
		"mist_crystal": {
				"title": "Кристалл тумана", "type": "weapon", "magic": true,
				"price": 5300, "damage": 92,
				"volley": {
						"title": "Туманные осколки", "count": 4, "spread_deg": 22.0,
						"damage": 13, "mana": 19, "speed": 260.0, "range_px": 200.0,
						"cooldown": 0.5, "color": [0.82, 0.92, 0.95], "size": 1.0,
				},
				"desc": "92 урона. Осколок утреннего тумана, сжатого до камня. Туманные осколки на Q (у мага).",
		},
		"starfall_staff": {
				"title": "Посох звездопада", "type": "weapon", "magic": true,
				"price": 6100, "damage": 100,
				"volley": {
						"title": "Звездопад", "count": 6, "spread_deg": 24.0,
						"damage": 12, "mana": 24, "speed": 330.0, "range_px": 220.0,
						"cooldown": 0.55, "color": [0.95, 0.85, 0.55], "size": 1.1,
				},
				"desc": "100 урона. Каждая вспышка на конце — упавшая звезда. Звездопад на Q (у мага).",
		},
		"sun_scepter": {
				"title": "Скипетр солнца", "type": "weapon", "magic": true,
				"price": 6800, "damage": 112,
				"volley": {
						"title": "Солнечный луч", "count": 1, "spread_deg": 0.0,
						"damage": 45, "mana": 26, "speed": 230.0, "range_px": 230.0,
						"cooldown": 0.6, "color": [1.0, 0.92, 0.6], "size": 2.0,
				},
				"desc": "112 урона. В навершии — капля рассвета. Солнечный луч на Q (у мага).",
		},
		"polaris_wand": {
				"title": "Жезл Полярной звезды", "type": "weapon", "magic": true,
				"price": 8200, "damage": 126,
				"volley": {
						"title": "Полярный веер", "count": 5, "spread_deg": 16.0,
						"damage": 16, "mana": 26, "speed": 340.0, "range_px": 230.0,
						"cooldown": 0.55, "color": [0.9, 0.96, 1.0], "size": 1.0,
				},
				"desc": "126 урона. Жезл всегда указывает на север — и на врага. Полярный веер на Q (у мага).",
		},
		# --- броня Вираса (шаг 12): +hp_bonus к максимуму ХП, носит любой герой;
		# цены и бонусы подтверждены (шаг 25) ---
		"armor_leather": {
				"title": "Кожаный доспех", "type": "armor",
				"price": 40, "hp_bonus": 10,
				"desc": "+10 к максимуму ХП. Пахнет гарью, но держит удар.",
		},
		"armor_chain": {
				"title": "Кольчуга", "type": "armor",
				"price": 90, "hp_bonus": 20,
				"desc": "+20 к максимуму ХП. Кольца звенят шёпотом мёртвых кузнецов.",
		},
		"armor_plate": {
				"title": "Латный доспех", "type": "armor",
				"price": 180, "hp_bonus": 35,
				"desc": "+35 к максимуму ХП. Внутри холодно, будто тебя уже схоронили.",
		},
		# --- шаг 22: брони втрое больше (3 -> 9) ---
		"quilted_jacket": {
				"title": "Стёганая куртка", "type": "armor",
				"price": 25, "hp_bonus": 5,
				"desc": "+5 к максимуму ХП. Дешёвая, тёплая, гасит удар чуть-чуть.",
		},
		"leather_cuirass": {
				"title": "Кожаный панцирь", "type": "armor",
				"price": 65, "hp_bonus": 15,
				"desc": "+15 к максимуму ХП. Толстая кожа дубленая в воске.",
		},
		"scale_armor": {
				"title": "Чешуйчатый доспех", "type": "armor",
				"price": 130, "hp_bonus": 27,
				"desc": "+27 к максимуму ХП. Пластины уложены, как рыбья чешуя.",
		},
		"brigandine": {
				"title": "Бригантина", "type": "armor",
				"price": 240, "hp_bonus": 42,
				"desc": "+42 к максимуму ХП. Стальные пластины под сукном — на вид куртка.",
		},
		"bachterez": {
				"title": "Бахтерец", "type": "armor",
				"price": 330, "hp_bonus": 55,
				"desc": "+55 к максимуму ХП. Кольца и пластины вперемешку — восточная хитрость.",
		},
		"dragon_scale": {
				"title": "Драконья чешуя", "type": "armor",
				"price": 560, "hp_bonus": 80,
				"desc": "+80 к максимуму ХП. Чешуя тёплая, как будто дракон только что снял её.",
		},
		# --- магические одеяния Зорана (шаг 12): +мана и немного ХП, только магу;
		# цены и бонусы подтверждены (шаг 25) ---
		"robe_faded": {
				"title": "Выцветшая мантия", "type": "robe",
				"price": 35, "mana_bonus": 10, "hp_bonus": 3,
				"desc": "+10 к максимуму маны, +3 к ХП. Ткань помнит чужие сны. Только для Мага.",
		},
		"robe_stars": {
				"title": "Мантия звёздочёта", "type": "robe",
				"price": 90, "mana_bonus": 20, "hp_bonus": 6,
				"desc": "+20 к максимуму маны, +6 к ХП. Созвездия на подоле не совпадают с картами. Только для Мага.",
		},
		"robe_void": {
				"title": "Одеяние Пустоты", "type": "robe",
				"price": 170, "mana_bonus": 35, "hp_bonus": 10,
				"desc": "+35 к максимуму маны, +10 к ХП. Сшито из куска самой Пустоты. Только для Мага.",
		},
		# --- шаг 22: одеяний втрое больше (3 -> 9) ---
		"robe_apprentice": {
				"title": "Ученическая мантия", "type": "robe",
				"price": 20, "mana_bonus": 5, "hp_bonus": 2,
				"desc": "+5 к максимуму маны, +2 к ХП. Первая мантия каждого мага. Только для Мага.",
		},
		"robe_runes": {
				"title": "Мантия рун", "type": "robe",
				"price": 60, "mana_bonus": 15, "hp_bonus": 5,
				"desc": "+15 к максимуму маны, +5 к ХП. Руны по подолу перешиты трижды. Только для Мага.",
		},
		"robe_mist": {
				"title": "Одеяние тумана", "type": "robe",
				"price": 125, "mana_bonus": 25, "hp_bonus": 8,
				"desc": "+25 к максимуму маны, +8 к ХП. Ткань легкая, как утро над рекой. Только для Мага.",
		},
		"robe_lunar": {
				"title": "Лунное одеяние", "type": "robe",
				"price": 145, "mana_bonus": 30, "hp_bonus": 9,
				"desc": "+30 к максимуму маны, +9 к ХП. Светится только в полнолуние. Только для Мага.",
		},
		"robe_comet": {
				"title": "Мантия комет", "type": "robe",
				"price": 215, "mana_bonus": 40, "hp_bonus": 12,
				"desc": "+40 к максимуму маны, +12 к ХП. Шлейф оставляет за собой тонкий след. Только для Мага.",
		},
		"robe_dawn": {
				"title": "Одеяние зари", "type": "robe",
				"price": 300, "mana_bonus": 50, "hp_bonus": 15,
				"desc": "+50 к максимуму маны, +15 к ХП. Сшито из первых минут рассвета. Только для Мага.",
		},
		# --- зелья Злуса (шаг 7): три размера, цена и эффект растут с размером ---
		"hp_potion_small": {
				"title": "Малое зелье лечения", "type": "potion",
				"price": 25, "heal": 40,
				"desc": "Восстанавливает 40 HP. Маленький флакон варки Злуса.",
		},
		"hp_potion": {
				"title": "Зелье лечения", "type": "potion",
				"price": 50, "heal": 80,
				"desc": "Восстанавливает 80 HP. Средний размер — классика Злуса.",
		},
		"hp_potion_large": {
				"title": "Большое зелье лечения", "type": "potion",
				"price": 100, "heal": 160,
				"desc": "Восстанавливает 160 HP. Большой флакон, хватит на весь данж.",
		},
		"mana_potion_small": {
				"title": "Малое зелье маны", "type": "potion",
				"price": 30, "mana": 30,
				"desc": "Восстанавливает 30 маны. Только для мага.",
		},
		"mana_potion": {
				"title": "Зелье маны", "type": "potion",
				"price": 60, "mana": 60,
				"desc": "Восстанавливает 60 маны. Почти полная фляга силы, только для мага.",
		},
		"mana_potion_large": {
				"title": "Большое зелье маны", "type": "potion",
				"price": 120, "mana": 120,
				"desc": "Восстанавливает 120 маны. Запас на целую битву, только для мага.",
		},
		# --- фиолетовые уники для ежедневного бонуса (состав подтверждён, шаг 25);
		# шаг 12: у уников появились бонусы и залп — как у обычной экипировки ---
		"star_blade": {
				"title": "Звёздный клинок", "type": "weapon", "violet": true, "magic": true,
				"price": -1, "damage": 120,
				"volley": {
						"title": "Звёздный залп", "count": 5, "spread_deg": 20.0,
						"damage": 14, "mana": 22, "speed": 320.0, "range_px": 200.0,
						"cooldown": 0.55, "color": [1.0, 0.95, 0.62], "size": 1.0,
				},
				"desc": "120 урона. Выкован из осколка кометы. Звёздный залп на Q (у мага).",
		},
		# --- шаг 19: новый фиолетовый уник ---
		"moon_reaper": {
				"title": "Серп полумесяца", "type": "weapon", "violet": true, "magic": true,
				"price": -1, "damage": 130,
				"volley": {
						"title": "Залп полумесяца", "count": 6, "spread_deg": 30.0,
						"damage": 15, "mana": 24, "speed": 340.0, "range_px": 210.0,
						"cooldown": 0.55, "color": [0.85, 0.9, 1.0], "size": 1.0,
				},
				"desc": "130 урона. Кривое лезвие из тьмы меж звёзд. Залп полумесяца на Q (у мага).",
		},
		"abyss_cloak": {
				"title": "Плащ бездны", "type": "armor", "violet": true,
				"price": -1, "hp_bonus": 25, "mana_bonus": 15,
				"desc": "+25 к максимуму ХП, +15 к максимуму маны. Плащ, сшитый из самой тьмы космоса.",
		},
		"comet_elixir": {
				"title": "Эликсир кометы", "type": "potion", "violet": true,
				"price": -1, "heal": 200,
				"desc": "Восстанавливает 200 HP. Светится, как хвост кометы.",
		},
		# --- шаг 22: два новых фиолетовых уника ---
		"comet_wreath": {
				"title": "Венок комет", "type": "weapon", "violet": true, "magic": true,
				"price": -1, "damage": 145,
				"volley": {
						"title": "Веер комет", "count": 7, "spread_deg": 26.0,
						"damage": 16, "mana": 27, "speed": 350.0, "range_px": 220.0,
						"cooldown": 0.55, "color": [0.75, 0.85, 1.0], "size": 1.0,
				},
				"desc": "145 урона. Хвосты семи комет, сплетённые в обруч. Веер комет на Q (у мага).",
		},
		"void_carapace": {
				"title": "Панцирь бездны", "type": "armor", "violet": true,
				"price": -1, "hp_bonus": 70, "mana_bonus": 25,
				"desc": "+70 к максимуму ХП, +25 к максимуму маны. Хитиновая тьма из-за края мира.",
		},
		# --- шаг 32: тёмное оружие колдунов (Демоноолог и Некромант, больше
		# НИКТО носить не может — ключ "hero_class"). У каждого есть melee-урон
		# (damage, бьёт врукопашную как обычное оружие) и F-атака ("f_attack"):
		#   kind: bolt — снаряд (speed/range_px/size), beam — мгновенный луч,
		#         nova — вспышка вокруг героя (radius);
		#   damage — урон атаки, mana — цена, cooldown — сек, color — цвет,
		#   effect — яд/горение/замедление/страх/оглушение/похищение жизни,
		#   effect_sec — длительность эффекта (у leech — хп за попадание).
		# Череп и посох погибели заданы автором (3.1/3.2), остальные — по мотивам.
		"bone_needle": {
				"title": "Костяная игла", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 300, "damage": 10,
				"f_attack": {"title": "Костяной выстрел", "kind": "bolt",
						"damage": 9, "mana": 6, "cooldown": 0.45,
						"speed": 320.0, "range_px": 170.0,
						"color": [0.85, 0.88, 0.8], "size": 0.9,
						"effect": "slow", "effect_sec": 2.0},
				"desc": "10 урона. Игла из чужого позвоночника. F — костяной выстрел (замедляет), только колдунам.",
		},
		"shroud_pin": {
				"title": "Булавка савана", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 480, "damage": 12,
				"f_attack": {"title": "Укол савана", "kind": "bolt",
						"damage": 11, "mana": 7, "cooldown": 0.45,
						"speed": 300.0, "range_px": 180.0,
						"color": [0.6, 0.85, 0.6], "size": 0.9,
						"effect": "poison", "effect_sec": 3.0},
				"desc": "12 урона. Держала саван на покойнике — теперь держит яд. F — укол с ядом, только колдунам.",
		},
		"bone_wand": {
				"title": "Костяной жезл", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 650, "damage": 14,
				"f_attack": {"title": "Костяная стрела", "kind": "bolt",
						"damage": 13, "mana": 8, "cooldown": 0.4,
						"speed": 310.0, "range_px": 180.0,
						"color": [0.9, 0.9, 0.82], "size": 1.0},
				"desc": "14 урона. Полированная бедренная кость. F — костяная стрела, только колдунам.",
		},
		"rat_crown": {
				"title": "Корона крыс", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 800, "damage": 16,
				"f_attack": {"title": "Всплеск крыс", "kind": "nova",
						"damage": 14, "mana": 12, "cooldown": 1.2, "radius": 60.0,
						"color": [0.62, 0.6, 0.45],
						"effect": "poison", "effect_sec": 3.0},
				"desc": "16 урона. Каждая крыса города однажды её носила. F — всплеск крыс с ядом, только колдунам.",
		},
		"hex_mirror": {
				"title": "Зеркало порчи", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 950, "damage": 16,
				"f_attack": {"title": "Сглаз", "kind": "bolt",
						"damage": 15, "mana": 10, "cooldown": 0.5,
						"speed": 280.0, "range_px": 190.0,
						"color": [0.75, 0.65, 0.95], "size": 1.1,
						"effect": "fear", "effect_sec": 2.5},
				"desc": "16 урона. В отражении видно то, чего не видно. F — сглаз: враги в панике, только колдунам.",
		},
		"skull_whispers": {
				"title": "Череп шептунов", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 1100, "damage": 18,
				"f_attack": {"title": "Зелёная смерть", "kind": "bolt",
						"damage": 16, "mana": 10, "cooldown": 0.5,
						"speed": 270.0, "range_px": 190.0,
						"color": [0.45, 0.95, 0.4], "size": 1.2,
						"effect": "poison", "effect_sec": 4.0},
				"desc": "18 урона. Шепчет имена тех, кого ещё отравит. F — зелёная магия смерти, отравляющая врагов. Только колдунам.",
		},
		"coffin_nail": {
				"title": "Гвоздь из гроба", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 1300, "damage": 20,
				"f_attack": {"title": "Гробовой выстрел", "kind": "bolt",
						"damage": 20, "mana": 11, "cooldown": 0.5,
						"speed": 290.0, "range_px": 190.0,
						"color": [0.7, 0.72, 0.68], "size": 1.0,
						"effect": "slow", "effect_sec": 2.5},
				"desc": "20 урона. Последний гвоздь — самый упрямый. F — выстрел, враги тяжелеют, только колдунам.",
		},
		"ghoul_fang": {
				"title": "Клык гуля", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 1500, "damage": 22,
				"f_attack": {"title": "Укус гуля", "kind": "bolt",
						"damage": 18, "mana": 10, "cooldown": 0.5,
						"speed": 300.0, "range_px": 180.0,
						"color": [0.85, 0.75, 0.6], "size": 1.0,
						"effect": "leech", "effect_sec": 5.0},
				"desc": "22 урона. Ещё тёплый. F — укус: часть урона возвращается хозяину жизнью, только колдунам.",
		},
		"spine_whip": {
				"title": "Хлыст из позвонков", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 1700, "damage": 24,
				"f_attack": {"title": "Хлыст могил", "kind": "beam",
						"damage": 16, "mana": 12, "cooldown": 0.8,
						"range_px": 150.0, "color": [0.82, 0.8, 0.7],
						"effect": "slow", "effect_sec": 2.0},
				"desc": "24 урона. Тридцать три звена — все чужие. F — хлыст-луч, враги вязнут, только колдунам.",
		},
		"wax_doll": {
				"title": "Восковая кукла", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 1900, "damage": 24,
				"f_attack": {"title": "Прокол куклы", "kind": "bolt",
						"damage": 22, "mana": 12, "cooldown": 0.55,
						"speed": 260.0, "range_px": 200.0,
						"color": [0.9, 0.82, 0.6], "size": 1.1,
						"effect": "poison", "effect_sec": 4.0},
				"desc": "24 урона. В кого ткнёшь — тот и болеет. F — прокол с ядом, только колдунам.",
		},
		"doom_staff": {
				"title": "Посох погибели", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 2100, "damage": 28,
				"f_attack": {"title": "Залп погибели", "kind": "bolt",
						"damage": 26, "mana": 14, "cooldown": 0.5,
						"speed": 280.0, "range_px": 200.0,
						"color": [0.55, 0.7, 0.95], "size": 1.3},
				"desc": "28 урона. Древко тёмное, как до света. F — залп погибели за ману, только колдунам.",
		},
		"ember_sigil": {
				"title": "Печать углей", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 2300, "damage": 28,
				"f_attack": {"title": "Тлеющий знак", "kind": "bolt",
						"damage": 24, "mana": 13, "cooldown": 0.55,
						"speed": 290.0, "range_px": 190.0,
						"color": [1.0, 0.55, 0.3], "size": 1.1,
						"effect": "burn", "effect_sec": 3.0},
				"desc": "28 урона. Печать ада, ещё горячая. F — враги вспыхивают, только колдунам.",
		},
		"licth_jar": {
				"title": "Банка с духом", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 2500, "damage": 30,
				"f_attack": {"title": "Крик духа", "kind": "bolt",
						"damage": 24, "mana": 13, "cooldown": 0.6,
						"speed": 250.0, "range_px": 200.0,
						"color": [0.65, 0.85, 0.95], "size": 1.2,
						"effect": "fear", "effect_sec": 3.0},
				"desc": "30 урона. Дух внутри уже кричал. F — крик духа: враги бегут, только колдунам.",
		},
		"blood_chalice": {
				"title": "Кубок крови", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 2700, "damage": 30,
				"f_attack": {"title": "Жертвенный плеск", "kind": "bolt",
						"damage": 26, "mana": 13, "cooldown": 0.6,
						"speed": 280.0, "range_px": 190.0,
						"color": [0.85, 0.25, 0.3], "size": 1.2,
						"effect": "leech", "effect_sec": 7.0},
				"desc": "30 урона. Никто не помнит, чью кровь пьют. F — плеск: урон и жизнь хозяину, только колдунам.",
		},
		"grave_scythe": {
				"title": "Коса могильника", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 2900, "damage": 34,
				"f_attack": {"title": "Взмах косы", "kind": "beam",
						"damage": 26, "mana": 16, "cooldown": 0.9,
						"range_px": 170.0, "color": [0.75, 0.8, 0.85]},
				"desc": "34 урона. Косит не пшеницу. F — взмах-луч сквозь ряды, только колдунам.",
		},
		"ash_censer": {
				"title": "Кадило пепла", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 3100, "damage": 34,
				"f_attack": {"title": "Облако пепла", "kind": "nova",
						"damage": 26, "mana": 16, "cooldown": 1.4, "radius": 64.0,
						"color": [1.0, 0.62, 0.32],
						"effect": "burn", "effect_sec": 3.0},
				"desc": "34 урона. Кадит пеплом павших. F — облако пепла: всё вокруг горит, только колдунам.",
		},
		"crypt_lantern": {
				"title": "Фонарь склепа", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 3300, "damage": 36,
				"f_attack": {"title": "Свет склепа", "kind": "nova",
						"damage": 28, "mana": 17, "cooldown": 1.4, "radius": 64.0,
						"color": [0.6, 0.75, 0.95],
						"effect": "fear", "effect_sec": 2.5},
				"desc": "36 урона. Свет, от которого мёртвым спокойно, а живым — нет. F — свет склепа пугает, только колдунам.",
		},
		"marrow_flute": {
				"title": "Флейта из кости", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 3500, "damage": 36,
				"f_attack": {"title": "Мозговая нота", "kind": "nova",
						"damage": 28, "mana": 16, "cooldown": 1.3, "radius": 60.0,
						"color": [0.85, 0.85, 0.75],
						"effect": "slow", "effect_sec": 3.0},
				"desc": "36 урона. Нота, от которой ноют кости. F — нота вокруг героя, враги вязнут, только колдунам.",
		},
		"gall_pearl": {
				"title": "Желчная жемчужина", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 3700, "damage": 38,
				"f_attack": {"title": "Желчный выстрел", "kind": "bolt",
						"damage": 34, "mana": 16, "cooldown": 0.55,
						"speed": 280.0, "range_px": 200.0,
						"color": [0.55, 0.75, 0.35], "size": 1.3,
						"effect": "poison", "effect_sec": 5.0},
				"desc": "38 урона. Созрела в желчи левиафана. F — желчный выстрел с сильным ядом, только колдунам.",
		},
		"blind_idol": {
				"title": "Идол слепой веры", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 3900, "damage": 38,
				"f_attack": {"title": "Гнев идола", "kind": "nova",
						"damage": 30, "mana": 18, "cooldown": 1.5, "radius": 64.0,
						"color": [0.9, 0.8, 0.5],
						"effect": "stun", "effect_sec": 1.5},
				"desc": "38 урона. Глаза никогда не открывались. F — гнев идола оглушает, только колдунам.",
		},
		"grave_bell": {
				"title": "Погребальный колокол", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 4100, "damage": 40,
				"f_attack": {"title": "Звон по всем", "kind": "nova",
						"damage": 34, "mana": 18, "cooldown": 1.5, "radius": 68.0,
						"color": [0.7, 0.72, 0.78],
						"effect": "stun", "effect_sec": 1.2},
				"desc": "40 урона. По кому звонит — тот знает. F — звон оглушает всех вокруг, только колдунам.",
		},
		"abyss_hook": {
				"title": "Крюк бездны", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 4300, "damage": 42,
				"f_attack": {"title": "Луч бездны", "kind": "beam",
						"damage": 34, "mana": 17, "cooldown": 0.9,
						"range_px": 180.0, "color": [0.5, 0.35, 0.85],
						"effect": "burn", "effect_sec": 2.5},
				"desc": "42 урона. Крюк, которым бездна дёргает мир. F — луч бездны, обжигает ряды, только колдунам.",
		},
		"horn_baal": {
				"title": "Рог Ваала", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 4500, "damage": 44,
				"f_attack": {"title": "Зов Ваала", "kind": "nova",
						"damage": 34, "mana": 18, "cooldown": 1.4, "radius": 66.0,
						"color": [0.85, 0.45, 0.3],
						"effect": "fear", "effect_sec": 3.0},
				"desc": "44 урона. Один звук — и воины бросают строй. F — зов Ваала обращает врагов в бегство, только колдунам.",
		},
		"brimstone_flask": {
				"title": "Флакон серы", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 4700, "damage": 44,
				"f_attack": {"title": "Серная плевок", "kind": "bolt",
						"damage": 38, "mana": 17, "cooldown": 0.55,
						"speed": 270.0, "range_px": 200.0,
						"color": [1.0, 0.7, 0.25], "size": 1.4,
						"effect": "burn", "effect_sec": 4.0},
				"desc": "44 урона. Внутри — море, которым каялись города. F — серный плевок, горит долго, только колдунам.",
		},
		"pact_quill": {
				"title": "Перо пакта", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 5000, "damage": 48,
				"f_attack": {"title": "Подпись кровью", "kind": "beam",
						"damage": 40, "mana": 19, "cooldown": 0.9,
						"range_px": 190.0, "color": [0.9, 0.3, 0.35],
						"effect": "leech", "effect_sec": 9.0},
				"desc": "48 урона. Подпись им дороже собственной руки. F — подпись кровью: урон и жизнь хозяину, только колдунам.",
		},
		"chained_heart": {
				"title": "Сердце в цепях", "type": "weapon",
				"hero_class": ["demonologist", "necromancer"],
				"price": 5600, "damage": 52,
				"f_attack": {"title": "Стон сердца", "kind": "nova",
						"damage": 42, "mana": 20, "cooldown": 1.5, "radius": 70.0,
						"color": [0.85, 0.3, 0.4],
						"effect": "stun", "effect_sec": 1.8},
				"desc": "52 урона. Оно всё ещё бьётся. F — стон сердца оглушает всех вокруг, только колдунам.",
		},
		# --- шаг 32: мясо оборотня — бомж в форме оборотня съедает врага,
		# от него остаётся только мясо. Обычная еда: лечит и продаётся.
		"meat": {
				"title": "Мясо", "type": "food",
				"price": 12, "heal": 35,
				"desc": "Восстанавливает 35 HP. Свежее. От того, кто пытался тебя съесть.",
		},
		## Шаг 24: ключи данжей — трофеи с боссов. Тип "key": не используется,
		## не надевается, не продаётся (price 0) — но падает с босса и
		## показывается на экране, а бестиарий пишет его в boss_key данжа.
		"key_skit": {
				"title": "Ключ Скита", "type": "key", "price": 0,
				"desc": "Фиолетовая кость с руной Пустоты. Выпал из пепла демона. Скит Пустоты за второй дверью узнает этот ключ.",
		},
		"key_depths": {
				"title": "Ключ Глубин", "type": "key", "price": 0,
				"desc": "Кость, поросшая мокрой чешуёй. Выпал из пепла Великого культиста. Дверь глубин чует его изнутри.",
		},
		"key_ancients": {
				"title": "Ключ Древних", "type": "key", "price": 0,
				"desc": "Кость с молочной спорой в трещине. Выпал из чешуи Ктулху. Четвёртая дверь пахнет её садом.",
		},
		## Шаг 34: одноразовый ключ от ЗАПЕРТЫХ комнат подземелий. Падает
		## из бочек/ящиков, сундуков и с врагов; подходит к любой запертой
		## двери любого этажа (остаток переносится дальше — лежит в сумке,
		## как и прочие ключи, поэтому переживает этажи и сейв).
		"key_door": {
				"title": "Ключ от запертой комнаты", "type": "key", "price": 0,
				"desc": "Тяжёлый ржавый ключ. Одноразовый: открывает одну запертую дверь — любую, на любом этаже.",
		},
}

## Типы предметов, которые герой может использовать из сумки (шаг 6):
## еда/питьё/зелье восстанавливают HP (см. heal).
const USABLE_TYPES: Array[String] = ["food", "drink", "potion"]

## Типы экипировки (шаг 12): weapon — в руки (игрок любого класса),
## armor — на тело (+ХП), robe — одеяние мага (+мана и немного ХП).
const EQUIP_TYPES: Array[String] = ["weapon", "armor", "robe"]

## Фиолетовая добыча (самая редкая, выпадает из ежедневного бонуса).
## Шаг 19: Серп полумесяца — четвёртый уник (и второе фиолетовое оружие).
## Шаг 22: Венок комет и Панцирь бездны — шестой и седьмой уники.
const VIOLET_UNIQUES: Array[String] = ["star_blade", "abyss_cloak", "comet_elixir",
		"moon_reaper", "comet_wreath", "void_carapace"]

static func get_item(id: String) -> Dictionary:
		return ITEMS.get(id, {})

static func title(id: String) -> String:
		return String(ITEMS.get(id, {}).get("title", id))

## Цена покупки у торговца. Отрицательная — предмет не продаётся (уник).
static func price(id: String) -> int:
		return int(ITEMS.get(id, {}).get("price", -1))

## Цена продажи торговцу: половина цены покупки, минимум 1 золото.
## Возвращает 0, если предмет продать нельзя (уники и безымянная добыча).
static func sell_price(id: String) -> int:
		var base := price(id)
		if base <= 0:
				return 0
		return maxi(1, int(floor(float(base) * SELL_FACTOR)))

static func desc(id: String) -> String:
		return String(ITEMS.get(id, {}).get("desc", ""))

## Урон предмета (у оружия). 0 — предмет не является оружием или не бьёт.
static func damage(id: String) -> int:
		return int(ITEMS.get(id, {}).get("damage", 0))

## Сколько маны восстанавливает предмет (у мана-зелий). 0 — ману не даёт.
static func mana_restored(id: String) -> int:
		return int(ITEMS.get(id, {}).get("mana", 0))

## Бонус к максимуму ХП (у брони и одеяний, шаг 12). 0 — бонуса нет.
static func hp_bonus(id: String) -> int:
		return int(ITEMS.get(id, {}).get("hp_bonus", 0))

## Бонус к максимуму маны (у одеяний и уникального плаща, шаг 12).
static func mana_bonus(id: String) -> int:
		return int(ITEMS.get(id, {}).get("mana_bonus", 0))

## Магическое ли оружие (шаг 12): варвару такое не достаётся,
## маг бьёт им в полную силу и получает залп на Q,
## остальные герои получают небольшой магический эффект (см. Game).
static func is_magic(id: String) -> bool:
		return bool(ITEMS.get(id, {}).get("magic", false))

## Шаг 32: кому позволено тёмное оружие колдунов (ключ "hero_class" в
## предмете): Демоноолог и Некромант. Пустой ключ — носит любой герой.
const DARK_WEAPON_HEROES: Array[String] = ["demonologist", "necromancer"]

## Разрешено ли герою hero_id носить предмет id. true — ограничения нет.
static func hero_class_ok(id: String, hero_id: String) -> bool:
		var allowed: Variant = ITEMS.get(id, {}).get("hero_class", [])
		if not allowed is Array or (allowed as Array).is_empty():
				return true
		return (allowed as Array).has(hero_id)

## F-атака оружия (шаг 32): снаряд/луч/вспышка тёмного оружия колдунов.
## Пустой словарь — F-атаки нет (обычное оружие бьёт врукопашную).
static func f_attack(id: String) -> Dictionary:
		var v: Variant = ITEMS.get(id, {}).get("f_attack", {})
		return v if v is Dictionary else {}

## Параметры магического залпа оружия (у магического оружия).
## Пустой словарь — залпа нет (обычная сталь).
static func volley(id: String) -> Dictionary:
		var v: Variant = ITEMS.get(id, {}).get("volley", {})
		return v if v is Dictionary else {}

## Путь к иконке предмета (пустая строка — рисуем мешочек цвета качества).
static func icon(id: String) -> String:
		if ITEMS.has(id):
				return ICON_DIR + id + ".png"
		return ""

## ------------------------------------------------- ВИЗУАЛЬНЫЕ КЛАССЫ (шаг 48)
## Внешность экипировки для 3D-куклы героя (CharDoll). Только ВИД:
## урон/уровень/качество/свойства предмета НЕ меняются.
## WEAPON_VISUALS: id -> [тип модели в руке, акцентный цвет].
## Типы: sword/greatsword/dagger/needle/axe/great_axe/warhammer/
## morningstar/spear/polearm/flail/staff/wand/scepter/orb/chakram/
## scythe/skull/whip/hook/chalice/jar/flask/censer/lantern/idol/horn/
## quill/mirror/bell/heart/flute/crown/sigil/claws/book.
const WEAPON_VISUALS := {
		# --- обычная сталь ---
		"sword": ["sword", Color(0.80, 0.30, 0.22)],
		"greatsword": ["greatsword", Color(0.60, 0.62, 0.70)],
		"broadsword": ["sword", Color(0.72, 0.74, 0.80)],
		"claymore": ["greatsword", Color(0.66, 0.70, 0.82)],
		"espadon": ["greatsword", Color(0.70, 0.72, 0.78)],
		"royal_greatsword": ["greatsword", Color(0.85, 0.70, 0.30)],
		"dragon_fang": ["sword", Color(1.00, 0.60, 0.20)],
		"rusty_dagger": ["dagger", Color(0.55, 0.40, 0.30)],
		"ghoul_fang": ["dagger", Color(0.80, 0.75, 0.60)],
		"axe_war": ["axe", Color(0.78, 0.80, 0.86)],
		"bone_chopper": ["axe", Color(0.85, 0.80, 0.70)],
		"great_axe": ["great_axe", Color(0.72, 0.74, 0.80)],
		"executioner_axe": ["great_axe", Color(0.30, 0.28, 0.30)],
		"warhammer": ["warhammer", Color(0.70, 0.72, 0.78)],
		"morgenstern": ["morningstar", Color(0.62, 0.64, 0.70)],
		"guard_spear": ["spear", Color(0.66, 0.68, 0.74)],
		"glaive": ["polearm", Color(0.70, 0.72, 0.78)],
		"guisarme": ["polearm", Color(0.50, 0.52, 0.58)],
		"flail": ["flail", Color(0.60, 0.62, 0.68)],
		# --- магическое оружие Зорана ---
		"wand_lightning": ["wand", Color(1.00, 0.88, 0.40)],
		"spark_wand": ["wand", Color(1.00, 0.90, 0.50)],
		"flame_rod": ["wand", Color(1.00, 0.55, 0.30)],
		"frost_needles": ["wand", Color(0.70, 0.92, 1.00)],
		"polaris_wand": ["wand", Color(0.90, 0.96, 1.00)],
		"blade_frost": ["sword", Color(0.62, 0.86, 1.00)],
		"flame_blade": ["sword", Color(1.00, 0.45, 0.25)],
		"star_blade": ["sword", Color(1.00, 0.95, 0.62)],
		"staff_embers": ["staff", Color(1.00, 0.62, 0.32)],
		"thorn_staff": ["staff", Color(0.45, 0.75, 0.40)],
		"starfall_staff": ["staff", Color(0.95, 0.85, 0.55)],
		"doom_staff": ["staff", Color(0.55, 0.70, 0.95)],
		"scepter_comet": ["scepter", Color(0.78, 0.60, 1.00)],
		"thunder_scepter": ["scepter", Color(1.00, 0.95, 0.35)],
		"sun_scepter": ["scepter", Color(1.00, 0.92, 0.60)],
		"orb_abyss": ["orb", Color(0.55, 0.32, 0.85)],
		"storm_eye": ["orb", Color(0.55, 0.75, 1.00)],
		"marsh_orb": ["orb", Color(0.40, 0.62, 0.35)],
		"mist_crystal": ["orb", Color(0.82, 0.92, 0.95)],
		"gall_pearl": ["orb", Color(0.55, 0.75, 0.35)],
		"chakram_moon": ["chakram", Color(0.72, 0.85, 1.00)],
		"comet_wreath": ["chakram", Color(0.75, 0.85, 1.00)],
		"moon_reaper": ["scythe", Color(0.85, 0.90, 1.00)],
		"grave_scythe": ["scythe", Color(0.75, 0.80, 0.85)],
		# --- тёмное оружие колдунов (шаг 32) ---
		"bone_needle": ["needle", Color(0.85, 0.88, 0.80)],
		"shroud_pin": ["needle", Color(0.60, 0.85, 0.60)],
		"coffin_nail": ["needle", Color(0.70, 0.72, 0.68)],
		"bone_wand": ["wand", Color(0.90, 0.90, 0.82)],
		"rat_crown": ["crown", Color(0.62, 0.60, 0.45)],
		"hex_mirror": ["mirror", Color(0.75, 0.65, 0.95)],
		"skull_whispers": ["skull", Color(0.45, 0.95, 0.40)],
		"spine_whip": ["whip", Color(0.82, 0.80, 0.70)],
		"abyss_hook": ["hook", Color(0.50, 0.35, 0.85)],
		"wax_doll": ["idol", Color(0.90, 0.82, 0.60)],
		"blind_idol": ["idol", Color(0.90, 0.80, 0.50)],
		"ember_sigil": ["sigil", Color(1.00, 0.55, 0.30)],
		"licth_jar": ["jar", Color(0.65, 0.85, 0.95)],
		"brimstone_flask": ["flask", Color(1.00, 0.70, 0.25)],
		"blood_chalice": ["chalice", Color(0.85, 0.25, 0.30)],
		"ash_censer": ["censer", Color(1.00, 0.62, 0.32)],
		"crypt_lantern": ["lantern", Color(0.60, 0.75, 0.95)],
		"marrow_flute": ["flute", Color(0.85, 0.85, 0.75)],
		"grave_bell": ["bell", Color(0.70, 0.72, 0.78)],
		"horn_baal": ["horn", Color(0.85, 0.45, 0.30)],
		"pact_quill": ["quill", Color(0.90, 0.30, 0.35)],
		"chained_heart": ["heart", Color(0.85, 0.30, 0.40)],
}

## GARMENT_VISUALS: id -> [тип одеяния на теле, основной цвет, отделка].
## Броня — накладки поверх туники; одеяния мага — роба с мантией.
const GARMENT_VISUALS := {
		# --- броня Вираса ---
		"quilted_jacket": ["padded", Color(0.55, 0.45, 0.35), Color(0.40, 0.32, 0.25)],
		"armor_leather": ["leather", Color(0.50, 0.35, 0.22), Color(0.30, 0.20, 0.12)],
		"leather_cuirass": ["leather", Color(0.45, 0.30, 0.20), Color(0.28, 0.18, 0.10)],
		"armor_chain": ["chain", Color(0.60, 0.62, 0.68), Color(0.45, 0.47, 0.52)],
		"scale_armor": ["scale", Color(0.55, 0.60, 0.60), Color(0.42, 0.47, 0.48)],
		"armor_plate": ["plate", Color(0.72, 0.74, 0.80), Color(0.90, 0.75, 0.30)],
		"brigandine": ["brigandine", Color(0.40, 0.30, 0.22), Color(0.62, 0.60, 0.55)],
		"bachterez": ["scale", Color(0.50, 0.45, 0.30), Color(0.38, 0.34, 0.22)],
		"dragon_scale": ["dragon", Color(0.30, 0.50, 0.35), Color(0.55, 0.42, 0.20)],
		"abyss_cloak": ["cloak", Color(0.18, 0.15, 0.30), Color(0.55, 0.40, 0.90)],
		"void_carapace": ["carapace", Color(0.25, 0.20, 0.30), Color(0.70, 0.50, 1.00)],
		# --- одеяния Зорана (только маг) ---
		"robe_apprentice": ["robe", Color(0.55, 0.45, 0.35), Color(0.40, 0.32, 0.22)],
		"robe_faded": ["robe", Color(0.40, 0.42, 0.50), Color(0.30, 0.32, 0.40)],
		"robe_runes": ["robe", Color(0.30, 0.35, 0.45), Color(0.90, 0.80, 0.35)],
		"robe_stars": ["robe", Color(0.15, 0.20, 0.45), Color(0.90, 0.90, 1.00)],
		"robe_mist": ["robe", Color(0.60, 0.65, 0.70), Color(0.50, 0.55, 0.60)],
		"robe_lunar": ["robe", Color(0.55, 0.63, 0.80), Color(0.85, 0.90, 1.00)],
		"robe_comet": ["robe", Color(0.20, 0.30, 0.60), Color(0.95, 0.80, 0.35)],
		"robe_void": ["robe", Color(0.12, 0.10, 0.20), Color(0.60, 0.45, 0.95)],
		"robe_dawn": ["robe", Color(0.75, 0.60, 0.30), Color(1.00, 0.90, 0.55)],
}

## Визуальный тип оружия в руке (id -> String). Пусто — умолчание
## по ключевым словам заголовка (см. Game.strike_weapon_class).
static func weapon_visual(id: String) -> String:
		var v: Variant = WEAPON_VISUALS.get(id, [])
		if v is Array and not (v as Array).is_empty():
				return String((v as Array)[0])
		return ""

## Акцентный цвет оружия в руке (поковка/оковка/свечение навершия).
static func weapon_visual_color(id: String) -> Color:
		var v: Variant = WEAPON_VISUALS.get(id, [])
		if v is Array and (v as Array).size() >= 2:
				return (v as Array)[1]
		return Color(0.8, 0.25, 0.2)

## Визуальный тип одеяния: броня/роба (id -> String; пусто — нет накладок).
static func garment_visual(id: String) -> String:
		var v: Variant = GARMENT_VISUALS.get(id, [])
		if v is Array and not (v as Array).is_empty():
				return String((v as Array)[0])
		return ""

## Цвета одеяния: [основной, отделка].
static func garment_colors(id: String) -> Array:
		var v: Variant = GARMENT_VISUALS.get(id, [])
		if v is Array and (v as Array).size() >= 3:
				return [v[1], v[2]]
		return [Color(0.45, 0.45, 0.5), Color(0.3, 0.3, 0.35)]

static func random_violet_unique() -> String:
		return VIOLET_UNIQUES[randi() % VIOLET_UNIQUES.size()]
