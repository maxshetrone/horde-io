extends Node
## App root: boot, state machine, input routing, run lifecycle.

const D = preload("res://scripts/data.gd")
const ScreensScript = preload("res://scripts/screens.gd")
const OverlaysScript = preload("res://scripts/overlays.gd")
const RunScript = preload("res://scripts/run.gd")
const SelftestScript = preload("res://scripts/selftest.gd")
const Sp = preload("res://scripts/sprites.gd")

var screens
var overlays
var run = null
var cur_screen := "title"
var selftest_mode := false
var last_opts: Dictionary = {}
var _camp_stats: Dictionary = {}

var tut_i := 0
const UIX = preload("res://scripts/ui.gd")

func _ready() -> void:
    UIX.text_scale = float(Save.setting("text_scale", 1.0))
    process_mode = Node.PROCESS_MODE_ALWAYS
    get_window().title = "Horde!.io"
    input_setup()
    Save.load_game()
    preload("res://scripts/mods.gd").load_all()
    Updater.checked.connect(_on_updater_checked)
    Updater.call_deferred("check_async", false)
    Audio.apply_volumes()
    apply_fullscreen()
    apply_render_scale()
    get_window().size_changed.connect(_on_window_size)
    Engine.time_scale = float(Save.cheat("game_speed", 1.0))
    screens = ScreensScript.new()
    screens.app = self
    add_child(screens)
    overlays = OverlaysScript.new()
    add_child(overlays)
    overlays.visible = false
    var args := OS.get_cmdline_user_args()
    selftest_mode = args.has("--selftest")
    if selftest_mode:
        var st = SelftestScript.new()
        st.app = self
        add_child(st)
        st.start(args.has("--shots"), args.has("--soak"))
    else:
        goto("title")
        _maybe_intro()
        if OS.has_feature("web"):
            overlays.visible = true
            overlays.show_web_start(_on_web_start, Save.mobile)
    _update_orientation_prompt()

func input_setup() -> void:
    _bind_move("move_left", _keys_or("move_left", [KEY_A, KEY_LEFT]), JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0)
    _bind_move("move_right", _keys_or("move_right", [KEY_D, KEY_RIGHT]), JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0)
    _bind_move("move_up", _keys_or("move_up", [KEY_W, KEY_UP]), JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0)
    _bind_move("move_down", _keys_or("move_down", [KEY_S, KEY_DOWN]), JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0)
    var pkeys: Array = _keys_or("pause", [KEY_ESCAPE, KEY_P])
    if not pkeys.has(KEY_ESCAPE):
        pkeys.append(KEY_ESCAPE)
    _bind_simple("pause", pkeys, JOY_BUTTON_START)
    _bind_simple("ult", _keys_or("ult", [KEY_SPACE]), JOY_BUTTON_X)
    _bind_simple("dash", _keys_or("dash", [KEY_SHIFT]), JOY_BUTTON_B)
    _bind_simple("cheat", [KEY_QUOTELEFT, KEY_ASCIITILDE], -1)

## Rebindable keys: saved per action in settings.keys (defaults used otherwise).
func _key_for(action: String, def: int) -> int:
    return int(Save.setting("keys", {}).get(action, def))

func _keys_or(action: String, def: Array) -> Array:
    var keys: Dictionary = Save.setting("keys", {})
    if keys.has(action):
        return [int(keys[action])]
    return def.duplicate()

func _bind_move(action: String, keys: Array, joy_btn: int, axis: int, aval: float) -> void:
    if InputMap.has_action(action):
        InputMap.erase_action(action)
    InputMap.add_action(action, 0.25)
    for k in keys:
        var ev := InputEventKey.new()
        ev.physical_keycode = k
        InputMap.action_add_event(action, ev)
    var jb := InputEventJoypadButton.new()
    jb.button_index = joy_btn
    InputMap.action_add_event(action, jb)
    var jm := InputEventJoypadMotion.new()
    jm.axis = axis
    jm.axis_value = aval
    InputMap.action_add_event(action, jm)

