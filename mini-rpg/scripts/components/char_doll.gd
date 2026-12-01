## CharDoll (шаг 40) — объёмная кукла персонажа для подземелий.
##
## Node2D с API, совместимым с AnimatedSprite2D (play/flip_h/scale/
## modulate/sprite_frames/stop), но РИСУЕТ настоящую 3D-модель из
## общего DollStage: тело собрано из меш-примитивов (капсулы/сферы/
## боксы/конусы) с материалами, шейдингом и тенью на полу диорамы.
## Анимации процедурные (ходьба/замах/каст/вздрагивание/падение) —
## машина состояний не нужна, логика игры не меняется. Кукла сама следит за
## собственным перемещением (поза «идёт/стоит») и плавно поворачивается
## в сторону движения/атаки.
class_name CharDoll
extends Node2D

## Высота «стандартной» модели в юнитах диорамы (текстурные пиксели:
## MODEL_H * DollStage.PX_PER_UNIT).
const MODEL_H := 1.3
## Подсказка 2D-мира: локальная высота головы куклы в пикселях (для
## глаз боссов/эффектов), пересчитывается при сборке модели.
var head_px := -24.0

# ---------------- API совместимости с AnimatedSprite2D ----------------
var _frames_store: SpriteFrames = null
var sprite_frames: SpriteFrames: set = _set_frames
var _flip_store := false
var flip_h: bool: set = _set_flip
var animation := "idle_down"
var frame := 0
var frame_progress := 0.0
var _sheet := ""

# ---------------- внутреннее состояние ----------------
var _host = null                 # сцена данжа (владелец DollStage)
var _stage: DollStage = null
var _slot := -1
var _model: Node3D = null        # корень модели в слоте диорамы
var _parts := {}                 # именованные узлы для анимации
var _arch := "humanoid"          # архетип: humanoid/beast/serpent/
                                 # horror/specter
var _anim := "idle"              # idle/walk/attack/cast/hit/die
var _anim_t := 0.0                # время в состоянии
var _phase := 0.0                 # фаза цикла ходьбы
var _yaw := 0.0                   # текущий разворот модели
var _yaw_to := 0.0                # целевой разворот
var _last_pos := Vector2.INF
var _weapon_glow: StandardMaterial3D = null
var _speed_hint := 1.0            # масштаб частоты шагов (боссам медленнее)
var _visual_frame_h := 32.0       # высота кадра листа (для масштаба)
var _aiming := false              # шаг 41: режим «смотреть за курсором» —
                                   # движение не перебивает направление взгляда
var _weapon_kind := ""            # шаг 41: визуальное оружие в руке (экип)
var _last_style: Dictionary = {}   # стиль последней сборки (для перевешивания оружия)
var _attack_speed := 1.0           # шаг 41: темп анимаций удара = темпу атак

## Шаг 41: момент АКТИВНОЙ фазы замаха (сек от начала attack) — вызывающий
## код синхронизирует нанесение урона с этим моментом анимации.
const ATTACK_ACTIVE_AT := 0.15

## Фабрика: возвращает куклу ИЛИ (нет места в диораме/нет сцены) —
## обычный AnimatedSprite2D, чтобы вызывающий код не различал ветки.
static func make_visual(host, sheet: String, frame_w: int, frame_h: int,
        mult: float, extra: Dictionary = {}) -> CanvasItem:
    var stage: DollStage = host.get("_doll_stage")
    if stage == null or stage.used_slots() >= stage.capacity():
        return null
    var doll := CharDoll.new()
    doll._host = host
    doll._stage = stage
    doll._sheet = sheet
    doll._visual_frame_h = float(frame_h)
    doll._arch_params = extra
    # масштаб: как у спрайта — множитель вызывающего кода
    doll.scale = Vector2(mult, mult)
    doll._build_model(sheet, float(frame_w), float(frame_h))
    return doll

var _arch_params := {}

# ----------------------------------------------------------------вьюпорты

func _ready() -> void:
    if _stage == null:
        queue_free()
        return
    _slot = _stage.acquire(self)
    if _slot < 0:            # место кончилось — кукле тут не место
        _model.queue_free()
        _model = null
        queue_free()
        return
    var anchor: Node3D = _stage.anchor(_slot)
    anchor.add_child(_model)
    # спрайт-окно в прямоугольник своего слота: rectы уточняются
    # автокалибровкой по реальному рендеру — ждём готовности
    if _stage._rects_ready:
        _setup_sprite()
    else:
        _stage.rects_ready.connect(_setup_sprite)
    _last_pos = global_position
    _yaw = 0.0
    _yaw_to = 0.0

## Создать спрайт-окно в слот диорамы (ноги модели — на нижней кромке
## региона минус поле тени; позиция компенсирует текущий масштаб куклы,
## чтобы ноги не «уплывали» у крупнючи боссов).
func _setup_sprite() -> void:
    if _slot < 0 or _stage == null or not is_instance_valid(_stage):
        return
    var rect: Rect2 = _stage.slot_rect(_slot)
    if rect.size.x < 2.0:
        return
    var spr := Sprite2D.new()
    spr.name = "DollSprite"
    spr.texture = _stage.texture()
    spr.region_enabled = true
    spr.region_rect = rect
    # базовый масштаб: кадр листа -> размер модели в текстуре
    var s: float = _visual_frame_h / (MODEL_H * DollStage.PX_PER_UNIT)
    spr.scale = Vector2(s, s)
    # ноги модели стоят на якоре слота: их текстурная координата известна,
    # поэтому центр спрайта подбираем так, чтобы СТОПЫ попали на node+3
    # (как у прежних спрайтов), с компенсацией масштаба куклы
    var feet_tex: float = _stage.slot_feet_y(_slot)
    var feet_local: float = (feet_tex - rect.position.y - rect.size.y * 0.5) * s
    spr.position = Vector2(0.0, (3.0 - feet_local) / maxf(scale.y, 0.01))
    add_child(spr)

func _exit_tree() -> void:
    if _model != null and is_instance_valid(_model):
        _model.queue_free()
        _model = null
    if _stage != null and is_instance_valid(_stage) and _slot >= 0:
        _stage.release(_slot)
        _slot = -1

func _process(delta: float) -> void:
    if _model == null or not is_instance_valid(_model):
        return
    # шаг 41: темп анимации удара согласован с темпом атаки (кулдауном):
    # базовый замах 0.5 сек; быстрые серии — пропорционально быстрее
    var rate := 1.0
    if _anim == "attack" or _anim == "shoot" or _anim == "cast":
        rate = _attack_speed
    _anim_t += delta * rate
    # авто-поза: перемещение самой куклы = движение персонажа
    if _last_pos.is_finite():
        var step := global_position - _last_pos
        if step.length() > 0.4:
            _last_pos = global_position
            if _anim == "idle":
                _set_anim("walk")
            # шаг 41: в режиме прицеливания взгляд держится за курсором —
            # WASD не перебивает направление (герой может идти спиной/боком)
            if not _aiming:
                _yaw_to = _yaw_for_dir(step)
            _phase += delta * 9.0 * _speed_hint
        else:
            _last_pos = global_position
            if _anim == "walk":
                _set_anim("idle")
    _advance_facing(delta)
    _pose(delta)

