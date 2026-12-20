## DollStage (шаг 40) — общая 3D-«диорама» для объёмных персонажей данжа.
##
## Один SubViewport держит НАКЛОНЁННЫЙ «пол» с сеткой слотов: каждый
## персонаж (герой/враг/босс/союзник) получает свой слот-клетку, в которой
## стоит его настоящая 3D-модель (меш-примитивы, свет с тенями). Кукла-2D
## (CharDoll) рисует СВОЙ прямоугольник этого вьюпорта как спрайт —
## персонаж в игре выглядит объёмным, с шейдингом и тенью, при этом
## остаётся в обычной 2D-изометрии сцены (Y-sort, коллизии, позиции
## эффектов не меняются).
##
## Почему наклонённый пол, а не наклонённая камера: ортокамера смотрит
## прямо вдоль -Z, поэтому клетки диорамы проецируются в ПРЯМОУГОЛЬНИКИ
## (точные region-прямоугольники для спрайтов), а повороты моделей вокруг
## вертикали пола остаются внутри своей клетки. Проекция «пола под
## наклоном» даёт классический вид 3/4 — как изометрическая камера игры.
class_name DollStage
extends Node

const COLS := 32            # слотов в ряд (ШАГ 60: x1.6 — больше кукол и дверей)
const ROWS := 8             # рядов: 0-4 — куклы, 5-6 — буфер, 7 — пропы
const CELL := 2.4           # клетка слота, юниты диорамы
const PX_PER_UNIT := 34.0   # пикселей текстуры на юнит
const TILT_DEG := 45.0      # наклон пола от вертикали (вид 3/4)
const SLOT_PAD := 8         # запас вокруг модели, px

var viewport: SubViewport
var _cam: Camera3D
var _tilt: Node3D
var _floor: MeshInstance3D
var _slots: Array = []      # {"anchor": Node3D, "rect": Rect2, "doll": doll|null}

func _ready() -> void:
                viewport = SubViewport.new()
                viewport.name = "DollViewport"
                viewport.size = Vector2i(int(COLS * CELL * PX_PER_UNIT),
                                int((ROWS + 1) * CELL * PX_PER_UNIT))
                viewport.transparent_bg = true
                viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
                viewport.snap_2d_transforms_to_pixel = false
                add_child(viewport)

                var root := Node3D.new()
                root.name = "DollRoot"
                viewport.add_child(root)

                # ортокамера строго вдоль -Z: клетки → прямоугольники на текстуре
                _cam = Camera3D.new()
                _cam.projection = Camera3D.PROJECTION_ORTHOGONAL
                _cam.position = Vector3(0.0, 0.0, 20.0)
                var world_w: float = float(viewport.size.x) / PX_PER_UNIT
                var world_h: float = float(viewport.size.y) / PX_PER_UNIT
                _cam.size = world_h
                _cam.near = 0.1
                _cam.far = 60.0
                root.add_child(_cam)

                # ключевой свет: сверху-слева-спереди, с тенями на полу
                var sun := DirectionalLight3D.new()
                sun.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
                sun.light_energy = 1.35
                sun.shadow_enabled = true
                sun.directional_shadow_mode = \
                                                DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
                sun.directional_shadow_max_distance = 40.0
                root.add_child(sun)

                # заполняющий свет с обратной стороны — контур на тёмном фоне данжа
                var fill := DirectionalLight3D.new()
                fill.rotation_degrees = Vector3(30.0, 150.0, 0.0)
                fill.light_energy = 0.75   # шаг 44: сильнее контур — силуэт на тёмном данже
                fill.light_color = Color(0.7, 0.78, 1.0)
                root.add_child(fill)

                # окружение: тьма данжа + мягкий ambient, фон прозрачен
                var env := Environment.new()
                env.background_mode = Environment.BG_COLOR
                env.background_color = Color(0.0, 0.0, 0.0, 0.0)
                env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
                env.ambient_light_color = Color(0.55, 0.62, 0.8)
                env.ambient_light_energy = 0.62
                var we := WorldEnvironment.new()
                we.environment = env
                root.add_child(we)

                # наклонённый «пол»: тени моделей падают на него (шейдер-ловушка),
                # сам пол прозрачен — видна только тень
                _tilt = Node3D.new()
                _tilt.name = "Tilt"
                _tilt.rotation.x = deg_to_rad(90.0 - TILT_DEG)
                root.add_child(_tilt)



                _build_slots()
                _calibrate.call_deferred()

