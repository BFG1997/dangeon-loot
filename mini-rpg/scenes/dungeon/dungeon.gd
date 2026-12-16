## Подземелье замка — 1-й данж «Dungeon Loot» (шаги 13–15).
## Теперь 4 БОЛЬШИХ ТЕМАТИЧЕСКИХ этажа (вместо десяти тесных), карта
## 64x48, комнат 10–13, врагов на этаж 7–13 плюс элитные «чемпионы».
## Каждый этаж — своя тема: «Смрадные катакомбы» (пауки, паутина),
## «Пустотные чертоги» (космические пауки, звёздный камень), «Костяная
## обитель» (мертвецы, кости) и «Багровое логово» (демоны, ковёр, трон).
## На этажах 1–3 — сокровищница из золотой мозаики с хранителем-элитой,
## на 4-м — большой зал босса с колоннами, жаровнями и ковровой дорожкой.
## Факелы у стен и мягкий свет вокруг героя оживляют темноту (CanvasModulate).
## Лестница вниз открывается тишине: пока на этаже жив хоть один враг,
## путь закрыт. На 4-м этаже — обязательный босс: Таинственный демон
## с юга карты. Если мы видели его (диалог у края мира), он узнаёт героя
## и говорит об этом; битва начинается после реплик. Убив его, герой
## завершает данж: Game.defeat_demon_permanently — убитые NPC оживают
## и забывают убийства, демон больше не возвращается (сейв v6).
## Бой: удар (ЛКМ/УДАР) и магия (Q/МАГИЯ) — общий код с world.gd;
## у врагов хп, полоска, всплывающий урон; награда — золото (и иногда зелье).
## Шаг 18: способности героев — у каждого класса приём на Q и приём на
## пробел (таблица Game.ABILITIES): вихрь/щит воина, топор/бросок варвара,
## пыль/газ бомжа, магия/барьер мага; враги слепнут, оглушаются, летят.
## Сундуки: 4–5 на этаж (2 в сокровищнице/зале босса), внутри золото,
## зелья, питьё, оружие, броня или одеяния (таблицы — Loot.chest_loot).
## Победа над боссом даёт ЭПИЧЕСКОЕ случайное оружие золотого качества
## (Loot.epic_weapon_loot) — сильные клинки и магические посохи.
## Шаг 19: добыча сундука показывается иконкой в центре экрана на пару
## секунд; враги и NPC чуть крупнее; удар — с видимым оружием и дугой,
## снаряды со свечением и следом; появились звук эффектов (Sfx) и жуткий
## эмбиент в духе Silent Hill; сундуков на этаже 5–7; лестница вниз
## открыта сразу — убивать всех не обязательно; за врагов дают опыт,
## у героя — уровни: урон и максимум ХП +35% за уровень (шаг 25; HUD:
## полоса опыта, большая надпись «УРОВЕНЬ N!» с золотым взрывом).
## Шаг 20 (полировка): звук мягче, эмбиент мелодичнее; кулдауны приёмов
## снижены; эффекты способностей выразительнее (кольца, пульс щита/барьера,
## тряска камеры); боевка сочнее: отброс врага от удара, тряска на
## попаданиях, крупные золотые цифры урона; в HUD четыре кнопки МЕНЮ/
## СУМКА/СОХРАНИТЬ/ЗАГРУЗИТЬ (шаг 21: сумка вернулась в кнопки); бег на
## Shift (RUN_MULT); у каждого класса ТРЕТИЙ приём на T (special2):
## маг — «Выплеск магии» (вся мана, 20×уровень всем врагам карты),
## бомж — «Передышка» (полное лечение), рыцарь — «Град мечей»
## (каждое попадание — урон актуального удара). Шаг 22: у варвара на
## пробеле «Смертельный прыжок» (переехал с T), на T — новая ульта
## «Гнев титана»: 4 секунды герой огромен, урон не проходит, бьёт x4.
## Данж 3 «Глубины Р'льеха» работает без изменений кода: бестиарий
## отдаёт свои врагов и босса. Данж 4 «Логово Древних» — тоже (шаг 24).
## Шаг 24 (портал, ключи, лестницы, интерактив, щупальца, Шуб-Ниггурат):
## - на месте убитого босса открывается ПОРТАЛ В ЗАМОК (анимированный);
##   тот же портал ждёт и на этаже уже пройденного данжа;
## - босс отдаёт КЛЮЧ следующего подземелья (boss_key в DUNGEONS) —
##   иконка в центре экрана + подсказка; у финального босса ключа нет;
## - лестницы стали заметнее: свет, восходящие искры, крупный спрайт и
##   подпись; зона клика шире (шаг 24, п.5);
## - интерактивный реквизит: бочки/ящики разбиваются (золото), мешки
##   развязываются, кристаллы делятся силой, фонарь вспыхивает (п.6);
## - в данжах 3 и 4 из стен вырываются НЕУЯЗВИМЫЕ щупальца (п.7):
##   предупреждение-круг, мокрый удар, отступление; не бьются и не
##   блокируют путь — только страх и урон;
## - босс данжа 4 Шуб-Ниггурат (п.10): веер спор, полчища детенышей на
##   порогах ХП, фаза 2 «сад гаснет».
## Шаг 38: HD-ТЕКСТУРЫ и ПОЛУПРОЗРАЧНЫЕ БЛИЖНИЕ СТЕНЫ.
## 1) Все атласы и спрайты объектов перерисованы в разрешении 2x
##    (клетки пола 32x16, блоки стен 32x48, пропы x2): TileMapLayer рисуется
##    со scale ISO_TEX_SCALE=0.5 — мировая геометрия прежняя, а плотность
##    текселей удвоилась; координаты тем умножаются на 2 (см. _ac).
## 2) СТЕНА МЕЖДУ КАМЕРОЙ И СУЩНОСТЬЮ СТАНОВИТСЯ ПОЛУПРОЗРАЧНОЙ: если за
##    стеной (в коридоре, на юг от сущности) стоит герой, враг или союзник,
##    стена/дверь рисуются альтернативным тайлом с modulate-альфой
##    (ступени GHOST_RUNG_ALPHA) — игрока и врагов видно сквозь ближние стены.
## ШАГ 43 (этап «чистый кадр»):
## 1) перекрытие обзора — «лестница» прозрачности (3 ступени) с гистерезисом
##    и плавным восстановлением; сектор стен «между камерой и героем» при
##    повёрнутой камере; крупный реквизит/факелы гаснут вместе со стеной;
##    тёмный ореол героя для контраста за полупрозрачным фасадом;
## 2) свет: канвы этажей нейтрально-холодные, факелы без пересветов,
##    свет героя без жёлтого налёта (атласы пола/стен успокоены в
##    tools/gen_visual_step43.py — шум/полосы/неоновые «glow»-тайлы).
extends Node2D

const WORLD_SCENE := "res://scenes/world/world.tscn"
const MAIN_SCENE := "res://scenes/main/main.tscn"
const SPEED := 95.0

## Шаг 32: оборотень — самый быстрый герой, особенно на Shift (на четырёх
## лапах). WEREWOLF_SCALE — самый большой играбельный персонаж (х1.5).
const WEREWOLF_SCALE := 1.5
const WEREWOLF_WALK_MULT := 1.3      # обычный шаг волка
const WEREWOLF_RUN_MULT := 2.2       # бег на четырёх лапах (vs обычный 1.55)
## Шаг 20: бег на Shift — быстрее в мире и в данже.
const RUN_MULT := 1.55
const COLOR_GOLD := Color(1, 0.84, 0)
const CHAR_W := 24
const CHAR_H := 32

## Шаг 10/11: экран ходьба + консоль UI — та же геометрия, что у мира.
const UI_BAR_H := 90.0   # шаг 44: панель ниже (~20%), слоты центрированы
const WALK_H := 640.0 - UI_BAR_H
const BAR_JOY_POS := Vector2(2, 6)
const BAR_HERO_POS := Vector2(110, 6)
const BAR_BUTTONS_X := 854.0   # шаг 27: ПК-консоль 960 px — кнопки у правого края
const BAR_BTN_SIZE := Vector2(100, 24)   # шаг 27: укрупнены под ПК
const BAR_BTN_STEP := 26.0   # шаг 21: кнопок четыре (МЕНЮ/СУМКА/СОХРАНИТЬ/ЗАГРУЗИТЬ)

## Шаг 38: HD (2x) атласы dungeon_tiles_iso_floor.png (256x416) и
## dungeon_tiles_iso_wall.png (256x2016): та же ЛОГИЧЕСКАЯ сетка координат
## (8 колонок, ряды тем шага 35, окна 26..41), но каждая клетка 2x
## (пол 32x16, блок стены 32x48). TileSet.tile_size тоже 2x — слой рисуется
## со scale ISO_TEX_SCALE=0.5, мировая сетка прежняя.
const TILE_COLUMN := Vector2i(1, 0)
const TILE_BONES := Vector2i(3, 1)
const TILE_WEB := Vector2i(3, 2)
const TILE_BLOOD := Vector2i(4, 2)
const TILE_CARPET := Vector2i(1, 3)
const TILE_MOSAIC := Vector2i(2, 3)
const TILE_UP := Vector2i(0, 2)
const TILE_DOWN := Vector2i(1, 2)
const TILE_HOLE := Vector2i(0, 26)   # РАБОТА НАД ОШИБКАМИ (п.4): дыра в полу
const TILE_EXIT := Vector2i(2, 2)

## РАБОТА НАД ОШИБКАМИ (п.4): атлас полов расширен рядом 26 («дыра»,
## tools/… /генератор ряда); если атлас старый (без ряда) — откат на
## прежний плоский тайл лестницы вниз.
var _hole_tile_ok := false

## Шаг 35: мир крупнее и разнообразнее — объекты этажа масштабируются,
## лестницы/портал — отдельные спрайты, камера ближе к герою.
## Шаг 38: холсты спрайтов 2x — масштабы поделены на 2 (мировой размер
## прежний, плотность текселей удвоена; h*s в _iso_obj_off не изменилось).
const PROP_SCALE := 0.7        # бочки/ящики/мешки/фонарь/трон
const ANIM_PROP_SCALE := 0.65  # жаровни/кристаллы
const TORCH_SCALE := 0.65      # факелы
const CHEST_SCALE := 0.675     # сундуки
const DOOR_SCALE := 0.65       # запертые двери
const STAIRS_SCALE := 0.75     # лестницы/портал
const CAMERA_ZOOM := 2.0       # камера в подземелье ближе к герою
## Шаг 36: ИЗОМЕТРИЯ. Пол рисуется ромбами (TileSet TILE_SHAPE_ISOMETRIC),
## стены — БЛОКАМИ: ромб-верх + два видимых фасада. Сетка игры остаётся
## квадратной: все переводы «сетка <-> мир» идут через
## TileMapLayer.map_to_local / local_to_map (см. iso_pos/_tile_at).
## Ввод и бой работают в ЭКРАННЫХ координатах — WASD ощущается как в мире,
## а логика (комнаты, ключи, двери, сундуки, ИИ) не меняется вовсе.
## Шаг 38: атласы 2x — клетка TileSet 32x16, слой ужат вдвое (scale 0.5):
## ISO_WALL_H — ВЫСОТА ФАСАДА СТЕНЫ В МИРЕ, px. Шаг 42: стены вдвое выше
## (32 px вместо 16): в атласе 64 текселя фасада (тайл 32x80 при x2-атласе),
## потолок комнаты визуально в 2 раза выше, коллизия (ромб клетки) прежняя.
const ISO_WALL_H := 32         # высота фасада стены в мире, px
const ISO_TEX_SCALE := 0.5     # слой TileMapLayer ужат: атлас 2x
const ISO_FLOOR_TEX := "res://assets/tilesets/dungeon_tiles_iso_floor.png"
const ISO_WALL_TEX := "res://assets/tilesets/dungeon_tiles_iso_wall.png"
## Сдвиг текстуры блока: ромб клетки лежит в НИЖНЕЙ части региона 32x48.
## Сдвиг текстуры блока стены: ромб-верх совпадает с клеткой, фасад
## свисает ВНИЗ на ISO_WALL_H. Общий вид: (0, ISO_WALL_H) — при высоте 32
## сдвиг 32 (атласные px), при 16 было (0, 16).
const ISO_WALL_ORIGIN := Vector2i(0, 32)
## Шаг 37/38: ОКНА — ряды 26..41 атласа стен (16 тем x 3 варианта:
## арка/решёт/роза), стекло светится цветом темы. Окно появляется только
## на стенах, чей фасад смотрит в помещение, с шансом WINDOW_CHANCE %.
const WINDOW_ROW_DELTA := 16
const WINDOW_CHANCE := 16
const STAIRS_UP_TEX := "res://assets/sprites/dungeon/stairs_up.png"
const STAIRS_DOWN_TEX := "res://assets/sprites/dungeon/stairs_down.png"
const PORTAL_TEX := "res://assets/sprites/dungeon/portal.png"
## Шаг 37/38: все объекты по ИЗОГЕОМЕТРИИ (ромбы 2:1 + фасады), холсты 2x.
## Высоты холстов спрайтов (в текселях 2x) — для оффсета «основание на ромбе».
const PROP_ISO_H := {          # бочки/ящики/мешки/фонарь/трон
    "barrel": 40, "crate": 36, "sacks": 28, "lantern": 52, "throne": 60,
}
const ANIM_PROP_ISO_H := {     # факел/жаровня/кристаллы
    "torch": 44, "brazier": 40, "crystal": 44, "crystal_violet": 44,
}
const CHEST_ISO_H := 32        # сундук (закрытый/открытый — один холст)
const DOOR_SPRITE_OFF := Vector2(0, ISO_WALL_H - 8)   # дверь на фасаде (шаг 42: выше с стеной)
const STAIRS_ISO_OFF := -21.0  # лестницы 56x68 (посадка чуть ниже ромба)
## ШАГ 48: высота ОБЪЁМНОЙ 3D-лестницы в мировых пикселях (спрайт-окно
## PropDoll: ступени/тетивы/площадка/перила — см. prop_doll.gd).
const STAIRS_WORLD_H := 50.0
const PORTAL_ISO_OFF := -11.5  # кольцо портала 60x36 на полу

## Шаг 38/43: ПЕРЕКРЫТИЕ ОБЗОРА. Стена/дверь/крупный реквизит гаснет, когда
## за её фасадом (сущность к северу от стены) стоит герой, враг или союзник.
## Силуэт блока 2:1 покрывает клетки к югу-востоку (GHOST_OFFSETS; замер
## шага 43 добавил дальнюю диагональ (3,3) — высокую куклу накрывает и она).
## ШАГ 43: вместо мгновенного переключения — «лестница» прозрачности
## (3 ступени), гистерезис входа/выхода и плавное восстановление; при
## повёрнутой камере (|yaw| > 60° от вида по умолчанию) дополнительно
## гаснут стены сектора «между камерой и героем» — комната не превращается
## в «стену перед носом». Коллизии, навигация и интерактив не меняются.
const GHOST_RUNG_ALPHA := [1.0, 0.72, 0.5, 0.36]  # ступени; 0 = непрозрачно
const GHOST_RUNG_DOWN := 0.09      # сек на ступень при скрытии
const GHOST_RUNG_UP := 0.13        # сек на ступень при восстановлении
const GHOST_ENTER_HOLD := 0.12     # гистерезис: «хотим» до старта скрытия
const GHOST_EXIT_HOLD := 0.45      # гистерезис: «не хотим» до возврата
const GHOST_TICK_EVERY := 3        # кадров физики между пересчётами (~20 Гц)
## Сектор «между камерой и героем» при повёрнутой камере: стены в радиусе
## GHOST_NEAR_R клеток, ближе к камере (o·near >= 8 px), поперёк не шире
## GHOST_NEAR_PERP клеток — гаснут ТОЛЬКО для обзора.
const GHOST_NEAR_R := 9
const GHOST_NEAR_PERP := 5.5
const GHOST_NEAR_COS := 0.5        # |cos(yaw)| < 0.5 — камера сбоку/сзади
## ШАГ 44: верхняя ступень ghost-лестницы — CUTAWAY: вместо полупрозрачной
## стены ставятся cut-координаты атласа (нижние ряды-копии с прозрачным
## верхом и сохранённой нижней кромкой; gen_visual_step44.py). Герой виден
## целиком, «срез» стены читается. Если атлас без cut-рядов (старый файл) —
## откат на альфа-ступень 0.36. Тёмный ореол героя удалён (коричневые
## пятна): его роль полностью играет cutaway.
const WALL_CUT_KEEP_ALPHA := 0.36  # fallback-альфа, если cut-рядов нет
const GHOST_OFFSETS := [
    Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1),
    Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 1), Vector2i(1, 2),
    Vector2i(2, 2), Vector2i(3, 1), Vector2i(1, 3),
    Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3),
]

## Параметры удара героя (шаг 7): те же, что в мире.
const STRIKE_RANGE := 28.0
const STRIKE_COOLDOWN := 0.4
## Шаг 19: визуал удара — белая дуга (tint по цвету оружия); сам объект
## удара — иконка оружия в руках (Game.strike_weapon_icon).
const SLASH_TEX_PATH := "res://assets/sprites/fx/slash_arc.png"
## Шаг 19: враги чуть крупнее (только визуал: хитбоксы и физика прежние,
## кайтинг в коридорах шириной 3 не страдает).
const FOE_SIZE_MULT := 1.18
const ELITE_SIZE_MULT := 1.48   # элита: рост 1.25 поверх общего увеличения
const BOSS_SIZE_MULT := 1.08
## Шаг 19: жуткий эмбиент подземелья (Silent Hill, бесшовный луп).
const AMBIENT_DB := -6.0

## Тексты подземелья (шаг 13): тон — лавкрафтовский космо-хоррор.
## Шаг 19: лестница вниз открыта сразу (см. _stairs_open) — реплика
## «запертой лестницы» больше не нужна.
const STAIRS_DOWN_HINT := "Лестница ведёт глубже. Камни помнят шаги тех, кто не вернулся."
const AGGRO_HINT := "%s заметил тебя. В темноте это плохо."
# Шаг 18: способности героев (параметры — в Game.ABILITIES).
const AXE_TEX_PATH := "res://assets/sprites/dungeon/throwing_axe.png"
const DUST_HINT := "Горсть пыли в глаза: тебя не видно!"
const GAS_HINT := "Гнилой газ заполняет воздух."
const LEAP_HINT := "Смертельный прыжок!"
## Шаг 22: «Гнев титана» варвара — форма с ростом спрайта.
const TITAN_HINT := "ГНЕВ ТИТАНА: урон не проходит, бьёшь в 4 раза сильнее!"
const TITAN_FADED_HINT := "Гнев титана угас."
## Элитный чемпион (шаг 15): крупнее, злее, богаче. Имя — с приставкой.
const ELITE_PREFIX := "Элитный "
const FOE_LOOT_GOLD_HINT := "%s рассыпался: +%d золота."
const FOE_LOOT_ITEM_HINT := "%s уронил: %s."
const EXIT_HINT := "Лестница в замок открыта. Ты можешь уйти с добычей — она твоя."
const STAIRS_UP_NAME := "Лестница наверх"
const STAIRS_DOWN_NAME := "Лестница вниз"
const EXIT_NAME := "Выход в замок"

## Шаг 24 (п.1): ключ следующего данжа с босса — на экране (иконка+текст).
const KEY_HINT := "Получен ключ: %s. Дверь следующего подземелья ждёт его."
## Шаг 24 (п.1): портал в замок на месте убитого босса.
const PORTAL_NAME := "Портал в замок"
const PORTAL_COLOR_A := Color(0.45, 0.85, 0.6, 0.6)
const PORTAL_COLOR_B := Color(1.0, 0.84, 0.2, 0.5)
## Шаг 24 (п.6): интерактивный реквизит этажей.
const PROP_BREAK_GOLD_HINT := "Бочка разлетелась щепками: +%d золота."
const PROP_BREAK_EMPTY_HINT := "Бочка пуста: только пыль и сквозняк."
const PROP_SACKS_HINT := "Мешок развязался: +%d золота."
## Шаг 34: ЗАПЕРТЫЕ КОМНАТЫ — двери и одноразовые ключи (key_door).
## Ключ падает из бочек/ящиков, сундуков и с врагов; подходит к ЛЮБОЙ
## запертой двери любого этажа (лежит в сумке, переносится между этажами
## и сохраняется в сейве).
## Шаг 37: в данже дверь ИЗОМЕТРИЧЕСКАЯ (door_iso.png, 16x24 — накладка
## на фасады блока стены); старый door_dungeon.png (32x16, вид сверху)
## остался двери замка в world.gd.
const DOOR_TEX_PATH := "res://assets/sprites/props/door_iso.png"
const DOOR_LOCKED_HINT := "Заперто. Нужен ключ — они падают из бочек, сундуков и врагов."
const DOOR_OPEN_HINT := "Ключ повернулся — запертая комната открыта!"
## ШАГ 48: обычные двери в проходах — открываются бесплатно (клик/E).
const DOOR_PLAIN_OPEN_HINT := "Дверь открыта."
## ШАГ 48: длительность анимации открытия (полотно отходит), сек.
## Коллизия двери держится до конца анимации.
const DOOR_OPEN_SEC := 0.36
const DOOR_NAME := "Запертая дверь"
const PROP_KEY_HINT := "В бочке нашёлся ключ от запертых комнат!"
## ШАГ 48: оружие из бочки/ящика
const PROP_WEAPON_HINT := "В бочке завалялось: %s"
const CHEST_KEY_HINT := "Под добром сундука — ключ от запертых комнат!"
const FOE_KEY_HINT := "%s уронил ключ от запертых комнат!"
## Шансы выпадения ключа (шаг 34) — ШАГ 48 вынесены в ЕДИНУЮ таблицу
## Loot.KEY_DROPS (loot.gd): бочка/ящик, сундук, обычный враг (у элиты
## шанс вдвое выше). Здесь оставлена только подсказка при находке.
const CRYSTAL_MANA_HINT := "Кристалл отдал свою силу: +%d маны."
const CRYSTAL_HP_HINT := "Кристалл обжог ладони: +%d хп."
const CRYSTAL_USED_HINT := "Кристалл потух: сила забрана."
const LANTERN_HINT := "Фонарь вспыхнул ярче — тень на миг отступила."
const LANTERN_USED_HINT := "Фонарь снова притих."
## Шаг 24 (п.7): щупальца из стен — данжи 3 и 4, неуязвимые предвестники.
const TENTACLE_TEX_PATH := "res://assets/sprites/dungeon/tentacle_wall.png"
const TENTACLE_HINT_FIRST := "Из стены вырывается щупальце! Предвестник того, что растёт в четвёртом подземелье."
const TENTACLE_HINT := "Из стены вырывается щупальце!"
const TENTACLE_MIN_INTERVAL := 9.0     # сек между вылазками (данж 4: чаще)
const TENTACLE_MAX_INTERVAL := 15.0
const TENTACLE_MIN_INTERVAL_4 := 6.5
const TENTACLE_MAX_INTERVAL_4 := 11.0
const TENTACLE_LIFE := 4.2             # сколько секунд щупальце торчит
const TENTACLE_TELL := 0.8             # сек между предупреждением и ударом
const TENTACLE_RADIUS := 30.0          # радиус удара (px)
const TENTACLE_DMG := 14               # урон удара (шаг 25: подтверждено, 12 -> 14)
## Шаг 24 (п.10): Шуб-Ниггурат — споры, полчища, фаза 2.
const SHUB_VOLLEY_CD := 4.2            # период веера спор (с)
const SHUB_VOLLEY_N := 7               # спор в веере
const SHUB_VOLLEY_SPREAD := 34.0       # полуширина веера (градусы)
const SHUB_SUMMON_HP := [0.75, 0.5, 0.25]   # пороги ХП призыва (по разу)
const SHUB_SUMMON_IDS := ["night_gaunt", "moon_beast",
    "tentacle_abomination"]            # полчища детенышей (пары по порогу)
const SHUB_PHASE2_HP := 0.4            # доля ХП для фазы 2 «сад гаснет»
const SHUB_PHASE2_CD := 0.9            # кулдаун когтей в фазе 2 (с)
const SHUB_PHASE2_SPEED := 58.0        # скорость в фазе 2 (px/с, < 95)
const SHUB_WHISPER_CD := 12.0          # период шёпота Козни (с)
const SHUB_SUMMON_COUNT := 2           # детенышей на порог

## Сундуки (шаг 14): открытие — клик по сундуку или E рядом. Таблицы
## добычи — Loot.chest_loot. С шага 39 в ДАНЖЕ живут HD-копии
## (chest_closed_hd/open_hd); старые 16x16 (chest_closed/open) — снова
## у главного меню и хаба (восстановлены после HD-перерисовки шага 38;
## генератор tools/gen_chests_step39.py).
const CHEST_CLOSED_TEX := "res://assets/sprites/chest_closed_hd.png"
const CHEST_OPEN_TEX := "res://assets/sprites/chest_open_hd.png"
const CHEST_GOLD_HINT := "В сундуке звенело золото: +%d."
const CHEST_ITEM_HINT := "В сундуке нашлось: %s."
const CHEST_EMPTY_HINT := "Сундук пуст: только пыль и чужие мечты."
## Эпическая награда босса (шаги 14/16): реплика о добыче живёт в реестре
## DungeonBestiary.DUNGEONS (boss_epic_hint) — у каждого данжа своя.

## Реквизит этажей (шаг 15): факелы у стен, жаровни и трон в зале босса,
## бочки/ящики/мешки в комнатах, кристаллы в сокровищнице и чертогах.
const PROP_TEX := {
    "barrel": "res://assets/sprites/props/barrel_hd.png",
    "crate": "res://assets/sprites/props/crate_hd.png",
    "sacks": "res://assets/sprites/props/sacks_hd.png",
    "lantern": "res://assets/sprites/props/lantern_hd.png",
    "throne": "res://assets/sprites/props/throne_hd.png",
}
## Многокадровые пропы (анимированные).
const PROP_ANIM := {
    "torch": ["res://assets/sprites/props/torch_0_hd.png",
        "res://assets/sprites/props/torch_1_hd.png",
        "res://assets/sprites/props/torch_2_hd.png"],
    "brazier": ["res://assets/sprites/props/brazier_0_hd.png",
        "res://assets/sprites/props/brazier_1_hd.png",
        "res://assets/sprites/props/brazier_2_hd.png"],
    "crystal": ["res://assets/sprites/props/crystal_0_hd.png",
        "res://assets/sprites/props/crystal_1_hd.png"],
    "crystal_violet": ["res://assets/sprites/props/crystal_violet_0_hd.png",
        "res://assets/sprites/props/crystal_violet_1_hd.png"],
}
## Мягкий радиальный свет (glow.png, аддитивное смешение): факелы,
## жаровни, кристаллы и сам герой — чтобы темнота жила.
const GLOW_TEX_PATH := "res://assets/sprites/props/glow.png"
## Шаг 43: факелы остаются тёплыми, но без пересветов (альфа ниже);
## свет героя — нейтрально-холодный (жёлтый налёт вокруг героя убран).
const TORCH_LIGHT_COLOR := Color(1.0, 0.66, 0.3, 0.30)   # шаг 44: без пересвета
const PLAYER_LIGHT_COLOR := Color(0.93, 0.95, 1.0, 0.34)

## Диалог босса (шаг 13): если мы видели его у края мира — он узнаёт героя.
## Битва начинается, когда диалог закроется (обязательный босс). Шаг 16:
## реплики и роли боссов живут в определениях боссов бестиария, а тексты
## этажей и побед — в реестре DungeonBestiary.DUNGEONS.

## Тексты экрана смерти (шаг 12) — те же, что в мире.
const DEATH_TITLE := "ТЫ ПАЛ"
const DEATH_TEXT := "Космос равнодушно смотрел, как твоя тень растворилась между звёзд. Но замок ещё держит тебя в этом сне — и возвращать не собирается."
const DEATH_BUTTON := "ОЧНУТЬСЯ В ЗАМКЕ"
const RESPAWN_HINT := "Ты очнулся в замке. Подземелье обрушилось за твоей спиной и соберётся заново, когда ты вернёшься."

# ---------------------------------------------------------------- состояние

var _world: Node2D = null
var _level_root: Node2D = null       # содержимое этажа (пересоздаётся)
var _fx: Node2D = null               # частицы/цифры урона поверх этажа
var _ground: TileMapLayer = null
var _entities: Node2D = null
var player: CharacterBody2D = null
var _player_sprite = null              # шаг 40: кукла CharDoll (или запасной AnimatedSprite2D)
# ШАГ 55: правдоподобная ходьба — якорь визуала, боб легаси-спрайта,
# пыль из-под стопы и обратная связь от стен (пыль упора).
var _hero_visual_base := Vector2.ZERO  # базовая позиция спрайта (без боба)
var _hero_shadow: Sprite2D = null      # контактная тень героя (сквош стопы)
var _legacy_walk_phase := 0.0          # фаза цикла легаси-спрайта (2 шага)
var _prev_legacy_phase := 0.0
var _wall_bump_gate := 0.0             # пауза между пыльными «упорами»
var _doll_stage: DollStage = null     # шаг 40: сцена 3D-кукол персонажей
var _camera: Camera2D = null
var _joystick: Control = null
var _walk_holder: SubViewportContainer = null
var _walk_view: SubViewport = null
var _hud_bar: Control = null
var _hud_gold: Label
var _hud_keys: Label = null            # шаг 34: счётчик одноразовых ключей
var _hud_hp: ProgressBar
var _hud_mana: ProgressBar
var _hud_xp: ProgressBar                # полоса опыта (шаг 19)
var _hud_floor: Label                # «Подземелье · ур. N/4 · врагов: K»
var _hud_hint: Label
var _dialogue: DialogueUI
var _inventory_ui: InventoryUI
var _hint_tween: Tween

var _grid: Array[String] = []        # сетка текущего этажа
var _level_info: Dictionary = {}    # ШАГ 48: словарь generate_floor текущего этажа
var _theme: Dictionary = {}          # тема текущего этажа (шаг 15)
var _dungeon_id := "dungeon_1"       # какое подземелье открыто (шаг 16)
var _floor_num := 1                  # текущий этаж (1..4)
var _foes: Array[Dictionary] = []    # противники этажа (включая босса)
var _stairs_up: Dictionary = {}      # {"pos": Vector2, "area": Area2D}
# шаг 39: кэш A* для навигации врагов (FoeNav.build при сборке этажа
# и при открытии запертой двери)
var _nav_astar: AStar2D = null
var _nav_w := 0
var _nav_h := 0
# шаг 45: A* ГЕРОЯ с весами клеток (тесные у стен дороже) — HeroNav.build
# вместе с FoeNav.build: этаж собран / дверь открылась
var _hero_astar: AStar2D = null
var _stairs_down: Dictionary = {}
var _stairs_exit: Dictionary = {}
var _chests: Array[Dictionary] = []  # сундуки этажа (шаг 14): тайл, спрайт, открыт
var _boss_hostile := false           # босс дерётся после диалога
var _boss_dialog_done := false
var _boss_defeated_here := false     # босс убит на этом этаже (для тестов)
# шаг 21: «воздух» этажа — Ктулху в фазе 2 гасит его до победы над собой
var _air: CanvasModulate = null
var _air_base := Color(1, 1, 1)
var _cthulhu_whisper_idx := 0        # шёпоты Р'льеха идут по кругу