func _bind_simple(action: String, keys: Array, joy_btn: int) -> void:
    if InputMap.has_action(action):
        InputMap.erase_action(action)
    InputMap.add_action(action, 0.5)
    for k in keys:
        var ev := InputEventKey.new()
        ev.physical_keycode = k
        InputMap.action_add_event(action, ev)
    if joy_btn >= 0:
        var jb := InputEventJoypadButton.new()
        jb.button_index = joy_btn
        InputMap.action_add_event(action, jb)

# ------------------------------------------------------------ screens
func goto(name: String) -> void:
    cur_screen = name
    overlays.visible = false
    screens.visible = true
    screens.show_screen(name)
    Discord.set_menu(name)
    if name == "stages" and not selftest_mode:
        _maybe_unlock_scene()
    if not selftest_mode:
        Audio.music("run" if name == "run" else "menu")
    if name == "title" and not selftest_mode:
        _maybe_daily_gift()

## First title visit each day: a small gift (coins, sometimes a trinket).
func _maybe_daily_gift() -> void:
    var rw: Dictionary = Save.claim_daily_gift()
    if rw.is_empty():
        return
    overlays.visible = true
    if str(rw.get("kind", "")) == "trinket":
        overlays.toast("DAILY GIFT: %s unlocked!  streak %d" % [str(rw.get("name", "")), int(rw.get("streak", 1))])
    else:
        overlays.toast("DAILY GIFT: +%d coins!  streak %d" % [int(rw.get("coins", 0)), int(rw.get("streak", 1))])
    Audio.play("chest_open", -4.0)

func _on_updater_checked(has_update: bool) -> void:
    if Updater.last_manual:
        if has_update:
            toast("Update v%s available - see the title screen!" % str(Updater.available.get("version", "")))
        else:
            toast("Horde!.io is up to date (v%s)" % D.VERSION)
    if has_update and screens != null and cur_screen == "title" and overlays != null and overlays.state() == "":
        screens.show_screen("title")

func toast(text: String) -> void:
    overlays.visible = true
    overlays.toast(text)

func _on_web_start() -> void:
    overlays.hide_web_start()
    if screens != null and screens.cur != "":
        screens.show_screen(screens.cur)

func quit_game() -> void:
    Save.save_now()
    get_tree().quit()

# ------------------------------------------------------------ fullscreen / window
func apply_fullscreen() -> void:
    if DisplayServer.get_name() == "headless":
        return
    var want: int = Window.MODE_FULLSCREEN if bool(Save.setting("fullscreen", false)) else Window.MODE_WINDOWED
    var w := get_window()
    if w.mode != want:
        w.mode = want

func toggle_fullscreen() -> void:
    Save.set_setting("fullscreen", not bool(Save.setting("fullscreen", false)))
    apply_fullscreen()
    await get_tree().process_frame
    await get_tree().process_frame
    _on_window_size()

var _resize_pending := false

## Mobile browsers fire a flurry of resize events (URL bar, rotation) - coalesce them into
## one rebuild ~150 ms after the last one so the screen doesn't flicker/rebuild repeatedly.
func _on_window_size() -> void:
    if _resize_pending:
        return
    _resize_pending = true
    await get_tree().create_timer(0.15).timeout
    _resize_pending = false
    if cur_screen == "run" and run != null:
        if run.hud != null:
            run.hud.rebuild()
    elif cur_screen != "run" and screens != null and screens.cur != "":
        screens.show_screen(screens.cur)
    _update_orientation_prompt()

var _rotate_paused := false