# ------------------------------------------------------------- API куклы

## Повернуться лицом к точке мира (атака/каст в цель).
func face_to(world_point: Vector2) -> void:
    var dir := world_point - global_position
    if dir.length() > 4.0:      # мёртвая зона: у самого центра не дёргаемся
        _yaw_to = _yaw_for_dir(dir)

## Сыграть атаку (замах) — возвращается к ходьбе/покою сама.
func attack() -> void:
    _set_anim("attack")
    _anim_t = 0.0

## Шаг 41: выстрел/бросок снаряда — ВЫБРОС руки с оружием вперёд
## (отличается от замаха меча и от каста магии).
func shoot() -> void:
    _set_anim("shoot")
    _anim_t = 0.0

## Шаг 41: режим «взгляд за курсором» — движение не перебивает направление.
func set_aiming(on: bool) -> void:
    _aiming = on

## Шаг 41: показываемое в руке оружие (класс из Game.strike_weapon_class).
## "none"/"" — кулаки: модели оружия нет. Модель оружия перевешивается
## на руку с сохранением всех характеристик предмета (визуал только).
func equip_weapon(kind: String) -> void:
    var k := kind if kind != "" else "none"
    if k == _weapon_kind:
        return
    _weapon_kind = k
    _rebuild_weapon()

## Шаг 41: темп анимаций удара = фактическому темпу атак (кулдауну).
func set_attack_rate(cooldown: float) -> void:
    _attack_speed = clampf(0.5 / maxf(cooldown, 0.05), 0.8, 2.2)

## Текущий класс показываемого оружия.
func weapon_kind() -> String:
    return _weapon_kind

func _rebuild_weapon() -> void:
    var arm_r: Node3D = _parts.get("arm_r")
    if arm_r == null or not is_instance_valid(arm_r):
        return                       # звери/horror без рук — оружие не крепится
    if _parts.has("weapon_holder"):
        var old: Node3D = _parts["weapon_holder"]
        _parts.erase("weapon_holder")
        _weapon_glow = null
        if old != null and is_instance_valid(old):
            old.queue_free()
    if _weapon_kind == "" or _weapon_kind == "none":
        return
    var accent: Color = _last_style.get("accent", Color(0.8, 0.25, 0.2))
    _attach_weapon(arm_r, _weapon_kind, accent)

## Смещение точки срабатывания снаряда/магии относительно узла куклы
## (примерно кисть руки с оружием) — в мировых пикселях 2D-сцены.
func muzzle_offset() -> Vector2:
    return Vector2(0.0, -13.0)

## Каст заклинания — руки вверх, качание.
func cast() -> void:
    _set_anim("cast")
    _anim_t = 0.0

## Вздрагивание от попадания.
func flinch() -> void:
    _set_anim("hit")
    _anim_t = 0.0

## Смерть: модель заваливается и остаётся лежать (серый оттенок
## выставляет вызывающий код через modulate).
func die() -> void:
    _set_anim("die")
    _anim_t = 0.0

## Смена листа-образа (оборотень и т.п.) — пересборка модели куклы.
func restyle(sheet_path: String) -> void:
    if sheet_path == _sheet:
        return
    var old_parent: Node3D = null
    if _model != null and is_instance_valid(_model):
        old_parent = _model.get_parent()
        _model.queue_free()
    _sheet = sheet_path
    _build_model(sheet_path, 24.0, _visual_frame_h)
    if old_parent != null:
        old_parent.add_child(_model)

func is_doll() -> bool:
    return true

func _set_anim(a: String) -> void:
    if _anim == "die" and a != "die":
        return    # мёртвые не оживают
    if a != _anim:
        _anim = a
        _anim_t = 0.0

# --------------------------------------------------- API AnimatedSprite2D

func play(anim_name: String) -> void:
    animation = anim_name
    match anim_name:
        "walk_down", "walk_side", "walk_up":
            if _anim == "idle":
                _set_anim("walk")
        "attack", "attack_down", "attack_side":
            attack()
        "shoot", "fire", "throw", "bolt":
            shoot()
        "cast", "spell":
            cast()
        "hit", "hurt":
            flinch()
        "die", "death", "dead":
            die()
        _:
            if _anim == "walk":
                _set_anim("idle")

func stop() -> void:
    pass    # у 3D-куклы нет кадров — поза остаётся

func pause() -> void:
    pass

func is_playing() -> bool:
    return true

func _set_frames(frames: SpriteFrames) -> void:
    _frames_store = frames
    if frames == null:
        return
    # совместимость: по кадрам листа восстанавливаем стиль модели
    # (так «смена листа» оборотня пересобирает куклу)
    for anim in frames.get_animation_names():
        var tex: Texture2D = frames.get_frame_texture(anim, 0)
        if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
            var path := String((tex as AtlasTexture).atlas.resource_path)
            if path != _sheet and not path.is_empty():
                restyle(path)
                return

func _set_flip(v: bool) -> void:
    _flip_store = v    # разворот 3D-модели управляется движением

func set_speed_hint(s: float) -> void:
    _speed_hint = clampf(s, 0.4, 2.0)

# ------------------------------------------------------------- развороты

## Направлению на экране — угол разворота модели в диораме.
## Модель построена лицом к +Z слота (yaw=0 — смотрит «вниз экрана",
## к камере); поворот на yaw ведёт лицо в сторону экранные dx/dy.
func _yaw_for_dir(dir: Vector2) -> float:
    if dir.length() < 0.001:
        return _yaw
    return atan2(dir.x, dir.y)

func _advance_facing(delta: float) -> void:
    var diff := _yaw_to - _yaw
    while diff > PI:
        diff -= TAU
    while diff < -PI:
        diff += TAU
    var rate: float = 10.0 * delta
    if _anim == "attack":
        rate = 22.0 * delta
    _yaw += clampf(diff, -rate, rate)
    _model.rotation.y = _yaw

# ------------------------------------------------------------- позы

func _pose(delta: float) -> void:
    match _arch:
        "humanoid":
            _pose_humanoid()
        "beast":
            _pose_beast()
        "serpent":
            _pose_serpent()
        "horror":
            _pose_horror()
        "specter":
            _pose_specter()

