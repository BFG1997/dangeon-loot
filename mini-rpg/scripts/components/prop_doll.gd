## PropDoll (шаг 48) — объёмный РЕКВИЗИТ подземелья в общей диораме.
##
## Двери и лестницы — настоящие 3D-модели (меши со ступенями/петлями),
## стоящие в слоте общего SubViewport диорамы (DollStage), как куклы
## персонажей. Спрайт-окно рисует прямоугольник слота: реквизит выглядит
## объёмным (шейдинг/тень/перспектива 3/4) и вращается вместе с миром
## при повороте камеры — как все прочие сущности данжа.
##
## Модели:
##   door        — дверной проём: каменная РАМА (столбы+перекладина) и
##                 деревянное ПОЛОТНО на петле; open() поворачивает
##                 полотно на 100° — анимация рендерится вживую
##                 (вьюпорт диорамы UPDATE_ALWAYS);
##   door_locked — та же дверь + золотая скважина и засов;
##   stairs_up   — настоящие ступени (7 боксов), тетивы-опоры, площадка
##                 сверху, перила: поднимается от нижней площадки вверх;
##   stairs_down — верхняя площадка на уровне пола; семь ступеней,
##                 боковые опоры и нижняя площадка опускаются в тёмный проём.
class_name PropDoll
extends Node2D

## Рост стандартной модели в юнитах (как CharDoll.MODEL_H) — для масштаба.
const MODEL_H := 2.05
## Пикселей текстуры диорамы на юнит (как DollStage.PX_PER_UNIT).
const PX_PER_UNIT := 34.0

var _host = null
var _stage: DollStage = null
var _slot := -1
var _model: Node3D = null
var _panel: Node3D = null        # дверь: полотно на петле
var _open_tween: Tween = null
var _sprite: Sprite2D = null

## Фабрика: реквизит в слоте диорамы сцены host. null — мест нет
## (вызывающий код откатывается на прежний плоский спрайт).
## sprite_off — посадка спрайт-окна в пикселях узла (двери — на фасад
## стены: узел стоит на центре тайла, фасад свисает ВНИЗ на ISO_WALL_H,
## дверь поднимают, чтобы полотно читалось в проёме, а не за блоком).
## yaw — ШАГ 50: поворот модели вокруг вертикали: дверь разворачивается
## ПО ОСИ ПРОХОДА (перпендикулярно стене, в которой стоит).
static func make(host, kind: String, world_h: float,
        sprite_off: Vector2 = Vector2.ZERO, yaw := 0.0) -> PropDoll:
    var stage: DollStage = host.get("_doll_stage")
    if stage == null or stage.prop_slots_left() <= 0:
        return null
    var prop := PropDoll.new()
    prop._host = host
    prop._stage = stage
    prop._kind = kind
    prop._world_h = world_h
    prop._sprite_off = sprite_off
    prop._build(kind)
    if not is_zero_approx(yaw):
        prop._model.rotation.y = yaw
    return prop

var _kind := ""
var _world_h := 52.0
var _sprite_off := Vector2.ZERO   # шаг 48: посадка на фасад стены (двери)

func _ready() -> void:
    if _stage == null:
        queue_free()
        return
    _slot = _stage.acquire_prop(self)
    if _slot < 0:
        if _model != null:
            _model.queue_free()
            _model = null
        queue_free()
        return
    var anchor: Node3D = _stage.anchor(_slot)
    anchor.add_child(_model)
    if _stage._rects_ready:
        _setup_sprite()
    else:
        _stage.rects_ready.connect(_setup_sprite)

func _exit_tree() -> void:
    if _model != null and is_instance_valid(_model):
        _model.queue_free()
        _model = null
    if _open_tween != null and _open_tween.is_valid():
        _open_tween.kill()
    if _stage != null and is_instance_valid(_stage) and _slot >= 0:
        _stage.release(_slot)
        _slot = -1