# Автокалибровка прямоугольников слотов (без изменений)

## Автокалибровка прямоугольников слотов: расставляем ПЫШНЫЕ маркеры
## (эмиссия — видны при любом свете) по углам сетки и над клеткой, рендерим
## кадр и снимаем ПО ФАКТУ положение пикселей. Надёжнее формул: rectы
## всегда совпадают с тем, как камера реально проецирует сетку. В headless
## (рендера нет) остаётся расчётная оценка по unproject.
const MARK_ABOVE := 1.5      # высотный маркер над клеткой, юниты
signal rects_ready
var _rects_ready := false
var _calib_tries := 0

func _calibrate() -> void:
                if not is_inside_tree():
                                return
                await get_tree().process_frame
                await get_tree().process_frame
                if not is_instance_valid(viewport):
                                return
                var marks := {}
                var keep := []
                var probes := [
                                ["ff0000", 0, 0, Color(1, 0, 0)], ["00ff00", COLS - 1, 0, Color(0, 1, 0)],
                                ["0000ff", 0, ROWS - 1, Color(0, 0, 1)], ["ffff00", COLS - 1, ROWS - 1, Color(1, 1, 0)],
                ]
                for pr in probes:
                                var anchor := anchor_at(int(pr[1]), int(pr[2]))
                                if anchor == null:
                                                continue
                                var mark := _make_marker(Color(pr[3]))
                                mark.position = anchor.position + Vector3(0.0, 0.02, 0.0)
                                _tilt.add_child(mark)
                                keep.append(mark)
                                marks[String(pr[0])] = pr
                # высотный маркер: верхушка модели над клеткой (0, 0)
                var top_mark := _make_marker(Color(1, 1, 1))
                top_mark.position = Vector3(_slots[0]["anchor"].position.x,
                                MARK_ABOVE, _slots[0]["anchor"].position.z)
                _tilt.add_child(top_mark)
                keep.append(top_mark)
                await get_tree().process_frame
                var img: Image = null
                # шаг 41: в headless (dummy-рендер) текстуры вьюпорта нет — не спамим
                # ошибками движка, сразу берём расчётные оценки rectов
                var tex := viewport.get_texture()
                if tex != null and tex.get_rid().is_valid():
                                img = tex.get_image()
                if img == null or img.is_empty():
                                _finish_calibrate({}, Vector2.INF)
                                return
                var found := _scan_markers(img, marks)
                var top_px: Vector2 = _scan_single(img, Color(1, 1, 1))
                for m in keep:
                                m.queue_free()
                if found.is_empty() or top_px.is_finite() == false:
                                _calib_tries += 1
                                # шаг 44: в живой игре повторных вспышек маркеров нет — берём
                                # расчётные rectы; повторные попытки только в тестовом прогоне
                                if _calib_tries < 4 and Game.under_test(self):
                                                _calibrate.call_deferred()
                                                return
                _finish_calibrate(found, top_px)

func _finish_calibrate(found: Dictionary, top_px: Vector2) -> void:
                var half: float = CELL * 0.5 * PX_PER_UNIT
                if found.size() >= 4 and top_px.is_finite():
                                var tl: Vector2 = found["ff0000"]   # слот (0, 0) — низ экрана
                                var br_x: float = found["00ff00"].x
                                var br_y: float = found["0000ff"].y
                                # вертикальный масштаб модели: высотный маркер над слотом (0,0)
                                # top_px на (anchor_y - top_px) px выше якоря на MARK_ABOVE юнитов
                                var up_px: float = maxf(10.0, (tl.y - top_px.y) / MARK_ABOVE
                                                                * CharDoll.MODEL_H) + 10.0
                                for row in range(ROWS):
                                                for col in range(COLS):
                                                                var i: int = row * COLS + col
                                                                var fx: float = float(col) / float(COLS - 1)
                                                                var fy: float = float(row) / float(ROWS - 1)
                                                                var cx: float = lerpf(tl.x, br_x, fx)
                                                                var cy: float = lerpf(tl.y, br_y, fy)
                                                                # низ региона = ноги модели (+ поле тени), верх — над макушкой
                                                                var rect := Rect2(cx - half * 0.75, cy - up_px,
                                                                                half * 1.5, up_px + half * 0.35)
                                                                _slots[i]["rect"] = rect
                _rects_ready = true
                emit_signal("rects_ready")