func _pose_humanoid() -> void:
    var t := _anim_t
    var torso: Node3D = _parts.get("torso")
    var head: Node3D = _parts.get("head")
    var arm_l: Node3D = _parts.get("arm_l")
    var arm_r: Node3D = _parts.get("arm_r")
    var leg_l: Node3D = _parts.get("leg_l")
    var leg_r: Node3D = _parts.get("leg_r")
    var hips: Node3D = _parts.get("hips")
    var root: Node3D = _model
    if root == null:
        return
    match _anim:
        "idle":
            var s := sin(t * 2.1)
            root.position.y = absf(sin(t * 1.05)) * 0.015
            if arm_l != null:
                arm_l.rotation.x = sin(t * 2.1) * 0.07
                arm_l.rotation.z = 0.10 + sin(t * 1.3) * 0.03
            if arm_r != null:
                arm_r.rotation.x = -sin(t * 2.1) * 0.07
                arm_r.rotation.z = -0.10 - sin(t * 1.1) * 0.03
            if torso != null:
                torso.rotation.x = sin(t * 1.05) * 0.02
        "walk":
            var ph := _phase
            root.position.y = absf(sin(ph)) * 0.03
            if leg_l != null:
                leg_l.rotation.x = sin(ph) * 0.55
            if leg_r != null:
                leg_r.rotation.x = sin(ph + PI) * 0.55
            if arm_l != null:
                arm_l.rotation.x = sin(ph + PI) * 0.45
                arm_l.rotation.z = 0.08
            if arm_r != null:
                arm_r.rotation.x = sin(ph) * 0.45
                arm_r.rotation.z = -0.08
            if torso != null:
                torso.rotation.x = 0.08 + absf(sin(ph)) * 0.02
        "attack":
            # замах (0-0.12) -> удар (0.12-0.22) -> возврат
            var k := 0.0
            if t < 0.12:
                k = -(t / 0.12) * 0.9
            elif t < 0.24:
                k = -0.9 + ((t - 0.12) / 0.12) * 2.1
            else:
                k = 1.2 * maxf(0.0, 1.0 - (t - 0.24) / 0.2)
            if arm_r != null:
                arm_r.rotation.x = k
                arm_r.rotation.z = -0.15
            if torso != null:
                torso.rotation.x = clampf(k, -0.4, 0.5) * 0.35
            root.position.y = clampf(k, 0.0, 0.6) * 0.03
            if t > 0.5:
                _set_anim("idle")
        "shoot":
            # шаг 41: выстрел/бросок — оружие ВЫБРАСЫВАЕТСЯ вперёд на уровень
            # цели (рука горизонтально вперёд), с коротким отводом назад и
            # лёгкой отдачей; отличается от замаха меча и от каста магии
            var k2 := 0.0
            if t < 0.08:
                k2 = (t / 0.08) * 0.5
            elif t < 0.16:
                k2 = 0.5 - ((t - 0.08) / 0.08) * 2.0
            else:
                k2 = -1.5 * maxf(0.0, 1.0 - (t - 0.16) / 0.22)
            if arm_r != null:
                arm_r.rotation.x = clampf(k2, -1.6, 0.6)
                arm_r.rotation.z = -0.06
            if arm_l != null:
                arm_l.rotation.x = clampf(k2, -1.2, 0.4) * 0.25
            if torso != null:
                torso.rotation.x = clampf(-k2, -0.35, 0.35) * 0.22
            if _weapon_glow != null:
                _weapon_glow.emission_energy_multiplier = 1.0 \
                        + maxf(0.0, -k2) * 1.6
            if t > 0.42:
                if _weapon_glow != null:
                    _weapon_glow.emission_energy_multiplier = 1.0
                _set_anim("idle")
        "cast":
            var raise_t := minf(1.0, t / 0.2)
            if arm_l != null:
                arm_l.rotation.x = -1.2 * raise_t
            if arm_r != null:
                arm_r.rotation.x = -1.35 * raise_t
            if _weapon_glow != null:
                _weapon_glow.emission_energy_multiplier = \
                        1.0 + sin(t * 9.0) * 0.9 + raise_t
            if torso != null:
                torso.rotation.x = -0.06
            if t > 0.55:
                if _weapon_glow != null:
                    _weapon_glow.emission_energy_multiplier = 1.0
                _set_anim("idle")
        "hit":
            if torso != null:
                torso.rotation.x = -0.16 * maxf(0.0, 1.0 - t / 0.18)
            root.position.z = -0.06 * maxf(0.0, 1.0 - t / 0.18)
            if t > 0.25:
                _set_anim("idle")
        "die":
            var d := minf(1.0, t / 0.45)
            root.rotation.x = -d * PI * 0.5
            root.position.y = -d * 0.06
            if head != null:
                head.rotation.z = d * 0.5

func _pose_beast() -> void:
    var t := _anim_t
    var root: Node3D = _model
    var legs: Array = _parts.get("legs", [])
    match _anim:
        "idle":
            root.position.y = sin(t * 2.4) * 0.01
            _wiggle_legs(t * 2.0, 0.12)
        "walk":
            var ph := _phase
            root.position.y = absf(sin(ph * 1.5)) * 0.02
            root.rotation.z = sin(ph * 0.75) * 0.03
            for i in range(legs.size()):
                var l: Node3D = legs[i]
                if l != null:
                    l.rotation.x = sin(ph + float(i) * PI * 0.5) * 0.35
        "attack":
            root.position.z = 0.25 * maxf(0.0, sin(t / 0.25 * PI))
            root.position.y = 0.1 * maxf(0.0, sin(t / 0.25 * PI))
            if t > 0.5:
                _set_anim("idle")
        "hit":
            root.position.z = -0.1 * maxf(0.0, 1.0 - t / 0.2)
            if t > 0.25:
                _set_anim("idle")
        "die":
            var d := minf(1.0, t / 0.5)
            root.rotation.x = -d * PI * 0.5
            root.position.y = -d * 0.05
        "cast":
            _set_anim("idle")

func _pose_serpent() -> void:
    var t := _anim_t
    var segs: Array = _parts.get("segs", [])
    var head: Node3D = _parts.get("head")
    var amp := 0.06 if _anim == "walk" else 0.02
    var speed := 5.0 if _anim == "walk" else 1.6
    for i in range(segs.size()):
        var s: Node3D = segs[i]
        if s != null:
            s.position.x = sin(t * speed - float(i) * 0.9) * amp
            s.position.y = absf(cos(t * speed - float(i) * 0.7)) * amp * 0.5
    if head != null:
        head.position.y = 0.02 + absf(sin(t * speed)) * 0.03
    if _anim == "die":
        var d := minf(1.0, t / 0.5)
        _model.rotation.x = -d * PI * 0.35
        _model.position.y = -d * 0.08
    elif _anim == "hit":
        _model.position.z = -0.08 * maxf(0.0, 1.0 - t / 0.2)
        if t > 0.25:
            _set_anim("idle")
    elif _anim == "attack":
        if head != null:
            head.position.z = 0.3 * maxf(0.0, sin(t / 0.3 * PI))
        if t > 0.5:
            _set_anim("idle")