## Спрайт-окно в прямоугольник слота диорамы: реквизит стоит на нижней
## кромке региона минус поле тени (масштаб — под мировую высоту world_h).
func _setup_sprite() -> void:
    if _slot < 0 or _stage == null or not is_instance_valid(_stage):
        return
    var rect: Rect2 = _stage.slot_rect(_slot)
    if _kind == "stairs_down":
        rect.size.y += 32.0
    if rect.size.x < 2.0:
        return
    var spr := Sprite2D.new()
    spr.name = "PropSprite"
    spr.texture = _stage.texture()
    spr.region_enabled = true
    spr.region_rect = rect
    var s: float = _world_h / (MODEL_H * PX_PER_UNIT)
    spr.scale = Vector2(s, s)
    var feet_tex: float = _stage.slot_feet_y(_slot)
    var feet_local: float = (feet_tex - rect.position.y - rect.size.y * 0.5) * s
    spr.position = Vector2(0.0, (3.0 - feet_local) / maxf(scale.y, 0.01))
    spr.position += _sprite_off
    add_child(spr)
    _sprite = spr

## Дверь: открыть полотно на петлях (анимация ~0.35 с). Половину угла
## проходим быстро, вторую — с притормаживанием (визуально «тяжёлая»).
func open_door() -> void:
    if _panel == null or not is_instance_valid(_panel):
        return
    if _open_tween != null and _open_tween.is_valid():
        _open_tween.kill()
    _open_tween = _host.create_tween()
    _open_tween.tween_property(_panel, "rotation:y", 1.72, 0.34) \
            .set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Дверь: «дрогнуть» — полотно коротко качается, но НЕ открывается
## (нет ключа / попытка сквозь анимацию).
func shake_door() -> void:
    if _panel == null or not is_instance_valid(_panel):
        return
    if _open_tween != null and _open_tween.is_valid():
        _open_tween.kill()
    _open_tween = _host.create_tween()
    _open_tween.tween_property(_panel, "rotation:y", 0.1, 0.05)
    _open_tween.tween_property(_panel, "rotation:y", 0.0, 0.09)

func is_open_animating() -> bool:
    return _open_tween != null and _open_tween.is_valid() and _open_tween.is_running()

func has_sprite() -> bool:
    return _sprite != null

## Спрайт-окно реквизита (для ghost-гасаний/трясок в сцене).
func sprite_node() -> Sprite2D:
    return _sprite

# ------------------------------------------------------------- модели

func _build(kind: String) -> void:
    _model = Node3D.new()
    _model.name = "Prop_" + kind
    match kind:
        "door", "door_locked":
            _build_door(kind == "door_locked")
        "stairs_up", "stairs_down":
            _build_stairs(kind == "stairs_up")

## Камень подземелья: холодный серый с лёгким блеском.
func _stone(tint: float) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    var c := Color(0.42 * tint, 0.44 * tint, 0.47 * tint)
    m.albedo_color = c
    m.roughness = 0.92
    m.metallic = 0.02
    return m

## Дерево полотна: тёплое, матовое (достаточно светлое, чтобы читалось
## в тёмном данже — не «чёрный прямоугольник»).
func _wood(tint: float) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.52 * tint, 0.36 * tint, 0.22 * tint)
    m.roughness = 0.85
    return m