## Horde!.io is a portrait game: show a "rotate your device" prompt in landscape and pause
## a live run while it is up.
func _update_orientation_prompt() -> void:
    if selftest_mode or overlays == null or not Save.mobile:
        return
    var vs := get_viewport().get_visible_rect().size
    var land := vs.x > vs.y * 1.08
    if land:
        if overlays.state() != "rotate":
            overlays.visible = true
            overlays.show_rotate_prompt()
            if cur_screen == "run" and run != null and run.state == "play" and not run.paused:
                run.set_paused(true)
                _rotate_paused = true
    else:
        if overlays.state() == "rotate":
            overlays.hide_rotate_prompt()
            if overlays.state() == "" and cur_screen != "run":
                overlays.visible = false
        if _rotate_paused:
            _rotate_paused = false
            if cur_screen == "run" and run != null and run.state == "play":
                run.set_paused(false)

# ------------------------------------------------------------ run lifecycle
func apply_render_scale() -> void:
    get_window().content_scale_factor = clampf(float(Save.setting("render_scale", 1.0)), 0.5, 1.0)

func apply_text_scale() -> void:
    UIX.text_scale = float(Save.setting("text_scale", 1.0))
    if cur_screen == "run" and run != null and run.hud != null:
        run.hud.rebuild()
    elif screens != null and screens.cur != "":
        screens.show_screen(screens.cur)

func start_run(opts: Dictionary = {}) -> void:
    _camp_stats = {}
    _free_run()
    var o := opts.duplicate()
    if o.has("practice"):
        o["chaos"] = false
        o["medal"] = 0
        o["mutators"] = []
        o["asc"] = 0
        o["no_boon"] = true
    if o.get("endless", false):
        if not o.has("medal"):
            o["medal"] = 0
        if not o.has("mutators"):
            o["mutators"] = []
        if not o.has("asc"):
            o["asc"] = 0
        if not o.has("chaos"):
            o["chaos"] = false
    if o.has("trial"):
        o["chaos"] = true
        o["medal"] = 0
        if not o.has("mutators"):
            o["mutators"] = []
        if not o.has("asc"):
            o["asc"] = 0
    if not o.has("chaos"):
        o["chaos"] = Save.chaos_on()
    if not o.has("medal"):
        if o.get("rush", false) or o.get("daily", false) or o.get("weekly", false):
            o["medal"] = 0
        else:
            o["medal"] = Save.medal_pick(str(o.get("stage", Save.stage_selected())))
    if not o.has("mutators"):
        if o.get("rush", false) or o.get("daily", false) or o.get("weekly", false):
            o["mutators"] = []
        else:
            o["mutators"] = Save.mutators().duplicate()
    if o.get("rush", false):
        var rt: Dictionary = D.RUSH_TIERS[clampi(int(o.get("rush_tier", 0)), 0, D.RUSH_TIERS.size() - 1)]
        for tm in rt.get("muts", []):
            if not o["mutators"].has(tm):
                o["mutators"].append(str(tm))
    if not o.has("asc"):
        if o.get("rush", false) or o.get("daily", false) or o.get("weekly", false):
            o["asc"] = 0
        else:
            o["asc"] = Save.asc_pick(str(o.get("stage", Save.stage_selected())))
    last_opts = o
    if not o.has("no_boon") and not o.has("boon"):
        if selftest_mode and not bool(o.get("allow_boon", false)):
            o["no_boon"] = true
    var stage_data := D.stage(str(o.get("stage", Save.stage_selected())))
    var hero_data := D.hero(str(o.get("hero", Save.hero_selected())))
    screens.visible = false
    overlays.visible = true
    run = RunScript.new()
    add_child(run)
    run.levelup_opened.connect(_on_levelup)
    run.results_ready.connect(_on_results)
    run.revive_offered.connect(_on_revive)
    run.pick_opened.connect(_on_pick_opened)
    run.begin(stage_data, hero_data, o)
    run.hud.pause_requested.connect(_on_pause_pressed)
    cur_screen = "run"
    Discord.set_run(str(stage_data["name"]), str(hero_data["name"]))
    if not selftest_mode:
        Audio.music("run_" + str(stage_data.get("biome", "grass")))
    if run.state == "boon":
        overlays.show_boon(run.boon_choices, _on_boon_pick)
    else:
        _maybe_tutorial()

