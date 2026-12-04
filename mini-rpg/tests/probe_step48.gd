## Зонд: учитывает ли _walk_pos_to_world поворот мира (_cam_yaw).
## Кладём «мышь» на ту точку вьюпорта, где ВИДЕН герой, и спрашиваем
## _walk_pos_to_world: совпадает ли результат с локальной позицией героя.
extends Node

func _ready() -> void:
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(4123)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(d)
        await get_tree().physics_frame
        await get_tree().physics_frame

        var player_parent: Node = d.player.get_parent()
        print("probe48: player parent = ", player_parent.name,
                " (child of ", player_parent.get_parent().name, ")")

        for yaw in [0.0, PI * 0.5, PI * 0.25]:
                d._cam_yaw_to = yaw
                for i in range(300):
                        await get_tree().physics_frame
                        if absf(angle_difference(d._cam_yaw, yaw)) < 0.02:
                                break
                var ct: Transform2D = d._walk_view.get_canvas_transform()
                var wt: Transform2D = d._world.global_transform
                print("probe48: cam_yaw=%.3f world.rotation=%.3f canvas_rot=%.3f"
                        % [d._cam_yaw, d._world.rotation, ct.get_rotation()])
                # точка вьюпорта, где виден герой: скрин = canvas*world*local
                var far: Vector2 = d.player.position + Vector2(140, -90)
                var view_pos: Vector2 = ct * (wt * far)
                # что вернёт существующий _walk_pos_to_world:
                var got: Vector2 = d._walk_pos_to_world(view_pos)
                # правильный ответ (локальные координаты мира):
                var want: Vector2 = wt.affine_inverse() * (ct.affine_inverse() * view_pos)
                print("probe48: yaw=%.2f  err_old=%.1f px  (want=%.1f,%.1f got=%.1f,%.1f)"
                        % [yaw, got.distance_to(want), want.x, want.y, got.x, got.y])
        d._cam_yaw_to = 0.0
        get_tree().quit(0)