func _box(sz: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = sz
    mi.mesh = box
    mi.material_override = mat
    return mi

func _cyl(r: float, h: float, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = r
    cyl.bottom_radius = r
    cyl.height = h
    cyl.radial_segments = 10
    mi.mesh = cyl
    mi.material_override = mat
    return mi

## Дверь: рама из камня (столбы + перекладина) + полотно на петле.
## Двустворчатая имитация не нужна: полотно одно, широкое.
func _build_door(locked: bool) -> void:
    var root := _model
    var stone_m := _stone(1.0)
    var stone_d := _stone(0.8)
    # столбы рамы
    for s in [-1.0, 1.0]:
        var post := _box(Vector3(0.16, 1.95, 0.16), stone_m)
        post.position = Vector3(s * 0.52, 0.98, 0.0)
        root.add_child(post)
        var cap := _box(Vector3(0.2, 0.1, 0.2), stone_d)
        cap.position = Vector3(s * 0.52, 1.98, 0.0)
        root.add_child(cap)
    # перекладина
    var lintel := _box(Vector3(1.2, 0.18, 0.18), stone_m)
    lintel.position = Vector3(0.0, 1.98, 0.0)
    root.add_child(lintel)
    # порог
    var sill := _box(Vector3(1.2, 0.06, 0.2), stone_d)
    sill.position = Vector3(0.0, 0.03, 0.0)
    root.add_child(sill)
    # полотно на петле: шарнир — левый край (x = -0.44)
    _panel = Node3D.new()
    _panel.name = "Panel"
    _panel.position = Vector3(-0.44, 0.06, 0.0)
    root.add_child(_panel)
    var wood_m := _wood(1.0)
    var leaf := _box(Vector3(0.86, 1.78, 0.08), wood_m)
    leaf.position = Vector3(0.43, 0.89, 0.0)
    _panel.add_child(leaf)
    # доски-накладки и брусья полотна
    for i in range(3):
        var plank := _box(Vector3(0.1, 1.6, 0.02), _wood(0.85))
        plank.position = Vector3(0.16 + 0.26 * float(i), 0.89, 0.05)
        _panel.add_child(plank)
    var bar := _box(Vector3(0.74, 0.09, 0.03), _wood(0.75))
    bar.position = Vector3(0.43, 1.52, 0.06)
    _panel.add_child(bar)
    var bar2 := _box(Vector3(0.74, 0.09, 0.03), _wood(0.75))
    bar2.position = Vector3(0.43, 0.3, 0.06)
    _panel.add_child(bar2)
    # ручка (и скважина у запертой)
    var handle := _cyl(0.035, 0.5, _stone(1.25))
    handle.rotation.z = PI / 2.0
    handle.position = Vector3(0.78, 0.9, 0.09)
    _panel.add_child(handle)
    if locked:
        var keyhole_mat := StandardMaterial3D.new()
        keyhole_mat.albedo_color = Color(0.9, 0.75, 0.25)
        keyhole_mat.emission_enabled = true
        keyhole_mat.emission = Color(1.0, 0.8, 0.3)
        keyhole_mat.emission_energy_multiplier = 1.2
        var keyhole := _box(Vector3(0.06, 0.1, 0.02), keyhole_mat)
        keyhole.position = Vector3(0.74, 1.06, 0.08)
        _panel.add_child(keyhole)
        # засов снаружи
        var bolt := _box(Vector3(0.3, 0.05, 0.04), _stone(1.1))
        bolt.position = Vector3(0.3, 1.42, 0.09)
        _panel.add_child(bolt)

## Лестница: 7 ступеней настоящей геометрии, тетивы, площадка, перила.
## up=true — поднимается от нижней площадки (юг, z+) вверх (z-);
## down — опускается от верхней площадки вниз, в тёмную нишу.
func _build_stairs(up: bool) -> void:
    if not up:
        _build_stairs_down()
        return
    var root := _model
    var steps := 7
    var step_h := 0.14
    var step_d := 0.24
    var width := 1.06
    var rise: float = step_h * float(steps)
    var run: float = step_d * float(steps)
    var slope_len: float = sqrt(rise * rise + run * run)
    for s in [-1.0, 1.0]:
        var stringer := _box(Vector3(0.09, slope_len, 0.1), _stone(0.85))
        stringer.position = Vector3(s * width * 0.5, 0.5 + rise * 0.4,
                -run * 0.28)
        stringer.rotation.x = atan2(rise, run)
        root.add_child(stringer)
    for i in range(steps):
        var tint := 0.92 + 0.08 * float(i % 3)
        var step := _box(Vector3(width, step_h * 0.9, step_d * 0.92),
                _stone(tint))
        step.position = Vector3(0.0, step_h * (float(i) + 0.5),
                0.56 - step_d * float(i))
        root.add_child(step)
    var landing := _box(Vector3(width, 0.1, 0.34), _stone(1.0))
    landing.position = Vector3(0.0, rise, -0.82)
    root.add_child(landing)
    for s in [-1.0, 1.0]:
        for i in range(4):
            var post := _cyl(0.02, 0.3, _stone(1.1))
            var pk := float(i) / 3.0
            post.position = Vector3(s * (width * 0.5 + 0.02),
                    rise * pk + 0.28, 0.5 - run * pk)
            root.add_child(post)
        var rail := _box(Vector3(0.04, slope_len * 0.98, 0.05), _stone(1.15))
        rail.position = Vector3(s * (width * 0.5 + 0.02), 0.62 + rise * 0.5,
                -run * 0.28)
        rail.rotation.x = atan2(rise, run)
        root.add_child(rail)

func _build_stairs_down() -> void:
    var root := _model
    var steps := 7
    var step_h := 0.14
    var step_d := 0.24
    var width := 1.06
    var rise := step_h * float(steps)
    var run := step_d * float(steps)
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.018, 0.02, 0.03)
    dark.roughness = 1.0
    var bottom := _box(Vector3(width + 0.28, 0.12, run + 0.7), dark)
    bottom.name = "PitBottom"
    bottom.position = Vector3(0.0, -rise - 0.1, 0.22)
    root.add_child(bottom)
    var back := _box(Vector3(width + 0.2, rise, 0.1), _stone(0.25))
    back.position = Vector3(0.0, -rise * 0.5, -0.62)
    root.add_child(back)
    for s in [-1.0, 1.0]:
        var side := _box(Vector3(0.12, rise + 0.08, run + 0.5),
                _stone(0.32 if s < 0.0 else 0.22))
        side.name = "SideSupport"
        side.position = Vector3(s * (width * 0.5 + 0.07),
                -rise * 0.5, 0.18)
        root.add_child(side)
        var curb := _box(Vector3(0.16, 0.08, run + 0.55), _stone(0.65))
        curb.position = Vector3(s * (width * 0.5 + 0.07), 0.02, 0.18)
        root.add_child(curb)
    for i in range(steps):
        var k := float(i) / float(maxi(steps - 1, 1))
        var step := _box(Vector3(width, step_h * 0.9, step_d * 0.96),
                _stone(lerpf(0.9, 0.16, k)))
        step.name = "DownStep_%d" % i
        step.position = Vector3(0.0, -step_h * (float(i) + 0.5),
                -0.44 + step_d * float(i))
        root.add_child(step)
    var top := _box(Vector3(width + 0.24, 0.1, 0.34), _stone(0.9))
    top.name = "TopLanding"
    top.position = Vector3(0.0, 0.0, -0.76)
    root.add_child(top)
    var lower := _box(Vector3(width, 0.1, 0.34), _stone(0.18))
    lower.name = "BottomLanding"
    lower.position = Vector3(0.0, -rise, 1.04)
    root.add_child(lower)
    var slope_len := sqrt(rise * rise + run * run)
    for s in [-1.0, 1.0]:
        for i in range(4):
            var k := float(i) / 3.0
            var post := _box(Vector3(0.04, 0.22, 0.04), _stone(0.5))
            post.position = Vector3(s * (width * 0.5 + 0.04),
                    -rise * k + 0.11, -0.44 + run * k)
            root.add_child(post)
        var rail := _box(Vector3(0.045, slope_len, 0.045), _stone(0.65))
        rail.name = "DownRail_L" if s < 0.0 else "DownRail_R"
        rail.position = Vector3(s * (width * 0.5 + 0.04),
                -rise * 0.5 + 0.2, -0.44 + run * 0.5)
        rail.rotation.x = -atan2(rise, run)
        root.add_child(rail)