func _free_run() -> void:
    if run != null:
        run.queue_free()
        run = null
    overlays.hide_all()

func restart_run() -> void:
    start_run(last_opts)

func quit_to_title() -> void:
    Save.save_now()
    _free_run()
    overlays.visible = false
    goto("title")
    if not _camp_stats.is_empty():
        var st: Dictionary = _camp_stats
        _camp_stats = {}
        _open_odyssey_camp(int(st.get("odyssey", 0)))

func _on_levelup(choices: Array, pending: int, rerolls: int) -> void:
    overlays.visible = true
    var bl: int = int(run.player.banish_left) if run != null else 0
    overlays.show_levelup(choices, pending, rerolls, _on_pick, _on_reroll, _on_banish, bl)

func _on_pick(idx: int) -> void:
    if run != null:
        run.pick_choice(idx)
        if not run.choosing:
            overlays.hide_levelup()

func _on_banish(idx: int) -> void:
    if run != null:
        run.banish_choice(idx)

func _on_reroll() -> void:
    if run != null and run.reroll():
        overlays.show_levelup(run.cur_choices, int(run.player.pending_picks), int(run.player.rerolls), _on_pick, _on_reroll, _on_banish, int(run.player.banish_left))

func _on_pause_pressed() -> void:
    if run == null or run.state == "done":
        return
    if overlays.state() == "pause":
        _resume()
        return
    if overlays.state() != "":
        return
    run.set_paused(true)
    Audio.play("click")
    overlays.show_pause(run, _resume, restart_run, quit_to_title)

func _resume() -> void:
    overlays.hide_pause()
    overlays.hide_cheat_panel()
    if run != null:
        run.set_paused(false)

func _on_revive(left: int) -> void:
    overlays.visible = true
    overlays.show_revive(left, D.REVIVE_SECONDS, _on_revive_yes, _on_revive_no)

func _on_revive_yes() -> void:
    overlays.hide_revive()
    if run != null:
        run.do_revive()

func _on_revive_no() -> void:
    overlays.hide_revive()
    if run != null:
        run.give_up()

func _on_results(stats: Dictionary) -> void:
    overlays.visible = true
    _camp_stats = stats if (not selftest_mode and int(stats.get("odyssey", -1)) >= 0 and bool(stats.get("win", false)) and not bool(stats.get("odyssey_done", false))) else {}
    Discord.set_result(bool(stats.get("win", false)), str(D.stage(str(stats.get("stage", "clover_park")))["name"]), str(D.hero(str(stats.get("hero", "pip")))["name"]))
    if bool(stats.get("ending", false)) and bool(stats.get("crown_unlocked", false)):
        overlays.show_ending(stats, _on_ending_done.bind(stats))
    else:
        overlays.show_results(stats, restart_run, quit_to_title)
    if not selftest_mode:
        Audio.music("menu")

# ------------------------------------------------------------ scenes (intro / unlocks / credits)

## First launch on a fresh save: short skippable intro.
func _maybe_intro() -> void:
    if bool(Save.setting("intro_done", false)):
        return
    if int(Save.data["stats"].get("runs", 0)) > 0:
        Save.set_setting("intro_done", true)
        return
    overlays.show_scene(intro_pages(), func(): Save.set_setting("intro_done", true))

func intro_pages() -> Array:
    return [
        {"title": "HORDE!.io", "accent": Color("ffe066"), "img": Sp.hero_tex("pip", 0),
            "text": "Every year the candy comet cracks open and the town fills up with squishy little blobs.\n\nMostly they want snacks.\n\nMostly, you are the snack."},
        {"title": "GRAB A BLENDER", "accent": Color("ff9f43"), "img": Sp.tex("icons", "w_gumdrop"),
            "text": "Pick a hero and just move - your weapons fire on their own.\n\nLevel up, evolve and fuse weapons, and push deeper stage by stage."},
        {"title": "BECOME THE SUGAR SLAYER", "accent": Color("ff6fae"), "img": Sp.tex("trinkets", "crown"),
            "text": "Beat the bosses, chase medals, climb the Ascensions...\n\n...and maybe, one day, take down the Sugarpocalypse itself.\n\nGood luck out there!"},
    ]

