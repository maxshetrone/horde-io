extends CanvasLayer
## Meta screens: title, heroes, stages, upgrades, chests, missions, achievements, settings.

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")
const Ui = preload("res://scripts/ui.gd")
const Mods = preload("res://scripts/mods.gd")

var app
var root: Control
var content: Control
var cur := ""
var settings_tab := "audio"
var upg_tab := "gear"
var ach_tab := "awards"
var items_slot := "armor"
var items_msg := ""
var items_focus := ""
var seed_text := ""
var _confirm_scrap := ""
var boss_pick_idx := 0
var rush_tier_sel := 0
var rebinding := ""
var _keys_msg := ""
var _save_msg := ""
var _cur_scroll: ScrollContainer = null
var _saved_scroll := {}
var _scroll_restore_t := -1
var _scroll_restore_val := 0
var _swipe_state := 0
var _swipe_idx := -1
var _swipe_start := Vector2.ZERO
var _swipe_scroll0 := 0
var _swipe_synth := false
var sb_stage_i := 0
var sb_hero_i := 0
var sb_weapon_i := 0
var sb_chaos := false
const BIOME_TITLES := {"grass": "CLOVER MEADOWS", "street": "CITY STREETS", "sand": "SCORCHED DESERT", "snow": "FROZEN NORTH", "lava": "INFERNO", "marsh": "THE MARSH", "toy": "TOY WORKS", "sky": "SKY KINGDOM", "castle": "CASTLE OF SHADOWS", "candy": "CANDY KINGDOM", "moon": "THE MOON", "crystal": "CRYSTAL CAVERNS"}
var last_reward: Dictionary = {}
var last_roll_text := ""
var _confirm_reset := false
var _confirm_reset_all := false
var _confirm_rebirth := false
var _confirm_respec := false

func _ready() -> void:
    layer = 20
    process_mode = Node.PROCESS_MODE_ALWAYS
    root = Control.new()
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var grad := Gradient.new()
    grad.set_color(0, Color("63ccff"))
    grad.set_color(1, Color("d6f6ff"))
    var gt := GradientTexture2D.new()
    gt.gradient = grad
    gt.fill_from = Vector2(0, 0)
    gt.fill_to = Vector2(0, 1)
    gt.width = 32
    gt.height = 64
    var bg := TextureRect.new()
    bg.texture = gt
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_SCALE
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    content = Control.new()
    content.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(content)
    content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _vs() -> Vector2:
    return get_viewport().get_visible_rect().size

func _clear() -> void:
    if _cur_scroll != null and is_instance_valid(_cur_scroll) and cur != "":
        _saved_scroll[cur] = _cur_scroll.scroll_vertical
    _cur_scroll = null
    _swipe_state = 0
    _swipe_idx = -1
    for c in content.get_children():
        content.remove_child(c)
        c.queue_free()

## Applies a remembered scroll position a couple of frames after a rebuild (containers
## need one layout pass before scroll_vertical sticks).
func _process(_delta: float) -> void:
    if _scroll_restore_t > 0:
        _scroll_restore_t -= 1
        if _scroll_restore_t == 0 and _cur_scroll != null and is_instance_valid(_cur_scroll):
            _cur_scroll.scroll_vertical = _scroll_restore_val

var _nav_tw: Tween

