extends CanvasLayer
## Portrait HUD: XP bar, level badge, timer, progress, kills/coins, boss bar, weapon strip, joystick.

signal pause_requested

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")
const Ui = preload("res://scripts/ui.gd")

var run
var root: Control
var xp_bar
var level_lbl: Label
var time_lbl: Label
var sp_lbl: Label
var relic_row: HBoxContainer
var _relic_sig := -1
var prog_bar
var prog_lbl: Label
var bounty_lbl: Label
var _bt_sig := -1
var hp_bar
var kills_lbl: Label
var coins_lbl: Label
var boss_box: Control
var boss_bar
var boss_name: Label
var boss_pips: Array = []
var vig_rect: ColorRect
var _xp_shown := 0.0
var _coin_shown := 0.0
var strip_box: VBoxContainer
var magnet_ic: TextureRect
var bomb_lbl: Label
var cheat_tag: Label
var banner: PanelContainer
var banner_lbl: Label
var pause_btn: Button
var ult_btn: Button
var ult_lbl: Label
var dash_btn: Button
var dash_lbl: Label
var joy_base: TextureRect
var joy_knob: TextureRect
var hurt_rect: ColorRect
var hint_lbl: Label
var _banner_tw: Tween
var evo_panel: PanelContainer
var evo_tag_lbl: Label
var evo_name_lbl: Label
var evo_icon: TextureRect
var _evo_tw: Tween
var _dirty := true
var _stick := Vector2.ZERO
var _stick_active := false
var _stick_id := -1
var _stick_center := Vector2.ZERO
var debug_stick := Vector2.ZERO
var _last_sec := -1
var _last_kills := -1
var _last_boss_on := false
var _last_boss_idx := -1
var _last_coins := -1
var _last_level := -1
var _last_bombs := -1
var _hurt_t := 0.0
var _W := 720.0
var _H := 1280.0
var _left := false
var _js := 1.0

func _fixed_center() -> Vector2:
    var hb := 95.0 * _js
    return Vector2((_W - 24.0 - hb) if _left else (24.0 + hb), _H - 238.0 + hb)

## Left-handed mode mirrors the touch zones: joystick on the right, buttons on the left.
func _in_move_zone(x: float) -> bool:
    if _left:
        return x > _W * 0.36
    return x < _W * 0.64

func setup(run_ref) -> void:
    run = run_ref
    layer = 5
    _js = 1.0
    var jsv: String = str(Save.setting("joy_scale", "normal"))
    if jsv == "small":
        _js = 0.85
    elif jsv == "large":
        _js = 1.2
    _build()

func rebuild() -> void:
    if root != null:
        remove_child(root)
        root.queue_free()
        root = null
    _banner_tw = null
    _evo_tw = null
    _dirty = true
    _stick = Vector2.ZERO
    _stick_active = false
    _stick_id = -1
    _last_sec = -1
    _relic_sig = -1
    _last_kills = -1
    _last_boss_on = false
    _last_boss_idx = -1
    _last_coins = -1
    _last_level = -1
    _last_bombs = -1
    _bt_sig = -1
    _build()