func _pose_horror() -> void:
    var t := _anim_t
    var body: Node3D = _parts.get("body")
    var eyes: Array = _parts.get("eyes", [])
    var tent: Array = _parts.get("tentacles", [])
    if body != null:
        var pulse := 1.0 + sin(t * (2.4 if _anim == "walk" else 1.2)) * 0.05
        body.scale = Vector3(pulse, 1.0 / pulse * pulse, pulse)
        body.position.y = sin(t * 1.8) * 0.015 + \
                (0.04 if _anim == "walk" else 0.0)
    for i in range(tent.size()):
        var s: Node3D = tent[i]
        if s != null:
            s.rotation.x = sin(t * 2.2 + float(i) * 1.7) * 0.4
            s.rotation.y = cos(t * 1.6 + float(i)) * 0.3
    for i in range(eyes.size()):
        var e: Node3D = eyes[i]
        if e != null:
            e.scale = Vector3.ONE * (1.0 + sin(t * 5.0 + float(i)) * 0.15)
    if _anim == "die":
        var d := minf(1.0, t / 0.6)
        _model.scale = Vector3(1.0 - d * 0.35, 1.0 - d * 0.55, 1.0 - d * 0.35)
        _model.position.y = -d * 0.1
    elif _anim == "hit":
        _model.position.z = -0.1 * maxf(0.0, 1.0 - t / 0.2)
        if t > 0.3:
            _set_anim("idle")
    elif _anim == "attack":
        if body != null:
            body.position.z = 0.25 * maxf(0.0, sin(t / 0.3 * PI))
        if t > 0.5:
            _set_anim("idle")

func _pose_specter() -> void:
    var t := _anim_t
    var root: Node3D = _model
    var arm_l: Node3D = _parts.get("arm_l")
    var arm_r: Node3D = _parts.get("arm_r")
    var wobble := 0.08 if _anim == "walk" else 0.045
    root.position.y = 0.12 + sin(t * 1.9) * wobble
    root.rotation.z = sin(t * 0.9) * 0.05
    if arm_l != null:
        arm_l.rotation.x = sin(t * 2.0) * 0.12 - 0.3
    if arm_r != null:
        arm_r.rotation.x = -sin(t * 2.0) * 0.12 - 0.3
    if _anim == "cast":
        if arm_l != null:
            arm_l.rotation.x = -1.3
        if arm_r != null:
            arm_r.rotation.x = -1.5
        if t > 0.55:
            _set_anim("idle")
    elif _anim == "hit":
        root.position.z = -0.1 * maxf(0.0, 1.0 - t / 0.2)
        if t > 0.25:
            _set_anim("idle")
    elif _anim == "attack":
        if arm_r != null:
            arm_r.rotation.x = -1.5 * maxf(0.0, sin(t / 0.3 * PI))
        if t > 0.5:
            _set_anim("idle")
    elif _anim == "die":
        var d := minf(1.0, t / 0.5)
        root.position.y = 0.12 - d * 0.2
        root.rotation.x = -d * 0.8

func _wiggle_legs(t: float, amp: float) -> void:
    var legs: Array = _parts.get("legs", [])
    for i in range(legs.size()):
        var l: Node3D = legs[i]
        if l != null:
            l.rotation.x = sin(t + float(i)) * amp

# ------------------------------------------------------------- модели

func _build_model(sheet: String, frame_w: float, frame_h: float) -> void:
    var base := sheet.get_file().get_basename()
    var style: Dictionary = STYLE_BY_SHEET.get(base, {})
    if style.is_empty():
        style = {"skin": Color(0.55, 0.55, 0.6),
                "cloth": Color(0.4, 0.4, 0.45)}
    # элита: массивнее и глаза злее
    if bool(_arch_params.get("elite", false)):
        style = style.duplicate()
        style["bulk"] = float(style.get("bulk", 1.0)) + 0.18
    _arch = String(style.get("arch", "humanoid"))
    _last_style = style
    _model = Node3D.new()
    _model.name = "Model_" + base
    match _arch:
        "beast":
            _build_beast(style)
        "serpent":
            _build_serpent(style)
        "horror":
            _build_horror(style)
        "specter":
            _build_specter(style)
        _:
            _build_humanoid(style)
    head_px = -float(style.get("head_h", 26.0)) * \
            (_visual_frame_h / 32.0)
    # шаг 41: после пересборки (оборотень) — вернуть экипированное оружие:
    # стиль модели меняется, а оружие в руках — от текущего экипа героя
    if _weapon_kind != "" and _weapon_kind != "none" \
            and _parts.has("arm_r"):
        _attach_weapon(_parts["arm_r"], _weapon_kind,
                style.get("accent", Color(0.8, 0.25, 0.2)))

