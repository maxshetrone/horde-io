extends Node2D
## Pooled in-run FX layer: particles, floating numbers, rings, telegraphs, lightning lines.

const Sp = preload("res://scripts/sprites.gd")

const MAXP := 200
const MAXF := 44
const MAXR := 22
const MAXL := 10

var _p_spr: Array[Sprite2D] = []
var _px := PackedFloat32Array()
var _py := PackedFloat32Array()
var _pvx := PackedFloat32Array()
var _pvy := PackedFloat32Array()
var _plife := PackedFloat32Array()
var _pmax := PackedFloat32Array()
var _pgrav := PackedFloat32Array()
var _psize := PackedFloat32Array()
var _pnext := 0

var _flbl: Array[Label] = []
var _fx := PackedFloat32Array()
var _fy := PackedFloat32Array()
var _flife := PackedFloat32Array()
var _fmax := PackedFloat32Array()
var _fnext := 0

var _r_spr: Array[Sprite2D] = []
var _rx := PackedFloat32Array()
var _ry := PackedFloat32Array()
var _rr := PackedFloat32Array()
var _rlife := PackedFloat32Array()
var _rmax := PackedFloat32Array()
var _rmode := PackedInt32Array()
var _rnext := 0

var _lines: Array[Line2D] = []
var _llife := PackedFloat32Array()
var _lmax := PackedFloat32Array()
var _lnext := 0

var font: Font
var low_fx := false
## Adaptive particle budget (1.0 = full, lower = fewer particles per burst) - set by run.gd
## when the horde gets huge so particle spam never tanks the frame rate.
var budget := 1.0
var warn_tex: Texture2D
var ring_tex: Texture2D
var glow_tex: Texture2D
var spark_tex: Texture2D
var sparkle_tex: Texture2D

func _ready() -> void:
    z_index = 50
    warn_tex = Sp.tex("items", "warning_circle")
    ring_tex = Sp.kit("ring")
    glow_tex = Sp.kit("glow")
    spark_tex = Sp.kit("spark")
    sparkle_tex = Sp.tex("items", "sparkle")
    for i in MAXP:
        var s := Sprite2D.new()
        s.texture = spark_tex
        s.visible = false
        s.z_index = 50
        add_child(s)
        _p_spr.append(s)
        _px.append(0.0); _py.append(0.0); _pvx.append(0.0); _pvy.append(0.0)
        _plife.append(0.0); _pmax.append(1.0); _pgrav.append(0.0); _psize.append(0.3)
    for i in MAXR:
        var s2 := Sprite2D.new()
        s2.texture = ring_tex
        s2.visible = false
        s2.z_index = 49
        add_child(s2)
        _r_spr.append(s2)
        _rx.append(0.0); _ry.append(0.0); _rr.append(40.0); _rlife.append(0.0); _rmax.append(1.0); _rmode.append(0)
    for i in MAXF:
        var l := Label.new()
        l.visible = false
        l.z_index = 60
        l.mouse_filter = Control.MOUSE_FILTER_IGNORE
        l.add_theme_font_size_override("font_size", 30)
        l.add_theme_color_override("font_color", Color.WHITE)
        l.add_theme_color_override("font_outline_color", Color("2b2140"))
        l.add_theme_constant_override("outline_size", 10)
        add_child(l)
        _flbl.append(l)
        _fx.append(0.0); _fy.append(0.0); _flife.append(0.0); _fmax.append(1.0)
    for i in MAXL:
        var ln := Line2D.new()
        ln.visible = false
        ln.width = 7.0
        ln.default_color = Color("7fe7ff")
        ln.z_index = 55
        add_child(ln)
        _lines.append(ln)
        _llife.append(0.0); _lmax.append(0.2)

func set_font(f: Font) -> void:
    font = f
    for l in _flbl:
        l.add_theme_font_override("font", f)

func burst(x: float, y: float, color: Color, n: int = 7, speed: float = 170.0, size: float = 0.32, tex: String = "spark") -> void:
    if low_fx:
        n = maxi(1, n / 3)
    if budget < 1.0 and n > 1:
        n = maxi(1, int(float(n) * budget))
    for k in n:
        var i := _pnext
        _pnext = (_pnext + 1) % MAXP
        var a := randf() * TAU
        var sp := speed * (0.45 + randf() * 0.75)
        _px[i] = x
        _py[i] = y
        _pvx[i] = cos(a) * sp
        _pvy[i] = sin(a) * sp - 30.0
        _pmax[i] = 0.32 + randf() * 0.22
        _plife[i] = _pmax[i]
        _pgrav[i] = 420.0
        _psize[i] = size * (0.7 + randf() * 0.7)
        var s := _p_spr[i]
        s.texture = sparkle_tex if tex == "sparkle" else spark_tex
        s.modulate = color
        s.visible = true
        s.position = Vector2(x, y)
        s.scale = Vector2(_psize[i], _psize[i])

func ring(x: float, y: float, r: float, color: Color = Color.WHITE, time: float = 0.32) -> void:
    _add_ring(x, y, r, color, time, 0)

func ring_fixed(x: float, y: float, r: float, color: Color = Color.WHITE, time: float = 0.28) -> void:
    _add_ring(x, y, r, color, time, 3)

func warn(x: float, y: float, r: float, time: float, color: Color = Color.WHITE) -> void:
    _add_ring(x, y, r, color, time, 1)

func glow(x: float, y: float, r: float, color: Color = Color.WHITE, time: float = 0.3) -> void:
    _add_ring(x, y, r, color, time, 2)