func _make_marker(col: Color) -> MeshInstance3D:
                var mi := MeshInstance3D.new()
                var box := BoxMesh.new()
                # шаг 44: маркеры мельче (0.22 -> 0.1 юнита ≈ 3 px) — на кадрах
                # калибровки не вспыхивают цветными квадратами над куклами
                box.size = Vector3(0.1, 0.1, 0.1)
                mi.mesh = box
                var m := StandardMaterial3D.new()
                m.emission_enabled = true
                m.emission = col
                m.emission_energy_multiplier = 8.0
                m.albedo_color = Color(0, 0, 0)
                mi.material_override = m
                return mi

func _scan_markers(img: Image, marks: Dictionary) -> Dictionary:
                var out := {}
                if img == null:
                                return out
                for key in marks.keys():
                                var col: Color = marks[key][3]
                                var px := _scan_single(img, col)
                                if px.is_finite():
                                                out[key] = px
                return out

func _scan_single(img: Image, col: Color) -> Vector2:
                if img == null:
                                return Vector2.INF
                var w: int = img.get_width()
                var h: int = img.get_height()
                var min_v := Vector2.INF
                var max_v := Vector2.INF
                var target := col
                for y in range(h):
                                for x in range(w):
                                                var c := img.get_pixel(x, y)
                                                if absf(c.r - target.r) < 0.08 and absf(c.g - target.g) < 0.08 \
                                                                                and absf(c.b - target.b) < 0.08 and c.a > 0.1:
                                                                var p := Vector2(float(x), float(y))
                                                                if min_v == Vector2.INF:
                                                                                min_v = p
                                                                                max_v = p
                                                                else:
                                                                                min_v = Vector2(minf(min_v.x, p.x), minf(min_v.y, p.y))
                                                                                max_v = Vector2(maxf(max_v.x, p.x), maxf(max_v.y, p.y))
                if min_v == Vector2.INF:
                                return Vector2.INF
                return (min_v + max_v) * 0.5

func anchor_at(col: int, row: int) -> Node3D:
                var i: int = row * COLS + col
                if i < 0 or i >= _slots.size():
                                return null
                return _slots[i]["anchor"]

func _build_slots() -> void:
                # якоря симметричны по z: ряд 0 — ВНИЗУ экрана (ближе к камере),
                # последний ряд — вверху; стартовая оценка rectов уточняется
                # автокалибровкой по фактическому рендеру
                #
                # ШАГ 41: НИКАКИХ «капель-теней»-заглушек на слотах. Раньше каждый
                # слот носил огромный полупрозрачный диск (радиус 0.864 юнита — шире
                # самой модели): пустые слоты рисовались в общей текстуре «брошенными
                # пятнами», а прямоугольники кукол ЗАХВАТЫВАЛИ чужие диски соседних
                # клеток — тёмные круги НАД головами персонажей. Настоящая тень под
                # ногами у сущностей уже есть — плоский эллипс shadow.png в 2D-сцене,
                # а объёмное затенение даёт свет диорамы. Заглушку убрали полностью.
                for row in range(ROWS):
                                for col in range(COLS):
                                                var anchor := Node3D.new()
                                                anchor.name = "Slot_%d_%d" % [col, row]
                                                anchor.position = Vector3(
                                                                (float(col) - float(COLS) * 0.5 + 0.5) * CELL, 0.0,
                                                                (float(ROWS) * 0.5 - 0.5 - float(row)) * CELL)
                                                _tilt.add_child(anchor)
                                                var p_center: Vector2 = _cam.unproject_position(
                                                                anchor.global_position)
                                                var half: float = CELL * 0.5 * PX_PER_UNIT
                                                # ШАГ 56: расчётный rect ДОЛЖЕН повторять формулу
                                                # _finish_calibrate: низ региона = якорь (ноги) + поле
                                                # тени 0.35*half, верх — над макушкой модели. Раньше
                                                # здесь был rect высотой 2*half+16 с низом на якорь+half:
                                                # slot_feet_y() уезжал на 0.65*half вниз, и КАЖДАЯ кукла
                                                # висела в воздухе на ~20 px (автокалибровка часто не
                                                # находит все маркеры и остаётся этот резервный rect).
                                                var up_px: float = CharDoll.MODEL_H * PX_PER_UNIT \
                                                                * cos(deg_to_rad(90.0 - TILT_DEG)) + 10.0
                                                var rect := Rect2(p_center.x - half * 0.75,
                                                                p_center.y - up_px, half * 1.5,
                                                                up_px + half * 0.35)
                                                _slots.append({"anchor": anchor, "rect": rect, "doll": null})