var _bolts: Array[Dictionary] = []       # стрелы героя
var _foe_bolts: Array[Dictionary] = []   # болты колдунов
var _spell_cd := 0.0
var _mana_regen_accum := 0.0
var _strike_cd := 0.0
# Шаг 18: способности героев.
var _q_cd := 0.0                        # кулдаун приёма Q (не-маги)
var _special_cd := 0.0                  # кулдаун приёма на пробеле
var _t_cd := 0.0                        # кулдаун приёма T (шаг 20)
# --- шаг 27: боевая система — комбо и рывок ---
var _combo_idx := 0                      # номер текущего удара в серии
var _combo_left := 0.0                   # сколько осталось до конца окна серии
var _dash_time := 0.0                    # длительность рывка осталась, сек
var _dash_dir := Vector2.ZERO            # направление рывка
var _dash_cd := 0.0                      # кулдаун рывка, сек
var _dash_ghost := 0.0                   # накопитель призрачного следа
var _last_dir_taps := {}                 # время последнего тапа move_* (двойной тап)
var _hud_slots: Array = []               # слоты приёмов в консоли (шаг 27)
var _hud_equip: Dictionary = {}          # мини-слоты экипировки (шаг 29)
var _hud_buffs_box: HBoxContainer = null # индикаторы эффектов (шаг 29)
var _hud_buffs_sig := ""                 # сигнатура набора эффектов
var _hud_form_sig := ""                  # шаг 32: сигнатура формы героя (оборотень)
# --- шаг 31: союзники-призывы (демоны Демоноолога, армия и босс Некроманта) ---
var _minions: Array[Dictionary] = []     # живые союзники сцены (записи Minions)
var _hud_summon_cells: Array = []        # ячейки демонов в блоке «СПОСОБНОСТИ»
var _hud_army_count: Label = null        # счётчик армии некроманта
var _hud_army_box: HBoxContainer = null  # иконки армии некроманта
var _hud_army_sig := ""                  # сигнатура размера армии
var _special_held := false              # приём-удержание активен (пробел зажат)
var _special_hold_left := 0.0           # сколько секунд удержания осталось
var _special_drain_accum := 0.0         # накопитель расхода маны барьера
var _hold_visual: Sprite2D = null       # круг барьера/щита (glow.png)
var _gas_clouds: Array[Dictionary] = []  # облака газа бомжа
var _titan_big := false                  # шаг 22: спрайт вырос (гнев титана)
var _titan_base_scale := Vector2.ONE     # шаг 22: обычный размер спрайта
# --- шаг 32: F-атака оружием и мечи воина/оборотень ---
var _f_cd := 0.0                         # кулдаун F-атаки оружия (сек)
var _sword_orbit: Array[Dictionary] = [] # мечи, крутящиеся вокруг воина (Q)
var _orbit_left := 0.0                   # сколько секунд мечи ещё крутятся
var _werewolf_visual := false            # шаг 32: спрайт бомжа = оборотень
## Шаг 24: интерактивный реквизит, щупальца из стен.
var _interactives: Array[Dictionary] = []   # бочки/кристаллы/фонари этажа
## Шаг 34: запертые двери этажа: {"tile", "pos", "node", "sprite", "opened"}
var _doors: Array[Dictionary] = []
## Шаг 38/43: стены/двери этажа (клетка -> координаты атласа) и состояния
## «призраков» — лестница прозрачности (см. _update_wall_ghosts): клетка ->
## {"want", "since", "rung", "next"}; спрайты (двери/реквизит) — отдельно.
var _wall_cells := {}
var _ghost_cells := {}
var _ghost_spr := {}                      # спрайт -> состояние лестницы
var _ghost_props: Array = []               # крупный реквизит, гаснущий с стеной
var _ghost_tick := 0                      # кадров до пересчёта наборов
var _wall_rung_shown := {}                # клетка -> применённая ступень
var _hero_occluded := false                # героя перекрывает стена (шаг 43)
var _wall_cut_off := 0                     # шаг 44: отступ cut-рядов в атласе (0 = нет)
var _wall_tentacles: Array[Dictionary] = [] # живые щупальца из стен
var _tentacle_timer := 5.0                  # до следующей вылазки щупалец
var _tentacle_hint_shown := false
var _ability_axe_tex: Texture2D = null
var _facing := "down"
var _hero_sheet_tex: Texture2D
var _shadow_tex: Texture2D
var _bolt_tex: Texture2D
var _glow_tex: Texture2D
var _glow_mat: CanvasItemMaterial
var _dialogue_closed_at := -10000
var _player_dead := false
var _death_layer: CanvasLayer = null
var _player_flash_tween: Tween
## Шаг 41: вращение камеры зажатым КОЛЕСИКОМ мыши — орбита вокруг героя.
var _cam_drag := false               # колесо зажато — тянем вращение
var _cam_yaw := 0.0                  # текущий угол камеры (рад, вокруг игрока)
var _cam_yaw_to := 0.0               # целевой угол — плавный доворот
var _cam_anchor := Vector2.ZERO       # плавный анкер камеры (быв. smoothing)
const CAM_ROT_SENS := 0.0042         # рад на пиксель горизонтали мыши
const CAM_ROT_RATE := 9.0            # скорость доворота, рад/сек
## Шаг 41: синхронизация урона с АКТИВНОЙ фазой замаха куклы — удар
## «навис» и обрушивается в момент замаха, а не мгновенно по кнопке.
var _pending_strike := {}            # {"dir": Vector2, "left": сек, ...}
## Шаг 19: звук, следы снарядов, попап добычи и празднование уровня.
var _weapon_tex_cache := {}          # иконки оружия для видимого взмаха
var _slash_tex: Texture2D = null
var _loot_popup_layer: CanvasLayer = null
var _loot_popup_box: VBoxContainer = null
var _loot_popup_icon: TextureRect = null
var _loot_popup_label: Label = null
var _loot_popup_tween: Tween
var _level_layer: CanvasLayer = null
## Шаг 20: град мечей, тряска камеры и прыжок варвара (приём T).
var _sword_rain: Array[Dictionary] = []   # падающие мечи рыцаря
var _shake_left := 0.0                    # сколько секунд ещё трясётся камера
var _shake_strength := 0.0                # амплитуда тряски, px
var _shake_gate := 0.0                    # пауза между мелкими толчками (шаг 29)
var _shake_phase := 0.0                   # фаза синусоиды текущей тряски
var _shake_t := 0.0                       # время текущей тряски (для синуса)
var _leap_flight: Dictionary = {}         # полёт варвара на врага (T)

## ШАГ 45 (поля маршрута мыши — история шага; после снятия клик-движения
## используются только тестами). _mouse_scheme — поле-совместимость для
## тестов шагов <45 (они присваивают false — семантика и так одна, шаг 42).
var _mouse_scheme := false
var _cmd_mode := ""          # "" | "move" | "foe" | "use" — текущая команда
var _cmd_path: Array = []    # мировые путевые точки команды
var _cmd_goal := Vector2.INF
var _cmd_foe: Dictionary = {}
var _cmd_use: Dictionary = {}
var _cmd_foe_t := 0.0        # таймер пересчёта пути до движущегося врага
var _cmd_foe_hit := false    # удар в погоне уже нанесён (клик = один удар)
var _cmd_hold := false       # ЛКМ сейчас удерживается
var _cmd_hold_t := 0.0       # интервал обновления цели при удержании
var _cmd_hold_goal := Vector2.INF
var _cmd_press_ms := 0       # время нажатия ЛКМ (клик vs удержание)
var _cmd_unreach_t := 0.0
var _cmd_stuck_t := 0.0
var _cmd_stuck_pos := Vector2.INF
var _cmd_stuck_cycles := 0     # подряд тики без продвижения (отмена команды)
var _cmd_nudge_t := 0.0        # время шага-сдвига вбок (антизастревание), сек
var _cmd_nudge_dir := Vector2.ZERO
var _cmd_nudge_sign := 1       # сторона сдвига (чередуем: лево/право)
var _cmd_wp_t := 0.0           # сколько уже идём к ТЕКУЩЕЙ путевой точке, сек
var _cmd_wp_last := Vector2.INF  # она же (для дедлайна точки)
var _chase_aim := Vector2.INF   # прицел автоатаки погони (на цель)
var _aim_window := 0.0          # сколько ещё кукла держит взгляд на прицеле
# ШАГ 46: состояние ручного ввода WASD/джойстика в гибриде с мышью
# (поля живут на сцене, как у остальных _cmd_*; логика — в HeroNav).
var _wasd_active := false          # сейчас рулит WASD/джойстик (не мышь)
var _wasd_snapshot := Vector2.INF  # комбинация клавиш в момент клика мыши
var _wasd_prev_mask := 0           # маска удерживаемых клавиш прошлого кадра

## Лямбды HUD хранятся отдельно: сигналы Game (автозагрузка) переживают
## смену сцены, поэтому в _exit_tree их нужно отвязать — иначе после
## ухода из подземелья мёртвая лямбда падает на первом же изменении золота.
var _cb_gold: Callable
var _cb_keys: Callable                # шаг 34: счётчик ключей в HUD
var _cb_equipped: Callable
var _cb_armor: Callable              # шаг 30: перерисовка иконки брони в HUD
var _cb_hp: Callable
var _cb_mana: Callable
var _cb_xp: Callable                 # полоса опыта (шаг 19)
var _cb_level: Callable              # строка «имя · ур. N» (шаг 19)
## Шаг 30: пауза на Escape (Продолжить/Загрузить/Сохранить/Настройки/Меню).
var _pause_menu: PauseMenu = null

func _ready() -> void:
    # шаг 27: боевая случайность (разброс/криты/комбо) — в живой игре;
    # в тестовом прогоне (предок из res://tests/) выключена — детерминизм
    Game.combat_variance = not Game.under_test(self)
    # шаг 40: сцена 3D-кукол персонажей — ДО сбора этажа (враги спавнятся в ней)
    _doll_stage = DollStage.new()
    _doll_stage.name = "DollStage"
    add_child(_doll_stage)
    _shadow_tex = load("res://assets/sprites/props/shadow.png")
    _bolt_tex = load("res://assets/sprites/icons/magic_bolt.png")
    _glow_tex = load(GLOW_TEX_PATH)
    _glow_mat = CanvasItemMaterial.new()
    _glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
    _hero_sheet_tex = load(String(Game.HEROES.get(Game.hero_id,
        Game.HEROES[Game.DEFAULT_HERO])["sheet"]))
    get_viewport().size_changed.connect(_resize_layout)
    _build_walk_screen()
    _build_hud()
    _build_joystick()
    _build_death_ui()
    # шаг 30: пауза на Escape — последней, чтобы перехватывать Esc раньше данжа
    _pause_menu = PauseMenu.attach(self)
    Game.hp_changed.connect(_on_player_hp_changed)
    # шаг 41: смена экипировки сразу отражается на модели героя в руке.
    # ШАГ 48: и смена брони/одеяния — накладки на теле куклы обновляются
    Game.equipped_changed.connect(_on_equipped_changed)
    Game.armor_changed.connect(_on_equipped_changed)
    _dialogue = DialogueUI.new()
    add_child(_dialogue)
    _dialogue.bottom_reserve = UI_BAR_H + 8.0
    _dialogue.closed.connect(_on_dialogue_closed)
    _inventory_ui = InventoryUI.new()
    add_child(_inventory_ui)
    # шаг 16: какое подземелье открыто (дверь 1 — замок, дверь 2 — скит)
    _dungeon_id = String(Game.current_dungeon)
    if DungeonBestiary.dungeon_meta(_dungeon_id).get("id", "") != _dungeon_id:
        _dungeon_id = "dungeon_1"
    Game.current_dungeon = _dungeon_id
    _floor_num = clampi(Game.dungeon_floor if Game.dungeon_floor >= 1 else 1,
        1, DungeonBestiary.FLOORS)
    Game.dungeon_floor = _floor_num
    _load_floor(_floor_num)
    # шаг 31: призывы (демоны/армия/босс) ходят с героем — пересобираем из Game
    Minions.restore_allies(self)
    # шаг 19: дуга удара, эмбиент подземелья и опыт героя
    _slash_tex = load(SLASH_TEX_PATH)
    Sfx.start_ambient(self, AMBIENT_DB)
    Game.level_up.connect(_on_level_up)
    Game.xp_changed.connect(_on_xp_changed)
    Platform.gameplay_start()

func _exit_tree() -> void:
    # шаг 18: неуязвимость/щит не переживают смену сцены
    Game.hero_immune = false
    Game.guard_active = false
    # шаг 41: сигнал экипировки тоже не должен переживать сцену
    if Game.equipped_changed.is_connected(_on_equipped_changed):
        Game.equipped_changed.disconnect(_on_equipped_changed)
    if Game.armor_changed.is_connected(_on_equipped_changed):
        Game.armor_changed.disconnect(_on_equipped_changed)
    # шаг 31: хп призывов пишется в Game — в новой сцене они уже ждут
    Minions.stash_allies(self)
    # шаг 19: эмбиент и сигналы опыта не переживают смену сцены
    Sfx.stop_ambient()
    if Game.level_up.is_connected(_on_level_up):
        Game.level_up.disconnect(_on_level_up)
    if Game.xp_changed.is_connected(_on_xp_changed):
        Game.xp_changed.disconnect(_on_xp_changed)
    if Controls.bindings_changed.is_connected(_refresh_controls_hint):
        Controls.bindings_changed.disconnect(_refresh_controls_hint)
    Platform.gameplay_stop()
    if Game.hp_changed.is_connected(_on_player_hp_changed):
        Game.hp_changed.disconnect(_on_player_hp_changed)
    _disconnect_cb(Game.gold_changed, _cb_gold)
    _disconnect_cb(Game.inventory_changed, _cb_keys)   # шаг 34
    _disconnect_cb(Game.equipped_changed, _cb_equipped)
    _disconnect_cb(Game.armor_changed, _cb_armor)   # шаг 30: иконка брони
    _disconnect_cb(Game.hp_changed, _cb_hp)
    _disconnect_cb(Game.mana_changed, _cb_mana)
    # Шаг 23: полоса опыта и строка уровня ТОЖЕ лямбды на сигналах Game —
    # без отвязки они переживали free() сцены и сыпали «Lambda capture
    # ... was freed» при каждом изменении опыта/уровня.
    _disconnect_cb(Game.xp_changed, _cb_xp)
    _disconnect_cb(Game.level_up, _cb_level)

## Отвязать лямбду HUD от сигнала Game (если была привязана).
func _disconnect_cb(sig: Signal, cb: Callable) -> void:
    if not cb.is_null() and sig.is_connected(cb):
        sig.disconnect(cb)

# ----------------------------------------------------------- экран ходьбы

func _build_walk_screen() -> void:
    var holder := SubViewportContainer.new()
    holder.name = "WalkScreen"
    holder.stretch = true
    holder.position = Vector2.ZERO
    # шаг 25: ПК-раскладка — экран ходьбы во всю ширину окна минус консоль
    holder.size = get_viewport_rect().size - Vector2(0, UI_BAR_H)
    holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    var walk_view := SubViewport.new()
    walk_view.name = "WalkViewport"
    walk_view.disable_3d = true
    walk_view.canvas_item_default_texture_filter = \
        Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
    walk_view.snap_2d_transforms_to_pixel = true
    walk_view.physics_object_picking = true
    holder.add_child(walk_view)
    add_child(holder)
    _walk_holder = holder
    _walk_view = walk_view
    holder.gui_input.connect(_on_walk_click)
    _world = Node2D.new()
    _world.name = "WorldContent"
    walk_view.add_child(_world)
    _fx = Node2D.new()
    _fx.name = "Fx"
    _fx.z_index = 10
    _world.add_child(_fx)

# ---------------------------------------------------------------- этаж

## Собрать этаж: тёмный фон, тайлы из сетки (по теме этажа), факелы,
## реквизит, сущности, враги, лестницы, герой и камера. Вызывается
## на старте и при переходе между этажами.
func _load_floor(floor_num: int) -> void:
    _floor_num = clampi(floor_num, 1, DungeonBestiary.FLOORS)
    Game.dungeon_floor = _floor_num
    _clear_level()
    _interactives.clear()   # шаг 24: реквизит нового этажа пересобирается
    var is_boss_floor: bool = _floor_num >= DungeonBestiary.FLOORS
    # шаг 16: босс данжа 1 мёртв навсегда через demon_defeated, босс данжа 2 —
    # через пройденность данжа (dungeons_cleared сохраняется в сейве)
    var boss_present := false
    if is_boss_floor:
        if _dungeon_id == "dungeon_1":
            boss_present = not Game.demon_gone_forever()
        else:
            boss_present = not Game.dungeons_cleared.has(_dungeon_id)
    var level := DungeonBestiary.generate_floor(_floor_num, boss_present,
        _dungeon_id)
    _grid = level["grid"]
    _level_info = level   # ШАГ 48: полный словарь этажа (инспекция/тесты)
    _theme = DungeonBestiary.theme_for_floor(_floor_num, _dungeon_id)
    # шаг 35: пулы вариантов стен/полов обязаны пересобираться под ТЕМУ
    # нового этажа (иначе кладка этажа 2+ остаётся от темы этажа 1)
    _build_variant_pools()

    _level_root = Node2D.new()
    _level_root.name = "Level"
    _world.add_child(_level_root)

    # фон: глухая тьма подземелья (звёзд здесь нет).
    # Шаг 36: в изометрии карта — РОМБ: от (0,0) вверху до юго-восточного
    # угла внизу; шире за счёт левого/правого крыльев (линии x=const).
    var bg := ColorRect.new()
    bg.color = Color(0.015, 0.012, 0.022)
    bg.position = Vector2(-float(DungeonBestiary.MAP_H) * 8.0 - 140.0,
        -float(ISO_WALL_H) - 100.0)
    bg.size = Vector2(float(DungeonBestiary.MAP_W + DungeonBestiary.MAP_H)
        * 8.0 + 280.0,
        float(DungeonBestiary.MAP_W + DungeonBestiary.MAP_H) * 4.0
        + float(ISO_WALL_H) + 200.0)
    _level_root.add_child(bg)

    # приглушённый «воздух» этажа (шаг 15): темнота, которую оживляют
    # факелы, жаровни, кристаллы и мягкий свет вокруг героя
    var air := CanvasModulate.new()
    air.name = "Air"
    air.color = _theme.get("canvas", Color(0.85, 0.85, 0.85))
    _level_root.add_child(air)
    _air = air                        # шаг 21: для фазы 2 Ктулху
    _air_base = air.color
    _cthulhu_whisper_idx = 0

    _build_tiles()
    _build_entities()
    _spawn_props(level)   # факелы, жаровни, кристаллы, бочки, трон
    _spawn_doors(level)   # шаг 34: запертые двери (если на этаже есть)

    # лестницы
    _stairs_up = {}
    _stairs_down = {}
    _stairs_exit = {}
    var up: Vector2i = level["up"]
    _register_stairs(_stairs_up, STAIRS_UP_NAME, up, "_use_stairs_up")
    var down: Vector2i = level["down"]
    if down.x >= 0:
        _register_stairs(_stairs_down, STAIRS_DOWN_NAME, down,
            "_use_stairs_down")

    # враги (шаг 15): у каждого спавна свой вид и флаг «элитного чемпиона»
    _foes.clear()
    for spawn in level["foe_spawns"]:
        var def: Dictionary = DungeonBestiary.foe_def(String(spawn["id"]))
        _spawn_foe(def, spawn["tile"], bool(spawn.get("elite", false)))

    # сундуки (шаг 14): спавн ДО выхода, чтобы выход не встал на сундук
    _chests.clear()
    for t in level["chest_tiles"]:
        _spawn_chest(t)

    var boss_tile: Vector2i = level["boss_tile"]
    if boss_tile.x >= 0:
        _spawn_boss(boss_tile)
    elif is_boss_floor:
        # босс уже повержен навсегда: на последнем этаже сразу есть выход
        var exit_tile: Vector2i = level["exit_tile"]
        _place_exit(exit_tile if exit_tile.x >= 0
            else Vector2i(DungeonBestiary.MAP_W / 2, 10))

    _build_player(level["spawn"])
    FoeNav.build(self)   # шаг 39: A* по текущей сетке этажа
    _update_progress_label()
    _show_floor_intro(boss_present)

## Убрать содержимое предыдущего этажа (снаряды, враги, тайлы).
func _clear_level() -> void:
    for b in _bolts:
        if is_instance_valid(b["node"]):
            (b["node"] as Node2D).queue_free()
    for b in _foe_bolts:
        if is_instance_valid(b["node"]):
            (b["node"] as Node2D).queue_free()
    _bolts.clear()
    _foe_bolts.clear()
    _foes.clear()
    _pending_strike = {}   # шаг 41: незавершённый замах не переживает этаж
    _lmb_held = false   # удержание ЛКМ не переживает этаж
    _boss_hostile = false
    _boss_dialog_done = false
    _boss_defeated_here = false
    _chests.clear()
    _interactives.clear()
    _doors.clear()
    _wall_tentacles.clear()
    _wall_cells.clear()   # шаг 38: реестр стен/дверей нового этажа
    _ghost_cells.clear()
    _ghost_spr.clear()      # шаг 43: лестница прозрачности нового этажа
    _ghost_props.clear()
    _wall_rung_shown.clear()
    _ghost_tick = 0
    _stairs_up = {}
    _stairs_down = {}
    _stairs_exit = {}
    if _level_root != null and is_instance_valid(_level_root):
        _level_root.queue_free()
    _level_root = null
    _ground = null
    _entities = null
    # шаг 41: камера живёт вне мира (walk_view) — убираем за собой
    if _camera != null and is_instance_valid(_camera):
        _camera.queue_free()
    _camera = null
    player = null

## Шаг 36/38: изометрический тайлсет HD (2x). Два источника: полы-ромбы
## 32x16 и стены-блоки 32x48 с ромбом-верхом и фасадами; координаты клеток
## — логические (как в атласе шага 35). Слой TileMapLayer ужат вдвое
## (ISO_TEX_SCALE) — мир прежний, плотность текселей удвоена.
## Коллизия стен — РОМБ клетки (в локальных координатах слоя: 2x).
func _build_tiles() -> void:
    var tileset := TileSet.new()
    tileset.tile_size = Vector2i(32, 16)
    tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    tileset.add_physics_layer()
    tileset.set_physics_layer_collision_layer(0, 1)
    # пол: ромбы 32x16
    var floor_src := TileSetAtlasSource.new()
    floor_src.texture = load(ISO_FLOOR_TEX)
    floor_src.texture_region_size = Vector2i(32, 16)
    _tile_source_id = tileset.add_source(floor_src)
    # стены: блоки 32x48 — ромб-верх + фасады (высота ISO_WALL_H в мире)
    var wall_src := TileSetAtlasSource.new()
    wall_src.texture = load(ISO_WALL_TEX)
    wall_src.texture_region_size = Vector2i(32, 2 * (8 + ISO_WALL_H))
    _wall_source_id = tileset.add_source(wall_src)
    # шаг 44: cutaway-ряды дописаны во вторую половину атласа стен
    # (gen_visual_step44.py); если атлас старый (без копий) — fallback на
    # альфа-ступень, игра работает как в шаге 43
    var wall_rows := int((wall_src.texture as Texture2D).get_height()
        / wall_src.texture_region_size.y)
    if wall_rows >= 2 * 42 and wall_rows % 2 == 0:
        _wall_cut_off = wall_rows / 2
    var diamond := PackedVector2Array([
        Vector2(-16, 0), Vector2(0, -8), Vector2(16, 0), Vector2(0, 8),
    ])
    _ground = TileMapLayer.new()
    _ground.name = "Ground"
    _ground.tile_set = tileset
    # шаг 38: атлас 2x — слой рисуется ужатым вдвое (мир не меняется)
    _ground.scale = Vector2(ISO_TEX_SCALE, ISO_TEX_SCALE)
    # шаг 36: Y-sort — стены-блоки и сущности сортируются ВМЕСТЕ:
    # герой за стеной прячется за фасадом, перед стеной — виден целиком
    _level_root.y_sort_enabled = true
    _ground.y_sort_enabled = true
    _level_root.add_child(_ground)
    # РАБОТА НАД ОШИБКАМИ (п.4): атлас полов с рядом «дыры» (>= 27 рядов)?
    # В headless-прогонах текстура — рендер-заглушка (высота 0) — верим
    # поставляемому атласу (расширен рядом 26 с дырой).
    var floor_rows := int((floor_src.texture as Texture2D).get_height()
        / floor_src.texture_region_size.y)
    _hole_tile_ok = floor_rows >= 27 or floor_rows <= 0
    # тайлы создаются по мере встречи в сетке (шаг 15: стены/полы — из темы)
    var created_floor := {}
    var created_wall := {}
    for y in DungeonBestiary.MAP_H:
        for x in DungeonBestiary.MAP_W:
            var symbol: String = _grid[y][x]
            var coords := _tile_coord(symbol, x, y)
            if symbol == "<" or symbol == ">":
                # РАБОТА НАД ОШИБКАМИ (п.3/п.5): ЛЕСТНИЦА — ТВЁРДАЯ КЛЕТКА:
                # свой тайл пола (вверх — ступени, вниз — ДЫРА В ПОЛУ) плюс
                # коллизия-ромб: сквозь лестницу больше не пройти насквозь.
                # Вход на этаж — клик/Е по зоне лестницы (см. _on_stairs_input)
                if not created_floor.has(coords):
                    floor_src.create_tile(coords)
                    var sdata := floor_src.get_tile_data(coords, 0)
                    sdata.add_collision_polygon(0)
                    sdata.set_collision_polygon_points(0, 0, diamond)
                    created_floor[coords] = true
                _ground.set_cell(Vector2i(x, y), _tile_source_id, coords)
            elif DungeonBestiary.SOLID.contains(symbol):
                if not created_wall.has(coords):
                    wall_src.create_tile(coords)
                    var data := wall_src.get_tile_data(coords, 0)
                    data.texture_origin = ISO_WALL_ORIGIN
                    data.add_collision_polygon(0)
                    data.set_collision_polygon_points(0, 0, diamond)
                    _make_ghost_alt(wall_src, coords, diamond)
                    if _wall_cut_off > 0:
                        var cut := Vector2i(coords.x, coords.y + _wall_cut_off)
                        wall_src.create_tile(cut)
                        var cdata := wall_src.get_tile_data(cut, 0)
                        cdata.texture_origin = ISO_WALL_ORIGIN
                        cdata.add_collision_polygon(0)
                        cdata.set_collision_polygon_points(0, 0, diamond)
                    created_wall[coords] = true
                _ground.set_cell(Vector2i(x, y), _wall_source_id, coords)
                _wall_cells[Vector2i(x, y)] = coords
            else:
                if not created_floor.has(coords):
                    floor_src.create_tile(coords)
                    created_floor[coords] = true
                _ground.set_cell(Vector2i(x, y), _tile_source_id, coords)

## Шаг 38/43: «призрачные» альтернативы стены — по одной на КАЖДУЮ ступень
## прозрачности (альтернативные тайлы создаются ПУСТЫМИ: переносим origin,
## коллизию-ромб). Вызывается строго ОДИН раз на координаты (страховка —
## created_wall), поэтому без проверок: get_tile_data по несуществующей
## альтернативе шумит.
func _make_ghost_alt(wall_src: TileSetAtlasSource, coords: Vector2i,
        diamond: PackedVector2Array) -> void:
    for rung in range(1, GHOST_RUNG_ALPHA.size()):
        wall_src.create_alternative_tile(coords, rung)
        var gdata := wall_src.get_tile_data(coords, rung)
        gdata.texture_origin = ISO_WALL_ORIGIN
        gdata.add_collision_polygon(0)
        gdata.set_collision_polygon_points(0, 0, diamond)
        gdata.modulate = Color(1, 1, 1, GHOST_RUNG_ALPHA[rung])

## Символ сетки -> координаты атласа (шаг 15). Стены/полы/свечение — из
## темы этажа; полы таскаются по хэшу клетки, чтобы кладка не монотонила.
## Шаг 35: пулы вариантов стен/полов темы (ряд var_row атласа: кол. 0-2 —
## стены, кол. 3-7 — полы). Базовые тайлы дублируются в пуле — встречаются
## чаще, поэтому кладка не превращается в кашу.
var _wall_pool: Array = []
var _floor_pool: Array = []
var _window_pool: Array = []   # шаг 37: окна темы (3 варианта, ряды 26..41)

func _build_variant_pools() -> void:
    var wall: Vector2i = _theme.get("wall", Vector2i(0, 0))
    _wall_pool = [wall, wall]
    _floor_pool = []
    var floors: Array = _theme.get("floors", [Vector2i(0, 1)])
    _floor_pool.append_array(floors)
    _floor_pool.append_array(floors)
    var vr := int(_theme.get("var_row", -1))
    if vr >= 10:
        for i in range(3):
            _wall_pool.append(Vector2i(i, vr))
        for i in range(5):
            _floor_pool.append(Vector2i(3 + i, vr))
        # шаг 37: окна темы — ряд var_row + WINDOW_ROW_DELTA (26..41)
        _window_pool = []
        for i in range(3):
            _window_pool.append(Vector2i(i, vr + WINDOW_ROW_DELTA))

## Хэш клетки (шаг 35): стены/полы разнообразнее, без диагональных полос.
func _cell_hash(x: int, y: int) -> int:
    return (x * 73856093 + y * 19349663) & 0x7fffffff

## Окно на стене (шаг 37): только если фасад блока смотрит в помещение —
## соседи по экранным направлениям (x+1,y) и (x,y+1) — не стены. Границы
## карты считаются стеной, поэтому внешние периметра окон не получают.
func _window_wall_ok(x: int, y: int) -> bool:
    for n in [Vector2i(x + 1, y), Vector2i(x, y + 1)]:
        if n.x < 0 or n.y < 0 or n.x >= DungeonBestiary.MAP_W \
                or n.y >= DungeonBestiary.MAP_H:
            continue
        if not DungeonBestiary.SOLID.contains(_grid[n.y][n.x]):
            return true
    return false

func _tile_coord(symbol: String, x: int, y: int) -> Vector2i:
    match symbol:
        "#":
            if _wall_pool.is_empty():
                _build_variant_pools()
            # шаг 37: окна — детерминированно по хэшу клетки, только
            # на фасадах, смотрящих в помещение
            if _window_pool.size() == 3 and _window_wall_ok(x, y) \
                    and _cell_hash(x, y) % 100 < WINDOW_CHANCE:
                return _window_pool[_cell_hash(x, y + 57) % 3]
            return _wall_pool[_cell_hash(x, y) % _wall_pool.size()]
        ".":
            if _floor_pool.is_empty():
                _build_variant_pools()
            return _floor_pool[_cell_hash(x, y) % _floor_pool.size()]
        "g":
            var glow: Vector2i = _theme.get("glow", Vector2i(5, 2))
            return glow
        "o":
            return TILE_COLUMN
        "b":
            return TILE_BONES
        "w":
            return TILE_WEB
        "x":
            return TILE_BLOOD
        "p":
            return TILE_CARPET
        "m":
            return TILE_MOSAIC
        "D", "d":
            # шаг 34/48: под дверью (запертой И обычной) — тайл стены:
            # дверь твёрдая, пока её не откроют (ключом или бесплатно);
            # см. _try_open_door — после открытия тайл становится полом
            var door_wall: Vector2i = _theme.get("wall", Vector2i(0, 0))
            return door_wall
        "<":
            return TILE_UP
        ">":
            # РАБОТА НАД ОШИБКАМИ (п.4): лестница вниз — ПРЯМ ДЫРА В ПОЛУ
            return TILE_HOLE if _hole_tile_ok else TILE_DOWN
        "X":
            return TILE_EXIT
    return Vector2i(0, 1)

var _tile_source_id := 0
var _wall_source_id := 0

func _build_entities() -> void:
    # ШАГ 41 (движение «не по полу, заход на стены»): сущности — ПРЯМЫЕ
    # дети y_sort-корня этажа, а НЕ обёртка-узел. Раньше узел _entities
    # рисовался одним куском ПОВЕРХ всего тайлмапа — герой «стоял на
    # стенах» и стены не скрывали никого за собой. Теперь TileMapLayer
    # сортирует свои тайлы ВМЕСТЕ с сущностями по Y (проверено пробой):
    # персонаж за стеной прячется за блоком, перед стеной — поверх фасада.
    # Переменная _entities остаётся как псевдоним для кода спавна.
    _entities = _level_root

# ------------------------------------------------ факелы и реквизит (шаг 15)

## Многокадровый спрайт пропа (факел, жаровня, кристалл) из списка текстур.
func _make_prop_frames(paths: Array, fps: float) -> SpriteFrames:
    var frames := SpriteFrames.new()
    frames.remove_animation("default")
    frames.add_animation("idle")
    frames.set_animation_speed("idle", fps)
    frames.set_animation_loop("idle", true)
    for p in paths:
        frames.add_frame("idle", load(String(p)))
    return frames

## Факелы у стен (свет + мерцание) и реквизит этажа: блокирующие бочки,
## ящики, кристаллы, жаровни с огнём, трон за боссом.
func _spawn_props(level: Dictionary) -> void:
    for tile in level["torch_tiles"]:
        _spawn_torch(tile)
    # ШАГ 48: ГАРАНТИРОВАННЫЕ ключи — ровно min(2, число запертых комнат)
    # бочек/ящиков этажа несут ключ НАВЕРНЯКА (раздельно со случайными
    # шансами Loot.KEY_DROPS): запертые наградные комнаты открываемы без
    # зависимости от удачи. Гарантия живёт в записи пропа и сгорает вместе
    # с бочкой — повторно не выдаётся. (Считаем по level["door_tiles"] —
    # пропсы спавнятся ДО дверей.)
    var locked_left := (level.get("door_tiles", []) as Array).size()
    var guarantees := clampi(locked_left, 0, Loot.GUARANTEED_KEY_MAX)
    for spec in level["prop_tiles"]:
        var kind := String(spec["kind"])
        var rec := _spawn_prop(kind, spec["tile"])
        if kind == "barrel" or kind == "crate":
            if guarantees > 0:
                guarantees -= 1
                if rec != null:
                    rec["guaranteed_key"] = true