## Пропорции (в юнитах, рост модели ~MODEL_H):
##   hips 0.42 | торс 0.55 | голова 0.33 в диаметре
func _build_humanoid(p: Dictionary) -> void:
    var skin: Color = p.get("skin", Color(0.78, 0.62, 0.52))
    var cloth: Color = p.get("cloth", Color(0.45, 0.45, 0.5))
    var accent: Color = p.get("accent", Color(0.8, 0.25, 0.2))
    var bulk: float = float(p.get("bulk", 1.0))

    var root := _model
    var hips := Node3D.new()
    hips.name = "Hips"
    hips.position = Vector3(0.0, 0.55, 0.0)
    root.add_child(hips)
    _parts["hips"] = hips

    var torso := Node3D.new()
    torso.name = "Torso"
    torso.position = Vector3(0.0, 0.28, 0.0)
    hips.add_child(torso)
    _parts["torso"] = torso

    var chest := _prim_box(Vector3(0.26 * bulk, 0.34, 0.16 * bulk),
            _mat(cloth))
    chest.position = Vector3(0.0, 0.05, 0.0)
    torso.add_child(chest)

    var belt := _prim_box(Vector3(0.24 * bulk, 0.08, 0.14 * bulk),
            _mat(dark(cloth, 0.6)))
    belt.position = Vector3(0.0, -0.16, 0.0)
    torso.add_child(belt)

    # роба/юбка (колдуны): ноги скрыты конусом — шаги читаются по качанию
    if bool(p.get("robe", false)):
        var skirt := _prim_cone(0.24, 0.5, _mat(dark(cloth, 0.75)))
        skirt.position = Vector3(0.0, -0.28, 0.0)
        torso.add_child(skirt)

    var head := Node3D.new()
    head.name = "Head"
    head.position = Vector3(0.0, 0.34, 0.0)
    torso.add_child(head)
    _parts["head"] = head

    var skull := _prim_sphere(0.105, _mat(skin))
    head.add_child(skull)
    if bool(p.get("hood", false)):
        var hood := _prim_cone(0.13, 0.22, _mat(dark(cloth, 0.85)))
        hood.position = Vector3(0.0, 0.04, -0.02)
        head.add_child(hood)
    elif bool(p.get("helm", false)):
        var helm := _prim_box(Vector3(0.2, 0.14, 0.2), _mat(accent))
        helm.position = Vector3(0.0, 0.05, 0.0)
        head.add_child(helm)
    if bool(p.get("hat", false)):
        var brim := _prim_cyl(0.16, 0.02, _mat(dark(cloth, 0.7)))
        brim.position = Vector3(0.0, 0.1, 0.0)
        head.add_child(brim)
        var cap := _prim_cone(0.12, 0.24, _mat(dark(cloth, 0.7)))
        cap.position = Vector3(0.0, 0.2, 0.0)
        head.add_child(cap)

    # глаза: светящиеся точки — читаемость «лица» и цветовой акцент
    for side in [-1.0, 1.0]:
        var eye := _prim_sphere(0.02, _mat_em(p.get("eyes",
                Color(1.0, 0.9, 0.5))))
        eye.position = Vector3(side * 0.035, 0.02, 0.09)
        head.add_child(eye)

    # рога демонов
    if bool(p.get("horns", false)):
        for side in [-1.0, 1.0]:
            var horn := _prim_cone(0.035, 0.16,
                    _mat(dark(skin, 0.5)))
            horn.position = Vector3(side * 0.07, 0.1, 0.0)
            horn.rotation.z = -side * 0.5
            head.add_child(horn)
    # наплечники: читаемый силуэт «воина в железе»
    if bool(p.get("pauldrons", false)):
        for side in [-1.0, 1.0]:
            var pd := _prim_sphere(0.085, _mat_metal(accent))
            pd.position = Vector3(side * 0.16 * bulk, 0.2, 0.0)
            torso.add_child(pd)

    # руки: шарниры в плечах
    var arm_l := Node3D.new()
    arm_l.position = Vector3(-0.15 * bulk, 0.16, 0.0)
    torso.add_child(arm_l)
    _parts["arm_l"] = arm_l
    _limb(arm_l, 0.26, skin, cloth, bool(p.get("sleeves", true)))

    var arm_r := Node3D.new()
    arm_r.position = Vector3(0.15 * bulk, 0.16, 0.0)
    torso.add_child(arm_r)
    _parts["arm_r"] = arm_r
    _limb(arm_r, 0.26, skin, cloth, bool(p.get("sleeves", true)))

    # ноги: шарниры в бёдрах (у роб loosen скрыты под конусом)
    var leg_l := Node3D.new()
    leg_l.position = Vector3(-0.09, -0.05, 0.0)
    hips.add_child(leg_l)
    _parts["leg_l"] = leg_l
    _limb(leg_l, 0.5, dark(skin, 0.9), dark(cloth, 0.5), false)

    var leg_r := Node3D.new()
    leg_r.position = Vector3(0.09, -0.05, 0.0)
    hips.add_child(leg_r)
    _parts["leg_r"] = leg_r
    _limb(leg_r, 0.5, dark(skin, 0.9), dark(cloth, 0.5), false)

    # оружие в правой кисти
    var weapon := String(p.get("weapon", ""))
    if weapon != "" and _parts.has("arm_r"):
        _attach_weapon(arm_r, weapon, accent)

    if bool(p.get("wings", false)):
        _attach_wings(torso, p.get("wing_color",
                Color(0.25, 0.2, 0.35)))

func _limb(pivot: Node3D, len: float, skin: Color, cloth: Color,
        sleeves: bool) -> void:
    var seg := _prim_capsule(0.045, len * 0.7,
                _mat(cloth if sleeves else skin))
    seg.position = Vector3(0.0, -len * 0.5, 0.0)
    pivot.add_child(seg)
    var hand := _prim_sphere(0.05, _mat(skin))
    hand.position = Vector3(0.0, -len, 0.0)
    pivot.add_child(hand)

func _mat_blade() -> StandardMaterial3D:
    # шаг 41: клинок со лёгкой подсветкой — читается в темноте данжа
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.92, 0.94, 1.0)
    m.metallic = 0.7
    m.roughness = 0.3
    m.emission_enabled = true
    m.emission = Color(0.50, 0.55, 0.68)
    m.emission_energy_multiplier = 1.3
    return m

func _attach_weapon(arm_r: Node3D, weapon: String, accent: Color) -> void:
    var holder := Node3D.new()
    holder.name = "WeaponHolder"
    # шаг 41: оружие вынесено ВПЕРЁД и ВВЕРХ от кисти — крупные читаемые
    # пропорции (~0.6 роста персонажа, как в экшн-РПГ спрайтах), чтобы
    # экипированное оружие было видно и отличимо на модели
    holder.position = Vector3(0.0, -0.20, 0.18)
    arm_r.add_child(holder)
    _parts["weapon_holder"] = holder    # шаг 41: снимается equip_weapon("none")
    match weapon:
        "sword":
            # шаг 41: клинок КРУГЛОГО сечения (цилиндр + конус-остриё) —
            # читается с любого ракурса разворота куклы (плоский бокс
            # ребром «исчезал»), плюс лёгкая подсветка против темноты
            var blade := _prim_cyl(0.062, 0.62, _mat_blade())
            blade.position = Vector3(0.0, 0.34, 0.0)
            holder.add_child(blade)
            var tip := _prim_cone(0.062, 0.24, _mat_blade())
            tip.position = Vector3(0.0, 0.77, 0.0)
            holder.add_child(tip)
            var guard := _prim_box(Vector3(0.30, 0.06, 0.09),
                    _mat_metal(accent))
            guard.position = Vector3(0.0, 0.05, 0.0)
            holder.add_child(guard)
            var pommel := _prim_sphere(0.055, _mat_metal(accent))
            pommel.position = Vector3(0.0, -0.05, 0.0)
            holder.add_child(pommel)
        "axe":
            var handle := _prim_cyl(0.035, 0.66, _mat(
                    Color(0.45, 0.32, 0.2)))
            handle.position = Vector3(0.0, 0.27, 0.0)
            holder.add_child(handle)
            # шаг 41: голова топора — толстая (глубина 0.09): читается и
            # в профиль, и анфас
            var headw := _prim_box(Vector3(0.30, 0.24, 0.09),
                    _mat_metal(Color(0.78, 0.8, 0.88)))
            headw.position = Vector3(0.14, 0.52, 0.0)
            holder.add_child(headw)
        "staff":
            # шаг 41: посох ДИАГОНАЛЬНЫЙ (опирается вперёд-в сторону) —
            # длиннее в кадре и не вылезает за верх слота
            var stick := _prim_cyl(0.03, 1.0, _mat(
                    Color(0.4, 0.3, 0.22)))
            stick.position = Vector3(0.0, 0.36, 0.0)
            holder.add_child(stick)
            holder.rotation.z = -0.5
            var orb := _prim_sphere(0.09,
                    _mat_em(accent.lightened(0.35)))
            orb.position = Vector3(0.0, 0.5, 0.0)   # вершина древка
            stick.add_child(orb)
            _weapon_glow = orb.get_active_material(0) \
                    as StandardMaterial3D
        "dagger":
            var blade := _prim_cyl(0.03, 0.3, _mat_blade())
            blade.position = Vector3(0.0, 0.17, 0.0)
            holder.add_child(blade)
        "claws":
            for i in range(3):
                var claw := _prim_cone(0.015, 0.14,
                        _mat(Color(0.85, 0.85, 0.9)))
                claw.position = Vector3(-0.04 + 0.04 * i, -0.08, 0.06)
                claw.rotation.x = 0.6
                holder.add_child(claw)
        "book":
            var tome := _prim_box(Vector3(0.16, 0.04, 0.2),
                    _mat(dark(accent, 0.8)))
            tome.position = Vector3(0.0, -0.02, 0.1)
            holder.add_child(tome)