func _build() -> void:
    boss_pips.clear()
    root = Control.new()
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var vs := get_viewport().get_visible_rect().size
    _W = vs.x
    _H = vs.y
    var W := _W
    var H := _H
    _left = Save.mobile and bool(Save.setting("left_handed", false))
    vig_rect = ColorRect.new()
    vig_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var vsh := Shader.new()
    vsh.code = "shader_type canvas_item;\nuniform float strength = 0.0;\nuniform vec3 tint = vec3(0.95, 0.08, 0.12);\nvoid fragment() {\n    vec2 d = UV - vec2(0.5);\n    float v = smoothstep(0.42, 0.80, length(d * vec2(1.06, 0.96)));\n    COLOR = vec4(tint, v * strength);\n}"
    var vmat := ShaderMaterial.new()
    vmat.shader = vsh
    vmat.set_shader_parameter("tint", Vector3(1.0, 0.62, 0.26) if bool(Save.setting("colorblind", false)) else Vector3(0.95, 0.08, 0.12))
    vig_rect.material = vmat
    root.add_child(vig_rect)
    vig_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hurt_rect = ColorRect.new()
    hurt_rect.color = Color(1.0, 0.12, 0.2, 1.0)
    hurt_rect.modulate = Color(1, 1, 1, 0.0)
    hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(hurt_rect)
    hurt_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    xp_bar = Ui.Bar.new(W - 94.0, 34.0, Color("2ec4b6"))
    xp_bar.position = Vector2(78, 14)
    xp_bar.size = Vector2(W - 94.0, 34.0)
    root.add_child(xp_bar)
    var badge := Ui.tex_rect(Sp.kit("badge"), 66.0)
    badge.position = Vector2(8, 6)
    badge.size = Vector2(66, 66)
    root.add_child(badge)
    level_lbl = Ui.label("1", 30, Color("2b2140"), 0)
    level_lbl.label_settings.outline_size = 0
    level_lbl.label_settings.shadow_size = 0
    level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    level_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    level_lbl.position = Vector2(8, 10)
    level_lbl.size = Vector2(66, 54)
    root.add_child(level_lbl)
    time_lbl = Ui.label("00:00", 42, Color.WHITE, 12)
    time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    time_lbl.position = Vector2(W * 0.5 - 140.0, 50)
    time_lbl.size = Vector2(280, 52)
    root.add_child(time_lbl)
    prog_bar = Ui.Bar.new(260.0, 16.0, Color("ffd23f"))
    prog_bar.position = Vector2(W * 0.5 - 130.0, 104)
    prog_bar.size = Vector2(260.0, 16.0)
    root.add_child(prog_bar)
    sp_lbl = Ui.label("", 16, Color("ffe066"), 5)
    sp_lbl.position = Vector2(14, 100)
    sp_lbl.size = Vector2(260, 22)
    sp_lbl.visible = false
    root.add_child(sp_lbl)
    relic_row = Ui.hbox(4)
    relic_row.position = Vector2(14, 124)
    relic_row.size = Vector2(300, 34)
    root.add_child(relic_row)
    prog_lbl = Ui.label("", 19, Color.WHITE, 7)
    prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prog_lbl.position = Vector2(W * 0.5 - 220.0, 121)
    prog_lbl.size = Vector2(440, 26)
    root.add_child(prog_lbl)
    bounty_lbl = Ui.label("", 18, Color("ffe066"), 6)
    bounty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    bounty_lbl.position = Vector2(W * 0.5 - 260.0, 146)
    bounty_lbl.size = Vector2(520, 24)
    root.add_child(bounty_lbl)
    var skull := Ui.icon_rect("ui_skull", 40.0)
    skull.position = Vector2(14, 56)
    skull.size = Vector2(40, 40)
    root.add_child(skull)
    kills_lbl = Ui.label("0", 30, Color.WHITE, 8)
    kills_lbl.position = Vector2(58, 57)
    root.add_child(kills_lbl)
    coins_lbl = Ui.label("0", 30, Color("ffe066"), 8)
    coins_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    coins_lbl.position = Vector2(W - 222.0, 57)
    coins_lbl.size = Vector2(140, 40)
    root.add_child(coins_lbl)
    var coin_ic := Ui.tex_rect(Sp.tex("items", "coin"), 40.0)
    coin_ic.position = Vector2(W - 74.0, 56)
    coin_ic.size = Vector2(40, 40)
    root.add_child(coin_ic)
    pause_btn = Ui.button("II", Color("8a9bb8"), 72.0, 72.0, 26)
    pause_btn.position = Vector2(W - 88.0, 112)
    pause_btn.size = Vector2(72.0, 72.0)
    pause_btn.focus_mode = Control.FOCUS_NONE
    pause_btn.pressed.connect(_on_pause)
    root.add_child(pause_btn)
    ult_btn = Ui.icon_button("btn_round", "w_zap", 88.0, 88.0, Color(0.72, 0.75, 0.85))
    ult_btn.position = Vector2(20.0 if _left else W - 108.0, H - 230.0)
    ult_btn.size = Vector2(88.0, 88.0)
    ult_btn.focus_mode = Control.FOCUS_NONE
    ult_btn.pressed.connect(_on_ult)
    root.add_child(ult_btn)
    ult_lbl = Ui.label("0%", 22, Color.WHITE, 6)
    ult_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ult_lbl.position = Vector2(10.0 if _left else W - 118.0, H - 140.0)
    ult_lbl.size = Vector2(108, 28)
    root.add_child(ult_lbl)
    dash_btn = Ui.icon_button("btn_round", "p_boots", 66.0, 66.0, Color(0.72, 0.75, 0.85))
    dash_btn.position = Vector2(31.0 if _left else W - 97.0, H - 314.0)
    dash_btn.size = Vector2(66.0, 66.0)
    dash_btn.focus_mode = Control.FOCUS_NONE
    dash_btn.pressed.connect(_on_dash)
    root.add_child(dash_btn)
    dash_lbl = Ui.label("DASH", 15, Color.WHITE, 5)
    dash_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    dash_lbl.position = Vector2(9.0 if _left else W - 119.0, H - 252.0)
    dash_lbl.size = Vector2(110, 22)
    root.add_child(dash_lbl)
    boss_box = Control.new()
    boss_box.position = Vector2(W * 0.5 - 250.0, 152)
    boss_box.size = Vector2(500, 60)
    boss_box.visible = false
    root.add_child(boss_box)
    boss_name = Ui.label("BOSS", 26, Color("ffb0b0"), 8)
    boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_name.position = Vector2(0, 0)
    boss_name.size = Vector2(500, 30)
    boss_box.add_child(boss_name)
    boss_bar = Ui.Bar.new(500.0, 26.0, Color("ff5f6f"))
    boss_bar.position = Vector2(0, 32)
    boss_bar.size = Vector2(500, 26)
    boss_box.add_child(boss_bar)
    for i in 4:
        var pip := Ui.label("●", 15, Color(1, 1, 1, 0.28), 4)
        pip.position = Vector2(500.0 - 20.0 * float(4 - i) - 4.0, 0)
        pip.size = Vector2(18, 20)
        pip.visible = i < 3
        boss_box.add_child(pip)
        boss_pips.append(pip)
    cheat_tag = Ui.label("CHEATS ACTIVE", 22, Color("ffe066"), 7)
    cheat_tag.position = Vector2(16, 128)
    root.add_child(cheat_tag)
    strip_box = Ui.vbox(6)
    strip_box.position = Vector2(12, 168)
    root.add_child(strip_box)
    var pbox := Ui.hbox(6)
    pbox.position = Vector2(12, 168 + 6 * 64 + 12)
    root.add_child(pbox)
    magnet_ic = Ui.tex_rect(Sp.tex("items", "magnet"), 34.0)
    pbox.add_child(magnet_ic)
    var bm := Ui.tex_rect(Sp.tex("items", "bomb"), 34.0)
    pbox.add_child(bm)
    bomb_lbl = Ui.label("0", 22, Color.WHITE, 6)
    pbox.add_child(bomb_lbl)
    banner = Ui.panel(Color("ffd23f"), 16.0, "banner")
    banner.custom_minimum_size = Vector2(520, 104)
    banner.position = Vector2(W * 0.5 - 260.0, 262)
    banner.size = Vector2(520, 104)
    banner.visible = false
    banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(banner)
    banner_lbl = Ui.label("", 40, Color.WHITE, 14)
    banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    banner.add_child(banner_lbl)
    evo_panel = Ui.panel(Color("ffd23f"), 18.0, "banner")
    evo_panel.custom_minimum_size = Vector2(560, 150)
    evo_panel.position = Vector2(W * 0.5 - 280.0, H * 0.30)
    evo_panel.size = Vector2(560, 150)
    evo_panel.visible = false
    evo_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(evo_panel)
    var evo_row := Ui.hbox(14)
    evo_row.alignment = BoxContainer.ALIGNMENT_CENTER
    evo_panel.add_child(evo_row)
    evo_icon = Ui.icon_rect("w_spire", 84.0)
    evo_row.add_child(evo_icon)
    var evo_col := Ui.vbox(0)
    evo_row.add_child(evo_col)
    evo_tag_lbl = Ui.label("EVOLVED!", 30, Color("ff6fae"), 10)
    evo_col.add_child(evo_tag_lbl)
    evo_name_lbl = Ui.label("", 36, Color.WHITE, 12)
    evo_col.add_child(evo_name_lbl)
    hp_bar = Ui.Bar.new(112.0, 22.0, Color("4fe066"))
    hp_bar.position = Vector2(_W * 0.5 - 56.0, _H * 0.5 - 160.0)
    hp_bar.size = Vector2(112.0, 22.0)
    root.add_child(hp_bar)
    joy_base = Ui.tex_rect(Sp.kit("joystick_base"), 190.0 * _js)
    joy_base.modulate = Color(1, 1, 1, 0.8)
    root.add_child(joy_base)
    joy_knob = Ui.tex_rect(Sp.kit("joystick_knob"), 78.0 * _js)
    root.add_child(joy_knob)
    _reset_stick_ui()
    if not Save.mobile:
        joy_base.visible = false
        joy_knob.visible = false
    var htxt := "WASD / drag the %s side to move" % ("right" if _left else "left")
    if not Save.mobile:
        htxt = "WASD / arrows / left stick to move"
    hint_lbl = Ui.label(htxt, 20, Color(1, 1, 1, 0.9), 6)
    hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint_lbl.position = Vector2(0, H - 46.0)
    hint_lbl.size = Vector2(W, 30)
    root.add_child(hint_lbl)

