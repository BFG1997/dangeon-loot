## СТЕНД ориентации двери: 4 двери с yaw 0/90/180/270 на одном кадре,
## крупно. Цель — понять, какой поворот модели даёт «анфас» полотна
## в камере диорамы (пол наклонён на 45°, ортокамера вдоль -Z).
## Запуск: godot --path . --rendering-driver opengl3 res://tests/door_yaw_probe.tscn
extends Node2D

var _doll_stage: DollStage

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().process_frame

func _ready() -> void:
    _doll_stage = DollStage.new()
    add_child(_doll_stage)
    await frames(6)   # калибровка ректов
    var yaws := [0.0, PI * 0.5, PI, -PI * 0.5]
    var labels := ["yaw0", "yaw90", "yaw180", "yaw270"]
    for i in range(4):
        var holder := Node2D.new()
        holder.position = Vector2(180 + i * 420.0, 420.0)
        holder.name = "H_" + labels[i]
        add_child(holder)
        var prop := PropDoll.make(self, "door", 90.0, Vector2.ZERO, yaws[i])
        if prop != null:
            holder.add_child(prop)
        print("door ", labels[i], " prop=", prop != null)
    await frames(20)
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png("/home/z/my-project/download/door_yaw_probe.png")
    print("PROBE DONE")
    get_tree().quit(0)