func _attach_wings(torso: Node3D, color: Color) -> void:
    var mat := _mat(color)
    for side in [-1.0, 1.0]:
        var wing := Node3D.new()
        wing.position = Vector3(side * 0.13, 0.1, -0.08)
        wing.rotation.y = side * -0.5
        wing.rotation.z = side * 0.28
        torso.add_child(wing)
        var membrane := _prim_box(Vector3(0.34, 0.26, 0.045), mat)
        membrane.position = Vector3(side * 0.17, 0.02, 0.0)
        wing.add_child(membrane)
        # «пальцы» крыла: рёбра жёсткости читают форму крыла
        for j in range(3):
            var rib := _prim_box(Vector3(0.02, 0.3, 0.02),
                    _mat(dark(color, 1.4)))
            rib.position = Vector3(side * (0.08 + 0.12 * j), 0.04, 0.026)
            wing.add_child(rib)
        if not _parts.has("wings"):
            _parts["wings"] = []
        (_parts["wings"] as Array).append(wing)

func _build_beast(p: Dictionary) -> void:
    var body_col: Color = p.get("skin", Color(0.32, 0.3, 0.36))
    var root := _model
    var body := _prim_sphere(0.3, _mat(body_col))
    body.scale = Vector3(1.15, 0.8, 1.35)
    body.position = Vector3(0.0, 0.34, 0.0)
    root.add_child(body)
    _parts["body"] = body

    var head := _prim_sphere(0.16, _mat(dark(body_col, 1.15)))
    head.position = Vector3(0.0, 0.36, 0.34)
    root.add_child(head)
    _parts["head"] = head

    var eye_col: Color = p.get("eyes", Color(1.0, 0.3, 0.2))
    var n_eyes := int(p.get("eye_count", 4))
    for i in range(n_eyes):
        var eye := _prim_sphere(0.024, _mat_em(eye_col))
        eye.position = Vector3(-0.09 + 0.06 * (i % 3), 0.4,
                0.42 + 0.04 * (i / 3.0))
        root.add_child(eye)

    var legs := []
    for side in [-1.0, 1.0]:
        for i in range(3):
            var leg := Node3D.new()
            leg.position = Vector3(side * 0.28, 0.18,
                    -0.22 + 0.2 * i)
            root.add_child(leg)
            var seg := _prim_capsule(0.03, 0.2, _mat(
                    dark(body_col, 0.7)))
            seg.position = Vector3(0.0, -0.1, 0.0)
            leg.add_child(seg)
            var foot := _prim_sphere(0.03, _mat(dark(body_col, 0.5)))
            foot.position = Vector3(0.0, -0.2, 0.0)
            leg.add_child(foot)
            legs.append(leg)
    _parts["legs"] = legs

func _build_serpent(p: Dictionary) -> void:
    var skin: Color = p.get("skin", Color(0.4, 0.55, 0.3))
    var root := _model
    var segs := []
    var seg_n := 8
    for i in range(seg_n):
        var r := 0.11 - 0.01 * float(i)
        var s := _prim_sphere(r, _mat(skin if i % 2 == 0
                else dark(skin, 0.8)))
        s.position = Vector3(0.0, 0.1 + 0.015 * sin(float(i)) * 0.5,
                -0.14 * float(i))
        root.add_child(s)
        segs.append(s)
    _parts["segs"] = segs

    var head := Node3D.new()
    head.position = Vector3(0.0, 0.12, 0.28)
    root.add_child(head)
    _parts["head"] = head
    var skull := _prim_sphere(0.12, _mat(dark(skin, 1.2)))
    skull.scale = Vector3(1.0, 0.8, 1.3)
    head.add_child(skull)
    for side in [-1.0, 1.0]:
        var eye := _prim_sphere(0.03, _mat_em(p.get("eyes",
                Color(0.9, 0.8, 0.3))))
        eye.position = Vector3(side * 0.07, 0.05, 0.09)
        head.add_child(eye)

func _build_horror(p: Dictionary) -> void:
    var skin: Color = p.get("skin", Color(0.3, 0.32, 0.3))
    var root := _model
    var body := _prim_sphere(0.34, _mat(skin))
    body.scale = Vector3(1.1, 0.95, 0.95)
    body.position = Vector3(0.0, 0.42, 0.0)
    root.add_child(body)
    _parts["body"] = body

    var eyes := []
    var eye_col: Color = p.get("eyes", Color(0.5, 1.0, 0.6))
    var n_eyes := int(p.get("eye_count", 3))
    for i in range(n_eyes):
        var eye := _prim_sphere(0.05, _mat_em(eye_col))
        eye.position = Vector3(-0.14 + 0.14 * (i % 3),
                0.5 + 0.1 * (i / 3.0), 0.3 - 0.05 * (i % 2))
        root.add_child(eye)
        eyes.append(eye)
    _parts["eyes"] = eyes

    var tent := []
    var n_tent := int(p.get("tentacles", 5))
    for i in range(n_tent):
        var seg_root := Node3D.new()
        var ang := TAU * float(i) / float(n_tent)
        seg_root.position = Vector3(cos(ang) * 0.26, 0.2,
                sin(ang) * 0.2)
        root.add_child(seg_root)
        for j in range(3):
            var s := _prim_sphere(0.07 - 0.015 * float(j),
                    _mat(dark(skin, 0.75)))
            s.position = Vector3(0.0, 0.14 * float(j), 0.0)
            seg_root.add_child(s)
        tent.append(seg_root)
    _parts["tentacles"] = tent

