extends RefCounted
## UI kit: modern flat rounded widgets (StyleBoxFlat) + static LabelSettings (3.2 visual pass).

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")

static var _font: Font = null
static var _theme: Theme = null
static var text_scale := 1.0

## Scale a raw font size by the player's Text Size setting.
static func fs(n: int) -> int:
    return maxi(8, int(round(float(n) * text_scale)))

static func theme() -> Theme:
    return load("res://assets/ui/theme.tres")

static func hints_on() -> bool:
    return bool(Save.setting("hints", true))

## Attach a tooltip unless the player turned hints off. Returns the control for chaining.
static func tip(c: Control, text: String) -> Control:
    if hints_on():
        c.tooltip_text = text
    return c

static func font() -> Font:
    if _font == null:
        var f := SystemFont.new()
        f.font_names = PackedStringArray(["Segoe UI Variable Display", "Segoe UI", "SF Pro Display", "Helvetica Neue", "Roboto", "Arial", "sans-serif"])
        f.font_weight = 600
        f.allow_system_fallback = true
        _font = f
    return _font

static func settings(size: int, color: Color = Color.WHITE, outline: int = 10, shadow: bool = true) -> LabelSettings:
    var ls := LabelSettings.new()
    ls.font = font()
    ls.font_size = fs(size)
    ls.font_color = color
    ls.outline_size = outline
    ls.outline_color = D.INK
    if shadow:
        ls.shadow_size = maxi(2, outline / 3)
        ls.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
        ls.shadow_offset = Vector2(0, outline * 0.35)
    return ls

static func label(text: String, size: int = 28, color: Color = Color.WHITE, outline: int = 8) -> Label:
    var l := Label.new()
    l.text = text
    l.label_settings = settings(size, color, outline)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l

static func tex_rect(t: Texture2D, px: float, py: float = -1.0) -> TextureRect:
    var tr := TextureRect.new()
    tr.texture = t
    tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    if py < 0.0:
        py = px
    tr.custom_minimum_size = Vector2(px, py)
    tr.size = Vector2(px, py)
    tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return tr

## Icon lookup: names may be prefixed to pull from a dedicated sheet
## ("relic:<id>" -> relics.svg, "trinket:<id>" -> trinkets.svg, "pet:<id>" -> pets.svg),
## otherwise the shared icons sheet is used.
static func icon_rect(cell: String, px: float) -> TextureRect:
    if cell.begins_with("relic:"):
        return tex_rect(Sp.tex("relics", cell.substr(6)), px)
    if cell.begins_with("trinket:"):
        return tex_rect(Sp.tex("trinkets", cell.substr(8)), px)
    if cell.begins_with("pet:"):
        return tex_rect(Sp.tex("pets", cell.substr(4)), px)
    return tex_rect(Sp.tex("icons", cell), px)

static func vbox(sep: int = 12) -> VBoxContainer:
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", sep)
    return v

static func hbox(sep: int = 12) -> HBoxContainer:
    var h := HBoxContainer.new()
    h.add_theme_constant_override("separation", sep)
    return h

static func spacer(w: float = 0.0, h: float = 0.0) -> Control:
    var c := Control.new()
    c.custom_minimum_size = Vector2(w, h)
    c.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return c

static func panel(color: Color = Color.WHITE, pad: float = 28.0, kit_name: String = "panel") -> PanelContainer:
    var p := PanelContainer.new()
    var sb := StyleBoxFlat.new()
    sb.bg_color = color
    sb.border_color = D.INK
    sb.set_border_width_all(3)
    sb.set_corner_radius_all(30 if kit_name == "card" else 24)
    sb.shadow_color = Color(0.1, 0.06, 0.18, 0.20)
    sb.shadow_size = 7
    sb.shadow_offset = Vector2(0, 3)
    sb.content_margin_left = pad
    sb.content_margin_right = pad
    sb.content_margin_top = pad * 0.7 + 2.0
    sb.content_margin_bottom = pad + 10.0
    p.add_theme_stylebox_override("panel", sb)
    return p

class Bar extends Control:
    var back: Panel
    var fill: Panel
    var fill_sb: StyleBoxFlat
    var _ratio := 0.0
    var _pad := 3.0
    func _init(w: float, h: float, col: Color) -> void:
        custom_minimum_size = Vector2(w, h)
        size = Vector2(w, h)
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        _pad = maxf(2.0, h * 0.1)
        back = Panel.new()
        var sb := StyleBoxFlat.new()
        sb.bg_color = Color(0.1, 0.08, 0.16, 0.78)
        sb.border_color = Color("2b2140")
        sb.set_border_width_all(4)
        sb.set_corner_radius_all(int(h * 0.5))
        back.add_theme_stylebox_override("panel", sb)
        back.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(back)
        fill = Panel.new()
        fill_sb = StyleBoxFlat.new()
        fill_sb.bg_color = col
        fill_sb.set_corner_radius_all(int(h * 0.5))
        fill.add_theme_stylebox_override("panel", fill_sb)
        fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(fill)
        resized.connect(_layout)
        _layout()
    func set_ratio(r: float) -> void:
        r = clampf(r, 0.0, 1.0)
        if absf(r - _ratio) < 0.0015:
            return
        _ratio = r
        _layout()
    func set_color(c: Color) -> void:
        fill_sb.bg_color = c
    func _layout() -> void:
        back.position = Vector2.ZERO
        back.size = size
        var w := maxf(0.0, (size.x - _pad * 2.0) * _ratio)
        fill.visible = w > 1.0
        fill.position = Vector2(_pad, _pad)
        fill.size = Vector2(w, maxf(0.0, size.y - _pad * 2.0))