## Visiting Stages after unlocking one: a little "new stage" celebration.
func _maybe_unlock_scene() -> void:
    if overlays == null or overlays.state() != "":
        return
    var uid := Save.take_unseen_unlock()
    if uid == "":
        return
    var sd: Dictionary = {}
    for s in D.STAGES:
        if str(s["id"]) == uid:
            sd = s
            break
    if sd.is_empty():
        return
    var roster: Array = sd["bosses"]
    var final_boss: Dictionary = D.BOSSES[str(roster[roster.size() - 1])]
    overlays.show_scene([{
        "title": "NEW STAGE UNLOCKED!", "accent": Color("ffd23f"),
        "img": Sp.tex("tiles", int(sd["tile_row"]) * 4),
        "text": "%s\n\n%s\n\nFinal boss: %s" % [str(sd["name"]), str(sd["desc"]), str(final_boss["name"])],
    }], Callable())

## Bought a hero: quick "new hero" celebration with their portrait + bio.
func show_hero_unlock_scene(hero_id: String) -> void:
    var hd: Dictionary = D.hero(hero_id)
    overlays.show_scene([{
        "title": "NEW HERO: %s!" % str(hd["name"]).to_upper(), "accent": hd.get("color", Color("ffd23f")),
        "img": Sp.hero_tex(hero_id, 0),
        "text": "%s - %s\n\n%s" % [str(hd["trait_name"]), str(hd["trait"]), str(hd["bio"])],
    }], Callable())

func show_credits() -> void:
    overlays.show_scene([
        {"title": "HORDE!.io", "accent": Color("ffe066"), "img": Sp.hero_tex("pip", 0),
            "text": "Tiny blobs, big hordes.\n\nA game by maxshetrone (vo1d)\nDesign - Code - Art - Balance - Everything"},
        {"title": "CREDITS", "accent": Color("9b5de5"), "img": Sp.tex("trinkets", "crown"),
            "text": "Music & sound: synthesized live in-engine\nEngine: Godot 4.8\nModding: drop a mod.json into mods/\nDiscord Rich Presence: built in\n\nThank you for playing!"},
    ], Callable())

func _on_ending_done(stats: Dictionary) -> void:
    overlays.hide_ending()
    overlays.show_results(stats, restart_run, quit_to_title)

# ------------------------------------------------------------ boons / tutorial / gamepad
func _on_pick_opened(title: String, sub: String, opts: Array, skip_label: String) -> void:
    overlays.visible = true
    overlays.show_pick(title, sub, opts, _on_pick_result, _on_pick_result.bind(-1), skip_label)

func _on_pick_result(idx: int) -> void:
    if run != null:
        run.resolve_pick(idx)
        # A reroll (or a queued pick) immediately opens the next pick through pick_opened ->
        # show_pick(), which already replaced pick_box. Only hide when no new pick is waiting,
        # otherwise the fresh box was freed while the run stayed paused (frozen game, no UI).
        if run.pick_kind == "":
            overlays.hide_pick()
        return
    overlays.hide_pick()


# ------------------------------------------------------------ odyssey camp (v0.40)
## Between Odyssey legs: a free 3-choice gift screen shown once the results are dismissed.
func _open_odyssey_camp(leg: int) -> void:
    var opts: Array = Save.odyssey_camp_opts(leg)
    if opts.is_empty():
        return
    overlays.visible = true
    overlays.show_pick("ODYSSEY CAMP", "Leg %d cleared - the caravan offers one gift before the next leg" % (leg + 1), opts, _on_camp_pick.bind(leg), Callable(), "")