func _build_specter(p: Dictionary) -> void:
    var cloth: Color = p.get("cloth", Color(0.4, 0.42, 0.5))
    var root := _model
    var robe := _prim_cone(0.26, 0.7, _mat(cloth))
    robe.position = Vector3(0.0, 0.36, 0.0)
    root.add_child(robe)
    _parts["torso"] = robe

    var head := Node3D.new()
    head.position = Vector3(0.0, 0.78, 0.0)
    root.add_child(head)
    _parts["head"] = head
    var skull := _prim_sphere(0.1, _mat(dark(cloth, 1.6)))
    head.add_child(skull)
    for side in [-1.0, 1.0]:
        var eye := _prim_sphere(0.022, _mat_em(p.get("eyes",
                Color(0.4, 0.9, 1.0))))
        eye.position = Vector3(side * 0.03, 0.0, 0.085)
        head.add_child(eye)

    var arm_l := Node3D.new()
    arm_l.position = Vector3(-0.16, 0.5, 0.0)
    root.add_child(arm_l)
    _parts["arm_l"] = arm_l
    _limb(arm_l, 0.22, cloth, cloth, true)
    var arm_r := Node3D.new()
    arm_r.position = Vector3(0.16, 0.5, 0.0)
    root.add_child(arm_r)
    _parts["arm_r"] = arm_r
    _limb(arm_r, 0.22, cloth, cloth, true)

    # wisps-хвосты вместо ног
    for i in range(4):
        var wisp := _prim_sphere(0.05, _mat(dark(cloth, 0.6)))
        wisp.position = Vector3(-0.12 + 0.08 * i, 0.05,
                0.04 * (i % 2))
        root.add_child(wisp)

# ------------------------------------------------------- меш-примитивы

