extends SceneTree

func _initialize() -> void:
    var wall := "--wall" in OS.get_cmdline_user_args()
    var path := "res://assets/tilesets/dungeon_tiles_iso_wall.png" if wall \
        else "res://assets/tilesets/dungeon_tiles_iso_floor.png"
    var preserve := 0.7 if wall else 0.5
    var image := Image.new()
    var error := image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
    if error != OK or image.is_empty():
        push_error("Cannot load " + path)
        quit(1)
        return
    var source := image.duplicate() as Image
    for y in range(image.get_height()):
        for x in range(image.get_width()):
            var color := source.get_pixel(x, y)
            if color.a < 0.01:
                continue
            var sum := Color(0, 0, 0, 0)
            var count := 0
            for dy in range(-1, 2):
                for dx in range(-1, 2):
                    var sx := clampi(x + dx, 0, image.get_width() - 1)
                    var sy := clampi(y + dy, 0, image.get_height() - 1)
                    var sample := source.get_pixel(sx, sy)
                    if sample.a > 0.01:
                        sum += sample
                        count += 1
            if count > 0:
                var average := sum / float(count)
                average.a = color.a
                image.set_pixel(x, y, average.lerp(color, preserve))
    error = image.save_png(path)
    print("Texture noise reduced: ", path, " ", error == OK)
    quit(0 if error == OK else 1)