func _spawn_torch(tile: Vector2i) -> void:
    var center := iso_pos(Vector2(tile))   # шаг 36: изометрия
    var node := Node2D.new()
    node.name = "Torch_%d_%d" % [tile.x, tile.y]
    node.position = center
    var glow := Sprite2D.new()
    glow.texture = _glow_tex
    glow.material = _glow_mat
    glow.scale = Vector2(2.0, 2.0)   # шаг 44: компактнее — без пересвета стен
    glow.modulate = TORCH_LIGHT_COLOR
    glow.position = Vector2(0, -18)   # шаг 37: свет у пламени на стойке
    node.add_child(glow)
    var spr := AnimatedSprite2D.new()
    spr.sprite_frames = _make_prop_frames(PROP_ANIM["torch"], 7.0)
    spr.position = Vector2(0, _iso_obj_off(ANIM_PROP_ISO_H["torch"],
        TORCH_SCALE))
    spr.scale = Vector2(TORCH_SCALE, TORCH_SCALE)   # шаг 35: крупнее
    spr.play("idle")
    node.add_child(spr)
    # шаг 43: факел — крупный реквизит, гаснущий с стеной (спрайт; свет остаётся)
    _ghost_props.append({"spr": spr, "tile": tile})
    # мерцание света: два случайных полутакта в цикле (шаг 43: спокойнее)
    var tw := node.create_tween().set_loops()
    tw.tween_property(glow, "modulate:a",
        randf_range(0.20, 0.27), randf_range(0.3, 0.55))
    tw.tween_property(glow, "modulate:a", 0.30, randf_range(0.3, 0.55))
    _entities.add_child(node)

func _spawn_prop(kind: String, tile: Vector2i) -> Dictionary:
    # ШАГ 48: возвращает запись интерактива (для гарантированных ключей)
    var out_rec: Dictionary = {}
    var center := iso_pos(Vector2(tile))   # шаг 36: изометрия
    var node := Node2D.new()
    node.name = "Prop_%s_%d_%d" % [kind, tile.x, tile.y]
    node.position = center
    _add_shadow(node, 0.9)
    var body := StaticBody2D.new()
    body.collision_layer = 1
    body.collision_mask = 0
    var body_shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 6.5   # шаг 35: спрайт крупнее — коллизия чуть шире
    body_shape.shape = circle
    body_shape.position = Vector2(0, -2)
    body.add_child(body_shape)
    node.add_child(body)
    # Шаг 24 (п.6): реквизит ИНТЕРАКТИВЕН — клик по нему не бьёт мечом,
    # а использует (E тоже). Трон и жаровни зала босса остаются декором.
    if kind != "throne" and kind != "brazier":
        var area := Area2D.new()
        area.input_pickable = true
        area.collision_layer = 4
        area.collision_mask = 0
        var area_shape := CollisionShape2D.new()
        var rect := RectangleShape2D.new()
        rect.size = Vector2(20, 20)
        area_shape.shape = rect
        area.add_child(area_shape)
        node.add_child(area)
        var rec := {"kind": kind, "tile": tile, "pos": center,
            "node": node, "sprite": node.get_child(node.get_child_count() - 1),
            "body": body, "used": false}
        area.input_event.connect(_on_prop_input.bind(rec))
        _interactives.append(rec)
        out_rec = rec
    var vis_node: Node2D = null   # шаг 43: визуальный спрайт пропа (для «призрака»)
    if PROP_ANIM.has(kind):
        var spr := AnimatedSprite2D.new()
        spr.sprite_frames = _make_prop_frames(PROP_ANIM[kind], 5.0)
        # шаг 37: посадка «основание на ромбе» по высоте холста
        spr.position = Vector2(0, _iso_obj_off(ANIM_PROP_ISO_H.get(kind, 22),
            ANIM_PROP_SCALE))
        spr.scale = Vector2(ANIM_PROP_SCALE, ANIM_PROP_SCALE)  # шаг 35
        spr.play("idle")
        node.add_child(spr)
        vis_node = spr
    else:
        var spr2 := Sprite2D.new()
        spr2.texture = load(String(PROP_TEX.get(kind, PROP_TEX["barrel"])))
        spr2.position = Vector2(0, _iso_obj_off(PROP_ISO_H.get(kind, 20),
            PROP_SCALE))
        spr2.scale = Vector2(PROP_SCALE, PROP_SCALE)   # шаг 35: крупнее
        node.add_child(spr2)
        vis_node = spr2
    # Шаг 24: визуальный узел пропа — последний добавленный ребёнок
    if not _interactives.is_empty() \
            and (_interactives.back() as Dictionary)["node"] == node:
        (_interactives.back() as Dictionary)["sprite"] = vis_node
    # цветной свет пропа (жаровни/кристаллы/фонарь) — у источника
    match kind:
        "brazier":
            _add_prop_glow(node, Color(1.0, 0.5, 0.2, 0.4), Vector2(0, -12), 2.1)
        "crystal":
            _add_prop_glow(node, Color(0.4, 0.75, 0.9, 0.32), Vector2(0, -12), 1.7)
        "crystal_violet":
            _add_prop_glow(node, Color(0.7, 0.5, 1.0, 0.32), Vector2(0, -12), 1.7)
        "lantern":
            _add_prop_glow(node, Color(1.0, 0.8, 0.5, 0.36), Vector2(0, -18), 1.8)
    # шаг 43: крупный реквизит (троне/жаровня/кристаллы/фонарь/бочка/ящик)
    # гаснет вместе с перекрывающей сущность стеной (прозрачность спрайта;
    # коллизии и интерактив не меняются)
    if vis_node != null and kind in ["throne", "brazier", "crystal",
            "crystal_violet", "lantern", "barrel", "crate"]:
        _ghost_props.append({"spr": vis_node, "tile": tile})
    _entities.add_child(node)
    return out_rec

func _add_prop_glow(node: Node2D, color: Color, pos: Vector2,
        scale_f: float) -> void:
    var glow := Sprite2D.new()
    glow.texture = _glow_tex
    glow.material = _glow_mat
    glow.scale = Vector2(scale_f, scale_f)
    glow.modulate = color
    glow.position = pos
    node.add_child(glow)

## Шаг 36/38: проекция «сетка -> мир» — центр ромба клетки. Пока этаж не
## собран (_ground == null), работает старая квадратная математика.
## Слой ужат (ISO_TEX_SCALE): координаты слоя переводятся в мировые.
func iso_pos(tile: Vector2) -> Vector2:
    if _ground == null:
        return Vector2(tile.x * 16.0 + 8.0, tile.y * 16.0 + 8.0)
    return _ground.map_to_local(Vector2i(roundi(tile.x), roundi(tile.y))) \
        * ISO_TEX_SCALE


## Шаг 37: вертикальный оффсет спрайта, чтобы ОСНОВАНИЕ объекта (низ
## холста) стояло на ромбе клетки (+3 — чуть ниже центра, 1px «втоплен»
## в пол). h — высота холста, s — масштаб спрайта.
func _iso_obj_off(h: int, s: float) -> float:
    return 3.0 - h * s * 0.5

## Шаг 36/38: обратная проекция «мир -> сетка» (точка внутри ромба клетки).
func _tile_at(pos: Vector2) -> Vector2i:
    if _ground == null:
        return Vector2i(int(floor(pos.x / 16.0)), int(floor(pos.y / 16.0)))
    return _ground.local_to_map(pos / ISO_TEX_SCALE)

## Ноги сущности: чуть ниже центра ромба — точка остаётся внутри своей
## клетки (важно для _tile_is_solid под ногами).
func _feet_pos(tile: Vector2) -> Vector2:
    return iso_pos(tile) + Vector2(0, 2)

func _add_shadow(parent: Node2D, width_scale: float = 1.0) -> Sprite2D:
    var sh := Sprite2D.new()
    sh.texture = _shadow_tex
    sh.position = Vector2(0, 2)
    sh.scale = Vector2(width_scale, 1.0)
    parent.add_child(sh)
    return sh

func _make_frames(tex: Texture2D, fw: int = CHAR_W, fh: int = CHAR_H) -> SpriteFrames:
    var frames := SpriteFrames.new()
    frames.remove_animation("default")
    var rows := [
        ["idle_down", 0, 6, 3.0], ["idle_side", 1, 6, 3.0], ["idle_up", 2, 6, 3.0],
        ["walk_down", 3, 4, 7.0], ["walk_side", 4, 4, 7.0], ["walk_up", 5, 4, 7.0],
    ]
    for r in rows:
        var anim: String = r[0]
        frames.add_animation(anim)
        frames.set_animation_speed(anim, r[3])
        frames.set_animation_loop(anim, true)
        for i in range(int(r[2])):
            var at := AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(i * fw, int(r[1]) * fh, fw, fh)
            frames.add_frame(anim, at)
    return frames

# ---------------------------------------------------------------- враги

## Противник этажа: спрайт 24x32 (тот же формат листов, что у героев),
## маленькое тело (блокирует героя). Враги не говорят — зоны клика нет.
## elite (шаг 15): «элитный чемпион» — крупнее (1.25x), вдвое жилистей,
## больнее и втрое богаче; имя — с приставкой «Элитный ».
func _spawn_foe(def: Dictionary, tile: Vector2i, elite: bool = false) -> Dictionary:
    return FoeAi.spawn_foe(self, def, tile, elite)   # шаг 28

func _spawn_boss(tile: Vector2i) -> void:
    FoeAi.spawn_boss(self, tile)   # шаг 28

func _make_hp_bar(hp: int, s: float) -> ProgressBar:
    return FoeAi.hp_bar_for(self, hp, s)   # шаг 28

# ---------------------------------------------------------------- лестницы

## ШАГ 48: прежний плоский спрайт лестницы/портала — страховка, когда в
## диораме не хватило слотов (PropDoll.make вернул null). Внешность как
## в шаге 35/37, позиция/масштаб прежние.
func _flat_stairs_sprite(method: String) -> Sprite2D:
    var flat := Sprite2D.new()
    match method:
        "_use_stairs_down":
            flat.texture = load(STAIRS_DOWN_TEX)
        "_use_stairs_up":
            flat.texture = load(STAIRS_UP_TEX)
        _:
            flat.texture = load(PORTAL_TEX)
    flat.scale = Vector2(STAIRS_SCALE, STAIRS_SCALE)
    flat.position = Vector2(0, STAIRS_ISO_OFF if method != "_use_stairs_exit" \
            else PORTAL_ISO_OFF)
    return flat

## ШАГ 51: ИЗО-спрайт лестницы «вверх» (stairs_up_iso.png).
## ШАГ 53: ПЕРЕРИСОВКА «лучше и качественнее» (tools/gen_stairs_step53.py):
## холст 4x (288x248, скейл 0.25 -> мир 72x62), супер-сэмплинг SS=3,
## процедурный камень (fbm-шум + кладка + трещины + AO), 5 ступеней +
## площадка с ярким холодным проёмом, порог-плита у основания, бордюры,
## контактная тень, световой луч на ступени, тёмный контур силуэта.
## Базовая проступь (центр холста (48,196)) посажена ЦЕНТРОМ на ромб
## клетки: оффсет (24,-18) компенсирует её смещение от центра холста.
## Лестница «вниз» — КОЛОДЕЦ (холст 168x136, скейл 0.25 -> мир 42x34):
## светлая кромка из отдельных нависающих камней, тёмная шахта с кладкой,
## марш из 5 проступей, уходящих вдоль нижней грани к фиолетовому
## свечению бездны (поверх тайла дыры TILE_HOLE).
const STAIRS_UP_ISO_TEX := "res://assets/sprites/props/stairs_up_iso.png"
const STAIRS_UP_ISO_SCALE := 0.25     # холст 4x 288x248 -> мир 72x62
const STAIRS_UP_ISO_OFF := Vector2(24, -18)  # базовая ступень на ромбе клетки
const STAIRS_DOWN_ISO_TEX := "res://assets/sprites/props/stairs_down_iso.png"
const STAIRS_DOWN_ISO_SCALE := 0.25   # холст 4x 168x136 -> мир 42x34
const STAIRS_DOWN_ISO_OFF := Vector2(0, 0)   # устье колодца по ромбу клетки
## ШАГ 54: сортировочный сдвиг лестницы ВВЕРХ (вместо z_index=2): марш
## поднимается к СВ, перекрывая тайлы ЗА собой (север — y меньше), но
## сущности ЮЖНЕЕ лестницы (перед ней, y >= cy+4) рисуются ПОВЕРХ её
## контактной тени — прежний z_index=2 клал тень на героя.
const STAIRS_SORT_DY := 3.9

## Лестница (шаг 24, п.5): тайл на полу + зона клика (Area2D), а также
## СВЕТ, восходящие искры, крупный спрайт ступеней и подпись — лестницы
## теперь видно издалека и хочется подойти. По E — ближайшая в радиусе.
func _register_stairs(store: Dictionary, title: String, tile: Vector2i,
        method: String) -> void:
    var center := iso_pos(Vector2(tile))   # шаг 36: изометрия
    var area := Area2D.new()
    area.input_pickable = true
    area.collision_layer = 4
    area.collision_mask = 0
    var shape := CollisionShape2D.new()
    var rect := RectangleShape2D.new()
    rect.size = Vector2(24, 24)   # шаг 24: зона клика шире
    shape.shape = rect
    area.add_child(shape)
    area.input_event.connect(_on_stairs_input.bind(method))
    var marker := Node2D.new()
    marker.name = title
    # ШАГ 54: лестница ВВЕРХ сортируется на cy+3.9 — ПОСЛЕ тайла пола
    # своей клетки, но ПЕРЕД сущностями южнее (как двери, без z_index);
    # колодец ВНИЗ остаётся на cy: его кромка — «дальняя» часть дыры,
    # герой СЕВЕРНЕЕ колодца корректно прячется за кромку.
    var sort_dy := STAIRS_SORT_DY if method == "_use_stairs_up" else 0.0
    marker.position = center + Vector2(0, sort_dy)
    marker.add_child(area)
    # --- ШАГ 52: лестница «вверх» — ЦЕЛЬНАЯ ИЗО-лестница вдоль изооси
    # (ступени с подступенками и боковым профилем, площадка со светом).
    # РАБОТА НАД ОШИБКАМИ (п.4): лестница «вниз» — КОЛОДЕЦ: тайл дыры в
    # атласе полов + спрайт кромки/ступеней/свечения (z=0 — по y-sort:
    # герой южнее рисуется ПОВЕРХ кромки, севернее — ЗА ней).
    var spr: CanvasItem = null
    match method:
        "_use_stairs_up":
            var iso := Sprite2D.new()
            iso.texture = load(STAIRS_UP_ISO_TEX)
            iso.scale = Vector2(STAIRS_UP_ISO_SCALE, STAIRS_UP_ISO_SCALE)
            iso.position = STAIRS_UP_ISO_OFF - Vector2(0, sort_dy)
            marker.add_child(iso)
            spr = iso
        "_use_stairs_down":
            var pit := Sprite2D.new()
            pit.texture = load(STAIRS_DOWN_ISO_TEX)
            pit.scale = Vector2(STAIRS_DOWN_ISO_SCALE, STAIRS_DOWN_ISO_SCALE)
            pit.position = STAIRS_DOWN_ISO_OFF
            marker.add_child(pit)
            spr = pit
        _:
            spr = _flat_stairs_sprite(method)
    # --- мягкий свет: у лестницы свой оттенок (вверх — синий, вниз —
    # фиолет, выход/портал — золото). Шаг 39: свет ЛЕЖИТ ЗА спрайтом
    # (аддитивное пятно больше не заливает ступени) и чуть компактнее
    var color := Color(0.6, 0.75, 1.0, 0.4)
    if method == "_use_stairs_down":
        # ШАГ 52: ореол колодца тише — тьма шахты не должна «засветляться»
        color = Color(0.7, 0.5, 1.0, 0.26)
    elif method == "_use_stairs_exit":
        color = PORTAL_COLOR_A
    var glow := Sprite2D.new()
    glow.texture = _glow_tex
    glow.material = _glow_mat
    glow.scale = Vector2(1.4, 1.4)
    glow.modulate = color
    glow.position = Vector2(0, -8)
    marker.add_child(glow)
    marker.move_child(glow, 0)   # свет — за спрайтом лестницы
    var pulse := glow.create_tween().set_loops()
    pulse.tween_property(glow, "modulate:a", color.a * 0.55, 0.9) \
        .set_trans(Tween.TRANS_SINE)
    pulse.tween_property(glow, "modulate:a", color.a, 0.9) \
        .set_trans(Tween.TRANS_SINE)
    # --- восходящие искры (вниз — опадающие): лестница «дышит»
    var sparks := CPUParticles2D.new()
    sparks.amount = 7
    sparks.lifetime = 1.1
    sparks.position = Vector2(0, -2)
    sparks.direction = Vector2(0, -1) if method != "_use_stairs_down" \
        else Vector2(0, 1)
    sparks.spread = 16.0
    sparks.initial_velocity_min = 6.0
    sparks.initial_velocity_max = 16.0
    sparks.scale_amount_min = 1.0
    sparks.scale_amount_max = 2.0
    sparks.color = Color(color.r, color.g, color.b, 0.75)
    sparks.emitting = true
    marker.add_child(sparks)
    # --- подпись: имя лестницы над ней (как у NPC); у портала выхода
    # своя подпись в _spawn_portal — чтобы не дублировать
    if method != "_use_stairs_exit":
        var label := Label.new()
        label.text = title
        label.position = Vector2(-56, -float(CHAR_H) * 2 - 6)
        label.size = Vector2(112, 12)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.add_theme_font_size_override("font_size", 8)
        label.add_theme_color_override("font_color", COLOR_GOLD)
        label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
        label.add_theme_constant_override("shadow_offset_y", 1)
        marker.add_child(label)
    _level_root.add_child(marker)
    store["pos"] = center
    store["area"] = area

func _on_stairs_input(_viewport: Node, event: InputEvent, _shape_idx: int,
        method: String) -> void:
    if event is InputEventMouseButton and event.pressed \
            and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
        # клик по лестнице: РЯДОМ (<= USE_R) — подняться/спуститься сразу;
        # издалека — подсказка (ходьба на клик убрана). Второй обработчик
        # того же клика (gui_input) гасится меткой времени _click_dialog_at.
        if Time.get_ticks_msec() - _click_dialog_at <= 100:
            return
        _click_dialog_at = Time.get_ticks_msec()
        _use_near_or_hint(Callable(self, "_use_stairs").bind(method),
            _stairs_pos_for(method))

## Позиция лестницы/портала по имени метода (для подхода шага 45).
func _stairs_pos_for(method: String) -> Vector2:
    match method:
        "_use_stairs_up":
            return _stairs_up.get("pos", Vector2.INF)
        "_use_stairs_down":
            return _stairs_down.get("pos", Vector2.INF)
        "_use_stairs_exit":
            return _stairs_exit.get("pos", Vector2.INF)
    return Vector2.INF

func _use_stairs(method: String) -> void:
    if _player_dead or player == null:
        return
    match method:
        "_use_stairs_up":
            if _floor_num <= 1:
                _leave_dungeon()
            else:
                _goto_floor(_floor_num - 1)
        "_use_stairs_down":
            # шаг 19: убивать всех не обязательно — лестница открыта сразу
            Sfx.play("stairs")
            _show_hint(STAIRS_DOWN_HINT, 2.5)
            _goto_floor(_floor_num + 1)
        "_use_stairs_exit":
            _leave_dungeon()

## Переход на этаж: этажи генерируются заново — рогалик.
## Шаг 32 (фикс): призывы (демоны/армия/босс) ходят с героем И МЕЖДУ
## этажами: перед пересборкой этажа их хп пишется в Game (stash), после —
## союзники пересобираются на новом этаже (restore). Раньше узлы союзников
## оставались в снесённом этаже: Game считал демонов активными, а на поле
## их не было («изгнаны»), и повторный вызов терял боеспособность.
func _goto_floor(floor_num: int) -> void:
    Minions.stash_allies(self)
    Minions.clear_scene_allies(self)
    _load_floor(floor_num)
    Minions.restore_allies(self)
    if _camera != null:
        _camera.reset_smoothing()

## Шаг 19: лестница вниз открыта сразу — убивать всех не обязательно.
## Враги стали необязательными (с них опыт и золото), босс всё так же
## сторожит только свой выход на последнем этаже.
func _stairs_open() -> bool:
    return true

## Покинуть подземелье: вернуться в замок (прогресс этажей обнуляется).
func _leave_dungeon() -> void:
    Game.dungeon_floor = 0
    Platform.gameplay_stop()
    get_tree().change_scene_to_file(WORLD_SCENE)

## Выход в замок на этаже босса, когда босс давно повержен.
## Тайл сдвигается, если на нём стоит сундук (шаг 14).
func _place_exit(tile: Vector2i) -> void:
    tile = _free_exit_tile(tile)
    _set_grid_cell(tile, "X")
    if _ground != null:
        _ground.set_cell(tile, _tile_source_id, TILE_EXIT)
    _register_stairs(_stairs_exit, EXIT_NAME, tile, "_use_stairs_exit")
    _spawn_portal(_stairs_exit["pos"])

## Портал в замок (шаг 24, п.1): анимированный выход из данжа — два
## вращающихся кольца света, восходящие искры и подпись. Клик по нему
## работает как по лестнице-выходу (зона 28 px), E — тоже.
func _spawn_portal(pos: Vector2) -> void:
    var node := Node2D.new()
    node.name = "Portal"
    node.add_to_group("portal")
    node.position = pos
    var ring_a := Sprite2D.new()
    ring_a.texture = _glow_tex
    ring_a.material = _glow_mat
    ring_a.scale = Vector2(1.7, 1.7)
    ring_a.modulate = PORTAL_COLOR_A
    ring_a.position = Vector2(0, -12)   # шаг 37: столб света над кольцом
    node.add_child(ring_a)
    var ring_b := Sprite2D.new()
    ring_b.texture = _glow_tex
    ring_b.material = _glow_mat
    ring_b.scale = Vector2(1.1, 1.1)
    ring_b.modulate = PORTAL_COLOR_B
    ring_b.position = Vector2(0, -20)
    node.add_child(ring_b)
    # вращение колец в противофазе — портал «живой»
    var ta := ring_a.create_tween().set_loops()
    ta.tween_property(ring_a, "rotation", TAU, 3.2).from(0.0)
    ta.parallel().tween_property(ring_a, "scale", Vector2(1.9, 1.9), 1.2) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    ta.chain().tween_property(ring_a, "scale", Vector2(1.6, 1.6), 1.2) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    var tb := ring_b.create_tween().set_loops()
    tb.tween_property(ring_b, "rotation", -TAU, 2.4).from(0.0)
    tb.parallel().tween_property(ring_b, "modulate:a",
        PORTAL_COLOR_B.a * 0.55, 0.7).set_trans(Tween.TRANS_SINE)
    tb.tween_property(ring_b, "modulate:a", PORTAL_COLOR_B.a, 0.7) \
        .set_trans(Tween.TRANS_SINE)
    # столб восходящих искр
    var sparks := CPUParticles2D.new()
    sparks.amount = 12
    sparks.lifetime = 1.3
    sparks.position = Vector2(0, -4)
    sparks.direction = Vector2(0, -1)
    sparks.spread = 14.0
    sparks.initial_velocity_min = 10.0
    sparks.initial_velocity_max = 26.0
    sparks.scale_amount_min = 1.0
    sparks.scale_amount_max = 2.2
    sparks.color = Color(0.5, 0.9, 0.65, 0.8)
    sparks.emitting = true
    node.add_child(sparks)
    var label := Label.new()
    label.text = PORTAL_NAME
    label.position = Vector2(-56, -52)
    label.size = Vector2(112, 12)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 8)
    label.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
    label.add_theme_constant_override("shadow_offset_y", 1)
    node.add_child(label)
    # собственная зона клика 28 px: клик = выход в замок
    var area := Area2D.new()
    area.input_pickable = true
    area.collision_layer = 4
    area.collision_mask = 0
    var shape := CollisionShape2D.new()
    var rect := RectangleShape2D.new()
    rect.size = Vector2(28, 28)
    shape.shape = rect
    area.add_child(shape)
    area.input_event.connect(_on_portal_input)
    node.add_child(area)
    _level_root.add_child(node)

func _on_portal_input(_viewport: Node, event: InputEvent,
        _shape_idx: int) -> void:
    if event is InputEventMouseButton and event.pressed \
            and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
        # портал: рядом — сразу; издалека — подсказка (клик-ходьбы нет)
        if Time.get_ticks_msec() - _click_dialog_at <= 100:
            return
        _click_dialog_at = Time.get_ticks_msec()
        _use_near_or_hint(Callable(self, "_use_stairs").bind(
            "_use_stairs_exit"), _stairs_pos_for("_use_stairs_exit"))

## Тайл выхода, свободный от сундуков: если на тайле стоит сундук,
## выход появляется на ближайшем свободном полу рядом (по спирали).
func _free_exit_tile(tile: Vector2i) -> Vector2i:
    var offsets := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0),
        Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0),
        Vector2i(0, 2), Vector2i(0, -2)]
    for off in offsets:
        var t: Vector2i = tile + off
        if t.x <= 0 or t.y <= 0 or t.x >= DungeonBestiary.MAP_W - 1 \
                or t.y >= DungeonBestiary.MAP_H - 1:
            continue
        if DungeonBestiary.SOLID.contains(_grid[t.y][t.x]):
            continue
        var chest_here := false
        for chest in _chests:
            if (chest["tile"] as Vector2i) == t:
                chest_here = true
                break
        if not chest_here:
            return t
    return tile

# ---------------------------------------------------------------- сундуки (шаг 14)

## Сундук этажа: спрайт 16×16, маленькое тело (блокирует героя),
## зона клика (Area2D). Открывается кликом или E в радиусе 26 px.
func _spawn_chest(tile: Vector2i) -> void:
    var center := iso_pos(Vector2(tile))   # шаг 36: изометрия
    var node := Node2D.new()
    node.name = "Chest_%d_%d" % [tile.x, tile.y]
    node.position = center
    var spr := Sprite2D.new()
    spr.texture = load(CHEST_CLOSED_TEX)
    spr.scale = Vector2(CHEST_SCALE, CHEST_SCALE)   # шаг 35: сундук крупнее
    # шаг 37: основание сундука на ромбе (холст 16x16, оба состояния)
    spr.position = Vector2(0, _iso_obj_off(CHEST_ISO_H, CHEST_SCALE))
    node.add_child(spr)
    _add_shadow(node, 0.8)
    # Шаг 35: сундук ПРОХОДИМ — StaticBody2D убран: сундуки больше не
    # закрывают проходы. Открытие по клику/E (Area2D) работает как раньше.
    var area := Area2D.new()
    area.input_pickable = true
    area.collision_layer = 4
    area.collision_mask = 0
    var area_shape := CollisionShape2D.new()
    var rect := RectangleShape2D.new()
    rect.size = Vector2(20, 20)
    area_shape.shape = rect
    area.add_child(area_shape)
    node.add_child(area)
    _entities.add_child(node)
    var chest := {"tile": tile, "pos": center, "node": node,
        "sprite": spr, "opened": false}
    area.input_event.connect(_on_chest_input.bind(chest))
    _chests.append(chest)

func _on_chest_input(_viewport: Node, event: InputEvent, _shape_idx: int,
        chest: Dictionary) -> void:
    if event is InputEventMouseButton and event.pressed \
            and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
        # клик по сундуку: рядом — открыть; издалека — подсказка
        if Time.get_ticks_msec() - _click_dialog_at <= 100:
            return   # клик уже забрал другой обработчик (интерактив/gui)
        _click_dialog_at = Time.get_ticks_msec()
        _use_near_or_hint(Callable(self, "_open_chest").bind(chest),
            chest["pos"])

## Открыть сундук (шаг 14): содержимое и качество — Loot.chest_loot;
## сундук всегда не пуст (золото или предмет). Открытый — пуст.
func _open_chest(chest: Dictionary) -> void:
    if _player_dead:
        return
    if bool(chest.get("opened", false)):
        _show_hint(CHEST_EMPTY_HINT, 2.0)
        return
    chest["opened"] = true
    (chest["sprite"] as Sprite2D).texture = load(CHEST_OPEN_TEX)
    var pos: Vector2 = chest["pos"]
    _spell_poof(pos + Vector2(0, -6), COLOR_GOLD)
    Sfx.play("chest")
    # шаг 34: в сундуке может лежать одноразовый ключ от запертых комнат
    # (плюс немного золота на память). ШАГ 48: шанс — Loot.KEY_DROPS
    if randi() % 100 < int(Loot.KEY_DROPS.get("chest", 6)):
        Game.add_gold(randi_range(4, 12))
        _give_key_drop(pos, CHEST_KEY_HINT)
        return
    # шаг 33: сундук чаще отдаёт то, что подходит герою
    var loot := Loot.chest_loot(_floor_num, Game.hero_id, Game.is_mage())
    if loot.has("item_id"):
        var item_id := String(loot["item_id"])
        var quality := String(loot.get("quality", "gray"))
        Game.add_item({"item_id": item_id, "title": ItemDB.title(item_id),
            "quality": quality})
        _show_hint(String(CHEST_ITEM_HINT) % ItemDB.title(item_id), 3.5)
        # шаг 19: добыча — иконкой в центре экрана на пару секунд
        _show_loot_popup(ItemDB.title(item_id), ItemDB.icon(item_id), quality)
        return
    var amount := maxi(1, int(loot.get("gold", 10)))
    Game.add_gold(amount)
    _show_hint(String(CHEST_GOLD_HINT) % amount, 3.0)
    _show_loot_popup("+%d золота" % amount,
        "res://assets/sprites/icons/pouch_gold.png", "gold")
    Sfx.play("coin")

# ----------------------------------- интерактивный реквизит (шаг 24, п.6)

func _on_prop_input(_viewport: Node, event: InputEvent, _shape_idx: int,
        rec: Dictionary) -> void:
    if event is InputEventMouseButton and event.pressed \
            and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
        # клик по реквизиту: рядом — использовать; издалека — подсказка
        if Time.get_ticks_msec() - _click_dialog_at <= 100:
            return   # клик уже забрал другой обработчик (интерактив/gui)
        _click_dialog_at = Time.get_ticks_msec()
        _use_near_or_hint(Callable(self, "_use_interactive").bind(rec),
            rec["pos"])