func _on_pause() -> void:
    pause_requested.emit()

func _on_ult() -> void:
    if run != null:
        run.try_ult()

func _on_dash() -> void:
    if run != null:
        run.try_dash()

func _reset_stick_ui() -> void:
    var bs := 190.0 * _js
    var ks := 78.0 * _js
    var base_pos := Vector2((_W - 24.0 - bs) if _left else 24.0, _H - 238.0)
    joy_base.position = base_pos
    joy_base.size = Vector2(bs, bs)
    joy_knob.position = base_pos + Vector2(bs * 0.5 - ks * 0.5, bs * 0.5 - ks * 0.5)
    joy_knob.size = Vector2(ks, ks)

func _show_stick() -> void:
    var hb := 95.0 * _js
    var hk := 39.0 * _js
    joy_base.position = _stick_center - Vector2(hb, hb)
    joy_knob.position = _stick_center - Vector2(hk, hk)

func _drag_to(pos: Vector2) -> void:
    var rad := 86.0 * _js
    var d := pos - _stick_center
    var m := d.length()
    if m > rad:
        d = d / m * rad
    _stick = d / rad
    joy_knob.position = _stick_center + d - Vector2(39.0 * _js, 39.0 * _js)

func _unhandled_input(event: InputEvent) -> void:
    if run == null or run.paused or run.state != "play":
        return
    if not Save.mobile:
        return
    if event is InputEventScreenTouch:
        if event.pressed and not _stick_active and _in_move_zone(event.position.x):
            _stick_active = true
            _stick_id = event.index
            if str(Save.setting("joystick", "dynamic")) == "fixed":
                _stick_center = _fixed_center()
                _stick = Vector2.ZERO
                _drag_to(event.position)
            else:
                _stick_center = event.position
                _stick = Vector2.ZERO
                _show_stick()
        elif not event.pressed and _stick_active and event.index == _stick_id:
            _stick_active = false
            _stick_id = -1
            _stick = Vector2.ZERO
            _reset_stick_ui()
    elif event is InputEventScreenDrag:
        if _stick_active and event.index == _stick_id:
            _drag_to(event.position)
    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed and not _stick_active and _in_move_zone(event.position.x):
                _stick_active = true
                _stick_id = -1
                if str(Save.setting("joystick", "dynamic")) == "fixed":
                    _stick_center = _fixed_center()
                    _stick = Vector2.ZERO
                    _drag_to(event.position)
                else:
                    _stick_center = event.position
                    _stick = Vector2.ZERO
                    _show_stick()
            elif not event.pressed and _stick_active and _stick_id == -1:
                _stick_active = false
                _stick = Vector2.ZERO
                _reset_stick_ui()
    elif event is InputEventMouseMotion:
        if _stick_active and _stick_id == -1:
            _drag_to(event.position)