func _add_ring(x: float, y: float, r: float, color: Color, time: float, mode: int) -> void:
    var i := _rnext
    _rnext = (_rnext + 1) % MAXR
    _rx[i] = x
    _ry[i] = y
    _rr[i] = r
    _rlife[i] = time
    _rmax[i] = time
    _rmode[i] = mode
    var s := _r_spr[i]
    s.modulate = color
    s.position = Vector2(x, y)
    s.visible = true
    if mode == 1:
        s.texture = warn_tex
        s.scale = Vector2(r / 52.0, r / 52.0)
    elif mode == 2:
        s.texture = glow_tex
        s.scale = Vector2(r / 60.0, r / 60.0)
    else:
        s.texture = ring_tex
        s.scale = Vector2(0.2, 0.2)

func num(x: float, y: float, val, crit: bool = false, kind: int = 0) -> void:
    var i := _fnext
    _fnext = (_fnext + 1) % MAXF
    var l := _flbl[i]
    if font != null and l.has_theme_font_override("font") == false:
        l.add_theme_font_override("font", font)
    var txt := ""
    var col := Color.WHITE
    var fsz := 30
    if kind == 0:
        txt = str(int(round(float(val)))) + ("!" if crit else "")
        if crit:
            col = Color("7fe7ff") if bool(Save.setting("colorblind", false)) else Color("ffe066")
            fsz = 46
    elif kind == 1:
        txt = "+" + str(int(round(float(val))))
        col = Color("7fe066")
        fsz = 34
    elif kind == 2:
        txt = str(val)
        col = Color("ffe066")
        fsz = 34
    else:
        txt = str(val)
        col = Color("ffd23f")
        fsz = 32
    l.text = txt
    l.add_theme_font_size_override("font_size", fsz)
    l.add_theme_color_override("font_color", col)
    l.reset_size()
    var w := l.get_minimum_size().x
    _fx[i] = x - w * 0.5
    _fy[i] = y - 30.0
    l.position = Vector2(_fx[i], _fy[i])
    l.visible = true
    l.modulate.a = 1.0
    l.pivot_offset = l.get_minimum_size() * 0.5
    l.scale = Vector2(1.4, 1.4) if crit else Vector2.ONE
    _fmax[i] = 0.62 if crit else 0.5
    _flife[i] = _fmax[i]

func line(a: Vector2, b: Vector2, color: Color = Color("7fe7ff"), time: float = 0.14, width: float = 7.0) -> void:
    var i := _lnext
    _lnext = (_lnext + 1) % MAXL
    var ln := _lines[i]
    ln.clear_points()
    ln.width = width
    ln.default_color = color
    var segs := 5
    for k in segs + 1:
        var p := a.lerp(b, float(k) / float(segs))
        if k > 0 and k < segs:
            p += Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * 14.0
        ln.add_point(p)
    ln.visible = true
    _lmax[i] = time
    _llife[i] = time

func clear_all() -> void:
    for i in MAXP:
        _plife[i] = 0.0
        _p_spr[i].visible = false
    for i in MAXF:
        _flife[i] = 0.0
        _flbl[i].visible = false
    for i in MAXR:
        _rlife[i] = 0.0
        _r_spr[i].visible = false
    for i in MAXL:
        _llife[i] = 0.0
        _lines[i].visible = false

func update(delta: float) -> void:
    for i in MAXP:
        if _plife[i] > 0.0:
            _plife[i] -= delta
            var s := _p_spr[i]
            if _plife[i] <= 0.0:
                s.visible = false
                continue
            _pvy[i] += _pgrav[i] * delta
            _px[i] += _pvx[i] * delta
            _py[i] += _pvy[i] * delta
            var k := _plife[i] / _pmax[i]
            s.position = Vector2(_px[i], _py[i])
            var sc := _psize[i] * (0.4 + 0.6 * k)
            s.scale = Vector2(sc, sc)
            s.modulate.a = minf(1.0, k * 2.0)
    for i in MAXF:
        if _flife[i] > 0.0:
            _flife[i] -= delta
            var l := _flbl[i]
            if _flife[i] <= 0.0:
                l.visible = false
                continue
            var k2 := _flife[i] / _fmax[i]
            _fy[i] -= 80.0 * delta
            l.position = Vector2(_fx[i], _fy[i])
            l.modulate.a = minf(1.0, k2 * 1.8)
            if l.scale.x > 1.001:
                l.scale = l.scale.lerp(Vector2.ONE, minf(1.0, delta * 10.0))
    for i in MAXR:
        if _rlife[i] > 0.0:
            _rlife[i] -= delta
            var s2 := _r_spr[i]
            if _rlife[i] <= 0.0:
                s2.visible = false
                continue
            var k3 := 1.0 - _rlife[i] / _rmax[i]
            var mode := _rmode[i]
            if mode == 0:
                var sc2 := lerpf(0.25, 1.0, 1.0 - (1.0 - k3) * (1.0 - k3)) * (_rr[i] / 52.0)
                s2.scale = Vector2(sc2, sc2)
                s2.modulate.a = 1.0 - k3 * k3
            elif mode == 1:
                var pulse := 0.7 + 0.3 * sin(k3 * 26.0)
                s2.modulate.a = 0.55 + 0.45 * pulse
            elif mode == 2:
                var sc3 := (_rr[i] / 60.0) * (0.6 + 0.5 * k3)
                s2.scale = Vector2(sc3, sc3)
                s2.modulate.a = 1.0 - k3
            else:
                s2.scale = Vector2(_rr[i] / 52.0, _rr[i] / 52.0)
                s2.modulate.a = 1.0 - k3
    for i in MAXL:
        if _llife[i] > 0.0:
            _llife[i] -= delta
            var ln := _lines[i]
            if _llife[i] <= 0.0:
                ln.visible = false
                continue
            ln.modulate.a = _llife[i] / _lmax[i]