func _on_camp_pick(idx: int, leg: int) -> void:
    var opts: Array = Save.odyssey_camp_opts(leg)
    overlays.hide_pick()
    if idx < 0 or idx >= opts.size():
        return
    var msg: String = Save.odyssey_camp_apply(str(opts[idx]["id"]), leg)
    if msg != "":
        toast("CAMP  -  " + msg)

func _on_boon_pick(idx: int) -> void:
    if run != null and run.choose_boon(idx):
        overlays.hide_boon()
        _maybe_tutorial()

func _maybe_tutorial(force: bool = false) -> bool:
    if not force:
        if selftest_mode or bool(Save.setting("tutorial_done", false)):
            return false
        if overlays.state() != "":
            return false
    tut_i = 0
    overlays.visible = true
    overlays.show_tutorial(0, _on_tutorial_next, not Save.mobile)
    if run != null:
        run.set_paused(true)
    return true

func _on_tutorial_next() -> void:
    tut_i += 1
    if tut_i >= D.TUTORIAL.size():
        overlays.hide_tutorial()
        Save.set_setting("tutorial_done", true)
        if run != null and run.state == "play":
            run.set_paused(false)
        return
    overlays.show_tutorial(tut_i, _on_tutorial_next, not Save.mobile)

func _on_joy_button(jb: int) -> void:
    var odo: String = overlays.state()
    if odo == "rotate":
        return
    if cur_screen != "run":
        if odo == "webstart":
            if jb == JOY_BUTTON_A:
                _on_web_start()
            return
        if odo == "" and screens != null:
            if jb == JOY_BUTTON_B and screens.cur != "title":
                Audio.play("back")
                goto("title")
                return
            if jb == JOY_BUTTON_A or jb == JOY_BUTTON_DPAD_UP or jb == JOY_BUTTON_DPAD_DOWN or jb == JOY_BUTTON_DPAD_LEFT or jb == JOY_BUTTON_DPAD_RIGHT:
                screens.ensure_focus()
        return
    if jb == JOY_BUTTON_START:
        if odo == "" and cur_screen == "run":
            _on_pause_pressed()
        elif odo == "pause":
            _resume()
        return
    if odo == "levelup":
        if jb == JOY_BUTTON_A:
            overlays._pick(0)
        elif jb == JOY_BUTTON_X:
            overlays._pick(1)
        elif jb == JOY_BUTTON_Y:
            overlays._pick(2)
        elif jb == JOY_BUTTON_RIGHT_SHOULDER:
            overlays._on_reroll_pressed()
        return
    if odo == "boon":
        if jb == JOY_BUTTON_A:
            overlays._boon_pick(0)
        elif jb == JOY_BUTTON_X:
            overlays._boon_pick(1)
        elif jb == JOY_BUTTON_Y:
            overlays._boon_pick(2)
        return
    if odo == "tutorial":
        if jb == JOY_BUTTON_A:
            _on_tutorial_next()
        return
    if odo == "revive":
        if jb == JOY_BUTTON_A:
            overlays._on_revive_yes()
        elif jb == JOY_BUTTON_B:
            overlays._on_revive_no()
        return
    if odo == "" and cur_screen == "run" and run != null:
        if jb == JOY_BUTTON_X or jb == JOY_BUTTON_RIGHT_SHOULDER:
            run.try_ult()
        elif jb == JOY_BUTTON_B or jb == JOY_BUTTON_LEFT_SHOULDER:
            run.try_dash()