func move_vector() -> Vector2:
    if debug_stick != Vector2.ZERO:
        return debug_stick
    return _stick

func mark_dirty() -> void:
    _dirty = true

func boss_changed() -> void:
    if run != null:
        boss_box.visible = run.boss_on

func flash_hurt() -> void:
    if bool(Save.setting("reduce_flash", false)):
        return
    _hurt_t = 0.4

func announce(text: String, color: Color = Color.WHITE) -> void:
    banner_lbl.text = text
    banner_lbl.label_settings.font_color = color
    banner.visible = true
    banner.modulate.a = 1.0
    banner.pivot_offset = banner.size * 0.5
    var reduce_f: bool = bool(Save.setting("reduce_flash", false))
    banner.scale = Vector2.ONE if reduce_f else Vector2(0.4, 0.4)
    if _banner_tw != null and _banner_tw.is_valid():
        _banner_tw.kill()
    _banner_tw = create_tween()
    if not reduce_f:
        _banner_tw.tween_property(banner, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    _banner_tw.tween_interval(1.6)
    _banner_tw.tween_property(banner, "modulate:a", 0.0, 0.3)
    _banner_tw.tween_callback(_hide_banner)

func _hide_banner() -> void:
    banner.visible = false

## Evolution / mutation / fusion cut-in banner (big, centered, non-blocking).
func evo_banner(tag: String, wname: String, icon: String) -> void:
    if evo_panel == null:
        return
    evo_tag_lbl.text = tag
    evo_name_lbl.text = wname.to_upper()
    evo_icon.texture = Sp.tex("icons", icon)
    evo_panel.visible = true
    evo_panel.modulate.a = 1.0
    evo_panel.pivot_offset = evo_panel.size * 0.5
    var reduce_f: bool = bool(Save.setting("reduce_flash", false))
    evo_panel.scale = Vector2.ONE if reduce_f else Vector2(0.3, 0.3)
    if _evo_tw != null and _evo_tw.is_valid():
        _evo_tw.kill()
    _evo_tw = create_tween()
    if not reduce_f:
        _evo_tw.tween_property(evo_panel, "scale", Vector2(1.12, 1.12), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
        _evo_tw.tween_property(evo_panel, "scale", Vector2(1.0, 1.0), 0.12)
    _evo_tw.tween_interval(1.5)
    _evo_tw.tween_property(evo_panel, "modulate:a", 0.0, 0.3)
    _evo_tw.tween_callback(_hide_evo_banner)

func _hide_evo_banner() -> void:
    evo_panel.visible = false

func _rebuild_strip() -> void:
    for c in strip_box.get_children():
        strip_box.remove_child(c)
        c.queue_free()
    _last_level = int(run.player.level)
    cheat_tag.visible = Save.any_cheat_active()
    for w in run.player.weapons:
        var def: Dictionary = D.WEAPONS[w["id"]]
        var row := Ui.hbox(6)
        var ev := int(w["evo"])
        var icell: String = str(def["icon"])
        var ltxt := "EVO" if ev == 1 else ("MUT" if ev == 2 else "Lv%d" % int(w["lvl"]))
        if w.has("fuse"):
            icell = str(D.FUSIONS[w["fuse"]]["icon"])
            ltxt = "FUS"
        elif ev == 1:
            icell = str(def["evo_icon"])
        elif ev == 2:
            icell = str(def.get("evo2_icon", def["icon"]))
        var ic := Ui.icon_rect(icell, 54.0)
        row.add_child(ic)
        var lbl := Ui.label(ltxt, 20, Color("ffe066") if ev != 0 else Color.WHITE, 6)
        row.add_child(lbl)
        var mods: Dictionary = w.get("mods", {})
        if not mods.is_empty():
            var mc := 0
            for cid in mods:
                mc += int(mods[cid])
            row.add_child(Ui.label("+%d" % mc, 16, Color("7fe7ff"), 5))
        strip_box.add_child(row)

func _update_progress() -> void:
    _last_boss_on = run.boss_on
    _last_boss_idx = run.boss_index
    if run.rush:
        prog_bar.set_ratio(clampf((float(run.rush_i) + (0.5 if run.boss_on else 0.0)) / float(D.RUSH_N), 0.0, 1.0))
        if run.boss_on:
            prog_lbl.text = "BOSS RUSH  %d / %d" % [mini(run.rush_i + 1, D.RUSH_N), D.RUSH_N]
        else:
            prog_lbl.text = "BOSS RUSH"
        return
    if run.overdrive:
        var step: float = float(D.OVERDRIVE_STEP)
        prog_bar.set_ratio(clampf(1.0 - float(run.od_kills_next - run.kills) / maxf(step, 1.0), 0.0, 1.0))
        if run.boss_on:
            prog_lbl.text = "OVERDRIVE BOSS!"
        else:
            prog_lbl.text = "OVERDRIVE - next boss in %d kills" % maxi(0, int(run.od_kills_next - run.kills))
        return
    var targets: Array = run.boss_kill_targets
    var total := targets.size()
    if total == 0:
        return
    prog_bar.set_ratio(minf(1.0, float(run.kills) / maxf(float(targets[total - 1]), 1.0)))
    var cpre := "CHAOS! " if bool(run.chaos) else ""
    if run.boss_on:
        prog_lbl.text = cpre + "%s  (%d / %d)" % ["MINI-BOSS" if not run.boss_is_final else "FINAL BOSS", run.boss_index, total]
    elif run.boss_index < total:
        prog_lbl.text = cpre + "Next boss: %d / %d kills" % [int(run.kills), int(targets[run.boss_index])]
    else:
        prog_lbl.text = cpre

func tick() -> void:
    if run == null or root == null:
        return
    var p = run.player
    var xr: float = clampf(float(p.xp) / maxf(float(p.xp_next), 1.0), 0.0, 1.0)
    if _dirty or _last_level != int(p.level):
        _xp_shown = xr
        _rebuild_strip()
        level_lbl.text = str(int(p.level))
        _dirty = false
    else:
        _xp_shown = lerpf(_xp_shown, xr, 0.22)
        if absf(_xp_shown - xr) < 0.002:
            _xp_shown = xr
    xp_bar.set_ratio(_xp_shown)
    var sec := int(run.run_time)
    if sec != _last_sec:
        _last_sec = sec
        time_lbl.text = D.fmt_time(run.run_time)
        sp_lbl.visible = bool(run.speedrun) and float(run.pb_time) > 0.0
        if sp_lbl.visible:
            var spd: float = float(run.run_time) - float(run.pb_time)
            sp_lbl.text = "PB %s  %s%s" % [D.fmt_time(run.pb_time), "-" if spd <= 0.0 else "+", D.fmt_time(absf(spd))]
            sp_lbl.label_settings.font_color = Color("7fe066") if spd <= 0.0 else Color("ff9f9f")
    if run.kills != _last_kills or run.boss_on != _last_boss_on or run.boss_index != _last_boss_idx:
        _last_kills = run.kills
        kills_lbl.text = str(run.kills)
        _update_progress()
    if run.relic_rev != _relic_sig:
        _relic_sig = run.relic_rev
        for rc in relic_row.get_children():
            rc.queue_free()
        for rid in run.relics_taken:
            relic_row.add_child(Ui.icon_rect("relic:" + str(rid), 30.0))
    if run.bounty_rev != _bt_sig:
        _bt_sig = run.bounty_rev
        var brevs := []
        for b in run.bounties:
            brevs.append(("[x] " if bool(b["done"]) else "") + str(b["text"]) + " %d/%d" % [int(b["progress"]), int(b["target"])])
        bounty_lbl.text = "  |  ".join(brevs)
    bounty_lbl.visible = not run.bounties.is_empty() and not run.boss_on
    if run.coins != _last_coins:
        _last_coins = run.coins
    _coin_shown = lerpf(_coin_shown, float(run.coins), 0.20)
    if absf(_coin_shown - float(run.coins)) < 0.6:
        _coin_shown = float(run.coins)
    var ctxt := str(int(round(_coin_shown)))
    if coins_lbl.text != ctxt:
        coins_lbl.text = ctxt
    if run.bombs_used != _last_bombs:
        _last_bombs = run.bombs_used
        bomb_lbl.text = str(run.bombs_used)
    var cw = run.world
    var cam_off: Vector2 = cw.cam.offset
    var spx: float = _W * 0.5 + (float(p.x) - float(cw.cam_pos.x) - cam_off.x)
    var spy: float = _H * 0.5 + (float(p.y) - float(cw.cam_pos.y) - cam_off.y)
    hp_bar.position = Vector2(spx - 56.0, spy - 160.0)
    var hr: float = float(p.hp) / maxf(float(p.max_hp), 1.0)
    hp_bar.set_ratio(hr)
    hp_bar.set_color(Color("4fe066") if hr > 0.35 else (Color("ff9f43") if bool(Save.setting("colorblind", false)) else Color("ff5f5f")))
    hp_bar.visible = bool(p.alive)
    var vs2 := 0.0
    if bool(p.alive) and hr < 0.28:
        var vpulse: float = 0.65 if bool(Save.setting("reduce_flash", false)) else (0.55 + 0.22 * sin(float(run.run_time) * 6.0))
        vs2 = clampf((0.28 - hr) / 0.28, 0.0, 1.0) * vpulse
    (vig_rect.material as ShaderMaterial).set_shader_parameter("strength", clampf(vs2, 0.0, 0.85))
    magnet_ic.modulate = Color(1, 1, 1, 1) if p.magnet_t > 0.0 else Color(1, 1, 1, 0.55)
    var uc: float = float(p.ult_charge) / maxf(float(p.ult_max), 1.0)
    if uc >= 1.0:
        ult_lbl.text = "ULT!"
        ult_lbl.label_settings.font_color = Color("ffe066")
        ult_btn.modulate = Color(1.0, 1.0, 0.65 if int(run.run_time * 4.0) % 2 == 0 else 1.0)
    else:
        ult_lbl.text = "%d%%" % int(uc * 100.0)
        ult_lbl.label_settings.font_color = Color.WHITE
        ult_btn.modulate = Color(0.72, 0.72, 0.78)
    if p.dash_cd <= 0.0:
        dash_lbl.text = "DASH"
        dash_lbl.label_settings.font_color = Color("bfe8ff")
        dash_btn.modulate = Color(1.0, 1.0, 1.0)
    else:
        dash_lbl.text = "%.1f" % float(p.dash_cd)
        dash_lbl.label_settings.font_color = Color.WHITE
        dash_btn.modulate = Color(0.6, 0.6, 0.68)
    if run.boss_on:
        boss_box.visible = true
        boss_bar.set_ratio(run.boss_hp / maxf(run.boss_max, 1.0))
        boss_name.text = str(run.boss_def["name"]) + ("" if run.boss_is_final else "  (Mini-Boss)") + ("  *AWAKENED*" if run.boss_awakened else "")
        for i in boss_pips.size():
            var pip2: Label = boss_pips[i]
            pip2.visible = i < 3 or run.boss_awakened
            if run.boss_phase >= i + 1:
                pip2.label_settings.font_color = Color("ff5f6f") if i == 3 else Color("ffe066")
            else:
                pip2.label_settings.font_color = Color(1, 1, 1, 0.25)
    elif boss_box.visible:
        boss_box.visible = false
    if _hurt_t > 0.0:
        _hurt_t = maxf(0.0, _hurt_t - 1.0 / 60.0)
        hurt_rect.modulate.a = _hurt_t * 0.6