static func button(text: String, color: Color = Color("4caf50"), w: float = 320.0, h: float = 108.0, fsize: int = 34, sound: String = "click") -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(w, h)
    b.size = Vector2(w, h)
    b.focus_mode = Control.FOCUS_ALL
    _style_button(b, "btn" if h >= 96.0 else "btn_s", color, 20.0 if h >= 96.0 else 12.0)
    b.add_theme_font_override("font", font())
    b.add_theme_font_size_override("font_size", fs(fsize))
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    b.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 0.92))
    b.add_theme_color_override("font_focus_color", Color.WHITE)
    b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.55))
    b.add_theme_color_override("font_outline_color", D.INK)
    b.add_theme_constant_override("outline_size", maxi(4, int(fsize / 4.8)))
    b.pivot_offset = Vector2(w, h) * 0.5
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.button_down.connect(_bounce.bind(b, 0.93))
    b.button_up.connect(_bounce.bind(b, 1.0))
    b.pressed.connect(_click_snd.bind(sound))
    b.mouse_entered.connect(_hover_snd.bind(b))
    return b

static func _bounce(b: Control, s: float) -> void:
    var tw := b.create_tween()
    tw.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
    tw.tween_property(b, "scale", Vector2(s, s), 0.09)

static func _click_snd(sound: String) -> void:
    Audio.play(sound)

static func _hover_snd(b: Control) -> void:
    if not b.disabled:
        Audio.play("hover", -9.0)

static func _style_button(b: Button, kit_name: String, color: Color, pad: float) -> void:
    var sw: float = maxf(b.size.x, 1.0)
    var sh: float = maxf(b.size.y, 1.0)
    var is_round := kit_name == "btn_round"
    var radius: int = int(minf(sw, sh) * 0.5) if is_round else int(minf(26.0, sh * 0.32))
    var lip: int = int(minf(7.0, maxf(3.0, sh * 0.085))) if is_round else int(minf(11.0, maxf(4.0, sh * 0.085)))
    _btn_state(b, "normal", color, radius, 3, lip, 0.0)
    _btn_state(b, "hover", color.lightened(0.14), radius, 3, lip, 0.0)
    var lip_p: int = maxi(2, lip / 3)
    _btn_state(b, "pressed", color.darkened(0.10), radius, 3, lip_p, float(lip - lip_p) * 0.5)
    _btn_state(b, "disabled", Color(0.64, 0.66, 0.72), radius, 3, lip, 0.0)
    var fsb := StyleBoxFlat.new()
    fsb.bg_color = Color(1, 1, 1, 0.10)
    fsb.border_color = Color("ffe066")
    fsb.set_border_width_all(int(maxf(5.0, float(lip) * 0.8)))
    fsb.set_corner_radius_all(radius + 5)
    fsb.draw_center = false
    b.add_theme_stylebox_override("focus", fsb)

static func _btn_state(b: Button, st: String, col: Color, radius: int, border: int, lip: int, push: float) -> void:
    var sb := StyleBoxFlat.new()
    sb.bg_color = col
    sb.border_color = D.INK
    sb.border_width_left = border
    sb.border_width_right = border
    sb.border_width_top = border
    sb.border_width_bottom = maxi(border, lip)
    sb.corner_radius_top_left = radius
    sb.corner_radius_top_right = radius
    sb.corner_radius_bottom_left = radius
    sb.corner_radius_bottom_right = radius
    sb.anti_aliasing = true
    sb.content_margin_left = 10.0
    sb.content_margin_right = 10.0
    sb.content_margin_top = push
    sb.content_margin_bottom = maxi(border, lip) + push
    b.add_theme_stylebox_override(st, sb)

static func icon_button(kit_bg: String, icon_cell: String, w: float = 104.0, h: float = 104.0, color: Color = Color(0.82, 0.93, 1.0), sound: String = "click") -> Button:
    var b := Button.new()
    b.custom_minimum_size = Vector2(w, h)
    b.size = Vector2(w, h)
    b.focus_mode = Control.FOCUS_ALL
    _style_button(b, kit_bg, color, 10.0)
    var tr := icon_rect(icon_cell, minf(w, h) * 0.6)
    b.add_child(tr)
    tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    tr.offset_left = w * 0.17
    tr.offset_right = -w * 0.17
    tr.offset_top = h * 0.12
    tr.offset_bottom = -h * 0.24
    b.pivot_offset = Vector2(w, h) * 0.5
    b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    b.button_down.connect(_bounce.bind(b, 0.93))
    b.button_up.connect(_bounce.bind(b, 1.0))
    b.pressed.connect(_click_snd.bind(sound))
    b.mouse_entered.connect(_hover_snd.bind(b))
    return b

static func nav_button(icon_cell: String, text: String, color: Color, w: float = 164.0, h: float = 148.0) -> Button:
    var b := button("", color, w, h, 20)
    b.clip_contents = false
    var col := vbox(2)
    col.alignment = BoxContainer.ALIGNMENT_CENTER
    col.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.add_child(col)
    col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    col.offset_top = 10
    col.offset_bottom = -18
    col.offset_left = 4
    col.offset_right = -4
    var ic := icon_rect(icon_cell, h * 0.46)
    ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    col.add_child(ic)
    var l := label(text, 21, Color.WHITE, 6)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(l)
    return b

static func toggle(off_text: String, on_text: String, on: bool, color: Color = Color("4caf50"), w: float = 330.0, h: float = 96.0, fsize: int = 27) -> Button:
    var b := button(on_text if on else off_text, color if on else Color("8a9bb8"), w, h, fsize)
    return b

static func set_button_color(b: Button, kit_name: String, color: Color, pad: float = 28.0) -> void:
    _style_button(b, kit_name, color, pad)
