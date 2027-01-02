extends CanvasLayer
## In-run overlays: level-up picker, pause, revive, results, cheat panel, upgrade browser, toast.

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")
const Ui = preload("res://scripts/ui.gd")

var root: Control
var levelup_box: Control
var pause_box: Control
var revive_box: Control
var results_box: Control
var ending_box: Control
var _cb_ending: Callable
var scene_box: Control
var _scene_pages: Array = []
var _scene_i := 0
var _cb_scene: Callable
var cheat_box: Control
var browser_box: Control
var boon_box: Control
var tutorial_box: Control
var pick_box: Control
var webstart_box: Control
var rotate_box: Control
var _cb_web: Callable
var _res_scroll: ScrollContainer = null
var _sw_state := 0
var _sw_idx := -1
var _sw_start := Vector2.ZERO
var _sw_scroll0 := 0
var _sw_synth := false
var _cb_pick2: Callable
var _cb_skip2: Callable
var _last_stats := {}
var revive_timer := 0.0
var revive_bar
var revive_lbl: Label
var cheat_list: VBoxContainer
var browser_list: VBoxContainer
var toast_lbl: Label
var _toast_tw: Tween
var _cb_pick: Callable
var _cb_reroll: Callable
var _cb_banish: Callable
var _cb_boon: Callable
var _cb_tut: Callable
var _cb_yes: Callable
var _cb_no: Callable
var _cb_retry: Callable
var _cb_return: Callable
var _cb_resume: Callable
var _cb_restart: Callable
var _cb_quit: Callable
var _cheat_run
var _pause_run

func _ready() -> void:
    # Above the menu screens layer (20): scenes (intro/unlocks/credits) and toasts must draw on top
    # of menus too. In a run `screens` is hidden, so this never affects in-run overlays.
    layer = 30
    process_mode = Node.PROCESS_MODE_ALWAYS
    root = Control.new()
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    toast_lbl = Ui.label("", 26, Color.WHITE, 8)
    toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_lbl.position = Vector2(60, 84)
    toast_lbl.size = Vector2(600, 40)
    toast_lbl.modulate.a = 0.0
    root.add_child(toast_lbl)

func _vs() -> Vector2:
    return get_viewport().get_visible_rect().size

func _dim_box() -> Control:
    var box := Control.new()
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var dim := ColorRect.new()
    dim.color = Color(0.07, 0.05, 0.12, 0.62)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    box.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_child(box)
    box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return box

func _dark(text: String, fsize: int, color: Color = Color("3a3050")) -> Label:
    var l := Ui.label(text, fsize, color, 0)
    l.label_settings.outline_size = 0
    l.label_settings.shadow_size = 0
    return l

