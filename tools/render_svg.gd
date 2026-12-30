extends SceneTree
## Dev tool: rasterize an SVG (e.g. a sprite sheet) to PNG for previewing.
## godot --headless --path . --script tools/render_svg.gd -- --svg res://assets/sprites/heroes.svg --out user://preview.png --scale 0.5

func _init() -> void:
    var args := OS.get_cmdline_user_args()
    var src := ""
    var out := ""
    var scale := 0.5
    var i := 0
    while i < args.size():
        if args[i] == "--svg":
            src = args[i + 1]
            i += 1
        elif args[i] == "--out":
            out = args[i + 1]
            i += 1
        elif args[i] == "--scale":
            scale = float(args[i + 1])
            i += 1
        i += 1
    var txt := FileAccess.get_file_as_string(src)
    var img := Image.new()
    var err := img.load_svg_from_string(txt, scale)
    print("render err=", err, " size=", img.get_size())
    img.save_png(out)
    quit()