## Использовать интерактивный объект (шаг 24, п.6):
## бочка/ящик — разбить (золото или пусто), мешок — развязать,
## кристалл — разделиться силой (мана магу, хп остальным), фонарь — вспышка.
func _use_interactive(rec: Dictionary) -> void:
    if _player_dead or player == null:
        return
    if bool(rec.get("used", false)):
        return
    rec["used"] = true
    var kind := String(rec["kind"])
    var pos: Vector2 = rec["pos"]
    match kind:
        "barrel", "crate":
            (rec["sprite"] as Node2D).visible = false
            (rec["body"] as StaticBody2D).get_child(0).call_deferred(
                "set_disabled", true)
            _spawn_hit_impact(pos + Vector2(0, -6), Color(0.72, 0.55, 0.35))
            _spell_poof(pos + Vector2(0, -8), Color(0.68, 0.5, 0.3))
            Sfx.play("chest", -4.0)
            # шаг 34: в бочке/ящике может лежать одноразовый ключ.
            # ШАГ 48: шансы — из единой таблицы Loot.KEY_DROPS; ГАРАНТИРОВАННЫЙ
            # ключ (бочка помечена на этаже с запертыми комнатами) — всегда;
            # ещё в бочках стало падать оружие (Loot.PROP_GEAR_CHANCE)
            if bool(rec.get("guaranteed_key", false)) \
                    or randi() % 100 < int(Loot.KEY_DROPS.get("prop", 6)):
                rec["guaranteed_key"] = false   # гарантия сгорает вместе с бочкой
                _give_key_drop(pos, PROP_KEY_HINT)
            elif randi() % 100 < int(Loot.PROP_GEAR_CHANCE):
                var prop_gear := Loot.prop_weapon_drop(_floor_num, Game.hero_id)
                if prop_gear.is_empty():
                    var g_amt := randi_range(4, 12)
                    Game.add_gold(g_amt)
                    Sfx.play("coin")
                    _show_hint(String(PROP_BREAK_GOLD_HINT) % g_amt, 2.2)
                    _show_loot_popup("+%d золота" % g_amt,
                        "res://assets/sprites/icons/pouch_gold.png", "gold")
                else:
                    var pg_id := String(prop_gear["item_id"])
                    Game.add_item({"item_id": pg_id, "title": ItemDB.title(pg_id),
                        "quality": String(prop_gear.get("quality", "gray"))})
                    Sfx.play("coin", -2.0)
                    _show_hint(String(PROP_WEAPON_HINT) % ItemDB.title(pg_id), 2.6)
                    _show_loot_popup(ItemDB.title(pg_id), ItemDB.icon(pg_id),
                        String(prop_gear.get("quality", "gray")))
            elif randi() % 100 < 45:
                var amount := randi_range(4, 12)
                Game.add_gold(amount)
                Sfx.play("coin")
                _show_hint(String(PROP_BREAK_GOLD_HINT) % amount, 2.2)
                _show_loot_popup("+%d золота" % amount,
                    "res://assets/sprites/icons/pouch_gold.png", "gold")
            else:
                _show_hint(PROP_BREAK_EMPTY_HINT, 2.0)
        "sacks":
            (rec["sprite"] as Node2D).visible = false
            _spell_poof(pos + Vector2(0, -8), Color(0.62, 0.58, 0.44))
            var amount2 := randi_range(2, 8)
            Game.add_gold(amount2)
            Sfx.play("coin")
            _show_hint(String(PROP_SACKS_HINT) % amount2, 2.2)
            _show_loot_popup("+%d золота" % amount2,
                "res://assets/sprites/icons/pouch_gold.png", "gold")
        "crystal", "crystal_violet":
            var tint := Color(0.4, 0.75, 0.9) if kind == "crystal" \
                else Color(0.7, 0.5, 1.0)
            _spell_poof(pos + Vector2(0, -10), tint)
            _spawn_ring(pos + Vector2(0, -8), tint, 1.6)
            Sfx.play("heal", -4.0)
            if Game.is_mage():
                var restored := Game.restore_mana(15)
                _show_hint(String(CRYSTAL_MANA_HINT) % restored, 2.4)
            else:
                var healed := Game.heal_hp(5)
                _show_hint(String(CRYSTAL_HP_HINT) % healed, 2.4)
            var spr_node: Node2D = rec["sprite"]
            spr_node.modulate = Color(0.55, 0.55, 0.6)
        "lantern":
            _spell_poof(pos + Vector2(0, -12), Color(1.0, 0.85, 0.5))
            _spawn_ring(pos + Vector2(0, -10), Color(1.0, 0.8, 0.45, 0.6), 2.4)
            Sfx.play("stairs", -6.0)
            _show_hint(LANTERN_HINT, 2.2)
            (rec["sprite"] as Node2D).modulate = Color(1.15, 1.1, 0.95)
        _:
            rec["used"] = false

# --------------------------------- запертые двери и ключи (шаг 34)

## Шаг 34: запертые двери этажа — спрайт двери на тайле «D» (стена).
## Клик по двери (или E рядом) при ключе открывает её: тайл становится
## полом, спрайт исчезает, ключ тратится. Без ключа — отказ и подсказка.
## ШАГ 51: ИЗОМЕТРИЧЕСКИЕ ДВЕРИ — как стены, атласной изометрией 2:1
## (ромбы/фасады, рёбра 26.57°). Прежний PropDoll (3D-диорама, наклон 45°)
## «смотрел на игрока» и не совпадал наклонами с фасадами стен —
## ШАГ 51 возвращает двери в плоскость фасада: спрайт-параллелограмм
## рёбрами лёг ТОЧНО по рёбрам блока стены (перпендикулярность проходу
## = параллельность стене).
## ШАГ 52 (проверено рендером): в DIAMOND_DOWN полоса стен ВДОЛЬ оси X
## (соседи E/W — стены) видна своим фасадом Y+ (южная грань, рёбра
## slope +0.5) — это текстура door_ns; полоса ВДОЛЬ оси Y (соседи N/S —
## стены) — фасадом X+ (восточная грань, slope -0.5) — текстура door_ew.
## Состояния: closed/locked (скважина+засов) /open (рама остаётся НАВСЕГДА,
## тёмный проём + створка у косяк — дверь не исчезает после открытия).
const DOOR_ISO_TEX := {
    "ew_closed": "res://assets/sprites/props/door_ew_closed.png",
    "ew_locked": "res://assets/sprites/props/door_ew_locked.png",
    "ew_open": "res://assets/sprites/props/door_ew_open.png",
    "ns_closed": "res://assets/sprites/props/door_ns_closed.png",
    "ns_locked": "res://assets/sprites/props/door_ns_locked.png",
    "ns_open": "res://assets/sprites/props/door_ns_open.png",
}
## ШАГ 56: «двери слишком мелкие». Холст 32x76 рисовался в МИРОВЫХ
## координатах (в генераторе xc в [-6;+6] = мировые px), поэтому scale 0.5
## сжимал полотно вдвое: высота рамы 29 px превращалась в 14.5 px при
## фасаде стены 32 px. 0.8 даёт полотно ~29 px (контент с контуром 33 px)
## и ширину ~10 px — фасад 8 px + копланарный сосед, как задумано.
const DOOR_ISO_SCALE := 0.8          # холст 32x76 -> контент ~10x33 мира

## ====================================================== ШАГ 54: ИЗО-ГЕОМЕТРИЯ
## ЕДИНЫЙ источник посадки объектов на фасады/пол (проверено зондом
## tests/probe_geom54: нижняя кромка блока стены = нижние рёбра базового
## ромба клетки; ромб-верх блока — на ISO_WALL_H выше центра клетки).
## Клетка — ромб 16x8 (ISO_TILE_HW x ISO_TILE_HH — полуразмеры).
## Блок стены одной клетки (мир, центр клетки в (0,0)):
##   ромб-верх:      центр (0, -ISO_WALL_H), вершины N (0,-4) E (8,0)
##                   S (0,4) W (-8,0) вокруг него;
##   южный фасад Y+:  параллелограмм x in [-8, 0],  низ y = +0.5x + 4;
##   восточный фасад X+: x in [0, +8], низ y = -0.5x + 4.
const ISO_TILE_HW := 8.0     # полуширина ромба клетки (мир, px)
const ISO_TILE_HH := 4.0     # полувысота ромба клетки (мир, px)
const ISO_FACADE_SLOPE := 0.5

## Нижняя кромка фасада стены в точке x (мир, rel центра клетки).
## side: "ns" — южный фасад (Y+, slope +0.5), "ew" — восточный (X+, -0.5).
func _facade_bottom_y(side: String, x: float) -> float:
    return (ISO_FACADE_SLOPE if side == "ns" else -ISO_FACADE_SLOPE) * x \
        + ISO_TILE_HH

## Параллелограмм фасада (мир, rel центра клетки) — эталон для зондов.
func _facade_poly(side: String) -> PackedVector2Array:
    var h := float(ISO_WALL_H)
    if side == "ns":
        return PackedVector2Array([Vector2(-ISO_TILE_HW, -h),
            Vector2(0, -h + ISO_TILE_HH), Vector2(0, ISO_TILE_HH),
            Vector2(-ISO_TILE_HW, 0)])
    return PackedVector2Array([Vector2(0, -h + ISO_TILE_HH),
        Vector2(ISO_TILE_HW, -h), Vector2(ISO_TILE_HW, 0),
        Vector2(0, ISO_TILE_HH)])

## ---------------------------------------------------------- посадка дверей
## РАБОТА НАД ОШИБКАМИ (шаг 56: «двери слишком мелкие»). Холст двери
## 32x76 нарисован в МИРОВЫХ px (см. tools/gen_doors_step54.py: контент
## xc в [-6;+6] — 12 мир.px, рама 29 px). Прежний scale 0.5 сжимал полотно
## вдвое — дверь терялась на фасаде высотой 32 px. Теперь scale 0.8:
## контент ~12x33 мира (рама 29 px + контур), ширина ~10 px — свой сегмент
## фасада (8 px) плюс копланарный сосед (ns — западнее, ew — севернее).
## Низ полотна снова ВЫЧИСЛЕН из геометрии фасада (см. оффсеты ниже).
const DOOR_FACADE_OFF_NS := Vector2(-4.8, -11.2)  # центр холста rel клетки
const DOOR_FACADE_OFF_EW := Vector2(4.8, -12.0)
## Сортировочный сдвиг узла двери (вместо z_index!): узел на cy+3.9
## рисуется ПОСЛЕ тайла стены своей клетки (cy) и ДО героя/врага,
## стоящего перед дверью (у соседней клетки ноги на cy+6). Соседний
## блок по полосе (i+1, j; cy+4) может накрыть ~1 px кромки полотна —
## не критично. А вот ДИАГОНАЛЬНЫЙ блок (i+1, j+1; cy+8) накрыл бы
## почти всю дверь: такие фасады отсеиваются при генерации
## (DungeonBestiary._facade_uncovered, шаг 56).
## Прежний z_index=2 рисовал дверь ПОВЕРХ героя, стоящего перед проёмом.
const DOOR_SORT_DY := 3.9

func _spawn_doors(level: Dictionary) -> void:
    # Двери ДВУХ видов: запертые «D» (ключ) и обычные «d» (бесплатно).
    # Обе — ИЗО-СПРАЙТЫ в ПЛОСКОСТИ фасада стены (шаг 54: посадка из
    # геомодуля — низ полотна на кромке фасада, без «полётов»).
    # ШАГ 57: ПРОЁМ — ПАРА клеток кольца (шире героя: круг r=5 не
    # пролезает в ромб одной клетки, вписанный радиус 3.58 px). Полотно
    # на каждой клетке своё — свой фасад, свой y-sort, — но запись ОДНА:
    # клик/использование/E открывают обе створки разом.
    var gates: Array = level.get("door_gates", [])
    if gates.is_empty():
        # страховка для карт, сгенерированных до шага 57
        for pair in [[level.get("door_tiles", []), true],
                [level.get("plain_doors", []), false]]:
            for t_v in pair[0]:
                gates.append({"tiles": [t_v], "locked": bool(pair[1])})
    for gate in gates:
        _spawn_gate(gate.get("tiles", []), bool(gate.get("locked", false)))

## Один дверной проём: один спрайт-полотно на клетку, общая запись.
func _spawn_gate(tiles_v: Array, is_locked: bool) -> void:
    var cells: Array[Vector2i] = []
    for t_v in tiles_v:
        cells.append(t_v as Vector2i)
    if cells.is_empty():
        return
    var mid := Vector2.ZERO
    for c in cells:
        mid += Vector2(c)
    mid /= float(cells.size())
    # pos — середина проёма: по ней меряются «рядом/далеко» и эффекты
    var rec := {"tile": cells[0], "tiles": cells, "pos": iso_pos(mid),
        "opened": false, "opening": false, "locked": is_locked,
        "items": []}
    for t in cells:
        var center := iso_pos(Vector2(t))   # шаг 36: изометрия
        var node := Node2D.new()
        node.name = ("DoorLock_%d_%d" if is_locked else "Door_%d_%d") % [t.x, t.y]
        # ШАГ 54: сортировка ПОСЛЕ тайла стены своей клетки —
        # см. DOOR_SORT_DY (z_index больше не используется)
        node.position = center + Vector2(0, DOOR_SORT_DY)
        # ШАГ 52: ориентация ПО СОСЕДЯМ СЕТКИ (проверено рендером):
        # соседи-стены вдоль оси X => полоса стен тянется по X => её
        # видимый фасад Y+ (юг) => текстура door_ns; соседи вдоль Y =>
        # полоса по Y => фасад X+ (восток) => door_ew. Оффсеты идут
        # в паре с текстурой (ns — влево-вниз, ew — вправо-вниз).
        # Парная клетка проёма — стена «#», вторая дверь — «D»/«d»
        # (SOLID), так что ориентация у обеих створок одна и та же.
        var ew := _solid_neighbor(t, Vector2i(1, 0)) \
                and _solid_neighbor(t, Vector2i(-1, 0))
        var ns := _solid_neighbor(t, Vector2i(0, 1)) \
                and _solid_neighbor(t, Vector2i(0, -1))
        var orient := "ns" if ew or not ns else "ew"
        var spr := Sprite2D.new()
        spr.texture = load(String(DOOR_ISO_TEX[
                "%s_%s" % [orient, "locked" if is_locked else "closed"]]))
        spr.scale = Vector2(DOOR_ISO_SCALE, DOOR_ISO_SCALE)
        # ШАГ 54: посадка ИЗ ГЕОМОДУЛЯ — центр холста над серединой
        # контента; компенсация сортировочного сдвига узла (низ
        # полотна ложится ровно на нижнюю кромку фасада клетки).
        spr.position = (DOOR_FACADE_OFF_EW if orient == "ew"
            else DOOR_FACADE_OFF_NS) - Vector2(0, DOOR_SORT_DY)
        # БЕЗ z_index: порядок с тайлами и сущностями держит y-sort
        # узла (DOOR_SORT_DY) — герой перед дверью её закрывает.
        node.add_child(spr)
        var area := Area2D.new()
        area.input_pickable = true
        area.collision_layer = 4
        area.collision_mask = 0
        var area_shape := CollisionShape2D.new()
        var rect := RectangleShape2D.new()
        rect.size = Vector2(22, 22)
        area_shape.shape = rect
        area.add_child(area_shape)
        node.add_child(area)
        _entities.add_child(node)
        area.input_event.connect(_on_door_input.bind(rec))
        rec["items"].append({"tile": t, "node": node, "sprite": spr,
            "orient": orient})
    rec["sprite"] = (rec["items"][0] as Dictionary)["sprite"]
    rec["orient"] = (rec["items"][0] as Dictionary)["orient"]
    _doors.append(rec)

## ШАГ 51: сосед клетки по направлению d — сплошная стена? (граница
## карты считается стеной — дверь и не должна смотреть наружу).
func _solid_neighbor(t: Vector2i, d: Vector2i) -> bool:
    var n := t + d
    if n.x < 0 or n.y < 0 or n.x >= DungeonBestiary.MAP_W \
            or n.y >= DungeonBestiary.MAP_H:
        return true
    return DungeonBestiary.SOLID.contains(_grid[n.y][n.x])

func _on_door_input(_viewport: Node, event: InputEvent, _shape_idx: int,
        rec: Dictionary) -> void:
    if event is InputEventMouseButton and event.pressed \
            and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
        # клик по двери: рядом — открыть; издалека — подсказка
        if Time.get_ticks_msec() - _click_dialog_at <= 100:
            return   # клик уже забрал другой обработчик (интерактив/gui)
        _click_dialog_at = Time.get_ticks_msec()
        _use_near_or_hint(Callable(self, "_try_open_door").bind(rec),
            rec["pos"])

## Открыть дверь. Запертая требует ключ: ключ ОДНОРАЗОВЫЙ и списывается
## РОВНО ОДИН раз (флаг rec.opening выставляется до всяких await —
## повторные клики/сигналы во время анимации гасятся). Обычная дверь
## открывается бесплатно. Коллизия двери держится ДО конца анимации
## (полотно отходит в сторону) — «не отключай коллизии до фактического
## открытия»; после анимации тайл становится полом и навигация получает
## точечное обновление (FoeNav.open_cell) без полной перестройки.
func _try_open_door(rec: Dictionary) -> void:
    if _player_dead or player == null:
        return
    if bool(rec.get("opened", false)) or bool(rec.get("opening", false)):
        return   # повторный ввод во время анимации/после открытия — ничего
    if bool(rec.get("locked", false)):
        if Game.key_count() <= 0:
            _show_hint(DOOR_LOCKED_HINT, 2.8)
            Sfx.play("hit", -6.0)
            # ШАГ 51: дверь-спрайт «дрогнула», но не поддалась (обе створки)
            var tw0: Tween = null
            for it in rec.get("items", []):
                var spr0 := (it as Dictionary).get("sprite") as Sprite2D
                if spr0 == null or not is_instance_valid(spr0):
                    continue
                if tw0 == null:
                    tw0 = create_tween()
                var base_x: float = spr0.position.x
                tw0.tween_property(spr0, "position:x", base_x + 1.5, 0.05)
                tw0.tween_property(spr0, "position:x", base_x, 0.08)
            if tw0 != null:
                rec["shake_tween"] = tw0
            return
        if not Game.consume_key():
            return          # гонка списания (второй источник) — не открываем
    # ШАГ 51: анимация открытия — кроссфейд в ИЗО-текстуру «открыто»:
    # старое полотно гаснет, распахнутая дверь (тёмный проём + створка
    # у косяка) проявляется; РАМА ОСТАЁТСЯ навсегда (не исчезает).
    # ШАГ 57: створок может быть две (широкий проём) — гасим обе.
    rec["opening"] = true
    var old_shake: Tween = rec.get("shake_tween")
    if old_shake != null and old_shake.is_valid():
        old_shake.kill()
    var ghosts: Array[Sprite2D] = []
    var pairs: Array = []   # [полотно, текстура «открыто»]
    for it in rec.get("items", []):
        var spr1 := (it as Dictionary).get("sprite") as Sprite2D
        if spr1 == null or not is_instance_valid(spr1):
            continue
        var open_tex: Texture2D = load(String(DOOR_ISO_TEX[
                "%s_open" % (it as Dictionary).get("orient", "ew")]))
        pairs.append([spr1, open_tex])
        var ghost := Sprite2D.new()
        ghost.texture = open_tex
        ghost.scale = spr1.scale
        ghost.position = spr1.position
        ghost.modulate = Color(1, 1, 1, 0)
        spr1.get_parent().add_child(ghost)
        ghosts.append(ghost)
    if not pairs.is_empty():
        var tw1 := create_tween()
        tw1.set_parallel(true)
        for i in range(pairs.size()):
            tw1.tween_property(pairs[i][0], "modulate:a", 0.0, 0.3)
            tw1.tween_property(ghosts[i], "modulate:a", 1.0, 0.3)
        tw1.chain().tween_callback(func():
            for pr in pairs:
                var s: Sprite2D = pr[0]
                if is_instance_valid(s):
                    s.texture = pr[1]
                    s.modulate = Color(1, 1, 1, 1)
            for g in ghosts:
                if is_instance_valid(g):
                    g.queue_free())
        rec["fade_tween"] = tw1
        rec["_old_tex"] = pairs[0][0].texture
    Sfx.play("chest", -2.0)
    # пока полотно отходит — тайл ещё ТВЁРДЫЙ (коллизия до фактического
    # открытия); ждём конца анимации
    await get_tree().create_timer(DOOR_OPEN_SEC).timeout
    _finish_door_open(rec)

## Финал открытия: клетки проёма — пол, физика и навигация открывают проход.
func _finish_door_open(rec: Dictionary) -> void:
    if bool(rec.get("opened", false)):
        return
    rec["opened"] = true
    _doors.erase(rec)
    # ШАГ 57: проём — 1–2 клетки; открываем ВСЕ (широкий проход).
    var cells: Array = rec.get("tiles", [rec["tile"]])
    for it in rec.get("items", []):
        var isp: Node2D = (it as Dictionary).get("sprite")
        if isp != null:
            _ghost_spr.erase(isp)   # шаг 43: состояние лестницы двери долой
    for t_v in cells:
        var t: Vector2i = t_v
        _set_grid_cell(t, ".")
        _wall_cells.erase(t)   # шаг 38: клетка двери больше не стена
        _ghost_cells.erase(t)
        # ШАГ 48: ТОЧЕЧНОЕ обновление навигации — открылась одна клетка,
        # полной перестройки уровня не нужно (враги/союзники сразу видят путь);
        # FoeNav.open_cell обновляет ОБА графа: и врагов, и героя (с весами)
        FoeNav.open_cell(self, t)
        # тайл двери становится полом (коллизия уходит вместе со стеной)
        _ground.set_cell(t, _tile_source_id, _tile_coord(".", t.x, t.y))
    var pos: Vector2 = rec["pos"]
    # ШАГ 51: ИЗО-дверь НЕ удаляем — открытая дверь (рама + тёмный проём
    # + створка у косяка) остаётся декорацией прохода навсегда.
    _spell_poof(pos + Vector2(0, -6), COLOR_GOLD)
    _spawn_ring(pos + Vector2(0, -6), Color(1.0, 0.84, 0.3, 0.7), 1.6)
    Sfx.play("chest")
    if bool(rec.get("locked", false)):
        _show_hint(DOOR_OPEN_HINT, 2.8)
    else:
        _show_hint(DOOR_PLAIN_OPEN_HINT, 1.6)

## Шаг 34: выдача одноразового ключа (бочка/сундук/враг): в сумку,
## иконкой на экран и подсказкой.
func _give_key_drop(pos: Vector2, hint: String) -> void:
    Game.add_key()
    Sfx.play("coin")
    _spell_poof(pos + Vector2(0, -6), Color(1.0, 0.84, 0.35))
    _show_loot_popup(ItemDB.title("key_door"), ItemDB.icon("key_door"), "gold")
    _show_hint(hint, 3.2)

## ------------------------------------------------ перекрытие обзора (38/43)

## ШАГ 43. Стена/дверь/крупный реквизит гаснут, когда перекрывают сущность:
## силуэт блока 2:1 покрывает клетки к юго-востоку (GHOST_OFFSETS), и этот
## набор НЕ зависит от поворота камеры (канвас вращается жёстко — взаимные
## перекрытия в мировых пикселях инвариантны, замер шага 43). Поэтому герой
## виден «сквозь стену» при ЛЮБОМ угле орбиты. Дополнительно: при повёрнутой
## камере (|cos yaw| < GHOST_NEAR_COS) гаснет сектор стен «между камерой и
## героем» — повёрнутый вид не превращается в «стену перед носом».
## Механика: «лестница» прозрачности (альтернативные тайлы 1..3) + гистерезис
## входа/выхода; шагает _advance_ghost_ladder каждый физический кадр.
## Проверки дёшевы: пересчёт наборов — раз в GHOST_TICK_EVERY кадров (~20 Гц),
## тик итерирует только реально затухающие/появляющиеся клетки.
## instant=true — применить немедленно без лестницы (тесты).
func _update_wall_ghosts(instant := false) -> void:
    if _ground == null or _wall_cells.is_empty():
        return
    if not instant:
        _ghost_tick = (_ghost_tick + 1) % GHOST_TICK_EVERY
        if _ghost_tick != 0:
            return
    var now := Time.get_ticks_msec() / 1000.0
    # ---- происхождения: герой + живые враги/союзники РЯДОМ с ним (или в бою)
    var origins: Array[Vector2i] = []
    var hero_pos := Vector2.INF
    if player != null and not _player_dead:
        hero_pos = player.position
        origins.append(_tile_at(hero_pos))
    for foe in _foes:
        if bool(foe.get("dead", false)):
            continue
        var fnode: Node2D = foe["node"]
        if fnode == null or not is_instance_valid(fnode):
            continue
        if hero_pos.is_finite() and not bool(foe.get("aggro", false)) \
                and fnode.position.distance_to(hero_pos) > GHOST_NEAR_R * 16.0:
            continue   # дальние враги стены не гасят — только «рядом в бою»
        origins.append(_tile_at(fnode.position))
    for ally in _minions:
        var an: Node2D = ally.get("node")
        if an != null and is_instance_valid(an):
            if hero_pos.is_finite() \
                    and an.position.distance_to(hero_pos) > GHOST_NEAR_R * 16.0:
                continue
            origins.append(_tile_at(an.position))
    # ---- клетки-«перекрытия» сущностей (для стен и крупного реквизита)
    var covered_tiles := {}
    var want := {}
    for cell: Vector2i in origins:
        for off: Vector2i in GHOST_OFFSETS:
            covered_tiles[cell + off] = true
    for cell: Vector2i in origins:
        for off: Vector2i in GHOST_OFFSETS:
            var w: Vector2i = cell + off
            if _wall_cells.has(w):
                want[w] = true
    var hero_covered := false
    if hero_pos.is_finite():
        var hcell := _tile_at(hero_pos)
        for off: Vector2i in GHOST_OFFSETS:
            if _wall_cells.has(hcell + off):
                hero_covered = true
                break
    # ---- 2) сектор «между камерой и героем» при повёрнутой камере
    if hero_pos.is_finite() and _cam_side_open():
        var near_dir := Vector2(0, 1).rotated(-_cam_yaw)
        var perp := Vector2(-near_dir.y, near_dir.x)
        var hcell := _tile_at(hero_pos)
        for dy in range(-GHOST_NEAR_R, GHOST_NEAR_R + 1):
            for dx in range(-GHOST_NEAR_R, GHOST_NEAR_R + 1):
                var wc := hcell + Vector2i(dx, dy)
                if not _wall_cells.has(wc):
                    continue
                var o := iso_pos(Vector2(wc)) - hero_pos
                if o.dot(near_dir) >= 8.0 \
                        and absf(o.dot(perp)) <= GHOST_NEAR_PERP * 16.0:
                    want[wc] = true
    # ---- применяем «хотим» к стенам (гистерезис + лестница); изменённая
    # ступень применяется в тайлмап сразу (и в instant-режиме тестов тоже)
    for w: Vector2i in want.keys():
        var st: Dictionary = _ghost_state_for(_ghost_cells, w)
        var r0: int = int(st["rung"])
        _ghost_apply_want(st, true, now, instant)
        if int(st["rung"]) != r0:
            _apply_wall_rung(w, int(st["rung"]))
    for w: Vector2i in _ghost_cells.keys():
        if not want.has(w):
            var st2: Dictionary = _ghost_cells[w]
            var r0b: int = int(st2["rung"])
            _ghost_apply_want(st2, false, now, instant)
            if int(st2["rung"]) != r0b:
                _apply_wall_rung(w, int(st2["rung"]))
            if int(st2["rung"]) == 0:
                _ghost_cells.erase(w)   # восстановлено полностью — чистим
    # ---- двери гаснут вместе со стеной своей клетки; крупный реквизит —
    # если стоит на клетке-«перекрытии» какой-либо сущности
    # ШАГ 51: дверь — обычный Sprite2D (создан сразу при спавне) —
    # ленивая подтяжка спрайт-окна PropDoll больше не нужна
    for rec in _doors:
        for it in rec.get("items", []):
            var spr := (it as Dictionary).get("sprite") as Sprite2D
            if spr == null or not is_instance_valid(spr):
                continue
            var t: Vector2i = (it as Dictionary)["tile"]
            _ghost_spr_want(spr, want.has(t), now, instant)
    for rec in _ghost_props:
        var pspr: Node2D = rec.get("spr")
        if pspr == null or not is_instance_valid(pspr):
            continue
        var ptile: Vector2i = rec["tile"]
        _ghost_spr_want(pspr, covered_tiles.has(ptile), now, instant)
    # ---- тёмный ореол героя: включается, когда героя перекрывает стена
    _hero_occluded = hero_covered

func _ghost_state_for(store: Dictionary, key) -> Dictionary:
    var st: Dictionary = store.get(key, {})
    if st.is_empty():
        st = {"want": false, "since": 0.0, "rung": 0, "next": 0.0}
        store[key] = st
    return st

## Гистерезис: вход — после GHOST_ENTER_HOLD «хотим»; выход — после
## GHOST_EXIT_HOLD «не хотим». instant — сразу на верхнюю/нижнюю ступень.
func _ghost_apply_want(st: Dictionary, want: bool, now: float,
        instant: bool) -> void:
    var top: int = GHOST_RUNG_ALPHA.size() - 1
    if want != bool(st["want"]):
        st["want"] = want
        st["since"] = now
    if instant:
        st["rung"] = top if want else 0
        st["next"] = now
        return
    if want:
        if now - float(st["since"]) >= GHOST_ENTER_HOLD \
                and int(st["rung"]) < top and now >= float(st["next"]):
            st["rung"] = int(st["rung"]) + 1
            st["next"] = now + GHOST_RUNG_DOWN
    else:
        if now - float(st["since"]) >= GHOST_EXIT_HOLD \
                and int(st["rung"]) > 0 and now >= float(st["next"]):
            st["rung"] = int(st["rung"]) - 1
            st["next"] = now + GHOST_RUNG_UP

## Спрайт (дверь/реквизит): та же логика, применение — модуляцией спрайта.
func _ghost_spr_want(spr: Node2D, want: bool, now: float,
        instant: bool) -> void:
    var st := _ghost_state_for(_ghost_spr, spr)
    _ghost_apply_want(st, want, now, instant)
    _apply_spr_rung(spr, int(st["rung"]))

## Каждый физический кадр: ступени лестницы шагают по времени (клетки/спрайты
## в состоянии анимации), ореол героя плавно нарастает/гаснет.
func _advance_ghost_ladder(_delta: float) -> void:
    var now := Time.get_ticks_msec() / 1000.0
    var keys := _ghost_cells.keys()
    for key in keys:
        var st: Dictionary = _ghost_cells[key]
        _ghost_apply_want(st, bool(st["want"]), now, false)
        if int(st["rung"]) != _wall_rung_shown.get(key, 0):
            _apply_wall_rung(key, int(st["rung"]))
        if not bool(st["want"]) and int(st["rung"]) == 0:
            _ghost_cells.erase(key)   # полностью восстановлено — чистим словарь
    for spr in _ghost_spr.keys():
        if not is_instance_valid(spr):
            _ghost_spr.erase(spr)   # дверь/проп освобождён — убрать состояние
            continue
        var st2: Dictionary = _ghost_spr[spr]
        _ghost_apply_want(st2, bool(st2["want"]), now, false)
        _apply_spr_rung(spr as Node2D, int(st2["rung"]))

## Шаг 44: верхняя ступень — CUTAWAY-координаты атласа (срез стены с
## сохранённой нижней кромкой), промежуточные — альфа-альтернативы.
func _apply_wall_rung(cell: Vector2i, rung: int) -> void:
    var coords: Vector2i = _wall_cells.get(cell, Vector2i(-1, -1))
    if coords.x < 0 or _ground == null:
        return
    var top := GHOST_RUNG_ALPHA.size() - 1
    if rung == top and _wall_cut_off > 0:
        _ground.set_cell(cell, _wall_source_id,
            Vector2i(coords.x, coords.y + _wall_cut_off), 0)
    else:
        _ground.set_cell(cell, _wall_source_id, coords, rung)
    _wall_rung_shown[cell] = rung
    if rung == 0:
        _wall_rung_shown.erase(cell)

func _apply_spr_rung(spr: Node2D, rung: int) -> void:
    spr.modulate.a = GHOST_RUNG_ALPHA[rung]

## Камера «сбоку/сзади» (yaw дальше 60° от вида по умолчанию)?
## cos(yaw) < 0.5: вид 0° закрыт; 60°..300° открыт (90/180/270 и между).
func _cam_side_open() -> bool:
    return cos(_cam_yaw) < GHOST_NEAR_COS

## Немедленное включение/выключение призрака клетки (совместимость с тестами).
func _set_wall_ghost(cell: Vector2i, on: bool) -> void:
    if not _wall_cells.has(cell) or _ground == null:
        return
    var rung := 0
    if on:
        rung = GHOST_RUNG_ALPHA.size() - 1
        var st := _ghost_state_for(_ghost_cells, cell)
        st["want"] = true
        st["rung"] = rung
        st["next"] = Time.get_ticks_msec() / 1000.0
    else:
        _ghost_cells.erase(cell)   # состояние сброшено — стена непрозрачна
    _apply_wall_rung(cell, rung)   # шаг 44: верхняя ступень — cutaway

# ----------------------------------- щупальца из стен (шаг 24, п.7)

## Вылазка щупальца: НЕУЯЗВИМЫЙ и незаблокирующий хазард — не в _foes,
## кликом не выделяется, бьёт с предупреждением и прячется обратно.
func _update_wall_tentacles(delta: float) -> void:
    FoeAi.update_wall_tentacles(self, delta)   # шаг 28

func _spawn_wall_tentacle() -> void:
    FoeAi.spawn_wall_tentacle(self)   # шаг 28

func _wall_tentacle_slam(rec: Dictionary) -> void:
    FoeAi.wall_tentacle_slam(self, rec)   # шаг 28

# ------------------------------------------------ добыча на экране (шаг 19)