# ------------------------------------------------------------ input routing
## Runs before the GUI: ~ must close the cheat / upgrade-browser panel even when one of its
## buttons has keyboard focus or another overlay (level-up...) sits on top.
func _input(event: InputEvent) -> void:
    if overlays == null:
        return
    if not (event is InputEventKey) or not event.pressed or event.echo:
        return
    if overlays.cheat_box == null and overlays.browser_box == null:
        return
    var k: int = int(event.physical_keycode)
    if k == 0:
        k = int(event.keycode)
    if k == KEY_QUOTELEFT or k == KEY_ASCIITILDE or event.unicode == 96 or event.unicode == 126:
        _on_cheat_key()
        get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        var k: int = int(event.physical_keycode)
        var odo: String = overlays.state()
        if odo == "webstart":
            _on_web_start()
            get_viewport().set_input_as_handled()
            return
        if odo == "rotate":
            get_viewport().set_input_as_handled()
            return
        if k == KEY_F11:
            if cur_screen == "run":
                if odo == "":
                    toggle_fullscreen()
            else:
                toggle_fullscreen()
            get_viewport().set_input_as_handled()
            return
        if odo == "" and cur_screen == "run" and k == _key_for("ult", KEY_SPACE):
            if run != null:
                run.try_ult()
            get_viewport().set_input_as_handled()
            return
        if odo == "" and cur_screen == "run" and k == _key_for("dash", KEY_SHIFT):
            if run != null:
                run.try_dash()
            get_viewport().set_input_as_handled()
            return
        if k == KEY_QUOTELEFT or k == KEY_ASCIITILDE:
            _on_cheat_key()
            get_viewport().set_input_as_handled()
            return
        if odo == "levelup":
            if k == KEY_1:
                overlays._pick(0)
            elif k == KEY_2:
                overlays._pick(1)
            elif k == KEY_3:
                overlays._pick(2)
            elif k == KEY_R:
                overlays._on_reroll_pressed()
            get_viewport().set_input_as_handled()
            return
        if odo == "revive":
            if k == KEY_ENTER or k == KEY_KP_ENTER:
                overlays._on_revive_yes()
            elif k == KEY_ESCAPE:
                overlays._on_revive_no()
            get_viewport().set_input_as_handled()
            return
        if odo == "scene":
            if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
                overlays._on_scene_next()
            elif k == KEY_ESCAPE:
                overlays._on_scene_skip()
            get_viewport().set_input_as_handled()
            return
        if odo == "cheat" or odo == "browser":
            if k == KEY_ESCAPE:
                if odo == "browser":
                    overlays.hide_browser()
                else:
                    overlays.hide_cheat_panel()
                get_viewport().set_input_as_handled()
            return
        if odo == "pause":
            if k == KEY_ESCAPE or k == _key_for("pause", KEY_P):
                _resume()
            get_viewport().set_input_as_handled()
            return
        if odo == "" and cur_screen == "run" and (k == KEY_ESCAPE or k == _key_for("pause", KEY_P)):
            _on_pause_pressed()
            get_viewport().set_input_as_handled()
            return
    if event is InputEventJoypadButton and event.pressed:
        _on_joy_button(int(event.button_index))
        get_viewport().set_input_as_handled()

func _on_cheat_key() -> void:
    if overlays.cheat_box != null:
        overlays.hide_cheat_panel()
        return
    if overlays.browser_box != null:
        overlays.hide_browser()
        return
    if cur_screen == "run" and run != null:
        overlays.visible = true
        overlays.show_cheat_panel(run)
    else:
        goto("settings")
        screens.open_settings_tab("cheats")

## Drop stuck input: if the window loses focus while a key/axis is held, the release event never
## arrives and the action would stay "pressed" forever (e.g. walking up on your own).
func release_inputs() -> void:
    for a in ["move_left", "move_right", "move_up", "move_down", "ult", "dash", "pause"]:
        if InputMap.has_action(a):
            Input.action_release(a)

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
        release_inputs()
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not selftest_mode:
        if cur_screen == "run" and run != null and run.state == "play" and overlays != null and overlays.state() == "":
            _on_pause_pressed()

func _exit_tree() -> void:
    if not Save.data.is_empty():
        Save.save_now()