func _pop(col: Control, box: Control) -> void:
    if Save.selftest:
        return
    box.modulate.a = 0.0
    col.pivot_offset = col.size * 0.5
    col.scale = Vector2(0.92, 0.92)
    var tw := create_tween()
    tw.set_parallel(true)
    tw.tween_property(box, "modulate:a", 1.0, 0.14)
    tw.tween_property(col, "scale", Vector2(1.0, 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _count_to(lbl: Label, target: float, prefix: String = "", suffix: String = "") -> void:
    if Save.selftest or target <= 0.0:
        return
    lbl.text = prefix + "0" + suffix
    var tw := create_tween()
    tw.tween_method(func(v: float): lbl.text = prefix + str(int(round(v))) + suffix, 0.0, target, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func state() -> String:
    if rotate_box != null:
        return "rotate"
    if ending_box != null:
        return "ending"
    if scene_box != null:
        return "scene"
    if webstart_box != null:
        return "webstart"
    if levelup_box != null:
        return "levelup"
    if results_box != null:
        return "results"
    if revive_box != null:
        return "revive"
    if browser_box != null:
        return "browser"
    if cheat_box != null:
        return "cheat"
    if boon_box != null:
        return "boon"
    if tutorial_box != null:
        return "tutorial"
    if pick_box != null:
        return "pick"
    if pause_box != null:
        return "pause"
    return ""

func hide_levelup() -> void:
    if levelup_box != null:
        levelup_box.queue_free()
        levelup_box = null

func hide_pause() -> void:
    if pause_box != null:
        pause_box.queue_free()
        pause_box = null

func hide_revive() -> void:
    if revive_box != null:
        revive_box.queue_free()
        revive_box = null

func hide_results() -> void:
    if results_box != null:
        results_box.queue_free()
        results_box = null
    _res_scroll = null
    _sw_state = 0
    _sw_idx = -1

## Press-hold-swipe scrolling for the results stats (same gesture as the meta menus).
func _input(event: InputEvent) -> void:
    if _sw_synth or results_box == null or _res_scroll == null or not is_instance_valid(_res_scroll):
        return
    var rect: Rect2 = _res_scroll.get_global_rect()
    if event is InputEventScreenTouch:
        if event.pressed:
            if _sw_state == 0 and rect.has_point(event.position):
                _sw_state = 1
                _sw_idx = event.index
                _sw_start = event.position
                _sw_scroll0 = _res_scroll.scroll_vertical
        elif _sw_state != 0 and event.index == _sw_idx:
            if _sw_state == 2:
                get_viewport().set_input_as_handled()
                _sw_cancel(true)
            _sw_state = 0
            _sw_idx = -1
    elif event is InputEventScreenDrag:
        if _sw_state != 0 and event.index == _sw_idx:
            _sw_move(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if _sw_state == 0 and rect.has_point(event.position):
                _sw_state = 1
                _sw_idx = -1
                _sw_start = event.position
                _sw_scroll0 = _res_scroll.scroll_vertical
        elif _sw_state != 0 and _sw_idx == -1:
            if _sw_state == 2:
                get_viewport().set_input_as_handled()
                _sw_cancel(false)
            _sw_state = 0
    elif event is InputEventMouseMotion:
        if _sw_state != 0 and _sw_idx == -1 and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
            _sw_move(event.position)

func _sw_move(pos: Vector2, mark := true) -> void:
    if _res_scroll == null or not is_instance_valid(_res_scroll):
        return
    var d := pos - _sw_start
    if _sw_state == 1:
        if absf(d.y) < 14.0:
            if absf(d.x) > 60.0:
                _sw_state = 0
            return
        if absf(d.x) > absf(d.y):
            _sw_state = 0
            return
        _sw_state = 2
    _res_scroll.scroll_vertical = int(_sw_scroll0 - d.y)
    if mark:
        get_viewport().set_input_as_handled()

func _sw_cancel(touch: bool) -> void:
    _sw_synth = true
    if touch:
        var st := InputEventScreenTouch.new()
        st.index = _sw_idx
        st.pressed = false
        st.position = Vector2(-4000, -4000)
        Input.parse_input_event(st)
    else:
        var mb := InputEventMouseButton.new()
        mb.button_index = MOUSE_BUTTON_LEFT
        mb.pressed = false
        mb.position = Vector2(-4000, -4000)
        mb.global_position = Vector2(-4000, -4000)
        Input.parse_input_event(mb)
    _sw_synth = false

func hide_cheat_panel() -> void:
    if cheat_box != null:
        cheat_box.queue_free()
        cheat_box = null

func hide_browser() -> void:
    if browser_box != null:
        browser_box.queue_free()
        browser_box = null

func hide_boon() -> void:
    if boon_box != null:
        boon_box.queue_free()
        boon_box = null

func hide_tutorial() -> void:
    if tutorial_box != null:
        tutorial_box.queue_free()
        tutorial_box = null

func hide_pick() -> void:
    if pick_box != null:
        pick_box.queue_free()
        pick_box = null

func hide_all() -> void:
    hide_levelup()
    hide_pause()
    hide_revive()
    hide_results()
    hide_ending()
    hide_scene()
    hide_cheat_panel()
    hide_browser()
    hide_boon()
    hide_tutorial()
    hide_pick()

## First-run web gate: browsers need a tap before audio can start.
func show_web_start(on_go: Callable, mobile_mode: bool = true) -> void:
    hide_web_start()
    _cb_web = on_go
    var box := _dim_box()
    var col := Ui.vbox(16)
    col.position = Vector2(_vs().x * 0.5 - 290.0, _vs().y * 0.5 - 300.0)
    col.size = Vector2(580, 600)
    box.add_child(col)
    var logo := Ui.label("HORDE!.io", 72, Color("ffd23f"), 20)
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(logo)
    var sub := Ui.label("tiny blobs, big hordes", 28, Color("ff9fd0"), 8)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(sub)
    var tip1 := Ui.label("Tap the button to wake the game up!" if mobile_mode else "Click the button to start!", 26, Color.WHITE, 8)
    tip1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tip1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(tip1)
    var tip2_txt := "Sound turns on after your first tap. On a phone or tablet: Share > Add to Home Screen to play like an app (portrait)."
    if not mobile_mode:
        tip2_txt = "Sound turns on after your first click. Move with WASD / arrows or a gamepad."
    var tip2 := Ui.label(tip2_txt, 22, Color(1, 1, 1, 0.85), 6)
    tip2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tip2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(tip2)
    var go := Ui.button("START!", Color("4caf50"), 380.0, 120.0, 44)
    go.pressed.connect(_on_web_start_pressed)
    var wrap := Ui.hbox(0)
    wrap.alignment = BoxContainer.ALIGNMENT_CENTER
    wrap.add_child(go)
    col.add_child(wrap)
    webstart_box = box
    _pop(col, box)

func _on_web_start_pressed() -> void:
    if _cb_web.is_valid():
        _cb_web.call()

func hide_web_start() -> void:
    if webstart_box != null:
        webstart_box.queue_free()
        webstart_box = null

## Landscape guard: Horde!.io is a portrait game - ask the player to rotate the device.
func show_rotate_prompt() -> void:
    if rotate_box != null:
        return
    var box := _dim_box()
    var col := Ui.vbox(14)
    col.position = Vector2(_vs().x * 0.5 - 300.0, _vs().y * 0.5 - 140.0)
    col.size = Vector2(600, 280)
    box.add_child(col)
    var l1 := Ui.label("ROTATE YOUR DEVICE", 52, Color("ffd23f"), 16)
    l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(l1)
    var l2 := Ui.label("Horde!.io plays in portrait", 30, Color.WHITE, 8)
    l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(l2)
    rotate_box = box

func hide_rotate_prompt() -> void:
    if rotate_box != null:
        rotate_box.queue_free()
        rotate_box = null

# ------------------------------------------------------------ boons / tutorial
func show_boon(choices: Array, on_pick: Callable) -> void:
    hide_boon()
    _cb_boon = on_pick
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(12)
    col.position = Vector2(vs.x * 0.5 - 320.0, vs.y * 0.5 - 370.0)
    col.size = Vector2(640, 700)
    box.add_child(col)
    var head := Ui.label("CHOOSE A BOON!", 50, Color("8fe066"), 14)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var sub := Ui.label("Pick one blessing for this run", 22, Color.WHITE, 6)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(sub)
    for i in choices.size():
        var bid: String = str(choices[i])
        if not D.BOONS.has(bid):
            continue
        var bd: Dictionary = D.BOONS[bid]
        var card := Ui.panel(Color("f2fbe9"), 10.0, "card")
        card.custom_minimum_size = Vector2(620.0, 168.0)
        var h := Ui.hbox(12)
        card.add_child(h)
        h.add_child(Ui.icon_rect(str(bd["icon"]), 64.0))
        var v := Ui.vbox(2)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        h.add_child(v)
        v.add_child(_dark(str(bd["name"]), 28, Color("2b2140")))
        var dl := _dark(str(bd["desc"]), 20, Color("5a4a7a"))
        dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(dl)
        var bb := Ui.button("PICK", Color("4caf50"), 132.0, 76.0, 22)
        bb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        bb.pressed.connect(_on_boon_pressed.bind(i))
        h.add_child(bb)
        col.add_child(card)
    boon_box = box
    _pop(col, box)

func _boon_pick(idx: int) -> void:
    _on_boon_pressed(idx)

func _on_boon_pressed(idx: int) -> void:
    if _cb_boon.is_valid():
        _cb_boon.call(idx)

func show_tutorial(idx: int, on_next: Callable, pc_mode: bool = false) -> void:
    hide_tutorial()
    _cb_tut = on_next
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(14)
    col.position = Vector2(vs.x * 0.5 - 300.0, vs.y * 0.5 - 190.0)
    col.size = Vector2(600, 380)
    box.add_child(col)
    var head := Ui.label("HOW TO SURVIVE  %d/%d" % [idx + 1, D.TUTORIAL.size()], 40, Color("ffe066"), 12)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var tcard := Ui.panel(Color("fffdf2"), 14.0, "card")
    tcard.custom_minimum_size = Vector2(560.0, 170.0)
    var ttxt: String = str(D.TUTORIAL[clampi(idx, 0, D.TUTORIAL.size() - 1)])
    if pc_mode and D.TUTORIAL_PC.size() == D.TUTORIAL.size():
        ttxt = str(D.TUTORIAL_PC[clampi(idx, 0, D.TUTORIAL_PC.size() - 1)])
    var tl := _dark(ttxt, 24, Color("2b2140"))
    tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    tcard.add_child(tl)
    col.add_child(tcard)
    var nb := Ui.button("GOT IT!" if idx + 1 >= D.TUTORIAL.size() else "NEXT", Color("4fa3f7"), 300.0, 90.0, 30)
    nb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    nb.pressed.connect(_on_tutorial_pressed)
    col.add_child(nb)
    tutorial_box = box
    _pop(col, box)

func _on_tutorial_pressed() -> void:
    if _cb_tut.is_valid():
        _cb_tut.call()

# ------------------------------------------------------------ generic pick (augment / peddler / curse)
func show_pick(title: String, sub: String, opts: Array, on_pick: Callable, on_skip: Callable, skip_label: String = "") -> void:
    hide_pick()
    _cb_pick2 = on_pick
    _cb_skip2 = on_skip
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(12)
    col.position = Vector2(vs.x * 0.5 - 320.0, maxf(110.0, vs.y * 0.5 - 330.0))
    col.size = Vector2(640, 660)
    box.add_child(col)
    var head := Ui.label(title, 44, Color("ffe066"), 13)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var subl := Ui.label(sub, 21, Color.WHITE, 6)
    subl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(subl)
    for i in opts.size():
        var o: Dictionary = opts[i]
        var card := Ui.panel(Color("fffdf2"), 10.0, "card")
        card.custom_minimum_size = Vector2(620.0, 150.0)
        var h := Ui.hbox(12)
        card.add_child(h)
        h.add_child(Ui.icon_rect(str(o.get("icon", "ui_star")), 60.0))
        var v := Ui.vbox(2)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        h.add_child(v)
        v.add_child(_dark(str(o.get("title", "")), 26, Color("2b2140")))
        var dl := _dark(str(o.get("desc", "")), 18, Color("5a4a7a"))
        dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(dl)
        var bb := Ui.button(str(o.get("label", "PICK")), o.get("color", Color("4caf50")), 126.0, 72.0, 20)
        bb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        bb.pressed.connect(_on_pick2_pressed.bind(i))
        h.add_child(bb)
        col.add_child(card)
    if skip_label != "":
        var sk := Ui.button(skip_label, Color("8a9bb8"), 220.0, 74.0, 22)
        sk.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        sk.pressed.connect(_on_pick2_pressed.bind(-1))
        col.add_child(sk)
    pick_box = box
    _pop(col, box)

func _on_pick2_pressed(idx: int) -> void:
    if idx < 0:
        if _cb_skip2.is_valid():
            _cb_skip2.call()
        return
    if _cb_pick2.is_valid():
        _cb_pick2.call(idx)


# ------------------------------------------------------------ level up
func show_levelup(choices: Array, pending: int, rerolls: int, on_pick: Callable, on_reroll: Callable, on_banish: Callable = Callable(), banishes: int = 0) -> void:
    hide_levelup()
    _cb_pick = on_pick
    _cb_reroll = on_reroll
    _cb_banish = on_banish
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(16)
    col.position = Vector2(vs.x * 0.5 - 330.0, maxf(56.0, vs.y * 0.5 - 430.0))
    col.size = Vector2(660, 800)
    box.add_child(col)
    var head := Ui.label("LEVEL UP!", 62, Color("ffe066"), 18)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var sub_txt := "Choose an upgrade"
    if pending > 1:
        sub_txt = "Choose an upgrade  (+%d more)" % (pending - 1)
    var sub := Ui.label(sub_txt, 26, Color.WHITE, 8)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(sub)
    for i in choices.size():
        col.add_child(_make_card(choices[i], i, banishes))
    var reroll_btn := Ui.button("Reroll (%d)  [R]" % rerolls, Color("9b5de5"), 400.0, 86.0, 28, "reroll")
    reroll_btn.disabled = rerolls <= 0
    reroll_btn.pressed.connect(_on_reroll_pressed)
    reroll_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    col.add_child(reroll_btn)
    var hint := Ui.label("Click a card or press 1 / 2 / 3", 20, Color(1, 1, 1, 0.9), 6)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(hint)
    levelup_box = box
    _pop(col, box)
    box.modulate.a = 0.0
    var tw := create_tween()
    tw.tween_property(box, "modulate:a", 1.0, 0.12)

func _make_card(ch: Dictionary, idx: int, banishes: int = 0) -> Control:
    var rar: String = str(ch["rarity"])
    var card_col: Color = D.RARITY[rar]
    var holder := PanelContainer.new()
    holder.custom_minimum_size = Vector2(660, 162)
    var sb := Sp.stylebox("card", card_col)
    sb.content_margin_left = 18.0
    sb.content_margin_right = 18.0
    sb.content_margin_top = 14.0
    sb.content_margin_bottom = 36.0
    holder.add_theme_stylebox_override("panel", sb)
    holder.mouse_filter = Control.MOUSE_FILTER_STOP
    holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    var h := Ui.hbox(14)
    h.mouse_filter = Control.MOUSE_FILTER_IGNORE
    holder.add_child(h)
    var slot := PanelContainer.new()
    slot.add_theme_stylebox_override("panel", Sp.stylebox("slot", card_col.darkened(0.15)))
    slot.custom_minimum_size = Vector2(108, 108)
    slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var ic := Ui.icon_rect(str(ch["icon"]), 88.0)
    ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    slot.add_child(ic)
    h.add_child(slot)
    var v := Ui.vbox(2)
    v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    v.mouse_filter = Control.MOUSE_FILTER_IGNORE
    h.add_child(v)
    var top := Ui.hbox(10)
    top.mouse_filter = Control.MOUSE_FILTER_IGNORE
    v.add_child(top)
    top.add_child(Ui.label(str(ch["name"]), 29, Color.WHITE, 9))
    var tag := Ui.label(str(ch["tag"]), 17, D.RARITY_TAG[rar].lightened(0.55), 6)
    tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    top.add_child(tag)
    if int(ch.get("pips_max", 0)) > 0:
        var pips := Ui.hbox(4)
        pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
        for k in int(ch["pips_max"]):
            var dot := Ui.tex_rect(Sp.tex("items", "star" if k < int(ch["pips"]) else "sparkle"), 22.0)
            dot.modulate = Color(1, 1, 1, 1.0) if k < int(ch["pips"]) else Color(0.35, 0.3, 0.45, 0.55)
            pips.add_child(dot)
        v.add_child(pips)
    var desc := _dark(str(ch["desc"]), 21)
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    desc.custom_minimum_size = Vector2(400, 0)
    v.add_child(desc)
    var key := Ui.label(str(idx + 1), 30, Color.WHITE, 9)
    key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    h.add_child(key)
    if banishes > 0 and (str(ch["type"]) == "weapon_new" or str(ch["type"]) == "passive_new"):
        var bb := Ui.button("BANISH", Color("ff5f6f"), 110.0, 48.0, 13)
        bb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        bb.pressed.connect(_on_banish_pressed.bind(idx))
        h.add_child(bb)
    holder.gui_input.connect(_on_card_input.bind(idx))
    holder.mouse_entered.connect(_on_card_hover.bind(holder))
    holder.mouse_exited.connect(_on_card_unhover.bind(holder))
    return holder

func _on_card_hover(holder: Control) -> void:
    holder.pivot_offset = holder.size * 0.5
    var tw := holder.create_tween()
    tw.tween_property(holder, "scale", Vector2(1.03, 1.03), 0.08)
    Audio.play("hover", -9.0)

func _on_card_unhover(holder: Control) -> void:
    var tw := holder.create_tween()
    tw.tween_property(holder, "scale", Vector2(1.0, 1.0), 0.08)

func _on_card_input(event: InputEvent, idx: int) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _pick(idx)

func _pick(idx: int) -> void:
    if _cb_pick.is_valid():
        _cb_pick.call(idx)

func _on_reroll_pressed() -> void:
    if _cb_reroll.is_valid():
        _cb_reroll.call()

func _on_banish_pressed(idx: int) -> void:
    if _cb_banish.is_valid():
        _cb_banish.call(idx)


# ------------------------------------------------------------ pause
## "Damage: X 52%  ·  Y 30%" summary line shared by the pause screen and results.
func dmg_line(wd: Dictionary, top_n: int = 3) -> String:
    var tot := 0.0
    for k in wd:
        tot += float(wd[k])
    if tot <= 0.0:
        return ""
    var arr := []
    for k2 in wd:
        arr.append([str(k2), float(wd[k2])])
    arr.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
    var parts := []
    for i in mini(top_n, arr.size()):
        if float(arr[i][1]) <= 0.0:
            continue
        parts.append("%s %d%%" % [str(D.WEAPONS[str(arr[i][0])]["name"]), int(round(100.0 * float(arr[i][1]) / tot))])
    if parts.is_empty():
        return ""
    return "Damage: " + "  ·  ".join(parts)

func show_pause(run_ref, on_resume: Callable, on_restart: Callable, on_quit: Callable) -> void:
    hide_pause()
    _cheat_run = run_ref
    _pause_run = run_ref
    _cb_resume = on_resume
    _cb_restart = on_restart
    _cb_quit = on_quit
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(10)
    col.position = Vector2(vs.x * 0.5 - 250.0, vs.y * 0.5 - 365.0)
    col.size = Vector2(500, 730)
    box.add_child(col)
    var head := Ui.label("PAUSED", 50, Color.WHITE, 14)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var info := Ui.label("%s  -  %s" % [D.fmt_time(run_ref.run_time), str(run_ref.stage["name"])], 23, Color("ffe066"), 7)
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(info)
    var p2 = run_ref.player
    var sm1 := Ui.label("Kills %d  -  Level %d  -  Coins %d" % [int(run_ref.kills), int(p2.level), int(run_ref.coins)], 18, Color(1, 1, 1, 0.92), 5)
    sm1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(sm1)
    var wparts := []
    for w in p2.weapons:
        var wst := "Lv%d" % int(w["lvl"])
        if int(w["evo"]) == 1:
            wst = "EVO"
        elif int(w["evo"]) == 2:
            wst = "MUT"
        var wmods: Dictionary = w.get("mods", {})
        if not wmods.is_empty():
            var cnames := []
            for cid in wmods:
                cnames.append(str(D.CHARMS[cid]["name"]))
            wst += " +" + "/".join(cnames)
        wparts.append("%s %s" % [str(D.WEAPONS[w["id"]]["name"]), wst])
    var sm2 := Ui.label("  |  ".join(wparts), 15, Color("cfe6ff"), 4)
    sm2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sm2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(sm2)
    var dmg_s: String = dmg_line(run_ref.wdmg, 3)
    if dmg_s != "":
        var dml := Ui.label(dmg_s, 15, Color("ffe9a8"), 4)
        dml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        dml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        col.add_child(dml)
    if not run_ref.relics_taken.is_empty():
        var rnames := []
        for rid in run_ref.relics_taken:
            rnames.append(str(D.RELICS[str(rid)]["name"]))
        var rl := Ui.label("Relics: " + ", ".join(rnames), 15, Color("ffe066"), 4)
        rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        col.add_child(rl)
    var b1 := Ui.button("Resume", Color("4caf50"), 420.0, 84.0, 30)
    b1.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b1.pressed.connect(_on_resume_pressed)
    col.add_child(b1)
    var bf := Ui.button("End Run & Bank", Color("ffb03c"), 420.0, 84.0, 30)
    bf.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    bf.pressed.connect(_on_finish_run)
    col.add_child(bf)
    var b2 := Ui.button("Restart", Color("ff9f43"), 420.0, 84.0, 30)
    b2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b2.pressed.connect(_on_restart_pressed)
    col.add_child(b2)
    var b3 := Ui.button("Cheats", Color("9b5de5"), 420.0, 84.0, 30)
    b3.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b3.pressed.connect(_on_pause_cheats)
    col.add_child(b3)
    var b4 := Ui.button("Quit to Title", Color("ff5f6f"), 420.0, 84.0, 30)
    b4.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b4.pressed.connect(_on_quit_pressed)
    col.add_child(b4)
    var hint := Ui.label("Press Esc to resume", 18, Color(1, 1, 1, 0.85), 5)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(hint)
    pause_box = box
    _pop(col, box)

func _on_resume_pressed() -> void:
    if _cb_resume.is_valid():
        _cb_resume.call()

func _on_finish_run() -> void:
    if _pause_run != null:
        _pause_run.end_run_now()

func _on_restart_pressed() -> void:
    if _cb_restart.is_valid():
        _cb_restart.call()

func _on_pause_cheats() -> void:
    if _cheat_run != null:
        show_cheat_panel(_cheat_run)

func _on_quit_pressed() -> void:
    if _cb_quit.is_valid():
        _cb_quit.call()

# ------------------------------------------------------------ revive
func show_revive(left: int, seconds: float, on_yes: Callable, on_no: Callable) -> void:
    hide_revive()
    _cb_yes = on_yes
    _cb_no = on_no
    revive_timer = seconds
    var vs := _vs()
    var box := _dim_box()
    var col := Ui.vbox(16)
    col.position = Vector2(vs.x * 0.5 - 280.0, vs.y * 0.5 - 270.0)
    col.size = Vector2(560, 540)
    box.add_child(col)
    var head := Ui.label("KEEP GOING?", 56, Color("ffe066"), 16)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(head)
    var sub := Ui.label("%d free revive%s left" % [left, "" if left == 1 else "s"], 26, Color.WHITE, 8)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(sub)
    revive_bar = Ui.Bar.new(380.0, 22.0, Color("7fe066"))
    revive_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    col.add_child(revive_bar)
    revive_lbl = Ui.label(str(int(seconds)), 40, Color.WHITE, 10)
    revive_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(revive_lbl)
    var yes := Ui.button("Revive!  [Enter]", Color("4caf50"), 420.0, 108.0, 34)
    yes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    yes.pressed.connect(_on_revive_yes)
    col.add_child(yes)
    var no := Ui.button("Give up", Color("8a9bb8"), 300.0, 84.0, 28)
    no.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    no.pressed.connect(_on_revive_no)
    col.add_child(no)
    revive_box = box
    _pop(col, box)

func _on_revive_yes() -> void:
    if _cb_yes.is_valid():
        _cb_yes.call()

func _on_revive_no() -> void:
    if _cb_no.is_valid():
        _cb_no.call()

func _process(delta: float) -> void:
    if revive_box != null:
        revive_timer -= delta / maxf(Engine.time_scale, 0.01)
        revive_bar.set_ratio(revive_timer / D.REVIVE_SECONDS)
        revive_lbl.text = str(int(maxf(0.0, ceil(revive_timer))))
        if revive_timer <= 0.0:
            _on_revive_no()


# ------------------------------------------------------------ results
## Finale: shown the first time the last stage (Sugar Spire) is cleared.
func show_ending(stats: Dictionary, on_continue: Callable) -> void:
    hide_all()
    _cb_ending = on_continue
    var vs := _vs()
    var box := _dim_box()
    var col := Control.new()
    col.position = Vector2(vs.x * 0.5 - 310.0, 60.0)
    col.size = Vector2(620.0, vs.y - 100.0)
    box.add_child(col)
    var spark := Ui.label("*  *  *", 30, Color("ffe066"), 8)
    spark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    spark.position = Vector2(0, 0)
    spark.size = Vector2(620, 40)
    col.add_child(spark)
    var title := Ui.label("CONGRATULATIONS!", 54, Color("ffe066"), 16)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.position = Vector2(0, 46)
    title.size = Vector2(620, 70)
    col.add_child(title)
    var sub := Ui.label("You cleared Sugar Spire - the Sugarpocalypse is over!", 26, Color.WHITE, 8)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.position = Vector2(0, 122)
    sub.size = Vector2(620, 36)
    col.add_child(sub)
    var story := Ui.label("Every horde was popped. Every boss fell. The last sweet tower is quiet and the bubble-gum fields are finally at peace. Horde!.io is complete - and as a thank-you, a legendary trophy is yours.", 21, Color("f2ecff"), 5)
    story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    story.position = Vector2(10, 172)
    story.size = Vector2(600, 120)
    col.add_child(story)
    var panel := Ui.panel(Color("fff6e0"), 18.0)
    panel.position = Vector2(60, 316)
    panel.size = Vector2(500, 380)
    col.add_child(panel)
    var crown := Ui.tex_rect(Sp.tex("trinkets", "crown"), 150.0, 150.0)
    crown.position = Vector2(235, 336)
    col.add_child(crown)
    var cn := Ui.label("SUGARPOCALYPSE CROWN", 30, Color("b06e10"), 8)
    cn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cn.position = Vector2(60, 496)
    cn.size = Vector2(500, 38)
    col.add_child(cn)
    var cd := Ui.label("+50% damage, +40% HP, +20% attack speed, +2 rerolls, +2 revives, +25% coins & XP. Equip it in Upgrades > Loadout - it even survives a career reset!", 20, Color("4a3f66"), 0)
    cd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    cd.position = Vector2(80, 538)
    cd.size = Vector2(460, 100)
    col.add_child(cd)
    var cr := Ui.label("Horde!.io - hand-made art, code, music and sound. Thank you for playing to the end!", 18, Color("d8d2f0"), 4)
    cr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    cr.position = Vector2(10, 730)
    cr.size = Vector2(600, 56)
    col.add_child(cr)
    var btn := Ui.button("CONTINUE", Color("4caf50"), 320.0, 96.0, 32)
    btn.position = Vector2(150, 800)
    btn.pressed.connect(_on_ending_continue)
    col.add_child(btn)
    ending_box = box
    _pop(col, box)

func _on_ending_continue() -> void:
    if _cb_ending.is_valid():
        _cb_ending.call()

func hide_ending() -> void:
    if ending_box != null:
        ending_box.queue_free()
        ending_box = null

# ------------------------------------------------------------ story scenes (intro / unlocks / credits)

## Paged comic-style scene. pages = [{"title", "text", "img": Texture2D (opt), "accent": Color (opt)}].
func show_scene(pages: Array, on_done: Callable) -> void:
    hide_all()
    _scene_pages = pages
    _scene_i = 0
    _cb_scene = on_done
    visible = true
    _render_scene()

func _render_scene() -> void:
    if scene_box != null:
        scene_box.queue_free()
        scene_box = null
    var vs := _vs()
    var box := _dim_box()
    var col := Control.new()
    col.position = Vector2(vs.x * 0.5 - 310.0, maxf(70.0, vs.y * 0.5 - 380.0))
    col.size = Vector2(620.0, 700.0)
    box.add_child(col)
    var pg: Dictionary = _scene_pages[_scene_i]
    var accent: Color = pg.get("accent", Color("ffe066"))
    var panel := Ui.panel(Color("fff6e0"), 22.0)
    panel.position = Vector2.ZERO
    panel.custom_minimum_size = Vector2(620.0, 0.0)
    col.add_child(panel)
    var v := Ui.vbox(14)
    panel.add_child(v)
    var t := Ui.label(str(pg.get("title", "")), 42, accent, 12)
    t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(t)
    var img = pg.get("img")
    if img != null:
        var tr := Ui.tex_rect(img, 200.0)
        tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        v.add_child(tr)
    var txt := _dark(str(pg.get("text", "")), 25, Color("3a3050"))
    txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(txt)
    var last: bool = _scene_i >= _scene_pages.size() - 1
    var brow := Ui.hbox(12)
    brow.alignment = BoxContainer.ALIGNMENT_CENTER
    var next_btn := Ui.button("CONTINUE" if last else "NEXT", Color("4caf50"), 270.0, 92.0, 30)
    next_btn.pressed.connect(_on_scene_next)
    brow.add_child(next_btn)
    if not last and _scene_pages.size() > 1:
        var skip := Ui.button("SKIP", Color("8a9bb8"), 150.0, 92.0, 22)
        skip.pressed.connect(_on_scene_skip)
        brow.add_child(skip)
    v.add_child(brow)
    if _scene_pages.size() > 1:
        var pl := _dark("%d / %d" % [_scene_i + 1, _scene_pages.size()], 16, Color("8a7aa8"))
        pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(pl)
    scene_box = box
    _pop(col, box)

func _on_scene_next() -> void:
    if _scene_i < _scene_pages.size() - 1:
        _scene_i += 1
        Audio.play("card_pick")
        _render_scene()
    else:
        _finish_scene()

func _on_scene_skip() -> void:
    Audio.play("back")
    _finish_scene()

func _finish_scene() -> void:
    hide_scene()
    if _cb_scene.is_valid():
        _cb_scene.call()

func hide_scene() -> void:
    if scene_box != null:
        scene_box.queue_free()
        scene_box = null

func show_results(stats: Dictionary, on_retry: Callable, on_return: Callable) -> void:
    hide_all()
    _cb_retry = on_retry
    _cb_return = on_return
    var vs := _vs()
    var win: bool = bool(stats["win"])
    var box := _dim_box()
    var col := Control.new()
    col.position = Vector2(vs.x * 0.5 - 310.0, 70.0)
    col.size = Vector2(620.0, maxf(vs.y - 90.0, 420.0))
    box.add_child(col)
    var head_txt := "STAGE CLEAR!" if win else "DEFEATED..."
    if bool(stats.get("practice", false)):
        head_txt = "BOSS DOWN!" if win else "DEFEATED..."
    var head := Ui.label(head_txt, 58, Color("ffe066") if win else Color("ff9f9f"), 18)
    head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    head.position = Vector2(0.0, 0.0)
    head.size = Vector2(620.0, 74.0)
    col.add_child(head)
    var ttl_r: String = Save.title_text()
    var st_name := Ui.label("%s  -  %s%s" % [str(D.stage(str(stats["stage"]))["name"]), str(D.hero(str(stats["hero"]))["name"]), ("  -  " + ttl_r) if ttl_r != "" else ""], 26, Color.WHITE, 8)
    st_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    st_name.position = Vector2(0.0, 76.0)
    st_name.size = Vector2(620.0, 34.0)
    col.add_child(st_name)
    # Scrollable middle: stats + banners scroll (swipe / wheel) so the buttons below always stay visible.
    var sc := ScrollContainer.new()
    sc.position = Vector2(0.0, 118.0)
    sc.size = Vector2(620.0, maxf(col.size.y - 118.0 - 128.0, 120.0))
    sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    sc.scroll_deadzone = 16
    var vbar := sc.get_v_scroll_bar()
    var sb_empty := StyleBoxEmpty.new()
    for sn in ["scroll", "scroll_focus", "grabber", "grabber_highlight", "grabber_pressed"]:
        vbar.add_theme_stylebox_override(sn, sb_empty)
    col.add_child(sc)
    _res_scroll = sc
    var body := Ui.vbox(10)
    body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(body)
    var panel := Ui.panel(Color.WHITE, 28.0)
    var grid := Ui.vbox(8)
    panel.add_child(grid)
    _count_to(_stat_row(grid, "ui_skull", "Kills", str(int(stats["kills"]))), float(stats["kills"]))
    _stat_row(grid, "ui_star", "Level reached", str(int(stats["level"])))
    _stat_row(grid, "ui_clock", "Time survived", D.fmt_time(float(stats["time"])))
    if float(stats.get("pb_time", 0.0)) > 0.0:
        var pbd: float = float(stats["time"]) - float(stats["pb_time"])
        _stat_row(grid, "ui_clock", "Stage PB", "%s  (%s%s)" % [D.fmt_time(float(stats["pb_time"])), "-" if pbd <= 0.0 else "+", D.fmt_time(absf(pbd))])
    if float(stats.get("od_time", 0.0)) > 0.0:
        _stat_row(grid, "ui_clock", "Overdrive survived", D.fmt_time(float(stats["od_time"])))
    if bool(stats.get("chaos", false)):
        _stat_row(grid, "ui_skull", "CHAOS MODE", "+50% coins!")
    var muts: Array = stats.get("mutators", [])
    if not muts.is_empty():
        _stat_row(grid, "ui_bomb", "MUTATORS", "%d active" % muts.size())
    if int(stats.get("asc", 0)) > 0:
        _stat_row(grid, "ui_skull", "ASCENSION", "Lv %d" % int(stats["asc"]))
    if int(stats.get("asc_reward", 0)) > 0:
        _stat_row(grid, "ui_clock", "ASC BONUS", "+%d coins" % int(stats["asc_reward"]))
    if str(stats.get("seed", "")) != "":
        _stat_row(grid, "ui_clock", "SEED", str(stats["seed"]))
    if int(stats.get("endless_score", -1)) >= 0:
        _stat_row(grid, "ui_skull", "Endless score", "%d%s" % [int(stats["endless_score"]), "  NEW BEST!" if bool(stats.get("endless_best", false)) else ""])
    if bool(stats.get("rush", false)):
        _stat_row(grid, "ui_bomb", "BOSS RUSH GAUNTLET", "WIN!" if bool(stats.get("win", false)) else "defeated")
    if bool(stats.get("blitz", false)):
        _stat_row(grid, "ui_bomb", "BOSS BLITZ", "%d bosses  (+%d coins)" % [int(stats.get("blitz_kills", 0)), int(stats.get("blitz_bonus", 0))])
    if bool(stats.get("relic_rush", false)):
        _stat_row(grid, "ui_star", "RELIC RUSH", "started with %d relics" % D.RELIC_RUSH_N)
    if int(stats.get("odyssey", -1)) >= 0:
        _stat_row(grid, "ui_star", "ODYSSEY LEG %d" % (int(stats["odyssey"]) + 1), "CLEARED!" if bool(stats.get("win", false)) else "failed - checkpoint kept")
    var dm_id: String = str(stats.get("daily_mod", ""))
    if dm_id != "":
        var dm_name := dm_id
        for dme in D.DAILY_MODS:
            if str(dme["id"]) == dm_id:
                dm_name = str(dme["name"])
        _stat_row(grid, "ui_clock", "DAILY EVENT", dm_name)
    if int(stats.get("medal_reward", 0)) > 0:
        _stat_row(grid, "ui_star", "%s MEDAL!" % str(D.MEDAL_NAMES[int(stats.get("medal_tier", 1)) - 1]), "+%d coins" % int(stats["medal_reward"]))
    if stats.has("item_drop"):
        var idr: Dictionary = stats["item_drop"]
        _stat_row(grid, "nav_chest", "Item drop", str(idr.get("text", "")))
    _stat_row(grid, "nav_achieve", "Elites popped", str(int(stats["elites"])))
    var wd2: Dictionary = stats.get("wdmg", {})
    if not wd2.is_empty():
        var dl: String = dmg_line(wd2, 1)
        if dl != "":
            var top_icon := "w_gumdrop"
            var top_v := 0.0
            for k3 in wd2:
                if float(wd2[k3]) > top_v and D.WEAPONS.has(str(k3)):
                    top_v = float(wd2[k3])
                    top_icon = str(D.WEAPONS[str(k3)]["icon"])
            _stat_row(grid, top_icon, "Top damage", dl.trim_prefix("Damage: "))
    _count_to(_stat_row(grid, "p_purse", "Coins picked up", "+%d" % int(stats["coins_run"])), float(stats["coins_run"]), "+")
    _count_to(_stat_row(grid, "ui_gift", "Run bonus", "+%d" % int(stats["coins_bonus"])), float(stats["coins_bonus"]), "+")
    if int(stats.get("relics", 0)) > 0:
        _stat_row(grid, "relic:crit_lens", "Relics taken", str(int(stats.get("relics", 0))))
    if str(stats.get("build", "")) != "":
        _stat_row(grid, "w_top", "Final build", str(stats["build"]))
    body.add_child(panel)
    var total := Ui.label("+%d COINS" % int(stats["coins_total"]), 46, Color("ffd23f"), 12)
    total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    body.add_child(total)
    _count_to(total, float(stats["coins_total"]), "+", " COINS")
    if bool(stats.get("daily_claimed", false)):
        var dl := Ui.label("DAILY CHALLENGE! +%d coins" % int(stats.get("daily_reward", 0)), 26, Color("7fe066"), 7)
        dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(dl)
    if bool(stats.get("weekly_claimed", false)):
        var wl := Ui.label("WEEKLY CHALLENGE! +%d coins" % int(stats.get("weekly_reward", 0)), 26, Color("9b5de5"), 7)
        wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(wl)
    if bool(stats.get("plus_claimed", false)):
        var pl := Ui.label("DAILY GAUNTLET! +1 Rebirth token", 26, Color("ff9f43"), 7)
        pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(pl)
    if bool(stats.get("trial_done", false)):
        var tl2 := Ui.label("HERO TRIAL COMPLETE! +500 coins & Trial skin", 24, Color("ff9f43"), 7)
        tl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(tl2)
    var us: String = str(stats.get("unlocked_stage", ""))
    if us != "":
        var ul := Ui.label("NEW STAGE UNLOCKED:  %s" % str(D.stage(us)["name"]).to_upper(), 26, Color("ffd23f"), 8)
        ul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(ul)
    var ach: Array = stats.get("new_achievements", [])
    if not ach.is_empty():
        var names := []
        for id in ach:
            names.append(str(D.ACHIEVEMENTS[id]["name"]))
        var al := Ui.label("Achievement!  " + ", ".join(names), 24, Color("7fe066"), 7)
        al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(al)
    var kcs: Array = stats.get("kill_chests", [])
    if not kcs.is_empty():
        var kl := Ui.label("KILL MILESTONE CHEST!  " + "  ".join(kcs), 24, Color("ffd23f"), 7)
        kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(kl)
    if bool(stats.get("new_record_time", false)):
        var nrl := Ui.label("NEW RECORD TIME!", 30, Color("7fe066"), 9)
        nrl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(nrl)
    var nq: Array = stats.get("new_quests", [])
    if not nq.is_empty():
        var ql := Ui.label("QUEST COMPLETE!  " + ", ".join(nq), 23, Color("8fe066"), 7)
        ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(ql)
    if str(stats.get("weapon_goal", "")) != "":
        var wgl := Ui.label("WEAPON GOAL: starter win with %s! +100 coins" % str(stats["weapon_goal"]), 23, Color("7fe7ff"), 7)
        wgl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        wgl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(wgl)
    if bool(stats.get("rumble_record", false)):
        var rrl := Ui.label("NEW RUMBLE RECORD!  Best today: %s" % D.fmt_time(float(stats["time"])), 24, Color("7fe066"), 8)
        rrl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(rrl)
    elif bool(stats.get("rumble", false)) and bool(stats.get("win", false)):
        var rwl := Ui.label("CLOVER PARK RUMBLE WIN!", 24, Color("7fe066"), 8)
        rwl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(rwl)
    if bool(stats.get("crown_unlocked", false)):
        var cwl := Ui.label("SUGARPOCALYPSE CROWN UNLOCKED!", 28, Color("ffd23f"), 10)
        cwl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(cwl)
    if bool(stats.get("ending", false)):
        var gel := Ui.label("GAME COMPLETE!", 28, Color("ffd23f"), 10)
        gel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(gel)
    if bool(stats.get("ng", false)):
        var ngl := Ui.label("NG+ CLEAR!  (difficulty x%.1f, +50%% coins)" % D.NG_DIFF, 26, Color("ffb03c"), 9)
        ngl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(ngl)
    if bool(stats.get("speed_mode", false)) and bool(stats.get("win", false)):
        var spt := "SPEEDRUN  %s%s" % [D.fmt_time(float(stats["time"])), "  NEW PB!" if bool(stats.get("speedrun_record", false)) else ""]
        var spl: Array = stats.get("splits", [])
        if not spl.is_empty():
            var parts := []
            for spt2 in spl:
                parts.append(D.fmt_time(float(spt2)))
            spt += "   Splits: " + " | ".join(parts)
        var spll := Ui.label(spt, 24, Color("7fe7ff"), 8)
        spll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        spll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(spll)
    if int(stats.get("od_tier", 0)) > 0:
        var otl := Ui.label("OVERDRIVE TIER %d!  +%d coins" % [int(stats["od_tier"]), int(stats["od_tier"]) * D.OD_TIER_PAY], 24, Color("ffd23f"), 8)
        otl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(otl)
    if bool(stats.get("blitz", false)):
        var bll := Ui.label("BOSS BLITZ  -  %d bosses down!%s" % [int(stats.get("blitz_kills", 0)), "  NEW BEST!" if bool(stats.get("blitz_best", false)) else ""], 24, Color("ffd23f"), 8)
        bll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(bll)
    if int(stats.get("odyssey", -1)) >= 0 and bool(stats.get("win", false)):
        var odl_txt := "ODYSSEY COMPLETE!" if bool(stats.get("odyssey_done", false)) else "ODYSSEY LEG %d CLEARED!" % (int(stats["odyssey"]) + 1)
        if int(stats.get("odyssey_bonus", 0)) > 0:
            odl_txt += "  +%d coins" % int(stats["odyssey_bonus"])
        var odl := Ui.label(odl_txt, 24, Color("ffd23f"), 8)
        odl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        body.add_child(odl)
    _last_stats = stats
    var cprow := Ui.hbox(10)
    cprow.alignment = BoxContainer.ALIGNMENT_CENTER
    var cpb := Ui.button("COPY RESULT", Color("8a9bb8"), 240.0, 58.0, 18)
    cpb.pressed.connect(_on_copy_result.bind(cpb))
    cprow.add_child(cpb)
    body.add_child(cprow)
    var row := Ui.hbox(20)
    row.alignment = BoxContainer.ALIGNMENT_CENTER
    row.position = Vector2(0.0, col.size.y - 104.0)
    row.size = Vector2(620.0, 104.0)
    var retry := Ui.button("Retry", Color("4caf50"), 260.0, 104.0, 34)
    retry.pressed.connect(_on_retry_pressed)
    row.add_child(retry)
    var back := Ui.button("Return", Color("4fa3f7"), 260.0, 104.0, 34)
    back.pressed.connect(_on_return_pressed)
    row.add_child(back)
    col.add_child(row)
    results_box = box
    _pop(col, box)

func _stat_row(parent: Control, icon: String, label_txt: String, val: String) -> Label:
    # The value column expands, right-aligns and word-wraps, so long values (Final build, Item drop...)
    # never widen the panel past the 620px column (which pushed the stats off-centre).
    var h := Ui.hbox(12)
    h.add_child(Ui.icon_rect(icon, 42.0))
    var l := _dark(label_txt, 27)
    h.add_child(l)
    var vl := _dark(val, 29, Color("2b2140"))
    vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    h.add_child(vl)
    parent.add_child(h)
    return vl

func _on_copy_result(btn: Button) -> void:
    var s: Dictionary = _last_stats
    if s.is_empty():
        return
    var txt := "Horde!.io - %s as %s: %s, %d kills, Lv %d, %s, %d coins, seed %s" % [
        str(D.stage(str(s.get("stage", "clover_park")))["name"]), str(D.hero(str(s.get("hero", "pip")))["name"]),
        "WIN" if bool(s.get("win", false)) else "defeat", int(s.get("kills", 0)), int(s.get("level", 1)),
        D.fmt_time(float(s.get("time", 0.0))), int(s.get("coins_total", 0)), str(s.get("seed", ""))]
    DisplayServer.clipboard_set(txt)
    btn.text = "COPIED!"

func _on_retry_pressed() -> void:
    if _cb_retry.is_valid():
        _cb_retry.call()

func _on_return_pressed() -> void:
    if _cb_return.is_valid():
        _cb_return.call()


# ------------------------------------------------------------ cheat panel (in run)
const XP_MULTS := [1, 2, 5, 10]
const SPEEDS := [0.5, 0.75, 1.0, 1.5, 2.0, 2.5, 3.0]

func show_cheat_panel(run_ref) -> void:
    hide_cheat_panel()
    _cheat_run = run_ref
    var vs := _vs()
    var box := Control.new()
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var dim := ColorRect.new()
    dim.color = Color(0.05, 0.04, 0.1, 0.5)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    box.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := Ui.panel(Color("fff3b0"), 16.0, "panel")
    panel.position = Vector2(vs.x * 0.5 - 316.0, 110.0)
    panel.custom_minimum_size = Vector2(632, 0)
    box.add_child(panel)
    cheat_list = Ui.vbox(8)
    panel.add_child(cheat_list)
    root.add_child(box)
    box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    cheat_box = box
    _fill_cheat_list()

func _fill_cheat_list() -> void:
    for c in cheat_list.get_children():
        cheat_list.remove_child(c)
        c.queue_free()
    var head := Ui.hbox(10)
    head.add_child(Ui.label("CHEATS", 34, Color("ffe066"), 10))
    var sp := Ui.spacer(0, 0)
    sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(sp)
    var close := Ui.button("Close [~]", Color("8a9bb8"), 184.0, 70.0, 21)
    close.pressed.connect(hide_cheat_panel)
    head.add_child(close)
    cheat_list.add_child(head)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 8)
    cheat_list.add_child(grid)
    var god: bool = bool(Save.cheat("god", false))
    var oh: bool = bool(Save.cheat("one_hit", false))
    var xm: int = int(Save.cheat("xp_mult", 1))
    var gm: int = int(Save.cheat("gold_mult", 1))
    var gs: float = float(Save.cheat("game_speed", 1.0))
    var ua: bool = bool(Save.cheat("unlock_all", false))
    _add_cheat(grid, "God Mode: %s" % ("ON" if god else "OFF"), god, _toggle_cheat.bind("god", not god))
    _add_cheat(grid, "One-Hit Kills: %s" % ("ON" if oh else "OFF"), oh, _toggle_cheat.bind("one_hit", not oh))
    _add_cheat(grid, "XP x%d" % xm, xm > 1, _cycle_cheat.bind("xp_mult", xm))
    _add_cheat(grid, "Gold x%d" % gm, gm > 1, _cycle_cheat.bind("gold_mult", gm))
    _add_cheat(grid, "Speed: %sx" % str(gs), gs != 1.0, _cycle_cheat.bind("game_speed", gs))
    _add_cheat(grid, "Unlock All: %s" % ("ON" if ua else "OFF"), ua, _toggle_cheat.bind("unlock_all", not ua))
    _add_cheat(grid, "+10 Levels", true, _run_action.bind("levels"))
    _add_cheat(grid, "Heal to Full", true, _run_action.bind("heal"))
    _add_cheat(grid, "Summon Boss", true, _run_action.bind("boss"))
    _add_cheat(grid, "Clear Wave", true, _run_action.bind("clear_wave"))
    _add_cheat(grid, "Kill All", true, _run_action.bind("kill_all"))
    _add_cheat(grid, "Complete Run", true, _run_action.bind("complete"))
    _add_cheat(grid, "+5000 Coins", true, _give_coins)
    _add_cheat(grid, "Pick Any Upgrade...", true, _open_browser)

func _add_cheat(grid: GridContainer, text: String, on: bool, cb: Callable) -> void:
    var b := Ui.button(text, Color("4caf50") if on else Color("8a9bb8"), 300.0, 72.0, 22)
    b.pressed.connect(cb)
    grid.add_child(b)

func _toggle_cheat(key: String, v: bool) -> void:
    Save.set_cheat(key, v)
    _fill_cheat_list()

func _cycle_cheat(key: String, cur) -> void:
    if key == "xp_mult" or key == "gold_mult":
        var idx := XP_MULTS.find(int(cur))
        Save.set_cheat(key, XP_MULTS[(idx + 1) % XP_MULTS.size()])
    else:
        var idx2 := SPEEDS.find(float(cur))
        var nv: float = SPEEDS[(idx2 + 1) % SPEEDS.size()]
        Save.set_cheat("game_speed", nv)
        Engine.time_scale = nv
    _fill_cheat_list()

func _run_action(action: String) -> void:
    if _cheat_run != null:
        _cheat_run.cheat_action(action)
    if action == "levels":
        hide_cheat_panel()

func _give_coins() -> void:
    Save.add_coins(5000)
    Audio.play("purchase")
    if _cheat_run != null and _cheat_run.hud != null:
        _cheat_run.hud.mark_dirty()

func _open_browser() -> void:
    if _cheat_run != null:
        show_upgrade_browser(_cheat_run)


# ------------------------------------------------------------ upgrade browser
func show_upgrade_browser(run_ref) -> void:
    hide_browser()
    _cheat_run = run_ref
    var vs := _vs()
    var box := Control.new()
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var dim := ColorRect.new()
    dim.color = Color(0.05, 0.04, 0.1, 0.62)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    box.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := Ui.panel(Color.WHITE, 14.0, "panel")
    panel.position = Vector2(vs.x * 0.5 - 330.0, 80.0)
    panel.custom_minimum_size = Vector2(660, vs.y - 160.0)
    box.add_child(panel)
    var v := Ui.vbox(6)
    panel.add_child(v)
    var head := Ui.hbox(10)
    head.add_child(_dark("PICK ANY UPGRADE", 30, Color("2b2140")))
    var sp := Ui.spacer(0, 0)
    sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(sp)
    var close := Ui.button("Close", Color("8a9bb8"), 146.0, 70.0, 21)
    close.pressed.connect(hide_browser)
    head.add_child(close)
    v.add_child(head)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    scroll.custom_minimum_size = Vector2(620, vs.y - 340.0)
    v.add_child(scroll)
    browser_list = Ui.vbox(6)
    browser_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(browser_list)
    root.add_child(box)
    box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    browser_box = box
    _fill_browser()

func _fill_browser() -> void:
    for c in browser_list.get_children():
        browser_list.remove_child(c)
        c.queue_free()
    if _cheat_run == null:
        return
    var pl = _cheat_run.player
    for id in D.WEAPON_ORDER:
        var def: Dictionary = D.WEAPONS[id]
        var ow = _cheat_run._owned_weapon(id)
        var state_txt := "not owned"
        var can := true
        if ow != null:
            var ev := int(ow["evo"])
            state_txt = "EVOLVED" if ev == 1 else ("MUTATED" if ev == 2 else "Lv %d" % int(ow["lvl"]))
            can = ev == 0
        _browser_row(id, "w", str(def["icon"]), str(def["name"]), state_txt, can)
    for id in D.PASSIVE_ORDER:
        var pdef: Dictionary = D.PASSIVES[id]
        var lv := int(pl.passives.get(id, 0))
        _browser_row(id, "p", str(pdef["icon"]), str(pdef["name"]), "Lv %d / %d" % [lv, int(pdef["max"])], lv < int(pdef["max"]))

func _browser_row(id: String, kind: String, icon: String, name_txt: String, state_txt: String, can: bool) -> void:
    var row := Ui.hbox(8)
    row.add_child(Ui.icon_rect(icon, 52.0))
    var nm := _dark(name_txt, 22, Color("2b2140"))
    nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(nm)
    row.add_child(_dark(state_txt, 19, Color("5a4a7a")))
    var b := Ui.button("+1", Color("4fb85a"), 112.0, 70.0, 21)
    b.disabled = not can
    b.pressed.connect(_browser_grant.bind(kind, id))
    row.add_child(b)
    browser_list.add_child(row)

func _browser_grant(kind: String, id: String) -> void:
    if _cheat_run != null:
        _cheat_run.grant(kind, id)
        Audio.play("card_pick")
    _fill_browser()

# ------------------------------------------------------------ toast
func toast(text: String) -> void:
    toast_lbl.text = text
    toast_lbl.modulate.a = 1.0
    if _toast_tw != null and _toast_tw.is_valid():
        _toast_tw.kill()
    _toast_tw = create_tween()
    _toast_tw.tween_interval(1.5)
    _toast_tw.tween_property(toast_lbl, "modulate:a", 0.0, 0.4)