## Добыча сундука: иконка + название в центре экрана на пару секунд,
## с цветом качества из Loot.QUALITIES (золото — свой оттенок).
func _show_loot_popup(title: String, icon_path: String, quality: String) -> void:
    if _loot_popup_layer == null:
        _loot_popup_layer = CanvasLayer.new()
        _loot_popup_layer.name = "LootPopup"
        _loot_popup_layer.layer = 24
        add_child(_loot_popup_layer)
        # CenterContainer держит попап ровно в центре экрана ходьбы
        var holder := CenterContainer.new()
        holder.set_anchors_preset(Control.PRESET_FULL_RECT)
        holder.offset_bottom = -UI_BAR_H
        holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _loot_popup_layer.add_child(holder)
        _loot_popup_box = VBoxContainer.new()
        _loot_popup_box.add_theme_constant_override("separation", 6)
        _loot_popup_box.alignment = BoxContainer.ALIGNMENT_CENTER
        _loot_popup_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
        holder.add_child(_loot_popup_box)
        _loot_popup_icon = TextureRect.new()
        _loot_popup_icon.custom_minimum_size = Vector2(48, 48)
        _loot_popup_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        _loot_popup_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        _loot_popup_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        _loot_popup_box.add_child(_loot_popup_icon)
        _loot_popup_label = Label.new()
        _loot_popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _loot_popup_label.add_theme_font_size_override("font_size", 13)
        _loot_popup_label.add_theme_color_override("font_shadow_color",
            Color(0, 0, 0, 0.85))
        _loot_popup_label.add_theme_constant_override("shadow_offset_y", 1)
        _loot_popup_box.add_child(_loot_popup_label)
    var hex := "#9aa0a6"
    for q in Loot.QUALITIES:
        if String((q as Dictionary).get("id", "")) == quality:
            hex = String((q as Dictionary).get("hex", hex))
            break
    if quality == "gold" or title.begins_with("+"):
        hex = "#ffd700"
    var color := Color.from_string(hex, COLOR_GOLD)
    if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
        _loot_popup_icon.texture = load(icon_path)
        _loot_popup_icon.visible = true
    else:
        _loot_popup_icon.texture = null
        _loot_popup_icon.visible = false
    _loot_popup_label.text = title
    _loot_popup_label.add_theme_color_override("font_color", color)
    _loot_popup_box.modulate = Color(1, 1, 1, 1)
    # масштаб-поп вокруг центра: pivot известен только после разметки.
    # Шаг 23: отложенный вызов МЕТОДА узла — Godot сам отменяет
    # call_deferred свободного объекта. Лямбда с захватом пережидала
    # free() сцены в очереди сообщений и сыпала «Lambda capture ...
    # was freed» в консоль.
    call_deferred("_fit_loot_popup_pivot")
    if _loot_popup_tween != null and _loot_popup_tween.is_valid():
        _loot_popup_tween.kill()
    _loot_popup_box.scale = Vector2(0.6, 0.6)
    _loot_popup_tween = create_tween()
    _loot_popup_tween.tween_property(_loot_popup_box, "scale",
        Vector2(1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK) \
        .set_ease(Tween.EASE_OUT)
    _loot_popup_tween.tween_interval(1.9)
    _loot_popup_tween.tween_property(_loot_popup_box, "modulate:a", 0.0, 0.45)

## Pivot поп-апа добычи — после разметки кадра (шаг 23: метод узла,
## а не лямбда с захватом — см. _show_loot_popup).
func _fit_loot_popup_pivot() -> void:
    if is_instance_valid(_loot_popup_box):
        _loot_popup_box.pivot_offset = _loot_popup_box.size / 2.0

## Всплывающий опыт над убитым врагом: золотое «+N опыта».
func _spawn_xp_label(pos: Vector2, amount: int) -> void:
    StrikeFx.xp_label(self, _fx, pos, amount)

# ------------------------------------------------- уровни героя (шаг 19)

## Повышение уровня — красиво: фанфары, золотой взрыв вокруг героя и
## большая надпись «УРОВЕНЬ N!» в центре экрана.
func _on_level_up(new_level: int) -> void:
    Sfx.play("levelup")
    if player != null:
        for i in range(3):
            _spell_poof(player.position + Vector2(0, -8 - i * 9),
                Color(1.0, 0.84, 0.2))
        _spawn_slash_arc(player.position + Vector2(0, -12),
            Color(1.0, 0.84, 0.2))
    if _level_layer == null:
        _level_layer = CanvasLayer.new()
        _level_layer.name = "LevelUp"
        _level_layer.layer = 25
        add_child(_level_layer)
    var center := CenterContainer.new()
    center.set_anchors_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    center.offset_bottom = -UI_BAR_H
    _level_layer.add_child(center)
    var label := Label.new()
    label.text = "УРОВЕНЬ %d!" % new_level
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 30)
    label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.2))
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
    label.add_theme_constant_override("shadow_offset_y", 2)
    label.modulate.a = 0.0
    center.add_child(label)
    var tw := create_tween()
    tw.tween_property(label, "modulate:a", 1.0, 0.2)
    tw.tween_interval(1.4)
    tw.tween_property(label, "modulate:a", 0.0, 0.5)
    tw.tween_callback(func() -> void: center.queue_free())
    _show_hint("Уровень %d: урон и ХП выросли на 35%%!" % new_level, 3.0)

## Полоса опыта в HUD — по сигналу Game.xp_changed.
func _on_xp_changed(xp_value: int, xp_need: int) -> void:
    if _hud_xp != null and is_instance_valid(_hud_xp):
        _hud_xp.max_value = xp_need
        _hud_xp.value = xp_value

# ---------------------------------------------------------------- игрок

func _build_player(spawn_tile: Vector2i) -> void:
    player = CharacterBody2D.new()
    player.name = "Player"
    player.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
    player.collision_layer = 2
    player.collision_mask = 1
    player.position = _feet_pos(Vector2(spawn_tile))   # шаг 36: изометрия
    _entities.add_child(player)
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 5.0
    shape.shape = circle
    # ШАГ 57: круг стоит РОВНО в точке ног (offset 0). Смещение вниз на 3 px
    # сдвигало коллайдер к югу и в дверном проёме цепляло блок-стену
    # «впереди» — герой застревал ровно в двери. Совпадает с HeroNav
    # (HERO_BODY_OFF == 0) и с тестом work4_geometry_test.
    shape.position = Vector2.ZERO
    player.add_child(shape)
    _hero_shadow = _add_shadow(player, 0.9)   # шаг 55: сквош тени на стопе
    # шаг 40: объёмная кукла героя (лист-образ задаёт стиль 3D-модели)
    _player_sprite = CharDoll.make_visual(self, String(Game.HEROES.get(
        Game.hero_id, Game.HEROES[Game.DEFAULT_HERO])["sheet"]),
        CHAR_W, CHAR_H, 1.30)   # шаг 44: герой +10% — силуэт и оружие читаемее
    if _player_sprite == null:
        # мест в диораме нет — прежний плоский спрайт (страховка ёмкости)
        var legacy := AnimatedSprite2D.new()
        legacy.sprite_frames = _make_frames(_hero_sheet_tex)
        legacy.position = Vector2(0, -CHAR_H / 2.0 + 3.0)
        legacy.play("idle_down")
        _player_sprite = legacy
    player.add_child(_player_sprite)
    _hero_visual_base = _player_sprite.position   # шаг 55: якорь для боба
    # ШАГ 42 (возвращено, п.6): взгляд куклы — ВСЕГДА за курсором
    # (aiming=true): движение назад/вбок не вертит спиной; клик ЛКМ бьёт
    # туда, куда смотрит модель.
    if _player_sprite is CharDoll:
        var doll48 := _player_sprite as CharDoll
        doll48.set_aiming(true)
        # ШАГ 48: экип целиком — оружие в руке (класс+цвет+качество)
        # и одеяние на теле (броня/роба) при входе на этаж
        doll48.equip_weapon(Game.strike_weapon_class(),
                Game.strike_weapon_color(), Game.equipped_quality("weapon"))
        doll48.equip_garment(Game.armor_visual_class(),
                Game.armor_visual_main(), Game.armor_visual_trim())
    # мягкий свет вокруг героя (шаг 15): тьма этажа + факелы + герой;
    # шаг 43: свет нейтрально-холодный, без жёлтого налёта (чуть компактнее)
    var light := Sprite2D.new()
    light.texture = _glow_tex
    light.material = _glow_mat
    light.scale = Vector2(4.4, 4.4)
    light.modulate = PLAYER_LIGHT_COLOR
    light.position = Vector2(0, -8)
    player.add_child(light)
    # шаг 40: свет ЛЕЖИТ ЗА куклой героя (как за лестницами шага 39) —
    # аддитивное пятно больше не смывает шейдинг и тень 3D-модели
    if _player_sprite != null:
        var sprite_idx: int = _player_sprite.get_index()
        if light.get_index() > sprite_idx:
            player.move_child(light, sprite_idx)
    # ШАГ 44: тёмный ореол удалён — стены срезаются (cutaway), герой и так
    # виден целиком; подложка давала коричневые пятна вокруг модели.
    _camera = Camera2D.new()
    # шаг 36: лимиты камеры — по ромбу карты (крайние клетки сетки);
    # шаг 38: map_to_local даёт координаты слоя — умножаем на ISO_TEX_SCALE
    var map_tl := _ground.map_to_local(Vector2i(0, 0)) * ISO_TEX_SCALE
    var map_tr := _ground.map_to_local(
        Vector2i(DungeonBestiary.MAP_W - 1, 0)) * ISO_TEX_SCALE
    var map_bl := _ground.map_to_local(
        Vector2i(0, DungeonBestiary.MAP_H - 1)) * ISO_TEX_SCALE
    var map_br := _ground.map_to_local(Vector2i(DungeonBestiary.MAP_W - 1,
        DungeonBestiary.MAP_H - 1)) * ISO_TEX_SCALE
    _camera.limit_left = int(map_bl.x - 8.0)
    _camera.limit_right = int(map_tr.x + 8.0)
    _camera.limit_top = int(map_tl.y - float(ISO_WALL_H) - 14.0)
    _camera.limit_bottom = int(map_br.y + 30.0)
    # ШАГ 41: камера живёт ПОВЕРХ вращаемого мира (_walk_view), а не в нём:
    # Camera2D в 4.x игнорирует rotation, поэтому «поворот камеры» — это
    # поворот КААНВАСА мира вокруг героя (_update_camera_orbit), а камера
    # остаётся некрученой и следует за героем плавно (свой анкер).
    _camera.position_smoothing_enabled = false
    _cam_anchor = player.position
    _camera.position = _cam_anchor
    _walk_view.add_child(_camera)
    _camera.make_current()
    _update_camera_zoom()
    _facing = "down"

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var moving := false
    var dir := Vector2.ZERO
    var blocked := _dialogue.visible or _inventory_ui.visible or _player_dead \
        or not _leap_flight.is_empty()
    if not blocked:
        # РАБОТА НАД ОШИБКАМИ (п.6): ХОДЬБА НА КЛИК УБРАНА — схема
        # движения как в шаге 42: WASД относительно ВЗГЛЯДА (W — за курсор,
        # S — назад, A/D — вбок); мышь — только бой (клик/удержание — удар
        # в сторону курсора; см. _on_lmb_pressed).
        dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
        var joy_vec := _joystick_output()
        if joy_vec.length() > 0.15:
            dir = (dir + joy_vec).limit_length(1.0)
        dir = _look_dir_to_world(dir)
        moving = dir.length() > 0.05
        # удержание ЛКМ — серии ударов в сторону курсора (без движения)
        if _lmb_held and _strike_cd <= 0.0:
            _aim_window = 0.6
            _strike()
        # шаг 18: щит воина замедляет шаг; шаг 20: Shift — бег
        if _dash_time > 0.0:
            moving = true
            dir = _dash_dir
            player.velocity = _dash_dir * Combat.DASH_SPEED
        else:
            var move_speed := SPEED
            # шаг 32: оборотень бегает на четырёх лапах — он быстрее всех
            if Game.werewolf_active:
                move_speed *= WEREWOLF_WALK_MULT
            if Game.guard_active:
                move_speed *= float(Game.ability_info("special").get("speed_mult", 0.5))
            elif Input.is_action_pressed("run"):
                # Shift — бег (WASD-схема шага 42)
                move_speed *= (WEREWOLF_RUN_MULT if Game.werewolf_active
                    else RUN_MULT)
            # ШАГ 55: инерция — скорость НАРАСТАЕТ и ГАСНЕТ (Combat.steer_walk),
            # а не «вкл/выкл»: герой отталкивается от пола, тормозит юзом,
            # после рывка избыток скорости плавно сбрасывается.
            player.velocity = Combat.steer_walk(player.velocity,
                    dir * move_speed, delta)
        # ШАГ 55: скорость ДО скольжения — move_and_slide при упоре
        # обнуляет нормальную составляющую, а для «пыли упора» нужен
        # именно ДО-контактный вектор.
        var pre_move_vel: Vector2 = player.velocity
        player.move_and_slide()
        _wall_bump(delta, pre_move_vel)   # шаг 55: пыль при упоре в стену
    else:
        player.velocity = Vector2.ZERO
        # диалог/сумка/смерть/полёт: мышь не «залипает» серией ударов
        _lmb_held = false
    if _spell_cd > 0.0:
        _spell_cd = maxf(0.0, _spell_cd - delta)
    if Game.is_mage() and Game.mana < Game.max_mana():
        _mana_regen_accum += delta
        if _mana_regen_accum >= 1.0:
            Game.regen_mana(int(Game.SPELL["regen_per_sec"]) * int(_mana_regen_accum))
            _mana_regen_accum = 0.0
    else:
        _mana_regen_accum = 0.0
    if _strike_cd > 0.0:
        _strike_cd = maxf(0.0, _strike_cd - delta)
    if _f_cd > 0.0:
        _f_cd = maxf(0.0, _f_cd - delta)   # шаг 32: кулдаун F-атаки оружия
    if _q_cd > 0.0:
        _q_cd = maxf(0.0, _q_cd - delta)
    if _special_cd > 0.0:
        _special_cd = maxf(0.0, _special_cd - delta)
    if _t_cd > 0.0:
        _t_cd = maxf(0.0, _t_cd - delta)
    # шаг 27: боевая система — окно серии, рывок, мерцание i-frames, слоты HUD
    _combo_left = maxf(0.0, _combo_left - delta)
    if _combo_left <= 0.0:
        _combo_idx = 0
    Combat.tick_dash(self, delta, _fx)
    _update_hero_flicker()
    HudBuilder.update_slots(self)
    _update_special_hold(delta)
    _update_sword_rain(delta)
    _update_sword_orbit(delta)   # шаг 32: мечи вокруг воина
    _update_werewolf_visual()    # шаг 32: спрайт бомжа = оборотень
    _update_leap_flight(delta)
    _update_camera_shake(delta)
    _update_bolts(delta)
    _update_foe_bolts(delta)
    _update_gas(delta)
    _update_titan(delta)
    if _aim_window > 0.0:
        _aim_window = maxf(0.0, _aim_window - delta)   # шаг 45: окно взгляда
    _update_walk_anim(delta, moving, dir)
    _update_camera_orbit(delta)   # шаг 41: орбита камеры зажатым колесиком
    _update_aim()                 # шаг 45: взгляд на прицеле в окне атаки
    _update_pending_strike(delta)  # шаг 41: урон — в активной фазе замаха
    _update_foes(delta)
    _update_wall_tentacles(delta)
    _update_wall_ghosts()   # шаг 43: набор перекрывающих стен — тик ~20 Гц
    _advance_ghost_ladder(delta)   # шаг 43: ступени прозрачности — каждый кадр
    _update_boss_trigger()
    # шаг 31: демоны/армия ходят с героем и дерутся с врагами
    Minions.update_allies(self, delta)

## РАБОТА НАД ОШИБКАМИ (п.6): взгляд куклы — ВСЕГДА за курсором (шаг 42,
## «поворачиваться на клик... остаётся»): герой и на месте, и в движении
## развёрнут за курсором — клик ЛКМ бьёт туда, куда смотрит модель.
func _update_aim() -> void:
    if _player_dead or _player_sprite == null or player == null:
        return
    if not (_player_sprite is CharDoll):
        return
    if _dialogue.visible or _inventory_ui.visible:
        return
    var doll := _player_sprite as CharDoll
    if not doll._aiming:
        doll.set_aiming(true)   # движение не перебивает взгляд (шаг 42)
    var m0 := _aim_point()
    if m0.is_finite():
        doll.face_to(m0)

## Точка прицела: тестовый _aim_override > курсор мыши; в headless-тестах
## без мыши — фасинг (совместимо со старыми тестами).
func _aim_point() -> Vector2:
    if player == null:
        return Vector2.INF
    if _aim_override.is_finite():
        return _aim_override
    if Game.under_test(self):
        return player.position + _facing_vector() * 30.0
    var m := _mouse_world()
    if m.is_finite():
        return m
    return player.position + _facing_vector() * 30.0

## Шаг 41: смена экипировки — оружие в руке куклы обновляется сразу
## (урон/уровень/свойства предмета не меняются — только визуал).
## ШАГ 48: и одеяние на теле (броня/роба) обновляется тем же рефрешем —
## сигнал приходит и от equipped_changed, и от armor_changed.
func _on_equipped_changed(_item_id: String) -> void:
    _refresh_hero_weapon()

func _refresh_hero_weapon() -> void:
    if _player_sprite is CharDoll:
        var doll := _player_sprite as CharDoll
        doll.equip_weapon(Game.strike_weapon_class(),
                Game.strike_weapon_color(), Game.equipped_quality("weapon"))
        doll.equip_garment(Game.armor_visual_class(),
                Game.armor_visual_main(), Game.armor_visual_trim())

func _joystick_output() -> Vector2:
    if _joystick == null or not "output" in _joystick:
        return Vector2.ZERO
    var value: Variant = _joystick.get("output")
    return value if value is Vector2 else Vector2.ZERO

## ШАГ 55: правдоподобный шаг. Выбор анимации — как раньше (по вводу с
## упреждением), но ТЕМП анимации и боб — от ФАКТИЧЕСКОЙ скорости:
## 3D-кукла получает set_speed_hint (частота её цикла) и по постановке
## стопы (take_footstep) даёт пыль из-под ноги + звук;
## легаси-спрайт — свой боб по пройденному пути (52 px = цикл, 2 шага)
## и speed_scale анимации; тень слегка сжимается на контакте.
func _update_walk_anim(delta: float, moving: bool, dir: Vector2 = Vector2.ZERO) -> void:
    var speed := player.velocity.length() if player != null else 0.0
    var anim := "idle_down"
    if moving:
        if absf(dir.x) >= absf(dir.y) and absf(dir.x) > 0.01:
            anim = "walk_side"
            _player_sprite.flip_h = dir.x < 0.0
            _facing = "side"
        elif dir.y < 0.0:
            anim = "walk_up"
            _facing = "up"
        else:
            anim = "walk_down"
            _facing = "down"
    else:
        match _facing:
            "side":
                anim = "idle_side"
            "up":
                anim = "idle_up"
            _:
                anim = "idle_down"
    if _player_sprite.animation != anim:
        _player_sprite.play(anim)
    var bob := 0.0   # 0..1: доля подъёма корпуса на переносе (для тени)
    if _player_sprite is CharDoll:
        var doll := _player_sprite as CharDoll
        # темп цикла куклы = реальный темп шага (бег/ оборотень — быстрее)
        doll.set_speed_hint(clampf(speed / SPEED, 0.55, 2.0)
                if speed > 20.0 else 1.0)
        # постановка стопы (фаза кратна π): пыль + звук, кроме рывка/полёта
        if speed > 45.0 and _dash_time <= 0.0 and doll.take_footstep():
            _hero_footfall(speed)
    elif _player_sprite is AnimatedSprite2D:
        var legacy := _player_sprite as AnimatedSprite2D
        legacy.speed_scale = clampf(speed / SPEED, 0.6, 2.0) \
                if speed > 20.0 else 1.0
        if speed > 5.0:
            _legacy_walk_phase = fmod(_legacy_walk_phase
                    + speed * delta / HERO_STRIDE_CYCLE, 1.0)
            var prev_half := floorf(_prev_legacy_phase * 2.0)
            if floorf(_legacy_walk_phase * 2.0) != prev_half \
                    and _dash_time <= 0.0 and speed > 45.0:
                _hero_footfall(speed)
            _prev_legacy_phase = _legacy_walk_phase
            bob = absf(sin(TAU * _legacy_walk_phase))
        else:
            _legacy_walk_phase = 0.0
            _prev_legacy_phase = 0.0
        # корпус приподнимается на переносе, опускается на постановке
        legacy.position = _hero_visual_base + Vector2(0.0, -1.8 * bob)
    # тень слегка «дышит» в противофазе: корпус выше — пятно меньше
    if _hero_shadow != null:
        var s := 0.9 * (1.0 - 0.12 * bob)
        _hero_shadow.scale = Vector2(maxf(s, 0.75), 1.0)

## px пути на полный цикл ходьбы (2 шага): при 95 px/с цикл ~0.55 с —
## совпадает с темпом legacy-анимации (4 кадра на 7 fps).
const HERO_STRIDE_CYCLE := 52.0

## ШАГ 55: постановка стопы — пыль из-под ноги и тихий «туп» шага.
## Пыль — 2 маленьких пятна (текстура тени, тёмно-пыльный цвет),
## расползаются и гаснут за ~0.35 с; звук — sfx_step с питч-джиттером,
## при беге чуть громче (контакт сильнее).
func _hero_footfall(speed: float) -> void:
    if _player_dead or not _leap_flight.is_empty():
        return
    _foot_puff(player.position + Vector2(0.0, 1.0), 0.30, Color(0.52, 0.48, 0.55))
    _foot_puff(player.position + Vector2(0.0, 1.5), 0.24, Color(0.42, 0.40, 0.47))
    Sfx.play("step", -13.0 if speed > 130.0 else -18.0, 0.10)

## Пыльное пятнышко: маленький спрайт-тень, расползается, бледнеет
## и исчезает (сам удаляется по твину). step 55.
func _foot_puff(pos: Vector2, scale: float, color: Color) -> void:
    if _fx == null:
        return
    var puff := Sprite2D.new()
    puff.texture = _shadow_tex
    puff.position = pos
    puff.scale = Vector2(scale, scale * 0.6)
    puff.modulate = Color(color.r, color.g, color.b, 0.55)
    _fx.add_child(puff)
    var tw := puff.create_tween()
    tw.set_parallel(true)
    tw.tween_property(puff, "scale",
            Vector2(scale * 1.8, scale * 1.1), 0.35)
    tw.tween_property(puff, "modulate:a", 0.0, 0.35)
    tw.chain().tween_callback(puff.queue_free)

## ШАГ 55: упор в стену на скорости — пыльная крошка у точки контакта
## и лёгкий шорох (не чаще раза в 0.45 с). pre_vel — скорость ДО
## move_and_slide (после удара нормальная составляющая уже обнулена).
## Скольжение вдоль фасада сохраняется: гасится только нормаль.
func _wall_bump(delta: float, pre_vel: Vector2) -> void:
    if _wall_bump_gate > 0.0:
        _wall_bump_gate = maxf(0.0, _wall_bump_gate - delta)
        return
    if pre_vel.length() < 60.0:
        return
    for i in player.get_slide_collision_count():
        var col := player.get_slide_collision(i)
        var into := -pre_vel.normalized().dot(col.get_normal())
        # Изометрия: фасады стен ДИАГОНАЛЬНЫ (нормали ±(0.45, 0.89)),
        # «прямой» удар в восточную стену даёт into ≈ 0.45-0.71 — порог
        # 0.42 отсекает только скользящее касание вдоль фасада.
        if into > 0.42:
            var contact: Vector2 = col.get_position()
            _foot_puff(contact, 0.34, Color(0.55, 0.52, 0.58))
            _foot_puff(contact + Vector2(0.0, -2.0), 0.26, Color(0.45, 0.43, 0.50))
            Sfx.play("dust", -24.0, 0.12)
            _wall_bump_gate = 0.45
            break

# ------------------------------------------- мышиная схема (шаг 45, Diablo 2)

var _click_dialog_at := -10000

## РАБОТА НАД ОШИБКАМИ (п.6): ЛКМ удерживается — серии ударов с темпом
## оружия (кулдаун удара) в сторону курсора. Ходьбы на клик больше нет.
var _lmb_held := false

## РАБОТА НАД ОШИБКАМИ (п.6): ХОДЬБА НА КЛИК УБРАНА (шаг 45 откачен).
## ЛКМ осталась БОЕВОЙ: герой ПОВОРАЧИВАЕТСЯ за курсором (взгляд —
## всегда, шаг 42) и УДАРЯЕТ в сторону клика (360°). Клик по интерактиву
## (лестница/сундук/дверь/реквизит) РЯДОМ — использовать; издалека —
## подсказка «подойди». Удержание ЛКМ — СЕРИИ ударов с темпом оружия.
## WASD — как в шаге 42: движение ОТНОСИТЕЛЬНО ВЗГЛЯДА (W — за курсор).
func _on_walk_click(event: InputEvent) -> void:
    if not event is InputEventMouseButton:
        return
    var mb := event as InputEventMouseButton
    if mb.button_index != MOUSE_BUTTON_LEFT:
        return
    if mb.pressed:
        _on_lmb_pressed(mb)
    else:
        _lmb_held = false

func _on_lmb_pressed(mb: InputEventMouseButton) -> void:
    if _dialogue.visible or _inventory_ui.visible or _player_dead:
        return
    if player == null:
        return
    # этот клик уже забрал физпикинг интерактива (Area2D); порядок
    # доставки между Area2D и gui_input не гарантирован — проверяем оба раза
    if Time.get_ticks_msec() - _click_dialog_at <= 100:
        return
    var world_pos := _walk_pos_to_world(mb.position)
    if not world_pos.is_finite():
        return
    var inter := _interactive_click_at(world_pos)
    if not inter.is_empty():
        _click_dialog_at = Time.get_ticks_msec()   # клик забрал интерактив
        _use_near_or_hint(inter["call"], inter["pos"])
        return
    # пол или враг под курсором: УДАР в сторону клика (поворот — за счёт
    # взгляда куклы на курсор; сюда же — удержание — серии ударов)
    _lmb_held = true
    _aim_window = 0.6
    _strike()

## РАБОТА НАД ОШИБКАМИ (п.6): интерактив ВБЛИЗИ (<= USE_R) — использовать
## сразу; издалека — подсказка (без подхода: ходьбы на клик больше нет).
const USE_R := 24.0   # дистанция взаимодействия (как у клавиши E — 26)
const FAR_USE_HINT := "Далеко — подойди ближе (WASD) и нажми E или кликни рядом."

func _use_near_or_hint(use_call: Callable, pos: Vector2) -> void:
    if player != null and not _player_dead \
            and player.position.distance_to(pos) <= USE_R:
        use_call.call()
    else:
        _show_hint(FAR_USE_HINT, 1.8)

## Точка клика в координатах мира (с учётом поворота камеры).
## ШАГ 48: сущности живут в ЛОКАЛЬНЫХ координатах _world, а поворот
## орбиты камеры реализован вращением САМОГО УЗЛА _world вокруг анкера
## (_update_camera_orbit). Поэтому после снятия канвас-трансформации
## камеры нужно ещё снять поворот мира — иначе при повёрнутой камере
## «мировая точка под курсором» уезжает на сотни пикселей (замер зонда:
## при yaw 90° ошибка 235 px), и луч мага/клики мимо курсора.
func _walk_pos_to_world(view_pos: Vector2) -> Vector2:
    if _walk_view == null:
        return Vector2.INF
    var p: Vector2 = _walk_view.get_canvas_transform().affine_inverse() * view_pos
    if _world != null and is_instance_valid(_world):
        p = _world.global_transform.affine_inverse() * p
    return p

## Живой враг под точкой клика (коробка чуть щедрее хитбокса удара —
## палец/мышь попадает в спрайт целиком, CHAR_H с масштабом босса).
func _foe_click_at(world_pos: Vector2) -> Dictionary:
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var node: Node2D = foe["node"]
        if not is_instance_valid(node):
            continue
        var s := maxi(1, int((foe["def"] as Dictionary).get("scale", 1)))
        if absf(world_pos.x - node.position.x) > 12.0 * s:
            continue
        if world_pos.y < node.position.y - float(CHAR_H * s) - 8.0 \
                or world_pos.y > node.position.y + 6.0:
            continue
        return foe
    return {}

## Интерактив под точкой клика: подготовленное действие + позиция.
## Та же геометрия, что у _point_on_interactive (запасной путь, если
## физпикинг Area2D не отработал раньше gui_input).
func _interactive_click_at(world_pos: Vector2) -> Dictionary:
    var best: Dictionary = {}
    var best_d := 1e9
    for pair in [[_stairs_up, "_use_stairs_up"], [_stairs_down,
            "_use_stairs_down"], [_stairs_exit, "_use_stairs_exit"]]:
        var store: Dictionary = pair[0]
        if store.is_empty():
            continue
        var spos: Vector2 = store["pos"]
        if absf(world_pos.x - spos.x) <= 12.0 and absf(world_pos.y - spos.y) <= 12.0:
            var d: float = world_pos.distance_to(spos)
            if d < best_d:
                best_d = d
                best = {"call": Callable(self, "_use_stairs").bind(
                    String(pair[1])), "pos": spos}
    for chest in _chests:
        var cpos: Vector2 = chest["pos"]
        if absf(world_pos.x - cpos.x) <= 10.0 and absf(world_pos.y - cpos.y) <= 10.0:
            var d2: float = world_pos.distance_to(cpos)
            if d2 < best_d:
                best_d = d2
                best = {"call": Callable(self, "_open_chest").bind(chest),
                    "pos": cpos}
    for rec in _interactives:
        if bool(rec.get("used", false)):
            continue
        var rpos: Vector2 = rec["pos"]
        if absf(world_pos.x - rpos.x) <= 10.0 and absf(world_pos.y - rpos.y) <= 10.0:
            var d3: float = world_pos.distance_to(rpos)
            if d3 < best_d:
                best_d = d3
                best = {"call": Callable(self, "_use_interactive").bind(rec),
                    "pos": rpos}
    for door in _doors:
        var dpos: Vector2 = door["pos"]
        if absf(world_pos.x - dpos.x) <= 10.0 and absf(world_pos.y - dpos.y) <= 10.0:
            var d4: float = world_pos.distance_to(dpos)
            if d4 < best_d:
                best_d = d4
                best = {"call": Callable(self, "_try_open_door").bind(door),
                    "pos": dpos}
    return best

## Под точкой клика — лестница, сундук или интерактивный реквизит?
## (враги и щупальца не «интерактивны»: по ним бьют; щупальца не бьются)
func _point_on_interactive(pos: Vector2) -> bool:
    for store in [_stairs_up, _stairs_down, _stairs_exit]:
        if (store as Dictionary).is_empty():
            continue
        var spos: Vector2 = (store as Dictionary)["pos"]
        if absf(pos.x - spos.x) <= 12.0 and absf(pos.y - spos.y) <= 12.0:
            return true
    for chest in _chests:
        var cpos: Vector2 = chest["pos"]
        if absf(pos.x - cpos.x) <= 10.0 and absf(pos.y - cpos.y) <= 10.0:
            return true
    for rec in _interactives:
        if bool(rec.get("used", false)):
            continue
        var rpos: Vector2 = rec["pos"]
        if absf(pos.x - rpos.x) <= 10.0 and absf(pos.y - rpos.y) <= 10.0:
            return true
    for door in _doors:
        var dpos: Vector2 = door["pos"]
        if absf(pos.x - dpos.x) <= 10.0 and absf(pos.y - dpos.y) <= 10.0:
            return true
    return false

## ШАГ 45: короткий отклик в точке клика — тающее кольцо (0.34 с),
## не постоянный маркер; цвет — тёплый, в тон факелам.
func _spawn_click_marker(pos: Vector2) -> void:
    StrikeFx.ring(self, _fx, pos + Vector2(0, -2), Color(1.0, 0.88, 0.5), 0.85)

## Шаг 30: паузу на Escape не открываем поверх сумки/диалога/смерти —
## хост-колбэк для PauseMenu.
func _pause_input_blocked() -> bool:
    return _player_dead or _dialogue.visible or _inventory_ui.visible

