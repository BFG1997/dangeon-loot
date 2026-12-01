## Калибровка 3D-диорамы кукол (шаг 40): рендер шести архетипов,
## сохранение текстуры вьюпорта в PNG и диагностика слотов.
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3 \
##         res://tests/calib_doll.tscn
extends Node2D

var _doll_stage: DollStage = null
var _dolls: Array = []

func _ready() -> void:
    _doll_stage = DollStage.new()
    add_child(_doll_stage)
    await get_tree().process_frame
    if not _doll_stage._rects_ready:
        await _doll_stage.rects_ready
    print("stage capacity=", _doll_stage.capacity(),
        " rect0=", _doll_stage.slot_rect(0),
        " rect16=", _doll_stage.slot_rect(16))
    var sheets := [
        ["res://assets/sprites/chars/warrior.png", 24, 32],
        ["res://assets/sprites/dungeon/spider.png", 24, 32],
        ["res://assets/sprites/dungeon/snake.png", 24, 32],
        ["res://assets/sprites/dungeon/shoggoth.png", 24, 32],
        ["res://assets/sprites/dungeon/undead_sorcerer.png", 24, 32],
        ["res://assets/sprites/chars/demon.png", 72, 96],
    ]
    for s in sheets:
        var doll := CharDoll.make_visual(self, String(s[0]), int(s[1]),
            int(s[2]), 1.0)
        if doll == null:
            print("FAIL: no slot for ", s[0])
            continue
        doll.position = Vector2(60.0 * _dolls.size(), 0.0)
        add_child(doll)
        _dolls.append(doll)
    await get_tree().create_timer(0.8).timeout
    var img := _doll_stage.viewport.get_texture().get_image()
    img.save_png("/tmp/doll_calib.png")
    print("used slots=", _doll_stage.used_slots())
    for d in _dolls:
        var doll := d as CharDoll
        print("doll ", doll._sheet.get_file(), " anim=", doll._anim,
            " yaw=", doll._model.rotation.y)
    get_tree().quit()
