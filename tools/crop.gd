extends SceneTree
## Dev tool: crop (and optionally scale) a region of a PNG. args: src out x y w h scale
func _init() -> void:
    var args := OS.get_cmdline_user_args()
    var img := Image.new()
    if img.load(args[0]) != OK:
        print("load failed")
        quit()
        return
    var x := int(args[2])
    var y := int(args[3])
    var w := int(args[4])
    var h := int(args[5])
    var sc := float(args[6]) if args.size() > 6 else 1.0
    var sub := img.get_region(Rect2i(x, y, w, h))
    if sc != 1.0:
        sub.resize(int(float(w) * sc), int(float(h) * sc), Image.INTERPOLATE_BILINEAR)
    sub.save_png(args[1])
    print("cropped -> ", args[1], " ", sub.get_size())
    quit()