func _unhandled_input(event: InputEvent) -> void:
    if _player_dead:
        return
    if event.is_action_pressed("dash") and not event.is_echo() \
            and not _dialogue.visible and not _inventory_ui.visible \
            and _leap_flight.is_empty():
        # шаг 27/30: приём героя (рывок воина) — на пробеле, в сторону
        # взгляда героя (курсор — шаг 41)
        Combat.start_dash(self, _aim_vector())
        return
    if event.is_action_pressed("toggle_inventory"):
        if _inventory_ui.visible:
            _inventory_ui.close()
        elif not _dialogue.visible:
            _inventory_ui.open()
        return
    if event.is_action_pressed("attack") and not _dialogue.visible \
            and not _inventory_ui.visible:
        # РАБОТА НАД ОШИБКАМИ (п.6): удары МЫШЬЮ идут только через
        # _on_walk_click (gui_input экрана ходьбы — с поворотом и
        # интерактивами); клик по HUD/вне экрана ходьбы НЕ бьёт.
        # С клавиатуры удар по-прежнему на F.
        if event is InputEventMouseButton:
            return
        _strike()
        return
    if event.is_action_pressed("cast_spell") and not _dialogue.visible \
            and not _inventory_ui.visible:
        _on_q_pressed()
        return
    if event.is_action_pressed("special") and not event.is_echo() \
            and not _dialogue.visible and not _inventory_ui.visible:
        _on_special_pressed()
        return
    if event.is_action_released("special"):
        _on_special_released()
        return
    if event.is_action_pressed("special2") and not _dialogue.visible \
            and not _inventory_ui.visible:
        _on_t_pressed()
        return
    if event.is_action_pressed("interact") and not _dialogue.visible \
            and not _inventory_ui.visible \
            and player != null \
            and Time.get_ticks_msec() - _dialogue_closed_at > 250:
        _use_nearest_stairs()

## Ближайшая интерактивность в радиусе 26 px (E): лестницы, закрытые
## сундуки и живой интерактивный реквизит (шаг 24, п.6).
func _use_nearest_stairs() -> void:
    if player == null or _player_dead:
        return
    var best := 26.0
    var method := ""
    for pair in [[_stairs_up, "_use_stairs_up"],
            [_stairs_down, "_use_stairs_down"],
            [_stairs_exit, "_use_stairs_exit"]]:
        var store: Dictionary = pair[0]
        if store.is_empty():
            continue
        var d: float = player.position.distance_to(store["pos"])
        if d < best:
            best = d
            method = String(pair[1])
    var chest: Dictionary = {}
    for c in _chests:
        if bool(c.get("opened", false)):
            continue
        var d: float = player.position.distance_to(c["pos"])
        if d < best:
            best = d
            method = "_open_chest"
            chest = c
    var door_rec: Dictionary = {}
    for d_rec in _doors:
        var d2: float = player.position.distance_to(d_rec["pos"])
        if d2 < best:
            best = d2
            method = "_try_open_door"
            door_rec = d_rec
    var prop: Dictionary = {}
    for rec in _interactives:
        if bool(rec.get("used", false)):
            continue
        var d: float = player.position.distance_to(rec["pos"])
        if d < best:
            best = d
            method = "_use_interactive"
            prop = rec
    if method.is_empty():
        return
    if method == "_open_chest":
        _open_chest(chest)
    elif method == "_try_open_door":
        _try_open_door(door_rec)
    elif method == "_use_interactive":
        _use_interactive(prop)
    else:
        _use_stairs(method)

# ------------------------------------------------------- магия (шаги 6/12)

func _cast_spell() -> void:
    if not Game.is_mage():
        _show_hint(Game.non_mage_spell_hint(), 2.0)
        return
    if _spell_cd > 0.0:
        return
    var info := Game.spell_info()
    if not Game.cast_spell():
        _show_hint("Не хватает маны: нужно %d" % int(info["cost"]), 2.0)
        return
    _spell_cd = float(info["cooldown"])
    Sfx.play("bolt")
    # ШАГ 41: магия летит ЗА КУРСОРОМ (360°) из кисти с экипированным
    # оружием; кукла играет собственную анимацию КАСТА (руки вверх) —
    # не обычный удар мечом. ШАГ 45: при касте кукла разворачивается
    # к точке прицела и держит взгляд окно _aim_window.
    var dir := _aim_vector()
    _aim_window = 0.6
    if _player_sprite is CharDoll:
        var aim_pt := _aim_point()
        if aim_pt.is_finite():
            (_player_sprite as CharDoll).face_to(aim_pt)
        (_player_sprite as CharDoll).cast()
    var count := maxi(1, int(info.get("count", 1)))
    var spread := deg_to_rad(float(info.get("spread_deg", 0.0)))
    if count == 1:
        _spawn_bolt(dir, info)
    else:
        for i in range(count):
            var offset := (float(i) - float(count - 1) / 2.0) * spread
            _spawn_bolt(dir.rotated(offset), info)

func _facing_vector() -> Vector2:
    match _facing:
        "up":
            return Vector2(0, -1)
        "side":
            return Vector2(-1, 0) if _player_sprite.flip_h else Vector2(1, 0)
        _:
            return Vector2(0, 1)

func _spawn_bolt(dir: Vector2, info: Dictionary = {}) -> void:
    StrikeFx.spawn_bolt(self, _fx, dir, info, _bolt_tex, _glow_tex, _glow_mat)

func _update_bolts(delta: float) -> void:
    StrikeFx.update_bolts(self, _fx, delta)

## Шаг 28 (мост для StrikeFx.update_bolts): цель снаряда в данже — враг.
func _bolt_target_at(pos: Vector2) -> Dictionary:
    return _foe_at_point(pos)

## Шаг 28 (мост для StrikeFx.update_bolts): урон снаряда по врагу.
## Шаг 42: снаряд несёт СВОЙ импульс (направление — полёт), лёгкий.
func _bolt_hit(target: Dictionary, damage: int,
        bolt_dir: Vector2 = Vector2.INF) -> void:
    _hit_foe(target, damage, true, bolt_dir, KB_BOLT / KB_STRIKE)

## Живой враг в точке (прямоугольник тела с учётом масштаба босса).
func _foe_at_point(pos: Vector2) -> Dictionary:
    return FoeAi.foe_at_point(self, pos)   # шаг 28

func _update_foes(delta: float) -> void:
    FoeAi.update_foes(self, delta)   # шаг 28

func _foe_anim(spr, to: Vector2) -> void:
    FoeAi.foe_anim(spr, to)   # шаг 28

func _move_foe(node: Node2D, dirv: Vector2, speed: float, delta: float) -> void:
    FoeAi.move_foe(self, node, dirv, speed, delta)   # шаг 28

func _foe_attack(foe: Dictionary) -> void:
    FoeAi.foe_attack(self, foe)   # шаг 28

func _spawn_foe_bolt(foe: Dictionary, def: Dictionary,
        spread_deg: float = 0.0, color_override: Color = Color(0, 0, 0, 0)) -> void:
    StrikeFx.spawn_foe_bolt(self, _fx, foe, def, spread_deg, color_override,
        _glow_tex, _glow_mat)   # шаг 28

func _update_foe_bolts(delta: float) -> void:
    StrikeFx.update_foe_bolts(self, _fx, delta)   # шаг 28

# ------------------------------------------ способности героев (шаг 18)

## Нажатие Q (действие cast_spell): у мага — магия (шаги 6/12), у остальных
## героев — свой приём из Game.ABILITIES с кулдауном.
func _on_q_pressed() -> void:
    if player == null or _player_dead:
        return
    if _dialogue.visible or _inventory_ui.visible:
        return
    var info := Game.ability_info("q")
    if info.is_empty():
        return
    match String(info["kind"]):
        "spell":
            if _barrier_blocks_cast():
                return
            _cast_spell()
        # шаг 32: танцующие мечи — крутятся вокруг воина 10 секунд
        "swords_orbit":
            if _barrier_blocks_cast() or _q_cd > 0.0:
                if _q_cd > 0.0:
                    _show_hint("Мечи ещё не готовы (%.0f с)" % _q_cd, 1.2)
                return
            _q_cd = float(info["cd"])
            _do_swords_orbit(info)
        # шаг 32: когти оборотня — серия из 5 ударов вперёд
        "claws":
            if _q_cd > 0.0:
                _show_hint("Когти ещё не готовы (%.1f с)" % _q_cd, 1.2)
                return
            _q_cd = float(info["cd"])
            _do_claws(info)
        "axe":
            if _barrier_blocks_cast() or _q_cd > 0.0:
                if _q_cd > 0.0:
                    _show_hint("Топор ещё не готов (%.0f с)" % _q_cd, 1.2)
                return
            _q_cd = float(info["cd"])
            _throw_axe(info)
        "dust":
            if _barrier_blocks_cast() or _q_cd > 0.0:
                if _q_cd > 0.0:
                    _show_hint("Пыль ещё не готова (%.0f с)" % _q_cd, 1.2)
                return
            _q_cd = float(info["cd"])
            _throw_dust(info)
        # шаг 31: призыв демона — тумблер (вызвал/отпустил)
        "summon":
            Minions.toggle_summon(self, info)
        # шаг 31: подъём мёртвых — армия Некроманта из убитых врагов
        "resurrect":
            _do_resurrect(info)
        _:
            pass

## Пока барьер мага держится, другие приёмы недоступны.
func _barrier_blocks_cast() -> bool:
    if Game.hero_immune and not Game.guard_active:
        _show_hint("Барьер поглощает всё внимание", 1.6)
        return true
    return false

## Вихрь клинка воина: урон оружием всем живым врагам вокруг героя.
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — круговой AoE вокруг героя, стены не
## блокируют (замысел способности: ударная волна вокруг; см. Combat).
func _do_whirl(info: Dictionary) -> void:
    var dmg := Game.strike_damage()
    var radius := float(info["radius"])
    var color := Game.strike_swing_color()
    for i in range(8):
        var ang := TAU * float(i) / 8.0
        _spawn_swing(player.position + Vector2(cos(ang), sin(ang)) * 16.0 + Vector2(0, -10), color)
    _spell_poof(player.position + Vector2(0, -10), color)
    # шаг 19: вихрь — с дугой и звуком; шаг 20: ударное кольцо и тряска
    _spawn_slash_arc(player.position + Vector2(0, -10), color)
    _spawn_ring(player.position + Vector2(0, -10), color, 2.2)
    _shake_camera(2.2, 0.2)
    Sfx.play("swing", 2.0)
    var hits := 0
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var node: Node2D = foe["node"]
        if node.position.distance_to(player.position) > radius:
            continue
        # шаг 42: вихрь расшвыивает врагов от героя (умеренно)
        _hit_foe(foe, dmg, true,
            (node.position - player.position).normalized(),
            KB_WHIRL / KB_STRIKE)
        hits += 1
    if hits == 0:
        _show_hint("Вихрь рассёк воздух", 1.2)

## Метательный топор варвара: летит вперёд, крутится, первый враг на пути
## получает урон из Game.ABILITIES (100 — задано автором шага 18).
## ШАГ 48: топор летит ТОЧНО по курсору (360°) — направление бралось с
## вектора фасинга (4 фиксированных направления!) и могло улетать «за
## спину». Теперь: направление _aim_vector (как удар/луч), снаряд
## рождается из КИСТИ героя (_weapon_muzzle), герой разворачивается
## к точке прицела и играет анимацию броска (shoot).
func _throw_axe(info: Dictionary) -> void:
    if _ability_axe_tex == null:
        _ability_axe_tex = load(AXE_TEX_PATH)
    var dir := _aim_vector()
    var aim_pt := _aim_point()
    _aim_window = 0.6
    if _player_sprite is CharDoll:
        if aim_pt.is_finite():
            (_player_sprite as CharDoll).face_to(aim_pt)
        (_player_sprite as CharDoll).shoot()
    var axe := Sprite2D.new()
    axe.texture = _ability_axe_tex
    # шаг 48: старт снаряда — кисть руки с оружием (не центр тела)
    axe.position = _weapon_muzzle(dir)
    axe.z_index = 10
    # шаг 19: топор несётся со свечением и свистом
    var axe_glow := Sprite2D.new()
    axe_glow.texture = _glow_tex
    axe_glow.material = _glow_mat
    axe_glow.scale = Vector2(1.3, 1.3)   # шаг 20: топор видно и злее
    axe_glow.modulate = Color(0.85, 0.9, 1.0, 0.75)
    axe.add_child(axe_glow)
    _fx.add_child(axe)
    Sfx.play("throw")
    _bolts.append({"node": axe, "dir": dir,
        "left": float(info["range_px"]), "speed": float(info["speed"]),
        "damage": maxi(1, int(round(float(info["damage"])
            * Game.titan_damage_mult()))),
        "color": Color(0.85, 0.9, 1.0), "spin": true})

## Горсть пыли бомжа: все враги вокруг (radius) слепнут на blind_sec —
## не видят и не атакуют героя, агрессия сбрасывается. Босс тоже слепнет.
func _throw_dust(info: Dictionary) -> void:
    var radius := float(info["radius"])
    var blind_ms := int(round(float(info["blind_sec"]) * 1000.0))
    var now_ms := Time.get_ticks_msec()
    _spell_poof(player.position + Vector2(0, -12), Color(0.76, 0.62, 0.42))
    _spell_poof(player.position + Vector2(0, -24), Color(0.62, 0.5, 0.34))
    _spawn_ring(player.position + Vector2(0, -12), Color(0.78, 0.64, 0.44), 3.4)
    Sfx.play("dust")
    var hits := 0
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var node: Node2D = foe["node"]
        if node.position.distance_to(player.position) > radius:
            continue
        foe["blind_until"] = now_ms + blind_ms
        foe["aggro"] = false
        _spell_poof(node.position + Vector2(0, -18), Color(0.7, 0.58, 0.4))
        hits += 1
    _show_hint(DUST_HINT if hits > 0 else "Пыль осела — рядом никого", 1.6)

## Гнилой газ бомжа: облако там, где герой его выпустил. Все враги в
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — AoE-облако, стены не блокируют.
## радиусе (48 px = 3 клетки) получают tick_damage: первый тик сразу,
## всего ticks тиков раз в tick_interval секунд. Задано автором шага 18.
func _cast_gas(info: Dictionary) -> void:
    var cloud := CPUParticles2D.new()
    cloud.amount = 26
    cloud.lifetime = 1.1
    cloud.position = player.position + Vector2(0, -10)
    cloud.direction = Vector2(0, -1)
    cloud.spread = 180.0
    cloud.initial_velocity_min = 8.0
    cloud.initial_velocity_max = 22.0
    cloud.scale_amount_min = 2.0
    cloud.scale_amount_max = 4.5
    cloud.color = Color(0.45, 0.72, 0.35, 0.55)
    cloud.emitting = true
    _fx.add_child(cloud)
    # шаг 20: тающее зелёное свечение — газ видно, пока он жив
    var haze := Sprite2D.new()
    haze.texture = _glow_tex
    haze.material = _glow_mat
    haze.scale = Vector2(2.4, 2.4)
    haze.modulate = Color(0.45, 0.72, 0.35, 0.4)
    haze.position = cloud.position
    _fx.add_child(haze)
    var haze_tw := create_tween()
    haze_tw.tween_property(haze, "modulate:a", 0.0, 3.4)
    haze_tw.tween_callback(haze.queue_free)
    Sfx.play("gas")
    _gas_clouds.append({"pos": cloud.position, "ticks_left": int(info["ticks"]),
        "tick_accum": 0.0, "interval": float(info["tick_interval"]),
        "radius": float(info["radius"]), "damage": int(info["tick_damage"]),
        "node": cloud})
    _tick_gas_clouds()
    _show_hint(GAS_HINT, 1.6)

## Один тик всех живых облаков газа.
func _tick_gas_clouds() -> void:
    for cloud in _gas_clouds:
        if int(cloud["ticks_left"]) <= 0:
            continue
        cloud["ticks_left"] = int(cloud["ticks_left"]) - 1
        for foe in _foes:
            if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
                continue
            var node: Node2D = foe["node"]
            if node.position.distance_to(cloud["pos"]) > float(cloud["radius"]):
                continue
            # газ не отбрасывает: иначе облако выталкивало бы врагов
            # из своего же радиуса между тиками
            _hit_foe(foe, int(cloud["damage"]), false)

## Жизнь облаков: тики по интервалу, гашение после последнего тика.
func _update_gas(delta: float) -> void:
    if _gas_clouds.is_empty():
        return
    for i in range(_gas_clouds.size() - 1, -1, -1):
        var cloud: Dictionary = _gas_clouds[i]
        if int(cloud["ticks_left"]) > 0:
            cloud["tick_accum"] = float(cloud["tick_accum"]) + delta
            if float(cloud["tick_accum"]) >= float(cloud["interval"]):
                cloud["tick_accum"] = 0.0
                _tick_gas_clouds()
        if int(cloud["ticks_left"]) <= 0:
            var node: CPUParticles2D = cloud["node"]
            node.emitting = false
            var tw := create_tween()   # шаг 23: твин умирает вместе со сценой
            tw.tween_interval(1.2)
            tw.tween_callback(func() -> void:
                if is_instance_valid(node):
                    node.queue_free())
            _gas_clouds.remove_at(i)

## Пробел (действие special): у мага барьер, у воина щит, у бомжа газ,
## у варвара бросок. Удержания живут, пока клавиша зажата (или пока не
## кончатся max_hold/мана); кнопка HUD держит приём до max_hold сама.
func _on_special_pressed() -> void:
    if player == null or _player_dead:
        return
    if _dialogue.visible or _inventory_ui.visible:
        return
    var info := Game.ability_info("special")
    if info.is_empty():
        return
    match String(info["kind"]):
        "hold_barrier":
            if _special_held:
                return
            if Game.mana <= 0:
                _show_hint("Мана на барьер уже иссякла", 1.6)
                return
            _start_hold(info)
            Game.hero_immune = true
            _spawn_hold_visual(Color(0.58, 0.42, 0.95, 0.55), 4.6)
            Sfx.play("barrier")
            _show_hint("Барьер: неуязвим, но бить нельзя", 1.8)
        "hold_shield":
            if _special_held:
                return
            if _special_cd > 0.0:
                _show_hint("Щит ещё не готов (%.0f с)" % _special_cd, 1.5)
                return
            _start_hold(info)
            Game.hero_immune = true
            Game.guard_active = true
            _spawn_hold_visual(Color(0.62, 0.74, 0.95, 0.5), 3.4)
            Sfx.play("shield")
            _show_hint("Щит поднят: урон не проходит, но ты медленнее и слабее", 2.0)
        "gas":
            if _special_cd > 0.0:
                _show_hint("Газ ещё не готов (%.0f с)" % _special_cd, 1.5)
                return
            _special_cd = float(info["cd"])
            _cast_gas(info)
        "death_leap":
            # шаг 22: прыжок переехал с T на пробел (у варвара)
            if _special_cd > 0.0:
                _show_hint("Прыжок ещё не готов (%.0f с)" % _special_cd, 1.5)
                return
            if not _try_death_leap(info):
                return   # фальстарт: кулдаун не тратится
            _special_cd = float(info["cd"])
        # шаг 31: суккуб — тумблер призыва за ману
        "summon":
            Minions.toggle_summon(self, info)
        # шаг 31: зов поверженного босса — заперт до первой победы над боссом
        "summon_boss":
            _summon_boss(info)
        # шаг 32: вой оборотня — все враги этажа оглушены (босс — короче)
        "howl":
            _do_howl(info)
        _:
            pass

func _on_special_released() -> void:
    if _special_held:
        _end_hold("")

func _start_hold(info: Dictionary) -> void:
    _special_held = true
    _special_hold_left = float(info["max_hold"])
    _special_drain_accum = 0.0

## Завершить удержание: снять неуязвимость, потушить визуал, у щита —
## запустить кулдаун.
func _end_hold(end_hint: String) -> void:
    var was_shield := Game.guard_active
    _special_held = false
    _special_hold_left = 0.0
    _special_drain_accum = 0.0
    Game.hero_immune = false
    Game.guard_active = false
    _clear_hold_visual()
    if was_shield:
        _special_cd = float(Game.ability_info("special").get("cd", 10.0))
        _show_hint("Щит опущен", 1.4)
    elif not end_hint.is_empty():
        _show_hint(end_hint, 1.6)

## Тик удержания: время, расход маны барьера, смерть героя.
func _update_special_hold(delta: float) -> void:
    if not _special_held:
        return
    if player == null or Game.hp <= 0 or _player_dead:
        _end_hold("")
        return
    var info := Game.ability_info("special")
    _special_hold_left -= delta
    if String(info["kind"]) == "hold_barrier":
        _special_drain_accum += delta * float(info["mana_per_sec"])
        var whole := int(_special_drain_accum)
        if whole > 0:
            _special_drain_accum -= float(whole)
            if Game.mana >= whole:
                Game.spend_mana(whole)
            else:
                if Game.mana > 0:
                    Game.spend_mana(Game.mana)
                _end_hold("Мана иссякла — барьер угас")
                return
    if _special_hold_left <= 0.0:
        _end_hold("")

## Круг барьера/щита: мягкое свечение glow.png вокруг героя.
func _spawn_hold_visual(color: Color, scale_f: float) -> void:
    _clear_hold_visual()
    var glow := Sprite2D.new()
    glow.texture = load("res://assets/sprites/props/glow.png")
    var mat := CanvasItemMaterial.new()
    mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
    glow.material = mat
    glow.scale = Vector2(scale_f, scale_f)
    glow.modulate = color
    glow.position = Vector2(0, -10)
    glow.z_index = 6
    player.add_child(glow)
    # шаг 20: барьер/щит пульсируют, пока держатся
    var pulse := glow.create_tween().set_loops()
    pulse.tween_property(glow, "scale",
        Vector2(scale_f * 1.12, scale_f * 1.12), 0.5) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    pulse.tween_property(glow, "scale", Vector2(scale_f, scale_f), 0.5) \
        .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    _hold_visual = glow

func _clear_hold_visual() -> void:
    if _hold_visual != null and is_instance_valid(_hold_visual):
        _hold_visual.queue_free()
    _hold_visual = null

## Гнев титана варвара (шаг 22): форма на 4 секунды — герой вырастает,
## урон по нему не проходит (Game.damage_hp), а удары и приёмы бьют
## в 4 раза сильнее (Game.strike_damage и множитель в топоре). Рёв,
## тряска камеры и красное кольцо по активации; гаснет само по таймеру.
func _do_titan_rage(info: Dictionary) -> void:
    Game.start_titan_rage(float(info["duration"]), float(info["damage_mult"]))
    var scale_to := float(info.get("scale", 1.55))
    Sfx.play("roar")
    _shake_camera(3.0, 0.3)
    _spawn_ring(player.position + Vector2(0, -8), Color(0.85, 0.25, 0.2), 2.8)
    _spawn_hit_impact(player.position + Vector2(0, -12),
        Color(1.0, 0.45, 0.3))
    _show_hint(TITAN_HINT, float(info["duration"]) * 0.6)
    if not _titan_big:
        _titan_big = true
        _titan_base_scale = _player_sprite.scale
        var tw := create_tween()
        tw.tween_property(_player_sprite, "scale",
            _titan_base_scale * scale_to, 0.25) \
            .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Синхронизация формы титана со состоянием Game: растёт по активации
## (в том числе если сцена сменилась в середине формы), гаснет по таймеру.
func _update_titan(delta: float) -> void:
    if Game.titan_active() and not _titan_big:
        _titan_big = true
        _titan_base_scale = _player_sprite.scale
        var tw := create_tween()
        tw.tween_property(_player_sprite, "scale",
            _titan_base_scale * float(Game.ability_info("t").get("scale", 1.55)),
            0.25)
        return
    if not Game.titan_active() and _titan_big:
        _titan_big = false
        var tw := create_tween()
        tw.tween_property(_player_sprite, "scale", _titan_base_scale, 0.25)
        _show_hint(TITAN_FADED_HINT, 1.4)

# --------------------------------------------- третий приём T (шаг 20)

## T (действие "special2"): третий приём каждого класса.
## Маг — «Выплеск магии»: тратит ВСЮ ману, наносит 20 × уровень ВСЕМ
## противникам на карте (боссам тоже, так задано автором). Бомж —
## «Передышка»: полностью восстанавливает ХП. Рыцарь — «Град
## мечей»: мечи падают вокруг героя, каждое попадание наносит урон
## актуального удара. Шаг 22: у варвара на T — «Гнев титана» (прыжок
## переехал на пробел): 4 секунды герой огромен, урон не проходит,
## бьёт в 4 раза сильнее. Кулдауны — в Game.ABILITIES, слот "t".
func _on_t_pressed() -> void:
    if player == null or _player_dead:
        return
    if _dialogue.visible or _inventory_ui.visible:
        return
    var info := Game.ability_info("t")
    if info.is_empty():
        return
    if _t_cd > 0.0:
        _show_hint("%s ещё не готов (%.0f с)" % [String(info["title"]), _t_cd], 1.5)
        return
    match String(info["kind"]):
        "mana_burst":
            if _barrier_blocks_cast():
                return
            if Game.mana <= 0:
                _show_hint("Мана иссякла — выплеску нечем разгореться", 1.8)
                return
            _t_cd = float(info["cd"])
            _do_mana_burst(info)
        "second_wind":
            _t_cd = float(info["cd"])
            _do_second_wind()
        "titan_rage":
            if _barrier_blocks_cast():
                return
            _t_cd = float(info["cd"])
            _do_titan_rage(info)
        "sword_rain":
            if _barrier_blocks_cast():
                return
            _t_cd = float(info["cd"])
            _do_sword_rain(info)
        # шаг 31: огромный демон — тумблер призыва за ману
        "summon":
            Minions.toggle_summon(self, info)
        # шаг 31: безумие — все мобы этажа 10 секунд бьют друг друга
        "madness":
            _do_madness(info)
        # шаг 32: превращение бомжа в оборотня (и обратно — тоже T)
        "werewolf_form":
            _try_werewolf_form()
        _:
            pass

## Безумие Некроманта (T, шаг 31): все живые мобы этажа (кроме босса)
## на 10 секунд краснеют и бьют ближайших собратьев. Мана и кулдаун
## списываются только если было кого бесить.
func _do_madness(info: Dictionary) -> void:
    var cost := int(info.get("mana_cost", 40))
    var duration := float(info.get("duration", 10.0))
    var now := Time.get_ticks_msec()
    var targets := 0
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("boss", false)) \
                or bool(foe.get("thrown", false)):
            continue
        foe["mad_until"] = now + int(round(duration * 1000.0))
        foe["aggro"] = false
        foe["sprite"].modulate = FoeAi.MAD_TINT
        targets += 1
    if targets == 0:
        _show_hint("На этаже некому безуметь", 1.8)
        return
    if Game.mana < cost:
        _show_hint("Не хватает маны: нужно %d, у тебя %d" % [cost, Game.mana], 2.2)
        return
    Game.spend_mana(cost)
    _t_cd = maxf(0.1, float(info.get("cd", 25.0)))
    _shake_camera(2.4, 0.25)
    Sfx.play("roar", -6.0)
    _show_hint("БЕЗУМИЕ: %d врагов бьют друг друга %d секунд!"
        % [targets, int(duration)], 3.0)

## Выплеск магии: вся мана — в волну, бьющую всех врагов этажа
## (20 урона × уровень героя; урон линейный — не растёт с hero_level_mult).
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — волна прокатывается по всему этажу,
## стены не блокируют (замысел способности; см. Combat).
func _do_mana_burst(info: Dictionary) -> void:
    var spent := Game.mana
    Game.spend_mana(Game.mana)
    var damage := int(info["damage_per_level"]) * Game.level
    var color := Color(0.62, 0.42, 0.95)
    _spawn_ring(player.position + Vector2(0, -10), color, 2.0)
    _spawn_ring(player.position + Vector2(0, -10), Color(0.8, 0.65, 1.0), 3.6)
    _shake_camera(3.0, 0.3)
    Sfx.play("surge")
    var hits := 0
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var node: Node2D = foe["node"]
        _spell_poof(node.position + Vector2(0, -14), color)
        _spawn_hit_impact(node.position + Vector2(0, -14), color)
        # шаг 42: взрыв маны расшвыивает от эпицентра (героя)
        _hit_foe(foe, damage, true,
            (node.position - player.position).normalized(),
            KB_BURST / KB_STRIKE)
        hits += 1
    _show_hint("Выплеск магии: -%d маны, волна на %d урона (%d цели)"
        % [spent, damage, hits], 2.4)

## Передышка бомжа: полное лечение (кулдаун минута — задал автор).
func _do_second_wind() -> void:
    var healed := Game.heal_hp(Game.max_hp())
    _spawn_ring(player.position + Vector2(0, -10), Color(0.45, 0.85, 0.45), 2.6)
    for i in range(3):
        _spell_poof(player.position + Vector2(-10 + i * 10, -14 - i * 8),
            Color(0.55, 0.9, 0.5))
    Sfx.play("heal")
    _show_hint("Передышка: восстановлено %d хп" % healed, 2.2)

## Смертельный прыжок варвара: цель — ближайший живой враг в leap_range.
## Не-босс умирает с одного удара; боссу (и в мире — демону) 200 урона
## плюс урон актуального удара. Полёт — дугой, приземление — с тряской.
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — наскок-прыжок перелетает препятствия
## (рывок-класс способностей; стены не блокируют, см. Combat).
func _try_death_leap(info: Dictionary) -> bool:
    var target: Dictionary = {}
    var best := float(info["leap_range"])
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var d: float = (foe["node"] as Node2D).position.distance_to(player.position)
        if d < best:
            best = d
            target = foe
    if target.is_empty():
        _show_hint("Рядом некого топтать: прыжок не сработал", 1.8)
        return false
    var boss := bool(target.get("boss", false))
    target["thrown"] = true   # цель не двигается под прыжком
    # шаг 42: точка приземления — рядом с врагом, но ВАЛИДНАЯ (тело целиком
    # на полу): раньше герой мог сесть в стену, если враг стоял у кромки
    var land := FoeNav.free_spot_near(self,
        (target["node"] as Node2D).position + Vector2(0, 6))
    if not land.is_finite():
        land = (target["node"] as Node2D).position
    _leap_flight = {"foe": target, "t": 0.0, "from": player.position,
        "to": land,
        "boss": boss, "boss_damage": int(info["boss_damage"])}
    Sfx.play("leap")
    return true

## Полёт прыжка: дуга над землёй; приземление — удар и тряска.
## Шаг 32: режим "eat" (наброситься оборотня) — не-босс СЪЕДАН: от него
## остаётся только мясо (в сумку), боссу — урон х1.5 от актуального удара.
func _update_leap_flight(delta: float) -> void:
    if _leap_flight.is_empty() or player == null:
        return
    var rec: Dictionary = _leap_flight
    rec["t"] = minf(1.0, float(rec["t"]) + delta / 0.38)
    var t := float(rec["t"])
    var to: Vector2 = rec["to"]
    player.position = (rec["from"] as Vector2).lerp(to, t) \
        + Vector2(0, -sin(t * PI) * 26.0)
    if t >= 1.0:
        var foe: Dictionary = rec["foe"]
        var boss := bool(rec["boss"])
        var eat := bool(rec.get("eat", false))
        var damage := 0
        if eat and not boss:
            damage = maxi(1, int(foe["hp"]))   # съеден целиком
        elif boss and eat:
            # набросился на босса: урон (база + удар) × множитель приёма
            damage = maxi(1, int(round((int(rec["boss_damage"])
                + Game.strike_damage()) * float(rec.get("boss_damage_mult", 1.5)))))
        elif boss:
            damage = int(rec["boss_damage"]) + Game.strike_damage()
        else:
            damage = maxi(1, int(foe["hp"]))   # убийство с одного прыжка
        _shake_camera(3.2, 0.3)
        _spell_poof(player.position + Vector2(0, -8), Color(0.85, 0.75, 0.5))
        _spawn_hit_impact(player.position + Vector2(0, -12),
            Color(1.0, 0.9, 0.6))
        foe["thrown"] = false
        _leap_flight = {}
        if not bool(foe.get("dead", false)):
            _hit_foe(foe, damage)
        if eat:
            # шаг 32: от съеденного врага остаётся только мясо (в сумку)
            if not boss:
                Game.add_item({"item_id": "meat", "title": "Мясо",
                    "quality": "green"})
                _show_hint("Оборотень СЪЕЛ противника — осталось мясо (+1)", 2.6)
                Sfx.play("heal", -2.0, 0.1, 0.7)
            else:
                _show_hint("Босс слишком велик, чтобы съесть: %d урона"
                    % damage, 2.0)
        elif boss:
            _show_hint("Прыжок тряхнул босса: %d урона" % damage, 1.8)
        else:
            _show_hint("Смертельный прыжок: противник раздавлен", 1.8)

