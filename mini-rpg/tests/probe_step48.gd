## Зонд: обратимость координат курсора при фиксированной изометрии.
extends Node

func _ready() -> void:
        Game.new_run(1, "warrior")
        Game.current_dungeon = "dungeon_1"
        Game.dungeon_floor = 1
        seed(4812)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(d)
        for i in range(4):
                await get_tree().physics_frame
        var ct: Transform2D = d._walk_view.get_canvas_transform()
        var wt: Transform2D = d._world.global_transform
        var far: Vector2 = d.player.position + Vector2(140, -90)
        var view_pos: Vector2 = ct * (wt * far)
        var got: Vector2 = d._walk_pos_to_world(view_pos)
        print("probe48: fixed world.rotation=%.3f canvas_rot=%.3f error=%.4f px"
                % [d._world.rotation, ct.get_rotation(), got.distance_to(far)])
        get_tree().quit(0 if got.distance_to(far) < 0.01 else 1)