## Взять свободный слот для КУКЛЫ (персонаж): слоты идут с ПЕРВОГО ряда
## и НЕ заезжают в последний ряд — он целиком зарезервирован под пропы
## (PropDoll: двери/лестницы). Окна соседних рядов перекрываются по
## вертикали (модели выше/ниже), и ВЫСОКАЯ геометрия пропа из соседнего
## ряда попадала в спрайт-окно врага («кусочки стен в спрайтах
## противников"). Разнос по разным рядам с вертикальным зазором убирает
## взаимное загрязнение: пропы выше всех кукол, их геометрия не
## проецируется в чужие окна. null — слоты кукол кончились.
func acquire(doll) -> int:
                var last_doll_row := (ROWS - 3) * COLS   # далее буфер + ряд пропов
                for i in range(mini(last_doll_row, _slots.size())):
                                if _slots[i]["doll"] == null:
                                                _slots[i]["doll"] = doll
                                                return i
                return -1

## Взять свободный слот для ПРОПА (дверь/лестница): только ПОСЛЕДНИЙ ряд,
## строго выше кукол. null — ряд пропов заполнен.
func acquire_prop(prop) -> int:
                var first := (ROWS - 1) * COLS
                for i in range(maxi(first, 0), _slots.size()):
                                if _slots[i]["doll"] == null:
                                                _slots[i]["doll"] = prop
                                                return i
                return -1

## Освободить слот (модель под якорем удаляет владелец до release()).
func release(slot: int) -> void:
                if slot >= 0 and slot < _slots.size():
                                _slots[slot]["doll"] = null

## Y-координата СТОП модели в текстуре (якорь слота): нижний край
## региона минус поле тени.
func slot_feet_y(slot: int) -> float:
                if slot < 0 or slot >= _slots.size():
                                return 0.0
                var r: Rect2 = _slots[slot]["rect"]
                return r.end.y - CELL * 0.5 * PX_PER_UNIT * 0.35

## Прямоугольник слота в текстуре вьюпорта (для region_rect спрайта).
func slot_rect(slot: int) -> Rect2:
                if slot < 0 or slot >= _slots.size():
                                return Rect2()
                return _slots[slot]["rect"]

## Якорь-узел слота (родитель 3D-модели куклы).
func anchor(slot: int) -> Node3D:
                if slot < 0 or slot >= _slots.size():
                                return null
                return _slots[slot]["anchor"]

func slot_owner(slot: int):
                if slot < 0 or slot >= _slots.size():
                                return null
                return _slots[slot]["doll"]

## Текстура вьюпорта (общая для всех спрайтов-кукол).
func texture() -> Texture2D:
                return viewport.get_texture()

func used_slots() -> int:
                var n := 0
                for s in _slots:
                                if s["doll"] != null:
                                                n += 1
                return n

func capacity() -> int:
                return _slots.size()

## Свободные слоты для кукол (без ряда пропов) — для порога отключения
## новых кукол (CharDoll.make_visual откатывается на плоский спрайт).
func doll_slots_left() -> int:
                var last_doll_row := (ROWS - 3) * COLS
                var n := 0
                for i in range(mini(last_doll_row, _slots.size())):
                                if _slots[i]["doll"] == null:
                                                n += 1
                return n

## Свободные слоты для пропов (последний ряд) — для порога отключения
## PropDoll.make (откат на плоский спрайт двери/лестницы).
func prop_slots_left() -> int:
                var first := (ROWS - 1) * COLS
                var n := 0
                for i in range(maxi(first, 0), _slots.size()):
                                if _slots[i]["doll"] == null:
                                                n += 1
                return n