# ----------------------------------------- оборотень бомжа (шаг 32)

## T бомжа: превращение в оборотня и обратно. Кулдаун 30 с в обе стороны
## (задал автор). В форме ВСЕ приёмы другие (Game.WEREWOLF_ABILITIES),
## герой крупнее и быстрее (визуал — _update_werewolf_visual).
func _try_werewolf_form() -> void:
    var info := Game.ability_info("t")
    if not Game.toggle_werewolf():
        _show_hint("Смена формы ещё не готова (%.0f с)"
            % Game.werewolf_cd_left(), 1.6)
        return
    _t_cd = maxf(0.1, float(info.get("cd", Game.WEREWOLF_TRANSFORM_CD)))
    Sfx.play("roar", -2.0)
    _shake_camera(2.6, 0.3)
    _spell_poof(player.position + Vector2(0, -12), Color(0.6, 0.5, 0.45))
    _spawn_ring(player.position + Vector2(0, -10), Color(0.75, 0.55, 0.4), 2.8)
    if Game.werewolf_active:
        _show_hint("ОБОРОТЕНЬ! Ты стал огромным и быстрым волком — приёмы сменились", 3.2)
    else:
        _show_hint("Бомж снова человек. Через %.0f с сможет обернуться волком"
            % Game.WEREWOLF_TRANSFORM_CD, 2.6)
    _update_werewolf_visual()
    HudBuilder.refresh_slot_icons(self)   # подписи и иконки приёмов сменились

## Синхронизация спрайта героя с формой (зовётся каждый физ-кадр):
## оборотень — свой лист и масштаб х1.5 (самый большой играбельный герой).
func _update_werewolf_visual() -> void:
    if Game.hero_id != "bum" or player == null or _werewolf_visual == Game.werewolf_active:
        return
    _werewolf_visual = Game.werewolf_active
    if Game.werewolf_active:
        _hero_sheet_tex = load("res://assets/sprites/chars/werewolf.png")
        if _player_sprite is CharDoll:
            (_player_sprite as CharDoll).restyle(
                "res://assets/sprites/chars/werewolf.png")
        _player_sprite.scale = Vector2(WEREWOLF_SCALE, WEREWOLF_SCALE)
    else:
        _hero_sheet_tex = load(String(Game.HEROES.get(Game.hero_id,
            Game.HEROES[Game.DEFAULT_HERO])["sheet"]))
        if _player_sprite is CharDoll:
            (_player_sprite as CharDoll).restyle(String(_hero_sheet_tex
                .resource_path))
        _player_sprite.scale = Vector2.ONE

## Когти оборотня (Q в форме): серия из 5 ударов вперёд — все враги
## в конусе перед мордой получают урон когтей за каждый удар серии.
## Шаг 39: когти не проходят сквозь стены (обычная ближняя атака).
func _do_claws(info: Dictionary) -> void:
    var hits := maxi(1, int(info.get("hits", 5)))
    var per_hit := Game.werewolf_claw_damage()
    var dir := _facing_vector()
    var reach := 40.0
    var targets: Array = []
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var node: Node2D = foe["node"]
        var to := node.position - player.position
        var dist := to.length()
        if dist > reach:
            continue
        if dist > 1.0 and dir.dot(to.normalized()) < 0.1:
            continue
        if not Combat.line_clear(self, player.position, node.position):
            continue   # стена — когти её не пробивают
        targets.append(foe)
    for i in range(hits):
        var tw := create_tween()
        tw.tween_interval(0.09 * i)
        tw.tween_callback(func() -> void:
            StrikeFx.swing(self, _fx,
                player.position + dir * 22.0 + Vector2(0, -12),
                Color(0.85, 0.45, 0.3), 9))
    Sfx.play("swing", 2.0)
    if targets.is_empty():
        _show_hint("Когти рассекли воздух", 1.2)
        return
    for foe in targets:
        # шаг 42: когти отбрасывают в направлении рывка оборотня
        _hit_foe(foe, per_hit * hits, true, dir, KB_CLAW / KB_STRIKE)
    _show_hint("Когти оборотня: %d ударов по %d %s" % [hits, targets.size(),
        "врагу" if targets.size() == 1 else "врагам"], 1.8)

## Вой оборотня (Ctrl в форме): все враги этажа оглушены на stun_sec,
## босс — на boss_stun_sec (задал автор: 5 с / 3 с).
func _do_howl(info: Dictionary) -> void:
    if _special_cd > 0.0:
        _show_hint("Вой ещё не готов (%.0f с)" % _special_cd, 1.5)
        return
    var stun_ms := int(round(float(info.get("stun_sec", 5.0)) * 1000.0))
    var boss_ms := int(round(float(info.get("boss_stun_sec", 3.0)) * 1000.0))
    var now := Time.get_ticks_msec()
    var targets := 0
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        foe["stun_until"] = now + (boss_ms if bool(foe.get("boss", false))
            else stun_ms)
        foe["aggro"] = false
        _spell_poof((foe["node"] as Node2D).position + Vector2(0, -18),
            Color(0.72, 0.62, 0.9))
        targets += 1
    _spawn_ring(player.position + Vector2(0, -10), Color(0.72, 0.62, 0.9), 3.4)
    Sfx.play("roar", 0.0)
    _shake_camera(2.4, 0.3)
    if targets == 0:
        _show_hint("Вой унёлся в пустоту — на этаже никого", 1.8)
        return
    _special_cd = maxf(0.1, float(info.get("cd", 12.0)))
    _show_hint("ВОЙ: %d врагов оглушены!" % targets, 2.4)

## Наброситься оборотня (пробел в форме): прыжок на ближайшего врага,
## не-босс СЪЕДАН (остаётся мясо), боссу — урон х1.5 (boss_damage_mult).
func _werewolf_pounce(_move_dir: Vector2, info: Dictionary) -> bool:
    var target: Dictionary = {}
    var best := float(info.get("range", 110.0))
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var d: float = (foe["node"] as Node2D).position.distance_to(player.position)
        if d < best:
            best = d
            target = foe
    if target.is_empty():
        _show_hint("Оборотню некого наброситься — вокруг пусто", 1.8)
        return false
    var boss := bool(target.get("boss", false))
    target["thrown"] = true
    # шаг 42: приземление набросившегося — тоже на валидную точку пола
    var land := FoeNav.free_spot_near(self,
        (target["node"] as Node2D).position + Vector2(0, 6))
    if not land.is_finite():
        land = (target["node"] as Node2D).position
    _leap_flight = {"foe": target, "t": 0.0, "from": player.position,
        "to": land,
        "boss": boss, "boss_damage": Game.strike_damage(),
        "boss_damage_mult": float(info.get("boss_damage_mult", 1.5)),
        "eat": true}
    Sfx.play("leap")
    return true

## Град мечей рыцаря: swords клинков падают в радиусе вокруг героя,
## Шаг 39: ИСКЛЮЧЕНИЕ ПО ЗАМЫСЛУ — клинки падают СВЕРХУ в круг вокруг
## героя, стены не блокируют падение (бомбардировка по площади).
## каждое попадание наносит урон актуального удара (Game.strike_damage).
## Шаг 32: клинков больше с уровнем героя (swords_per_level × (ур.-1)).
func _do_sword_rain(info: Dictionary) -> void:
    var radius := float(info["radius"])
    var count := maxi(1, int(info["swords"])
        + int(info.get("swords_per_level", 0)) * (Game.level - 1))
    var damage := Game.strike_damage()
    var color := Game.strike_swing_color()
    Sfx.play("rain")
    _show_hint("Град мечей: %d клинков на %d урона" % [count, damage], 2.2)
    var tex: Texture2D = load("res://assets/sprites/icons/sword.png")
    for i in range(count):
        var ang := TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
        var r := radius * sqrt(randf_range(0.35, 1.0))
        var target := player.position + Vector2(cos(ang) * r, sin(ang) * r * 0.7)
        if _tile_is_solid(target):
            target = player.position
        var sword := Sprite2D.new()
        sword.texture = tex
        sword.position = target + Vector2(0, -46)
        sword.rotation = PI * 0.75
        sword.scale = Vector2(1.5, 1.5)
        sword.z_index = 11
        sword.modulate = Color(color.r, color.g, color.b, 0.0)
        _fx.add_child(sword)
        _sword_rain.append({"node": sword, "target": target,
            "delay": 0.06 * i, "fall": 0.0, "damage": damage,
            "hit_radius": float(info["hit_radius"])})

## Падение мечей: задержка, полёт, удар по врагам в точке падения.
func _update_sword_rain(delta: float) -> void:
    if _sword_rain.is_empty():
        return
    for i in range(_sword_rain.size() - 1, -1, -1):
        var rec: Dictionary = _sword_rain[i]
        var node: Sprite2D = rec["node"]
        if float(rec["delay"]) > 0.0:
            rec["delay"] = float(rec["delay"]) - delta
            continue
        node.modulate.a = minf(1.0, node.modulate.a + delta * 8.0)
        rec["fall"] = minf(1.0, float(rec["fall"]) + delta / 0.22)
        var target: Vector2 = rec["target"]
        node.position = target + Vector2(0, -46.0 * (1.0 - float(rec["fall"])))
        if float(rec["fall"]) >= 1.0:
            _spawn_hit_impact(target + Vector2(0, -10), Color(0.9, 0.92, 1.0))
            _spawn_swing(target + Vector2(0, -10), Color(0.85, 0.9, 1.0))
            for foe in _foes:
                if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
                    continue
                var fnode: Node2D = foe["node"]
                if fnode.position.distance_to(target) <= float(rec["hit_radius"]):
                    # шаг 42: клинок падает сверху — расшвыивает от героя
                    _hit_foe(foe, int(rec["damage"]), true,
                        (fnode.position - player.position).normalized(),
                        KB_RAIN / KB_STRIKE)
            node.queue_free()
            _sword_rain.remove_at(i)

# --------------------------------------------------------------- босс (шаг 13)

## Обязательная встреча: герой подошёл близко — демон говорит. Если мы
## видели его у края мира, он узнаёт героя; после диалога начинается бой.
func _update_boss_trigger() -> void:
    if player == null or _player_dead:
        return
    var boss := _boss_record()
    if boss.is_empty() or _boss_hostile or _boss_dialog_done:
        return
    var dist: float = player.position.distance_to((boss["node"] as Node2D).position)
    if dist < 90.0 and not _dialogue.visible:
        _open_boss_dialog()

func _boss_record() -> Dictionary:
    for foe in _foes:
        if bool(foe.get("boss", false)) and not bool(foe.get("dead", false)):
            return foe
    return {}

func _open_boss_dialog() -> void:
    DialogueLink.open_boss_dialog(self)   # шаг 28: логика — в компоненте

func _on_dialogue_closed() -> void:
    _dialogue_closed_at = Time.get_ticks_msec()
    # босс закончил говорить — начинается битва
    var boss := _boss_record()
    if not boss.is_empty() and _boss_dialog_done and not _boss_hostile:
        _boss_hostile = true
        _show_hint(String(DungeonBestiary.dungeon_meta(_dungeon_id)
            .get("boss_hostile_hint", "")), 3.5)
        # шаг 21: пробуждение Ктулху — рёв на весь этаж
        if String(boss["id"]) == "boss_cthulhu":
            Sfx.play("roar")
            _shake_camera(4.0, 0.55)
            _spawn_ring((boss["node"] as Node2D).position + Vector2(0, -30),
                Color(0.45, 0.8, 0.6), 3.0)

# ------------------------------------ Ктулху (шаг 21): УСТРАШЕНИЕ

## Параметры «страшного» Ктулху (баланс шага 24, утверждено в шаге 25).
const CTHULHU_SLAM_CD := 7.0        # период удара щупалец (с)
const CTHULHU_SLAM_TELL := 0.85     # секунд между предупреждением и ударом
const CTHULHU_SLAM_RADIUS := 34.0   # радиус удара щупалец (px)
const CTHULHU_SLAM_DMG := 30        # урон удара щупалец
const CTHULHU_VOLLEY_CD := 4.5      # период веера болтов безумия (с)
const CTHULHU_VOLLEY_N := 5         # болтов в веере
const CTHULHU_VOLLEY_SPREAD := 24.0  # полуширина веера (градусы)
const CTHULHU_WHISPER_CD := 11.0    # период шёпотов Р'льеха (с)
const CTHULHU_PHASE2_HP := 0.45     # доля ХП для фазы 2 («небо гаснет»)
const CTHULHU_PHASE2_CD := 0.85     # кулдаун когтей в фазе 2 (с)
const CTHULHU_PHASE2_SPEED := 62.0  # скорость в фазе 2 (px/с, всё ещё < 95)
const CTHULHU_SUMMON_HP := [0.7, 0.35]  # пороги ХП призыва отродий

## Ужас вокруг босса: пульсирующие угли-глаза, тёмная аура у ног,
## медленное «дыхание» тела. Вызывается один раз при спавне.
func _decorate_cthulhu(boss: Dictionary) -> void:
    BossAi.decorate_cthulhu(self, boss)   # шаг 28

func _update_cthulhu(foe: Dictionary, def: Dictionary, delta: float) -> void:
    BossAi.update_cthulhu(self, foe, def, delta)   # шаг 28

func _cthulhu_slam_tell(foe: Dictionary, pos: Vector2) -> void:
    BossAi.cthulhu_slam_tell(self, foe, pos)   # шаг 28

func _cthulhu_slam_hit(foe: Dictionary, pos: Vector2) -> void:
    BossAi.cthulhu_slam_hit(self, foe, pos)   # шаг 28

func _cthulhu_summon(boss_node: Node2D) -> void:
    BossAi.cthulhu_summon(self, boss_node)   # шаг 28

func _cthulhu_whisper() -> void:
    BossAi.cthulhu_whisper(self)   # шаг 28

func _decorate_shub(boss: Dictionary) -> void:
    BossAi.decorate_shub(self, boss)   # шаг 28

func _update_shub(foe: Dictionary, def: Dictionary, delta: float) -> void:
    BossAi.update_shub(self, foe, def, delta)   # шаг 28

func _shub_summon(boss_node: Node2D, threshold_idx: int) -> void:
    BossAi.shub_summon(self, boss_node, threshold_idx)   # шаг 28

## Босс повержен: данж пройден, демон мёртв навсегда, жертвы оживают,
## из пепла — ЭПИЧЕСКОЕ случайное оружие (шаг 14), на месте босса
## открывается портал в замок, у боссов 1–3 — ключ следующего данжа.
func _on_boss_defeated(boss: Dictionary) -> void:
    _boss_defeated_here = true
    # шаг 21: Ктулху уснул — небо возвращается, круг-предупреждение гаснет
    if _air != null:
        _air.color = _air_base
    if boss.has("slam_mark") and is_instance_valid(boss["slam_mark"]):
        (boss["slam_mark"] as Sprite2D).queue_free()
    boss.erase("slam_at")
    if _dungeon_id == "dungeon_1":
        # только демон вершил убийства жителей — его смерть воскрешает их
        # (шаги 13/16); босс данжа 2 отвечает только за свой данж
        Game.defeat_demon_permanently()
    Game.mark_dungeon_cleared(_dungeon_id)
    var node: Node2D = boss["node"]
    # шаг 33: эпик босса — то, что герой наденет (родному — приоритет)
    var epic := Loot.epic_weapon_loot(Game.hero_id)
    var epic_id := String(epic["item_id"])
    Game.add_item({"item_id": epic_id, "title": ItemDB.title(epic_id),
        "quality": String(epic["quality"])})
    # шаг 19: эпическая добыча — иконкой в центре экрана
    _show_loot_popup(ItemDB.title(epic_id), ItemDB.icon(epic_id), "gold")
    Sfx.play("coin")
    _spell_poof(node.position + Vector2(0, -30), Color(1.0, 0.84, 0.2))
    # Шаг 24 (п.1): КЛЮЧ следующего подземелья — на экран (иконка+текст).
    var key_id := String(DungeonBestiary.dungeon_meta(_dungeon_id)
        .get("boss_key", ""))
    if not key_id.is_empty():
        Game.add_item({"item_id": key_id, "title": ItemDB.title(key_id),
            "quality": "gold"})
        Sfx.play("coin")
        var key_popup := create_tween()
        key_popup.tween_interval(2.2)
        key_popup.tween_callback(func() -> void:
            _show_loot_popup(ItemDB.title(key_id), ItemDB.icon(key_id), "gold")
            _show_hint(String(KEY_HINT) % ItemDB.title(key_id), 6.0))
    var bt := _tile_at(node.position)   # шаг 36: изометрия
    var tx := clampi(bt.x, 1, DungeonBestiary.MAP_W - 2)
    var ty := clampi(bt.y, 1, DungeonBestiary.MAP_H - 2)
    _place_exit(Vector2i(tx, ty))
    var dmeta := DungeonBestiary.dungeon_meta(_dungeon_id)
    _show_hint(String(dmeta.get("boss_defeated_hint", "")), 6.0)
    # реплика про эпическую добычу — после текста о победе (одна подсказка)
    var epic_hint := String(dmeta.get("boss_epic_hint", "")) \
        % ItemDB.title(epic_id)
    # IntervalTweener не умеет tween_callback: цепочка строится на самом Tween
    var epic_tween := create_tween()
    epic_tween.tween_interval(6.3)
    epic_tween.tween_callback(func() -> void: _show_hint(epic_hint, 7.0))

func _set_grid_cell(t: Vector2i, symbol: String) -> void:
    if t.x < 0 or t.y < 0 or t.x >= DungeonBestiary.MAP_W \
            or t.y >= DungeonBestiary.MAP_H:
        return
    var row := _grid[t.y]
    _grid[t.y] = row.substr(0, t.x) + symbol + row.substr(t.x + 1)

# ------------------------------------------------------ удары (шаги 7/13)

func _strike() -> void:
    if player == null or _strike_cd > 0.0 or _player_dead:
        return
    if Game.hero_immune and not Game.guard_active:
        _show_hint("Барьер поглощает всё внимание — бить нельзя", 1.6)
        return
    # шаг 32: оружие с F-атакой (тёмное оружие колдунов) и луч мага
    # заменяют замах выстрелом: снаряд/луч/вспышка за ману, свой кулдаун
    var f_info := Game.f_attack_info()
    if not f_info.is_empty():
        _cast_f_attack(f_info)
        return
    _strike_cd = STRIKE_COOLDOWN
    if Game.guard_active:
        _strike_cd *= float(Game.ability_info("special").get("strike_cd_mult", 2.0))
    # ШАГ 41: направление удара — ЗА КУРСОРОМ (360°), а не по фасингу WASD;
    # замах куклы начинается сразу, а урон настигает цель в АКТИВНОЙ
    # фазе анимации замаха (_update_pending_strike) — как выглядит, так и бьёт
    # ШАГ 45: во время удара герой разворачивается к точке прицела
    # (курсор/цель погони) — и держит взгляд окно _aim_window, после
    # атаки при движении модель снова ведёт вектор перемещения.
    var dir := _aim_vector()
    _aim_window = 0.6
    var weapon_color := Game.strike_swing_color()
    _spawn_weapon_swing(dir, weapon_color)
    Sfx.play("swing")
    if _player_sprite is CharDoll:
        var aim_pt := _aim_point()
        if aim_pt.is_finite():
            (_player_sprite as CharDoll).face_to(aim_pt)
        (_player_sprite as CharDoll).attack()
    # шаг 27: серия ударов — третий подряд быстрый удар усилен (x1.5).
    var combo_next := _combo_idx + 1 if _combo_left > 0.0 else 1
    var combo_hit := Game.combat_variance and combo_next >= Combat.COMBO_INDEX
    _combo_idx = 0 if combo_hit else combo_next
    _combo_left = Combat.COMBO_WINDOW
    _pending_strike = {"dir": dir, "left": CharDoll.ATTACK_ACTIVE_AT,
        "color": weapon_color, "combo": combo_hit}
    if _player_sprite is CharDoll:
        # скорость анимации = темпу атак (кулдаун удара)
        var doll := _player_sprite as CharDoll
        doll.set_attack_rate(_strike_cd)

## ШАГ 41 (попадания по хитбоксам): урон в активной фазе замаха.
## Хитбокс — ФРОНТАЛЬНЫЙ СЕКТОР к курсору: до STRIKE_RANGE, в конусе
## ±55° (кос. 0.574); за спину не бьём, всех целей сектора поражаем
## (преждевременного «отключения» нет — один замах = один залп по сектору),
## стена между героем и целью глушит урон именно для этой цели
## (проверка стен из шага 39 сохранена). Одна цель получает урон
## ОДИН раз за замах.
const STRIKE_CONE_DOT := 0.574

func _update_pending_strike(delta: float) -> void:
    if _pending_strike.is_empty():
        return
    var strike: Dictionary = _pending_strike
    strike["left"] = float(strike["left"]) - delta
    _pending_strike = strike
    if float(strike["left"]) > 0.0:
        return
    _pending_strike = {}
    if player == null or _player_dead:
        return
    var dir: Vector2 = strike["dir"]
    if not dir.is_finite() or dir == Vector2.ZERO:
        return
    var color: Color = strike["color"]
    var combo_hit: bool = strike["combo"]
    var damage := Game.strike_damage()
    if combo_hit:
        damage = maxi(1, int(round(float(damage) * Combat.COMBO_MULT)))
    var hit_any := false
    var wall_feedback: Vector2 = Vector2.INF
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        var fnode: Node2D = foe["node"]
        var to := fnode.position - player.position
        var dist := to.length()
        # хитбокс: дистанция + сектор направления к курсору
        if dist > STRIKE_RANGE + 6.0:
            continue
        if dist > 1.0 and to.normalized().dot(dir) < STRIKE_CONE_DOT:
            continue
        # шаг 39 (сохранено): стена между героем и целью — урона нет
        if not Combat.line_clear(self, player.position, fnode.position):
            if not wall_feedback.is_finite():
                wall_feedback = Combat.wall_point(self, player.position,
                    fnode.position)
            continue
        hit_any = true
        _spawn_swing((player.position + fnode.position) * 0.5 + Vector2(0, -12),
            color)
        _spawn_slash_arc(fnode.position + Vector2(0, -12),
            Combat.COMBO_COLOR if combo_hit else color,
            1.5 if combo_hit else 1.0)
        if combo_hit:
            Sfx.play("swing", 2.0, 0.0, 0.82)
        # шаг 42: отбрасывание по направлению удара; усиленный (третий)
        # удар серии толкает заметно тяжелее — вес оружия в импульсе
        _hit_foe(foe, damage, true, to.normalized(),
            KB_HEAVY_MULT if combo_hit else 1.0)
        if Game.strike_is_magic_surge():
            _spell_poof(fnode.position + Vector2(0, -16), color)
    if not hit_any:
        # никто в секторе/всё за стенами: взмах гаснет в воздухе либо в камень
        if wall_feedback.is_finite():
            _spawn_swing(wall_feedback + Vector2(0, -12), color)
            Sfx.play("swing", -6.0, 0.03, 0.7)   # глухой стук о камень
        else:
            _spawn_swing(player.position + dir * 14.0 + Vector2(0, -12), color)

## F-атака оружием (шаг 32): тёмное оружие колдунов стреляет за ману,
## маг — пускает луч своего оружия. Кулдаун — свой (_f_cd).
func _cast_f_attack(info: Dictionary) -> void:
    if _f_cd > 0.0:
        _show_hint("%s ещё не готов (%.1f с)" % [String(info.get("title", "Атака")),
            _f_cd], 1.2)
        return
    var cost := int(info.get("mana", 0))
    if Game.mana < cost:
        _show_hint("Не хватает маны: нужно %d, у тебя %d" % [cost, Game.mana], 2.0)
        return
    Game.spend_mana(cost)
    _f_cd = maxf(0.1, float(info.get("cooldown", 0.5)))
    # ШАГ 41: F-атака оружием летит ЗА КУРСОРОМ; кукла играет анимацию
    # ВЫСТРЕЛА (выброс оружия вперёд) — не обычный замах мечом.
    # ШАГ 45: разворот к точке прицела + окно взгляда (как в _strike).
    # ШАГ 48: в DarkCast передаётся и ТОЧКА прицела — луч стартует из
    # КИСТИ/СТАФФА и пересчитывает направление от фактической точки выхода
    # к курсору (визуальная линия = хитбокс, см. DarkCast.fire_beam).
    var dir := _aim_vector()
    var aim_pt := _aim_point()
    _aim_window = 0.6
    if _player_sprite is CharDoll:
        if aim_pt.is_finite():
            (_player_sprite as CharDoll).face_to(aim_pt)
        (_player_sprite as CharDoll).set_attack_rate(_f_cd)
        (_player_sprite as CharDoll).shoot()
    var hit := DarkCast.fire_attack(self, dir, info, aim_pt)
    var title := String(info.get("title", "Атака"))
    if String(info.get("kind", "bolt")) != "bolt":
        if hit > 0:
            _show_hint("%s: %d %s" % [title, hit,
                "цель" if hit == 1 else ("цели" if hit < 5 else "целей")], 1.4)
        else:
            _show_hint("%s рассёк воздух" % title, 1.2)

## Мечи, крутящиеся вокруг воина (шаг 32, Q): 10 секунд летают по кругу
## и бьют всех врагов при касании (у каждого врага свой интервал касания).
func _do_swords_orbit(info: Dictionary) -> void:
    var count := maxi(1, int(info.get("swords", 3))
        + int(info.get("swords_per_level", 1)) * (Game.level - 1))
    _orbit_left = float(info.get("duration", 10.0))
    var tex: Texture2D = load("res://assets/sprites/icons/sword.png")
    var color := Game.strike_swing_color()
    for i in range(_sword_orbit.size()):
        (_sword_orbit[i]["node"] as Sprite2D).queue_free()
    _sword_orbit.clear()
    for i in range(count):
        var sword := Sprite2D.new()
        sword.texture = tex
        sword.rotation = PI * 0.75
        sword.scale = Vector2(1.4, 1.4)
        sword.z_index = 11
        sword.modulate = Color(color.r, color.g, color.b)
        _fx.add_child(sword)
        _sword_orbit.append({"node": sword, "angle": TAU * float(i) / float(count),
            "hit_cd": {}, "damage": Game.strike_damage(),
            "hit_radius": float(info.get("hit_radius", 20.0)),
            "hit_interval": float(info.get("hit_cd", 0.45))})
    Sfx.play("swing", 2.0)
    Sfx.play("rain", -4.0)
    _show_hint("Танцующие мечи: %d клинков на %d секунд!"
        % [count, int(_orbit_left)], 2.4)

## Полёт мечей вокруг воина: угол растёт, касание бьёт врага.
func _update_sword_orbit(delta: float) -> void:
    if _sword_orbit.is_empty() or player == null:
        return
    _orbit_left = maxf(0.0, _orbit_left - delta)
    var radius := 40.0
    var now := Time.get_ticks_msec()
    for rec in _sword_orbit:
        var sword: Sprite2D = rec["node"]
        rec["angle"] = float(rec["angle"]) + delta * 5.2   # ~0.83 об/сек
        var ang: float = float(rec["angle"])
        sword.position = player.position \
            + Vector2(cos(ang), sin(ang) * 0.8) * radius + Vector2(0, -12)
        sword.rotation += delta * 9.0
        # касание: у каждого врага свой короткий интервал между ударам
        # шаг 39: меч не рубит сквозь стены — только видимых врагов
        var hcd: Dictionary = rec["hit_cd"]
        for foe in _foes:
            if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
                continue
            var fnode: Node2D = foe["node"]
            if fnode.position.distance_to(sword.position) \
                    > float(rec["hit_radius"]) + 10.0:
                continue
            var next_hit := int(hcd.get(fnode, 0))
            if now < next_hit:
                continue
            if not Combat.line_clear(self, player.position, fnode.position):
                continue   # стена между героем и врагом — клинок её не пробивает
            hcd[fnode] = now + int(round(float(rec["hit_interval"]) * 1000.0))
            _hit_foe(foe, int(rec["damage"]))
    if _orbit_left <= 0.0:
        for rec in _sword_orbit:
            var sword: Sprite2D = rec["node"]
            if is_instance_valid(sword):
                sword.queue_free()
        _sword_orbit.clear()

func _living_foe_in_front(dir: Vector2) -> Dictionary:
    return FoeAi.living_foe_in_front(self, dir)   # шаг 28

# ------------------------------- приёмы героев с шага 30 на пробеле

## Проверка точки для телепорта мага: тайл под ногами должен быть полом
## (в стены переноситься нельзя). Шаг 36: в изометрии точка ног сама
## попадает в свой ромб — проверка «корпуса» выше не нужна.
func _blink_blocked_at(pos: Vector2) -> bool:
    return _tile_is_solid(pos)

# --------------------------------- контракт союзников Minions (шаг 31)

## Точка внутри карты данжа (нужно фазовому рывку Некроманта).
## Шаг 36: в изометрии координата клетки берётся из TileMapLayer.
func _pos_in_map(pos: Vector2) -> bool:
    var t := _tile_at(pos)
    return t.x >= 0 and t.y >= 0 and t.x < DungeonBestiary.MAP_W \
        and t.y < DungeonBestiary.MAP_H

## Живые враги данжа для союзников (без мёртвых и летящих).
func _enemy_records() -> Array:
    var out: Array = []
    for foe in _foes:
        if bool(foe.get("dead", false)) or bool(foe.get("thrown", false)):
            continue
        out.append(foe)
    return out

## Союзник бьёт врага средствами сцены (данж: _hit_foe — награда как обычно).
func _minion_strike_enemy(rec: Dictionary, dmg: int) -> void:
    _hit_foe(rec, dmg, false)

## Кулдаун на кнопку призыва после смерти демона (шаг 31).
func _minion_slot_cd(slot: String, cd: float) -> void:
    match slot:
        "q":
            _q_cd = cd
        "dash":
            _dash_cd = cd
        "t":
            _t_cd = cd
        "special":
            _special_cd = cd

## Подъём мёртвых (Некромант Q, шаг 31): ближайший труп врага (не босс)
## в радиусе приёма встаёт в армию. Армия ограничена уровнем героя
## (necro_army_cap: 1/3/6/10...), мана списывается за каждого поднятого.
func _do_resurrect(info: Dictionary) -> void:
    if player == null or _player_dead:
        return
    if _q_cd > 0.0:
        _show_hint("Подъём мёртвых ещё не готов (%.0f с)" % _q_cd, 1.4)
        return
    var cost := int(info.get("mana_cost", 25))
    if Game.mana < cost:
        _show_hint("Не хватает маны: нужно %d, у тебя %d" % [cost, Game.mana], 2.2)
        return
    var cap := Game.necro_army_cap()
    if Game.necro_army.size() >= cap:
        _show_hint("Армия полна (%d/%d) — новый уровень расширит её"
            % [Game.necro_army.size(), cap], 2.4)
        return
    var radius := float(info.get("range", 70.0))
    var corpse := {}
    var best_d := radius
    for foe in _foes:
        if not bool(foe.get("dead", false)) or bool(foe.get("boss", false)):
            continue
        var d: float = (foe["node"] as Node2D).position.distance_to(player.position)
        if d < best_d:
            best_d = d
            corpse = foe
    if corpse.is_empty():
        _show_hint("Рядом нет погибших врагов — поднимать некого", 2.0)
        return
    Game.spend_mana(cost)
    _q_cd = maxf(0.1, float(info.get("cd", 2.0)))
    var corpse_pos: Vector2 = (corpse["node"] as Node2D).position
    var def: Dictionary = corpse["def"]
    _foes.erase(corpse)
    (corpse["node"] as Node2D).queue_free()
    Minions.raise_undead(self, def, corpse_pos)
    _update_progress_label()
    _show_hint("«Мёртвый %s» встал в армию (%d/%d)"
        % [String(def.get("name", "враг")), Game.necro_army.size(), cap], 2.6)