func _prim_box(sz: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = sz
    mi.mesh = box
    mi.material_override = mat
    return mi

func _prim_sphere(r: float, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var sph := SphereMesh.new()
    sph.radius = r
    sph.height = r * 2.0
    sph.radial_segments = 10
    sph.rings = 8
    mi.mesh = sph
    mi.material_override = mat
    return mi

func _prim_capsule(r: float, h: float, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var cap := CapsuleMesh.new()
    cap.radius = r
    cap.height = maxf(h, r * 2.0)
    cap.radial_segments = 10
    cap.rings = 4
    mi.mesh = cap
    mi.material_override = mat
    return mi

func _prim_cone(r: float, h: float, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = r
    cone.height = h
    cone.radial_segments = 10
    mi.mesh = cone
    mi.material_override = mat
    return mi

func _prim_cyl(r: float, h: float, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var cyl := CylinderMesh.new()
    cyl.top_radius = r
    cyl.bottom_radius = r
    cyl.height = h
    cyl.radial_segments = 10
    mi.mesh = cyl
    mi.material_override = mat
    return mi

func _mat_metal(albedo: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = albedo
    m.metallic = 0.75
    m.roughness = 0.35
    return m

func _mat(albedo: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = albedo
    m.roughness = 0.85
    m.metallic = 0.0
    return m

func _mat_em(col: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.1, 0.1, 0.12)
    m.emission_enabled = true
    m.emission = Color(col.r, col.g, col.b, 1.0)
    m.emission_energy_multiplier = 2.2
    return m

func dark(c: Color, k: float) -> Color:
    return Color(c.r * k, c.g * k, c.b * k, c.a)

# ------------------------------------------------------------- стили

## Палитры персонажей: узнаваемость силуэта и цветовые акценты
## (по базовому имени листа спрайта).
const STYLE_BY_SHEET := {
    # герои
    "warrior": {"skin": Color(0.74, 0.6, 0.5), "cloth": Color(0.46, 0.52, 0.66),
        "accent": Color(0.78, 0.3, 0.22), "weapon": "sword", "helm": true,
        "pauldrons": true, "eyes": Color(1.0, 0.95, 0.6)},
    "barbarian": {"skin": Color(0.8, 0.62, 0.5), "cloth": Color(0.62, 0.4, 0.26),
        "accent": Color(0.55, 0.28, 0.14), "weapon": "axe", "bulk": 1.2,
        "eyes": Color(1.0, 0.9, 0.5)},
    "mage": {"skin": Color(0.78, 0.64, 0.54), "cloth": Color(0.24, 0.34, 0.58),
        "accent": Color(0.4, 0.75, 1.0), "weapon": "staff", "robe": true,
        "hat": true, "eyes": Color(0.6, 0.85, 1.0)},
    "bum": {"skin": Color(0.76, 0.6, 0.5), "cloth": Color(0.42, 0.36, 0.28),
        "accent": Color(0.55, 0.42, 0.3), "weapon": "dagger",
        "eyes": Color(1.0, 0.95, 0.55)},
    "demonologist": {"skin": Color(0.7, 0.55, 0.5), "cloth": Color(0.32, 0.16, 0.2),
        "accent": Color(0.95, 0.4, 0.25), "weapon": "staff", "robe": true,
        "hood": true, "horns": true, "eyes": Color(1.0, 0.45, 0.25)},
    "necromancer": {"skin": Color(0.82, 0.8, 0.78), "cloth": Color(0.28, 0.3, 0.26),
        "accent": Color(0.5, 0.95, 0.45), "weapon": "staff", "robe": true,
        "hood": true, "eyes": Color(0.55, 1.0, 0.5)},
    "werewolf": {"skin": Color(0.48, 0.48, 0.52), "cloth": Color(0.42, 0.42, 0.46),
        "accent": Color(0.6, 0.12, 0.1), "weapon": "claws", "bulk": 1.15,
        "eyes": Color(1.0, 0.25, 0.15)},
    # враги
    "spider": {"arch": "beast", "skin": Color(0.3, 0.28, 0.34),
        "eyes": Color(1.0, 0.3, 0.25), "eye_count": 4},
    "cosmic_spider": {"arch": "beast", "skin": Color(0.4, 0.34, 0.62),
        "eyes": Color(0.5, 0.9, 1.0), "eye_count": 6},
    "moon_beast": {"arch": "beast", "skin": Color(0.88, 0.88, 0.8),
        "eyes": Color(0.95, 0.75, 0.3), "eye_count": 2},
    "snake": {"arch": "serpent", "skin": Color(0.38, 0.55, 0.3),
        "eyes": Color(0.9, 0.85, 0.3)},
    "tentacle_crawler": {"arch": "serpent", "skin": Color(0.5, 0.36, 0.6),
        "eyes": Color(0.8, 0.5, 1.0), "tentacles": 3},
    "undead_bum": {"skin": Color(0.55, 0.6, 0.5), "cloth": Color(0.36, 0.34, 0.28),
        "eyes": Color(0.6, 0.9, 0.55), "weapon": "dagger"},
    "undead_knight": {"skin": Color(0.6, 0.6, 0.66), "cloth": Color(0.44, 0.46, 0.52),
        "accent": Color(0.75, 0.76, 0.8), "weapon": "sword", "helm": true,
        "pauldrons": true, "eyes": Color(0.55, 0.75, 0.9), "bulk": 1.1},
    "undead_sorcerer": {"arch": "specter", "cloth": Color(0.3, 0.36, 0.3),
        "eyes": Color(0.55, 0.95, 0.6), "accent": Color(0.5, 0.9, 0.55)},
    "demon_swordsman": {"skin": Color(0.72, 0.3, 0.24), "cloth": Color(0.4, 0.16, 0.14),
        "accent": Color(0.9, 0.5, 0.3), "weapon": "sword", "horns": true,
        "eyes": Color(1.0, 0.6, 0.3), "bulk": 1.1},
    "demon_sorcerer": {"skin": Color(0.62, 0.26, 0.3), "cloth": Color(0.3, 0.14, 0.18),
        "accent": Color(1.0, 0.45, 0.55), "weapon": "staff", "robe": true,
        "horns": true, "eyes": Color(1.0, 0.5, 0.45)},
    "cultist_acolyte": {"skin": Color(0.74, 0.62, 0.52), "cloth": Color(0.5, 0.44, 0.36),
        "accent": Color(0.6, 0.3, 0.2), "hood": true, "robe": true,
        "eyes": Color(0.9, 0.85, 0.5)},
    "cultist_fanatic": {"skin": Color(0.7, 0.6, 0.5), "cloth": Color(0.36, 0.24, 0.2),
        "accent": Color(0.8, 0.25, 0.18), "hood": true, "robe": true,
        "weapon": "dagger", "eyes": Color(1.0, 0.5, 0.35)},
    "cultist_chanter": {"skin": Color(0.72, 0.6, 0.5), "cloth": Color(0.46, 0.36, 0.28),
        "accent": Color(0.75, 0.55, 0.2), "hood": true, "robe": true,
        "weapon": "book", "eyes": Color(1.0, 0.8, 0.4)},
    "cultist_guardian": {"skin": Color(0.68, 0.58, 0.5), "cloth": Color(0.3, 0.28, 0.3),
        "accent": Color(0.55, 0.5, 0.45), "hood": true, "bulk": 1.3,
        "weapon": "sword", "pauldrons": true, "eyes": Color(0.9, 0.7, 0.4)},
    "cultist_elder": {"skin": Color(0.7, 0.6, 0.5), "cloth": Color(0.4, 0.32, 0.2),
        "accent": Color(0.9, 0.75, 0.35), "hood": true, "robe": true,
        "weapon": "staff", "eyes": Color(1.0, 0.85, 0.5)},
    "deep_one": {"skin": Color(0.32, 0.55, 0.45), "cloth": Color(0.2, 0.4, 0.35),
        "accent": Color(0.5, 0.8, 0.7), "eyes": Color(0.9, 1.0, 0.6),
        "bulk": 1.05},
    "ghoul_priest": {"skin": Color(0.78, 0.74, 0.66), "cloth": Color(0.44, 0.4, 0.34),
        "accent": Color(0.7, 0.6, 0.3), "weapon": "staff", "robe": true,
        "eyes": Color(0.9, 0.9, 0.7)},
    "night_gaunt": {"skin": Color(0.2, 0.18, 0.24), "cloth": Color(0.16, 0.14, 0.2),
        "accent": Color(0.3, 0.25, 0.4), "wings": true,
        "eyes": Color(0.4, 0.8, 1.0), "bulk": 0.9},
    "succubus": {"skin": Color(0.85, 0.6, 0.62), "cloth": Color(0.5, 0.2, 0.42),
        "accent": Color(0.9, 0.4, 0.6), "wings": true, "horns": true,
        "eyes": Color(1.0, 0.5, 0.8)},
    "dream_eater": {"arch": "specter", "cloth": Color(0.36, 0.3, 0.5),
        "eyes": Color(0.9, 0.6, 1.0), "accent": Color(0.8, 0.5, 1.0)},
    "star_spawn": {"arch": "horror", "skin": Color(0.3, 0.5, 0.45),
        "eyes": Color(0.7, 1.0, 0.9), "eye_count": 3, "tentacles": 4},
    "shoggoth": {"arch": "horror", "skin": Color(0.26, 0.26, 0.28),
        "eyes": Color(0.9, 0.95, 1.0), "eye_count": 5, "tentacles": 6},
    "elder_thing": {"arch": "horror", "skin": Color(0.7, 0.5, 0.3),
        "eyes": Color(1.0, 0.8, 0.4), "eye_count": 3, "tentacles": 5},
    "tentacle_abomination": {"arch": "horror", "skin": Color(0.4, 0.24, 0.34),
        "eyes": Color(1.0, 0.4, 0.5), "eye_count": 4, "tentacles": 8},
    # боссы
    "demon": {"skin": Color(0.66, 0.26, 0.2), "cloth": Color(0.34, 0.14, 0.12),
        "accent": Color(1.0, 0.5, 0.3), "weapon": "sword", "horns": true,
        "wings": true, "eyes": Color(1.0, 0.55, 0.3), "bulk": 1.25},
    "boss_cthulhu": {"arch": "horror", "skin": Color(0.2, 0.36, 0.3),
        "eyes": Color(0.9, 0.3, 0.2), "eye_count": 4, "tentacles": 8},
    "boss_shub": {"arch": "horror", "skin": Color(0.55, 0.5, 0.42),
        "eyes": Color(1.0, 0.35, 0.25), "eye_count": 6, "tentacles": 9},
    "cultist_overlord": {"skin": Color(0.7, 0.6, 0.5), "cloth": Color(0.5, 0.4, 0.3),
        "accent": Color(0.95, 0.8, 0.3), "hood": true, "robe": true,
        "weapon": "staff", "bulk": 1.2, "eyes": Color(1.0, 0.9, 0.4)},
    # прочие листы (союзы/призывы)
    "undead": {"skin": Color(0.88, 0.87, 0.8), "cloth": Color(0.55, 0.5, 0.44),
        "accent": Color(0.7, 0.65, 0.55), "eyes": Color(0.9, 0.85, 0.6)},
}