func show_screen(name: String) -> void:
    var same := name == cur
    if name != "items":
        _confirm_scrap = ""
    cur = name
    _confirm_reset = false
    _confirm_reset_all = false
    _confirm_rebirth = false
    _confirm_respec = false
    _clear()
    if name == "missions":
        Save.ensure_daily()
        Save.ensure_wquests()
    match name:
        "title":
            _build_title()
        "heroes":
            _build_heroes()
        "stages":
            _build_stages()
        "modes":
            _build_modes()
        "upgrades":
            _build_upgrades()
        "items":
            _build_items()
        "chests":
            _build_chests()
        "missions":
            _build_missions()
        "achievements":
            _build_achievements()
        "settings":
            _build_settings()
    if not same and not Save.selftest:
        if _nav_tw != null and _nav_tw.is_valid():
            _nav_tw.kill()
        content.modulate.a = 0.0
        content.position = Vector2(46.0, 0.0)
        _nav_tw = create_tween()
        _nav_tw.set_parallel(true)
        _nav_tw.tween_property(content, "modulate:a", 1.0, 0.16)
        _nav_tw.tween_property(content, "position", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    if not Save.selftest and Input.get_connected_joypads().size() > 0:
        ensure_focus.call_deferred()

## Gamepad/keyboard focus: put the focus ring on the first usable button of the screen
## so D-pad / left stick can move around and A / Enter activates.
func ensure_focus() -> void:
    var fo := get_viewport().gui_get_focus_owner()
    if fo != null and is_ancestor_of(fo) and fo.is_visible_in_tree():
        return
    var b := _first_button(content)
    if b != null:
        b.grab_focus()

func _first_button(n: Node) -> Button:
    for c in n.get_children():
        if c is Button and not (c as Button).disabled and (c as Button).is_visible_in_tree():
            return c
        var r := _first_button(c)
        if r != null:
            return r
    return null

func open_settings_tab(tab: String) -> void:
    settings_tab = tab
    if cur == "settings":
        _clear()
        _build_settings()

func _dark(text: String, fsize: int, color: Color = Color("2b2140")) -> Label:
    var l := Ui.label(text, fsize, color, 0)
    l.label_settings.outline_size = 0
    l.label_settings.shadow_size = 0
    return l

func _header(title: String, back: String = "title") -> void:
    var vs := _vs()
    var h := Ui.hbox(14)
    h.position = Vector2(16, 16)
    h.size = Vector2(vs.x - 32.0, 92)
    content.add_child(h)
    var b := Ui.button("<", Color("8fd0ff"), 84.0, 84.0, 40, "back")
    b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    b.pressed.connect(_go_back.bind(back))
    h.add_child(b)
    var tl := Ui.label(title, 42, Color.WHITE, 12)
    tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    h.add_child(tl)
    var pill := Ui.panel(Color("ffd23f"), 12.0, "pill")
    pill.custom_minimum_size = Vector2(176, 60)
    pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    var ph := Ui.hbox(8)
    ph.add_child(Ui.tex_rect(Sp.tex("items", "coin"), 34.0))
    ph.add_child(Ui.label(str(Save.coins()), 27, Color.WHITE, 8))
    pill.add_child(ph)
    h.add_child(pill)

func _go_back(target: String) -> void:
    app.goto(target)

func _scroll(y: float, bottom_pad: float = 24.0) -> ScrollContainer:
    var vs := _vs()
    var sc := ScrollContainer.new()
    sc.position = Vector2(18, y)
    sc.size = Vector2(vs.x - 36.0, vs.y - y - bottom_pad)
    sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    # Swiping is handled by screens._input (works from anywhere in the list, touch + mouse).
    # Keep the native touch scavenging inert so it can't fight the swipe gesture.
    sc.scroll_deadzone = 16
    # Invisible scrollbar: no bar is drawn and it takes zero width; wheel still works.
    var vb := sc.get_v_scroll_bar()
    var sb_empty := StyleBoxEmpty.new()
    for sname in ["scroll", "scroll_focus", "grabber", "grabber_highlight", "grabber_pressed"]:
        vb.add_theme_stylebox_override(sname, sb_empty)
    content.add_child(sc)
    _cur_scroll = sc
    if _saved_scroll.has(cur) and int(_saved_scroll[cur]) > 0:
        _scroll_restore_val = int(_saved_scroll[cur])
        _scroll_restore_t = 2
    return sc

## Press-hold-swipe scrolling for every menu list (touch + mouse drag), no scrollbar.
## Runs before GUI input, so a swipe works even when it starts on top of a button; short
## presses still reach the buttons. Once the deadzone is crossed the pending press is
## cancelled with a far-away synthetic release so swiping never clicks anything.
func _input(event: InputEvent) -> void:
    if _swipe_synth or not visible or _cur_scroll == null or not is_instance_valid(_cur_scroll):
        return
    var rect := _cur_scroll.get_global_rect()
    if event is InputEventScreenTouch:
        if event.pressed:
            if _swipe_state == 0 and rect.has_point(event.position):
                _swipe_state = 1
                _swipe_idx = event.index
                _swipe_start = event.position
                _swipe_scroll0 = _cur_scroll.scroll_vertical
        elif _swipe_state != 0 and event.index == _swipe_idx:
            if _swipe_state == 2:
                get_viewport().set_input_as_handled()
                _cancel_swipe_press(true)
            _swipe_state = 0
            _swipe_idx = -1
    elif event is InputEventScreenDrag:
        if _swipe_state != 0 and event.index == _swipe_idx:
            _swipe_move(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            if _swipe_state == 0 and rect.has_point(event.position):
                _swipe_state = 1
                _swipe_idx = -1
                _swipe_start = event.position
                _swipe_scroll0 = _cur_scroll.scroll_vertical
        elif _swipe_state != 0 and _swipe_idx == -1:
            if _swipe_state == 2:
                get_viewport().set_input_as_handled()
                _cancel_swipe_press(false)
            _swipe_state = 0
    elif event is InputEventMouseMotion:
        if _swipe_state != 0 and _swipe_idx == -1 and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
            _swipe_move(event.position)

func _swipe_move(pos: Vector2, mark := true) -> void:
    if _cur_scroll == null or not is_instance_valid(_cur_scroll):
        return
    var d := pos - _swipe_start
    if _swipe_state == 1:
        if absf(d.y) < 14.0:
            if absf(d.x) > 60.0:
                _swipe_state = 0
            return
        if absf(d.x) > absf(d.y):
            _swipe_state = 0
            return
        _swipe_state = 2
    _cur_scroll.scroll_vertical = int(_swipe_scroll0 - d.y)
    if mark:
        get_viewport().set_input_as_handled()

## Release the control that received the original press far outside the screen so a swipe
## that started on a button never counts as a click.
func _cancel_swipe_press(touch: bool) -> void:
    _swipe_synth = true
    if touch:
        var st := InputEventScreenTouch.new()
        st.index = _swipe_idx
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
    _swipe_synth = false

func _open_settings_cheats() -> void:
    app.goto("settings")
    open_settings_tab("cheats")


# ------------------------------------------------------------ title
func _build_title() -> void:
    var vs := _vs()
    var W := vs.x
    var H := vs.y
    var burst := Ui.tex_rect(Sp.kit("logo_burst"), 600.0, 360.0)
    burst.position = Vector2(W * 0.5 - 300.0, 50.0)
    burst.size = Vector2(600, 360)
    content.add_child(burst)
    var logo := Ui.label("HORDE!.io", 90, Color.WHITE, 24)
    logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    logo.position = Vector2(0, 136)
    logo.size = Vector2(W, 120)
    content.add_child(logo)
    if not Updater.available.is_empty():
        var ubtn := Ui.button("UPDATE v%s" % str(Updater.available.get("version", "")), Color("ff9f43"), 220.0, 58.0, 20)
        ubtn.position = Vector2(14, 16)
        ubtn.size = Vector2(220.0, 58.0)
        ubtn.pressed.connect(_update_pressed)
        content.add_child(ubtn)
    var sub := Ui.panel(Color("ff6fae"), 10.0, "pill")
    sub.position = Vector2(W * 0.5 - 240.0, 258)
    sub.custom_minimum_size = Vector2(480, 58)
    sub.size = Vector2(480, 58)
    var sl := Ui.label("tiny blobs, big hordes", 34, Color.WHITE, 10)
    sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_child(sl)
    content.add_child(sub)
    var hero_id: String = Save.hero_selected()
    var mascot := Ui.tex_rect(Sp.hero_tex(hero_id, 0), 300.0, 300.0)
    mascot.position = Vector2(W * 0.5 - 150.0, 326.0)
    mascot.size = Vector2(300, 300)
    mascot.modulate = Save.skin_tint(hero_id)
    content.add_child(mascot)
    var tsel: String = Save.title_text()
    var ms := _dark("%s  -  %s%s" % [str(D.hero(hero_id)["name"]), str(D.stage(Save.stage_selected())["name"]), ("  -  " + tsel) if tsel != "" else ""], 24, Color("2b2140"))
    ms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ms.position = Vector2(0, 606)
    ms.size = Vector2(W, 34)
    content.add_child(ms)
    var play := Ui.button("PLAY!", Color("4caf50"), 420.0, 128.0, 56)
    play.position = Vector2(W * 0.5 - 210.0, 652)
    play.size = Vector2(420.0, 128.0)
    play.pressed.connect(_go_to.bind("stages"))
    content.add_child(play)
    var grid := GridContainer.new()
    grid.columns = 4
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 10)
    grid.position = Vector2(W * 0.5 - 339.0, 812)
    content.add_child(grid)
    _title_nav(grid, "nav_hero", "Heroes", Color("ff9f43"), "heroes")
    _title_nav(grid, "nav_stage", "Stages", Color("5fc77a"), "stages")
    _title_nav(grid, "nav_upgrade", "Upgrades", Color("ffb03c"), "upgrades")
    _title_nav(grid, "nav_chest", "Chests", Color("e8a83c"), "chests")
    _title_nav(grid, "i_ring", "Items", Color("2ec4b6"), "items")
    _title_nav(grid, "nav_mission", "Missions", Color("5fa8e8"), "missions")
    _title_nav(grid, "nav_achieve", "Awards", Color("ff6fae"), "achievements")
    _title_nav(grid, "nav_settings", "Settings", Color("8a9bb8"), "settings")
    var pill := Ui.panel(Color("ffd23f"), 12.0, "pill")
    pill.position = Vector2(W - 198.0, 16)
    pill.custom_minimum_size = Vector2(180, 56)
    pill.size = Vector2(180, 56)
    var ph := Ui.hbox(8)
    ph.add_child(Ui.tex_rect(Sp.tex("items", "coin"), 34.0))
    ph.add_child(Ui.label(str(Save.coins()), 26, Color.WHITE, 7))
    pill.add_child(ph)
    content.add_child(pill)
    if OS.has_feature("web"):
        var fsb := Ui.button("FULLSCREEN", Color("4fa3f7"), 214.0, 56.0, 15)
        fsb.position = Vector2(14, 16)
        fsb.size = Vector2(214.0, 56.0)
        fsb.pressed.connect(_title_fullscreen)
        Ui.tip(fsb, "Toggle fullscreen in the browser")
        content.add_child(fsb)
    var ver := Ui.label("v%s - offline build" % D.VERSION, 18, Color(1, 1, 1, 0.9), 5)
    ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ver.position = Vector2(0, H - 40.0)
    ver.size = Vector2(W, 26)
    content.add_child(ver)
    var cheat_b := Ui.button("CHEATS", Color("9b5de5"), 176.0, 72.0, 20)
    cheat_b.position = Vector2(W * 0.5 - 214.0, H - 138.0)
    cheat_b.size = Vector2(176.0, 72.0)
    cheat_b.pressed.connect(_open_settings_cheats)
    content.add_child(cheat_b)
    var quit_b := Ui.button("QUIT", Color("ff5f6f"), 240.0, 72.0, 24)
    quit_b.position = Vector2(W * 0.5 - 26.0, H - 138.0)
    quit_b.size = Vector2(240.0, 72.0)
    quit_b.pressed.connect(_quit_pressed)
    content.add_child(quit_b)

func _title_fullscreen() -> void:
    Audio.play("click")
    app.toggle_fullscreen()

func _quit_pressed() -> void:
    Audio.play("back")
    app.quit_game()

func _title_nav(grid: GridContainer, icon: String, text: String, color: Color, target: String) -> void:
    var nb := Ui.nav_button(icon, text, color, 162.0, 150.0)
    nb.pressed.connect(_go_to.bind(target))
    grid.add_child(nb)

func _go_to(target: String) -> void:
    app.goto(target)

# ------------------------------------------------------------ heroes
func _build_heroes() -> void:
    _header("HEROES")
    var sc := _scroll(122.0)
    var list := Ui.vbox(12)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var pcard := Ui.panel(Color("e0f4ea"), 12.0)
    var prow := Ui.hbox(10)
    pcard.add_child(prow)
    var psel: String = Save.pet_selected()
    if psel != "" and D.PETS.has(psel):
        prow.add_child(Ui.tex_rect(Sp.tex("pets", psel), 60.0))
    else:
        prow.add_child(Ui.icon_rect("ui_gift", 44.0))
    var pv := Ui.vbox(1)
    pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    prow.add_child(pv)
    pv.add_child(_dark("COMPANION: %s" % ("None" if psel == "" else str(D.PETS[psel]["name"])), 21, Color("2b2140")))
    var pdesc := "Pets unlock from stage clears, Gold medals, the gauntlet, Rebirth and mastery. Manage them in Upgrades > Pets."
    if psel != "":
        pdesc = str(D.PETS[psel]["desc"]) + "  (or CYCLE)"
    var pdl := _dark(pdesc, 14, Color("5a4a7a"))
    pdl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pv.add_child(pdl)
    if psel != "" and D.PETS.has(psel):
        pv.add_child(_dark("Pet Lv %d  (%d / %d XP to next level)" % [Save.pet_level(psel), Save.pet_xp(psel) % D.PET_XP_STEP, D.PET_XP_STEP], 13, Color("b06e10")))
        if D.PETS[psel].has("ability"):
            var pab := _dark("Ability: %s" % str(D.PETS[psel]["ability"]), 13, Color("2e7ab0"))
            pab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            pv.add_child(pab)
    var pbtn := Ui.button("CYCLE", Color("4fb85a"), 120.0, 62.0, 17)
    pbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    pbtn.pressed.connect(_cycle_pet)
    prow.add_child(pbtn)
    list.add_child(pcard)
    for h in D.HEROES:
        var unlocked: bool = Save.hero_unlocked(h["id"])
        var selected: bool = Save.hero_selected() == h["id"]
        var card := Ui.panel(Color.WHITE, 16.0)
        var row := Ui.hbox(12)
        card.add_child(row)
        var portrait := Ui.tex_rect(Sp.hero_tex(h["id"], 0), 104.0, 104.0)
        portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        if not unlocked:
            portrait.modulate = Color(0.2, 0.18, 0.3, 0.85)
        else:
            portrait.modulate = Save.skin_tint(str(h["id"]))
        row.add_child(portrait)
        var v := Ui.vbox(2)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        v.add_child(Ui.label(str(h["name"]), 28, h["color"], 9))
        var tr := _dark("%s: %s" % [str(h["trait_name"]), str(h["trait"])], 19, Color("2b2140"))
        tr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(tr)
        var ud: Dictionary = h.get("ult", {})
        if not ud.is_empty():
            var ul := _dark("ULT - %s: %s" % [str(ud.get("name", "")), str(ud.get("desc", ""))], 15, Color("7a4ee0"))
            ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            v.add_child(ul)
        var srow := Ui.hbox(10)
        for st3 in [["HP", float(h["hp"]) / 130.0, Color("4fe066")], ["DMG", float(h["dmg"]) / 1.25, Color("ff9f43")], ["SPD", (float(h["speed"]) - 230.0) / 60.0, Color("4fa3f7")]]:
            var sv3 := Ui.vbox(1)
            sv3.add_child(_dark(str(st3[0]), 12, Color("5a4a7a")))
            var bar3 := Ui.Bar.new(88.0, 11.0, st3[2])
            bar3.set_ratio(clampf(float(st3[1]), 0.06, 1.0))
            sv3.add_child(bar3)
            srow.add_child(sv3)
        v.add_child(srow)
        var swid: String = str(h["weapon"])
        if unlocked:
            swid = Save.starter_pick(str(h["id"]))
        var wdef: Dictionary = D.WEAPONS[swid]
        var wr := Ui.hbox(6)
        wr.add_child(Ui.icon_rect(str(wdef["icon"]), 32.0))
        wr.add_child(_dark("Starts with %s" % str(wdef["name"]), 17, Color("5a4a7a")))
        if unlocked and Save.starter_options(str(h["id"])).size() > 1:
            var swb := Ui.button("SWAP", Color("4fa3f7"), 84.0, 42.0, 12)
            swb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            swb.pressed.connect(_cycle_starter.bind(str(h["id"])))
            Ui.tip(swb, "Weapon affinity: any weapon at Mastery Lv 3+ can be this hero's starter")
            wr.add_child(swb)
        v.add_child(wr)
        var bl := _dark(str(h["bio"]), 16, Color("6a5a8a"))
        bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(bl)
        var mrow2 := Ui.hbox(6)
        mrow2.add_child(Ui.icon_rect("ui_star", 26.0))
        mrow2.add_child(_dark("Mastery Lv %d  (%d XP)" % [Save.mastery_level(str(h["id"])), Save.mastery_xp(str(h["id"]))], 16, Color("7a4ee0")))
        v.add_child(mrow2)
        if unlocked:
            var skin_i: int = Save.skin_selected(str(h["id"]))
            var skin_row := Ui.hbox(6)
            var sbtn := Ui.button("Skin: %s" % str(D.SKIN_NAMES[skin_i]), Color("9b5de5") if skin_i > 0 else Color("8a9bb8"), 176.0, 50.0, 15)
            sbtn.pressed.connect(_cycle_skin.bind(str(h["id"])))
            skin_row.add_child(sbtn)
            if not Save.skin_unlocked(str(h["id"]), 3):
                var nb2 := Ui.button("NEON %d" % D.SKIN_SHOP_COST, Color("2ec4b6"), 148.0, 50.0, 14)
                nb2.pressed.connect(_buy_skin.bind(str(h["id"]), 3))
                Ui.tip(nb2, "Buy the Neon skin for %d coins" % D.SKIN_SHOP_COST)
                skin_row.add_child(nb2)
            v.add_child(skin_row)
            var tdone: bool = Save.trial_done(str(h["id"]))
            var tbtn := Ui.button("TRIAL: DONE" if tdone else "HERO TRIAL", Color("4caf50") if tdone else Color("ff9f43"), 240.0, 50.0, 15)
            if tdone:
                tbtn.disabled = true
            else:
                tbtn.pressed.connect(_start_trial.bind(str(h["id"])))
            Ui.tip(tbtn, "Win %s as %s in Chaos Mode for the Trial skin + 500 coins" % [str(D.stage(Save.trial_stage(str(h["id"])))["name"]), str(h["name"])])
            v.add_child(tbtn)
        else:
            v.add_child(_dark("Skins unlock at Mastery Lv 4 & 8", 14, Color("8a8fa8")))
        var btn: Button
        if selected:
            btn = Ui.button("SELECTED", Color("4caf50"), 150.0, 78.0, 20)
            btn.disabled = true
        elif unlocked:
            btn = Ui.button("Select", Color("4fa3f7"), 150.0, 78.0, 23)
            btn.pressed.connect(_select_hero.bind(str(h["id"])))
        else:
            btn = Ui.button(str(int(h["cost"])), Color("ffb03c"), 150.0, 78.0, 23)
            btn.icon = Sp.tex("items", "coin")
            btn.expand_icon = true
            btn.add_theme_constant_override("icon_max_width", 30)
            btn.pressed.connect(_buy_hero.bind(str(h["id"])))
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        row.add_child(btn)
        list.add_child(card)

func _select_hero(id: String) -> void:
    if Save.select_hero(id):
        Audio.play("card_pick")
    show_screen("heroes")

func _cycle_skin(id: String) -> void:
    Audio.play("click")
    Save.cycle_skin(id)
    show_screen("heroes")

func _claim_wquest(idx: int) -> void:
    if Save.claim_wquest(idx):
        Audio.play("purchase")
        show_screen("missions")

func _set_pet(pid: String) -> void:
    if Save.select_pet(pid):
        Audio.play("card_pick")
        show_screen("upgrades")

func _cycle_pet() -> void:
    Audio.play("click")
    Save.cycle_pet()
    show_screen("heroes")

func _buy_hero(id: String) -> void:
    if Save.unlock_hero(id):
        Audio.play("purchase")
        show_screen("heroes")
        app.show_hero_unlock_scene(id)
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")


# ------------------------------------------------------------ stages
func _build_stages() -> void:
    _header("STAGES")
    var vs := _vs()
    var mbtn := Ui.button("MODES", Color("ffb03c"), 168.0, 64.0, 24)
    mbtn.position = Vector2(18, 116)
    mbtn.size = Vector2(168.0, 64.0)
    mbtn.pressed.connect(_open_modes)
    Ui.tip(mbtn, "Special modes: Daily Gauntlet, Rumble, Speedrun, Weekly, Boss Rush, Boss Blitz, Relic Rush, Odyssey, Boss Practice, Sandbox...")
    content.add_child(mbtn)
    var chaos_on: bool = Save.chaos_on()
    var chaos_ok: bool = Save.chaos_unlocked()
    var chb := Ui.button(("CHAOS: %s" % ("ON" if chaos_on else "OFF")) if chaos_ok else "CHAOS", (Color("ff5f6f") if chaos_on else Color("8a9bb8")) if chaos_ok else Color("6a6f88"), 128.0, 64.0, 15 if chaos_ok else 15)
    chb.position = Vector2(194, 116)
    chb.size = Vector2(128.0, 64.0)
    if chaos_ok:
        chb.pressed.connect(_toggle_chaos)
    else:
        chb.disabled = true
        Ui.tip(chb, "Clear Sunny Dunes to unlock Chaos Mode")
    content.add_child(chb)
    var nghb := Ui.button(("NG+: %s" % ("ON" if Save.ng_on() else "OFF")) if bool(Save.data["ending"]) else "NG+", (Color("ffb03c") if Save.ng_on() else Color("8a9bb8")) if bool(Save.data["ending"]) else Color("6a6f88"), 122.0, 64.0, 15)
    nghb.position = Vector2(328, 116)
    nghb.size = Vector2(122.0, 64.0)
    if bool(Save.data["ending"]):
        nghb.pressed.connect(_toggle_ng)
    else:
        nghb.disabled = true
        Ui.tip(nghb, "Clear Sugar Spire (the ending) to unlock NG+")
    content.add_child(nghb)
    # DAILY: pinned right, always visible while the stage grid scrolls.
    var dc: Dictionary = Save.daily_challenge()
    var dbtn2: Button
    if bool(dc["done"]):
        dbtn2 = Ui.button("DAILY DONE", Color("4fb85a"), 232.0, 64.0, 20)
        dbtn2.disabled = true
    else:
        dbtn2 = Ui.button("DAILY!", Color("ff5f6f"), 232.0, 64.0, 26)
        dbtn2.pressed.connect(_start_daily.bind(dc))
    dbtn2.position = Vector2(vs.x - 18.0 - 232.0, 116)
    dbtn2.size = Vector2(232.0, 64.0)
    var dmod0: Dictionary = Save.daily_modifier()
    Ui.tip(dbtn2, "Daily Challenge: %s with %s\nTODAY'S EVENT: %s (%s)\nWin for +%d coins (once per day)" % [str(D.stage(str(dc["stage"]))["name"]), str(D.hero(str(dc["hero"]))["name"]), str(dmod0["name"]), str(dmod0["desc"]), D.DAILY_CHALLENGE_REWARD])
    content.add_child(dbtn2)
    var sc := _scroll(192.0, 150.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var bio_order := []
    var bio_stages := {}
    for s in D.STAGES:
        var bm := str(s.get("biome", "grass"))
        if not bio_stages.has(bm):
            bio_stages[bm] = []
            bio_order.append(bm)
        bio_stages[bm].append(s)
    for bm2 in bio_order:
        var bh2 := _dark(str(BIOME_TITLES.get(bm2, bm2.to_upper())), 22, Color("44557a"))
        list.add_child(bh2)
        var grid := GridContainer.new()
        grid.columns = 2
        grid.add_theme_constant_override("h_separation", 10)
        grid.add_theme_constant_override("v_separation", 10)
        grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        list.add_child(grid)
        for s2 in bio_stages[bm2]:
            grid.add_child(_stage_card(s2))
    var bar := Ui.panel(Color("fff3b0"), 12.0, "panel")
    bar.position = Vector2(18, vs.y - 138.0)
    bar.size = Vector2(vs.x - 36.0, 118.0)
    content.add_child(bar)
    var bh := Ui.hbox(12)
    bar.add_child(bh)
    var hero_id: String = Save.hero_selected()
    bh.add_child(Ui.tex_rect(Sp.hero_tex(hero_id, 0), 78.0, 78.0))
    var bv := Ui.vbox(0)
    bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bh.add_child(bv)
    bv.add_child(_dark("%s  +  %s" % [str(D.hero(hero_id)["name"]), str(D.stage(Save.stage_selected())["name"])], 21, Color("2b2140")))
    var bhl := _dark("Auto-fire ON. Get kills to summon 3 bosses, then beat the final boss!", 14, Color("5a4a7a"))
    bhl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    bv.add_child(bhl)
    var start := Ui.button("START RUN!", Color("4caf50"), 204.0, 84.0, 24)
    start.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    start.pressed.connect(_start_run)
    bh.add_child(start)

## Compact stage card for the 2-column Stages grid.
func _stage_card(s: Dictionary) -> Control:
    var unlocked: bool = Save.stage_unlocked(s["id"])
    var selected: bool = Save.stage_selected() == s["id"]
    var card := Ui.panel(Color("b8e2ff") if selected else Color.WHITE, 12.0)
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var v := Ui.vbox(3)
    card.add_child(v)
    var top := Ui.hbox(8)
    v.add_child(top)
    var sw := Ui.tex_rect(Sp.tex("tiles", int(s["tile_row"]) * 4), 58.0, 58.0)
    sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    sw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    sw.clip_contents = true
    var stnt: Color = s.get("tint", Color(1, 1, 1))
    sw.modulate = stnt if unlocked else Color(0.58, 0.56, 0.68) * stnt
    top.add_child(sw)
    var nv := Ui.vbox(0)
    nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(nv)
    var nm := _dark(str(s["name"]), 19, Color("e0662a") if int(s["tile_row"]) == 1 else Color("7a4ee0"))
    nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    nv.add_child(nm)
    var roster: Array = s["bosses"]
    var bdef: Dictionary = D.BOSSES[roster[roster.size() - 1]]
    var sub := _dark("x%.1f  |  Boss: %s" % [float(s["diff"]), str(bdef["name"])], 12, Color("5a4a7a"))
    sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    nv.add_child(sub)
    var sd := _dark(str(s["desc"]), 12, Color("6a5a8a"))
    sd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(sd)
    var best: Dictionary = Save.stage_best(s["id"])
    var bl := ""
    if bool(best.get("cleared", false)):
        bl = "Cleared! Best %s" % D.fmt_time(float(best.get("best_time", 0.0)))
    elif unlocked:
        var bk: Array = s["boss_kills"]
        bl = "Bosses at %d / %d / %d kills" % [int(bk[0]), int(bk[1]), int(bk[2])]
    else:
        bl = "Clear %s to unlock" % Save.stage_requirement(str(s["id"]))
    var bll := _dark(bl, 12, Color("6a5a8a") if unlocked else Color("b0532a"))
    bll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_child(bll)
    var abest: int = Save.asc_best(str(s["id"]))
    if abest > 0:
        v.add_child(_dark("Best Ascension: %d" % abest, 12, Color("b0532a")))
    var mrow := Ui.hbox(4)
    v.add_child(mrow)
    var mbest: int = Save.medal_best(str(s["id"]))
    for mi in 3:
        var ms := Ui.icon_rect("ui_star", 20.0)
        ms.modulate = D.MEDAL_COLORS[mi] if mbest > mi else Color(0.35, 0.33, 0.45, 0.5)
        mrow.add_child(ms)
    if unlocked:
        var mpick: int = Save.medal_pick(str(s["id"]))
        var mtxt := "Medal Off"
        if mpick > 0:
            mtxt = "%s x%s" % [str(D.MEDAL_NAMES[mpick - 1]), str(D.MEDAL_DIFF[mpick - 1])]
        var mbtn := Ui.button(mtxt, Color("cd7f32") if mpick > 0 else Color("8a9bb8"), 96.0, 46.0, 12)
        mbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        mbtn.pressed.connect(_cycle_medal.bind(str(s["id"])))
        Ui.tip(mbtn, "Medal run: harder enemies (x1.25 / x1.5 / x2.0 difficulty) for a coin bonus on clear")
        mrow.add_child(mbtn)
        if Save.asc_unlocked():
            var ap: int = Save.asc_pick(str(s["id"]))
            var ab := Ui.button(("Asc %d" % ap) if ap > 0 else "Asc Off", Color("ff5f6f") if ap > 0 else Color("8a9bb8"), 84.0, 46.0, 13)
            ab.pressed.connect(_cycle_asc.bind(str(s["id"])))
            var asc_tip := "Ascension tiers:\n" + "\n".join(D.ASC_TEXT)
            if Save.asc_max_avail() < 10:
                asc_tip += "\n\nClear Sky Citadel to unlock Asc 6-10."
            elif Save.asc_max_avail() < D.ASC_MAX:
                asc_tip += "\n\nClear Throne of Shadows to unlock Asc 11-15."
            Ui.tip(ab, asc_tip)
            mrow.add_child(ab)
    if unlocked and Save.asc_unlocked() and Ui.hints_on():
        var apd: int = Save.asc_pick(str(s["id"]))
        if apd > 0:
            var adl := _dark(_asc_desc(apd), 11, Color("b0532a"))
            adl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            v.add_child(adl)
    var btn: Button
    if selected:
        btn = Ui.button("SELECTED", Color("4caf50"), 120.0, 58.0, 17)
        btn.disabled = true
    elif unlocked:
        btn = Ui.button("Select", Color("4fa3f7"), 120.0, 58.0, 19)
        btn.pressed.connect(_select_stage.bind(str(s["id"])))
    else:
        btn = Ui.button("LOCKED", Color("8a9bb8"), 120.0, 58.0, 17)
        btn.disabled = true
        Ui.tip(btn, "Clear %s to unlock this stage" % Save.stage_requirement(str(s["id"])))
    btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    v.add_child(btn)
    var pool_names := []
    for wid3 in D.BIOME_WEAPONS.get(str(s.get("biome", "grass")), []):
        pool_names.append(str(D.WEAPONS[wid3]["name"]))
    if not pool_names.is_empty():
        Ui.tip(card, "Weapon pool for this stage: " + ", ".join(pool_names))
    return card

## Special-modes "folder": every optional mode card lives here, opened from the MODES button on Stages.
func _build_modes() -> void:
    _header("MODES", "stages")
    var sc := _scroll(122.0)
    var list := Ui.vbox(10)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var mnote := _dark("SPECIAL MODES  -  optional runs and challenges. Your hero, stage and toggles stay as picked on the Stages screen.", 15, Color("5a4a7a"))
    mnote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    list.add_child(mnote)
    var dc: Dictionary = Save.daily_challenge()
    var dcard := Ui.panel(Color("ffe9a8"), 12.0)
    var dcol := Ui.vbox(8)
    dcard.add_child(dcol)
    var drow := Ui.hbox(10)
    dcol.add_child(drow)
    drow.add_child(Ui.icon_rect("ui_clock", 56.0))
    var dv := Ui.vbox(1)
    dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    drow.add_child(dv)
    dv.add_child(_dark("DAILY CHALLENGE  -  CHAOS MODE!", 21, Color("b0532a")))
    var dsub := _dark("%s with %s - win for +%d coins (once per day)" % [str(D.stage(str(dc["stage"]))["name"]), str(D.hero(str(dc["hero"]))["name"]), D.DAILY_CHALLENGE_REWARD], 15, Color("5a4a7a"))
    dsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dv.add_child(dsub)
    var dmod: Dictionary = Save.daily_modifier()
    var dml := _dark("TODAY'S EVENT: %s - %s" % [str(dmod["name"]), str(dmod["desc"])], 14, Color("7a4a2a"))
    dml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dv.add_child(dml)
    var dbtn: Button
    if bool(dc["done"]):
        dbtn = Ui.button("DONE!", Color("4fb85a"), 140.0, 74.0, 22)
        dbtn.disabled = true
    else:
        dbtn = Ui.button("START!", Color("ff5f6f"), 140.0, 74.0, 24)
        dbtn.pressed.connect(_start_daily.bind(dc))
    dbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    drow.add_child(dbtn)
    var dgrow := Ui.hbox(8)
    dcol.add_child(dgrow)
    var dmuts: Array = Save.daily_plus_muts()
    var mnames2 := []
    for mm in dmuts:
        mnames2.append(str(D.MUTATORS[str(mm)]["name"]))
    var dgl := _dark("DAILY GAUNTLET: same run with %s forced - win for +1 Rebirth token (once per day)" % " + ".join(mnames2), 14, Color("7a4a2a"))
    dgl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    dgl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dgrow.add_child(dgl)
    var dgbtn: Button
    if Save.daily_gauntlet_claimed():
        dgbtn = Ui.button("DONE", Color("4fb85a"), 118.0, 54.0, 17)
        dgbtn.disabled = true
    else:
        dgbtn = Ui.button("TRY!", Color("9b5de5"), 118.0, 54.0, 19)
        dgbtn.pressed.connect(_start_gauntlet.bind(dc))
    dgbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    dgrow.add_child(dgbtn)
    list.add_child(dcard)
    var rumble_mid: String = Save.rumble_mutator()
    var rcard := Ui.panel(Color("d6f6d0"), 12.0)
    var rrow := Ui.hbox(10)
    rcard.add_child(rrow)
    rrow.add_child(Ui.icon_rect("p_clover", 56.0))
    var rv := Ui.vbox(1)
    rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rrow.add_child(rv)
    rv.add_child(_dark("CLOVER PARK RUMBLE  -  FREE MUTATOR!", 21, Color("2f7a3a")))
    var rsub := _dark("Clover Park with %s - a free daily run for everyone, +25%% coins!" % str(D.MUTATORS[rumble_mid]["name"]), 15, Color("5a4a7a"))
    if Save.rumble_best_today() > 0.0:
        rsub.text += "  Best today: %s (%d wins)" % [D.fmt_time(Save.rumble_best_today()), Save.rumble_wins()]
    rsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    rv.add_child(rsub)
    var rbtn := Ui.button("GO!", Color("4caf50"), 140.0, 74.0, 26)
    rbtn.pressed.connect(_start_rumble.bind(rumble_mid))
    rbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    rrow.add_child(rbtn)
    list.add_child(rcard)
    var spcard := Ui.panel(Color("e8f0ff"), 12.0)
    var sprow := Ui.hbox(10)
    spcard.add_child(sprow)
    sprow.add_child(Ui.icon_rect("ui_clock", 56.0))
    var spv := Ui.vbox(1)
    spv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sprow.add_child(spv)
    spv.add_child(_dark("SPEEDRUN  -  CLOVER PARK, TIMER ON", 21, Color("2e5ab0")))
    var spt := "Boss splits + PB tracking%s" % (("  -  best %s" % D.fmt_time(Save.speedrun_best())) if Save.speedrun_best() > 0.0 else "")
    spv.add_child(_dark(spt, 15, Color("5a4a7a")))
    var spb := Ui.button("GO!", Color("4fa3f7"), 140.0, 74.0, 26)
    spb.pressed.connect(_start_speedrun)
    spb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    sprow.add_child(spb)
    list.add_child(spcard)
    var wc: Dictionary = Save.weekly_challenge()
    var wcard := Ui.panel(Color("e0d6fb"), 12.0)
    var wrow := Ui.hbox(10)
    wcard.add_child(wrow)
    wrow.add_child(Ui.icon_rect("ui_star", 56.0))
    var wv := Ui.vbox(1)
    wv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    wrow.add_child(wv)
    wv.add_child(_dark("WEEKLY CHALLENGE  -  CHAOS MODE!", 21, Color("5b32b0")))
    var wsub := _dark("%s with %s - win for +%d coins (once per week)" % [str(D.stage(str(wc["stage"]))["name"]), str(D.hero(str(wc["hero"]))["name"]), D.WEEKLY_REWARD], 15, Color("5a4a7a"))
    wsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    wv.add_child(wsub)
    var wev: Dictionary = Save.weekly_event()
    var wevl := _dark("THIS WEEK: %s - %s" % [str(wev["name"]), str(wev["desc"])], 14, Color("7a4a2a"))
    wevl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    wv.add_child(wevl)
    var wbtn: Button
    if bool(wc["done"]):
        wbtn = Ui.button("DONE!", Color("4fb85a"), 140.0, 74.0, 22)
        wbtn.disabled = true
    else:
        wbtn = Ui.button("START!", Color("9b5de5"), 140.0, 74.0, 24)
        wbtn.pressed.connect(_start_weekly.bind(wc))
    wbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    wrow.add_child(wbtn)
    list.add_child(wcard)
    var we: Dictionary = Save.weekly_endless()
    var ecard := Ui.panel(Color("d6f0e2"), 12.0)
    var erow := Ui.hbox(10)
    ecard.add_child(erow)
    erow.add_child(Ui.icon_rect("ui_clock", 56.0))
    var ev := Ui.vbox(1)
    ev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    erow.add_child(ev)
    ev.add_child(_dark("WEEKLY ENDLESS  -  SAME SEED FOR EVERYONE", 21, Color("2e7a52")))
    var esub := _dark("Overdrive from second zero on seed %s - highest kill score all week. Your best: %d" % [str(we["seed"]), int(we["best"])], 15, Color("4a6a58"))
    esub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    ev.add_child(esub)
    var ebtn := Ui.button("GO!", Color("2ec4b6"), 140.0, 74.0, 24)
    ebtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    ebtn.pressed.connect(_start_endless)
    erow.add_child(ebtn)
    list.add_child(ecard)
    var rti: Dictionary = D.RUSH_TIERS[rush_tier_sel % D.RUSH_TIERS.size()]
    var rtrec: Dictionary = Save.rush_tier_rec(str(rti["id"]))
    var gcard := Ui.panel(Color("ffd6d6"), 12.0)
    var grow := Ui.hbox(10)
    gcard.add_child(grow)
    grow.add_child(Ui.icon_rect("ui_bomb", 56.0))
    var gv := Ui.vbox(1)
    gv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grow.add_child(gv)
    gv.add_child(_dark("BOSS RUSH  -  %s TIER" % str(rti["name"]).to_upper(), 21, Color("c0304a")))
    var gtxt := "%s  Win for +%d coins." % [str(rti["desc"]), int(rti["reward"])]
    if int(rtrec.get("wins", 0)) > 0:
        gtxt += "  |  Wins: %d - Best: %s" % [int(rtrec["wins"]), D.fmt_time(float(rtrec.get("best_time", 0.0)))]
    var gsub := _dark(gtxt, 15, Color("5a4a7a"))
    gsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    gv.add_child(gsub)
    var gtcyc := Ui.button(str(rti["name"]), rti["color"], 132.0, 64.0, 20)
    gtcyc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    gtcyc.pressed.connect(_cycle_rush_tier)
    grow.add_child(gtcyc)
    var gbtn := Ui.button("RUSH!", Color("ff5f6f"), 130.0, 74.0, 24)
    gbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    gbtn.pressed.connect(_start_rush)
    grow.add_child(gbtn)
    list.add_child(gcard)
    var bz := Ui.panel(Color("ffd9c2"), 12.0)
    var bzrow := Ui.hbox(10)
    bz.add_child(bzrow)
    bzrow.add_child(Ui.icon_rect("ui_bomb", 56.0))
    var bzv := Ui.vbox(1)
    bzv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bzrow.add_child(bzv)
    bzv.add_child(_dark("BOSS BLITZ  -  BACK-TO-BACK BOSSES", 21, Color("b0452a")))
    var bzbest: int = int(Save.data.get("blitz", {}).get("best", 0))
    var bzsub := _dark("Boss after boss - a relic after every win, +%d coins per boss. Your record: %d bosses." % [D.BLITZ_PAY, bzbest], 15, Color("5a4a7a"))
    bzsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    bzv.add_child(bzsub)
    var bzbtn := Ui.button("BLITZ!", Color("ff7a45"), 132.0, 74.0, 22)
    bzbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    bzbtn.pressed.connect(_start_blitz)
    bzrow.add_child(bzbtn)
    list.add_child(bz)
    var rrc := Ui.panel(Color("d6ecfb"), 12.0)
    var rrrow := Ui.hbox(10)
    rrc.add_child(rrrow)
    rrrow.add_child(Ui.icon_rect("relic:taffy_core", 56.0))
    var rrv := Ui.vbox(1)
    rrv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rrrow.add_child(rrv)
    rrv.add_child(_dark("RELIC RUSH  -  START WITH 2 RELICS", 21, Color("2e5ab0")))
    var rrsub := _dark("Your selected stage (%s), starting with 2 random relics and +25%% coins." % str(D.stage(Save.stage_selected())["name"]), 15, Color("5a4a7a"))
    rrsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    rrv.add_child(rrsub)
    var rrbtn := Ui.button("GO!", Color("4fa3f7"), 132.0, 74.0, 24)
    rrbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    rrbtn.pressed.connect(_start_relic_rush)
    rrrow.add_child(rrbtn)
    list.add_child(rrc)
    var od: Dictionary = Save.odyssey_state()
    var ocard := Ui.panel(Color("fff0c8") if Save.odyssey_unlocked() else Color("e4e4ee"), 12.0)
    var orow := Ui.hbox(10)
    ocard.add_child(orow)
    orow.add_child(Ui.icon_rect("ui_star", 56.0))
    var ov := Ui.vbox(1)
    ov.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    orow.add_child(ov)
    if not Save.odyssey_unlocked():
        ov.add_child(_dark("ODYSSEY  -  LOCKED", 21, Color("6a6a8a")))
        var olsub := _dark("Clear Eclipse Core to unlock the Odyssey: one checkpointed run through all 12 biomes.", 15, Color("6a6a8a"))
        olsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        ov.add_child(olsub)
        var olbtn := Ui.button("LOCKED", Color("8a9bb8"), 132.0, 74.0, 20)
        olbtn.disabled = true
        olbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        orow.add_child(olbtn)
    elif bool(od.get("active", false)):
        var oleg := int(od.get("leg", 0))
        ov.add_child(_dark("ODYSSEY  -  LEG %d / %d  (CHECKPOINT SAVED)" % [oleg + 1, D.odyssey_legs()], 21, Color("b06e10")))
        var osub := _dark("Next: %s. Your build carries over. Best leg %d, clears %d." % [str(D.stage(D.odyssey_leg_stage(oleg))["name"]), int(od.get("best_leg", 0)), int(od.get("clears", 0))], 15, Color("5a4a7a"))
        osub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        ov.add_child(osub)
        var oab := Ui.button("ABANDON", Color("8a9bb8"), 118.0, 60.0, 15)
        oab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        oab.pressed.connect(_abandon_odyssey)
        orow.add_child(oab)
        var ocont := Ui.button("CONTINUE", Color("ff9f43"), 150.0, 74.0, 20)
        ocont.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        ocont.pressed.connect(_continue_odyssey)
        orow.add_child(ocont)
    else:
        ov.add_child(_dark("ODYSSEY  -  12 BIOMES, ONE BUILD", 21, Color("b06e10")))
        var osub2 := _dark("One checkpointed run through all 12 biomes - every leg keeps your weapons, passives and relics. Best leg %d/%d, clears %d." % [int(od.get("best_leg", 0)), D.odyssey_legs(), int(od.get("clears", 0))], 15, Color("5a4a7a"))
        osub2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        ov.add_child(osub2)
        var ost := Ui.button("START", Color("ff9f43"), 132.0, 74.0, 22)
        ost.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        ost.pressed.connect(_start_odyssey)
        orow.add_child(ost)
    list.add_child(ocard)
    var bcard2 := Ui.panel(Color("e6e0f8"), 12.0)
    var brow2 := Ui.hbox(10)
    bcard2.add_child(brow2)
    brow2.add_child(Ui.icon_rect("ui_skull", 52.0))
    var bv2 := Ui.vbox(1)
    bv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    brow2.add_child(bv2)
    bv2.add_child(_dark("BOSS PRACTICE", 21, Color("4b32a0")))
    var bpdesc := _dark("Fight any boss instantly - no rewards, great for learning patterns", 14, Color("5a4a7a"))
    bpdesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    bv2.add_child(bpdesc)
    var bpick: Dictionary = D.BOSSES[str(D.BOSS_ORDER[boss_pick_idx % D.BOSS_ORDER.size()])]
    var bcyc := Ui.button(str(bpick["name"]), Color("9b5de5"), 186.0, 64.0, 16)
    bcyc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    bcyc.pressed.connect(_cycle_boss)
    brow2.add_child(bcyc)
    var bgo := Ui.button("FIGHT", Color("ff9f43"), 116.0, 64.0, 20)
    bgo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    bgo.pressed.connect(_start_practice)
    brow2.add_child(bgo)
    list.add_child(bcard2)
    var lcard := Ui.panel(Color("e8f7ff"), 12.0)
    var lrow := Ui.hbox(10)
    lcard.add_child(lrow)
    lrow.add_child(Ui.icon_rect("w_bounce", 52.0))
    var lv2 := Ui.vbox(1)
    lv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    lrow.add_child(lv2)
    lv2.add_child(_dark("CHAOS LOADOUT", 21, Color("2e7ab0")))
    var ldesc := _dark("Random hero, random stage, a random EVOLVED weapon, 2 random mutators and CHAOS - just go!", 14, Color("4a6a88"))
    ldesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    lv2.add_child(ldesc)
    var lgo := Ui.button("DEAL ME IN", Color("2ec4b6"), 170.0, 64.0, 18)
    lgo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    lgo.pressed.connect(_start_loadout)
    lrow.add_child(lgo)
    list.add_child(lcard)
    var unlocked_stages := []
    for s2 in D.STAGES:
        if Save.stage_unlocked(str(s2["id"])):
            unlocked_stages.append(str(s2["id"]))
    var unlocked_heroes := []
    for h2 in D.HEROES:
        if Save.hero_unlocked(str(h2["id"])):
            unlocked_heroes.append(str(h2["id"]))
    var sb_stage: String = str(unlocked_stages[sb_stage_i % unlocked_stages.size()])
    var sb_hero: String = str(unlocked_heroes[sb_hero_i % unlocked_heroes.size()])
    var sb_weapon: String = str(D.WEAPON_ORDER[sb_weapon_i % D.WEAPON_ORDER.size()])
    var scard := Ui.panel(Color("f2e8ff"), 12.0)
    var scv := Ui.vbox(6)
    scard.add_child(scv)
    var sh3 := Ui.hbox(10)
    scv.add_child(sh3)
    sh3.add_child(Ui.icon_rect("w_spire", 44.0))
    sh3.add_child(_dark("SANDBOX  -  pick anything, no rewards recorded", 20, Color("5b32b0")))
    var sh4 := Ui.hbox(6)
    scv.add_child(sh4)
    var sb1 := Ui.button(str(D.stage(sb_stage)["name"]), Color("4fa3f7"), 208.0, 58.0, 14)
    sb1.pressed.connect(_cycle_sb_stage)
    sh4.add_child(sb1)
    var sb2 := Ui.button(str(D.hero(sb_hero)["name"]), Color("ff9f43"), 160.0, 58.0, 15)
    sb2.pressed.connect(_cycle_sb_hero)
    sh4.add_child(sb2)
    var sb3 := Ui.button(str(D.WEAPONS[sb_weapon]["name"]), Color("4caf50"), 216.0, 58.0, 14)
    sb3.pressed.connect(_cycle_sb_weapon)
    sh4.add_child(sb3)
    var sh5 := Ui.hbox(6)
    scv.add_child(sh5)
    var sb4 := Ui.button("CHAOS: %s" % ("ON" if sb_chaos else "OFF"), Color("ff5f6f") if sb_chaos else Color("8a9bb8"), 190.0, 58.0, 15)
    sb4.pressed.connect(_toggle_sb_chaos)
    sh5.add_child(sb4)
    var sb5 := Ui.button("GO!", Color("9b5de5"), 150.0, 58.0, 18)
    sb5.pressed.connect(_start_sandbox)
    sh5.add_child(sb5)
    list.add_child(scard)
    var mcard := Ui.panel(Color("ffe2c8"), 12.0)
    var mcv := Ui.vbox(6)
    mcard.add_child(mcv)
    if not Save.mutators_unlocked():
        var mlk := _dark("MUTATORS  -  clear Brick Boulevard to unlock optional challenge toggles", 16, Color("7a4a2a"))
        mlk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        mcv.add_child(mlk)
    else:
        var mh2 := Ui.hbox(6)
        mcv.add_child(mh2)
        mh2.add_child(Ui.icon_rect("ui_skull", 40.0))
        var mcur: Array = Save.mutators()
        for mid in D.MUTATOR_ORDER:
            var md: Dictionary = D.MUTATORS[mid]
            var on2: bool = mcur.has(mid)
            var mb2 := Ui.button(str(md["name"]), Color("ff5f6f") if on2 else Color("8a9bb8"), 132.0, 62.0, 16)
            mb2.pressed.connect(_toggle_mutator.bind(str(mid)))
            Ui.tip(mb2, "%s: %s" % [str(md["name"]), str(md["text"])])
            mh2.add_child(mb2)
        var mb_b: Dictionary = Save.mutator_bonus()
        var msum := "Mutators (optional, normal runs only): +%d%% coins, +%d%% XP" % [int(round(float(mb_b["coin"]) * 100.0)), int(round(float(mb_b["xp"]) * 100.0))]
        if Ui.hints_on():
            if mcur.is_empty():
                msum = "No mutators active - tap to add optional challenges for bonus rewards."
            else:
                var mdesc := []
                for mid in D.MUTATOR_ORDER:
                    if mcur.has(mid):
                        mdesc.append("%s: %s" % [str(D.MUTATORS[mid]["name"]), str(D.MUTATORS[mid]["text"])])
                msum = "ACTIVE - " + "  |  ".join(mdesc)
        var msl := _dark(msum, 15, Color("5a4a7a"))
        msl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        mcv.add_child(msl)
    list.add_child(mcard)
    var seed_panel := Ui.panel(Color("e0f0fb"), 10.0)
    var sh2 := Ui.hbox(8)
    seed_panel.add_child(sh2)
    sh2.add_child(Ui.icon_rect("ui_clock", 36.0))
    sh2.add_child(_dark("SEED:", 18, Color("2b2140")))
    var se := LineEdit.new()
    se.placeholder_text = "random"
    se.text = seed_text
    se.custom_minimum_size = Vector2(190.0, 52.0)
    se.max_length = 16
    se.add_theme_font_size_override("font_size", Ui.fs(20))
    se.text_changed.connect(_on_seed_changed)
    sh2.add_child(se)
    var shint := _dark("Type a seed to replay the same run (empty = random)", 13, Color("5a4a7a"))
    shint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    shint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    sh2.add_child(shint)
    list.add_child(seed_panel)
    var rseeds: Array = Save.data["settings"].get("recent_seeds", [])
    if not rseeds.is_empty():
        var schips := Ui.hbox(6)
        schips.add_child(_dark("Recent:", 14, Color("5a4a7a")))
        var shown_s := 0
        for sd in rseeds:
            if shown_s >= 4:
                break
            shown_s += 1
            var sbtn := Ui.button(str(sd), Color("8a9bb8"), 112.0, 42.0, 13)
            sbtn.pressed.connect(_use_seed.bind(str(sd)))
            schips.add_child(sbtn)
        list.add_child(schips)

func _open_modes() -> void:
    Audio.play("click")
    show_screen("modes")

func _select_stage(id: String) -> void:
    if Save.select_stage(id):
        Audio.play("card_pick")
    show_screen("stages")

func _toggle_chaos() -> void:
    if not Save.chaos_unlocked():
        return
    Save.set_chaos(not Save.chaos_on())
    Audio.play("click")
    show_screen("stages")

func _start_daily(dc: Dictionary) -> void:
    Audio.play("card_pick")
    app.start_run({"stage": str(dc["stage"]), "hero": str(dc["hero"]), "chaos": true, "daily": true})

func _start_rumble(mid: String) -> void:
    Audio.play("card_pick")
    app.start_run({"stage": "clover_park", "mutators": [mid], "rumble": true})

func _toggle_ng() -> void:
    Save.set_setting("ng", not Save.ng_on())
    Audio.play("click")
    show_screen("stages")

func _start_speedrun() -> void:
    Audio.play("card_pick")
    app.start_run({"stage": "clover_park", "speed": true, "mutators": [], "asc": 0, "medal": 0})

func _start_weekly(wc: Dictionary) -> void:
    Audio.play("card_pick")
    app.start_run({"stage": str(wc["stage"]), "hero": str(wc["hero"]), "chaos": true, "weekly": true})

func _toggle_mutator(id: String) -> void:
    Save.toggle_mutator(id)
    Audio.play("click")
    show_screen("stages")

func _cycle_medal(id: String) -> void:
    Save.cycle_medal_pick(id)
    Audio.play("click")
    show_screen("stages")

func _cycle_asc(id: String) -> void:
    Save.cycle_asc_pick(id)
    Audio.play("click")
    show_screen("stages")

func _asc_desc(ap: int) -> String:
    var s := "Ascension %d: x%.2f enemy scaling, +%d%% coins, +%d%% XP" % [ap, float(D.ASC_DIFF[ap]), 12 * ap, 6 * ap]
    if ap >= 2:
        s += ", +10% enemy speed"
    if ap >= 3:
        s += ", -40% healing"
    if ap >= 4:
        s += ", +20% enemy damage"
    if ap >= 5:
        s += ", 1.3x spawn rate"
    if ap >= 6:
        s += ", +12% enemy HP"
    if ap >= 7:
        s += ", +30% hazard frequency"
    if ap >= 8:
        s += ", hearts -50%"
    if ap >= 9:
        s += ", elites +30% HP, ambushes 4 elites"
    if ap >= 10:
        s += ", bosses +25% HP & +15% dmg"
    if ap >= 11:
        s += ", NO HEARTS drop"
    if ap >= 12:
        s += ", enemies take -20% damage"
    if ap >= 13:
        s += ", revives DISABLED"
    if ap >= 14:
        s += ", random blood pact at start"
    if ap >= 15:
        s += ", enemies +1% speed every 5s"
    return s

func _on_seed_changed(t: String) -> void:
    seed_text = t.strip_edges()

func _start_rush() -> void:
    Audio.play("card_pick")
    app.start_run({"rush": true, "rush_tier": rush_tier_sel})

func _start_odyssey() -> void:
    Audio.play("card_pick")
    Save.odyssey_start()
    _continue_odyssey()

func _continue_odyssey() -> void:
    var od: Dictionary = Save.odyssey_state()
    var oleg := clampi(int(od.get("leg", 0)), 0, D.odyssey_legs() - 1)
    app.start_run({"odyssey": oleg, "carry": od.get("carry", {}), "stage": D.odyssey_leg_stage(oleg), "hero": Save.hero_selected(), "chaos": false, "medal": 0, "asc": 0, "mutators": []})

func _abandon_odyssey() -> void:
    Audio.play("click")
    Save.odyssey_abandon()
    show_screen("stages")

func _start_blitz() -> void:
    Audio.play("card_pick")
    app.start_run({"blitz": true, "medal": 0, "asc": 0, "mutators": []})

func _start_relic_rush() -> void:
    Audio.play("card_pick")
    app.start_run({"relic_rush": true})

func _cycle_rush_tier() -> void:
    Audio.play("click")
    rush_tier_sel = (rush_tier_sel + 1) % D.RUSH_TIERS.size()
    show_screen("stages")

func _open_credits() -> void:
    Audio.play("click")
    app.show_credits()

func _unlocked_stage_ids() -> Array:
    var out := []
    for s2 in D.STAGES:
        if Save.stage_unlocked(str(s2["id"])):
            out.append(str(s2["id"]))
    return out

func _unlocked_hero_ids() -> Array:
    var out := []
    for h2 in D.HEROES:
        if Save.hero_unlocked(str(h2["id"])):
            out.append(str(h2["id"]))
    return out

func _cycle_sb_stage() -> void:
    sb_stage_i += 1
    Audio.play("click")
    show_screen("stages")

func _cycle_sb_hero() -> void:
    sb_hero_i += 1
    Audio.play("click")
    show_screen("stages")

func _cycle_sb_weapon() -> void:
    sb_weapon_i += 1
    Audio.play("click")
    show_screen("stages")

func _toggle_sb_chaos() -> void:
    sb_chaos = not sb_chaos
    Audio.play("click")
    show_screen("stages")

func _start_sandbox() -> void:
    var sts := _unlocked_stage_ids()
    var hroes := _unlocked_hero_ids()
    Audio.play("card_pick")
    app.start_run({"sandbox": true, "stage": str(sts[sb_stage_i % sts.size()]), "hero": str(hroes[sb_hero_i % hroes.size()]),
        "starter": str(D.WEAPON_ORDER[sb_weapon_i % D.WEAPON_ORDER.size()]), "chaos": sb_chaos, "medal": 0, "asc": 0, "mutators": []})

func _start_loadout() -> void:
    var sts := _unlocked_stage_ids()
    var hroes := _unlocked_hero_ids()
    var muts := []
    var pool := D.MUTATOR_ORDER.duplicate()
    for k in 2:
        var mi: int = randi() % pool.size()
        muts.append(str(pool[mi]))
        pool.remove_at(mi)
    var wid: String = str(D.WEAPON_ORDER[randi() % D.WEAPON_ORDER.size()])
    Audio.play("card_pick")
    app.start_run({"stage": str(sts[randi() % sts.size()]), "hero": str(hroes[randi() % hroes.size()]),
        "starter": wid, "starter_evo": 1 + randi() % 2, "chaos": true, "mutators": muts, "medal": 0, "asc": 0})


# ------------------------------------------------------------ items (character / equipment screen)
func _build_items() -> void:
    _header("ITEMS")
    var vs := _vs()
    var mbar := Ui.panel(Color("e8ddfb"), 10.0)
    mbar.position = Vector2(18, 116.0)
    mbar.size = Vector2(vs.x - 36.0, 92.0)
    content.add_child(mbar)
    var mh := Ui.hbox(8)
    mbar.add_child(mh)
    mh.add_child(Ui.icon_rect("ui_gift", 44.0))
    var mv := Ui.vbox(0)
    mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    mh.add_child(mv)
    mv.add_child(_dark("ITEM MACHINE", 19, Color("7a4ee0")))
    var mtext := items_msg
    if mtext == "":
        mtext = "Pull random items. Duplicates merge (+1 Lv)."
    var ml := _dark(mtext, 13, Color("2b2140") if items_msg != "" else Color("5a4a7a"))
    ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    mv.add_child(ml)
    var fb := Ui.button("ALL" if items_focus == "" else str(D.ITEM_SLOT_NAMES[items_focus]), Color("2ec4b6") if items_focus != "" else Color("8a9bb8"), 100.0, 62.0, 14)
    fb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    fb.pressed.connect(_cycle_item_focus)
    mh.add_child(fb)
    var b1 := Ui.button("x1  %d" % (D.ITEM_PULL_COST_F if items_focus != "" else D.ITEM_PULL_COST), Color("ffb03c"), 122.0, 62.0, 15)
    b1.icon = Sp.tex("items", "coin")
    b1.expand_icon = true
    b1.add_theme_constant_override("icon_max_width", 20)
    b1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    b1.pressed.connect(_item_pull.bind(1))
    mh.add_child(b1)
    var b10 := Ui.button("x10  %d" % (D.ITEM_PULL10_COST_F if items_focus != "" else D.ITEM_PULL10_COST), Color("9b5de5"), 140.0, 62.0, 15)
    b10.icon = Sp.tex("items", "coin")
    b10.expand_icon = true
    b10.add_theme_constant_override("icon_max_width", 20)
    b10.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    b10.pressed.connect(_item_pull.bind(10))
    mh.add_child(b10)
    var tabs := Ui.hbox(6)
    tabs.position = Vector2(18, 216)
    content.add_child(tabs)
    for slot in D.ITEM_SLOTS:
        var on: bool = items_slot == slot
        var tb := Ui.button(str(D.ITEM_SLOT_NAMES[slot]), Color("4fa3f7") if on else Color("8a9bb8"), 108.0, 62.0, 15)
        tb.pressed.connect(_set_item_slot.bind(str(slot)))
        tabs.add_child(tb)
    var sc := _scroll(288.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var tb2: Dictionary = Save.item_bonus()
    var tparts := []
    for k in tb2:
        tparts.append("%s %.1f%%" % [str(k), float(tb2[k]) * 100.0])
    var tsum := "Nothing equipped yet - pull items, then EQUIP them."
    if not tparts.is_empty():
        tsum = "Equipped total: " + ", ".join(tparts)
    var tpanel := Ui.panel(Color("ffe9a8"), 8.0)
    var tlbl := _dark(tsum, 15, Color("7a4ee0"))
    tlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    tpanel.add_child(tlbl)
    list.add_child(tpanel)
    var spl := _dark("Set bonuses: " + "  |  ".join(Save.item_set_lines_all()), 13, Color("7a4ee0"))
    spl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var spanel := Ui.panel(Color("e8ddfb"), 8.0)
    spanel.add_child(spl)
    list.add_child(spanel)
    var eq_id: String = Save.item_equipped(items_slot)
    var fodder := false
    for id in D.ITEM_ORDER:
        if str(D.ITEMS[id]["slot"]) != items_slot:
            continue
        var it: Dictionary = D.ITEMS[id]
        var lv: int = Save.item_level(id)
        var rar: int = int(it["rar"])
        var card := Ui.panel(D.RARITY[str(D.ITEM_RARITY_KEYS[rar])] if lv > 0 else Color("efeef4"), 10.0)
        var row := Ui.hbox(8)
        card.add_child(row)
        var ic := Ui.icon_rect(str(it["icon"]), 52.0)
        if lv <= 0:
            ic.modulate = Color(0.35, 0.33, 0.45, 0.5)
        row.add_child(ic)
        var v := Ui.vbox(1)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        var istar: int = Save.item_star(id)
        var iname: String = str(it["name"])
        if istar > 0:
            iname += "  " + "★".repeat(istar)
        v.add_child(_dark(iname, 21, Color("2b2140") if lv > 0 else Color("8a8fa8")))
        v.add_child(_dark(str(D.ITEM_RARITY_NAMES[rar]), 12, D.RARITY_TAG[str(D.ITEM_RARITY_KEYS[rar])]))
        var eqnow: String = str(Save.data["items_eq"].get(str(it["slot"]), ""))
        if eqnow != "" and eqnow != id and D.ITEMS.has(eqnow):
            v.add_child(_dark("Equipped: %s Lv %d" % [str(D.ITEMS[eqnow]["name"]), Save.item_level(eqnow)], 13, Color("3e9e4a")))
        if lv > 0:
            var lb := Ui.Bar.new(150.0, 12.0, Color("2ec4b6"))
            lb.set_ratio(float(lv) / float(D.ITEM_MAX))
            v.add_child(lb)
            v.add_child(_dark("Lv %d / %d  %s" % [lv, D.ITEM_MAX, D.item_stat_text(id, lv)], 14, Color("5a4a7a")))
        else:
            v.add_child(_dark("Not found yet", 14, Color("9a9ab0")))
        if lv > 0:
            if eq_id == id:
                var eb := Ui.button("EQUIPPED", Color("4caf50"), 128.0, 62.0, 16)
                eb.disabled = true
                eb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                row.add_child(eb)
                if lv >= D.ITEM_MAX and istar < D.ITEM_STAR_MAX:
                    var awb := Ui.button("AWAKEN %d" % int(D.ITEM_STAR_COST[istar]), Color("9b5de5"), 160.0, 62.0, 15)
                    awb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                    awb.pressed.connect(_item_awaken.bind(id))
                    Ui.tip(awb, "Prestige: level resets to 1 and the item's stats gain +15% per star (max 4 stars)")
                    row.add_child(awb)
                elif lv < D.ITEM_MAX:
                    var rfb := Ui.button("REFORGE %d" % Save.reforge_cost(id), Color("e8506f"), 160.0, 62.0, 15)
                    rfb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                    rfb.pressed.connect(_item_reforge)
                    Ui.tip(rfb, "Turns the equipped item into a random OTHER item of the same slot, keeping its level and stars")
                    row.add_child(rfb)
            else:
                var eb2 := Ui.button("EQUIP", Color("4fa3f7"), 96.0, 62.0, 17)
                eb2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                eb2.pressed.connect(_item_equip.bind(id))
                row.add_child(eb2)
                if eq_id != "" and Save.item_level(eq_id) > 0 and Save.item_level(eq_id) < D.ITEM_MAX:
                    fodder = true
                    var mb := Ui.button("MERGE", Color("ff9f43"), 104.0, 62.0, 16)
                    mb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                    mb.pressed.connect(_item_merge.bind(id))
                    row.add_child(mb)
                var slbl := ("SURE? +%d" % Save.scrap_value(id)) if _confirm_scrap == id else ("SCRAP +%d" % Save.scrap_value(id))
                var sb3 := Ui.button(slbl, Color("e8506f") if _confirm_scrap == id else Color("8a9bb8"), 128.0, 62.0, 15)
                sb3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                sb3.pressed.connect(_item_scrap.bind(id))
                Ui.tip(sb3, "Scrap this item for coins (25 x Lv + 10). Items above Lv 20 ask for a second tap")
                row.add_child(sb3)
        list.add_child(card)
    if fodder:
        var fed := 0
        for id in D.ITEM_ORDER:
            if id != eq_id and str(D.ITEMS[id]["slot"]) == items_slot:
                fed += Save.item_level(id)
        var mall := Ui.button("MERGE ALL FODDER  (+%d Lv)" % fed, Color("ff9f43"), 400.0, 70.0, 20)
        mall.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        mall.pressed.connect(_item_merge_all)
        list.add_child(mall)

func _set_item_slot(slot: String) -> void:
    _confirm_scrap = ""
    items_slot = slot
    Audio.play("click")
    show_screen("items")

func _cycle_item_focus() -> void:
    if items_focus == "":
        items_focus = str(D.ITEM_SLOTS[0])
    else:
        var idx := D.ITEM_SLOTS.find(items_focus) + 1
        items_focus = str(D.ITEM_SLOTS[idx]) if idx < D.ITEM_SLOTS.size() else ""
    Audio.play("click")
    show_screen("items")

func _item_pull(n: int) -> void:
    _confirm_scrap = ""
    var res: Dictionary = Save.item_machine(n, items_focus)
    if res.is_empty():
        Audio.play("deny")
        app.toast("Not enough coins!")
        return
    Audio.play("chest_open")
    items_msg = str(res["text"])
    show_screen("items")

func _item_equip(id: String) -> void:
    _confirm_scrap = ""
    if Save.equip_item(id):
        Audio.play("card_pick")
        show_screen("items")

func _item_merge(id: String) -> void:
    _confirm_scrap = ""
    var g: int = Save.merge_item(id)
    if g > 0:
        Audio.play("purchase")
        app.toast("Merged! +%d Lv" % g)
    else:
        Audio.play("deny")
    show_screen("items")

func _item_merge_all() -> void:
    var g2: int = Save.merge_all(items_slot)
    if g2 > 0:
        Audio.play("purchase")
        app.toast("Merged all fodder! +%d Lv" % g2)
    else:
        Audio.play("deny")
    show_screen("items")

func _item_awaken(id: String) -> void:
    _confirm_scrap = ""
    if Save.awaken_item(id):
        Audio.play("purchase")
        items_msg = "Awakened! %s is now ★%d (level reset to 1, +15%% stats per star)" % [str(D.ITEMS[id]["name"]), Save.item_star(id)]
        show_screen("items")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")

func _item_reforge() -> void:
    _confirm_scrap = ""
    var eq2: String = Save.item_equipped(items_slot)
    if eq2 == "":
        return
    var r: Dictionary = Save.reforge_item(eq2)
    if r.is_empty():
        Audio.play("deny")
        app.toast("Not enough coins!")
        return
    Audio.play("purchase")
    items_msg = "Reforged: %s -> %s (level kept)" % [str(r["from"]), str(r["to"])]
    show_screen("items")

func _item_scrap(id: String) -> void:
    if Save.item_level(id) >= 20 and _confirm_scrap != id:
        _confirm_scrap = id
        Audio.play("click")
        show_screen("items")
        return
    _confirm_scrap = ""
    var got: int = Save.scrap_item(id)
    if got > 0:
        Audio.play("purchase")
        items_msg = "Scrapped %s for +%d coins" % [str(D.ITEMS[id]["name"]), got]
        show_screen("items")
    else:
        Audio.play("deny")

func _buy_stage(id: String) -> void:
    if Save.unlock_stage(id):
        Audio.play("purchase")
        Save.select_stage(id)
        show_screen("stages")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")

func _start_run() -> void:
    Audio.play("card_pick")
    var o := {}
    if seed_text != "":
        Save.note_seed(seed_text)
        o["seed"] = seed_text
    if bool(Save.data["ending"]) and Save.ng_on():
        o["ng"] = true
    if o.is_empty():
        app.start_run()
    else:
        app.start_run(o)

func _use_seed(s: String) -> void:
    seed_text = s
    Audio.play("click")
    show_screen("stages")

func _cycle_boss() -> void:
    boss_pick_idx = (boss_pick_idx + 1) % D.BOSS_ORDER.size()
    Audio.play("click")
    show_screen("stages")

func _start_practice() -> void:
    Audio.play("card_pick")
    app.start_run({"practice": str(D.BOSS_ORDER[boss_pick_idx % D.BOSS_ORDER.size()])})

func _start_endless() -> void:
    Audio.play("card_pick")
    app.start_run({"endless": true, "seed": str(Save.weekly_endless()["seed"]), "stage": "clover_park", "hero": Save.hero_selected(), "medal": 0, "asc": 0, "mutators": []})

func _start_gauntlet(dc: Dictionary) -> void:
    Audio.play("card_pick")
    app.start_run({"stage": str(dc["stage"]), "hero": str(dc["hero"]), "chaos": true, "daily": true, "daily_plus": true, "mutators": Save.daily_plus_muts()})

func _start_trial(id: String) -> void:
    Audio.play("card_pick")
    app.start_run({"trial": id, "hero": id, "stage": Save.trial_stage(id), "chaos": true, "medal": 0, "asc": 0, "mutators": []})

func _cycle_starter(id: String) -> void:
    Save.cycle_starter(id)
    Audio.play("click")
    show_screen("heroes")

func _buy_skin(id: String, idx: int) -> void:
    if Save.buy_skin(id, idx):
        Audio.play("purchase")
        show_screen("heroes")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")


# ------------------------------------------------------------ upgrades / loadout
func _build_upgrades() -> void:
    _header("UPGRADES")
    var tabs := Ui.hbox(8)
    tabs.position = Vector2(18, 116)
    content.add_child(tabs)
    var t1 := Ui.button("Gear", Color("4fa3f7") if upg_tab == "gear" else Color("8a9bb8"), 104.0, 76.0, 19)
    t1.pressed.connect(_set_upg_tab.bind("gear"))
    tabs.add_child(t1)
    var t2 := Ui.button("Loadout", Color("4fa3f7") if upg_tab == "loadout" else Color("8a9bb8"), 104.0, 76.0, 19)
    t2.pressed.connect(_set_upg_tab.bind("loadout"))
    tabs.add_child(t2)
    var t3 := Ui.button("Training", Color("4fa3f7") if upg_tab == "training" else Color("8a9bb8"), 104.0, 76.0, 19)
    t3.pressed.connect(_set_upg_tab.bind("training"))
    tabs.add_child(t3)
    var t4 := Ui.button("Sanctum", Color("9b5de5") if upg_tab == "sanctum" else Color("8a9bb8"), 104.0, 76.0, 19)
    t4.pressed.connect(_set_upg_tab.bind("sanctum"))
    tabs.add_child(t4)
    var t5 := Ui.button("Pets", Color("4fb85a") if upg_tab == "pets" else Color("8a9bb8"), 104.0, 76.0, 19)
    t5.pressed.connect(_set_upg_tab.bind("pets"))
    tabs.add_child(t5)
    var t6 := Ui.button("Talents", Color("2ec4b6") if upg_tab == "talents" else Color("8a9bb8"), 104.0, 76.0, 19)
    t6.pressed.connect(_set_upg_tab.bind("talents"))
    tabs.add_child(t6)
    var sc := _scroll(206.0)
    var list := Ui.vbox(10)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    if upg_tab == "talents":
        _build_talents_tab(list)
        return
    if upg_tab == "gear":
        for gid in D.GEAR_ORDER:
            var g: Dictionary = D.GEAR[gid]
            var lvl: int = Save.gear_level(gid)
            var maxed: bool = lvl >= int(g["max"])
            var card := Ui.panel(Color.WHITE, 12.0)
            var row := Ui.hbox(10)
            card.add_child(row)
            row.add_child(Ui.icon_rect(str(g["icon"]), 64.0))
            var v := Ui.vbox(1)
            v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row.add_child(v)
            v.add_child(_dark(str(g["name"]), 26, Color("2b2140")))
            v.add_child(_dark("%s per level" % str(g["text"]), 19, Color("5a4a7a")))
            v.add_child(_dark("Level %d / %d" % [lvl, int(g["max"])], 19, Color("e08a00")))
            var btn: Button
            if maxed:
                btn = Ui.button("MAX", Color("4caf50"), 172.0, 80.0, 26)
                btn.disabled = true
            else:
                btn = Ui.button(str(D.gear_cost(gid, lvl)), Color("ffb03c"), 172.0, 80.0, 25)
                btn.icon = Sp.tex("items", "coin")
                btn.expand_icon = true
                btn.add_theme_constant_override("icon_max_width", 34)
                btn.pressed.connect(_buy_gear.bind(gid))
            btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            row.add_child(btn)
            list.add_child(card)
    elif upg_tab == "loadout":
        list.add_child(_dark("Equip up to 2 trinkets for every run. Duplicate chest pulls upgrade a trinket to Lv 2 / Lv 3.", 22, Color("2b2140")))
        for pi in 2:
            var pnames := []
            for pid2 in Save.trinket_preset(pi):
                if D.TRINKETS.has(str(pid2)):
                    pnames.append(str(D.TRINKETS[str(pid2)]["name"]))
            var prow := Ui.hbox(6)
            var sbtn := Ui.button("SAVE %d" % (pi + 1), Color("8a9bb8"), 116.0, 58.0, 17)
            sbtn.pressed.connect(_save_trinket_preset.bind(pi))
            prow.add_child(sbtn)
            var lbtn := Ui.button("LOAD %d" % (pi + 1), Color("4fa3f7"), 116.0, 58.0, 17)
            lbtn.disabled = pnames.is_empty()
            lbtn.pressed.connect(_load_trinket_preset.bind(pi))
            prow.add_child(lbtn)
            var plbl := _dark("Preset %d: %s" % [pi + 1, " + ".join(pnames) if not pnames.is_empty() else "empty"], 16, Color("5a4a7a"))
            plbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            plbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            prow.add_child(plbl)
            list.add_child(prow)
        var trk_list: Array = D.TRINKET_ORDER.duplicate()
        if Save.trinket_unlocked("crown"):
            trk_list.append("crown")
        for tid in trk_list:
            var td: Dictionary = D.TRINKETS[tid]
            var un: bool = Save.trinket_unlocked(tid)
            var eq: bool = Save.trinket_equipped(tid)
            var card2 := Ui.panel(Color("ffe9a8") if eq else Color.WHITE, 12.0)
            var row2 := Ui.hbox(10)
            card2.add_child(row2)
            var ic := Ui.icon_rect(str(td["icon"]), 62.0)
            if not un:
                ic.modulate = Color(0.3, 0.28, 0.4, 0.6)
            row2.add_child(ic)
            var v2 := Ui.vbox(1)
            v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row2.add_child(v2)
            var tlvl: int = Save.trinket_level(tid)
            v2.add_child(_dark(str(td["name"]) + (("  Lv %d%s" % [tlvl, " MAX" if tlvl >= 3 else ""]) if un else ""), 25, Color("2b2140")))
            v2.add_child(_dark(str(td["text"]), 19, Color("5a4a7a")))
            if un:
                v2.add_child(_dark("Unlocked%s" % ("  -  duplicate chest pulls upgrade it" if tlvl < 3 else ""), 17, Color("3e9e4a")))
            else:
                v2.add_child(_dark("From: %s" % str(td["source"]), 17, Color("9a6a2a")))
            var b2: Button
            if not un:
                b2 = Ui.button("LOCKED", Color("8a9bb8"), 172.0, 80.0, 22)
                b2.disabled = true
            elif eq:
                b2 = Ui.button("Unequip", Color("ff9f43"), 172.0, 80.0, 25)
                b2.pressed.connect(_equip_trinket.bind(tid))
            else:
                b2 = Ui.button("Equip", Color("4caf50"), 172.0, 80.0, 25)
                b2.pressed.connect(_equip_trinket.bind(tid))
            b2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            row2.add_child(b2)
            list.add_child(card2)
    elif upg_tab == "pets":
        list.add_child(_dark("Companions join every run with a passive bonus and a periodic ability.", 20, Color("2b2140")))
        var psel2: String = Save.pet_selected()
        for pid in D.PET_ORDER:
            var pd2: Dictionary = D.PETS[pid]
            var pun: bool = Save.pet_unlocked(pid)
            var peq: bool = psel2 == pid
            var pcard2 := Ui.panel(Color("ffe9a8") if peq else Color.WHITE, 12.0)
            var prow2 := Ui.hbox(10)
            pcard2.add_child(prow2)
            var pic2 := Ui.tex_rect(Sp.tex("pets", str(pid)), 76.0)
            if not pun:
                pic2.modulate = Color(0.35, 0.33, 0.45, 0.6)
            prow2.add_child(pic2)
            var pv2 := Ui.vbox(1)
            pv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            prow2.add_child(pv2)
            pv2.add_child(_dark(str(pd2["name"]), 25, Color("2b2140")))
            pv2.add_child(_dark("%s  |  %s" % [str(pd2["desc"]), str(pd2.get("ability", ""))], 15, Color("5a4a7a")))
            if pun:
                pv2.add_child(_dark("Pet Lv %d  (%d / %d XP to next level)" % [Save.pet_level(pid), Save.pet_xp(pid) % D.PET_XP_STEP, D.PET_XP_STEP], 15, Color("b06e10")))
            else:
                pv2.add_child(_dark("From: %s" % str(pd2["unlock"]), 15, Color("9a6a2a")))
            var pb2: Button
            if not pun:
                pb2 = Ui.button("LOCKED", Color("8a9bb8"), 150.0, 74.0, 20)
                pb2.disabled = true
            elif peq:
                pb2 = Ui.button("ACTIVE", Color("4fb85a"), 150.0, 74.0, 22)
                pb2.disabled = true
            else:
                pb2 = Ui.button("SET", Color("4caf50"), 150.0, 74.0, 24)
                pb2.pressed.connect(_set_pet.bind(pid))
            pb2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            prow2.add_child(pb2)
            list.add_child(pcard2)
    elif upg_tab == "training":
        list.add_child(_dark("Train heroes: +2%% damage & HP per level (max Lv %d)." % D.TRAIN_MAX, 21, Color("2b2140")))
        for h in D.HEROES:
            var hid: String = str(h["id"])
            var un: bool = Save.hero_unlocked(hid)
            var tlvl: int = Save.train_level(hid)
            var tmax: bool = tlvl >= D.TRAIN_MAX
            var card3 := Ui.panel(Color.WHITE, 12.0)
            var row3 := Ui.hbox(10)
            card3.add_child(row3)
            var por := Ui.tex_rect(Sp.hero_tex(hid, 0), 72.0, 72.0)
            por.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            if not un:
                por.modulate = Color(0.2, 0.18, 0.3, 0.85)
            row3.add_child(por)
            var v3 := Ui.vbox(1)
            v3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row3.add_child(v3)
            v3.add_child(_dark(str(h["name"]), 26, h["color"]))
            var ttxt := "+%d%% damage & HP" % int(round(100.0 * D.TRAIN_STEP * float(tlvl))) if tlvl > 0 else "+2% damage & HP per level"
            v3.add_child(_dark(ttxt, 18, Color("5a4a7a")))
            v3.add_child(_dark("Training Lv %d / %d" % [tlvl, D.TRAIN_MAX], 18, Color("e08a00")))
            var b3: Button
            if not un:
                b3 = Ui.button("LOCKED", Color("8a9bb8"), 172.0, 80.0, 22)
                b3.disabled = true
            elif tmax:
                b3 = Ui.button("MAX", Color("4caf50"), 172.0, 80.0, 26)
                b3.disabled = true
            else:
                b3 = Ui.button(str(D.train_cost(tlvl)), Color("ffb03c"), 172.0, 80.0, 25)
                b3.icon = Sp.tex("items", "coin")
                b3.expand_icon = true
                b3.add_theme_constant_override("icon_max_width", 34)
                b3.pressed.connect(_buy_training.bind(hid))
            b3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            row3.add_child(b3)
            list.add_child(card3)
    else:
        list.add_child(_dark("Rebirth Sanctum - tokens: %d  (earn 1 token per Rebirth)" % Save.rebirth_tokens(), 21, Color("2b2140")))
        var stk := Ui.hbox(8)
        stk.add_child(Ui.icon_rect("ui_star", 30.0))
        stk.add_child(_dark("Rebirth Lv %d - +%d%% coins, +%d%% damage & HP" % [Save.rebirth_level(), Save.rebirth_level() * 10, Save.rebirth_level() * 5], 17, Color("7a4ee0")))
        list.add_child(stk)
        var rl2: int = Save.rebirth_level()
        var rbtn2: Button
        if not Save.can_rebirth():
            rbtn2 = Ui.button("REBIRTH - clear Inferno Peak first", Color("8a9bb8"), 420.0, 74.0, 19)
            rbtn2.disabled = true
        elif _confirm_rebirth:
            rbtn2 = Ui.button("REBIRTH to Lv %d - tap again to CONFIRM" % (rl2 + 1), Color("ffb03c"), 420.0, 74.0, 18)
            rbtn2.pressed.connect(_rebirth_pressed)
        else:
            rbtn2 = Ui.button("REBIRTH to Lv %d" % (rl2 + 1), Color("9b5de5"), 420.0, 74.0, 22)
            rbtn2.pressed.connect(_rebirth_pressed)
        rbtn2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        list.add_child(rbtn2)
        for sid in D.SANCTUM_ORDER:
            var sd: Dictionary = D.SANCTUM[sid]
            var owned: bool = Save.has_perk(sid)
            var card4 := Ui.panel(Color("e8ddfb") if owned else Color.WHITE, 12.0)
            var row4 := Ui.hbox(10)
            card4.add_child(row4)
            row4.add_child(Ui.icon_rect(str(sd["icon"]), 58.0))
            var v4 := Ui.vbox(1)
            v4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row4.add_child(v4)
            v4.add_child(_dark(str(sd["name"]), 25, Color("2b2140")))
            v4.add_child(_dark(str(sd["text"]), 18, Color("5a4a7a")))
            v4.add_child(_dark("Unlocked!" if owned else "Cost: %d token%s" % [int(sd["cost"]), "" if int(sd["cost"]) == 1 else "s"], 17, Color("3e9e4a") if owned else Color("9a6a2a")))
            var b4: Button
            if owned:
                b4 = Ui.button("OWNED", Color("4caf50"), 160.0, 78.0, 22)
                b4.disabled = true
            else:
                b4 = Ui.button("%d token%s" % [int(sd["cost"]), "" if int(sd["cost"]) == 1 else "s"], Color("9b5de5") if Save.rebirth_tokens() >= int(sd["cost"]) else Color("8a9bb8"), 160.0, 78.0, 20)
                b4.icon = Sp.tex("icons", "ui_star")
                b4.expand_icon = true
                b4.add_theme_constant_override("icon_max_width", 26)
                b4.pressed.connect(_buy_sanctum.bind(str(sid)))
            b4.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            row4.add_child(b4)
            list.add_child(card4)

func _build_talents_tab(list: VBoxContainer) -> void:
    list.add_child(_dark("SUGARPOCALYPSE TALENT TREE  -  tokens: %d  -  owned %d / %d" % [Save.rebirth_tokens(), Save.talent_count(), D.TALENT_ORDER.size()], 21, Color("2b2140")))
    var tn := _dark("Spend Rebirth tokens (1 per Rebirth, 1 per Daily Gauntlet win, Compendium rewards). Talents are permanent - they survive Rebirth.", 14, Color("5a4a7a"))
    tn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    list.add_child(tn)
    var spent := 0
    for tid in D.TALENT_ORDER:
        if Save.has_talent(tid):
            spent += int(D.TALENTS[tid]["cost"])
    var rbtn: Button
    if Save.talent_count() == 0:
        rbtn = Ui.button("RESPEC  -  nothing to refund", Color("8a9bb8"), 420.0, 62.0, 19)
        rbtn.disabled = true
    elif _confirm_respec:
        rbtn = Ui.button("RESPEC  -  tap again to refund %d tokens" % spent, Color("ffb03c"), 420.0, 62.0, 18)
        rbtn.pressed.connect(_respec_pressed)
    else:
        rbtn = Ui.button("RESPEC  -  refund %d tokens" % spent, Color("9b5de5"), 420.0, 62.0, 20)
        rbtn.pressed.connect(_respec_pressed)
    rbtn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    list.add_child(rbtn)
    for br in D.TALENT_BRANCHES:
        var bi: Dictionary = D.TALENT_BRANCH_INFO[br]
        var owned_n := 0
        var total_n := 0
        for tid in D.TALENT_ORDER:
            if str(D.TALENTS[tid]["branch"]) == br:
                total_n += 1
                if Save.has_talent(tid):
                    owned_n += 1
        var hrow := Ui.hbox(8)
        hrow.add_child(Ui.icon_rect(str(bi["icon"]), 44.0))
        hrow.add_child(_dark("%s  -  %s" % [str(bi["name"]), str(bi["tag"])], 24, bi["color"]))
        var cnt := _dark("%d / %d" % [owned_n, total_n], 18, Color("5a4a7a"))
        cnt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        hrow.add_child(cnt)
        list.add_child(hrow)
        var first := true
        for tid in D.TALENT_ORDER:
            var t: Dictionary = D.TALENTS[tid]
            if str(t["branch"]) != br:
                continue
            if not first:
                var con := _dark("▼", 15, Color("9aa8c0"))
                con.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
                list.add_child(con)
            first = false
            var owned: bool = Save.has_talent(tid)
            var req: String = str(t.get("req", ""))
            var req_ok: bool = req == "" or Save.has_talent(req)
            var card := Ui.panel(Color("e8ddfb") if owned else (Color.WHITE if req_ok else Color("e9e9f0")), 12.0)
            var row := Ui.hbox(10)
            card.add_child(row)
            row.add_child(Ui.icon_rect(str(t["icon"]), 54.0))
            var v := Ui.vbox(1)
            v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            row.add_child(v)
            v.add_child(_dark(str(t["name"]), 23, Color("2b2140")))
            var dl := _dark(str(t["desc"]), 17, Color("5a4a7a"))
            dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            v.add_child(dl)
            var state_txt := ""
            if owned:
                state_txt = "Unlocked!"
            elif not req_ok:
                state_txt = "Requires: %s" % str(D.TALENTS[req]["name"])
            else:
                state_txt = "Cost: %d token%s" % [int(t["cost"]), "" if int(t["cost"]) == 1 else "s"]
            v.add_child(_dark(state_txt, 15, Color("3e9e4a") if owned else (Color("9a6a2a") if req_ok else Color("8a8fa8"))))
            var b: Button
            if owned:
                b = Ui.button("OWNED", Color("4caf50"), 148.0, 74.0, 20)
                b.disabled = true
            elif not req_ok:
                b = Ui.button("LOCKED", Color("8a9bb8"), 148.0, 74.0, 18)
                b.disabled = true
                Ui.tip(b, "Unlock %s first" % str(D.TALENTS[req]["name"]))
            else:
                b = Ui.button("%d token%s" % [int(t["cost"]), "" if int(t["cost"]) == 1 else "s"], Color("9b5de5") if Save.rebirth_tokens() >= int(t["cost"]) else Color("8a9bb8"), 148.0, 74.0, 19)
                b.icon = Sp.tex("icons", "ui_star")
                b.expand_icon = true
                b.add_theme_constant_override("icon_max_width", 24)
                b.pressed.connect(_buy_talent.bind(tid))
            b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            row.add_child(b)
            list.add_child(card)

func _buy_talent(id: String) -> void:
    if Save.buy_talent(id):
        Audio.play("purchase")
        _confirm_respec = false
        _clear()
        _build_upgrades()
    else:
        Audio.play("deny")
        app.toast("Not enough Rebirth tokens!")

func _respec_pressed() -> void:
    if not _confirm_respec:
        _confirm_respec = true
        _clear()
        _build_upgrades()
        return
    _confirm_respec = false
    var back: int = Save.respec_talents()
    Audio.play("purchase")
    app.toast("Refunded %d tokens!" % back)
    _clear()
    _build_upgrades()

func _set_upg_tab(tab: String) -> void:
    upg_tab = tab
    show_screen("upgrades")

func _buy_sanctum(id: String) -> void:
    if Save.buy_sanctum(id):
        Audio.play("purchase")
        show_screen("upgrades")
    else:
        Audio.play("deny")
        app.toast("Not enough Rebirth tokens!")

func _buy_training(id: String) -> void:
    if Save.buy_training(id):
        Audio.play("purchase")
        show_screen("upgrades")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")

func _buy_gear(id: String) -> void:
    if Save.buy_gear(id):
        Audio.play("purchase")
        show_screen("upgrades")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")

func _equip_trinket(id: String) -> void:
    if Save.equip_trinket(id):
        Audio.play("card_pick")
    else:
        Audio.play("deny")
        app.toast("Only 2 trinkets can be equipped!")
    show_screen("upgrades")

func _save_trinket_preset(i: int) -> void:
    Save.save_trinket_preset(i)
    Audio.play("card_pick")
    app.toast("Trinket preset %d saved" % (i + 1))
    show_screen("upgrades")

func _load_trinket_preset(i: int) -> void:
    if Save.apply_trinket_preset(i):
        Audio.play("card_pick")
        app.toast("Trinket preset %d loaded" % (i + 1))
    else:
        Audio.play("deny")
    show_screen("upgrades")


# ------------------------------------------------------------ chests
func _build_chests() -> void:
    _header("CHESTS")
    var sc := _scroll(122.0)
    var list := Ui.vbox(10)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    list.add_child(_dark("TRAVELING MERCHANT  (new offers every day)", 23, Color("b0532a")))
    var offers: Array = Save.merchant_offers()
    for i in offers.size():
        var o: Dictionary = offers[i]
        var mcardc := Ui.panel(Color("ffe9a8") if not bool(o["done"]) else Color("efeef4"), 10.0)
        var mrowc := Ui.hbox(10)
        mcardc.add_child(mrowc)
        var icmc := Ui.icon_rect(str(o.get("icon", "p_purse")), 46.0)
        if bool(o["done"]):
            icmc.modulate = Color(0.5, 0.5, 0.55, 0.7)
        mrowc.add_child(icmc)
        var mnm := _dark(str(o["text"]), 21, Color("2b2140") if not bool(o["done"]) else Color("8a8fa8"))
        mnm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        mrowc.add_child(mnm)
        var mbtnc: Button
        if bool(o["done"]):
            mbtnc = Ui.button("SOLD", Color("8a9bb8"), 140.0, 66.0, 20)
            mbtnc.disabled = true
        else:
            mbtnc = Ui.button(str(int(o["cost"])), Color("ffb03c"), 140.0, 66.0, 21)
            mbtnc.icon = Sp.tex("items", "coin")
            mbtnc.expand_icon = true
            mbtnc.add_theme_constant_override("icon_max_width", 26)
            mbtnc.pressed.connect(_buy_merchant.bind(i))
        mbtnc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        mrowc.add_child(mbtnc)
        list.add_child(mcardc)
    list.add_child(Ui.spacer(0, 6))
    if last_roll_text != "":
        var rp := Ui.panel(Color("ffe9a8"), 16.0, "panel")
        var rl := _dark(last_roll_text, 25, Color("2b2140"))
        rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        rp.add_child(rl)
        list.add_child(rp)
    for tier in D.CHEST_ORDER:
        var c: Dictionary = D.CHESTS[tier]
        var card := Ui.panel(Color.WHITE, 14.0)
        var h := Ui.hbox(12)
        card.add_child(h)
        h.add_child(Ui.tex_rect(Sp.kit(str(c["kit"])), 92.0, 92.0))
        var tv := Ui.vbox(1)
        tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        h.add_child(tv)
        tv.add_child(_dark(str(c["name"]), 26, Color("2b2140")))
        var od := _dark(str(c["odds"]), 14, Color("5a4a7a"))
        od.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        tv.add_child(od)
        var opened: int = int(Save.data["chests"]["opened"].get(tier, 0))
        tv.add_child(_dark("Opened so far: %d" % opened, 14, Color("6a5a8a")))
        var bx := Ui.hbox(6)
        bx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        h.add_child(bx)
        var btn := Ui.button(str(int(c["cost"])), Color("ffb03c"), 120.0, 76.0, 20)
        btn.icon = Sp.tex("items", "coin")
        btn.expand_icon = true
        btn.add_theme_constant_override("icon_max_width", 24)
        btn.pressed.connect(_open_chest.bind(tier))
        bx.add_child(btn)
        var btnx := Ui.button("x10", Color("9b5de5"), 84.0, 76.0, 20)
        btnx.pressed.connect(_open_chest_x.bind(tier))
        bx.add_child(btnx)
        list.add_child(card)
    var hist: Array = Save.data["chests"]["history"]
    if not hist.is_empty():
        list.add_child(_dark("Recent loot", 24, Color("2b2140")))
        for e in hist:
            list.add_child(_dark("- %s: %s" % [str(D.CHESTS[e["tier"]]["name"]), str(e["text"])], 19, Color("5a4a7a")))

func _open_chest(tier: String) -> void:
    var r: Dictionary = Save.open_chest(tier)
    if r.is_empty():
        Audio.play("deny")
        app.toast("Not enough coins!")
        return
    Audio.play("chest_open")
    last_roll_text = "%s opened!  %s" % [str(D.CHESTS[tier]["name"]), str(r["text"])]
    show_screen("chests")
    _chest_pop(tier)

func _open_chest_x(tier: String) -> void:
    var r: Dictionary = Save.open_chest_x(tier, 10)
    if r.is_empty():
        Audio.play("deny")
        app.toast("Not enough coins!")
        return
    Audio.play("chest_open")
    last_roll_text = "%s  %s" % [str(D.CHESTS[tier]["name"]), str(r["text"])]
    show_screen("chests")
    _chest_pop(tier, 1.18)

## Cosmetic chest pop: the chest hops up, squashes and fades over the chests screen.
func _chest_pop(tier: String, big: float = 1.0) -> void:
    if Save.selftest or cur != "chests":
        return
    var c := Ui.tex_rect(Sp.kit(str(D.CHESTS[tier]["kit"])), 230.0 * big, 230.0 * big)
    c.pivot_offset = c.size * 0.5
    c.position = Vector2(_vs().x * 0.5 - c.size.x * 0.5, 330.0 - c.size.y * 0.5)
    content.add_child(c)
    c.scale = Vector2(0.2, 0.2)
    var tw := create_tween()
    tw.tween_property(c, "scale", Vector2(1.18, 1.18), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tw.tween_property(c, "scale", Vector2(1.0, 1.0), 0.10)
    tw.tween_interval(0.22)
    tw.tween_property(c, "modulate:a", 0.0, 0.22)
    tw.tween_callback(c.queue_free)

func _buy_merchant(idx: int) -> void:
    var of: Array = Save.merchant_offers()
    var label := ""
    if idx >= 0 and idx < of.size():
        label = str(of[idx]["text"])
    if Save.buy_merchant(idx):
        Audio.play("purchase")
        last_roll_text = "Merchant: " + label
        show_screen("chests")
    else:
        Audio.play("deny")
        app.toast("Not enough coins!")

# ------------------------------------------------------------ missions
func _build_missions() -> void:
    _header("MISSIONS")
    var sc := _scroll(122.0)
    var list := Ui.vbox(12)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    list.add_child(_dark("3 new missions every day (offline, date-seeded).", 21, Color("2b2140")))
    var m: Dictionary = Save.data["missions"]
    var dlist: Array = m.get("list", [])
    for i in dlist.size():
        var e: Dictionary = dlist[i]
        var tpl: Dictionary = D.mission_template(str(e["id"]))
        var claimed: bool = bool(e.get("claimed", false))
        var done: bool = float(e["progress"]) >= float(e["need"])
        var card := Ui.panel(Color("d6f6d0") if done else Color.WHITE, 14.0)
        var row := Ui.hbox(10)
        card.add_child(row)
        row.add_child(Ui.icon_rect(str(tpl["icon"]), 62.0))
        var v := Ui.vbox(4)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        v.add_child(_dark(str(tpl["text"]) % int(e["target"]), 23, Color("2b2140")))
        var bar := Ui.Bar.new(360.0, 20.0, Color("4fb85a"))
        bar.set_ratio(float(e["progress"]) / maxf(float(e["need"]), 1.0))
        v.add_child(bar)
        var ptxt := ""
        if str(tpl["stat"]) == "max_time":
            ptxt = "%s / %s" % [D.fmt_time(float(e["progress"])), D.fmt_time(float(e["need"]))]
        else:
            ptxt = "%d / %d" % [int(minf(float(e["progress"]), float(e["need"]))), int(e["need"])]
        v.add_child(_dark(ptxt, 17, Color("5a4a7a")))
        var rew := int(tpl["reward"])
        var btn: Button
        if claimed:
            btn = Ui.button("DONE", Color("4fb85a"), 172.0, 80.0, 24)
            btn.disabled = true
        elif done:
            btn = Ui.button("Claim %d" % rew, Color("ffb03c"), 172.0, 80.0, 23)
            btn.icon = Sp.tex("items", "coin")
            btn.expand_icon = true
            btn.add_theme_constant_override("icon_max_width", 30)
            btn.pressed.connect(_claim_mission.bind(i))
        else:
            btn = Ui.button("%d" % rew, Color("8a9bb8"), 172.0, 80.0, 24)
            btn.icon = Sp.tex("items", "coin")
            btn.expand_icon = true
            btn.add_theme_constant_override("icon_max_width", 30)
            btn.disabled = true
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        row.add_child(btn)
        list.add_child(card)
    var bonus_claimed: bool = bool(m.get("bonus_claimed", false))
    var brow := Ui.hbox(10)
    brow.add_child(Ui.icon_rect("ui_gift", 54.0))
    var btxt := "Daily bonus claimed!" if bonus_claimed else "Claim all 3 for a +%d coin bonus" % D.MISSION_BONUS
    var bt := _dark(btxt, 23, Color("2b2140"))
    bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    brow.add_child(bt)
    list.add_child(brow)
    list.add_child(Ui.spacer(0, 10))
    list.add_child(Ui.spacer(0, 8))
    list.add_child(_dark("WEEKLY QUEST BOARD  (resets every week)", 22, Color("2f7a3a")))
    for wi in Save.data["wquests"]["list"].size():
        var wq: Dictionary = Save.data["wquests"]["list"][wi]
        var wqcard := Ui.panel(Color("d6f6d0") if bool(wq["claimed"]) else Color.WHITE, 10.0)
        var wqrow := Ui.hbox(10)
        wqcard.add_child(wqrow)
        var wqv := Ui.vbox(1)
        wqv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        wqrow.add_child(wqv)
        wqv.add_child(_dark(str(wq["text"]), 22, Color("2b2140")))
        wqv.add_child(_dark("Progress %d / %d  -  +%d coins" % [int(wq["progress"]), int(wq["target"]), int(wq["reward"])], 15, Color("5a4a7a")))
        var wqbtn := Ui.button("DONE" if bool(wq["claimed"]) else "CLAIM", Color("4fb85a") if bool(wq["claimed"]) else Color("4caf50"), 128.0, 60.0, 18)
        if bool(wq["claimed"]) or float(wq["progress"]) < float(wq["target"]):
            wqbtn.disabled = true
        wqbtn.pressed.connect(_claim_wquest.bind(wi))
        wqbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        wqrow.add_child(wqbtn)
        list.add_child(wqcard)
    list.add_child(_dark("WEEKLY CONTRACTS  (reset every week - each pays 1 Rebirth token)", 22, Color("5b32b0")))
    var clst: Array = Save.data["contracts"].get("list", [])
    for i in clst.size():
        var ce: Dictionary = clst[i]
        var claimed2: bool = bool(ce.get("claimed", false))
        var done2: bool = float(ce["progress"]) >= float(ce["target"])
        var ccard := Ui.panel(Color("d6f6d0") if claimed2 else Color.WHITE, 12.0)
        var crow := Ui.hbox(10)
        ccard.add_child(crow)
        crow.add_child(Ui.icon_rect("ui_star", 52.0))
        var cv := Ui.vbox(3)
        cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        crow.add_child(cv)
        cv.add_child(_dark(Save.contract_text(ce), 21, Color("2b2140")))
        var cbar := Ui.Bar.new(300.0, 16.0, Color("9b5de5"))
        cbar.set_ratio(float(ce["progress"]) / maxf(float(ce["target"]), 1.0))
        cv.add_child(cbar)
        cv.add_child(_dark("%d / %d" % [int(minf(float(ce["progress"]), float(ce["target"]))), int(ce["target"])], 15, Color("5a4a7a")))
        var cbtn: Button
        if claimed2:
            cbtn = Ui.button("DONE", Color("4fb85a"), 170.0, 72.0, 20)
            cbtn.disabled = true
        elif done2:
            cbtn = Ui.button("Claim +1 token", Color("9b5de5"), 170.0, 72.0, 16)
            cbtn.pressed.connect(_claim_contract.bind(i))
        else:
            cbtn = Ui.button("1 token", Color("8a9bb8"), 170.0, 72.0, 20)
            cbtn.disabled = true
        cbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        crow.add_child(cbtn)
        list.add_child(ccard)

func _claim_contract(idx: int) -> void:
    if Save.claim_contract(idx):
        Audio.play("purchase")
        app.toast("+1 Rebirth token!")
    else:
        Audio.play("deny")
    show_screen("missions")

func _claim_mission(idx: int) -> void:
    var rew: int = Save.claim_mission(idx)
    if rew > 0:
        Audio.play("purchase")
        app.toast("+%d coins!" % rew)
    else:
        Audio.play("deny")
    show_screen("missions")


# ------------------------------------------------------------ achievements
func _build_achievements() -> void:
    _header("AWARDS")
    var tabs := Ui.hbox(8)
    tabs.position = Vector2(18, 116)
    content.add_child(tabs)
    for t in [["awards", "Awards"], ["compendium", "Compendium"], ["stats", "Stats"], ["records", "Records"], ["trophies", "Trophies"]]:
        var tb := Ui.button(str(t[1]), Color("4fa3f7") if ach_tab == t[0] else Color("8a9bb8"), 128.0, 70.0, 20)
        tb.pressed.connect(_set_ach_tab.bind(str(t[0])))
        tabs.add_child(tb)
    if ach_tab == "compendium":
        _build_compendium()
        return
    if ach_tab == "stats":
        _build_stats()
        return
    if ach_tab == "records":
        _build_records()
        return
    if ach_tab == "trophies":
        _build_trophies()
        return
    var sc := _scroll(200.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var qdone := 0
    for qid in D.QUEST_ORDER:
        if Save.data["quests"].has(qid):
            qdone += 1
    var qcard := Ui.panel(Color("e8f2ff"), 10.0)
    var qv := Ui.vbox(4)
    qcard.add_child(qv)
    qv.add_child(_dark("QUEST LINE  -  %d / %d complete" % [qdone, D.QUEST_ORDER.size()], 22, Color("2e6ab0")))
    var shown_q := 0
    for qid in D.QUEST_ORDER:
        var qd: Dictionary = D.QUESTS[qid]
        var doneq: bool = Save.data["quests"].has(qid)
        if doneq and qdone < D.QUEST_ORDER.size():
            continue
        if shown_q >= 4:
            break
        shown_q += 1
        var qst: Vector2 = Save.quest_state(qid)
        var qtxt := ("[DONE] %s" % str(qd["text"])) if doneq else ("[ ] %s  (%d/%d)" % [str(qd["text"]), int(qst.x), int(qst.y)])
        qv.add_child(_dark("%s  -  +%d coins" % [qtxt, int(qd["reward"])], 17, Color("3e9e4a") if doneq else Color("4a3f66")))
    list.add_child(qcard)
    for id in D.ACH_ORDER:
        var a: Dictionary = D.ACHIEVEMENTS[id]
        var unlocked: bool = Save.data["achievements"].has(id)
        var st: Vector2 = Save.ach_state(id)
        var card := Ui.panel(Color("d6f6d0") if unlocked else Color.WHITE, 10.0)
        var row := Ui.hbox(10)
        card.add_child(row)
        var ic := Ui.icon_rect(str(a["icon"]), 54.0)
        if not unlocked:
            ic.modulate = Color(0.35, 0.33, 0.45, 0.8)
        row.add_child(ic)
        var v := Ui.vbox(1)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        v.add_child(_dark(str(a["name"]), 24, Color("2b2140")))
        v.add_child(_dark(str(a["text"]), 18, Color("5a4a7a")))
        var prog := ""
        if unlocked:
            prog = "Unlocked!"
        elif st.y > 1.0:
            prog = "%d / %d" % [int(st.x), int(st.y)]
        v.add_child(_dark(prog, 16, Color("3e9e4a") if unlocked else Color("8a8fa8")))
        var rw := Ui.hbox(4)
        rw.add_child(Ui.tex_rect(Sp.tex("items", "coin"), 30.0))
        rw.add_child(_dark(str(int(a["reward"])), 22, Color("b06e10")))
        rw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        row.add_child(rw)
        list.add_child(card)

func _build_trophies() -> void:
    var sc := _scroll(200.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    list.add_child(_dark("TROPHY ROOM", 26, Color("2b2140")))
    var medals := [0, 0, 0]
    for sid in Save.data["stages"]["best"]:
        var mt := int(Save.data["stages"]["best"][sid].get("medal", 0))
        if mt >= 1 and mt <= 3:
            medals[mt - 1] = int(medals[mt - 1]) + 1
    var qdone := 0
    for qid in D.QUEST_ORDER:
        if Save.data["quests"].has(qid):
            qdone += 1
    var rows := [
        ["trinket:crown", "Sugarpocalypse Crown", "OWNED" if Save.trinket_unlocked("crown") else "clear the final stage"],
        ["ui_star", "Gold medals", str(int(medals[2]))],
        ["ui_skull", "Silver medals", str(int(medals[1]))],
        ["ui_skull", "Bronze medals", str(int(medals[0]))],
        ["relic:crit_lens", "Most relics in one run", str(int(Save.data["stats"].get("relics_max", 0)))],
        ["p_clover", "Rumble wins", str(Save.rumble_wins())],
        ["ui_check", "Quest line", "%d / %d" % [qdone, D.QUEST_ORDER.size()]],
        ["nav_achieve", "Achievements", "%d / %d" % [Save.data["achievements"].size(), D.ACH_ORDER.size()]],
    ]
    for rw in rows:
        var tcard := Ui.panel(Color.WHITE, 10.0)
        var trow := Ui.hbox(10)
        tcard.add_child(trow)
        trow.add_child(Ui.icon_rect(str(rw[0]), 44.0))
        var tv2 := Ui.vbox(1)
        tv2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        trow.add_child(tv2)
        tv2.add_child(_dark(str(rw[1]), 21, Color("2b2140")))
        tv2.add_child(_dark(str(rw[2]), 15, Color("5a4a7a")))
        list.add_child(tcard)
    list.add_child(Ui.spacer(0, 8))
    list.add_child(_dark("TITLES  -  pick one to show on the title screen and results", 22, Color("2b2140")))
    var cur_t: String = str(Save.data.get("title", ""))
    for tt in D.TITLES:
        var tgot: bool = Save.data["achievements"].has(str(tt["ach"]))
        var tcard2 := Ui.panel(Color("ffe9a8") if cur_t == str(tt["id"]) else Color.WHITE, 10.0)
        var trow2 := Ui.hbox(10)
        tcard2.add_child(trow2)
        var tic := Ui.icon_rect("ui_star", 40.0)
        if not tgot:
            tic.modulate = Color(0.35, 0.33, 0.45, 0.6)
        trow2.add_child(tic)
        var tv3 := Ui.vbox(1)
        tv3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        trow2.add_child(tv3)
        var ach_name: String = str(D.ACHIEVEMENTS[str(tt["ach"])]["name"])
        tv3.add_child(_dark(str(tt["name"]), 21, Color("2b2140") if tgot else Color("8a8fa8")))
        tv3.add_child(_dark(("Earned: " + ach_name) if tgot else ("From: " + ach_name), 14, Color("3e9e4a") if tgot else Color("9a6a2a")))
        if tgot:
            if cur_t == str(tt["id"]):
                var abt := Ui.button("ACTIVE", Color("4fb85a"), 126.0, 60.0, 17)
                abt.disabled = true
                abt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                trow2.add_child(abt)
            else:
                var sbt := Ui.button("SET", Color("4caf50"), 126.0, 60.0, 22)
                sbt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
                sbt.pressed.connect(_set_title.bind(str(tt["id"])))
                trow2.add_child(sbt)
        list.add_child(tcard2)
    if cur_t != "":
        var rmt := Ui.button("Remove Title", Color("8a9bb8"), 300.0, 70.0, 20)
        rmt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        rmt.pressed.connect(_set_title.bind(""))
        list.add_child(rmt)

func _set_title(id: String) -> void:
    if Save.set_title(id):
        Audio.play("card_pick")
    else:
        Audio.play("deny")
    show_screen("achievements")

func _set_ach_tab(tab: String) -> void:
    ach_tab = tab
    show_screen("achievements")

var _comp_query := ""

func _build_compendium() -> void:
    var sc := _scroll(200.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var srow := Ui.hbox(8)
    var le := LineEdit.new()
    le.placeholder_text = "Search weapons, enemies, bosses, items, relics, pets..."
    le.text = _comp_query
    le.max_length = 40
    le.custom_minimum_size = Vector2(0.0, 58.0)
    le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    le.add_theme_font_size_override("font_size", Ui.fs(22))
    srow.add_child(le)
    var clr := Ui.button("X", Color("8a9bb8"), 64.0, 58.0, 24)
    clr.pressed.connect(_clear_comp_search.bind(le))
    srow.add_child(clr)
    list.add_child(srow)
    var dyn := Ui.vbox(8)
    dyn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_child(dyn)
    le.text_changed.connect(_on_comp_search.bind(dyn))
    _fill_compendium(dyn)


func _clear_comp_search(le: LineEdit) -> void:
    le.text = ""


func _on_comp_search(q: String, dyn: VBoxContainer) -> void:
    _comp_query = q
    _fill_compendium(dyn)


func _comp_match(q: String, parts: Array) -> bool:
    if q == "":
        return true
    for p in parts:
        if str(p).to_lower().contains(q):
            return true
    return false


func _fill_compendium(dyn: VBoxContainer) -> void:
    for c in dyn.get_children():
        dyn.remove_child(c)
        c.queue_free()
    var q := _comp_query.strip_edges().to_lower()
    var any_found := false
    var cprog: Dictionary = Save.comp_progress()
    var cmark := []
    for mm in D.COMP_MILESTONES:
        cmark.append(("%d%%" % int(mm)) + (" OK" if Save.data["comp_claimed"].has(int(mm)) else ""))
    var cpl := _dark("Compendium %d/%d (%d%%) - milestones: %s" % [int(cprog["found"]), int(cprog["total"]), int(cprog["pct"]), "  ".join(cmark)], 16, Color("7a4ee0"))
    cpl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dyn.add_child(cpl)
    var hdr := false
    for id in D.WEAPON_ORDER:
        var w: Dictionary = D.WEAPONS[id]
        if not _comp_match(q, [str(w["name"]), str(w["desc"]), str(id), str(w.get("evo_name", "")), str(w.get("evo2_name", ""))]):
            continue
        if not hdr:
            hdr = true
            dyn.add_child(_dark("WEAPONS (%d)  -  starter wins %d/%d" % [D.WEAPON_ORDER.size(), Save.data["weapon_wins"].size(), D.WEAPON_ORDER.size()], 24, Color("2b2140")))
        any_found = true
        var card := Ui.panel(Color.WHITE, 8.0)
        var row := Ui.hbox(8)
        card.add_child(row)
        row.add_child(Ui.icon_rect(str(w["icon"]), 44.0))
        var v := Ui.vbox(0)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        v.add_child(_dark(str(w["name"]), 21, Color("2b2140")))
        var evo_txt := ""
        if str(w.get("evo_passive", "")) != "" and D.PASSIVES.has(str(w["evo_passive"])):
            evo_txt = " | Evo: %s (%s)" % [str(w.get("evo_name", "")), str(D.PASSIVES[str(w["evo_passive"])]["name"])]
            if str(w.get("evo2_passive", "")) != "" and D.PASSIVES.has(str(w["evo2_passive"])):
                evo_txt += " | Alt: %s (%s)" % [str(w.get("evo2_name", "")), str(D.PASSIVES[str(w["evo2_passive"])]["name"])]
        if str(w["icon"]).begins_with("mod_"):
            evo_txt += " | MOD WEAPON"
        var wd := _dark("%s%s" % [str(w["desc"]), evo_txt], 14, Color("5a4a7a"))
        wd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(wd)
        var wks: int = int(Save.data["weapon_kills"].get(str(id), 0))
        v.add_child(_dark("Mastery Lv %d  (%d kills)  |  Starter win: %s" % [D.wm_level(wks), wks, "DONE" if Save.data["weapon_wins"].has(str(id)) else "win a run starting with it (+100 coins)"], 13, Color("b06e10")))
        dyn.add_child(card)
    var ehdr := false
    for id in D.ENEMY_ORDER:
        var e: Dictionary = D.ENEMIES[id]
        if not _comp_match(q, [str(e["cell"]), str(D.ENEMY_DESC.get(id, "")), str(id)]):
            continue
        if not ehdr:
            ehdr = true
            any_found = true
            dyn.add_child(Ui.spacer(0, 8))
            dyn.add_child(_dark("ENEMIES (%d)" % D.ENEMY_ORDER.size(), 26, Color("2b2140")))
        var row2 := Ui.hbox(8)
        row2.add_child(Ui.tex_rect(Sp.tex("monsters", str(e["cell"])), 44.0))
        var ev := Ui.vbox(0)
        ev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row2.add_child(ev)
        ev.add_child(_dark(str(e["cell"]).capitalize(), 20, Color("2b2140")))
        ev.add_child(_dark(str(D.ENEMY_DESC.get(id, "")), 15, Color("5a4a7a")))
        dyn.add_child(row2)
    var bhdr := false
    for id in D.BOSS_ORDER:
        var bd: Dictionary = D.BOSSES[id]
        if not _comp_match(q, [str(bd["name"]), str(D.BOSS_DESC.get(id, "")), str(id)]):
            continue
        if not bhdr:
            bhdr = true
            any_found = true
            dyn.add_child(Ui.spacer(0, 8))
            dyn.add_child(_dark("BOSSES (%d)" % D.BOSS_ORDER.size(), 26, Color("2b2140")))
        var row3 := Ui.hbox(8)
        row3.add_child(Ui.tex_rect(Sp.tex("bosses", str(bd["cell"])), 48.0))
        var bv := Ui.vbox(0)
        bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row3.add_child(bv)
        bv.add_child(_dark(str(bd["name"]), 20, Color("2b2140")))
        bv.add_child(_dark(str(D.BOSS_DESC.get(id, "")), 15, Color("5a4a7a")))
        dyn.add_child(row3)
    var ihdr := false
    for iid in D.ITEM_ORDER:
        var it: Dictionary = D.ITEMS[iid]
        if not _comp_match(q, [str(it["name"]), str(iid), str(D.ITEM_SLOT_NAMES[str(it["slot"])])]):
            continue
        if not ihdr:
            ihdr = true
            any_found = true
            dyn.add_child(Ui.spacer(0, 8))
            dyn.add_child(_dark("ITEMS (%d)" % D.ITEM_ORDER.size(), 26, Color("2b2140")))
        var lv: int = Save.item_level(iid)
        var row4 := Ui.hbox(8)
        var pic := Ui.icon_rect(str(it["icon"]), 36.0)
        if lv <= 0:
            pic.modulate = Color(0.35, 0.33, 0.45, 0.6)
        row4.add_child(pic)
        var nm := _dark("%s  (%s)" % [str(it["name"]), str(D.ITEM_SLOT_NAMES[str(it["slot"])])], 18, Color("2b2140") if lv > 0 else Color("8a8fa8"))
        nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row4.add_child(nm)
        var itxt := "not found"
        if lv > 0:
            itxt = "Lv %d  %s" % [lv, D.item_stat_text(iid, lv)]
        row4.add_child(_dark(itxt, 13, Color("5a4a7a") if lv > 0 else Color("a0a4b8")))
        dyn.add_child(row4)
    var rhdr := false
    for rid in D.RELIC_ORDER:
        var rd: Dictionary = D.RELICS[rid]
        if not _comp_match(q, [str(rd["name"]), str(rd["desc"]), str(rid)]):
            continue
        if not rhdr:
            rhdr = true
            any_found = true
            dyn.add_child(Ui.spacer(0, 8))
            dyn.add_child(_dark("RELICS (%d)" % D.RELIC_ORDER.size(), 26, Color("2b2140")))
        var rrow := Ui.hbox(8)
        rrow.add_child(Ui.icon_rect(str(rd["icon"]), 44.0))
        var rv := Ui.vbox(0)
        rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        rrow.add_child(rv)
        rv.add_child(_dark(str(rd["name"]), 20, Color("2b2140")))
        rv.add_child(_dark(str(rd["desc"]), 15, Color("5a4a7a")))
        dyn.add_child(rrow)
    var phdr := false
    for pid in D.PET_ORDER:
        var pd: Dictionary = D.PETS[pid]
        if not _comp_match(q, [str(pd["name"]), str(pd["desc"]), str(pd["ability"]), str(pid)]):
            continue
        if not phdr:
            phdr = true
            any_found = true
            dyn.add_child(Ui.spacer(0, 8))
            dyn.add_child(_dark("PETS (%d)" % D.PET_ORDER.size(), 26, Color("2b2140")))
        var prow := Ui.hbox(8)
        prow.add_child(Ui.tex_rect(Sp.tex("pets", str(pid)), 52.0))
        var pv := Ui.vbox(0)
        pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        prow.add_child(pv)
        pv.add_child(_dark("%s  -  %s" % [str(pd["name"]), str(pd["desc"])], 19, Color("2b2140")))
        pv.add_child(_dark("%s  |  Unlock: %s" % [str(pd["ability"]), str(pd["unlock"])], 14, Color("5a4a7a")))
        dyn.add_child(prow)
    if q != "" and not any_found:
        dyn.add_child(_dark("No compendium entries match \"%s\"." % _comp_query.strip_edges(), 19, Color("6a5a8a")))

func _build_stats() -> void:
    var sc := _scroll(200.0)
    var list := Ui.vbox(10)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    var st: Dictionary = Save.data["stats"]
    var done_ach: int = Save.data["achievements"].size()
    var cleared := 0
    var medals := 0
    for s in D.STAGES:
        var b: Dictionary = Save.stage_best(str(s["id"]))
        if bool(b.get("cleared", false)):
            cleared += 1
        medals += Save.medal_best(str(s["id"]))
    var comp := int(round(100.0 * (float(done_ach) / float(D.ACH_ORDER.size()) + float(cleared) / float(D.STAGES.size()) + float(medals) / 30.0) / 3.0))
    var hcard := Ui.panel(Color("ffe9a8"), 12.0)
    var hv := Ui.vbox(2)
    hcard.add_child(hv)
    hv.add_child(_dark("COMPLETION  %d%%" % comp, 26, Color("b06e10")))
    hv.add_child(_dark("Achievements %d / %d  -  Stages cleared %d / %d  -  Medals %d / 30" % [done_ach, D.ACH_ORDER.size(), cleared, D.STAGES.size(), medals], 16, Color("5a4a7a")))
    list.add_child(hcard)
    var rows := [
        ["Runs finished", str(int(st["runs"]))],
        ["Total kills", str(int(st["kills"]))],
        ["Bosses defeated", str(int(st["boss_kills"]))],
        ["Elites popped", str(int(st["elites"]))],
        ["Evolutions", str(int(st["evolutions"]))],
        ["Best level in a run", str(int(st["best_level"]))],
        ["Best Overdrive", D.fmt_time(float(st["best_od"]))],
        ["Chaos clears", str(int(st["chaos_clears"]))],
        ["Daily challenges won", str(int(st["daily_runs"]))],
        ["Chests opened", str(int(st["chests_opened"]))],
        ["Gauntlet wins", str(int(st["rush_wins"]))],
        ["Best Gauntlet time", D.fmt_time(float(Save.data["rush"].get("best_time", 0.0)))],
        ["Coins earned", str(int(st["coins_earned"]))],
        ["Coins spent", str(int(st["coins_spent"]))],
        ["Best hero mastery", "Lv %d" % int(st["mastery_max"])],
        ["Items owned", "%d / %d" % [Save.data["items"].size(), D.ITEM_ORDER.size()]],
        ["Best item level", "Lv %d" % int(st["item_max_level"])],
        ["Rebirth level", "%d  (%d tokens)" % [Save.rebirth_level(), Save.rebirth_tokens()]],
    ]
    for r in rows:
        var row := Ui.hbox(8)
        var l := _dark(str(r[0]), 20, Color("2b2140"))
        l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(l)
        row.add_child(_dark(str(r[1]), 21, Color("7a4ee0")))
        list.add_child(row)
    list.add_child(_dark("STAGE RECORDS", 24, Color("2b2140")))
    for s in D.STAGES:
        var sb2: Dictionary = Save.stage_best(str(s["id"]))
        var rec := "not cleared"
        if bool(sb2.get("cleared", false)):
            rec = D.fmt_time(float(sb2.get("best_time", 0.0)))
        var mnames := ["-", "Bronze", "Silver", "Gold"]
        var mrec: String = str(mnames[clampi(Save.medal_best(str(s["id"])), 0, 3)])
        var rrow := Ui.hbox(8)
        var rl := _dark(str(s["name"]), 17, Color("2b2140"))
        rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        rrow.add_child(rl)
        rrow.add_child(_dark("%s  |  Medal: %s" % [rec, mrec], 15, Color("5a4a7a")))
        list.add_child(rrow)
    list.add_child(Ui.spacer(0, 4))
    list.add_child(_dark("RECENT RUNS", 24, Color("2b2140")))
    var hist: Array = Save.data["history"]
    if hist.is_empty():
        list.add_child(_dark("No runs yet.", 17, Color("6a5a8a")))
    for i in mini(hist.size(), 10):
        var e2: Dictionary = hist[i]
        var res := "WIN" if bool(e2.get("win", false)) else "loss"
        list.add_child(_dark("%s  %s  with %s  -  %s  -  %d kills  -  +%d coins" % [res, str(D.stage(str(e2["stage"]))["name"]), str(D.hero(str(e2["hero"]))["name"]), D.fmt_time(float(e2["time"])), int(e2["kills"]), int(e2["coins"])], 15, Color("5a4a7a")))


# ------------------------------------------------------------ settings
const XP_MULTS := [1, 2, 5, 10]
const SPEEDS := [0.5, 0.75, 1.0, 1.5, 2.0, 2.5, 3.0]

## Local leaderboards: best results per stage, per hero and per mode (all on this device).
func _build_records() -> void:
    var sc := _scroll(200.0)
    var list := Ui.vbox(8)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(list)
    list.add_child(_dark("LOCAL LEADERBOARDS - your best runs on this device", 22, Color("2b2140")))
    list.add_child(_dark("STAGES", 26, Color("7a4ee0")))
    var boards: Dictionary = Save.data.get("boards", {})
    for s in D.STAGES:
        var sid: String = str(s["id"])
        var b: Dictionary = Save.stage_best(sid)
        var bd: Dictionary = boards.get(sid, {})
        if not bool(b.get("cleared", false)) and bd.is_empty():
            continue
        var card := Ui.panel(Color.WHITE, 8.0)
        var row := Ui.hbox(8)
        card.add_child(row)
        row.add_child(Ui.tex_rect(Sp.tex("tiles", int(s["tile_row"]) * 4), 44.0, 44.0))
        var v := Ui.vbox(0)
        v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(v)
        v.add_child(_dark(str(s["name"]), 20, Color("2b2140")))
        var med := int(Save.medal_best(sid))
        var bits := []
        if bool(b.get("cleared", false)):
            bits.append("Best time %s" % D.fmt_time(float(b.get("best_time", 0.0))))
            bits.append("Medal: %s" % (str(D.MEDAL_NAMES[med - 1]) if med > 0 else "-"))
        if int(b.get("asc", 0)) > 0:
            bits.append("Best Asc %d" % int(b["asc"]))
        if int(bd.get("kills", 0)) > 0:
            bits.append("Most kills %d" % int(bd["kills"]))
        if int(bd.get("level", 0)) > 0:
            bits.append("Highest level %d" % int(bd["level"]))
        var bl := _dark("  |  ".join(bits), 15, Color("5a4a7a"))
        bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        v.add_child(bl)
        list.add_child(card)
    list.add_child(Ui.spacer(0, 6))
    list.add_child(_dark("HEROES", 26, Color("7a4ee0")))
    var hboards: Dictionary = Save.data.get("hero_boards", {})
    for h in D.HEROES:
        var hid: String = str(h["id"])
        var hb: Dictionary = hboards.get(hid, {})
        if hb.is_empty() and not Save.hero_unlocked(hid):
            continue
        var hrow := Ui.hbox(8)
        hrow.add_child(Ui.tex_rect(Sp.hero_tex(hid, 0), 40.0, 40.0))
        var hv := Ui.vbox(0)
        hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        hrow.add_child(hv)
        hv.add_child(_dark("%s  -  Mastery Lv %d" % [str(h["name"]), int(Save.mastery_level(hid))], 19, Color("2b2140")))
        var hbits := []
        if int(hb.get("kills", 0)) > 0:
            hbits.append("Most kills %d" % int(hb["kills"]))
        if int(hb.get("level", 0)) > 0:
            hbits.append("Highest level %d" % int(hb["level"]))
        if int(hb.get("wins", 0)) > 0:
            hbits.append("Wins %d" % int(hb["wins"]))
        if not hbits.is_empty():
            hv.add_child(_dark("  |  ".join(hbits), 14, Color("5a4a7a")))
        list.add_child(hrow)
    list.add_child(Ui.spacer(0, 6))
    list.add_child(_dark("MODES & ENDLESS", 26, Color("7a4ee0")))
    var rb: Dictionary = Save.data["rush"]
    list.add_child(_dark("Boss Rush Gauntlet: %d wins, best time %s" % [int(rb.get("wins", 0)), D.fmt_time(float(rb.get("best_time", 0.0)))], 17, Color("2b2140")))
    list.add_child(_dark("Boss Blitz best: %d bosses  |  Relic Rush: start with %d relics" % [int(Save.data.get("blitz", {}).get("best", 0)), D.RELIC_RUSH_N], 17, Color("2b2140")))
    list.add_child(_dark("Odyssey: best leg %d / %d  |  clears %d" % [int(Save.odyssey_state().get("best_leg", 0)), D.odyssey_legs(), int(Save.odyssey_state().get("clears", 0))], 17, Color("2b2140")))
    var we: Dictionary = Save.weekly_endless()
    list.add_child(_dark("Weekly Endless best (%s): %d kills" % [str(we["seed"]), int(we["best"])], 17, Color("2b2140")))
    list.add_child(_dark("Best Overdrive survival: %s" % D.fmt_time(float(Save.data["stats"].get("best_od", 0))), 17, Color("2b2140")))
    list.add_child(Ui.spacer(0, 6))
    list.add_child(_dark("RUN HISTORY (last %d)" % Save.data["history"].size(), 26, Color("7a4ee0")))
    var hist: Array = Save.data["history"]
    if hist.is_empty():
        list.add_child(_dark("No runs yet - finish a run and it shows up here.", 17, Color("6a5a8a")))
    for i in mini(hist.size(), 40):
        var e2: Dictionary = hist[i]
        var res := "WIN" if bool(e2.get("win", false)) else "loss"
        var mtag := str(e2.get("mode", ""))
        if mtag == "" and int(e2.get("asc", 0)) > 0:
            mtag = "Asc %d" % int(e2["asc"])
        var hl := _dark("%s  %s  with %s  -  %s  -  %d kills  -  +%d coins" % [res, str(D.stage(str(e2["stage"]))["name"]), str(D.hero(str(e2["hero"]))["name"]), D.fmt_time(float(e2["time"])), int(e2["kills"]), int(e2["coins"])], 15, Color("5a4a7a"))
        if mtag != "":
            hl.text = "[%s]  %s" % [mtag, hl.text]
        hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        list.add_child(hl)

func _build_settings() -> void:
    _header("SETTINGS")
    var vs := _vs()
    var tabs := Ui.hbox(8)
    tabs.position = Vector2(18, 116)
    content.add_child(tabs)
    for t in [["audio", "Audio"], ["game", "Game"], ["keys", "Keys"], ["mods", "Mods"], ["cheats", "Cheats"], ["data", "Data"]]:
        var tb := Ui.button(str(t[1]), Color("4fa3f7") if settings_tab == t[0] else Color("8a9bb8"), 106.0, 72.0, 20)
        if t[0] == "cheats":
            tb.add_theme_color_override("font_color", Color("ffe066"))
        tb.pressed.connect(open_settings_tab.bind(str(t[0])))
        tabs.add_child(tb)
    var panel := Ui.panel(Color.WHITE, 22.0)
    panel.position = Vector2(18, 204)
    panel.size = Vector2(vs.x - 36.0, vs.y - 224.0)
    content.add_child(panel)
    # The tabs got tall (Game has ~18 rows) - scroll inside the panel (wheel + swipe, bar-less).
    var sc := ScrollContainer.new()
    sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    sc.scroll_deadzone = 16
    var sbv := sc.get_v_scroll_bar()
    var sb_empty := StyleBoxEmpty.new()
    for sname in ["scroll", "scroll_focus", "grabber", "grabber_highlight", "grabber_pressed"]:
        sbv.add_theme_stylebox_override(sname, sb_empty)
    panel.add_child(sc)
    var body := Ui.vbox(14)
    body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sc.add_child(body)
    _cur_scroll = sc
    if settings_tab == "audio":
        _slider_row(body, "Music volume", float(Save.setting("music", 0.8)), _set_music)
        _slider_row(body, "SFX volume", float(Save.setting("sfx", 0.9)), _set_sfx)
        body.add_child(_dark("All music and sounds are synthesized live (no audio files).", 18, Color("6a5a8a")))
    elif settings_tab == "game":
        var fs_on: bool = bool(Save.setting("fullscreen", false))
        var fsb := Ui.button("Fullscreen: %s" % ("ON" if fs_on else "OFF"), Color("4caf50") if fs_on else Color("8a9bb8"), 420.0, 86.0, 26)
        fsb.pressed.connect(_toggle_fullscreen)
        body.add_child(fsb)
        var shv: float = float(Save.setting("shake", true))
        var shlbl: String = "FULL" if shv >= 0.9 else ("HALF" if shv > 0.1 else "OFF")
        var shb := Ui.button("Screen Shake: %s" % shlbl, Color("4caf50") if shv >= 0.9 else (Color("ffb03c") if shv > 0.1 else Color("8a9bb8")), 420.0, 86.0, 26)
        shb.pressed.connect(_cycle_shake)
        body.add_child(shb)
        var dn: bool = bool(Save.setting("damage_numbers", true))
        var dnb := Ui.button("Damage Numbers: %s" % ("ON" if dn else "OFF"), Color("4caf50") if dn else Color("8a9bb8"), 420.0, 86.0, 26)
        dnb.pressed.connect(_toggle_setting.bind("damage_numbers", not dn))
        body.add_child(dnb)
        var vib: bool = bool(Save.setting("vibration", true))
        var vibb := Ui.button("Vibration: %s" % ("ON" if vib else "OFF"), Color("4caf50") if vib else Color("8a9bb8"), 420.0, 86.0, 26)
        vibb.pressed.connect(_toggle_setting.bind("vibration", not vib))
        body.add_child(vibb)
        var jm: String = str(Save.setting("joystick", "dynamic"))
        var jmb := Ui.button("Joystick: %s" % jm, Color("4fa3f7"), 420.0, 86.0, 26)
        jmb.pressed.connect(_toggle_joystick)
        body.add_child(jmb)
        var jsz: String = str(Save.setting("joy_scale", "normal"))
        var jszb := Ui.button("Joystick Size: %s" % jsz.capitalize(), Color("4fa3f7"), 420.0, 86.0, 26)
        jszb.pressed.connect(_cycle_joy_scale)
        body.add_child(jszb)
        var rtb := Ui.button("Replay Tutorial", Color("4fa3f7"), 420.0, 86.0, 26)
        rtb.pressed.connect(_replay_tutorial)
        body.add_child(rtb)
        var ts: float = float(Save.setting("text_scale", 1.0))
        var tsb := Ui.button("Text Size: %s" % ("Normal" if ts < 1.1 else "Large"), Color("4fa3f7"), 420.0, 86.0, 26)
        tsb.pressed.connect(_cycle_text_scale)
        body.add_child(tsb)
        var rsc: float = float(Save.setting("render_scale", 1.0))
        var rscb := Ui.button("Render Scale: %d%%" % int(round(rsc * 100.0)), Color("4fa3f7"), 420.0, 86.0, 26)
        rscb.pressed.connect(_cycle_render_scale)
        body.add_child(rscb)
        var upb := Ui.button("Check for Updates", Color("4fa3f7"), 420.0, 86.0, 26)
        upb.pressed.connect(_check_updates_pressed)
        body.add_child(upb)
        var hn: bool = bool(Save.setting("hints", true))
        var hnb := Ui.button("Hints & Tooltips: %s" % ("ON" if hn else "OFF"), Color("4caf50") if hn else Color("8a9bb8"), 420.0, 86.0, 26)
        hnb.pressed.connect(_toggle_setting.bind("hints", not hn))
        body.add_child(hnb)
        var cb2: bool = bool(Save.setting("colorblind", false))
        var cbb := Ui.button("Colorblind Palette: %s" % ("ON" if cb2 else "OFF"), Color("4caf50") if cb2 else Color("8a9bb8"), 420.0, 86.0, 26)
        cbb.pressed.connect(_toggle_setting.bind("colorblind", not cb2))
        body.add_child(cbb)
        var rf2: bool = bool(Save.setting("reduce_flash", false))
        var rfb2 := Ui.button("Reduce Flashing: %s" % ("ON" if rf2 else "OFF"), Color("4caf50") if rf2 else Color("8a9bb8"), 420.0, 86.0, 26)
        rfb2.pressed.connect(_toggle_setting.bind("reduce_flash", not rf2))
        body.add_child(rfb2)
        var apk: bool = bool(Save.setting("auto_pick", false))
        var apb := Ui.button("Auto-pick Level-ups: %s" % ("ON" if apk else "OFF"), Color("4caf50") if apk else Color("8a9bb8"), 420.0, 86.0, 26)
        apb.pressed.connect(_toggle_setting.bind("auto_pick", not apk))
        body.add_child(apb)
        body.add_child(_dark("Auto-pick: level-up cards are picked for you (handy deep in Overdrive).", 16, Color("5a4a7a")))
        var spr: bool = bool(Save.setting("speedrun", false))
        var sprb := Ui.button("Speedrun Timer: %s" % ("ON" if spr else "OFF"), Color("4caf50") if spr else Color("8a9bb8"), 420.0, 86.0, 26)
        sprb.pressed.connect(_toggle_setting.bind("speedrun", not spr))
        body.add_child(sprb)
        body.add_child(_dark("Speedrun Timer: shows your stage best time and live delta under the kills counter, and a PB row on results.", 16, Color("5a4a7a")))
        if Save.mobile:
            var lh: bool = bool(Save.setting("left_handed", false))
            var lhb := Ui.button("Left-handed Mode: %s" % ("ON" if lh else "OFF"), Color("4caf50") if lh else Color("8a9bb8"), 420.0, 86.0, 26)
            lhb.pressed.connect(_toggle_setting.bind("left_handed", not lh))
            body.add_child(lhb)
        var lf: bool = bool(Save.setting("low_fx", false))
        var lfb := Ui.button("Effects: %s" % ("Low" if lf else "Full"), Color("ffb03c") if lf else Color("4caf50"), 420.0, 86.0, 26)
        lfb.pressed.connect(_toggle_setting.bind("low_fx", not lf))
        body.add_child(lfb)
        if Save.mobile:
            body.add_child(_dark("Left-handed: joystick right, ult/dash left. Effects Low cuts particles for weaker phones.", 16, Color("5a4a7a")))
        else:
            body.add_child(_dark("Effects Low cuts particles for weaker devices.", 16, Color("5a4a7a")))
        body.add_child(_dark("Vibration needs a gamepad. Fixed joystick stays at the bottom-left; dynamic appears where you touch.", 16, Color("5a4a7a")))
        body.add_child(_dark("Move: WASD / arrows / left stick / drag. Pause: Esc or P. Fullscreen: F11. Ultimate: Space.", 18, Color("5a4a7a")))
    elif settings_tab == "keys":
        _build_keys_tab(body)
    elif settings_tab == "mods":
        _build_mods_tab(body)
    elif settings_tab == "cheats":
        _build_cheats_tab(body)
    else:
        body.add_child(_dark("Version %s  -  save file: user://save.json (autosaves)." % D.VERSION, 20, Color("2b2140")))
        var sb := Ui.button("Save Now", Color("4fa3f7"), 300.0, 84.0, 26)
        sb.pressed.connect(_save_now)
        body.add_child(sb)
        var exb := Ui.button("Export Save (copy to clipboard)", Color("2ec4b6"), 540.0, 84.0, 22)
        exb.pressed.connect(_export_save)
        body.add_child(exb)
        var imb := Ui.button("Import Save (from clipboard)", Color("ff9f43"), 540.0, 84.0, 22)
        imb.pressed.connect(_import_save)
        body.add_child(imb)
        if _save_msg != "":
            body.add_child(_dark(_save_msg, 18, Color("2e7a52")))
        var crb := Ui.button("Credits", Color("9b5de5"), 300.0, 84.0, 24)
        crb.pressed.connect(_open_credits)
        body.add_child(crb)
        var profrow := Ui.hbox(10)
        for si in 3:
            var profb := Ui.button("Profile %d%s" % [si + 1, " *" if Save.slot == si else ""], Color("4fa3f7") if Save.slot == si else Color("8a9bb8"), 172.0, 70.0, 17)
            profb.pressed.connect(_switch_profile.bind(si))
            profrow.add_child(profb)
        body.add_child(profrow)
        body.add_child(_dark("3 save profiles (desktop): switching saves + loads that profile file.", 16, Color("5a4a7a")))
        body.add_child(Ui.spacer(0, 16))
        var rb := Ui.button("Reset Career - tap again to CONFIRM" if _confirm_reset else "Reset Career (keep Crown + settings)", Color("ff9f43"), 540.0, 92.0, 23)
        rb.pressed.connect(_reset_pressed)
        body.add_child(rb)
        var rab := Ui.button("Reset ALL Data - tap again to CONFIRM" if _confirm_reset_all else "Reset ALL Data", Color("ff5f6f"), 540.0, 92.0, 25)
        rab.pressed.connect(_reset_all_pressed)
        body.add_child(rab)
        body.add_child(_dark("Reset Career wipes coins, heroes, gear, dailies and achievements but keeps settings and the Sugarpocalypse Crown. Reset ALL wipes everything, including the Crown.", 16, Color("8a5a5a")))
        body.add_child(Ui.spacer(0, 10))
        var rl: int = Save.rebirth_level()
        body.add_child(_dark("Rebirth Lv %d  -  +%d%% coins, +%d%% damage & HP" % [rl, rl * 10, rl * 5], 21, Color("7a4ee0")))
        var rbtn: Button
        if not Save.can_rebirth():
            rbtn = Ui.button("REBIRTH - clear Inferno Peak first", Color("8a9bb8"), 540.0, 92.0, 22)
            rbtn.disabled = true
        elif _confirm_rebirth:
            rbtn = Ui.button("REBIRTH to Lv %d - tap again to CONFIRM" % (rl + 1), Color("ffb03c"), 540.0, 92.0, 22)
            rbtn.pressed.connect(_rebirth_pressed)
        else:
            rbtn = Ui.button("REBIRTH to Lv %d" % (rl + 1), Color("9b5de5"), 540.0, 92.0, 25)
            rbtn.pressed.connect(_rebirth_pressed)
        body.add_child(rbtn)
        body.add_child(_dark("Rebirth wipes progress but keeps your Rebirth bonuses and settings.", 16, Color("6a5a8a")))

## Key rebinding: the next key press after _begin_rebind() becomes the new binding.
func _unhandled_input(event: InputEvent) -> void:
    if rebinding == "":
        return
    if event is InputEventKey and event.pressed and not event.echo:
        var k: int = int(event.physical_keycode)
        if k != KEY_ESCAPE:
            var keys: Dictionary = Save.setting("keys", {})
            keys[rebinding] = k
            Save.set_setting("keys", keys)
            _keys_msg = "Bound %s to %s" % [_action_label(rebinding), OS.get_keycode_string(k)]
            if app != null:
                app.input_setup()
            Audio.play("card_pick")
        else:
            _keys_msg = "Rebind cancelled"
        rebinding = ""
        get_viewport().set_input_as_handled()
        show_screen("settings")

func _action_label(action: String) -> String:
    match action:
        "move_left":
            return "Move Left"
        "move_right":
            return "Move Right"
        "move_up":
            return "Move Up"
        "move_down":
            return "Move Down"
        "pause":
            return "Pause"
        "ult":
            return "Ultimate"
        "dash":
            return "Dash"
    return action

func _default_key_name(action: String) -> String:
    match action:
        "move_left":
            return "A / Left"
        "move_right":
            return "D / Right"
        "move_up":
            return "W / Up"
        "move_down":
            return "S / Down"
        "pause":
            return "Esc / P"
        "ult":
            return "Space"
        "dash":
            return "Shift"
    return "?"

func _build_mods_tab(body: Control) -> void:
    body.add_child(_dark("Drop mod folders (mod.json + icon.svg) into the mods/ folder next to the game. Changes load on restart. Desktop only.", 18, Color("5a4a7a")))
    if Mods.MOD_INFO.is_empty():
        body.add_child(_dark("No mods loaded.", 24, Color("2b2140")))
    for mi in Mods.MOD_INFO:
        var card := Ui.panel(Color("f0e8ff"), 10.0)
        var mv := Ui.vbox(2)
        card.add_child(mv)
        var by := str(mi.get("author", ""))
        mv.add_child(_dark("%s%s  (%s)" % [str(mi.get("name", "?")), ("  by " + by) if by != "" else "", str(mi.get("id", "?"))], 22, Color("2b2140")))
        var parts := []
        for pair in [["heroes", "hero"], ["weapons", "weapon"], ["stages", "stage"], ["trinkets", "trinket"], ["enemies", "enemy"], ["bosses", "boss"]]:
            var n := int(mi.get(str(pair[0]), 0))
            if n > 0:
                parts.append("%d %s%s" % [n, str(pair[1]), ("" if n == 1 else "s")])
        mv.add_child(_dark(("Adds: " + ", ".join(parts)) if not parts.is_empty() else "Adds nothing", 16, Color("5a4a7a")))
        body.add_child(card)
    for er in Mods.ERRORS:
        var el := _dark("Problem: %s" % str(er), 16, Color("b0532a"))
        el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(el)
    if not OS.has_feature("web"):
        var ob := Ui.button("Open Mods Folder", Color("4fa3f7"), 420.0, 86.0, 26)
        ob.pressed.connect(_open_mods_folder)
        body.add_child(ob)
    else:
        body.add_child(_dark("Mods are desktop only - the browser build has no mods folder.", 16, Color("5a4a7a")))

func _open_mods_folder() -> void:
    Audio.play("click")
    var dir := OS.get_executable_path().get_base_dir().path_join("mods")
    if not DirAccess.dir_exists_absolute(dir):
        DirAccess.make_dir_recursive_absolute(dir)
    OS.shell_open(dir)

func _build_keys_tab(body: Control) -> void:
    var act_list := ["move_left", "move_right", "move_up", "move_down", "pause", "ult", "dash"]
    var keys: Dictionary = Save.setting("keys", {})
    for a in act_list:
        var row := Ui.hbox(10)
        var l := _dark(_action_label(a), 24, Color("2b2140"))
        l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        row.add_child(l)
        var kname := _default_key_name(a)
        if rebinding == a:
            kname = "Press a key..."
        elif keys.has(a):
            kname = OS.get_keycode_string(int(keys[a]))
        var kb := Ui.button(kname, Color("ff9f43") if rebinding == a else Color("4fa3f7"), 240.0, 62.0, 20)
        kb.pressed.connect(_begin_rebind.bind(a))
        row.add_child(kb)
        body.add_child(row)
    if _keys_msg != "":
        body.add_child(_dark(_keys_msg, 18, Color("2e7a52")))
    body.add_child(_dark("Click a binding, then press the new key. Esc cancels. Gamepad buttons keep their defaults.", 16, Color("5a4a7a")))
    var resetb := Ui.button("Reset to Defaults", Color("8a9bb8"), 300.0, 70.0, 20)
    resetb.pressed.connect(_reset_keys)
    body.add_child(resetb)

func _begin_rebind(action: String) -> void:
    rebinding = action
    _keys_msg = ""
    Audio.play("click")
    show_screen("settings")

func _reset_keys() -> void:
    rebinding = ""
    Save.set_setting("keys", {})
    if app != null:
        app.input_setup()
    _keys_msg = "Keybinds reset to defaults"
    Audio.play("click")
    show_screen("settings")

func _export_save() -> void:
    DisplayServer.clipboard_set(Save.share_code())
    _save_msg = "Share code copied! It is compact now - paste it anywhere safe."
    Audio.play("card_pick")
    show_screen("settings")

func _import_save() -> void:
    if Save.import_share(DisplayServer.clipboard_get()):
        _save_msg = "Save imported!"
        Audio.play("card_pick")
    else:
        _save_msg = "Import failed - the clipboard does not contain a Horde!.io save."
        Audio.play("deny")
    show_screen("settings")

func _set_music(v: float) -> void:
    Save.set_setting("music", v)
    Audio.apply_volumes()

func _set_sfx(v: float) -> void:
    Save.set_setting("sfx", v)
    Audio.apply_volumes()
    Audio.play("click")

func _toggle_setting(key: String, v: bool) -> void:
    Save.set_setting(key, v)
    show_screen("settings")

func _toggle_fullscreen() -> void:
    Audio.play("click")
    app.toggle_fullscreen()

func _toggle_joystick() -> void:
    var cur_j: String = str(Save.setting("joystick", "dynamic"))
    Save.set_setting("joystick", "fixed" if cur_j == "dynamic" else "dynamic")
    Audio.play("click")
    show_screen("settings")

func _cycle_joy_scale() -> void:
    var order := ["small", "normal", "large"]
    var cur_j: String = str(Save.setting("joy_scale", "normal"))
    var nxt: String = order[(order.find(cur_j) + 1) % order.size()]
    Save.set_setting("joy_scale", nxt)
    Audio.play("click")
    show_screen("settings")

func _replay_tutorial() -> void:
    Save.set_setting("tutorial_done", false)
    Audio.play("click")
    app.toast("Tutorial will show at the start of your next run!")

func _update_pressed() -> void:
    if Updater.available.is_empty():
        return
    Audio.play("card_pick")
    app.toast("Downloading update v%s..." % str(Updater.available.get("version", "")))
    Updater.begin_install(_on_update_status)

func _on_update_status(msg: String) -> void:
    if app != null:
        app.toast(msg)

func _check_updates_pressed() -> void:
    Audio.play("click")
    if not Updater.available.is_empty():
        app.toast("Update v%s is ready - press UPDATE on the title screen." % str(Updater.available.get("version", "")))
        return
    if OS.has_feature("web"):
        app.toast("Browser build always runs the newest version.")
        return
    app.toast("Checking for updates...")
    Updater.check_async(true)

func _cycle_shake() -> void:
    var cur: float = float(Save.setting("shake", true))
    var nv := 0.5 if cur >= 0.9 else (0.0 if cur > 0.1 else 1.0)
    Save.set_setting("shake", nv)
    Audio.play("click")
    show_screen("settings")

func _cycle_render_scale() -> void:
    var cur: float = float(Save.setting("render_scale", 1.0))
    var nv := 0.75 if cur >= 0.95 else (0.5 if cur >= 0.7 else 1.0)
    Save.set_setting("render_scale", nv)
    app.apply_render_scale()
    Audio.play("click")
    show_screen("settings")

func _cycle_text_scale() -> void:
    var cur_ts: float = float(Save.setting("text_scale", 1.0))
    var nv := 1.25 if cur_ts < 1.1 else 1.0
    Save.set_setting("text_scale", nv)
    Audio.play("click")
    app.apply_text_scale()
    show_screen("settings")

func _save_now() -> void:
    Save.save_now()
    Audio.play("purchase")
    app.toast("Game saved!")

func _switch_profile(n: int) -> void:
    if Save.set_slot(n):
        Audio.play("click")
        show_screen("settings")

func _reset_pressed() -> void:
    if not _confirm_reset:
        _confirm_reset = true
        _confirm_reset_all = false
        _clear()
        _build_settings()
        return
    _confirm_reset = false
    Save.reset_career()
    last_roll_text = ""
    Audio.play("explosion")
    app.toast("Career reset! (settings + Crown kept)")
    _clear()
    _build_settings()

func _reset_all_pressed() -> void:
    if not _confirm_reset_all:
        _confirm_reset_all = true
        _confirm_reset = false
        _clear()
        _build_settings()
        return
    _confirm_reset_all = false
    Save.reset_progress()
    last_roll_text = ""
    Audio.play("explosion")
    app.toast("ALL data reset!")
    _clear()
    _build_settings()
    app._maybe_intro()

func _rebirth_pressed() -> void:
    if not _confirm_rebirth:
        _confirm_rebirth = true
        _clear()
        if cur == "settings":
            _build_settings()
        else:
            _build_upgrades()
        return
    _confirm_rebirth = false
    if Save.do_rebirth():
        Audio.play("evolve")
        app.toast("Reborn! Now Rebirth Lv %d" % Save.rebirth_level())
    _clear()
    if cur == "settings":
        _build_settings()
    else:
        _build_upgrades()

func _slider_row(parent: Control, label_txt: String, val: float, cb: Callable) -> void:
    var h := Ui.hbox(14)
    var l := _dark(label_txt, 25, Color("2b2140"))
    l.custom_minimum_size = Vector2(240, 0)
    h.add_child(l)
    var sl := HSlider.new()
    sl.min_value = 0.0
    sl.max_value = 1.0
    sl.step = 0.05
    sl.value = val
    sl.custom_minimum_size = Vector2(330, 44)
    sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    sl.value_changed.connect(cb)
    h.add_child(sl)
    parent.add_child(h)


func _build_cheats_tab(body: Control) -> void:
    body.add_child(Ui.label("CHEATS", 40, Color("ffe066"), 12))
    body.add_child(_dark("Offline game - cheat away! Everything here is saved.", 19, Color("5a4a7a")))
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 8)
    body.add_child(grid)
    var god: bool = bool(Save.cheat("god", false))
    var oh: bool = bool(Save.cheat("one_hit", false))
    var ua: bool = bool(Save.cheat("unlock_all", false))
    var xm: int = int(Save.cheat("xp_mult", 1))
    var gm: int = int(Save.cheat("gold_mult", 1))
    var gs: float = float(Save.cheat("game_speed", 1.0))
    var b1 := Ui.button("God Mode: %s" % ("ON" if god else "OFF"), Color("4caf50") if god else Color("8a9bb8"), 318.0, 80.0, 23)
    b1.pressed.connect(_cheat_toggle.bind("god", not god))
    grid.add_child(b1)
    var b2 := Ui.button("One-Hit Kills: %s" % ("ON" if oh else "OFF"), Color("4caf50") if oh else Color("8a9bb8"), 318.0, 80.0, 23)
    b2.pressed.connect(_cheat_toggle.bind("one_hit", not oh))
    grid.add_child(b2)
    var b3 := Ui.button("XP x%d" % xm, Color("4caf50") if xm > 1 else Color("8a9bb8"), 318.0, 80.0, 23)
    b3.pressed.connect(_cheat_cycle.bind("xp_mult", xm))
    grid.add_child(b3)
    var b4 := Ui.button("Gold x%d" % gm, Color("4caf50") if gm > 1 else Color("8a9bb8"), 318.0, 80.0, 23)
    b4.pressed.connect(_cheat_cycle.bind("gold_mult", gm))
    grid.add_child(b4)
    var b5 := Ui.button("Game Speed: %sx" % str(gs), Color("4caf50") if gs != 1.0 else Color("8a9bb8"), 318.0, 80.0, 23)
    b5.pressed.connect(_cheat_cycle.bind("game_speed", gs))
    grid.add_child(b5)
    var b6 := Ui.button("Unlock All: %s" % ("ON" if ua else "OFF"), Color("4caf50") if ua else Color("8a9bb8"), 318.0, 80.0, 23)
    b6.pressed.connect(_cheat_toggle.bind("unlock_all", not ua))
    grid.add_child(b6)
    var b7 := Ui.button("+5,000 Coins", Color("ffb03c"), 318.0, 80.0, 23)
    b7.pressed.connect(_cheat_coins)
    grid.add_child(b7)
    body.add_child(_dark("In a run, press ~ (tilde) for the full cheat panel:", 19, Color("5a4a7a")))
    var cinfo := _dark("god mode, one-hit kills, XP/Gold multipliers, speed, +10 levels, pick any upgrade, summon boss, clear wave, kill all.", 16, Color("6a5a8a"))
    cinfo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.add_child(cinfo)

func _cheat_toggle(key: String, v: bool) -> void:
    Save.set_cheat(key, v)
    open_settings_tab("cheats")

func _cheat_cycle(key: String, cur) -> void:
    if key == "xp_mult" or key == "gold_mult":
        var idx := XP_MULTS.find(int(cur))
        Save.set_cheat(key, XP_MULTS[(idx + 1) % XP_MULTS.size()])
    else:
        var idx2 := SPEEDS.find(float(cur))
        var nv: float = SPEEDS[(idx2 + 1) % SPEEDS.size()]
        Save.set_cheat("game_speed", nv)
        Engine.time_scale = nv
    open_settings_tab("cheats")

func _cheat_coins() -> void:
    Save.add_coins(5000)
    Audio.play("purchase")
    open_settings_tab("cheats")