## Зов поверженного босса (Некромант Ctrl, шаг 31): заперт до первой
## победы над боссом (Game.demon_defeated — сейв v6); после — Таинственный
## демон встаёт на сторону героя на 10 секунд за ману.
func _summon_boss(info: Dictionary) -> void:
    if _special_cd > 0.0:
        _show_hint("Зов ещё не готов (%.0f с)" % _special_cd, 1.5)
        return
    if not Game.demon_defeated:
        _show_hint("Ни один босс ещё не повержен — зов уходит в пустоту", 2.4)
        return
    var now := Time.get_ticks_msec()
    if Game.boss_summon_until > now:
        _show_hint("Поверженный босс уже дерётся на твоей стороне", 1.8)
        return
    var cost := int(info.get("mana_cost", 60))
    if Game.mana < cost:
        _show_hint("Не хватает маны: нужно %d, у тебя %d" % [cost, Game.mana], 2.2)
        return
    Game.spend_mana(cost)
    _special_cd = maxf(0.1, float(info.get("cd", 30.0)))
    Game.boss_summon_until = now + int(round(float(info.get("duration", 10.0)) * 1000.0))
    Minions.spawn_ally(self, Minions.build_boss_rec(Game.boss_summon_until))
    Sfx.play("roar", -4.0)
    _shake_camera(3.0, 0.3)
    _show_hint("ПОВЕРЖЕННЫЙ БОСС встал на твою сторону на %d секунд!"
        % int(info.get("duration", 10.0)), 3.0)

## Пинок варвара (пробел): враг в конусе перед героем получает х1.5 от
## урона актуального удара и отлетает (кроме боссов — те держат место).
## Мимо — только анимация и свист, кулдаун не тратится.
func _ctrl_kick(dir: Vector2, info: Dictionary) -> bool:
    if player == null:
        return false
    var foe := FoeAi.living_foe_in_front(self, dir, float(info.get("range", 48.0)))
    StrikeFx.kick_pose(self, dir)
    if foe.is_empty():
        Sfx.play("swing", 0.0, 0.05, 0.75)
        _spawn_slash_arc(player.position + dir * 16.0 + Vector2(0, -10),
            Color(1.0, 0.9, 0.6), 0.9)
        return false
    # шаг 39: пинок не проходит сквозь стену — физический толчок корпуса
    if not Combat.line_clear(self, player.position, (foe["node"] as Node2D).position):
        Sfx.play("swing", -6.0, 0.03, 0.7)
        return false
    var damage := maxi(1, int(round(float(Game.strike_damage())
        * float(info.get("damage_mult", 1.5)))))
    var foe_node: Node2D = foe["node"]
    _spawn_slash_arc(foe_node.position + Vector2(0, -12),
        Color(1.0, 0.9, 0.6), 1.3)
    Sfx.play("swing", 0.0, 0.05, 0.72)
    _hit_foe(foe, damage, false)
    if not bool(foe.get("dead", false)) and not bool(foe.get("boss", false)) \
            and not bool(foe.get("thrown", false)):
        # шаг 42: пинок — сильный физический импульс от героя (скольжение
        # вдоль стен, без телепорта сквозь углы; боссов не трогает)
        FoeAi.launch_impulse(self, foe,
            ((foe_node.position - player.position) as Vector2).normalized(),
            KB_KICK)
        StrikeFx.poof(self, _fx, foe_node.position + Vector2(0, -12),
            Color(0.9, 0.8, 0.55), 4)
    _dash_cd = maxf(0.1, float(info.get("cd", 10.0)))   # шаг 29: кулдаун пинка
    _shake_camera(3.5, 0.25)   # сильный толчок: пинок — всегда заметный
    HudBuilder.show_hint(self, "Пинок: %d урона!" % damage, 1.6)
    return true

## «Хмельной запал» бомжа (пробел): герой пьёт (анимация StrikeFx.drink_pose),
## этаж зеленеет на duration секунд, урон глотается в Game.damage_hp.
var _air_tween: Tween = null

func _ctrl_drink_visual(duration: float) -> void:
    HudBuilder.show_hint(self, "Хмельной запал: %d с урон не проходит!" % int(duration), 2.6)
    StrikeFx.drink_pose(self, duration)
    if _air == null:
        return
    if _air_tween != null and _air_tween.is_valid():
        _air_tween.kill()
    _air.color = _air_base
    var green := Color(_air_base.r * 0.45, minf(1.0, _air_base.g * 1.15),
        _air_base.b * 0.45)
    _air_tween = create_tween()
    _air_tween.tween_property(_air, "color", green, 0.5)
    _air_tween.tween_interval(maxf(0.0, duration - 1.0))
    _air_tween.tween_property(_air, "color", _air_base, 0.5)

## Урон врагу: число, вспышка, полоска хп; при нуле — смерть и награда.
## Если это босс — данж завершается (см. _on_boss_defeated).
## Шаг 27: урон проходит через Combat.roll — разброс ±15%, 10% крит x2
## (крупная жёлтая цифра и звук crit); в тестах — ровно переданный урон.
## ШАГ 42: весомое отбрасывание. kb_dir — направление удара (полёт снаряда
## или вектор «источник -> враг»; по умолчанию — от героя к врагу),
## kb_mult — множитель базовой силы удара (лёгкие атаки толкают слабо,
## тяжёлые — сильнее; у каждого приёма/снаряда своя). Сила не зависит от
## количества наносимых уронов; боссы/крупные враги сопротивляются (см.
## FoeAi.launch_impulse): у них остаётся вздрагивание без полного отброса.
const KB_STRIKE := 115.0       # базовый толчок удара героя (~20 px пути)
const KB_HEAVY_MULT := 1.8     # усиленный (комбо-третий) удар — тяжелее (~36 px)
const KB_BOLT := 55.0          # снаряд/магия — свой, лёгкий импульс (~10 px)
const KB_WHIRL := 85.0         # вихрь расшвыивает (~16 px)
const KB_RAIN := 70.0          # град мечей (~13 px)
const KB_CLAW := 80.0          # когти оборотня (~15 px)
const KB_BURST := 100.0        # взрыв маны (~18 px)
const KB_KICK := 320.0         # пинок варвара — самый сильный (~60 px)

func _hit_foe(foe: Dictionary, damage: int, do_knockback: bool = true,
        kb_dir: Vector2 = Vector2.INF, kb_mult: float = 1.0) -> void:
    var roll := Combat.roll(damage, 0, Game.combat_variance)
    damage = int(roll["value"])
    var foe_node: Node2D = foe["node"]
    var s := maxi(1, int((foe["def"] as Dictionary).get("scale", 1)))
    foe["hp"] = maxi(0, int(foe["hp"]) - damage)
    _spawn_damage_label(foe_node.position + Vector2(0, -float(CHAR_H * s) - 2),
        damage, bool(roll["crit"]))
    # шаг 19: яркая вспышка в точке попадания; шаг 20: боевка сочнее —
    # враг отлетает от удара, камера вздрагивает на ощутимом уроне
    _spawn_hit_impact(foe_node.position + Vector2(0, -12),
        Color(1.0, 0.85, 0.6))
    Sfx.play_variant("hit")
    if do_knockback:
        var away := (kb_dir if kb_dir.is_finite()
            else (foe_node.position - player.position))
        if away.length() < 1.0:
            away = Vector2(0, 1)
        FoeAi.launch_impulse(self, foe, away.normalized(),
            KB_STRIKE * kb_mult)
    if damage >= 15:
        _shake_camera(1.3, 0.12)   # шаг 29: ощутимый удар — лёгкий толчок
    # шаг 40: кукла врага вздрагивает от попадания
    if foe["sprite"] is CharDoll:
        (foe["sprite"] as CharDoll).flinch()
    _flash_foe(foe)
    _show_foe_hp_bar(foe)
    if int(foe["hp"]) <= 0:
        _kill_foe(foe)
    elif bool(foe.get("boss", false)) and not _boss_hostile \
            and not _boss_dialog_done:
        # ударили демона раньше, чем он заговорил: он замечает героя
        _open_boss_dialog()

func _kill_foe(foe: Dictionary) -> void:
    foe["dead"] = true
    var def: Dictionary = foe["def"]
    var spr = foe["sprite"]
    var flash: Tween = foe.get("flash_tween")
    if flash != null and flash.is_valid():
        flash.kill()
    # шаг 40: объёмная кукла заваливается на бок; плоский спрайт —
    # как раньше (клонится набок поворотом)
    if spr is CharDoll:
        (spr as CharDoll).die()
    else:
        spr.stop()
        spr.rotation = PI / 2.0
    spr.modulate = Color(0.5, 0.47, 0.55)
    (foe["hp_bar"] as ProgressBar).visible = false
    var body: StaticBody2D = foe["body"]
    (body.get_child(0) as CollisionShape2D).set_deferred("disabled", true)
    _spell_poof((foe["node"] as Node2D).position + Vector2(0, -12),
        Color(0.6, 0.6, 0.66))
    _shake_camera(1.6, 0.16)
    Sfx.play_variant("die")
    # награда: золото растёт с глубиной, у элиты — тройная;
    # иногда враг роняет зелье
    var reward := DungeonBestiary.foe_gold(def, _floor_num) \
        * int(foe.get("gold_mult", 1))
    Game.add_gold(reward)
    # шаг 19: опыт за победу (у элиты — втрое, как и золото)
    var foe_scale := maxi(1, int(def.get("scale", 1)))
    var xp_reward := maxi(0, int(def.get("xp", 0))) \
        * int(foe.get("gold_mult", 1))
    if xp_reward > 0:
        Game.add_xp(xp_reward)
        _spawn_xp_label((foe["node"] as Node2D).position
            + Vector2(0, -float(CHAR_H * foe_scale) - 2), xp_reward)
    _show_hint(String(FOE_LOOT_GOLD_HINT) % [String(foe.get("title",
        def.get("name", "Враг"))), reward], 2.0)
    # шаг 34: с врага может выпасть одноразовый ключ от запертых комнат
    # (у элитных «чемпионов» и хранителей — шанс вдвое выше).
    # ШАГ 48: шансы — из единой таблицы Loot.KEY_DROPS (см. loot.gd)
    var foe_key := int(Loot.KEY_DROPS.get("foe", 3))
    var key_chance := foe_key + (foe_key if bool(foe.get("elite", false)) else 0)
    if randi() % 100 < key_chance:
        _give_key_drop((foe["node"] as Node2D).position,
            String(FOE_KEY_HINT) % String(foe.get("title",
            def.get("name", "Враг"))))
    elif randi() % 100 < 15:
        var potion := "hp_potion_small" if _floor_num < DungeonBestiary.FLOORS \
            else "hp_potion"
        Game.add_item({"item_id": potion, "title": ItemDB.title(potion),
            "quality": "gray"})
        _show_hint(String(FOE_LOOT_ITEM_HINT) % [String(foe.get("title",
            def.get("name", "Враг"))), ItemDB.title(potion)], 2.5)
    elif randi() % 100 < int(Loot.FOE_GEAR_CHANCE):
        # шаг 22: изредка с врага падает оружие или броня
        # шаг 33: дроп смещается к «родному» оружию героя
        var gear := Loot.foe_gear_drop(_floor_num, Game.hero_id)
        if gear.has("item_id"):
            var gear_id := String(gear["item_id"])
            Game.add_item({"item_id": gear_id, "title": ItemDB.title(gear_id),
                "quality": String(gear.get("quality", "gray"))})
            _show_hint(String(FOE_LOOT_ITEM_HINT) % [String(foe.get("title",
                def.get("name", "Враг"))), ItemDB.title(gear_id)], 2.5)
    if bool(foe.get("boss", false)):
        _on_boss_defeated(foe)
    else:
        _update_progress_label()

func _show_foe_hp_bar(foe: Dictionary) -> void:
    var bar: ProgressBar = foe["hp_bar"]
    bar.max_value = int(foe["max_hp"])
    bar.value = int(foe["hp"])
    bar.visible = true

func _flash_foe(foe: Dictionary) -> void:
    var spr = foe["sprite"]
    var old: Tween = foe.get("flash_tween")
    if old != null and old.is_valid():
        old.kill()
    spr.modulate = Color(1.0, 0.35, 0.35)
    var tw := create_tween()
    tw.tween_property(spr, "modulate", Color.WHITE, 0.25)
    foe["flash_tween"] = tw

func _flash_player() -> void:
    if _player_flash_tween != null and _player_flash_tween.is_valid():
        _player_flash_tween.kill()
    _player_sprite.modulate = Color(1.0, 0.35, 0.35)
    _player_flash_tween = create_tween()
    _player_flash_tween.tween_property(_player_sprite, "modulate",
        Color.WHITE, 0.25)

# ------------------------------------------------------------ тайлы/эффекты

## Шаг 36: твёрдость клетки по ТОЧКЕ мира — точка проецируется в ромб
## клетки через TileMapLayer.local_to_map (вне карты — твёрдая стена).
func _tile_is_solid(pos: Vector2) -> bool:
    var t := _tile_at(pos)
    if t.x < 0 or t.y < 0 or t.x >= DungeonBestiary.MAP_W \
            or t.y >= DungeonBestiary.MAP_H:
        return true
    return DungeonBestiary.SOLID.contains(_grid[t.y][t.x])

## Тряска камеры (шаг 20): короткий сочный сдвиг взгляда.
## Шаг 29 (по просьбе автора «экран трясётся постоянно»): мелкие толчки
## (обычные удары, убийства) не сыпятся подряд — срабатывает не чаще раза
## в SHAKE_GATE секунд; крупные приёмы и боссы (сила >= SHAKE_GATE_STRENGTH)
## всегда проходят. Само движение — плавный синус, а не случайный дребезг:
## постоянного «гремения» больше нет.
const SHAKE_GATE_STRENGTH := 3.0   # толчки слабее этого — «мелкие»
const SHAKE_GATE := 0.55           # минимальная пауза между мелкими толчками, сек

func _shake_camera(strength: float, time: float) -> void:
    if strength < SHAKE_GATE_STRENGTH and _shake_gate > 0.0:
        return   # подряд мелкие толчки гасим: экран не должен греметь постоянно
    _shake_strength = maxf(_shake_strength, strength)
    _shake_left = maxf(_shake_left, time)
    _shake_gate = SHAKE_GATE
    if _shake_left == time and _shake_strength == strength:
        _shake_phase = randf() * TAU   # новая фаза — толчок читается как новый

func _update_camera_shake(delta: float) -> void:
    if _camera == null:
        return
    _shake_gate = maxf(0.0, _shake_gate - delta)
    if _shake_left > 0.0:
        _shake_left = maxf(0.0, _shake_left - delta)
        _shake_t += delta
        var falloff := clampf(_shake_left / 0.4, 0.25, 1.0)
        var s := _shake_strength * falloff
        # плавная волна вместо случайного дребезга (шаг 29)
        _camera.offset = Vector2(
            sin(_shake_t * 37.0 + _shake_phase) * s,
            cos(_shake_t * 29.0 + _shake_phase * 0.7) * s * 0.8)
    elif _camera.offset != Vector2.ZERO:
        _camera.offset = Vector2.ZERO
        _shake_strength = 0.0

## Расширяющееся кольцо (шаг 20): свечение, растущее и тающее.
func _spawn_ring(pos: Vector2, color: Color, scale_to: float) -> void:
    StrikeFx.ring(self, _fx, pos, color, scale_to)

## Отброс врага (шаг 20 -> 42): мост к FoeAi — «distance» трактуется как
## путь разгона импульса (сила = путь * 3.2, скольжение вдоль стен).
## Основные атаки зовут FoeAi.launch_impulse с явной силой (KB_*).
func _knockback_foe(foe: Dictionary, distance: float) -> void:
    FoeAi.knockback_foe(self, foe, distance)   # шаг 28/42

func _spell_poof(pos: Vector2, color: Color = Color(0.55, 0.85, 0.95)) -> void:
    StrikeFx.poof(self, _fx, pos, color)

func _spawn_swing(pos: Vector2, color: Color) -> void:
    StrikeFx.swing(self, _fx, pos, color)

## Видимое оружие (шаг 19): иконка того, что в руках, проносится дугой
## в направлении взгляда и тает. Кулаки — без иконки (искры и дуга).
func _spawn_weapon_swing(dir: Vector2, color: Color) -> void:
    StrikeFx.weapon_swing(self, _fx, dir, color)

## Дуга удара (шаг 19; шаг 20 — заметнее; шаг 27 — крупнее у серии).
func _spawn_slash_arc(pos: Vector2, color: Color, scale_mult: float = 1.0) -> void:
    StrikeFx.slash_arc(self, _fx, pos, color, 0.55 * scale_mult)

## Импакт попадания (шаг 19): яркая вспышка искр из точки удара.
func _spawn_hit_impact(pos: Vector2, color: Color) -> void:
    StrikeFx.hit_impact(self, _fx, pos, color)

## След снаряда (шаг 19): одна тающая искра.
func _spawn_trail_dot(pos: Vector2, color: Color) -> void:
    StrikeFx.trail_dot(self, _fx, pos, color)

## Всплывающее число урона (crit — крупная жёлтая цифра, шаг 27).
func _spawn_damage_label(pos: Vector2, damage: int, crit: bool = false) -> void:
    StrikeFx.damage_label(self, _fx, pos, damage, true, crit)

## Мерцание героя при i-frames (шаг 27): попал — 0.5 с, рывок — 0.25 с.
func _update_hero_flicker() -> void:
    if player == null:
        return
    if Game.hero_iframes_left() > 0.0:
        player.modulate.a = 0.5 + 0.35 * absf(sin(Time.get_ticks_msec() * 0.025))
    elif not is_equal_approx(player.modulate.a, 1.0):
        player.modulate.a = 1.0

## Шаг 27: двойной тап направления — рывок (как в мире; отдельный _input,
## потому что движение в данже ловится и когда курсор над экраном ходьбы).
func _input(event: InputEvent) -> void:
    # ШАГ 41: вращение камеры — зажатое КОЛЕСИКО мыши + горизонтальный тяг.
    # Колесо не активирует атаки/способности/UI (удар и приёмы — на ЛКМ/клавишах,
    # зона кликов интерактива — по ЛКМ), а вращение прекращается СРАЗУ
    # при отпускании (в _physics_process есть страховка потери фокуса).
    if event is InputEventMouseButton \
            and (event as InputEventMouseButton).button_index \
                == MOUSE_BUTTON_MIDDLE:
        _cam_drag = (event as InputEventMouseButton).pressed
        return
    if event is InputEventMouseMotion and _cam_drag:
        _cam_yaw_to += (event as InputEventMouseMotion).relative.x \
                * CAM_ROT_SENS
        return
    if event.is_echo() or not event.is_pressed() or _player_dead:
        return
    if _dialogue.visible or _inventory_ui.visible:
        return
    # РАБОТА НАД ОШИБКАМИ (п.6): двойной тап направления — рывок в кадре
    # ВЗГЛЯДА (шаг 42: W — за курсор, S — назад, A/D — вбок), как прежде
    var dash_frame := Callable(self, "_look_dir_to_world")
    for action in ["move_left", "move_right", "move_up", "move_down"]:
        if event.is_action_pressed(action):
            Combat.on_direction_tap(self, StringName(action), dash_frame)

## Шаг 41: орбита камеры зажатым колесиком. Camera2D в 4.x игнорирует
## rotation, поэтому «камера вращается вокруг героя» реализована поворотом
## КААНВАСА мира вокруг плавного анкера камеры (камера сама не крутится и
## не вертит модель героя произвольно — вращается весь мир, как диорама на
## поворотном столе). Прицеливание (курсор), снаряды и хитбоксы
## пересчитываются автоматически: канвас-трансформация учитывает поворот.
func _update_camera_orbit(delta: float) -> void:
    if _camera == null or not is_instance_valid(_camera) or player == null:
        return
    # потеря фокуса/отпускание кнопки вне окна — вращение стопается
    if _cam_drag and not (Input.get_mouse_button_mask()
            & MOUSE_BUTTON_MASK_MIDDLE):
        _cam_drag = false
    var diff := _cam_yaw_to - _cam_yaw
    while diff > PI:
        diff -= TAU
    while diff < -PI:
        diff += TAU
    _cam_yaw += clampf(diff, -CAM_ROT_RATE * delta, CAM_ROT_RATE * delta)
    # анкер камеры — плавное следование за героем (прежний smoothing 6/с)
    if _cam_anchor.distance_to(player.position) > 400.0:
        _cam_anchor = player.position   # смена этажа/телепорт — без льюпа
    else:
        _cam_anchor = _cam_anchor.lerp(player.position,
                clampf(6.0 * delta, 0.0, 1.0))
    _camera.position = _cam_anchor
    # поворот мира вокруг анкера: T(v) = R(yaw)·(v − p) + p
    _world.rotation = _cam_yaw
    _world.position = _cam_anchor - _cam_anchor.rotated(_cam_yaw)

## Направление «экранных» осей -> мировое при текущем повороте камеры:
## W всегда «вверх по экрану», независимо от угла орбиты (последовательное
## поведение при любом угле; при нулевом — в точности прежние оси мира).
## Шаг 42: сохранена для совместимости; движение и рывок по двойному тапу
## теперь идут в кадре ВЗГЛЯДА (см. _look_dir_to_world).
func _screen_dir_to_world(v: Vector2) -> Vector2:
    return v.rotated(-_cam_yaw)

## ШАГ 42: кадр ВЗГЛЯДА. Экранный вектор v (W = (0,-1), D = (1,0), ...)
## переводится в мировое движение ОТНОСИТЕЛЬНО НАПРАВЛЕНИЯ ВЗГЛЯДА героя:
## W — вперёд (точно туда, куда смотрит модель), S — назад, A/D — вбок
## (право/лево относительно взгляда). Взгляд — непрерывный вектор на 360°
## к курсору (с учётом камеры); у легаси-спрайта/тестов без мыши —
## прежний вектор фасинга (_aim_vector сам выбирает источник).
## Модель при движении назад/вбок НЕ разворачивается спиной к курсору:
## разворачивается только траектория (_update_walk_anim меняет анимацию
## шага по оси движения, кукла продолжает смотреть за курсором).
func _look_dir_to_world(v: Vector2) -> Vector2:
    var fwd := _aim_vector()
    # «право от взгляда»: в экранных координатах Godot (y вниз) поворот
    # +90° даёт правую руку героя (взгляд юг -> право запад; взгляд
    # восток -> право юг; взгляд север -> право восток).
    var right := fwd.rotated(PI * 0.5)
    var move := fwd * (-v.y) + right * v.x
    # комбинированные клавиши: длина не больше 1 — диагональ не быстрее
    return move.limit_length(1.0)

## Шаг 41/45: мировая точка под курсором (с учётом положения И поворота
## камеры) — для прицеливания и попаданий. В тестах _aim_override играет
## роль курсора (headless: мыши нет — курсор по умолчанию (0,0) и
## сбивал бы команды удержания).
func _mouse_world() -> Vector2:
    if _aim_override.is_finite():
        return _aim_override
    if _walk_view == null or player == null:
        return Vector2.INF
    return _walk_pos_to_world(_walk_view.get_mouse_position())

## Вектор прицеливания: от героя к курсору (360°); без мыши — прежний
## вектор взгляда (легаси-спрайт/тесты без рендера).
## В тестовом прогоне мыши нет: прицел — по фасингу (прежняя семантика
## старых тестов), если тест явно не задал точку прицела _aim_override
## (симуляция курсора).
var _aim_override := Vector2.INF   # только тесты: «куда смотрит курсор»

func _aim_vector() -> Vector2:
    if player == null:
        return _facing_vector()
    var dir := _aim_point() - player.position
    if dir.length() < 4.0:
        return _facing_vector()
    return dir.normalized()

## Кисть героя с экипированным оружием — откуда выходят снаряды/магия.
## ШАГ 48: рука — на высоте груди (0,-13); небольшой ход по направлению
## НЕ может обнулить отступ (прицел вниз делал старт внутри тела).
func _weapon_muzzle(dir: Vector2) -> Vector2:
    var off := Vector2(0.0, -13.0)
    if _player_sprite is CharDoll:
        off = (_player_sprite as CharDoll).muzzle_offset()
    return player.position + off + dir * 5.0

# ------------------------------------------------- смерть героя (шаги 12/13)

func _build_death_ui() -> void:
    _death_layer = CanvasLayer.new()
    _death_layer.name = "DeathOverlay"
    _death_layer.layer = 30
    _death_layer.visible = false
    add_child(_death_layer)
    var dim := ColorRect.new()
    dim.name = "Dim"
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.02, 0.02, 0.06, 0.82)
    _death_layer.add_child(dim)
    var center := CenterContainer.new()
    center.set_anchors_preset(Control.PRESET_FULL_RECT)
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dim.add_child(center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(300, 0)
    panel.add_theme_stylebox_override("panel", UiStyle.panel_style())
    center.add_child(panel)
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 10)
    panel.add_child(vbox)
    var title := Label.new()
    title.text = DEATH_TITLE
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.85, 0.3, 0.3))
    vbox.add_child(title)
    var body := Label.new()
    body.text = DEATH_TEXT
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_theme_font_size_override("font_size", 11)
    body.add_theme_color_override("font_color", Color(0.72, 0.75, 0.84))
    vbox.add_child(body)
    var btn := Button.new()
    btn.text = DEATH_BUTTON
    btn.custom_minimum_size = Vector2(0, 38)
    UiStyle.style_button(btn, 13)
    btn.pressed.connect(_respawn_player)
    vbox.add_child(btn)

func _on_player_hp_changed(hp: int, _max_hp: int) -> void:
    if hp <= 0 and not _player_dead:
        _player_dead = true
        if _death_layer != null:
            _death_layer.visible = true

## Смерть в подземелье: пробуждение в замке (этажи соберутся заново).
func _respawn_player() -> void:
    _player_dead = false
    if _death_layer != null:
        _death_layer.visible = false
    Game.reset_demon_rage()
    Game.heal_hp(Game.max_hp() * 2)
    if Game.is_mage():
        Game.restore_mana(Game.max_mana() * 2)
    Game.dungeon_floor = 0
    Platform.gameplay_stop()
    get_tree().change_scene_to_file(WORLD_SCENE)

# ---------------------------------------------------------------- джойстик

func _build_joystick() -> void:
    # шаг 25: на ПК экранный джойстик не нужен — только сенсорные экраны
    if not DisplayServer.is_touchscreen_available():
        return
    var script: GDScript = load("res://scripts/ui/virtual_joystick.gd") as GDScript
    if script == null or not script.can_instantiate():
        push_warning("VirtualJoystick недоступен: только клавиатура")
        return
    var joystick: Control = script.new() as Control
    if joystick == null:
        return
    if _hud_bar == null:
        return
    joystick.size = Vector2(100, 100)
    joystick.position = BAR_JOY_POS
    _hud_bar.add_child(joystick)
    _joystick = joystick

# ---------------------------------------------------------------- HUD

func _build_hud() -> void:
    HudBuilder.build_dungeon(self)   # шаг 28: сборка HUD — в компоненте

## «Подземелье замка · Этаж N/4 · Враги: K» — постоянно, над подсказкой.
func _update_progress_label() -> void:
    if _hud_floor == null:
        return
    var alive := 0
    for foe in _foes:
        if not bool(foe.get("dead", false)) and not bool(foe.get("boss", false)):
            alive += 1
    _hud_floor.text = "%s · Этаж %d/%d · Враги: %d" % [
        DungeonBestiary.dungeon_name(_dungeon_id), _floor_num,
        DungeonBestiary.FLOORS, alive]

func _show_floor_intro(boss_present: bool) -> void:
    var dmeta := DungeonBestiary.dungeon_meta(_dungeon_id)
    if _floor_num <= 1:
        _show_hint(String(dmeta.get("intro_hint", "")), 5.5)
    elif _floor_num >= DungeonBestiary.FLOORS:
        _show_hint(String(dmeta.get("boss_floor_hint", "")) if boss_present
            else String(dmeta.get("boss_floor_done_hint", "")), 5.5)
    else:
        _show_hint(String(_theme.get("hint", "")), 5.0)

func _show_hint(text: String, seconds: float) -> void:
    HudBuilder.show_hint(self, text, seconds)   # шаг 28

## Пересчитывается при изменении размера окна и повороте устройства.
func _resize_layout() -> void:
    var view_size := get_viewport_rect().size
    if is_instance_valid(_walk_holder):
        _walk_holder.size = Vector2(view_size.x, view_size.y - UI_BAR_H)
    _update_camera_zoom()
    if is_instance_valid(_hud_bar):
        for child in _hud_bar.get_children():
            if child is Control and child.has_meta("action_button"):
                child.size = BAR_BTN_SIZE
                child.position.x = view_size.x - BAR_BTN_SIZE.x - 4.0
            elif child is Control and child.has_meta("abilities_block"):
                # шаг 30: блок «СПОСОБНОСТИ» следует за кнопкой ИНВЕНТАРЬ
                HudBuilder.reposition_abilities_block(self, view_size.x)

## ФИКС ПК (шаг 26): в данже вокруг карты нет космоса — камера обязана
## держать весь обзор СТРОГО внутри карты. Шаг 36: в изометрии карта —
## ромб шириной (W+H)*8 и высотой (W+H)*4 плюс стены и запас спрайтов.
## На широких экранах (4К: экран ходьбы 1920x968) поднимаем zoom, чтобы
## вид не выходил за стены: иначе по бокам видна пустота движка.
func _update_camera_zoom() -> void:
    if _camera == null or not is_instance_valid(_walk_holder):
        return
    var iso_w := float(DungeonBestiary.MAP_W + DungeonBestiary.MAP_H) * 8.0
    var iso_h := float(DungeonBestiary.MAP_W + DungeonBestiary.MAP_H) * 4.0 \
        + float(ISO_WALL_H) + 44.0
    # шаг 35: камера ближе к герою (2.0 вместо 1.0); формула страхует и
    # показ всей карты, если держатель окажется меньше карты
    var zoom_needed: float = maxf(CAMERA_ZOOM, maxf(_walk_holder.size.x / iso_w,
        _walk_holder.size.y / iso_h))
    _camera.zoom = Vector2(zoom_needed, zoom_needed)

## Подсказка управления — из автозагрузки Controls (переназначаемые клавиши).
func _refresh_controls_hint() -> void:
    if _hud_hint == null:
        return
    _hud_hint.add_theme_font_size_override("font_size", 10)
    _hud_hint.tooltip_text = ""
    for action in Controls.get_actions():
        _hud_hint.tooltip_text += Controls.get_action_label(action) + ": " \
            + Controls.get_binding_text(action) + "\n"
    # шаг 41: орбита камеры зажатым колесиком (без переназначения)
    _hud_hint.tooltip_text += "Вращение камеры: " \
        + "зажать колесо мыши + тянуть\n"
    _show_hint(Controls.get_hud_hint(
        String(Game.ability_info("q").get("kind", "")) == "spell",
        String(Game.ability_info("q").get("hint", "")),
        String(Game.ability_info("special").get("hint", "")),
        String(Game.ability_info("t").get("hint", ""))), 5.0)

func _bar_style(bg: Color, border: Color) -> StyleBoxFlat:
    return HudBuilder.bar_style(bg, border)   # шаг 28

func _style_small_button(btn: Button, font_size: int) -> void:
    HudBuilder.style_small_button(btn, font_size)   # шаг 28

func _on_menu_pressed() -> void:
    Game.dungeon_floor = 0
    Platform.gameplay_stop()
    get_tree().change_scene_to_file(MAIN_SCENE)

## Кнопка СУМКА (шаг 21): инвентарь вернулся в кнопки HUD данжа.
func _on_bag_pressed() -> void:
    if _inventory_ui.visible:
        _inventory_ui.close()
    else:
        _inventory_ui.open()

## Кнопка СОХРАНИТЬ (шаг 20): быстрое сохранение в текущий слот.
## Шаг 33: подсказка называет этаж — сейв помнит, где герой.
func _on_save_pressed() -> void:
    if Game.current_slot < 1:
        _show_hint("Сохранение недоступно: слот не выбран", 2.0)
        return
    Saves.request_save()
    _show_hint("Игра сохранена в слот %d (этаж %d)"
        % [Game.current_slot, _floor_num], 2.0)

## Кнопка ЗАГРУЗИТЬ (шаг 20; шаг 33 — возврат на сохранённый этаж):
## если сейв был в подземелье — пересобираем ЭТОТ этаж; сейв из хаба
## возвращает в замок (этажи живут только в сессии — раскладка заново,
## но прогресс героя и этаж те же).
func _on_load_pressed() -> void:
    if Game.current_slot < 1 or not Platform.has_slot(Game.current_slot):
        _show_hint("Загрузить нечего: слот пуст", 2.0)
        return
    if not Game.continue_run(Game.current_slot):
        _show_hint("Сейв повреждён: загрузить не вышло", 2.0)
        return
    Platform.gameplay_stop()
    if Game.dungeon_floor >= 1:
        get_tree().reload_current_scene()
    else:
        Game.dungeon_floor = 0
        get_tree().change_scene_to_file(WORLD_SCENE)
