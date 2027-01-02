extends Node
## Automated self-test harness: godot --path . --headless --fixed-fps 60 -- --selftest [--shots] [--soak]

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")
const UiL = preload("res://scripts/ui.gd")

var app
var fails := 0
var oks := 0
var shots := false
var soak := false
var shot_dir := "user://shots"
var shot_n := 0
var _logf: FileAccess

func _log(line: String) -> void:
    if _logf == null:
        _logf = FileAccess.open("user://selftest/progress.log", FileAccess.WRITE)
    if _logf != null:
        _logf.store_line(line)
        _logf.flush()

func start(with_shots: bool, with_soak: bool) -> void:
    shots = with_shots
    soak = with_soak
    run_all()

func ok(id: String, what: String) -> void:
    oks += 1
    print("ok %s %s" % [id, what])
    _log("ok %s %s" % [id, what])

func fail(id: String, what: String) -> void:
    fails += 1
    print("FAIL %s %s" % [id, what])
    _log("FAIL %s %s" % [id, what])

func check(cond: bool, id: String, what: String) -> bool:
    if cond:
        ok(id, what)
    else:
        fail(id, what)
    return cond

func frames(n: int) -> void:
    for i in n:
        await get_tree().physics_frame

func shot(shot_name: String) -> void:
    if not shots or DisplayServer.get_name() == "headless":
        return
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    if img == null:
        fail("shot", "no image for " + shot_name)
        return
    shot_n += 1
    img.save_png("%s/%02d_%s.png" % [shot_dir, shot_n, shot_name])
    _log("shot %02d_%s" % [shot_n, shot_name])

func _run_for(run, t: float) -> void:
    var n := int(round(t * 60.0))
    var guard := 0
    for i in n:
        await get_tree().physics_frame
        if app.overlays.state() == "levelup" and guard < 80:
            app.overlays._pick(0)
            guard += 1
        elif app.overlays.state() == "pick" and guard < 80:
            app.overlays._on_pick2_pressed(0)
            guard += 1

func _drain(run) -> void:
    var guard := 0
    while (app.overlays.state() == "levelup" or app.overlays.state() == "pick") and guard < 80:
        if app.overlays.state() == "pick":
            app.overlays._on_pick2_pressed(0)
        else:
            app.overlays._pick(0)
        await frames(1)
        guard += 1

func run_all() -> void:
    await get_tree().process_frame
    if OS.get_cmdline_user_args().has("--bench"):
        await _t_bench()
        get_tree().quit(0)
        return
    if shots and DisplayServer.get_name() != "headless":
        DisplayServer.window_set_size(Vector2i(720, 1280))
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shot_dir))
    await _t_boot()
    await _t_data()
    await _t_menus()
    await _t_run_basic()
    await _t_weapons()
    await _t_boss_win()
    await _t_revive_death()
    await _t_save_reload()
    await _t_meta()
    await _t_new_stages()
    await _t_features()
    await _t_features2()
    await _t_features3()
    await _t_features4()
    await _t_features5()
    await _t_features6()
    await _t_features7()
    await _t_features8()
    await _t_features9()
    await _t_features10()
    await _t_features11()
    await _t_features12()
    await _t_features13()
    await _t_features14()
    await _t_features15()
    await _t_features16()
    await _t_features17()
    await _t_features18()
    await _t_features19()
    await _t_features20()
    await _t_features21()
    await _t_features22()
    await _t_features23()
    await _t_features24()
    await _t_features25()
    await _t_features26()
    await _t_features27()
    await _t_features28()
    await _t_features29()
    await _t_features30()
    await _t_features31()
    await _t_features32()
    await _t_features33()
    await _t_features34()
    await _t_features35()
    await _t_features36()
    await _t_features37()
    await _t_features38()
    await _t_features39()
    await _t_corrupt()
    if soak:
        await _t_soak()
    print("")
    if fails == 0:
        print("SELFTEST PASS (%d checks)" % oks)
    else:
        print("SELFTEST FAILED (%d failed, %d passed)" % [fails, oks])
    Save.save_now()
    app.quit_to_title()
    await frames(4)
    Audio.stop_all()
    await frames(4)
    await get_tree().process_frame
    get_tree().quit(0 if fails == 0 else 1)

func _t_bench() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "pip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.hazard_t = 999999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.gust_t = 0.0
    run.pick_kind = "bench"
    run.debug_reset_weapons("gumdrop", 1)
    for wid in ["zap", "petal", "snowcone", "boomer"]:
        run.player.add_weapon(str(wid), 5)
        run.player.evolve_weapon(str(wid), 1)
    run.player.hp = run.player.max_hp
    var fill := func():
        var kk := 0
        while run.ecount < 300 and kk < 80:
            var a2 := randf() * TAU
            var rr := 120.0 + randf() * 620.0
            run.debug_spawn("chonk" if kk % 2 == 0 else "warden", cos(a2) * rr, sin(a2) * rr)
            kk += 1
    var dt := 1.0 / 60.0
    for w in 40:
        run.player.hp = run.player.max_hp
        fill.call()
        run._physics_process(dt)
    var n := 90
    var t0 := Time.get_ticks_usec()
    for i in n:
        run.player.hp = run.player.max_hp
        fill.call()
        run._physics_process(dt)
    var full_us := float(Time.get_ticks_usec() - t0) / float(n)
    print("[bench] enemies=%d bullets=%d pickups=%d  full_frame_us=%.0f" % [run.ecount, run.bcount, run.kcount, full_us])
    var parts := {}
    for nm in ["_update_enemies", "_update_bullets", "_update_pickups", "_update_zones", "_update_queues", "_update_turrets"]:
        t0 = Time.get_ticks_usec()
        for i in 30:
            run.call(nm, dt)
        parts[nm] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    t0 = Time.get_ticks_usec()
    for i in 30:
        run.fx.update(dt)
    parts["fx"] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    t0 = Time.get_ticks_usec()
    for i in 30:
        run.world.update_view(Vector2(run.player.x, run.player.y), dt)
    parts["world"] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    t0 = Time.get_ticks_usec()
    for i in 30:
        run.hud.tick()
    parts["hud"] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    t0 = Time.get_ticks_usec()
    for i in 30:
        run.player._update_weapons(dt)
    parts["weapons"] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    t0 = Time.get_ticks_usec()
    for i in 30:
        run.player.update(dt, Vector2.ZERO)
    parts["player"] = int(float(Time.get_ticks_usec() - t0) / 30.0)
    print("[bench] parts_us=", parts)
    if DisplayServer.get_name() != "headless":
        for w2 in 20:
            run.player.hp = run.player.max_hp
            fill.call()
            await get_tree().process_frame
        var t1 := Time.get_ticks_usec()
        var nf := 0
        while Time.get_ticks_usec() - t1 < 4000000:
            run.player.hp = run.player.max_hp
            fill.call()
            await get_tree().process_frame
            nf += 1
        var avg := float(Time.get_ticks_usec() - t1) / float(maxi(nf, 1))
        print("[bench] real windowed: %d frames in 4s, avg_frame_ms=%.1f  fps=%.1f  enemies=%d bullets=%d" % [nf, avg / 1000.0, 1000000.0 / avg, run.ecount, run.bcount])
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_boot() -> void:
    check(Save.selftest, "1.1", "selftest save isolation active")
    check(Save.path.begins_with("user://selftest/"), "1.2", "isolated save path: " + Save.path)
    Save.reset_progress()
    check(FileAccess.file_exists(Save.path), "1.3", "save file created")
    check(Save.coins() == 0 and Save.hero_unlocked("pip") and Save.stage_unlocked("clover_park"), "1.4", "defaults ok")
    var m: Dictionary = Save.data["missions"]
    check(m.get("list", []).size() == 3, "1.5", "3 daily missions generated")
    ok("1.6", "audio sfx bank: %d sounds" % Audio.sfx.size())

func _t_data() -> void:
    var bad := []
    for hid in Sp.SHEETS["heroes"]["names"]:
        if Sp.hero_tex(hid, 0) == null or Sp.hero_tex(hid, 2) == null:
            bad.append("hero:" + hid)
    for id in D.WEAPON_ORDER:
        var w: Dictionary = D.WEAPONS[id]
        if Sp.SHEETS["icons"]["names"].find(w["icon"]) < 0:
            bad.append("wicon:" + id)
        if Sp.SHEETS["icons"]["names"].find(w["evo_icon"]) < 0:
            bad.append("eicon:" + id)
        if not D.PASSIVES.has(w["evo_passive"]):
            bad.append("evopass:" + id)
        if not w.has("evo2_stats") or not D.PASSIVES.has(w.get("evo2_passive", "")) or Sp.SHEETS["icons"]["names"].find(w.get("evo2_icon", "")) < 0:
            bad.append("evo2:" + id)
    for pid in D.PASSIVE_ORDER:
        if Sp.SHEETS["icons"]["names"].find(D.PASSIVES[pid]["icon"]) < 0:
            bad.append("picon:" + pid)
    for eid in D.ENEMY_ORDER:
        if Sp.SHEETS["monsters"]["names"].find(D.ENEMIES[eid]["cell"]) < 0:
            bad.append("mon:" + eid)
    for bid in D.BOSSES:
        if Sp.SHEETS["bosses"]["names"].find(D.BOSSES[bid]["cell"]) < 0:
            bad.append("boss:" + bid)
        if not D.BOSS_DESC.has(bid):
            bad.append("bdesc:" + bid)
    for eid2 in D.ENEMY_ORDER:
        if not D.ENEMY_DESC.has(eid2):
            bad.append("edesc:" + eid2)
    for sid2 in D.SANCTUM_ORDER:
        if Sp.SHEETS["icons"]["names"].find(D.SANCTUM[sid2]["icon"]) < 0:
            bad.append("sanctum:" + sid2)
    for iid in D.ITEM_ORDER:
        var it: Dictionary = D.ITEMS[iid]
        if Sp.SHEETS["icons"]["names"].find(it["icon"]) < 0:
            bad.append("iicon:" + iid)
        if not D.ITEM_SLOTS.has(it["slot"]):
            bad.append("islot:" + iid)
        for sk in it["stats"]:
            if not ["hp", "dmg", "aspd", "speed", "crit", "critdmg", "armor", "regen", "pickup", "xp", "gold", "leech"].has(str(sk)):
                bad.append("istat:" + iid)
    for s in D.STAGES:
        for bid in s["bosses"]:
            if not D.BOSSES.has(bid):
                bad.append("s_boss:" + str(s["id"]))
        if s["boss_kills"].size() != s["bosses"].size():
            bad.append("s_bosskills:" + str(s["id"]))
        for mx in s["mix"]:
            if not D.ENEMIES.has(mx["id"]):
                bad.append("s_mix:" + str(s["id"]))
        for p in s["props"]:
            if Sp.SHEETS["props"]["names"].find(p) < 0:
                bad.append("s_prop:" + str(s["id"]))
    for g in D.GEAR_ORDER:
        if Sp.SHEETS["icons"]["names"].find(D.GEAR[g]["icon"]) < 0:
            bad.append("gear:" + g)
    for t in D.TRINKET_ORDER:
        if Sp.SHEETS["trinkets"]["names"].find(str(D.TRINKETS[t]["icon"]).trim_prefix("trinket:")) < 0:
            bad.append("trinket:" + t)
    for r in D.RELIC_ORDER:
        if Sp.SHEETS["relics"]["names"].find(str(D.RELICS[r]["icon"]).trim_prefix("relic:")) < 0:
            bad.append("relic:" + r)
    for p in D.PET_ORDER:
        if Sp.SHEETS["pets"]["names"].find(p) < 0:
            bad.append("pet:" + p)
    for a in D.ACH_ORDER:
        var aicon: String = str(D.ACHIEVEMENTS[a]["icon"])
        if aicon.begins_with("relic:"):
            if Sp.SHEETS["relics"]["names"].find(aicon.substr(6)) < 0:
                bad.append("ach:" + a)
        elif aicon.begins_with("trinket:"):
            if Sp.SHEETS["trinkets"]["names"].find(aicon.substr(8)) < 0:
                bad.append("ach:" + a)
        elif Sp.SHEETS["icons"]["names"].find(aicon) < 0:
            bad.append("ach:" + a)
    for m in D.MISSION_TEMPLATES:
        if Sp.SHEETS["icons"]["names"].find(m["icon"]) < 0:
            bad.append("mis:" + str(m["id"]))
    for c in D.CHEST_ORDER:
        if not Sp.KIT.has(D.CHESTS[c]["kit"]):
            bad.append("chest:" + c)
    for k in Sp.KIT:
        if Sp.kit(k) == null:
            bad.append("kit:" + str(k))
    check(bad.is_empty(), "2.1", "data + sprite manifest integrity")
    if not bad.is_empty():
        print("   bad refs: ", bad)
    check(D.WEAPONS.size() == 32 and D.PASSIVE_ORDER.size() == 16 and D.HEROES.size() == 14 and D.STAGES.size() == 31 and D.ENEMY_ORDER.size() == 18 and D.BOSSES.size() == 11, "2.2", "content counts: 32 weapons (96 evo modes), 16 passives, 14 heroes, 31 stages, 18 enemies, 11 bosses")


func _t_menus() -> void:
    app.goto("title")
    await frames(2)
    check(app.cur_screen == "title" and app.screens.cur == "title", "3.1", "title screen shown")
    await shot("title")
    app.goto("heroes")
    await frames(2)
    await shot("heroes")
    app.goto("stages")
    await frames(2)
    await shot("stages")
    app.goto("items")
    await frames(2)
    await shot("items")
    app.goto("upgrades")
    await frames(2)
    await shot("upgrades")
    app.screens._set_upg_tab("training")
    await frames(2)
    await shot("training")
    app.screens._set_upg_tab("sanctum")
    await frames(2)
    await shot("sanctum")
    app.screens._set_upg_tab("talents")
    await frames(2)
    await shot("talents")
    app.screens._set_upg_tab("gear")
    await frames(1)
    app.goto("chests")
    await frames(2)
    await shot("chests")
    app.goto("missions")
    await frames(2)
    await shot("missions")
    app.goto("achievements")
    await frames(2)
    await shot("achievements")
    app.screens._set_ach_tab("compendium")
    await frames(2)
    await shot("compendium")
    app.screens._set_ach_tab("stats")
    await frames(2)
    await shot("stats")
    app.screens._set_ach_tab("awards")
    await frames(1)
    app.goto("settings")
    await frames(2)
    await shot("settings")
    app.screens.open_settings_tab("game")
    await frames(2)
    await shot("settings_game")
    app.screens.open_settings_tab("cheats")
    await frames(2)
    await shot("settings_cheats")
    app.screens.open_settings_tab("data")
    await frames(2)
    await shot("settings_data")
    var seen := []
    for nm in ["heroes", "stages", "items", "upgrades", "chests", "missions", "achievements", "settings", "title"]:
        app.goto(nm)
        await frames(1)
        seen.append(app.screens.cur)
    check(seen == ["heroes", "stages", "items", "upgrades", "chests", "missions", "achievements", "settings", "title"], "3.2", "all meta screens navigate")

func _t_run_basic() -> void:
    var bad_heroes := []
    for h in D.HEROES:
        Save.reset_progress()
        app.start_run({"hero": str(h["id"])})
        await frames(5)
        var pr = app.run
        pr.hazard_t = 9999.0
        var wid0: String = str(h["weapon"])
        var okw: bool = pr.player.weapons.size() == 1 and str(pr.player.weapons[0]["id"]) == wid0
        if str(D.WEAPONS[wid0]["kind"]) == "orbit" and pr.bcount <= 0:
            okw = false
        if not okw:
            bad_heroes.append(str(h["id"]))
        app.quit_to_title()
        await frames(2)
    check(bad_heroes.is_empty(), "4.0", "every hero spawns with a working starter weapon (incl. orbit weapons)%s" % ("" if bad_heroes.is_empty() else " - BAD: " + str(bad_heroes)))
    Save.reset_progress()
    app.goto("stages")
    await frames(2)
    app.start_run()
    await frames(4)
    var run = app.run
    check(run != null and run.state == "play" and run.player != null, "4.1", "run started from stage select")
    check(run.player.weapons.size() == 1 and run.player.weapons[0]["id"] == "gumdrop", "4.2", "hero starts with signature weapon")
    for k in 5:
        run.debug_spawn("wobble", 110.0 + k * 34.0, -60.0 + k * 8.0)
    await _run_for(run, 3.0)
    check(run.kills > 0, "4.3", "auto-fire kills enemies (kills=%d)" % run.kills)
    check(run.kcount > 0 or run.gems_collected > 0, "4.4", "gems dropped")
    await shot("run_early")
    var lv0: int = run.player.level
    run.player.gain_xp(float(run.player.xp_next) + 1.0)
    await frames(4)
    check(app.overlays.state() == "levelup", "4.5", "level-up picker opened")
    await frames(10)
    await shot("levelup")
    check(run.cur_choices.size() == 3, "4.6", "3 upgrade cards offered")
    var rl: int = run.player.rerolls
    app.overlays._on_reroll_pressed()
    await frames(2)
    check(run.player.rerolls == rl - 1 and run.cur_choices.size() == 3, "4.7", "reroll works")
    app.overlays._pick(0)
    await frames(3)
    await _drain(run)
    check(run.player.level > lv0 and run.paused == false, "4.8", "pick applies and resumes (lvl %d)" % run.player.level)
    check(run.player.upgrades_taken >= 1 and (run.player.weapons.size() + run.player.passives.size() >= 2 or int(run.player.weapons[0]["lvl"]) >= 2), "4.9", "loadout grew after pick")
    # magnet pickup must suck every gem all the way in (regression: aged gems oscillated around the player)
    await _drain(run)
    var xm0: float = float(run.player.xp_mult)
    run.player.xp_mult = 0.0
    for k in 12:
        run.add_pickup(0, run.player.x + 240.0 + float(k) * 30.0, run.player.y - 120.0 + float(k % 4) * 40.0, 1.0)
    var gems_before: int = run.gems_collected
    run.player.magnet_t = 0.9
    await frames(110)
    check(run.gems_collected >= gems_before + 12, "4.13", "magnet pulls all gems in (+%d collected)" % (run.gems_collected - gems_before))
    run.player.xp_mult = xm0
    await _drain(run)
    # pause / resume
    var t0: float = run.run_time
    app._on_pause_pressed()
    await frames(3)
    check(app.overlays.state() == "pause" and run.paused, "4.10", "pause overlay pauses the run")
    await shot("pause")
    await frames(20)
    check(absf(run.run_time - t0) < 0.2, "4.11", "run time frozen while paused")
    app._resume()
    await frames(12)
    check(not run.paused and run.run_time > t0, "4.12", "resume continues the run")

func _t_weapons() -> void:
    var run = app.run
    var tested := 0
    var bad := []
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.hazard_t = 999999.0
    run.gust_t = 0.0
    run.wind = Vector2.ZERO
    var ids: Array = D.WEAPON_ORDER if not shots else ["gumdrop", "petal", "zap"]
    var dur: float = 2.6 if not shots else 1.4
    for id in ids:
        for evo in [0, 1, 2]:
            run.debug_reset_weapons(str(id), evo)
            run.cheat_action("clear_wave")
            run.player.hp = run.player.max_hp
            await frames(1)
            for k in 8:
                run.debug_spawn("wobble", 110.0 + k * 24.0, -70.0 + (k % 3) * 24.0)
            await frames(2)
            var k0: int = run.kills
            await _run_for(run, dur)
            if run.kills <= k0:
                for k in 10:
                    run.debug_spawn("wobble", 90.0 + k * 20.0, -80.0 + (k % 4) * 26.0)
                await _run_for(run, dur)
            if run.kills <= k0:
                for k in 12:
                    run.debug_spawn("wobble", 30.0 + k * 8.0, -24.0 + (k % 3) * 12.0)
                await _run_for(run, dur)
            tested += 1
            if run.kills <= k0:
                bad.append("%s%s" % [id, "" if evo == 0 else ("+evo" if evo == 1 else "+alt")])
            run.cheat_action("clear_wave")
            await frames(1)
    check(bad.is_empty(), "5.1", "all %d weapon modes fire and kill" % tested)
    if not bad.is_empty():
        print("   weapons with no kills: ", bad)
    run.debug_reset_weapons("gumdrop", false)
    Save.reset_progress()

func _t_overlays(run) -> void:
    await _drain(run)
    app.overlays.show_cheat_panel(run)
    await frames(3)
    await _drain(run)
    check(app.overlays.state() == "cheat", "6.0a", "cheat panel opens")
    await shot("cheats_run")
    app.overlays._cycle_cheat("xp_mult", 1)
    await frames(2)
    check(int(Save.cheat("xp_mult", 1)) == 2, "6.0b", "cheat toggle persists (XP x2)")
    app.overlays._cycle_cheat("xp_mult", 2)
    app.overlays._cycle_cheat("xp_mult", 5)
    app.overlays._cycle_cheat("xp_mult", 10)
    await frames(1)
    check(int(Save.cheat("xp_mult", 1)) == 1, "6.0c", "XP cheat cycles back to x1")
    app.overlays._cycle_cheat("game_speed", 1.0)
    await frames(1)
    check(absf(Engine.time_scale - 1.5) < 0.01, "6.0d", "game speed cheat applies time scale")
    Engine.time_scale = 1.0
    Save.set_cheat("game_speed", 1.0)
    await _drain(run)
    app.overlays._open_browser()
    await frames(2)
    await _drain(run)
    check(app.overlays.state() == "browser", "6.0e", "upgrade browser opens")
    app.overlays._browser_grant("w", "petal")
    app.overlays._browser_grant("p", "muscle")
    await frames(2)
    check(run.player.weapons.size() == 2 and int(run.player.passives.get("muscle", 0)) == 1, "6.0f", "pick any weapon/passive via browser")
    await shot("browser")
    app.overlays.hide_browser()
    app.overlays.hide_cheat_panel()
    await frames(2)
    check(app.overlays.state() == "", "6.0g", "overlays closed")


func _t_boss_win() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    await shot("title_after_run")
    app.start_run()
    await frames(4)
    var run = app.run
    Save.set_cheat("god", true)
    await _t_overlays(run)
    check(run.boss_roster.size() == 3 and run.boss_kill_targets.size() == 3, "6.0h", "stage has 3 bosses, kill-driven")
    run.kills = int(run.boss_kill_targets[0])
    await frames(4)
    await _drain(run)
    check(run.boss_on and not run.boss_is_final and run.hud.boss_box.visible, "6.1", "kill threshold spawns mini-boss 1 of 3")
    await shot("miniboss")
    run.debug_damage_boss(run.boss_hp + 10.0)
    await frames(4)
    await _drain(run)
    check(not run.boss_on and run.state == "play" and int(run.boss_index) == 1, "6.1b", "mini-boss down: stage continues (1/3 done)")
    run.kills = int(run.boss_kill_targets[1])
    await _run_for(run, 2.9)
    await _drain(run)
    check(run.boss_on and not run.boss_is_final and int(run.boss_index) == 2, "6.2", "second kill threshold spawns mini-boss 2 of 3")
    run.debug_damage_boss(run.boss_hp + 10.0)
    await frames(4)
    await _drain(run)
    check(not run.boss_on and run.state == "play" and int(run.boss_index) == 2, "6.2a", "mini-boss 2 down: stage still going")
    run.kills = int(run.boss_kill_targets[2])
    await _run_for(run, 2.9)
    await _drain(run)
    check(run.boss_on and run.boss_is_final and run.hud.boss_box.visible, "6.2b", "final boss spawns at final kill threshold")
    await shot("boss")
    await _run_for(run, 2.6)
    check(run.boss_on and run.boss_is_final, "6.2c", "final boss runs its patterns")
    run.debug_damage_boss(run.boss_hp + 10.0)
    await frames(3)
    check(not run.boss_on and run.state == "cleared" and run.stage_cleared and bool(Save.stage_best("clover_park")["cleared"]), "6.3", "final boss defeated -> stage clear (saved)")
    await _run_for(run, 2.8)
    check(run.overdrive and run.state == "play" and run.od_time > 0.0, "6.4a", "stage clear rolls into OVERDRIVE")
    await shot("overdrive")
    var d0: float = run.diff
    await _run_for(run, 1.0)
    check(run.diff > d0 and run.od_time > 0.9, "6.4b", "overdrive ramps difficulty")
    run.od_kills_next = run.kills
    await frames(6)
    await _drain(run)
    check(run.boss_on and run.boss_is_final, "6.4c", "overdrive boss spawns on kill threshold")
    run.debug_damage_boss(run.boss_hp + 10.0)
    await frames(4)
    await _drain(run)
    check(run.state == "play" and run.overdrive and not run.boss_on, "6.4d", "overdrive boss down, run continues")
    run.end_run_now()
    await frames(3)
    check(app.overlays.state() == "results", "6.4", "results shown after banking")
    await shot("results_win")
    check(Save.coins() > 0, "6.5", "coins banked (%d)" % Save.coins())
    check(Save.data["achievements"].has("first_steps"), "6.6", "achievement unlocked: first run")
    check(bool(Save.stage_best("clover_park")["cleared"]), "6.7", "stage marked cleared")
    check(int(Save.data["stats"]["runs"]) == 1, "6.8", "run counted in stats")
    app.overlays._on_retry_pressed()
    await frames(5)
    check(app.run != null and app.run.state == "play" and app.overlays.state() == "", "6.9", "retry starts a fresh run")

func _t_revive_death() -> void:
    var run = app.run
    Save.set_cheat("god", false)
    Save.set_cheat("one_hit", false)
    await frames(3)
    await _drain(run)
    run.debug_hurt_player(99999.0)
    await frames(3)
    check(app.overlays.state() == "revive" and run.state == "dead" and run.paused, "7.1", "death offers the free revive")
    await shot("revive")
    app.overlays._on_revive_yes()
    await frames(4)
    check(run.player.alive and run.player.hp > 0.0 and run.state == "play" and int(run.player.revives) == 0, "7.2", "revive restores the hero")
    await _drain(run)
    run.debug_hurt_player(99999.0)
    await frames(3)
    check(app.overlays.state() == "results", "7.3", "second death -> defeat results")
    await shot("results_lose")
    await frames(2)
    check(int(Save.data["stats"]["runs"]) == 2, "7.4", "defeat counted in stats")
    app.overlays._on_return_pressed()
    await frames(4)
    check(app.cur_screen == "title" and app.run == null, "7.5", "return to title frees the run")


func _t_save_reload() -> void:
    Save.set_cheat("god", true)
    Save.set_cheat("xp_mult", 5)
    Save.save_now()
    var txt := FileAccess.get_file_as_string(Save.path)
    var j = JSON.parse_string(txt)
    check(typeof(j) == TYPE_DICTIONARY and bool(j["cheats"]["god"]) and int(j["cheats"]["xp_mult"]) == 5, "8.1", "cheats written to JSON")
    var before: int = Save.coins()
    Save.data = Save.defaults()
    Save.load_game()
    check(Save.coins() == before and bool(Save.cheat("god", false)) and int(Save.cheat("xp_mult", 1)) == 5, "8.2", "reload restores coins + cheats")
    check(int(Save.data["stats"]["runs"]) == 2 and Save.data["achievements"].has("first_steps"), "8.3", "reload restores stats + achievements")
    Save.set_cheat("god", false)
    Save.set_cheat("xp_mult", 1)

func _t_meta() -> void:
    Save.reset_progress()
    Save.add_coins(6000)
    check(Save.coins() == 6000, "9.1", "coin grant")
    var cost0: int = D.gear_cost("blaster", 0)
    var ok1: bool = Save.buy_gear("blaster")
    check(ok1 and Save.gear_level("blaster") == 1 and Save.coins() >= 6000 - cost0, "9.2", "gear purchase")
    var bc: int = int(D.hero("bramble")["cost"])
    var c_before: int = Save.coins()
    var ok2: bool = Save.unlock_hero("bramble")
    check(ok2 and Save.hero_unlocked("bramble") and Save.coins() == c_before - bc, "9.3", "hero unlock with coins")
    check(Save.select_hero("bramble") and Save.hero_selected() == "bramble", "9.4", "hero select")
    Save.select_hero("pip")
    Save.add_coins(5000)
    var before2: int = Save.coins()
    var r: Dictionary = Save.open_chest("gold")
    check(not r.is_empty(), "9.5", "gold chest roll: " + str(r.get("text", "?")))
    check(Save.coins() >= before2 - int(D.CHESTS["gold"]["cost"]), "9.6", "chest economy applied")
    check(int(Save.data["chests"]["opened"]["gold"]) == 1 and Save.data["chests"]["history"].size() == 1, "9.7", "chest logged")
    var lst: Array = Save.data["missions"]["list"]
    lst[0]["progress"] = float(lst[0]["need"])
    var c0: int = Save.coins()
    var rew: int = Save.claim_mission(0)
    check(rew > 0 and Save.coins() == c0 + rew, "9.8", "mission claim pays out (%d)" % rew)
    Save.check_achievements()
    check(Save.data["achievements"].has("coins_1000"), "9.9", "achievement unlocks from stats")
    Save.data["trinkets"]["unlocked"].append("lucky_cat")
    check(Save.equip_trinket("lucky_cat") and Save.trinket_equipped("lucky_cat"), "9.10", "trinket equip")
    Save.equip_trinket("lucky_cat")
    Save.reset_progress()
    check(Save.coins() == 0 and not Save.hero_unlocked("bramble") and Save.gear_level("blaster") == 0, "9.11", "reset progress wipes save")

func _t_new_stages() -> void:
    Save.reset_progress()
    var c1: int = Save.coins()
    check(not Save.stage_unlocked("brick_boulevard") and Save.stage_requirement("brick_boulevard") == "Clover Park", "9.12", "chapter progression: Brick Boulevard needs Clover Park cleared first")
    Save.mark_stage_cleared("clover_park", 60.0)
    check(Save.stage_unlocked("brick_boulevard") and Save.take_pending_unlock() == "brick_boulevard" and Save.coins() == c1, "9.12b", "clearing a stage unlocks the next one for free (no coins)")
    var ok_un: bool = Save.unlock_stage("inferno_peak")
    check(ok_un and Save.stage_unlocked("inferno_peak") and Save.coins() == c1, "9.12c", "legacy unlock_stage adds a stage without a coin cost")
    Save.select_stage("inferno_peak")
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    check(run != null and str(run.stage["id"]) == "inferno_peak" and run.boss_roster.size() == 3 and run.world.tint.r < 0.99, "9.13", "late stage boots with tint (Inferno Peak)")
    await _run_for(run, 1.0)
    app.quit_to_title()
    await frames(3)

func _t_features() -> void:
    Save.reset_progress()
    Save.add_coins(5000)
    Save.check_achievements()
    var tc0: int = Save.coins()
    var tcost: int = D.train_cost(0)
    var ok_tr: bool = Save.buy_training("pip")
    check(ok_tr and Save.train_level("pip") == 1 and Save.coins() == tc0 - tcost, "12.1", "hero training purchase (cost %d)" % tcost)
    Save.data["stages"]["best"]["sunny_dunes"] = {"cleared": true, "best_time": 10.0}
    Save.set_chaos(true)
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    check(run.chaos and absf(run.diff - float(D.stage("clover_park")["diff"]) * 1.5) < 0.01, "12.2", "chaos run: difficulty x1.5")
    check(absf(run.player.max_hp - 102.0) < 0.05 and absf(run.player.dmg_mult - 1.02) < 0.01, "12.3", "training boosts HP + damage (+2%)")
    var c0: int = run.coins
    run.add_pickup(3, run.player.x + 4.0, run.player.y, 1.0)
    await frames(30)
    check(run.coins >= c0 + 2, "12.4", "chaos coins x1.5 (1 -> %d)" % (run.coins - c0))
    Save.set_cheat("god", true)
    var gi: int = run.debug_spawn("goblin", 900.0, 0.0)
    await frames(2)
    check(gi >= 0 and run.efuse[gi] > 5.0, "12.5", "goblin spawns with escape timer")
    var bags0 := 0
    for k in run.kcount:
        if run.ktype[k] == 4:
            bags0 += 1
    run.damage_enemy(gi, 99999.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    var bags1 := 0
    for k in run.kcount:
        if run.ktype[k] == 4:
            bags1 += 1
    check(bags1 > bags0, "12.6", "goblin drops a coin bag")
    var si: int = run.debug_spawn("shell", 900.0, 120.0)
    await frames(1)
    var shp: float = run.ehp[si]
    run.damage_enemy(si, 100.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    check(absf((shp - run.ehp[si]) - 55.0) < 0.5, "12.7", "shell armor absorbs 45%% (100 -> %.0f)" % (shp - run.ehp[si]))
    var mi: int = run.debug_spawn("medic", 900.0, -160.0)
    var wi: int = run.debug_spawn("wobble", 910.0, -160.0)
    await frames(1)
    run.ehp[wi] = 1.0
    # Fire the medic's first heal right away: its random first cooldown (up to 1.6s) could let the
    # wobble walk out of the 130px heal radius before the heal lands (flaky 12.8).
    run.eshott[mi] = 0.05
    await _run_for(run, 2.2)
    await _drain(run)
    check(run.ecount > wi and run.ehp[wi] > 5.0, "12.8", "medic heals wounded allies (hp %.0f)" % run.ehp[wi])
    run.debug_reset_weapons("gumdrop", 0)
    run.player.passives.clear()
    run.player.passives["muscle"] = int(D.PASSIVES["muscle"]["max"])
    run.player.recompute()
    var got_alt := false
    var evc: Dictionary = {}
    for c in run._build_choices():
        if str(c.get("type", "")) == "evolve" and int(c.get("tier", 1)) == 2:
            got_alt = true
            evc = c
    check(got_alt and str(evc.get("name", "")) == "Gumball Gatling", "12.9", "alt evolution offered (Gumball Gatling)")
    run._apply_choice(evc)
    var w0: Dictionary = run.player.weapons[0]
    check(int(w0["evo"]) == 2 and float(run.player._weapon_stats(w0).get("cd", 1.0)) < 0.2, "12.10", "weapon mutated to alt evolution stats")
    Save.set_cheat("god", false)
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    var ch: Dictionary = Save.daily_challenge()
    var dc0: int = Save.coins()
    app.start_run({"stage": str(ch["stage"]), "hero": str(ch["hero"]), "chaos": true, "daily": true})
    await frames(6)
    var run2 = app.run
    check(run2.daily and run2.chaos and str(run2.stage["id"]) == str(ch["stage"]) and str(run2.hero["id"]) == str(ch["hero"]), "12.11", "daily challenge run: forced stage/hero/chaos")
    Save.set_cheat("god", true)
    await _run_for(run2, 0.4)
    run2.cheat_action("complete")
    await frames(4)
    check(app.overlays.state() == "results" and bool(Save.daily_challenge()["done"]), "12.12", "daily challenge claimed on win")
    check(Save.coins() >= dc0 + D.DAILY_CHALLENGE_REWARD, "12.13", "daily challenge pays %d coins" % D.DAILY_CHALLENGE_REWARD)
    Save.set_cheat("god", false)
    app.overlays._on_return_pressed()
    await frames(3)
    Save.reset_progress()
    check(not Save.can_rebirth() and not Save.do_rebirth(), "12.14", "rebirth locked until Inferno Peak is cleared")
    Save.data["stages"]["best"]["inferno_peak"] = {"cleared": true, "best_time": 60.0}
    Save.set_setting("music", 0.5)
    Save.add_coins(1000)
    Save.data["heroes"]["unlocked"].append("bramble")
    var ok_rb: bool = Save.do_rebirth()
    check(ok_rb and Save.rebirth_level() == 1 and Save.coins() < 1000 and not Save.hero_unlocked("bramble") and Save.train_level("pip") == 0 and absf(float(Save.setting("music", 0.8)) - 0.5) < 0.01, "12.15", "rebirth wipes progress, keeps settings, +1 level")
    check(Save.data["achievements"].has("rebirth_1") and Save.rebirth_coin_mult() > 1.09 and Save.rebirth_stat_mult() > 1.04, "12.16", "rebirth achievement + bonuses active")
    Save.reset_progress()

func _t_features2() -> void:
    Save.reset_progress()
    check(Save.cycle_medal_pick("clover_park") == 1 and Save.medal_pick("clover_park") == 1, "13.1", "medal tier picker cycles (Off -> Bronze)")
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    check(run.medal_tier == 1 and absf(run.diff - 1.25) < 0.01, "13.2", "medal run applies x1.25 difficulty")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    var r1: int = Save.record_medal("clover_park", 1)
    var r2: int = Save.record_medal("clover_park", 2)
    var r3: int = Save.record_medal("clover_park", 3)
    var r4: int = Save.record_medal("clover_park", 3)
    check(r1 == 300 and r2 == 700 and r3 == 1500 and r4 == 0 and Save.medal_best("clover_park") == 3, "13.3", "medal bounties pay once (300/700/1500)")
    check(Save.data["achievements"].has("medal_gold"), "13.4", "Gold Standard achievement unlocked")
    Save.reset_progress()
    Save.data["rebirth"]["tokens"] = 3
    var ok_rv: bool = Save.buy_sanctum("revive")
    var ok_sc: bool = Save.buy_sanctum("scholar")
    var ok_fail: bool = Save.buy_sanctum("gold")
    check(ok_rv and ok_sc and not ok_fail and Save.rebirth_tokens() == 0 and Save.has_perk("revive"), "13.5", "sanctum spends tokens (2+1, then denied)")
    Save.data["rebirth"]["tokens"] = 2
    var ok_tr2: bool = Save.buy_sanctum("trainer")
    check(ok_tr2 and absf(Save.cost_mult() - 0.8) < 0.01 and Save.gear_price("blaster", 0) == 50, "13.6", "Drill Sergeant discounts gear/training (-20%)")
    app.start_run()
    await frames(6)
    var run2 = app.run
    check(int(run2.player.revives) == 2 and absf(run2.player.xp_mult - 1.4375) < 0.01, "13.7", "sanctum perks apply in runs (revive +1, XP +25% on Pip's 1.15)")
    Save.set_cheat("god", true)
    run2.hazard_t = 999.0
    run2.hazard_kind = "eruption"
    run2.debug_trigger_hazard()
    var er_ok: bool = run2.aoe_q.size() >= 4
    run2.hazard_kind = "slow"
    run2.debug_trigger_hazard()
    var slow_ok: bool = run2.gust_t > 5.0 and run2.hazard_speed < 0.75
    run2.hazard_kind = "push"
    run2.debug_trigger_hazard()
    check(er_ok, "13.8", "eruption hazard telegraphs 4 blasts")
    check(slow_ok and run2.wind.length() > 50.0, "13.9", "blizzard slow + sandstorm wind hazards")
    run2.gust_t = 0.01
    await frames(4)
    var sum0: int = int(run2.player.pending_picks) + run2.coins + run2.kills + int(run2.player.hp)
    run2.player.hp = run2.player.max_hp * 0.5
    var sum1: int = int(run2.player.pending_picks) + run2.coins + run2.kills + int(run2.player.hp)
    run2.add_pickup(8, run2.player.x + 4.0, run2.player.y, 1.0)
    await frames(45)
    var sum2: int = int(run2.player.pending_picks) + run2.coins + run2.kills + int(run2.player.hp)
    check(sum2 != sum1 or sum2 != sum0, "13.10", "shrine blessing applies an effect")
    await _drain(run2)
    var c0: int = run2.coins
    run2.add_pickup(9, run2.player.x + 4.0, run2.player.y, 1.0)
    await frames(45)
    check(run2.coins > c0 + 39 and (int(run2.player.pending_picks) > 0 or app.overlays.state() == "levelup"), "13.11", "gift chest grants coins + level-up")
    await _drain(run2)
    var bres = run2.world.break_near(0.0, 0.0, 6000.0)
    check(bres != null, "13.12", "breakable props exist and shatter")
    app.quit_to_title()
    await frames(2)
    Save.set_cheat("god", false)
    Save.reset_progress()
    Save.set_cheat("god", true)
    app.start_run({"rush": true})
    await frames(6)
    var run3 = app.run
    check(run3.rush and run3.boss_on and absf(run3.diff - 2.2) < 0.01, "13.13", "boss rush spawns boss 1 at x2.2")
    for k in D.RUSH_N:
        await frames(2)
        run3.debug_damage_boss(run3.boss_hp + 10.0)
        await frames(3)
        run3.boss_delay = 0.0
        await frames(4)
    await _run_for(run3, 2.8)
    check(app.overlays.state() == "results" and int(Save.data["stats"]["rush_wins"]) == 1 and int(Save.data["rush"]["wins"]) == 1, "13.14", "boss rush win: %d bosses, results, rush stats" % D.RUSH_N)
    check(not bool(Save.stage_best("clover_park")["cleared"]) and Save.data["history"].size() >= 1, "13.15", "rush does not mark stage cleared; run history logged")
    await shot("rush_results")
    Save.set_cheat("god", false)
    app.overlays._on_return_pressed()
    await frames(3)
    check(Save.mastery_xp("pip") > 0, "13.16", "hero mastery XP earned from the run")
    Save.data["mastery"]["pip"] = 4000
    check(Save.mastery_level("pip") == 4 and Save.skin_unlocked("pip", 1) and not Save.skin_unlocked("pip", 2), "13.17", "mastery Lv 4 unlocks Gold skin, Shadow at 8")
    Save.cycle_skin("pip")
    check(Save.skin_selected("pip") == 1 and Save.skin_tint("pip") == D.SKIN_COLORS[1], "13.18", "skin selection cycles to unlocked skin")
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    Save.set_cheat("god", true)
    app.start_run()
    await frames(6)
    var run4 = app.run
    run4.boss_kill_targets = [9999990, 9999990, 9999990]
    run4.hazard_t = 999.0
    run4.debug_reset_weapons("turret", 0)
    run4.debug_spawn("chonk", 120.0, 0.0)
    await frames(50)
    check(run4.tur_count >= 1, "13.19", "pocket turret deploys")
    run4.debug_reset_weapons("vortex", 0)
    run4.cheat_action("clear_wave")
    run4.debug_spawn("chonk", 140.0, 0.0)
    await frames(60)
    check(run4.zcount >= 1, "13.20", "vortex places a pulling zone")
    run4.debug_reset_weapons("bounce", 1)
    run4.cheat_action("clear_wave")
    for k in 6:
        run4.debug_spawn("wobble", 100.0 + k * 30.0, -40.0 + (k % 2) * 60.0)
    var kb: int = run4.kills
    await _run_for(run4, 2.6)
    check(run4.kills > kb, "13.21", "bounce evolution ricochets and kills")
    Save.set_cheat("god", false)
    app.quit_to_title()
    await frames(3)
    Save.reset_progress()

func _t_features3() -> void:
    Save.reset_progress()
    check(D.ITEMS.size() == 42 and D.ITEM_ORDER.size() == 42 and D.ITEM_SLOTS.size() == 6, "14.1", "42 items across 6 slots")
    var a: Dictionary = Save.gain_item("armor_1")
    var b: Dictionary = Save.gain_item("armor_1")
    check(bool(a["new"]) and int(Save.item_level("armor_1")) == 2 and not bool(b["new"]), "14.2", "item drop: new item Lv 1, duplicate merges +1")
    check(Save.equip_item("armor_1") and Save.item_equipped("armor") == "armor_1", "14.3", "equip item into its slot")
    Save.gain_item("armor_2")
    Save.data["items"]["armor_2"] = 4
    var g1: int = Save.merge_item("armor_2")
    check(g1 == 4 and Save.item_level("armor_1") == 6 and Save.item_level("armor_2") == 0, "14.4", "merge fodder into equipped (+4 Lv, fodder consumed)")
    check(Save.merge_item("armor_1") == 0, "14.5", "equipped item cannot be merged away")
    Save.data["items"]["armor_1"] = 98
    Save.gain_item("armor_3")
    Save.data["items"]["armor_3"] = 5
    var g2: int = Save.merge_item("armor_3")
    check(g2 == 2 and Save.item_level("armor_1") == 100 and Save.merge_item("armor_3") == 0, "14.6", "merge caps at Lv 100")
    check(Save.data["achievements"].has("item_maxed"), "14.7", "Perfect Gear achievement on Lv 100")
    var r: Dictionary = Save.gain_item("armor_1")
    check(int(r["refund"]) == 60, "14.8", "maxed item duplicates convert to 60 coins")
    Save.data["items"]["armor_1"] = 50
    var bon: Dictionary = Save.item_bonus()
    check(absf(float(bon.get("hp", 0.0)) - 0.06) < 0.0001, "14.9", "item bonus scales with level (+6% HP at Lv 50)")
    Save.add_coins(3000)
    Save.check_achievements()
    var c_before: int = Save.coins()
    var m: Dictionary = Save.item_machine(10)
    check(not m.is_empty() and Save.coins() == c_before - D.ITEM_PULL10_COST and Save.data["items"].size() >= 2, "14.10", "item machine x10 pull costs 1350 and grants items")
    Save.data["items"]["armor_2"] = 3
    if Save.item_level("armor_4") <= 0:
        Save.gain_item("armor_4")
    Save.data["items"]["armor_4"] = 2
    var tb3: int = Save.item_level("armor_1")
    var ma: int = Save.merge_all("armor")
    check(ma >= 5 and Save.item_level("armor_1") == mini(100, tb3 + ma) and Save.item_level("armor_2") == 0, "14.11", "merge all fodder in slot (+%d Lv)" % ma)
    Save.data["items"]["armor_1"] = 50
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    check(absf(run.player.max_hp - 106.0) < 0.2, "14.12", "equipped item buffs the hero in runs (+6%% HP = %.1f)" % run.player.max_hp)
    run.cheat_action("complete")
    await frames(4)
    check(app.overlays.state() == "results", "14.13", "stage clear shows results with item drop")
    await shot("results_item")
    app.overlays._on_return_pressed()
    await frames(3)
    app.goto("settings")
    await frames(2)
    app.screens.open_settings_tab("game")
    await frames(2)
    var f0: bool = bool(Save.setting("fullscreen", false))
    app.toggle_fullscreen()
    await frames(6)
    check(bool(Save.setting("fullscreen", false)) != f0 and app.screens.cur == "settings", "14.14", "fullscreen toggle flips setting + rebuilds screen")
    app.toggle_fullscreen()
    await frames(6)
    check(bool(Save.setting("fullscreen", false)) == f0, "14.15", "fullscreen toggles back")
    app.goto("title")
    await frames(1)
    Save.reset_progress()

func _t_features4() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    var vis_n := 0
    var at_zero := "none"
    for t in run.world.tiles:
        if t.visible:
            vis_n += 1
        if absf(t.position.x) < 1.0 and absf(t.position.y) < 1.0:
            at_zero = "vis=%s tex=%s" % [str(t.visible), str(t.texture != null)]
    check(vis_n == run.world.tiles.size() and at_zero == "vis=true tex=true", "15.0", "tile grid fully covers the viewport (no holes, %d/%d at origin=%s)" % [vis_n, run.world.tiles.size(), at_zero])
    var c0: float = float(run.player.ult_charge)
    run.debug_spawn("wobble", 90.0, 0.0)
    run.damage_enemy(0, 9999.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    check(float(run.player.ult_charge) > c0, "15.1", "kills charge the ultimate")
    run.player.ult_charge = run.player.ult_max
    run.debug_spawn("chonk", 100.0, 0.0)
    await frames(1)
    var sum0 := 0.0
    for i in run.ecount:
        sum0 += run.ehp[i]
    var kb0: int = run.kills
    var ok_ult: bool = run.try_ult()
    var sum1 := 0.0
    for i in run.ecount:
        sum1 += run.ehp[i]
    check(ok_ult and float(run.player.ult_charge) == 0.0 and (sum1 < sum0 - 40.0 or run.kills > kb0) and not run.try_ult(), "15.2", "ultimate fires (AoE + charge reset, needs full charge)")
    run.debug_reset_weapons("gumdrop", 0)
    run.cheat_action("clear_wave")
    for k in 6:
        run.debug_spawn("wobble", 100.0 + k * 22.0, -40.0 + (k % 2) * 50.0)
    await _run_for(run, 2.4)
    check(int(run.wkills.get("gumdrop", 0)) > 0, "15.3", "kills attributed to the firing weapon (gumdrop: %d)" % int(run.wkills.get("gumdrop", 0)))
    run.choosing = true
    run.cur_choices = [{"type": "weapon_new", "id": "petal"}]
    run.player.banish_left = 1
    var ok_ban: bool = run.banish_choice(0)
    run.choosing = false
    app.overlays.hide_levelup()
    var hint_ok := str(run._make_card({"type": "weapon_new", "id": "petal"})["desc"]).find("Evo:") >= 0
    var petal_offered := false
    for j in 25:
        for c in run._build_choices():
            if str(c.get("type", "")) == "weapon_new" and str(c.get("id", "")) == "petal":
                petal_offered = true
    check(ok_ban and int(run.player.banish_left) == 0 and run.banished_ids.has("petal") and not petal_offered and hint_ok, "15.4", "banish removes a card; cards show evolution hints")
    var ge: int = run.debug_spawn("wobble", 200.0, 60.0, true)
    check(ge >= 0 and run.eaffix[ge] >= 1 and run.eaffix[ge] <= 3, "15.5", "elites get a random affix (sprint/shield/giant)")
    await shot("run_features")
    app.quit_to_title()
    await frames(2)
    Save.set_cheat("god", true)
    app.start_run({"medal": 3})
    await frames(6)
    var run2 = app.run
    check(run2.boss_awakened and run2.medal_tier == 3, "15.6", "Gold-medal runs awaken bosses")
    run2.hazard_t = 9999.0
    run2.cheat_action("boss")
    await frames(3)
    run2.boss_hp = run2.boss_max * 0.1
    await frames(6)
    check(run2.boss_on and run2.boss_phase == 4, "15.7", "awakened boss reaches phase 4")
    app.quit_to_title()
    await frames(2)
    Save.set_cheat("god", false)
    Save.reset_progress()
    Save.gain_item("ring_7")
    Save.equip_item("ring_7")
    Save.gain_item("gloves_7")
    Save.equip_item("gloves_7")
    var sb1: Dictionary = Save.item_bonus()
    check(float(sb1.get("dmg", 0.0)) >= 0.05, "15.8", "2 Legendary equipped: +5%% DMG set bonus (dmg %.3f)" % float(sb1.get("dmg", 0.0)))
    Save.add_coins(4000)
    Save.check_achievements()
    var cm: Dictionary = Save.item_machine(3, "ring")
    var allr := true
    for rid in cm.get("ids", []):
        if not str(rid).begins_with("ring_"):
            allr = false
    check(not cm.is_empty() and allr, "15.9", "slot-focus pull only grants that slot")
    var offs: Array = Save.merchant_offers()
    check(offs.size() == 3 and str(offs[0]["kind"]) == "item", "15.10", "merchant offers 3 daily deals")
    Save.add_coins(3000)
    Save.check_achievements()
    var cc0: int = Save.coins()
    var ok_m: bool = Save.buy_merchant(0)
    check(ok_m and Save.coins() == cc0 - int(offs[0]["cost"]) and not Save.buy_merchant(0), "15.11", "merchant deal buys once (cost %d)" % int(offs[0]["cost"]))
    Save.weekly_challenge()
    var coins_w: int = Save.coins()
    var ok_w: bool = Save.claim_weekly_challenge()
    check(ok_w and Save.coins() == coins_w + D.WEEKLY_REWARD and not Save.claim_weekly_challenge(), "15.12", "weekly challenge pays once (%d)" % D.WEEKLY_REWARD)
    var cl: Array = Save.data["contracts"]["list"]
    if not cl.is_empty():
        Save.contract_event(str(cl[0]["id"]), str(cl[0]["param"]), 9999.0)
    var tk0: int = Save.rebirth_tokens()
    var ok_c: bool = Save.claim_contract(0)
    check(cl.size() == 3 and ok_c and Save.rebirth_tokens() == tk0 + 1 and not Save.claim_contract(0), "15.13", "contract pays 1 Rebirth token once")
    check(not Save.pet_unlocked("pup"), "15.14", "pets start locked")
    Save.data["stages"]["best"]["clover_park"] = {"cleared": true, "best_time": 30.0}
    var pk: bool = Save.pet_unlocked("pup")
    Save.data["settings"]["pet"] = "pup"
    var pb2: Dictionary = Save.pet_bonus()
    check(pk and absf(float(pb2.get("pickup", 0.0)) - 0.08) < 0.001, "15.15", "clearing Clover Park unlocks Pip's Pup (+8% pickup)")
    Save.toggle_mutator("glass")
    app.start_run()
    await frames(6)
    var run3 = app.run
    check(run3.dmg_taken_mul > 1.9 and absf(float(run3.coin_boost) - 1.25) < 0.01 and absf(run3.player.pickup_r - 97.2) < 0.6, "15.16", "mutator + pet + set apply in run")
    run3.hazard_t = 9999.0
    await shot("mutator_run")
    Save.toggle_mutator("glass")
    app.quit_to_title()
    await frames(2)
    Save.add_coins(5000)
    Save.check_achievements()
    var chx: Dictionary = Save.open_chest_x("wood", 3)
    check(int(chx.get("count", 0)) == 3 and Save.data["chests"].has("pity"), "15.17", "chest x10 opener works; pity counter tracked")
    var has_marsh := false
    for s in D.STAGES:
        if str(s["biome"]) == "marsh" and str(s["id"]) == "mycelium_core":
            has_marsh = true
    check(has_marsh and D.STAGES.size() >= 13 and D.HAZARDS.has("marsh"), "15.18", "marsh biome + stages 11-13 present")
    Save.reset_progress()

func _t_features5() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    var moved0: float = run.player.x
    var dash_ok: bool = run.try_dash()
    await frames(14)
    check(dash_ok and run.player.dash_t <= 0.0 and run.player.x > moved0 + 30.0, "16.1", "dash moves the hero (%.0f -> %.0f)" % [moved0, run.player.x])
    check(run.player.dash_cd > 0.0 and not run.try_dash(), "16.2", "dash goes on cooldown")
    var dmg0: float = float(run.player._weapon_stats(run.player.weapons[0])["dmg"])
    run.grant_charm("gumdrop", "power")
    var dmg1: float = float(run.player._weapon_stats(run.player.weapons[0])["dmg"])
    check(dmg1 > dmg0 * 1.1, "16.3", "charm boosts the weapon (%.1f -> %.1f)" % [dmg0, dmg1])
    await shot("run_dash_charm")
    app.quit_to_title()
    await frames(2)
    app.start_run({"seed": "cline42"})
    await frames(6)
    check(app.run.seed_str == "cline42", "16.4", "custom run seed stored")
    app.run.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    Save.data["weapon_kills"]["gumdrop"] = 8000
    app.start_run()
    await frames(6)
    var r2 = app.run
    var st2: Dictionary = D.weapon_stats("gumdrop", 2)
    check(int(r2.player.weapons[0]["lvl"]) == 2 and float(r2.player._weapon_stats(r2.player.weapons[0])["dmg"]) > float(st2["dmg"]) * 1.03, "16.5", "weapon mastery: starts at Lv 2 and +4% damage at 8,000 kills")
    check(D.wm_level(8000) == 4 and D.wm_level(100) == 1 and D.wm_level(99) == 0, "16.6", "mastery level thresholds")
    r2.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    app.start_run({"allow_boon": true})
    await frames(6)
    var r3 = app.run
    var boon_state: bool = r3.state == "boon" and r3.paused and r3.boon_choices.size() == 3
    await shot("run_boon")
    var okb: bool = r3.choose_boon(0)
    check(boon_state and okb and r3.state == "play" and r3.boon_picked != "", "16.7", "boon picker at run start (picked %s)" % r3.boon_picked)
    app.overlays.hide_boon()
    r3.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    app.start_run({"boon": "fury"})
    await frames(6)
    var r4 = app.run
    check(r4.boon_picked == "fury" and r4.boon_dmg > 1.1 and r4.player.dmg_mult > 1.1, "16.8", "preset boon applies (fury +12% dmg)")
    r4.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    check(not Save.asc_unlocked(), "16.9", "ascension locked before clearing Mycelium Core")
    Save.data["stages"]["best"]["mycelium_core"] = {"cleared": true, "best_time": 120.0}
    check(Save.asc_unlocked(), "16.10", "clearing Mycelium Core unlocks ascension")
    Save.cycle_asc_pick("clover_park")
    Save.cycle_asc_pick("clover_park")
    var ap1: int = Save.cycle_asc_pick("clover_park")
    app.start_run({"asc": ap1})
    await frames(6)
    var r5 = app.run
    check(ap1 == 3 and r5.asc == 3 and r5.heal_mul < 0.7 and absf(float(r5.coin_boost) - 1.36) < 0.01, "16.11", "ascension 3: +36% coins, -40% healing")
    r5.hazard_t = 9999.0
    r5.cheat_action("complete")
    await frames(4)
    check(Save.asc_best("clover_park") == 3 and Save.data["stats"]["asc_best"] == 3, "16.12", "ascension clear recorded (best Asc 3)")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    Save.gain_item("gloves_1")
    Save.equip_item("gloves_1")
    Save.data["items"]["gloves_1"] = 100
    Save.add_coins(3000)
    Save.check_achievements()
    var ok_aw: bool = Save.awaken_item("gloves_1")
    check(ok_aw and Save.item_star("gloves_1") == 1 and Save.item_level("gloves_1") == 1, "16.13", "awaken at Lv 100: star 1, level resets to 1")
    var gstat: Dictionary = D.ITEMS["gloves_1"]["stats"]
    var gkey: String = str(gstat.keys()[0])
    var exp_v: float = float(gstat[gkey]) * 1.0 * 1.15
    var gb2: Dictionary = Save.item_bonus()
    check(absf(float(gb2.get(gkey, 0.0)) - exp_v) < 0.0001, "16.14", "star multiplies item stats (+15%% per star: %.4f)" % float(gb2.get(gkey, 0.0)))
    Save.gain_item("ring_1")
    var c_s0: int = Save.coins()
    var got_s: int = Save.scrap_item("ring_1")
    check(got_s > 0 and Save.coins() == c_s0 + got_s and Save.item_level("ring_1") == 0, "16.15", "scrap unequipped item for coins (+%d)" % got_s)
    Save.gain_item("ring_2")
    Save.data["items"]["ring_2"] = 25
    Save.add_coins(3000)
    Save.check_achievements()
    var c_r0: int = Save.coins()
    var rf: Dictionary = Save.reforge_item("ring_2")
    var rfid: String = str(rf.get("id", ""))
    check(not rf.is_empty() and rfid != "ring_2" and rfid != "" and Save.item_level(rfid) >= 25 and Save.item_level("ring_2") == 0 and Save.coins() < c_r0, "16.16", "reforge converts the item to another of the same slot, keeping Lv (-> %s)" % str(rf.get("to", "?")))
    check(D.STAGES.size() >= 19 and D.HAZARDS.has("toy") and D.HEROES.size() >= 10 and str(D.HEROES[9]["id"]) == "widget", "16.17", "toy biome + stages 14-16 + 10th hero Widget")
    Save.reset_progress()
    app.start_run({"hero": "widget"})
    await frames(6)
    var r6 = app.run
    r6.hazard_t = 9999.0
    r6.boss_kill_targets = [9999990, 9999990, 9999990]
    r6.player.ult_charge = r6.player.ult_max
    var tur0: int = r6.tur_count
    var ok_u2: bool = r6.try_ult()
    check(ok_u2 and r6.tur_count == tur0 + 3, "16.18", "Widget's ult deploys 3 turrets (%d -> %d)" % [tur0, r6.tur_count])
    var tsane: bool = r6.tur_count > tur0 and absf(r6.tur_size[tur0] - 0.5) < 0.05
    r6.debug_spawn("chonk", 120.0, 0.0)
    await frames(30)
    var bsane := true
    for bi3 in r6.bcount:
        if r6.btype[bi3] == 0 and r6.br[bi3] > 2.0:
            bsane = false
    check(tsane and bsane, "22.14", "toy-soldier turrets fire normal-size gumballs (turret size %.2f, bullets sane)" % r6.tur_size[tur0])
    await shot("run_widget_ult")
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var r7 = app.run
    r7.hazard_t = 999.0
    r7.player.ult_charge = r7.player.ult_max
    app._on_joy_button(JOY_BUTTON_X)
    var ult_fired: bool = float(r7.player.ult_charge) == 0.0
    app._on_joy_button(JOY_BUTTON_B)
    check(ult_fired and (r7.player.dash_t > 0.0 or r7.player.dash_cd > 0.0), "16.19", "gamepad: X casts ult, B dashes")
    app.quit_to_title()
    await frames(2)
    Save.set_setting("tutorial_done", false)
    app.start_run()
    await frames(6)
    var ok_t: bool = app._maybe_tutorial(true)
    var state_t: bool = app.overlays.state() == "tutorial"
    await shot("run_tutorial")
    app._on_tutorial_next()
    app._on_tutorial_next()
    app._on_tutorial_next()
    app._on_tutorial_next()
    check(ok_t and state_t and bool(Save.setting("tutorial_done", false)) and app.overlays.state() == "", "16.20", "tutorial shows once and marks done")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features6() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    UiL.text_scale = 1.25
    var l1 := UiL.label("x", 20)
    var ok_fs: bool = l1.label_settings.font_size >= 24
    UiL.text_scale = 1.0
    check(ok_fs, "17.1", "text scale multiplies label font sizes (%d at 1.25)" % l1.label_settings.font_size)
    Save.set_setting("hints", false)
    var ob := UiL.button("t", Color("4caf50"), 100.0, 50.0, 16)
    UiL.tip(ob, "hello")
    var no_tip: bool = ob.tooltip_text == ""
    Save.set_setting("hints", true)
    var ob2 := UiL.button("t", Color("4caf50"), 100.0, 50.0, 16)
    UiL.tip(ob2, "hello")
    check(no_tip and ob2.tooltip_text == "hello", "17.2", "hints toggle gates tooltips")
    l1.free()
    ob.free()
    ob2.free()
    check(UiL.theme() != null and UiL.theme().default_font != null, "17.3", "theme resource loads (theme.tres)")
    app.goto("items")
    await frames(3)
    Save.gain_item("ring_3")
    Save.data["items"]["ring_3"] = 30
    app.screens._item_scrap("ring_3")
    var first_kept: bool = Save.item_level("ring_3") == 30
    await frames(2)
    app.screens._item_scrap("ring_3")
    check(first_kept and Save.item_level("ring_3") == 0, "17.4", "scrap needs a second tap for high-level items")
    Save.gain_item("ring_1")
    var c0: int = Save.coins()
    app.screens._item_scrap("ring_1")
    check(Save.item_level("ring_1") == 0 and Save.coins() > c0, "17.5", "low-level scrap is instant")
    app.start_run()
    await frames(4)
    var run = app.run
    run.hazard_t = 999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    var intro_ok: bool = run.hud.banner_lbl.text.find(str(run.stage["name"]).to_upper()) >= 0
    check(intro_ok, "17.6", "stage intro banner shows (%s)" % run.hud.banner_lbl.text)
    run.player.hp = run.player.max_hp * 0.08
    await frames(3)
    var vstr: float = float((run.hud.vig_rect.material as ShaderMaterial).get_shader_parameter("strength"))
    check(vstr > 0.05, "17.7", "low-HP vignette activates (%.2f)" % vstr)
    run.cheat_action("boss")
    await frames(3)
    check(run.boss_on and run.hud.boss_pips.size() == 4 and run.hud.boss_pips[0].label_settings.font_color.r > 0.9, "17.8", "boss bar has 4 phase pips, first lit")
    app._on_pause_pressed()
    var pause_ok: bool = app.overlays.state() == "pause"
    await frames(2)
    await shot("run_pause_summary")
    check(pause_ok, "17.9", "pause overlay opens with the run summary")
    app._resume()
    run.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    app.goto("stages")
    await frames(3)
    check(str(D.MUTATORS["swarm"]["text"]) != "" and D.ASC_TEXT.size() == 15 and D.BOONS["arsenal"].has("desc"), "17.10", "mutator / ascension / boon description data present")
    Save.set_setting("hints", true)
    Save.reset_progress()

func _t_features7() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.debug_reset_weapons("gumdrop", 0)
    var w0 = run.player.weapons[0]
    w0["lvl"] = 5
    run._apply_choice({"type": "evolve", "id": "gumdrop", "tier": 1})
    var aug_open: bool = run.pick_kind == "augment" and run.paused and int(run.pick_ctx.get("opts", []).size()) == 2
    var okr: bool = run.resolve_pick(0)
    var wmods: Dictionary = w0.get("mods", {})
    check(aug_open and okr and not run.paused and not wmods.is_empty(), "18.3", "evolution opens a 2-option augment pick (got %s)" % str(wmods.keys()))
    app.overlays.hide_pick()
    run.coins = 200
    run._open_peddler()
    var ped_open: bool = run.pick_kind == "peddler" and run.paused
    var c_before: int = run.coins
    run.resolve_pick(1)
    check(ped_open and run.coins == c_before - 50 and run.pick_kind == "", "18.4", "run peddler sells a charm for run coins")
    app.overlays.hide_pick()
    var bd0: float = run.boon_dmg
    run._apply_curse("blood")
    check(run.curses_taken.has("blood") and absf(run.boon_dmg - bd0 * 1.25) < 0.001 and run.espd_mul > 1.09, "18.5", "blood pact trades +25% dmg for +10% enemy speed")
    app.overlays.hide_pick()
    run._spawn_chase()
    check(run.chase_e >= 0 and run.chase_t > 10.0, "18.6", "treasure goblin chase spawns")
    run.damage_enemy(run.chase_e, 99999.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    check(run.chase_e == -1, "18.7", "downing the goblin ends the chase")
    await frames(2)
    var kc0: int = run.kcount
    run._start_rift()
    var rift_ok: bool = run.rift_t > 0.0
    run.rift_t = 0.01
    await frames(3)
    check(rift_ok and run.rift_t <= 0.0 and run.kcount > kc0, "18.8", "rift surge ends with a gem shower")
    run.fx.num(0.0, 10.0, 5, true)
    var ci2: int = (run.fx._fnext + run.fx._flbl.size() - 1) % run.fx._flbl.size()
    check(run.fx._flbl[ci2].scale.x > 1.05, "18.9", "crit numbers pop (scale %.2f)" % run.fx._flbl[ci2].scale.x)
    run.hit_stop(0.1)
    check(run.freeze_t == 0.0, "18.10", "hit-stop is disabled in selftests")
    await shot("run_events")
    run.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    var we: Dictionary = Save.weekly_endless()
    app.start_run({"endless": true, "seed": we["seed"], "stage": "clover_park"})
    await frames(8)
    var er = app.run
    check(er.overdrive and er.seed_str == we["seed"], "18.11", "weekly endless starts straight into Overdrive on the weekly seed")
    er.hazard_t = 9999.0
    er.kills = 77
    er._finish(false)
    await frames(3)
    check(int(Save.data["endless"]["best"]) == 77, "18.12", "endless score recorded (best %d)" % int(Save.data["endless"]["best"]))
    app.quit_to_title()
    await frames(2)
    app.start_run({"practice": "conezilla"})
    await frames(6)
    var pr2 = app.run
    pr2.hazard_t = 9999.0
    check(pr2.boss_on and str(pr2.boss_def["name"]) == str(D.BOSSES["conezilla"]["name"]) and pr2.practice == "conezilla", "18.13", "boss practice spawns the chosen boss immediately")
    pr2.boss_hp = 1.0
    pr2.debug_damage_boss(50.0)
    await frames(2)
    pr2.end_timer = 0.02
    await frames(5)
    check(pr2.state == "done" and not bool(Save.stage_best("clover_park").get("cleared", false)), "18.14", "practice win ends the run and does not mark the stage cleared")
    app.quit_to_title()
    await frames(2)
    var ok_trial: bool = Save.complete_trial("pip")
    check(ok_trial and Save.trial_done("pip") and Save.skin_unlocked("pip", 4) and not Save.complete_trial("pip"), "18.15", "trial completion grants the Trial skin once")
    Save.reset_progress()
    Save.add_coins(4000)
    Save.check_achievements()
    var c0s: int = Save.coins()
    var ok_buy: bool = Save.buy_skin("pip", 3)
    check(ok_buy and Save.skin_unlocked("pip", 3) and Save.coins() == c0s - D.SKIN_SHOP_COST, "18.16", "Neon skin buys for %d coins" % D.SKIN_SHOP_COST)
    Save.data["weapon_kills"]["petal"] = 2000
    var sopts: Array = Save.starter_options("pip")
    Save.cycle_starter("pip")
    var spick: String = Save.starter_pick("pip")
    check(sopts.has("petal") and spick == "petal", "18.17", "mastery Lv 3 unlocks a weapon as starter (pip -> %s)" % spick)
    app.start_run()
    await frames(6)
    var r8 = app.run
    check(str(r8.player.weapons[0]["id"]) == "petal", "18.18", "affinity starter is used in-run")
    r8.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    Save.data["stages"]["best"]["clover_park"] = {"cleared": true, "best_time": 30.0}
    Save.data["settings"]["pet"] = "pup"
    Save.data["pet_xp"]["pup"] = 800
    var pb3: Dictionary = Save.pet_bonus()
    check(Save.pet_level("pup") == 3 and absf(float(pb3.get("pickup", 0.0)) - 0.08 * 1.3) < 0.001, "18.19", "pet levels boost the perk (Lv3 pup +%.1f%% pickup)" % (float(pb3.get("pickup", 0.0)) * 100.0))
    Save.reset_progress()
    for h in D.HEROES:
        if not Save.data["heroes"]["unlocked"].has(str(h["id"])):
            Save.data["heroes"]["unlocked"].append(str(h["id"]))
    for s in D.STAGES:
        Save.data["stages"]["best"][str(s["id"])] = {"cleared": true, "best_time": 60.0}
    for i in 12:
        Save.data["items"][str(D.ITEM_ORDER[i])] = 1
    Save.data["comp_claimed"] = []
    var claimed2: Array = Save.check_compendium()
    check(claimed2.has(25) and claimed2.has(50) and not Save.check_compendium().has(25) and Save.data["comp_claimed"].has(50), "18.20", "compendium milestones claim at 25%% & 50%% exactly once (%s)" % str(claimed2))
    var dm: Array = Save.daily_plus_muts()
    var tk: int = Save.rebirth_tokens()
    var okg: bool = Save.claim_daily_gauntlet()
    check(dm.size() == 2 and okg and Save.rebirth_tokens() == tk + 1 and not Save.claim_daily_gauntlet(), "18.21", "daily gauntlet offers 2 mutators and pays 1 token once")
    Save.note_seed("abc123")
    Save.set_setting("colorblind", true)
    var cbv: bool = bool(Save.setting("colorblind", false))
    Save.set_setting("colorblind", false)
    check(Save.data["settings"]["recent_seeds"].has("abc123") and cbv, "18.22", "seed history + accessibility toggles store")
    check(D.BIOME_MUSIC.size() == 12, "18.23", "per-biome music variants defined (12 biomes)")
    Save.reset_progress()

func _t_features8() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var cov := {}
    for bm in D.BIOME_WEAPONS:
        for wid in D.BIOME_WEAPONS[bm]:
            cov[wid] = true
    var all_cov := true
    for wid in D.WEAPON_ORDER:
        if not cov.has(wid):
            all_cov = false
    check(D.WEAPONS.size() == 32 and all_cov and D.BIOME_WEAPONS.size() == 12, "19.1", "32 weapons; every weapon offered in at least one biome pool (12 pools)")
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    check(run.weapon_pool.size() == D.BIOME_WEAPONS["grass"].size() and run.weapon_pool.has("dart") and not run.weapon_pool.has("comet"), "19.2", "stage weapon pool follows the biome (grass, %d weapons)" % run.weapon_pool.size())
    run.debug_reset_weapons("dart", 1)
    for wid2 in ["gumdrop", "petal", "zap", "quake", "snowcone"]:
        run.player.weapons.append({"id": wid2, "lvl": 5, "evo": 1, "t": 0.1, "wave_t": 0.0, "mods": {}})
    for pid in D.PASSIVE_ORDER:
        run.player.passives[pid] = int(D.PASSIVES[pid]["max"])
    var oc_cards := 0
    var fuse_cards := 0
    for c in run._build_choices():
        if str(c.get("type", "")) == "weapon_oc" and str(c.get("tag", "")) == "OVERCHARGE":
            oc_cards += 1
        elif str(c.get("type", "")) == "fuse":
            fuse_cards += 1
    check(oc_cards + fuse_cards == 3 and oc_cards >= 2, "19.3", "fully-evolved builds keep offering OVERCHARGE cards (+ fusion offers) (%d oc, %d fuse)" % [oc_cards, fuse_cards])
    var d0: float = float(run.player._weapon_stats(run.player.weapons[0])["dmg"])
    run._apply_choice({"type": "weapon_oc", "id": "dart"})
    var d1: float = float(run.player._weapon_stats(run.player.weapons[0])["dmg"])
    check(absf(d1 - d0 * 1.08) < 0.01 and int(run.player.weapons[0]["oc"]) == 1, "19.4", "overcharge applies +8%% damage (%.1f -> %.1f)" % [d0, d1])
    run.hazard_t = 9999.0
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features9() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.debug_reset_weapons("gumdrop", 0)
    var w0 = run.player.weapons[0]
    w0["lvl"] = 5
    run.player.passives["trigger"] = int(D.PASSIVES["trigger"]["max"])
    run.player.pending_picks = 1
    run._open_levelup()
    var evi := -1
    for i in run.cur_choices.size():
        if str(run.cur_choices[i].get("type", "")) == "evolve":
            evi = i
    run.pick_choice(evi)
    var frozen_t: float = run.run_time
    await frames(5)
    var held: bool = run.pick_kind == "augment" and run.paused and not run.choosing and absf(run.run_time - frozen_t) < 0.0001
    check(held, "20.1", "evolve pick defers the augment screen and keeps the run frozen (pick=%s paused=%s dt=%.3f)" % [run.pick_kind, str(run.paused), run.run_time - frozen_t])
    run.resolve_pick(0)
    app.overlays.hide_all()
    await frames(4)
    check(run.pick_kind == "" and not run.paused and run.run_time > frozen_t, "20.2", "resolving the deferred pick resumes the run")
    run._start_overdrive()
    run.od_time = 300.0
    await frames(2)
    var m: float = run.od_time / 60.0
    var want: float = run.base_diff * (1.0 + D.OVERDRIVE_RAMP * m + D.OVERDRIVE_RAMP2 * m * m)
    var mult: float = run.diff / run.base_diff
    check(absf(run.diff - want) < 0.02 and mult > 2.9, "20.3", "overdrive difficulty accelerates quadratically (x%.2f at 5 min, was x1.75)" % mult)
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features10() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run()
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.coins = 0
    for k in 12:
        run.debug_spawn("wobble", 90.0 + k * 14.0, 0.0)
    run.cheat_action("kill_all")
    check(run.get("combo") == null and run.get("combo_max") == null and run.coins == 0, "21.1", "combo removed: no streak fields, no combo coin payout (coins %d after 12 kills)" % run.coins)
    run._start_overdrive()
    run.od_time = 300.0
    await frames(2)
    var m: float = run.od_time / 60.0
    var mult: float = run.diff / run.base_diff
    check(mult > 5.0 and absf(mult - (1.0 + D.OVERDRIVE_RAMP * m + D.OVERDRIVE_RAMP2 * m * m)) < 0.02, "21.2", "overdrive ramp v2 is much steeper (x%.2f at 5 min)" % mult)
    var wi: int = run.spawn_enemy("wobble", run.player.x + 60.0, run.player.y, false)
    var want_d: float = 8.0 * (1.0 + 0.35 * (run.diff - 1.0)) * run.edmg_mul * run.od_mul
    check(wi >= 0 and absf(run.edmg[wi] - want_d) < 0.05 and run.edmg[wi] > 60.0, "21.3", "overdrive menace scales enemy damage with the ramp (wobble hit %.1f, ramp x%.2f)" % [run.edmg[wi], run.od_mul])
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features11() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var cov := {}
    for bm in D.BIOME_WEAPONS:
        for wid in D.BIOME_WEAPONS[bm]:
            cov[wid] = true
    var all_cov := true
    for wid in D.WEAPON_ORDER:
        if not cov.has(wid):
            all_cov = false
    check(D.WEAPONS.size() == 32 and all_cov and D.BIOME_WEAPONS.size() == 12 and D.ENEMY_ORDER.size() == 18 and D.BOSSES.size() == 11 and D.STAGES.size() == 31 and D.HAZARDS.has("sky") and D.BIOME_MUSIC.has("sky") and D.HAZARDS.has("castle") and D.HAZARDS.has("candy") and D.HAZARDS.has("moon"), "22.1", "content v6: 32 weapons (96 modes), 12 pools, 18 enemies, 11 bosses, 31 stages, moon + crystal biomes")
    Save.data["stages"]["best"]["mycelium_core"] = {"cleared": true, "best_time": 100.0}
    check(D.ASC_MAX == 15 and D.ASC_TEXT.size() == 15 and Save.asc_max_avail() == 5 and Save.asc_unlocked(), "22.2", "ascension 6-15 exists but is gated behind Sky Citadel / Throne of Shadows (cap %d)" % Save.asc_max_avail())
    for k in 4:
        Save.cycle_asc_pick("clover_park")
    check(Save.asc_pick("clover_park") == 4, "22.3", "ascension picker cycles up to the gated cap (4)")
    Save.data["stages"]["best"]["sky_citadel"] = {"cleared": true, "best_time": 100.0}
    for k in 7:
        Save.cycle_asc_pick("clover_park")
    check(Save.asc_pick("clover_park") == 0 and Save.asc_max_avail() == 10, "22.4", "clearing Sky Citadel unlocks Asc 6-10 and the picker wraps 10 -> 0")
    check(app.screens._asc_desc(10).contains("bosses +25% HP") and app.screens._asc_desc(6).contains("+12% enemy HP"), "22.5", "ascension card text lists the new tiers")
    app.start_run({"asc": 10, "no_boon": true, "stage": "clover_park"})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    check(run.asc == 10 and absf(run.diff - D.ASC_DIFF[10]) < 0.01 and absf(run.ehp_mul - 1.12) < 0.01 and absf(run.hazard_rate_mul - 1.3) < 0.01, "22.6", "asc 10 run applies stacked modifiers (diff x%.2f, hp x%.2f, hazard x%.2f)" % [run.diff, run.ehp_mul, run.hazard_rate_mul])
    run.debug_reset_weapons("gumdrop", 0)
    run.wdmg = {}
    var j: int = run.debug_spawn("wobble", 120.0, 0.0)
    run.damage_enemy(j, 5.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, 0)
    check(absf(float(run.wdmg.get("gumdrop", 0.0)) - 5.0) < 0.01, "22.7", "weapon damage is attributed per weapon (%s)" % str(run.wdmg))
    Save.set_setting("auto_pick", true)
    var up0: int = int(run.player.upgrades_taken)
    run.player.pending_picks = 3
    await frames(4)
    var ap_ok: bool = int(run.player.pending_picks) == 0 and not run.choosing and not run.paused and app.overlays.state() == "" and int(run.player.upgrades_taken) >= up0 + 3
    Save.set_setting("auto_pick", false)
    check(ap_ok, "22.8", "auto-pick consumes 3 pending level-ups without opening the card screen (taken %d)" % (int(run.player.upgrades_taken) - up0))
    run.cheat_action("clear_wave")
    run.player.weapons.clear()
    run.player._on_weapons_changed()
    await frames(48)
    var mi: int = run.spawn_enemy("mama", run.player.x + 170.0, run.player.y + 30.0, false)
    run.eshott[mi] = 0.05
    await frames(18)
    var minis := 0
    for k in run.ecount:
        if str(run.t_ids[run.etype[k]]) == "mini":
            minis += 1
    check(minis >= 2, "22.9", "Mama Slime births minis (%d spawned)" % minis)
    run.cheat_action("clear_wave")
    var bi2: int = run.spawn_enemy("bumper", run.player.x + 240.0, run.player.y, false)
    var bx0: float = run.ex[bi2]
    run.eshott[bi2] = 0.03
    await frames(46)
    var bmoved: float = absf(run.ex[bi2] - bx0)
    check(bi2 >= 0 and run.efuse[bi2] < 0.0 and bmoved > 55.0, "22.10", "Bumper coils, lunges, then recovers (moved %.0f px)" % bmoved)
    run.cheat_action("clear_wave")
    run.boss_roster = ["kite_drake"]
    run.boss_kill_targets = [1]
    run.boss_index = 0
    run.spawn_boss()
    var ok_boss: bool = run.boss_on and str(run.boss_def["name"]) == "Kite Drake"
    run._boss_pattern({"t": "gust", "force": 200.0, "dur": 1.0})
    await frames(3)
    check(ok_boss and run.pull_t > 0.0 and run.pull_v.length() > 150.0, "22.11", "Kite Drake boss: gust pattern yanks the player (%.0f px/s)" % run.pull_v.length())
    app.quit_to_title()
    await frames(2)
    app.start_run({"stage": "cumulus_crossing", "no_boon": true})
    await frames(6)
    var run2 = app.run
    run2.hazard_t = 9999.0
    check(str(run2.stage["biome"]) == "sky" and run2.hazard_kind == "bolt" and run2.weapon_pool.has("kite") and run2.weapon_pool.has("pinwheel") and run2.weapon_pool.has("tea") and int(run2.world.tile_names[0]) == 28, "22.12", "sky stage: bolt hazard, sky weapon pool, tile row 7 (first tile %d)" % int(run2.world.tile_names[0]))
    check(D.ACH_ORDER.size() == 72 and D.ACHIEVEMENTS.has("clear_sky_citadel") and D.ACHIEVEMENTS.has("asc_10") and D.ACH_ORDER.has("asc_10") and D.ACHIEVEMENTS.has("clear_throne_shadows") and D.ACHIEVEMENTS.has("clear_sugar_spire"), "22.13", "72 achievements incl. sky + castle + candy + moon clears + Asc 10")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

## Log 23.x: v0.23.0 batch - fusion, curses, trinkets, sets, boards, export/import, asc 11-15, sandbox, rebinding, castle.
func _t_features12() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.VERSION == "0.40.0" and D.HEROES.size() == 14 and str(D.HEROES[10]["id"]) == "boo" and D.BOSSES.size() == 11 and D.BOSSES.has("phantom_king") and D.STAGES.size() == 31, "23.1", "content v3: Boo (hero 11), Phantom King (boss 8), stages 20-22 (v0.40.0)")
    check(D.HAZARDS.has("castle") and D.BIOME_MUSIC.has("castle") and D.BIOME_WEAPONS.has("castle") and str(D.STAGES[21]["biome"]) == "castle" and int(D.STAGES[21]["tile_row"]) == 8 and str(D.STAGES[21]["bosses"][2]) == "phantom_king", "23.2", "castle biome: hazard, music, pool, tile row 8, Phantom King final boss")
    check(Save.stage_requirement("castle_crypt") == "Sky Citadel", "23.3", "Castle Crypt requires clearing Sky Citadel")
    Save.data["stages"]["best"]["mycelium_core"] = {"cleared": true, "best_time": 100.0}
    Save.data["stages"]["best"]["sky_citadel"] = {"cleared": true, "best_time": 100.0}
    check(Save.asc_max_avail() == 10 and Save.stage_unlocked("castle_crypt"), "23.4", "Sky Citadel clear unlocks Castle Crypt + Asc 6-10 (cap %d)" % Save.asc_max_avail())
    Save.data["stages"]["best"]["throne_of_shadows"] = {"cleared": true, "best_time": 100.0}
    check(Save.asc_max_avail() == 15 and Save.asc_pick("clover_park") == 0, "23.5", "Throne of Shadows clear unlocks Asc 11-15 (cap %d)" % Save.asc_max_avail())
    app.start_run({"asc": 15, "no_boon": true, "stage": "clover_park"})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    check(run.no_hearts and absf(run.edr_mul - 0.8) < 0.01 and int(run.player.revives) == 0 and run.curses_taken.size() == 1, "23.6", "asc 15 rules: no hearts, -20% enemy damage taken, no revives, random blood pact")
    run.debug_set_time(250.0)
    await frames(2)
    check(absf(run.espd_mul - run.espd_base * 1.5) < 0.05, "23.7", "asc 15 rule: enemy speed ramps over time (x%.3f)" % (run.espd_mul / maxf(run.espd_base, 0.001)))
    var j0: int = run.debug_spawn("wobble", 300.0, 0.0)
    var hp0: float = run.ehp[j0]
    run.damage_enemy(j0, 100.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    check(absf((hp0 - run.ehp[j0]) - 80.0) < 0.8, "23.8", "asc 12 rule: enemies take 20%% less damage (%.1f dealt)" % (hp0 - run.ehp[j0]))
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    run2.hazard_t = 9999.0
    run2.boss_kill_targets = [9999990, 9999990, 9999990]
    run2.debug_reset_weapons("zap", 1)
    run2.player.add_weapon("bubblepipe", 5)
    run2.player.evolve_weapon("bubblepipe", 1)
    var fused_offered := false
    for c in run2._build_choices():
        if str(c["type"]) == "fuse" and str(c["id"]) == "stormpipe":
            fused_offered = true
    check(fused_offered, "23.9", "two evolved weapons offer a FUSION card (Storm Pipe)")
    run2._apply_choice({"type": "fuse", "id": "stormpipe"})
    var wz = run2._owned_weapon("zap")
    var wb2 = run2._owned_weapon("bubblepipe")
    check(wz != null and wz.has("fuse") and str(wz["fuse"]) == "stormpipe" and wb2 == null and run2.player.weapons.size() == 1, "23.10", "fusion consumes the partner weapon and upgrades the first")
    check(str(run2.player._weapon_kind(wz)) == "chain" and absf(float(run2.player._weapon_stats(wz)["dmg"]) - 30.0) < 0.01, "23.11", "fused weapon fires with fusion kind + stats (%s dmg %.0f)" % [str(run2.player._weapon_kind(wz)), float(run2.player._weapon_stats(wz)["dmg"])])
    check(D.CURSES.size() == 4 and D.CURSE_ORDER.size() == 4, "23.12", "4 blood pacts exist")
    var bhp: float = run2.boon_hp
    run2._apply_curse("glass")
    run2._apply_curse("glass")
    check(run2.curses_taken.size() == 1 and absf(run2.boon_hp - bhp * 0.8) < 0.001, "23.13", "Glass Pact: -20%% max HP, applied once")
    run2._open_gamble()
    var g_open: bool = run2.pick_kind == "gamble"
    run2.resolve_pick(-1)
    check(g_open and run2.pick_kind == "", "23.14", "Gambler's Dice mystery event opens a pick (walk away)")
    run2._open_curse()
    var cname: String = str(run2.pick_ctx.get("curse", ""))
    var c_open: bool = run2.pick_kind == "curse" and cname != "" and not run2.curses_taken.has(cname)
    run2.resolve_pick(-1)
    check(c_open, "23.15", "shrine curse picker offers a fresh random pact (%s)" % cname)
    app.quit_to_title()
    await frames(2)
    check(D.TRINKET_ORDER.size() == 10 and D.TRINKET_PASSIVE.has("clover_chain"), "23.16", "10 trinkets (4 new start-passive ones)")
    Save.data["trinkets"]["unlocked"].append("clover_chain")
    Save.equip_trinket("clover_chain")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run3 = app.run
    check(int(run3.player.passives.get("clover", 0)) == 1, "23.17", "Clover Chain trinket grants Lucky Clover Lv1 at run start")
    app.quit_to_title()
    await frames(2)
    Save.equip_trinket("clover_chain")
    Save.reset_progress()
    for iid in ["armor_4", "amulet_5", "ring_1", "boots_2"]:
        Save.data["items"][iid] = 1
        Save.data["items_eq"][str(D.ITEMS[iid]["slot"])] = iid
    check(Save.item_set_count("slime") == 4 and Save.item_set_procs().has("slime_trail"), "23.18", "Slime set: 4 pieces -> slime_trail proc active")
    Save.data["items_eq"].erase("boots")
    Save.data["items_eq"].erase("ring")
    var ib: Dictionary = Save.item_bonus()
    check(Save.item_set_count("slime") == 2 and ib.has("hp") and float(ib["hp"]) >= 0.10, "23.19", "Slime set: 2 pieces give +10%% HP")
    Save.add_coins(555)
    var txt: String = Save.export_text()
    Save.reset_progress()
    var imp_ok: bool = Save.import_text(txt)
    var imp_bad: bool = Save.import_text("not a save at all")
    check(imp_ok and Save.coins() == 555 and not imp_bad, "23.20", "save export/import round-trips (coins %d)" % Save.coins())
    Save.reset_progress()
    Save.flush_run({"stage": "clover_park", "hero": "pip", "kills": 321, "level": 9, "win": true, "time": 61.0})
    check(int(Save.data["boards"].get("clover_park", {}).get("kills", 0)) == 321 and int(Save.data["hero_boards"].get("pip", {}).get("wins", 0)) == 1, "23.21", "local leaderboards record stage + hero bests")
    app.goto("achievements")
    await frames(2)
    app.screens._set_ach_tab("records")
    await frames(2)
    check(app.screens.ach_tab == "records", "23.22", "Records (leaderboard) tab builds")
    app.screens._set_ach_tab("awards")
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run({"sandbox": true, "no_boon": true, "stage": "clover_park", "starter": "kite", "starter_evo": 2, "chaos": false, "medal": 0, "asc": 0, "mutators": []})
    await frames(6)
    var run4 = app.run
    var wk4 = run4._owned_weapon("kite")
    check(run4.sandbox and wk4 != null and int(wk4["evo"]) == 2, "23.23", "sandbox run: custom starter weapon at evolved tier")
    run4._evolution_cutin("Test Blade", "w_spire", "EVOLVED!")
    await frames(2)
    check(run4.hud.evo_panel != null and run4.hud.evo_panel.visible, "23.24", "evolution cut-in banner shows")
    run4.boss_roster = ["phantom_king"]
    run4.boss_kill_targets = [1]
    run4.boss_index = 0
    run4.spawn_boss()
    check(run4.boss_on and str(run4.boss_def["name"]) == "Phantom King", "23.25", "Phantom King boss spawns")
    app.quit_to_title()
    await frames(2)
    Save.data["stages"]["best"]["sky_citadel"] = {"cleared": true, "best_time": 100.0}
    app.start_run({"stage": "castle_crypt", "no_boon": true, "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run5 = app.run
    check(str(run5.stage["biome"]) == "castle" and run5.hazard_kind == "bolt" and str(run5.hazard_name) == "HAUNT!" and int(run5.world.tile_names[0]) == 32 and run5.weapon_pool.has("moon"), "23.26", "Castle Crypt boots: castle biome, HAUNT! hazard, tile row 8, castle weapon pool")
    app.quit_to_title()
    await frames(2)
    Save.set_setting("keys", {"ult": KEY_Q})
    app.input_setup()
    var kb_ok: bool = app._key_for("ult", KEY_SPACE) == KEY_Q
    Save.set_setting("keys", {})
    app.input_setup()
    check(kb_ok and app._key_for("ult", KEY_SPACE) == KEY_SPACE, "23.27", "key rebinding overrides a default key and resets cleanly")
    app.goto("settings")
    app.screens.open_settings_tab("keys")
    await frames(2)
    check(app.screens.settings_tab == "keys", "23.28", "Settings > Keys tab builds")
    app.screens.open_settings_tab("audio")
    app.goto("stages")
    await frames(4)
    var sc = app.screens._cur_scroll
    var bar_w: float = 99.0
    var swipe_ok := false
    if sc != null:
        bar_w = sc.get_v_scroll_bar().size.x
        app.screens._swipe_state = 1
        app.screens._swipe_idx = -1
        app.screens._swipe_start = Vector2(360.0, 520.0)
        app.screens._swipe_scroll0 = 0
        app.screens._swipe_move(Vector2(360.0, 420.0), false)
        swipe_ok = app.screens._swipe_state == 2 and sc.scroll_vertical >= 95
        app.screens._swipe_state = 0
    check(bar_w <= 0.5 and swipe_ok, "23.29", "press-hold-swipe scrolls menus with the scrollbar hidden (bar %.0f px)" % bar_w)
    app.goto("title")
    Save.reset_progress()

## Log 24.x: v0.24.0 - 4 more fusions, Warden, pet abilities, left-handed, low fx, rotate prompt, achievements.
func _t_features13() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var fcov := {}
    for fid in D.FUSION_ORDER:
        fcov[str(D.FUSIONS[fid]["a"])] = true
        fcov[str(D.FUSIONS[fid]["b"])] = true
    var all_f := true
    for wid in D.WEAPON_ORDER:
        if not fcov.has(wid):
            all_f = false
    check(D.FUSION_ORDER.size() == 20 and all_f and D.ENEMY_ORDER.has("warden") and D.ACH_ORDER.size() == 72 and D.ACHIEVEMENTS.has("fusion_master") and D.ACHIEVEMENTS.has("pact_bearer") and D.ACHIEVEMENTS.has("asc_15") and D.ACHIEVEMENTS.has("sandbox"), "24.1", "20 fusions (every weapon in one), Warden enemy, 72 achievements incl. new-system ones")
    check(Save.defaults()["stats"].has("fusions") and Save.defaults()["stats"].has("pacts_max") and Save.defaults()["stats"].has("sandbox_runs") and Save.defaults()["settings"].has("left_handed") and Save.defaults()["settings"].has("low_fx"), "24.2", "new save keys: fusions/pacts_max/sandbox_runs + left_handed/low_fx settings")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.player.weapons.clear()
    run.player._on_weapons_changed()
    run.cheat_action("clear_wave")
    var wi: int = run.spawn_enemy("warden", run.player.x + 200.0, run.player.y, false)
    var wa: int = run.spawn_enemy("chonk", run.player.x + 260.0, run.player.y, false)
    var wf: int = run.spawn_enemy("chonk", run.player.x + 520.0, run.player.y, false)
    await frames(2)
    var sh_a: bool = run.eshield[wa] > 0.0
    var sh_f: bool = run.eshield[wf] > 0.0
    var sh_w: bool = run.eshield[wi] > 0.0
    var hp_a: float = run.ehp[wa]
    run.damage_enemy(wa, 100.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    var dealt_a: float = hp_a - run.ehp[wa]
    var hp_f: float = run.ehp[wf]
    run.damage_enemy(wf, 100.0, false, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false)
    var dealt_f: float = hp_f - run.ehp[wf]
    check(sh_a and not sh_f and not sh_w and absf(dealt_a - 55.0) < 1.0 and absf(dealt_f - 100.0) < 1.0, "24.3", "Warden barrier: shielded ally takes 55, far foe 100, the Warden itself is unshielded")
    check(D.ENEMIES["warden"]["ai"] == "shielder" and D.PETS["cat"].has("ability") and D.PETS["dragon"].has("ability"), "24.4", "Warden AI + pet ability descriptions are data-driven")
    app.quit_to_title()
    await frames(2)
    Save.data["stages"]["best"]["brick_boulevard"] = {"cleared": true, "best_time": 60.0}
    Save.set_setting("pet", "cat")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(8)
    var run2 = app.run
    run2.hazard_t = 9999.0
    run2.boss_kill_targets = [9999990, 9999990, 9999990]
    run2.cheat_action("clear_wave")
    var k0: int = run2.kcount
    run2.pet_ab_t = 0.05
    await frames(4)
    check(run2.pet_spr != null and run2.kcount > k0, "24.5", "pet ability fires: Coin Cat drops a bonus coin (%d -> %d pickups)" % [k0, run2.kcount])
    Save.set_setting("low_fx", true)
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run3 = app.run
    check(run3.fx.low_fx, "24.6", "Low effects setting reaches the FX layer")
    app.quit_to_title()
    await frames(2)
    Save.set_setting("low_fx", false)
    Save.mobile = true
    Save.set_setting("left_handed", true)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run4 = app.run
    run4.hazard_t = 9999.0
    run4.boss_kill_targets = [9999990, 9999990, 9999990]
    var hud4 = run4.hud
    var mirrored: bool = hud4._left and hud4.joy_base.position.x > 300.0 and hud4.ult_btn.position.x < 100.0
    var tev := InputEventScreenTouch.new()
    tev.index = 0
    tev.pressed = true
    tev.position = Vector2(hud4._W * 0.9, hud4._H * 0.5)
    hud4._unhandled_input(tev)
    var stick_ok: bool = hud4._stick_active
    hud4._stick_active = false
    hud4._reset_stick_ui()
    check(mirrored and stick_ok, "24.7", "left-handed mode mirrors the joystick zone + buttons")
    app.quit_to_title()
    await frames(2)
    Save.mobile = false
    Save.set_setting("left_handed", false)
    app.overlays.show_rotate_prompt()
    var rot_on: bool = app.overlays.state() == "rotate"
    app.overlays.hide_rotate_prompt()
    check(rot_on and app.overlays.state() == "", "24.8", "landscape rotate prompt shows/hides")
    app.goto("heroes")
    await frames(3)
    check(app.screens.content.modulate.a == 1.0 and app.screens.content.position == Vector2.ZERO, "24.9", "screen transitions settle to the final layout (selftest skips the tween)")
    app.goto("title")
    Save.reset_progress()

## Log 25.x: v0.25.0 early-game batch - bounties, unlock pacing, kill chests, daily gift.
func _t_features14() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.hero("bramble")["cost"] == 250 and D.BOUNTY_TEMPLATES.size() == 5 and Save.defaults().has("kill_chest") and Save.defaults().has("daily_gift"), "25.1", "early-game data: cheaper hero #2 (250), 5 bounty templates, new save keys")
    check(not Save.mutators_unlocked() and not Save.chaos_unlocked() and not Save.chaos_on(), "25.2", "pacing gates closed on a fresh save (mutators + chaos locked)")
    Save.mark_stage_cleared("clover_park", 50.0)
    Save.mark_stage_cleared("brick_boulevard", 70.0)
    check(Save.mutators_unlocked() and not Save.chaos_unlocked(), "25.3", "clearing Brick Boulevard unlocks mutators only")
    Save.mark_stage_cleared("sunny_dunes", 80.0)
    Save.set_chaos(true)
    check(Save.chaos_unlocked() and Save.chaos_on(), "25.4", "clearing Sunny Dunes unlocks Chaos (toggles on)")
    Save.set_chaos(false)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    check(run.bounties.size() == 2 and int(run.bounties[0]["target"]) > 0 and not bool(run.bounties[0]["done"]), "25.5", "run rolls 2 bounties (%s)" % str(run.bounties[0]["text"]))
    run.bounties = [{"id": "kills", "text": "Pop 60 enemies", "target": 60, "progress": 0, "done": false, "reward": 40}]
    run.kills = 70
    var c0: int = run.coins
    run._update_bounties()
    check(bool(run.bounties[0]["done"]) and run.coins == c0 + 40 and int(run.bounties[0]["progress"]) == 60, "25.6", "completing a bounty pays its run-coin reward (+%d)" % (run.coins - c0))
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    Save.data["stats"]["kills"] = 1000
    Save.data["kill_chest"]["claimed"] = 1
    var kc0: int = Save.coins()
    var kcs: Array = Save.check_kill_chests()
    check(kcs.size() == 1 and Save.coins() == kc0 + 100 and int(Save.data["kill_chest"]["claimed"]) == 2, "25.7", "lifetime-kill milestone chest pays at 1000 kills (+%d)" % (Save.coins() - kc0))
    check(Save.check_kill_chests().is_empty(), "25.8", "kill chests do not double-claim")
    Save.data["stats"]["kills"] = 2000
    Save.data["kill_chest"]["claimed"] = 3
    var kc1: int = Save.coins()
    var kcs2: Array = Save.check_kill_chests()
    check(kcs2.size() == 1 and Save.coins() == kc1 + 200, "25.9", "every 4th kill milestone pays double (+%d)" % (Save.coins() - kc1))
    Save.reset_progress()
    var dg_av: bool = Save.daily_gift_available()
    var dg_c0: int = Save.coins()
    var rw: Dictionary = Save.claim_daily_gift()
    var kind: String = str(rw.get("kind", ""))
    var gave: bool = (kind == "coins" and Save.coins() == dg_c0 + int(rw.get("coins", 0))) or (kind == "trinket" and Save.data["trinkets"]["unlocked"].size() >= 1)
    check(dg_av and gave and int(rw.get("streak", 0)) == 1, "25.10", "daily gift pays once per day (%s)" % kind)
    check(not Save.daily_gift_available() and Save.claim_daily_gift().is_empty(), "25.11", "daily gift cannot be claimed twice on the same day")
    Save.reset_progress()

## Log 26.x: v0.26.0 - platform detection strips mobile-only UI on PC.
func _t_features15() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(not Save.mobile and not Save._detect_mobile(), "26.1", "desktop run detected as PC (no mobile UI)")
    check(D.TUTORIAL_PC.size() == D.TUTORIAL.size() and str(D.TUTORIAL_PC[0]).contains("WASD") and str(D.TUTORIAL[0]) != str(D.TUTORIAL_PC[0]), "26.2", "PC tutorial text variant exists")
    Save.set_setting("left_handed", true)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    var pc_ok: bool = (not run.hud.joy_base.visible) and (not run.hud._left) and str(run.hud.hint_lbl.text).contains("WASD")
    var tev := InputEventScreenTouch.new()
    tev.index = 0
    tev.pressed = true
    tev.position = Vector2(120.0, 900.0)
    run.hud._unhandled_input(tev)
    var no_stick: bool = not run.hud._stick_active
    check(pc_ok and no_stick, "26.3", "PC run: joystick UI hidden, left-handed ignored, touch-drag disabled")
    app.quit_to_title()
    await frames(2)
    Save.mobile = true
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    var mob_ok: bool = run2.hud.joy_base.visible and run2.hud._left and str(run2.hud.hint_lbl.text).contains("drag")
    check(mob_ok, "26.4", "mobile run: joystick UI + left-handed mirror + touch hint active")
    app.quit_to_title()
    await frames(2)
    Save.mobile = false
    Save.set_setting("left_handed", false)
    app.overlays.show_web_start(Callable(), false)
    var ws_ok: bool = app.overlays.state() == "webstart"
    app.overlays.hide_web_start()
    app.overlays.show_tutorial(0, Callable(), true)
    var tut_pc: bool = app.overlays.state() == "tutorial"
    app.overlays.hide_tutorial()
    check(ws_ok and tut_pc, "26.5", "PC text variants of the web start gate + tutorial build cleanly")
    app.goto("title")
    var many := {"win": true, "stage": "clover_park", "hero": "pip", "time": 120.0, "kills": 500, "level": 12, "elites": 3,
        "coins_run": 90, "coins_bonus": 140, "coins_total": 230, "gems": 100, "weapons": 4, "upgrades": 12, "bombs": 1,
        "evolved_count": 1, "chaos": true, "od_time": 30.0, "od_bonus": 10, "clear_time": 118.0, "rush": true, "rush_bonus": 0,
        "medal_tier": 3, "medal_reward": 300, "mutators": ["swarm", "glass"], "wkills": {}, "wdmg": {"gumdrop": 500.0},
        "asc": 3, "asc_reward": 450, "seed": "123456", "boon": "fury", "practice": false, "pet": "",
        "daily_claimed": true, "daily_reward": 400, "weekly_claimed": true, "weekly_reward": 1500,
        "plus_claimed": true, "trial_done": true, "unlocked_stage": "brick_boulevard",
        "new_achievements": ["first_steps"], "kill_chests": ["+100 coins"], "item_drop": {"text": "New: Test"}}
    app.overlays.visible = true
    app.overlays.show_results(many, Callable(), Callable())
    await frames(6)
    var rsc = app.overlays._res_scroll
    var res_ok: bool = rsc != null and rsc.size.y > 300.0 and rsc.get_v_scroll_bar().size.x <= 0.5
    app.overlays._sw_state = 1
    app.overlays._sw_idx = -1
    app.overlays._sw_start = Vector2(360.0, 900.0)
    app.overlays._sw_scroll0 = 0
    app.overlays._sw_move(Vector2(360.0, 800.0), false)
    var scrolled: bool = app.overlays._sw_state == 2 and rsc.scroll_vertical >= 70
    app.overlays._sw_state = 0
    var pinned: bool = rsc != null and rsc.get_parent().get_child(rsc.get_parent().get_child_count() - 1) != rsc
    app.overlays.hide_results()
    app.overlays.visible = false
    check(res_ok and scrolled and pinned, "26.6", "results screen: stats scroll (bar-less) with the action buttons pinned below")
    Save.reset_progress()

func _t_features16() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.QUEST_ORDER.size() == 10 and D.QUESTS.has("q_first_run") and D.QUESTS.has("q_sunny"), "27.1", "quest line: 10 guided one-time quests")
    var c0: int = Save.coins()
    Save.data["stats"]["runs"] = 1
    var qn: Array = Save.check_quests()
    check(Save.data["quests"].has("q_first_run") and qn.size() == 1 and Save.coins() == c0 + 50, "27.2", "quest auto-completes and pays coins (first run +50)")
    var qs5: Vector2 = Save.quest_state("q_lv5")
    var qsd: Vector2 = Save.quest_state("q_first_run")
    check(qs5.x == 0.0 and qs5.y == 5.0 and qsd.x == 1.0 and qsd.y == 1.0, "27.3", "quest progress + done state")
    check(Save.check_quests().is_empty(), "27.4", "quests never pay twice")
    var mid: String = Save.rumble_mutator()
    check(D.MUTATORS.has(mid) and mid == Save.rumble_mutator(), "27.5", "Clover Park Rumble mutator is fixed for today (%s)" % mid)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [mid], "rumble": true, "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    check(run.mut_list.has(mid) and absf(float(run.coin_boost) - 1.25 * (1.0 + float(D.MUTATORS[mid].get("coin", 0.0)))) < 0.01, "27.6", "rumble run: forced mutator + 25%% bonus coins")
    var wpn: String = str(run.player.start_weapon)
    run.cheat_action("complete")
    await frames(6)
    var lst: Dictionary = app.overlays._last_stats
    check(Save.data["weapon_wins"].has(wpn) and str(lst.get("weapon_goal", "")) == str(D.WEAPONS[wpn]["name"]), "27.7", "starter-weapon goal: first win pays +100 and shows on results (%s)" % wpn)
    check(bool(lst.get("new_record_time", false)), "27.8", "first clear flags NEW RECORD TIME on results")
    app.overlays._on_return_pressed()
    await frames(3)
    Save.set_setting("speedrun", true)
    Save.data["stages"]["best"]["clover_park"] = {"cleared": true, "best_time": 60.0}
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    await _run_for(run2, 1.25)
    check(run2.speedrun and absf(float(run2.pb_time) - 60.0) < 0.01, "27.9", "speedrun layer: stage PB loaded into the run")
    check(run2.hud.sp_lbl.visible and str(run2.hud.sp_lbl.text).contains("PB 01:00"), "27.10", "speedrun HUD shows the stage PB + live delta")
    app.quit_to_title()
    await frames(2)
    Save.set_setting("speedrun", false)
    app.overlays.visible = true
    app.overlays.show_results({"win": false, "stage": "clover_park", "hero": "pip", "time": 66.0, "kills": 10, "level": 2, "elites": 0,
        "coins_run": 0, "coins_bonus": 0, "coins_total": 0, "gems": 0, "weapons": 1, "upgrades": 0, "bombs": 0,
        "evolved_count": 0, "chaos": false, "od_time": 0.0, "od_bonus": 0, "clear_time": 0.0, "rush": false, "rush_bonus": 0,
        "medal_tier": 0, "medal_reward": 0, "mutators": [], "wkills": {}, "wdmg": {}, "asc": 0, "asc_reward": 0,
        "seed": "1", "boon": "", "practice": false, "pet": "", "pb_time": 60.0, "new_record_time": false}, Callable(), Callable())
    await frames(4)
    var pbrow_ok: bool = app.overlays.state() == "results" and app.overlays._res_scroll != null
    app.overlays.hide_results()
    app.overlays.visible = false
    check(pbrow_ok, "27.11", "results with a PB row build cleanly")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run3 = app.run
    check(D.RELICS.size() == 16 and D.RELIC_ORDER.size() == 16, "27.12", "relic system: 16 mini-boss relics (12 in v0.28 + 4 in v0.37)")
    var bd0: float = float(run3.boon_dmg)
    run3._apply_relic("whetstone")
    check(absf(float(run3.boon_dmg) - bd0 * 1.10) < 0.0001 and run3.relics_taken.has("whetstone"), "27.13", "relic: Whetstone Shard gives +10%% damage for the run")
    run3._apply_relic("whetstone")
    check(absf(float(run3.boon_dmg) - bd0 * 1.10) < 0.0001, "27.14", "relics never stack twice")
    run3._open_relic_pick()
    var ropts: Array = run3.pick_ctx.get("relics", [])
    check(run3.pick_kind == "relic" and run3.paused and ropts.size() == 3 and not ropts.has("whetstone"), "27.15", "mini-boss death offers a 1-of-3 relic pick from the pool left")
    var r_before: int = run3.relics_taken.size()
    run3.resolve_pick(0)
    check(run3.relics_taken.size() == r_before + 1 and run3.pick_kind == "" and not run3.paused, "27.16", "picking a relic applies it and resumes the run")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    check(D.ITEM_SET_ORDER.size() == 6 and D.ITEM_SETS.has("rookie") and D.ITEM_SETS.has("street") and D.ITEM_SETS.has("garden"), "27.17", "item sets: 6 total (3 new common/rare sets)")
    for iid in ["armor_1", "gloves_1", "boots_1", "belt_1"]:
        Save.data["items"][iid] = 1
        Save.data["items_eq"][str(D.ITEMS[iid]["slot"])] = iid
    check(Save.item_set_count("rookie") == 4 and Save.item_set_procs().has("coin_drop"), "27.18", "Rookie Set 4pc: 15%% of kills drop a bonus coin")
    for iid2 in ["gloves_2", "ring_2", "belt_2", "amulet_1"]:
        Save.data["items"][iid2] = 1
        Save.data["items_eq"][str(D.ITEMS[iid2]["slot"])] = iid2
    var st_ok: bool = Save.item_set_count("street") == 4 and Save.item_set_procs().has("free_reroll")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var rset = app.run
    check(st_ok and int(rset.player.rerolls) == 2, "27.19", "Street Set 4pc: +1 free reroll every run (2 total)")
    app.quit_to_title()
    await frames(2)
    for iid3 in ["armor_2", "amulet_2", "boots_4", "gloves_4"]:
        Save.data["items"][iid3] = 1
        Save.data["items_eq"][str(D.ITEMS[iid3]["slot"])] = iid3
    check(Save.item_set_count("garden") == 4 and Save.item_set_procs().has("gem_nova"), "27.20", "Garden Set 4pc: rainbow gems burst for 50 damage")
    app.goto("stages")
    await frames(3)
    app.screens.ensure_focus()
    var fo = app.get_viewport().gui_get_focus_owner()
    check(fo != null and app.screens.is_ancestor_of(fo), "27.21", "gamepad focus: ensure_focus lands the focus ring on a screen button")
    app._on_joy_button(JOY_BUTTON_B)
    await frames(3)
    check(app.screens.cur == "title", "27.22", "gamepad B backs out of a menu to the title")
    app.goto("chests")
    await frames(2)
    app.screens._chest_pop("wood")
    check(app.screens.cur == "chests", "27.23", "chest opening animation hook is callable + safe")
    Save.reset_progress()
    check(D.STAGES.size() == 31 and D.BOSSES.size() == 11 and D.HAZARDS.has("candy") and D.BIOME_MUSIC.has("candy") and D.BIOME_WEAPONS.has("candy") and str(D.STAGES[24]["id"]) == "sugar_spire" and str(D.STAGES[24]["bosses"][2]) == "cupcake_colossus", "27.24", "candy biome: stages 23-25 + boss 9 Cupcake Colossus")
    check(Sp.cell_index("bosses", "cupcake") == 8 and Sp.cell_region("bosses", 8).size == Vector2(384.0, 384.0) and Sp.cell_index("tiles", "candy_a") == 36 and Sp.cell_region("tiles", 36).size == Vector2(256.0, 256.0) and Sp.cell_index("props", "lollipop") == 40, "27.25", "candy art: boss col 8, tile row 9, 4 candy props")
    check(D.ACH_ORDER.size() == 72 and D.ACHIEVEMENTS.has("clear_sugar_spire") and D.ACHIEVEMENTS.has("clear_gumdrop_gulch"), "27.26", "72 achievements incl. 3 candy stage clears")
    var lock_ok: bool = Save.stage_requirement("gumdrop_gulch") == "Throne of Shadows" and not Save.stage_unlocked("gumdrop_gulch")
    Save.data["stages"]["best"]["throne_of_shadows"] = {"cleared": true, "best_time": 100.0}
    check(lock_ok and Save.stage_unlocked("gumdrop_gulch") and Save.stage_requirement("gumdrop_gulch") == "", "27.27", "Gumdrop Gulch needs Throne of Shadows, then unlocks")
    app.start_run({"no_boon": true, "stage": "gumdrop_gulch", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run4 = app.run
    check(run4 != null and run4.world.tile_names.size() == 4 and int(run4.world.tile_names[0]) == 36 and str(run4.stage["biome"]) == "candy", "27.28", "Gumdrop Gulch boots on candy tile row 9 (tiles 36-39)")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    check(Save.trinket_level("piggy_bank") == 1, "27.29", "trinket levels default to Lv 1")
    Save.data["trinkets"]["unlocked"].append("piggy_bank")
    Save.data["trinkets"]["unlocked"].append("bubble_wrap")
    Save.equip_trinket("piggy_bank")
    Save.equip_trinket("bubble_wrap")
    Save.data["trinket_lv"]["piggy_bank"] = 2
    Save.data["trinket_lv"]["bubble_wrap"] = 2
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run5 = app.run
    check(absf(float(run5.player.gold_mult) - 1.2) < 0.01, "27.30", "Lv 2 Piggy Bank: +20%% gold")
    check(run5.player.bubble and int(run5.player.bubble_left) == 2, "27.31", "Lv 2 Bubble Wrap: 2 shield charges")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features17() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.RELICS.size() == 16 and D.RELIC_ORDER.size() == 16 and D.RELICS.has("static_coil") and D.RELICS.has("vamp_fangs") and D.RELICS.has("mystic_die"), "28.1", "relics 9 -> 12 (Static Coil / Vamp Fangs / Mystic Die)")
    var r_all: bool = true
    for rid in D.RELIC_ORDER:
        if Sp.cell_index("relics", str(rid)) < 0:
            r_all = false
    check(r_all and Sp.cell_region("relics", 0).size == Vector2(256.0, 256.0), "28.2", "every relic has its own icon in relics.svg")
    var t_all: bool = true
    for t in D.TRINKET_ORDER:
        if Sp.cell_index("trinkets", str(t)) < 0:
            t_all = false
    check(t_all and Sp.cell_index("trinkets", "crown") == 10 and D.TRINKETS.has("crown") and not D.TRINKET_ORDER.has("crown"), "28.3", "every trinket has its own icon; the Crown stays out of chest pools")
    var p_all: bool = true
    for p in D.PET_ORDER:
        if Sp.cell_index("pets", str(p)) < 0:
            p_all = false
    check(p_all and D.PET_ORDER.size() == 8, "28.4", "8 dedicated pet sprites in pets.svg")
    check(D.HEROES.size() == 14 and str(D.HEROES[11]["id"]) == "lumen" and str(D.HEROES[11]["ult"]["mode"]) == "dome" and Sp.cell_index("heroes", "lumen") == 11 and Sp.hero_tex("lumen", 0).region.size == Vector2(192.0, 192.0), "28.5", "hero #12 Lumen: sprite column 12 + dome ultimate")
    app.goto("upgrades")
    await frames(3)
    app.screens.upg_tab = "pets"
    app.screens.show_screen("upgrades")
    await frames(3)
    check(str(app.screens.cur) == "upgrades" and app.screens.upg_tab == "pets", "28.6", "Upgrades > Pets tab builds cleanly")
    Save.data["heroes"]["unlocked"].append("lumen")
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "lumen", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    await _run_for(run, 0.25)
    run.player.ult_charge = float(run.player.ult_max)
    var z0: int = run.zcount
    var ult_ok: bool = run.try_ult()
    check(ult_ok and run.zcount > z0, "28.7", "Lumen's Sanctuary ultimate drops a damaging slow dome")
    run._apply_relic("mystic_die")
    check(int(run.player.rerolls) == 2, "28.8", "Mystic Die relic: +1 level-up reroll")
    run._apply_relic("vamp_fangs")
    check(absf(float(run.player.leech) - 0.02) < 0.0001, "28.9", "Vamp Fangs relic: +2% lifesteal")
    run._apply_relic("static_coil")
    run.relic_coil_t = 0.01
    await frames(3)
    check(run.relics_taken.has("static_coil") and absf(float(run.relic_coil_t) - 10.0) < 1.0, "28.10", "Static Coil relic ticks its zap timer")
    var bd0: float = float(run.boon_dmg)
    run._apply_relic("whetstone", 2.0)
    check(absf(float(run.boon_dmg) - bd0 * 1.20) < 0.0001, "28.11", "Greater relic (x2) doubles the effect (+10% -> +20%)")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    var mid: String = Save.rumble_mutator()
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [mid], "rumble": true, "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    run2.cheat_action("complete")
    await frames(6)
    var lst: Dictionary = app.overlays._last_stats
    check(int(Save.data["stats"]["rumble_wins"]) == 1 and Save.rumble_wins() == 1 and Save.rumble_best_today() > 0.0, "28.12", "Rumble records: win counted + best time stored for today")
    check(bool(lst.get("rumble_record", false)) and str(lst.get("build", "")) != "", "28.13", "results carry the rumble record line + final build recap")
    app.overlays._on_return_pressed()
    await frames(3)
    Save.reset_progress()
    check(D.ACH_ORDER.size() == 72 and D.ACHIEVEMENTS.has("quest_master") and D.ACHIEVEMENTS.has("crown_jewel") and D.ACHIEVEMENTS.has("reliquary") and D.ACHIEVEMENTS.has("trinket_master") and D.ACHIEVEMENTS.has("rumble_regular") and D.ACHIEVEMENTS.has("starter_collector"), "28.14", "6 new system achievements (72 total)")
    Save.data["quests"] = D.QUEST_ORDER.duplicate()
    Save.data["stats"]["relics_max"] = 4
    Save.data["stats"]["trinket_lv_max"] = 3
    Save.data["stats"]["rumble_wins"] = 5
    for wid in ["gumdrop", "petal", "zap", "quake", "snowcone", "moon", "bee", "top"]:
        Save.data["weapon_wins"][wid] = true
    Save.data["trinkets"]["unlocked"].append("crown")
    Save.data["trinkets"]["equipped"].append("crown")
    var got: Array = Save.check_achievements()
    var all_new: bool = got.has("quest_master") and got.has("reliquary") and got.has("trinket_master") and got.has("rumble_regular") and got.has("starter_collector") and got.has("crown_jewel")
    check(all_new, "28.15", "system achievements unlock from quests / relics / trinket Lv3 / rumble / starters / crown")
    Save.reset_progress()
    Save.data["stages"]["best"]["throne_of_shadows"] = {"cleared": true, "best_time": 100.0}
    Save.data["stages"]["best"]["gumdrop_gulch"] = {"cleared": true, "best_time": 100.0}
    Save.data["stages"]["best"]["licorice_labyrinth"] = {"cleared": true, "best_time": 100.0}
    app.start_run({"no_boon": true, "stage": "sugar_spire", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run3 = app.run
    run3.cheat_action("complete")
    await frames(6)
    check(app.overlays.state() == "ending", "28.16", "clearing Sugar Spire plays the special ending scene")
    check(bool(Save.data["ending"]) and Save.trinket_unlocked("crown"), "28.17", "ending unlocks the Sugarpocalypse Crown + sets the ending flag")
    app.overlays._on_ending_continue()
    await frames(4)
    check(app.overlays.state() == "results" and bool(app.overlays._last_stats.get("crown_unlocked", false)), "28.18", "ending CONTINUE leads to results (with the crown banner)")
    app.overlays._on_return_pressed()
    await frames(3)
    Save.equip_trinket("crown")
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "pip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run4 = app.run
    check(absf(float(run4.player.dmg_mult) - 1.5) < 0.01 and absf(float(run4.player.max_hp) - 140.0) < 0.01 and absf(float(run4.player.crit) - 0.15) < 0.001, "28.19", "Crown: +50%% dmg, +40%% HP, +10%% crit on top of base stats")
    check(int(run4.player.rerolls) == 3 and int(run4.player.revives) == 3 and absf(float(run4.player.gold_mult) - 1.25) < 0.01, "28.20", "Crown: +2 rerolls, +2 revives, +25%% coins")
    app.quit_to_title()
    await frames(2)
    Save.add_coins(500)
    Save.set_setting("music", 0.5)
    Save.reset_career()
    check(Save.coins() == 0 and Save.trinket_unlocked("crown") and bool(Save.data["ending"]) and absf(float(Save.setting("music", 0.8)) - 0.5) < 0.01 and int(Save.data["stats"]["kills"]) == 0, "28.21", "Reset Career wipes progress but keeps settings + Crown + ending")
    Save.reset_progress()
    check(not Save.trinket_unlocked("crown") and not bool(Save.data["ending"]) and Save.coins() == 0, "28.22", "Reset ALL wipes everything including the Crown")

func _t_features18() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    Save.save_now()
    var raw := FileAccess.get_file_as_string(Save.path)
    check(raw.begins_with("{") and not raw.contains("\n"), "29.1", "save file is compact single-line JSON (faster autosave)")
    Save.touch()
    check(float(Save._save_t) >= 1.0, "29.2", "touch() coalesces autosaves (1.5s delay)")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    for s in run.fx._p_spr:
        s.visible = false
    run.fx.budget = 0.4
    run.fx.burst(100.0, 100.0, Color.WHITE, 10)
    var n_low := 0
    for s in run.fx._p_spr:
        if s.visible:
            n_low += 1
    for s in run.fx._p_spr:
        s.visible = false
    run.fx.budget = 1.0
    run.fx.burst(100.0, 100.0, Color.WHITE, 10)
    var n_hi := 0
    for s in run.fx._p_spr:
        if s.visible:
            n_hi += 1
    check(n_low <= 4 and n_hi == 10, "29.3", "adaptive FX budget scales particle bursts (big hordes stay smooth)")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features19() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    # --- easy modding
    var dpath := "user://mods/selftestmod"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dpath))
    var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><circle cx="32" cy="32" r="28" fill="#ff6fae"/></svg>'
    var mj := '{"id":"selftest_mod","name":"Selftest Mod","heroes":[{"id":"blip","name":"Blip","weapon":"gumdrop","cost":0}],"enemies":[{"id":"blob","name":"Blob"}],"bosses":[{"id":"big","name":"Big Blip","hp":5000}]}'
    var f1 := FileAccess.open(dpath + "/mod.json", FileAccess.WRITE)
    f1.store_string(mj)
    f1.close()
    var f2 := FileAccess.open(dpath + "/icon.svg", FileAccess.WRITE)
    f2.store_string(svg)
    f2.close()
    var Mods = preload("res://scripts/mods.gd")
    var res: Dictionary = Mods.load_all()
    check(int(res["heroes"]) >= 1 and int(res["enemies"]) >= 1 and int(res["bosses"]) >= 1, "30.1", "mod loader reads user://mods JSON + icon (%s)" % str(res))
    check(D.HEROES.size() == 15 and str(D.HEROES[14]["id"]) == "mod_blip" and D.ENEMIES.has("mod_blob") and D.BOSSES.has("mod_big") and D.MOD_ENEMY_MIX.has("mod_blob") and D.MOD_BOSS_MIX.has("mod_big"), "30.2", "modded hero/enemy/boss join the data tables")
    check(Sp.mod_tex.has("heroes:mod_blip") and Sp.mod_tex.has("monsters:mod_blob") and Sp.mod_tex.has("bosses:mod_big") and Sp.tex("heroes", "mod_blip") != null and Sp.hero_tex("mod_blip", 0) != null, "30.3", "mod icons become sprites (tex + hero_tex hooks)")
    Save.data["heroes"]["unlocked"].append("mod_blip")
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "mod_blip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    check(run != null and str(run.hero["id"]) == "mod_blip" and run.player != null, "30.4", "a modded hero is playable")
    app.quit_to_title()
    await frames(2)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(dpath + "/mod.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(dpath + "/icon.svg"))
    D.HEROES.pop_back()
    D.ENEMIES.erase("mod_blob")
    D.ENEMY_ORDER.erase("mod_blob")
    D.ENEMY_DESC.erase("mod_blob")
    D.MOD_ENEMY_MIX.erase("mod_blob")
    D.BOSSES.erase("mod_big")
    D.BOSS_ORDER.erase("mod_big")
    D.BOSS_DESC.erase("mod_big")
    D.MOD_BOSS_MIX.erase("mod_big")
    # --- relic synergies + reroll
    Save.reset_progress()
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    run2._apply_relic("static_coil")
    run2._apply_relic("crit_lens")
    check(run2.synergies_done.has("stormcrown") and absf(float(run2.relic_aspd) - 1.15) < 0.001, "30.5", "relic synergy: Static Coil + Crit Lens -> Storm Crown (+15% attack speed)")
    run2._open_relic_pick()
    var rridx: int = int(run2.pick_ctx.get("reroll_idx", -1))
    check(run2.pick_kind == "relic" and rridx >= 0, "30.6", "relic pick offers a one-per-run reroll card")
    run2.resolve_pick(rridx)
    check(run2.pick_kind == "relic" and int(run2.relic_rerolls) == 0, "30.7", "reroll re-opens the relic pick and is consumed")
    run2.resolve_pick(0)
    app.quit_to_title()
    await frames(2)
    # --- NG+
    Save.reset_progress()
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0, "ng": true})
    await frames(6)
    var run3 = app.run
    check(run3.ng and absf(float(run3.diff) - 1.8) < 0.02 and absf(float(run3.coin_boost) - 1.5) < 0.01, "30.8", "NG+ run: x1.8 difficulty, x1.5 coins")
    app.quit_to_title()
    await frames(2)
    # --- turtle pet, weekly quests, share code, profiles, stars
    Save.reset_progress()
    Save.data["stages"]["best"]["sugar_spire"] = {"cleared": true, "best_time": 60.0}
    check(Save.pet_unlocked("turtle") and D.PET_ORDER.size() == 8 and Sp.cell_index("pets", "turtle") == 6, "30.9", "pet #7 Tiny Turtle unlocks at the ending")
    Save.ensure_wquests()
    var wl: Array = Save.data["wquests"]["list"]
    check(wl.size() == 3, "30.10", "Weekly Quest Board rolls 3 quests")
    wl[0]["progress"] = wl[0]["target"]
    var c0: int = Save.coins()
    check(Save.claim_wquest(0) and Save.coins() == c0 + int(wl[0]["reward"]) and not Save.claim_wquest(0), "30.11", "weekly quest claim pays exactly once")
    Save.add_coins(123)
    var cv: int = Save.coins()
    var code: String = Save.share_code()
    Save.reset_progress()
    check(code.begins_with("HIO1:") and code.length() < 4000 and Save.import_share(code) and Save.coins() == cv, "30.12", "share code round-trip (compressed HIO1:)")
    check(not Save.set_slot(1) and Save.slot == 0, "30.13", "save profiles are disabled inside selftests (no path switch)")
    check(D.ITEM_STAR_MAX == 4 and D.ITEM_STAR_COST.size() == 4, "30.14", "item awakening supports 4 stars")
    # --- speedrun mode
    Save.reset_progress()
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "speed": true, "asc": 0, "medal": 0})
    await frames(6)
    var run4 = app.run
    check(run4.speed_mode and run4.speedrun, "30.15", "speedrun mode forces the timer on")
    run4.cheat_action("complete")
    await frames(6)
    var lst: Dictionary = app.overlays._last_stats
    check(bool(lst.get("speed_mode", false)) and Save.speedrun_best() > 0.0, "30.16", "speedrun win stores the PB + results carry speed_mode")
    app.overlays._on_return_pressed()
    await frames(3)
    # --- overdrive score tiers pay out in flush_run
    var rsf := {"win": false, "stage": "clover_park", "hero": "pip", "time": 60.0, "kills": 10, "level": 2, "elites": 0,
        "coins_run": 0, "coins_bonus": 0, "coins_total": 0, "gems": 0, "weapons": 1, "upgrades": 0, "bombs": 0,
        "evolved_count": 0, "chaos": false, "od_time": 0.0, "od_bonus": 0, "clear_time": 0.0, "rush": false, "rush_bonus": 0,
        "medal_tier": 0, "medal_reward": 0, "mutators": [], "wkills": {}, "wdmg": {}, "asc": 0, "seed": "1", "boon": "",
        "practice": false, "pet": "", "endless_score": 13000}
    var c1: int = Save.coins()
    Save.flush_run(rsf)
    check(int(rsf.get("od_tier", 0)) == 2 and Save.coins() >= c1 + 2 * D.OD_TIER_PAY, "30.17", "overdrive score tiers pay out in flush_run (tier 2)")
    Save.reset_progress()

func _t_features20() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.WEAPONS.size() == 32 and D.HEROES.size() == 14 and D.STAGES.size() == 31 and D.ENEMIES.size() == 18 and D.BOSSES.size() == 11 and D.FUSION_ORDER.size() == 20 and D.ACH_ORDER.size() == 72 and D.BIOME_WEAPONS.size() == 12, "31.1", "content pack: 32 weapons, 14 heroes, 31 stages, 18 enemies, 11 bosses, 20 fusions, 72 achievements, 12 biomes")
    var wok := true
    for wid in ["boomer", "flail", "totem", "prism"]:
        if not D.WEAPONS.has(wid) or Sp.SHEETS["icons"]["names"].find(str(D.WEAPONS[wid]["icon"])) < 0:
            wok = false
    check(wok and str(D.WEAPONS["prism"]["kind"]) == "lob" and str(D.WEAPONS["boomer"]["kind"]) == "boomerang" and str(D.WEAPONS["flail"]["kind"]) == "orbit" and str(D.WEAPONS["totem"]["kind"]) == "spray", "31.2", "weapons 25-28 (Boomerang / Spike Flail / Spirit Totem / Prism Wand) + icons")
    check(D.FUSIONS.has("flailstorm") and D.FUSIONS.has("spiritguide") and D.FUSIONS.has("prismwheel") and D.FUSIONS.has("totemquake") and D.BOSSES.has("star_devourer") and str(D.BOSSES["star_devourer"]["cell"]) == "star_devourer", "31.3", "4 new fusions + boss #10 Star Devourer")
    check(str(D.STAGES[25]["id"]) == "crater_cove" and str(D.STAGES[26]["id"]) == "starfield_ridge" and str(D.STAGES[27]["id"]) == "eclipse_core" and str(D.STAGES[27]["biome"]) == "moon" and int(D.STAGES[27]["tile_row"]) == 10 and str(D.STAGES[27]["bosses"][2]) == "star_devourer", "31.4", "moon biome + stages 26-28 (Crater Cove / Starfield Ridge / Eclipse Core)")
    check(D.HAZARDS.has("moon") and D.BIOME_MUSIC.has("moon") and D.BIOME_WEAPONS.has("moon") and Sp.cell_index("tiles", "moon_a") == 40 and Sp.cell_index("props", "moon_rock") == 44 and Sp.cell_index("monsters", "ghoul") == 14 and Sp.cell_index("monsters", "spark") == 15 and Sp.cell_index("bosses", "star_devourer") == 9 and Sp.cell_index("heroes", "astra") == 12 and Sp.cell_index("heroes", "quartz") == 13, "31.5", "moon art + new sprite cells registered (tiles/props/monsters/boss/heroes)")
    check(D.ACHIEVEMENTS.has("clear_crater_cove") and D.ACHIEVEMENTS.has("clear_starfield_ridge") and D.ACHIEVEMENTS.has("clear_eclipse_core"), "31.6", "3 new moon-stage achievements (65 total)")
    Save.data["stages"]["best"]["sugar_spire"] = {"cleared": true, "best_time": 100.0}
    check(Save.stage_unlocked("crater_cove") and Save.stage_requirement("eclipse_core") == "Starfield Ridge", "31.7", "Sugar Spire clear unlocks Crater Cove, then the moon chain")
    Save.data["heroes"]["unlocked"].append("astra")
    Save.data["heroes"]["unlocked"].append("quartz")
    app.start_run({"no_boon": true, "stage": "crater_cove", "hero": "astra", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    check(run != null and str(run.hero["id"]) == "astra" and int(run.world.tile_names[0]) == 40, "31.8", "Crater Cove boots on moon tiles (40-43) with hero 13 Astra")
    await _run_for(run, 0.25)
    run.player.ult_charge = float(run.player.ult_max)
    var z0: int = run.zcount
    var u1: bool = run.try_ult()
    check(u1 and run.zcount > z0, "31.9", "Astra's Meteor Rain ultimate drops meteor zones")
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "quartz", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run2 = app.run
    check(run2 != null and str(run2.hero["id"]) == "quartz" and run2.player.weapons.size() >= 1 and str(run2.player.weapons[0]["id"]) == "prism", "31.10", "hero 14 Quartz starts with the new Prism Wand")
    await _run_for(run2, 0.25)
    run2.player.ult_charge = float(run2.player.ult_max)
    var u2: bool = run2.try_ult()
    check(u2, "31.11", "Quartz's cross-beam ultimate fires")
    app.quit_to_title()
    await frames(2)
    app.goto("items")
    await frames(3)
    check(str(app.screens.cur) == "items", "31.12", "Items screen builds with the equipped-compare hint")
    Save.reset_progress()

func _t_features21() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.TITLES.size() == 8 and str(D.TITLES[0]["id"]) == "sweet" and Save.title_text() == "", "32.1", "Trophy Room: 8 selectable titles defined, none equipped by default")
    Save.data["achievements"]["crown_jewel"] = {"t": 1}
    var ok_set: bool = Save.set_title("crown")
    var bad_set: bool = Save.set_title("sweet")
    check(ok_set and Save.title_text() == "Crown Jewel" and not bad_set and Save.title_text() == "Crown Jewel", "32.2", "titles: earned ones can be set, locked ones are rejected")
    app.goto("achievements")
    await frames(2)
    app.screens.ach_tab = "trophies"
    app.screens.show_screen("achievements")
    await frames(3)
    check(app.screens.cur == "achievements" and app.screens.ach_tab == "trophies", "32.3", "Trophies tab builds (trophy room + title picker)")
    app.goto("title")
    await frames(2)
    check(app.screens.cur == "title", "32.4", "title screen builds with an equipped title")
    check(Save.set_title("") and Save.title_text() == "", "32.5", "titles can be removed again")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    Save.set_setting("shake", 0.5)
    run.world.shake(10.0)
    var half_ok: bool = absf(float(run.world.shake_amt) - 5.0) < 0.01
    run.world.shake_amt = 0.0
    Save.set_setting("shake", 0.0)
    run.world.shake(10.0)
    check(half_ok and float(run.world.shake_amt) == 0.0, "32.6", "Screen Shake HALF scales amplitude, OFF disables it")
    Save.set_setting("shake", 1.0)
    app.quit_to_title()
    await frames(2)
    Save.set_setting("render_scale", 0.75)
    app.apply_render_scale()
    var rs_ok: bool = absf(float(app.get_window().content_scale_factor) - 0.75) < 0.001
    Save.set_setting("render_scale", 1.0)
    app.apply_render_scale()
    check(rs_ok and absf(float(app.get_window().content_scale_factor) - 1.0) < 0.001, "32.7", "Render Scale setting drives the window content scale factor")
    Save.set_setting("text_scale", 1.15)
    app.apply_text_scale()
    var tsz: int = int(UiL.label("x", 20, Color.WHITE, 0).label_settings.font_size)
    Save.set_setting("text_scale", 1.0)
    app.apply_text_scale()
    check(tsz == 23, "32.8", "Text Size Large scales label fonts (20 -> 23 at 115%%)")
    Save.reset_progress()

func _t_features22() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(Updater.ver_gt("0.32.0", "0.31.0") and Updater.ver_gt("v1.0.0", "0.99.99") and not Updater.ver_gt("0.31.0", "0.31.0") and not Updater.ver_gt("0.9.9", "0.10.0"), "33.1", "updater: semver compare (v-prefix ok, 0.9.9 < 0.10.0)")
    var rel := {"tag_name": "v9.9.9", "assets": [
        {"name": "HordeIO-v9.9.9-windows.zip", "browser_download_url": "https://x/win.zip", "digest": "sha256:abc"},
        {"name": "HordeIO-v9.9.9-linux.zip", "browser_download_url": "https://x/lin.zip", "digest": "sha256:def"}]}
    var pw: Dictionary = Updater.parse_release(rel, "0.31.0", "Windows")
    var pl: Dictionary = Updater.parse_release(rel, "0.31.0", "Linux")
    var psame: Dictionary = Updater.parse_release(rel, "9.9.9", "Windows")
    check(str(pw.get("url", "")) == "https://x/win.zip" and str(pw.get("digest", "")) == "sha256:abc" and str(pl.get("url", "")) == "https://x/lin.zip" and psame.is_empty(), "33.2", "updater: release parsing picks the right OS asset, newer-only")
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://selftest_upd"))
    var zp := "user://selftest_upd/test.zip"
    var pk := ZIPPacker.new()
    pk.open(zp)
    pk.start_file("HordeIO.exe")
    pk.write_file("EXEBYTES".to_utf8_buffer())
    pk.close_file()
    pk.start_file("HordeIO.pck")
    pk.write_file("PCKBYTES".to_utf8_buffer())
    pk.close_file()
    pk.start_file("mods/readme.txt")
    pk.write_file("x".to_utf8_buffer())
    pk.close_file()
    pk.close()
    var okx: bool = Updater.extract_stage(ProjectSettings.globalize_path(zp), "user://selftest_upd/stage", "HordeIO.exe")
    var exb := FileAccess.get_file_as_string("user://selftest_upd/stage/HordeIO.exe")
    var pckb := FileAccess.get_file_as_string("user://selftest_upd/stage/HordeIO.pck")
    check(okx and exb == "EXEBYTES" and pckb == "PCKBYTES", "33.3", "updater: extracts exe + pck from the release zip (other entries ignored)")
    var wscr: String = Updater.win_script("C:/Game/HordeIO.exe", "C:/Users/x/AppData/update/stage", "HordeIO.exe")
    var lscr: String = Updater.lin_script("/home/x/game", "/home/x/.local/update/stage", "HordeIO.x86_64")
    check(wscr.contains("tasklist") and wscr.contains("copy /Y") and wscr.contains("HordeIO.pck") and wscr.contains("start") and lscr.contains("pgrep") and lscr.contains("chmod +x") and lscr.contains("rm -f"), "33.4", "updater: swap scripts generated (wait for exit, copy exe+pck, relaunch)")
    check(not Updater.can_self_update(), "33.5", "updater: self-update disabled in the editor/selftest build")
    Updater.available = {"version": "9.9.9", "url": "https://x/win.zip", "digest": ""}
    app.goto("title")
    await frames(3)
    check(app.screens.cur == "title", "33.6", "title screen builds with the UPDATE button when a newer release exists")
    var found_u := false
    var found_f := false
    var stack: Array = [app.screens.content]
    while not stack.is_empty():
        var nd: Node = stack.pop_back()
        if nd is Button:
            if str(nd.text).begins_with("UPDATE v"):
                found_u = true
            if str(nd.text) == "FULLSCREEN":
                found_f = true
        for c in nd.get_children():
            stack.append(c)
    check(found_u and not found_f, "33.10", "title: UPDATE button present and FULLSCREEN hidden on desktop (no overlap)")
    Updater.available = {}
    app.goto("settings")
    await frames(3)
    check(app.screens.cur == "settings", "33.7", "settings screen (with Check for Updates) builds")
    var ok_dims := true
    var ok_rows := true
    var re := RegEx.new()
    re.compile("width=\"(\\d+)\" height=\"(\\d+)\"")
    for sid in Sp.SHEETS:
        var sh: Dictionary = Sp.SHEETS[sid]
        var cols := int(sh["cols"])
        var rws := int(sh["rows"])
        var txt := FileAccess.get_file_as_string(str(sh["path"]))
        if txt != "":
            var mm := re.search(txt.substr(0, 300))
            if mm == null or int(mm.get_string(1)) % cols != 0 or int(mm.get_string(2)) % rws != 0:
                ok_dims = false
        if sid != "heroes":
            var need := int(ceil(float(sh["names"].size()) / float(cols)))
            if rws != need:
                ok_rows = false
    check(ok_dims, "33.8", "sprite sheets: svg width/height divide cleanly into the cols x rows grid")
    check(ok_rows, "33.9", "sprite sheets: rows match the name list (icons = 11 rows, 88 cells)")
    Save.reset_progress()

func _t_features23() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var Mods = preload("res://scripts/mods.gd")
    var dpath := "user://mods/selftestmod2"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dpath))
    var badpath := "user://mods/selftestbad"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(badpath))
    var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><circle cx="32" cy="32" r="28" fill="#ffd23f"/></svg>'
    var mj := '{"id":"selftest_mod2","name":"Selftest Mod 2",'
    mj += '"weapons":[{"id":"sparkler","name":"Selftest Sparkler","kind":"proj","base":{"dmg":15,"cd":0.5,"count":1,"speed":650,"range":500,"pierce":0,"size":0.55,"cell":"gem_blue"},"per":{"dmg":3}}],'
    mj += '"trinkets":[{"id":"star","name":"Selftest Star","text":"+10% damage","mods":{"dmg":0.10}}],'
    mj += '"heroes":[{"id":"blip2","name":"Blip II","weapon":"sparkler","cost":0}],'
    mj += '"bosses":[{"id":"big2","name":"Big II","hp":5000}],'
    mj += '"stages":[{"id":"testmeadow","name":"Test Meadow","biome":"grass","diff":1.2,"bosses":["big2"],"desc":"A modded stage."},'
    mj += '{"id":"lockmeadow","name":"Lock Meadow","biome":"grass","diff":1.3,"unlock_after":"clover_park","bosses":["king_wobble"]}]}'
    var f1 := FileAccess.open(dpath + "/mod.json", FileAccess.WRITE)
    f1.store_string(mj)
    f1.close()
    var f2 := FileAccess.open(dpath + "/icon.svg", FileAccess.WRITE)
    f2.store_string(svg)
    f2.close()
    var f3 := FileAccess.open(badpath + "/mod.json", FileAccess.WRITE)
    f3.store_string("{ this is not json")
    f3.close()
    var res: Dictionary = Mods.load_all()
    check(int(res["weapons"]) >= 1 and int(res["trinkets"]) >= 1 and int(res["stages"]) >= 2, "34.1", "mod loader reads weapons + trinkets + stages from mod.json (%s)" % str(res))
    check(Mods.ERRORS.size() == 1 and Mods.MOD_INFO.size() == 1 and int(Mods.MOD_INFO[0]["weapons"]) == 1 and int(Mods.MOD_INFO[0]["stages"]) == 2, "34.2", "mods manager info + broken JSON reported as an error, not a crash")
    check(D.WEAPONS.has("mod_sparkler") and D.WEAPON_ORDER.has("mod_sparkler") and D.MOD_WEAPON_POOL.has("mod_sparkler") and str(D.WEAPONS["mod_sparkler"]["kind"]) == "proj" and float(D.weapon_stats("mod_sparkler", 3)["dmg"]) > 15.0 and Sp.mod_tex.has("icons:mod_sparkler"), "34.3", "modded weapon joins D.WEAPONS with stats growth + icon")
    check(str(D.HEROES[D.HEROES.size() - 1]["weapon"]) == "mod_sparkler", "34.4", "a modded hero can start with a modded weapon")
    check(D.TRINKETS.has("mod_star") and D.TRINKET_ORDER.has("mod_star") and D.TRINKET_MODS.has("mod_star") and Save.trinket_unlocked("mod_star") and Sp.mod_tex.has("trinkets:mod_star"), "34.5", "modded trinket is auto-unlocked and carries stat mods")
    check(str(D.STAGES[D.STAGES.size() - 2]["id"]) == "mod_testmeadow" and Save.stage_unlocked("mod_testmeadow") and not Save.stage_unlocked("mod_lockmeadow") and Save.stage_requirement("mod_lockmeadow") == "Clover Park", "34.6", "modded stages: default unlocked, unlock_after respected")
    Save.data["heroes"]["unlocked"].append("mod_blip2")
    app.start_run({"no_boon": true, "stage": "mod_testmeadow", "hero": "mod_blip2", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    var wpn_ok := false
    if run != null and run.player != null:
        for w in run.player.weapons:
            if str(w["id"]) == "mod_sparkler":
                wpn_ok = true
        run.player._update_weapons(0.1)
    check(run != null and str(run.stage["id"]) == "mod_testmeadow" and wpn_ok, "34.7", "modded stage + hero + weapon run starts and the weapon ticks")
    var no_evo := true
    if run != null and run.player != null:
        for w in run.player.weapons:
            if str(w["id"]) == "mod_sparkler":
                w["lvl"] = 5
        for c in run._build_choices():
            if str(c.get("type", "")) == "evolve" and str(c.get("id", "")) == "mod_sparkler":
                no_evo = false
        if run._evo_hint(D.WEAPONS["mod_sparkler"]) != "":
            no_evo = false
    check(no_evo, "34.8", "modded weapon at Lv 5 never offers an evolution and has an empty evo hint")
    var base_dmg := 0.0
    if run != null and run.player != null:
        base_dmg = float(run.player.dmg_mult)
    app.quit_to_title()
    await frames(2)
    Save.data["trinkets"]["equipped"] = ["mod_star"]
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "mod_blip2", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run_t = app.run
    var tdmg := float(run_t.player.dmg_mult) if run_t != null and run_t.player != null else 0.0
    check(base_dmg > 0.0 and absf(tdmg - base_dmg * 1.10) < 0.001, "34.9", "modded trinket stat mods apply to the player (+10%% dmg: %.3f -> %.3f)" % [base_dmg, tdmg])
    app.quit_to_title()
    await frames(2)
    Save.data["trinkets"]["equipped"] = []
    app.screens.open_settings_tab("mods")
    app.goto("settings")
    await frames(3)
    check(app.screens.cur == "settings", "34.10", "settings Mods tab builds (lists mods + errors + open folder)")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(dpath + "/mod.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(dpath + "/icon.svg"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(badpath + "/mod.json"))
    D.WEAPONS.erase("mod_sparkler")
    D.WEAPON_ORDER.erase("mod_sparkler")
    D.MOD_WEAPON_POOL.erase("mod_sparkler")
    D.TRINKETS.erase("mod_star")
    D.TRINKET_ORDER.erase("mod_star")
    D.TRINKET_MODS.erase("mod_star")
    D.TRINKET_PASSIVE.erase("mod_star")
    D.HEROES.pop_back()
    D.BOSSES.erase("mod_big2")
    D.BOSS_ORDER.erase("mod_big2")
    D.BOSS_DESC.erase("mod_big2")
    D.MOD_BOSS_MIX.erase("mod_big2")
    while D.STAGES.size() > 28 and str(D.STAGES[D.STAGES.size() - 1]["id"]).begins_with("mod_"):
        D.STAGES.pop_back()
    Sp.mod_tex.erase("icons:mod_sparkler")
    Sp.mod_tex.erase("trinkets:mod_star")
    Sp.mod_tex.erase("heroes:mod_blip2")
    Sp.mod_tex.erase("bosses:mod_big2")
    var res2: Dictionary = Mods.load_all()
    check(Mods.MOD_INFO.is_empty() and Mods.ERRORS.is_empty() and int(res2["mods"]) == 0, "34.11", "mods list resets after the test mods are removed")
    Save.reset_progress()

func _t_features24() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var Mods = preload("res://scripts/mods.gd")
    var pdir := "user://mods/selftestpack"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pdir))
    var w_svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><rect width="64" height="64" fill="#ff3030"/></svg>'
    var h_svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><rect width="64" height="64" fill="#3050ff"/></svg>'
    var f_svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><circle cx="32" cy="32" r="30" fill="#30c060"/></svg>'
    var im := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    im.fill(Color(0.9, 0.3, 0.7, 1.0))
    im.save_png(ProjectSettings.globalize_path(pdir + "/pic.png"))
    for pair in [["icon.svg", f_svg], ["w.svg", w_svg], ["h.svg", h_svg]]:
        var f := FileAccess.open(pdir + "/" + str(pair[0]), FileAccess.WRITE)
        f.store_string(str(pair[1]))
        f.close()
    var mj := '{"id":"selftest_pack","name":"Selftest Pack","author":"vo1d",'
    mj += '"weapons":[{"id":"sparkl2","name":"Pack Weapon","kind":"proj","icon":"w.svg"}],'
    mj += '"trinkets":[{"id":"star2","name":"Pack Trinket","icon":"pic.png","mods":{"gold":0.05}}],'
    mj += '"heroes":[{"id":"hero2","name":"Pack Hero","icon":"h.svg","weapon":"sparkl2","cost":0}],'
    mj += '"enemies":[{"id":"enemy2","name":"Pack Enemy","icon":"missing.svg"}]}'
    var fj := FileAccess.open(pdir + "/mod.json", FileAccess.WRITE)
    fj.store_string(mj)
    fj.close()
    var res: Dictionary = Mods.load_all()
    check(int(res["weapons"]) >= 1 and int(res["heroes"]) >= 1 and int(res["trinkets"]) >= 1 and Mods.MOD_INFO.size() == 1 and str(Mods.MOD_INFO[0].get("author", "")) == "vo1d", "35.1", "mod author is read into the mods manager info")
    var hb := ""
    for hh in D.HEROES:
        if str(hh["id"]) == "mod_hero2":
            hb = str(hh.get("bio", ""))
    check(hb.contains("Selftest Pack") and hb.contains("vo1d"), "35.2", "default credit text uses mod name + author (%s)" % hb)
    check(Sp.mod_tex.has("icons:mod_sparkl2") and Sp.mod_tex.has("heroes:mod_hero2") and Sp.mod_tex.has("trinkets:mod_star2") and Sp.mod_tex["icons:mod_sparkl2"] != Sp.mod_tex["heroes:mod_hero2"], "35.3", "each entry can use its own SVG/PNG icon file (packs)")
    check(Sp.mod_tex.has("monsters:mod_enemy2") and Sp.mod_tex["monsters:mod_enemy2"] != Sp.mod_tex["icons:mod_sparkl2"] and Mods.ERRORS.size() == 1 and str(Mods.ERRORS[0]).contains("missing.svg"), "35.4", "missing entry icon falls back to the mod icon and is reported")
    app.screens.open_settings_tab("mods")
    app.goto("settings")
    await frames(3)
    check(app.screens.cur == "settings", "35.5", "settings Mods tab shows the author line and builds")
    for fn2 in ["mod.json", "icon.svg", "w.svg", "h.svg", "pic.png"]:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(pdir + "/" + fn2))
    D.WEAPONS.erase("mod_sparkl2")
    D.WEAPON_ORDER.erase("mod_sparkl2")
    D.MOD_WEAPON_POOL.erase("mod_sparkl2")
    D.TRINKETS.erase("mod_star2")
    D.TRINKET_ORDER.erase("mod_star2")
    D.TRINKET_MODS.erase("mod_star2")
    D.HEROES.pop_back()
    D.ENEMIES.erase("mod_enemy2")
    D.ENEMY_ORDER.erase("mod_enemy2")
    D.ENEMY_DESC.erase("mod_enemy2")
    D.MOD_ENEMY_MIX.erase("mod_enemy2")
    Sp.mod_tex.erase("icons:mod_sparkl2")
    Sp.mod_tex.erase("heroes:mod_hero2")
    Sp.mod_tex.erase("trinkets:mod_star2")
    Sp.mod_tex.erase("monsters:mod_enemy2")
    var res2: Dictionary = Mods.load_all()
    check(Mods.MOD_INFO.is_empty() and Mods.ERRORS.is_empty() and int(res2["mods"]) == 0, "35.6", "mods list resets after the pack test")
    Save.reset_progress()

func _t_features25() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "pip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    Input.action_press("move_up")
    var stuck: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    app.release_inputs()
    var cleared: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    check(stuck.y < -0.5 and cleared == Vector2.ZERO, "36.1", "release_inputs clears a stuck movement action (focus loss)")
    var ev := InputEventKey.new()
    ev.physical_keycode = KEY_QUOTELEFT
    ev.keycode = KEY_QUOTELEFT
    ev.pressed = true
    Input.parse_input_event(ev)
    await frames(2)
    var opened: bool = app.overlays.state() == "cheat"
    var ev2 := InputEventKey.new()
    ev2.physical_keycode = KEY_QUOTELEFT
    ev2.keycode = KEY_QUOTELEFT
    ev2.pressed = false
    Input.parse_input_event(ev2)
    await frames(1)
    var ev3 := InputEventKey.new()
    ev3.physical_keycode = KEY_QUOTELEFT
    ev3.keycode = KEY_QUOTELEFT
    ev3.pressed = true
    Input.parse_input_event(ev3)
    await frames(2)
    var closed: bool = app.overlays.state() == ""
    var ev4 := InputEventKey.new()
    ev4.physical_keycode = KEY_QUOTELEFT
    ev4.keycode = KEY_QUOTELEFT
    ev4.pressed = false
    Input.parse_input_event(ev4)
    await frames(1)
    check(opened and closed, "36.2", "~ opens and closes the in-run cheat panel (toggle)")
    # a level-up opening over the cheat panel must not swallow the ~ toggle
    var evp := InputEventKey.new()
    evp.physical_keycode = KEY_QUOTELEFT
    evp.keycode = KEY_QUOTELEFT
    evp.pressed = true
    Input.parse_input_event(evp)
    await frames(2)
    var evu := InputEventKey.new()
    evu.physical_keycode = KEY_QUOTELEFT
    evu.keycode = KEY_QUOTELEFT
    evu.pressed = false
    Input.parse_input_event(evu)
    await frames(1)
    var reopened: bool = app.overlays.cheat_box != null
    app.run.player.pending_picks = 1
    await frames(2)
    var lvl_over: bool = app.overlays.levelup_box != null
    var evp2 := InputEventKey.new()
    evp2.physical_keycode = KEY_QUOTELEFT
    evp2.keycode = KEY_QUOTELEFT
    evp2.pressed = true
    Input.parse_input_event(evp2)
    await frames(2)
    var evu2 := InputEventKey.new()
    evu2.physical_keycode = KEY_QUOTELEFT
    evu2.keycode = KEY_QUOTELEFT
    evu2.pressed = false
    Input.parse_input_event(evu2)
    await frames(1)
    check(reopened and lvl_over and app.overlays.cheat_box == null, "36.2b", "~ closes the cheat panel even when a level-up opened over it")
    if app.overlays.levelup_box != null:
        app.overlays._pick(0)
        await frames(2)
    if app.overlays.cheat_box != null:
        app.overlays.hide_cheat_panel()
    app.quit_to_title()
    await frames(2)
    var st := {"win": true, "stage": "clover_park", "hero": "pip", "kills": 1234, "level": 12, "time": 123.0, "elites": 3,
        "coins_run": 30, "coins_bonus": 1232, "coins_total": 1262, "wdmg": {"gumdrop": 9999.0},
        "build": "Gumdrop Blaster, Petal Storm, Zap Coil, Snowcone Slinger, Boomerang Blade",
        "item_drop": {"text": "New: Patch Vest (Lv 1)"}}
    app.overlays.visible = true
    app.overlays.show_results(st, Callable(), Callable())
    await frames(4)
    var sc = app.overlays._res_scroll
    var body_w := 0.0
    if sc != null:
        for c in sc.get_children():
            if c is VBoxContainer:
                body_w = c.size.x
    check(body_w > 0.0 and body_w <= 622.0, "36.3", "results stat rows wrap inside the 620px column - stats stay centred (body width %d)" % int(body_w))
    app.overlays.hide_results()
    app.overlays.visible = false
    await frames(1)
    var fr: PackedByteArray = Discord.make_frame(1, "hello")
    var hd: Array = Discord.parse_header(fr.slice(0, 8))
    check(fr.size() == 13 and int(hd[0]) == 1 and int(hd[1]) == 5 and not Discord.connected and Discord.parse_header(PackedByteArray()).is_empty(), "36.4", "discord IPC frame codec (op+len header) and disabled in selftest")
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "pip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.debug_reset_weapons("gumdrop", 0)
    run.player.weapons[0]["lvl"] = 2
    run.player._on_weapons_changed()
    run.player._update_weapons(0.1)
    var cached: bool = run.player.weapons[0].has("_st")
    run.player.level_weapon("gumdrop")
    var invalidated: bool = not run.player.weapons[0].has("_st")
    check(cached and invalidated, "36.5", "weapon stats are cached per weapon and invalidated on upgrades")
    check(Audio._sfx_thread == null and Audio._mus_thread == null and Audio.sfx.size() > 10, "36.6", "audio worker threads idle in selftest; sfx bank built")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

func _t_features26() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.screens.open_settings_tab("game")
    app.goto("settings")
    await frames(4)
    var sc = app.screens._cur_scroll
    var scrollable: bool = sc != null and sc.get_v_scroll_bar().max_value > sc.size.y
    var cb_btn: Button = null
    if sc != null:
        var stack: Array = [sc]
        while not stack.is_empty():
            var nd: Node = stack.pop_back()
            if nd is Button and str(nd.text).begins_with("Colorblind Palette:"):
                cb_btn = nd
            for c in nd.get_children():
                stack.append(c)
    if sc != null:
        sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)
    await frames(3)
    var ok_vis := false
    if cb_btn != null and sc != null:
        var gr: Rect2 = cb_btn.get_global_rect()
        var sr: Rect2 = sc.get_global_rect()
        ok_vis = gr.position.y >= sr.position.y - 1.0 and gr.end.y <= sr.end.y + 1.0
    check(scrollable and cb_btn != null and ok_vis, "37.1", "settings tab scrolls inside the panel: colorblind button reachable and fully visible")
    app.goto("title")
    await frames(2)
    Save.reset_progress()

func _t_features27() -> void:
    var cp: String = Discord.clear_payload("n9")
    check(cp.contains("\"args\":{\"pid\":") and cp.contains("\"nonce\":\"n9\"") and not cp.contains("activity"), "38.1", "discord exit clears the activity (pid-only SET_ACTIVITY)")
    Save.reset_progress()

func _t_features28() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.RUSH_TIERS.size() == 3 and str(D.RUSH_TIERS[0]["id"]) == "bronze" and str(D.RUSH_TIERS[2]["id"]) == "gold" and int(D.RUSH_TIERS[2]["n"]) == 10 and D.WEVENTS.size() >= 3, "39.1", "boss rush tiers (bronze/silver/gold) + weekly events table")
    app.start_run({"rush": true, "rush_tier": 1})
    await frames(6)
    var run = app.run
    check(run.rush and run.rush_tier == 1 and absf(run.diff - 2.6) < 0.01 and run.rush_n == 8 and run.mut_list.has("fury"), "39.2", "silver rush: diff x2.6, 8 bosses, Fury mutator auto-applied")
    app.quit_to_title()
    await frames(2)
    app.start_run({"rush": true, "rush_tier": 2, "mutators": []})
    await frames(6)
    var run2 = app.run
    check(run2.rush_n == 10 and run2.mut_list.has("swarm") and run2.mut_list.has("fury") and absf(run2.diff - 3.1) < 0.02, "39.3", "gold rush: 10 bosses, Fury + Swarm, diff x3.1")
    Save.set_cheat("god", true)
    app.start_run({"rush": true, "rush_tier": 1})
    await frames(6)
    var run3 = app.run
    for k in 8:
        await frames(2)
        run3.debug_damage_boss(run3.boss_hp + 10.0)
        await frames(3)
        run3.boss_delay = 0.0
        await frames(4)
    await _run_for(run3, 2.8)
    check(app.overlays.state() == "results" and int(Save.rush_tier_rec("silver").get("wins", 0)) == 1 and float(Save.rush_tier_rec("silver").get("best_time", 0.0)) > 0.0 and Save.data["achievements"].has("rush_silver"), "39.4", "silver rush win: tier record + Silver Rush achievement")
    Save.set_cheat("god", false)
    app.overlays._on_return_pressed()
    await frames(3)
    var wev: Dictionary = Save.weekly_event()
    check(D.WEVENTS.any(func(e): return str(e["id"]) == str(wev.get("id", ""))) and wev.has("name"), "39.5", "weekly event resolves (%s)" % str(wev.get("name", "")))
    app.start_run({"weekly": true, "stage": "clover_park", "hero": "pip", "chaos": true})
    await frames(6)
    var run4 = app.run
    check(str(run4.weekly_event.get("id", "")) == str(wev["id"]) and float(run4.coin_boost) >= D.CHAOS_COINS * float(wev.get("coins", 1.0)) - 0.0001, "39.6", "weekly challenge run carries the weekly event (%s)" % str(wev["id"]))
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    for sid in ["clover_park", "brick_boulevard", "sunny_dunes", "frosty_fjord", "cinder_cone"]:
        Save.data["stages"]["best"][sid] = {"cleared": true, "best_time": 60.0, "medal": 3}
    Save.check_achievements()
    check(Save.data["achievements"].has("gold_5"), "39.7", "Medal Cabinet: 5 gold medals unlocks the achievement")
    Save.reset_progress()
    var done := [false]
    app.overlays.show_scene([
        {"title": "TEST PAGE", "text": "Page one."},
        {"title": "TEST PAGE 2", "text": "Page two.", "img": Sp.tex("icons", "w_gumdrop")},
    ], func(): done[0] = true)
    await frames(2)
    var s1: bool = app.overlays.state() == "scene" and app.overlays._scene_pages.size() == 2
    app.overlays._on_scene_next()
    await frames(2)
    var s2: bool = app.overlays.state() == "scene" and app.overlays._scene_i == 1
    app.overlays._on_scene_next()
    await frames(2)
    check(s1 and s2 and done[0] and app.overlays.state() == "", "39.8", "scene overlay: pages advance, finish callback fires, state clears")
    check(app.intro_pages().size() == 3, "39.9", "new-save intro has 3 pages")
    app.show_hero_unlock_scene("pip")
    await frames(2)
    var hsc: bool = app.overlays.state() == "scene"
    app.overlays._on_scene_skip()
    await frames(2)
    check(hsc and app.overlays.state() == "", "39.10", "hero unlock scene opens and skips")
    Save.data["stages"]["unseen_unlock"] = "brick_boulevard"
    app.goto("stages")
    await frames(2)
    app._maybe_unlock_scene()
    await frames(3)
    var ssc: bool = app.overlays.state() == "scene" and str(Save.data["stages"].get("unseen_unlock", "")) == ""
    app.overlays._on_scene_skip()
    await frames(2)
    check(ssc and app.overlays.state() == "", "39.11", "stage unlock scene shows on Stages and is consumed once")
    app.show_credits()
    await frames(2)
    var csc: bool = app.overlays.state() == "scene" and app.overlays._scene_pages.size() == 2
    app.overlays._on_scene_skip()
    await frames(2)
    check(csc, "39.12", "credits scene (2 pages) opens and closes")
    Save.reset_progress()

func _t_features29() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var Mods = preload("res://scripts/mods.gd")
    var mdir := "user://mods/selftestv3mod"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(mdir))
    var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><circle cx="32" cy="32" r="28" fill="#9b5de5"/></svg>'
    var mj := '{"id":"selftest_v3","name":"Selftest V3","author":"vo1d",'
    mj += '"weapons":[{"id":"evo_probe","name":"Evo Probe","kind":"proj","base":{"dmg":12},"per":{"dmg":2},'
    mj += '"evo_passive":"trigger","evo_name":"Evo Probe X","evo_desc":"Bigger bolts","evo_stats":{"dmg":30,"count":2},'
    mj += '"evo2_passive":"muscle","evo2_name":"Evo Probe Y","evo2_desc":"One huge bolt","evo2_stats":{"dmg":40}}],'
    mj += '"relics":[{"id":"sugar_charm","name":"Sugar Charm","desc":"+12% damage for the run","dmg":1.12,'
    mj += '"synergy":{"with":"crit_lens","name":"Sugar Storm","desc":"+15% attack speed","aspd":1.15}}],'
    mj += '"pets":[{"id":"blobpet","name":"Blob Buddy","stat":"dmg","val":0.05,"ability_kind":"zap"}]}'
    var f1 := FileAccess.open(mdir + "/mod.json", FileAccess.WRITE)
    f1.store_string(mj)
    f1.close()
    var f2 := FileAccess.open(mdir + "/icon.svg", FileAccess.WRITE)
    f2.store_string(svg)
    f2.close()
    var res: Dictionary = Mods.load_all()
    check(int(res["relics"]) >= 1 and int(res["pets"]) >= 1 and D.RELICS.has("mod_sugar_charm") and D.RELIC_ORDER.has("mod_sugar_charm") and absf(float(D.RELICS["mod_sugar_charm"]["dmg"]) - 1.12) < 0.0001 and Sp.mod_tex.has("relics:mod_sugar_charm"), "40.1", "modded relic joins D.RELICS with stats + icon")
    var syn_ok := false
    for sy in D.RELIC_SYNERGIES:
        if str(sy["a"]) == "mod_sugar_charm" and str(sy["b"]) == "crit_lens" and absf(float(sy.get("aspd", 0.0)) - 1.15) < 0.0001:
            syn_ok = true
    check(syn_ok, "40.2", "modded relic synergy registered (paired with a built-in relic)")
    var wdef: Dictionary = D.WEAPONS.get("mod_evo_probe", {})
    check(not wdef.is_empty() and str(wdef.get("evo_passive", "")) == "trigger" and str(wdef.get("evo_name", "")) == "Evo Probe X" and absf(float(wdef["evo_stats"]["dmg"]) - 30.0) < 0.001 and float(wdef["evo_stats"].get("cd", 0.0)) > 0.0 and str(wdef.get("evo2_passive", "")) == "muscle" and absf(float(wdef["evo2_stats"]["dmg"]) - 40.0) < 0.001, "40.3", "modded weapon evolutions: evo + alt fields, evo_stats merged over base")
    check(D.PETS.has("mod_blobpet") and D.PET_ORDER.has("mod_blobpet") and Save.pet_unlocked("mod_blobpet") and Sp.mod_tex.has("pets:mod_blobpet"), "40.4", "modded pet joins D.PETS, auto-unlocked, icon registered")
    Save.data["settings"]["pet"] = "mod_blobpet"
    var pb: Dictionary = Save.pet_bonus()
    check(absf(float(pb.get("dmg", 0.0)) - 0.05) < 0.0001, "40.5", "modded pet passive bonus applies (dmg +5%)")
    app.start_run({"no_boon": true, "stage": "clover_park", "hero": "pip", "mutators": [], "asc": 0, "medal": 0})
    await frames(6)
    var run = app.run
    run.debug_reset_weapons("mod_evo_probe", 0)
    run.player.passives["trigger"] = 5
    var ch1: Array = run._build_choices()
    var evo1 := false
    for c in ch1:
        if str(c.get("type", "")) == "evolve" and str(c.get("id", "")) == "mod_evo_probe" and int(c.get("tier", 0)) == 1:
            evo1 = true
    run.player.passives.erase("trigger")
    run.player.passives["muscle"] = 5
    var ch2: Array = run._build_choices()
    var evo2 := false
    for c in ch2:
        if str(c.get("type", "")) == "evolve" and str(c.get("id", "")) == "mod_evo_probe" and int(c.get("tier", 0)) == 2:
            evo2 = true
    check(evo1 and evo2 and run._evo_hint(D.WEAPONS["mod_evo_probe"]).contains("Evo Probe X"), "40.6", "modded weapon offers both evolutions at Lv 5 with the passive maxed")
    var bd0 := float(run.boon_dmg)
    run._apply_relic("mod_sugar_charm")
    var bd1 := float(run.boon_dmg)
    run._apply_relic("crit_lens")
    check(absf(bd1 - bd0 * 1.12) < 0.0001 and run.relics_taken.has("mod_sugar_charm") and run.synergies_done.has("modsyn_mod_sugar_charm_crit_lens") and absf(float(run.relic_aspd) - 1.15) < 0.001, "40.7", "modded relic applies (+12%% dmg) and its synergy fires with Crit Lens (+15%% aspd)")
    run._pet_ability()
    check(absf(float(run.pet_ab_t) - 18.0) < 0.01, "40.8", "modded pet ability ticks (zap kind sets its 18s cooldown)")
    app.quit_to_title()
    await frames(2)
    Save.data["settings"]["pet"] = ""
    DirAccess.remove_absolute(ProjectSettings.globalize_path(mdir + "/mod.json"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(mdir + "/icon.svg"))
    D.WEAPONS.erase("mod_evo_probe")
    D.WEAPON_ORDER.erase("mod_evo_probe")
    D.MOD_WEAPON_POOL.erase("mod_evo_probe")
    D.RELICS.erase("mod_sugar_charm")
    D.RELIC_ORDER.erase("mod_sugar_charm")
    var keep_sy := []
    for sy2 in D.RELIC_SYNERGIES:
        if not str(sy2.get("id", "")).begins_with("modsyn_"):
            keep_sy.append(sy2)
    D.RELIC_SYNERGIES.clear()
    for sy3 in keep_sy:
        D.RELIC_SYNERGIES.append(sy3)
    D.PETS.erase("mod_blobpet")
    D.PET_ORDER.erase("mod_blobpet")
    Sp.mod_tex.erase("icons:mod_evo_probe")
    Sp.mod_tex.erase("relics:mod_sugar_charm")
    Sp.mod_tex.erase("pets:mod_blobpet")
    var res2: Dictionary = Mods.load_all()
    check(Mods.MOD_INFO.is_empty() and int(res2["mods"]) == 0 and D.RELICS.size() == 16 and D.PET_ORDER.size() == 8 and D.RELIC_SYNERGIES.size() == 8, "40.9", "modding v3 tables reset after cleanup")
    Save.reset_progress()

func _t_features30() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    Save.set_setting("intro_done", true)
    Save.data["stats"]["runs"] = 3
    Save.reset_career()
    check(bool(Save.setting("intro_done", false)), "41.1", "Reset Career keeps settings (intro stays seen)")
    Save.reset_progress()
    check(not bool(Save.setting("intro_done", false)) and int(Save.data["stats"]["runs"]) == 0, "41.2", "Reset ALL clears intro_done (fresh save)")
    app._maybe_intro()
    await frames(2)
    var shown: bool = app.overlays.state() == "scene" and app.overlays._scene_pages.size() == 3
    await shot("scene_intro")
    check(app.overlays.layer > app.screens.layer, "41.5", "overlays layer (%d) is above the menu screens layer (%d) - scenes/toasts show over menus" % [int(app.overlays.layer), int(app.screens.layer)])
    app.overlays._on_scene_skip()
    await frames(2)
    check(shown and bool(Save.setting("intro_done", false)) and app.overlays.state() == "", "41.3", "intro replays after a full reset and marks itself seen")
    app._maybe_intro()
    await frames(2)
    check(app.overlays.state() == "", "41.4", "intro does not replay once seen")
    Save.reset_progress()

func _gather_text(root: Node) -> String:
    var out := ""
    var stack: Array = [root]
    while not stack.is_empty():
        var nd: Node = stack.pop_back()
        if nd is Label:
            out += str(nd.text) + "\n"
        elif nd is Button:
            out += str(nd.text) + "\n"
        for c in nd.get_children():
            stack.append(c)
    return out

func _has_lineedit(root: Node) -> bool:
    var stack: Array = [root]
    while not stack.is_empty():
        var nd: Node = stack.pop_back()
        if nd is LineEdit:
            return true
        for c in nd.get_children():
            stack.append(c)
    return false

## Log 42.x: v0.37.0 - content pack #2 (crystal biome, weapons 29-32, fusions 17-20, relics 13-16, pet 8).
func _t_features31() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.WEAPONS.size() == 32 and D.STAGES.size() == 31 and D.ENEMIES.size() == 18 and D.BOSSES.size() == 11 and D.FUSION_ORDER.size() == 20 and D.ACH_ORDER.size() == 72 and D.BIOME_WEAPONS.size() == 12 and D.RELICS.size() == 16 and D.RELIC_ORDER.size() == 16 and D.PET_ORDER.size() == 8, "42.1", "content pack #2: 32 weapons, 31 stages, 18 enemies, 11 bosses, 20 fusions, 72 achievements, 12 biomes, 16 relics, 8 pets")
    var wok := true
    for wid in ["shard", "gem", "chime", "beacon"]:
        if not D.WEAPONS.has(wid) or Sp.SHEETS["icons"]["names"].find(str(D.WEAPONS[wid]["icon"])) < 0:
            wok = false
        var wd: Dictionary = D.WEAPONS[wid]
        if not wd.has("evo_stats") or not wd.has("evo2_stats") or str(wd.get("evo_name", "")) == "" or str(wd.get("evo2_name", "")) == "":
            wok = false
    check(wok and str(D.WEAPONS["shard"]["kind"]) == "proj" and str(D.WEAPONS["gem"]["kind"]) == "bounce" and str(D.WEAPONS["chime"]["kind"]) == "chain" and str(D.WEAPONS["beacon"]["kind"]) == "turret", "42.2", "weapons 29-32 (Shard Slinger / Gem Splitter / Crystal Chimes / Prism Beacon) + evos + icons")
    check(D.FUSIONS.has("glasscannon") and D.FUSIONS.has("gemstorm") and D.FUSIONS.has("chimerush") and D.FUSIONS.has("shardwheel") and str(D.FUSIONS["shardwheel"]["kind"]) == "boomerang" and str(D.FUSIONS["glasscannon"]["kind"]) == "turret", "42.3", "4 new fusions (Glass Cannon / Gem Storm / Chime Rush / Shard Wheel)")
    check(D.HAZARDS.has("crystal") and D.BIOME_MUSIC.has("crystal") and D.BIOME_WEAPONS.has("crystal") and D.BIOME_WEAPONS["crystal"].has("shard") and D.BIOME_WEAPONS["crystal"].has("beacon") and Sp.cell_index("tiles", "crystal_a") == 44 and Sp.cell_index("tiles", "crystal_d") == 47, "42.4", "crystal biome: hazard + music + weapon pool + tile row 11 (cells 44-47)")
    check(str(D.STAGES[28]["id"]) == "glitter_grotto" and str(D.STAGES[29]["id"]) == "geode_gardens" and str(D.STAGES[30]["id"]) == "prism_palace" and str(D.STAGES[30]["biome"]) == "crystal" and int(D.STAGES[30]["tile_row"]) == 11 and str(D.STAGES[30]["bosses"][2]) == "crystal_queen" and str(D.BOSSES["crystal_queen"]["cell"]) == "crystal_queen", "42.5", "crystal stages 29-31 (Glitter Grotto / Geode Gardens / Prism Palace) + boss 11 Crystal Queen")
    check(Sp.cell_index("monsters", "geode") == 16 and Sp.cell_index("monsters", "lancer") == 17 and Sp.cell_index("bosses", "crystal_queen") == 10 and str(D.ENEMIES["geode"]["ai"]) == "chase" and str(D.ENEMIES["lancer"]["ai"]) == "lunger", "42.6", "new enemy cells (geode 16, lancer 17) + boss cell 10")
    check(D.ACHIEVEMENTS.has("clear_glitter_grotto") and D.ACHIEVEMENTS.has("clear_geode_gardens") and D.ACHIEVEMENTS.has("clear_prism_palace") and D.ACH_ORDER.has("clear_prism_palace"), "42.7", "3 new crystal stage achievements (72 total)")
    check(D.RELICS.has("taffy_core") and D.RELICS.has("sugar_rush") and D.RELICS.has("golden_spoon") and D.RELICS.has("iron_cupcake") and Sp.cell_index("relics", "taffy_core") == 12 and Sp.cell_index("relics", "iron_cupcake") == 15 and D.RELIC_SYNERGIES.size() == 8, "42.8", "relics 13-16 with icons (cells 12-15) + 4 new synergies (8 total)")
    check(D.PETS.has("moth") and str(D.PETS["moth"]["stat"]) == "crit" and Sp.cell_index("pets", "moth") == 7 and not Save.pet_unlocked("moth"), "42.9", "pet #8 Gem Moth defined (pets cell 7, crit bonus, locked at start)")
    Save.data["stages"]["best"]["prism_palace"] = {"cleared": true, "best_time": 300.0}
    check(Save.pet_unlocked("moth"), "42.10", "Gem Moth unlocks by clearing Prism Palace")
    Save.data["stages"]["best"]["eclipse_core"] = {"cleared": true, "best_time": 200.0}
    check(Save.stage_unlocked("glitter_grotto") and Save.stage_requirement("geode_gardens") == "Glitter Grotto" and Save.stage_requirement("prism_palace") == "Geode Gardens", "42.11", "stage chain: Eclipse Core -> Glitter Grotto -> Geode Gardens -> Prism Palace")
    app.start_run({"no_boon": true, "stage": "prism_palace", "mutators": [], "asc": 0, "medal": 0, "seed": "4242"})
    await frames(4)
    var run = app.run
    run.hazard_t = 9999.0
    await shot("crystal_stage")
    check(run != null and str(run.stage["biome"]) == "crystal" and int(run.world.tile_names[0]) == 44 and run.weapon_pool.has("shard") and run.weapon_pool.has("chime") and run.hazard_kind == "eruption", "42.12", "Prism Palace boots on crystal tile row 11 (tiles 44-47), crystal pool + eruption hazard")
    var p = run.player
    var dmg0: float = p.dmg_mult
    var aspd0: float = p.aspd_mult
    run._apply_relic("taffy_core")
    run._apply_relic("quick_clock")
    check(run.relics_taken.has("taffy_core") and run.synergies_done.has("sweetfire") and p.dmg_mult > dmg0 and p.aspd_mult > aspd0, "42.13", "new relics apply (Taffy Core: dmg + aspd) and trigger a synergy (Sweet Fire)")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0, "seed": "4243"})
    await frames(4)
    var run3 = app.run
    Save.set_cheat("god", true)
    for k in 40:
        run3.debug_spawn("wobble", -200.0 + float(k % 10) * 40.0, -160.0 + float(k / 10) * 50.0)
    run3.debug_reset_weapons("shard", true)
    for wid in ["gem", "chime", "beacon"]:
        run3.player.add_weapon(wid, 5)
    var had4: bool = run3.player.weapons.size() == 4
    await _run_for(run3, 1.5)
    check(had4 and (run3.kills > 0 or run3.bcount > 0), "42.14", "new weapons fire for 1.5s (shard/gem/chime/beacon, %d kills)" % int(run3.kills))
    Save.set_cheat("god", false)
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

## Log 43.x: v0.37.0 - QoL pack (compendium search + relic/pet sections, run history, trinket presets).
func _t_features32() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    for i in 45:
        Save.flush_run({"stage": "clover_park", "hero": "pip", "win": false, "time": 100.0, "kills": i, "coins_total": 10})
    check(Save.data["history"].size() == 40 and int(Save.data["history"][0]["kills"]) == 44, "43.1", "run history keeps the last 40 runs (newest first)")
    Save.flush_run({"stage": "clover_park", "hero": "pip", "win": true, "time": 120.0, "kills": 5, "coins_total": 30, "rush": true, "rush_tier_name": "Gold Rush"})
    check(str(Save.data["history"][0].get("mode", "")) == "Rush Gold Rush", "43.2", "history entries tag their mode (Boss Rush tier name)")
    Save.data["trinkets"]["unlocked"].append_array(["lucky_cat", "bubble_wrap", "head_start"])
    Save.data["trinkets"]["equipped"].clear()
    Save.equip_trinket("lucky_cat")
    Save.equip_trinket("bubble_wrap")
    Save.save_trinket_preset(0)
    Save.data["trinkets"]["equipped"].clear()
    Save.equip_trinket("head_start")
    check(Save.trinket_preset(0).size() == 2 and Save.apply_trinket_preset(0) and Save.trinket_equipped("lucky_cat") and Save.trinket_equipped("bubble_wrap") and not Save.trinket_equipped("head_start"), "43.3", "trinket presets: save slot 1 (2 trinkets) and load it back (replaces equipped set)")
    Save.data["trinkets"]["equipped"].clear()
    check(not Save.apply_trinket_preset(1) and Save.data["trinkets"]["equipped"].is_empty(), "43.4", "empty trinket preset slot does nothing")
    app.screens.ach_tab = "compendium"
    app.screens._comp_query = "prism"
    app.goto("achievements")
    await frames(3)
    var t1: String = _gather_text(app.screens.content)
    check(_has_lineedit(app.screens.content) and t1.contains("Prism Wand") and t1.contains("Prism Beacon") and not t1.contains("Gumdrop"), "43.5", "compendium search box filters entries (\"prism\" -> prism weapons only)")
    app.screens._comp_query = "zzzz"
    app.goto("achievements")
    await frames(3)
    check(_gather_text(app.screens.content).contains("No compendium entries match"), "43.6", "compendium search shows a no-match message")
    app.screens._comp_query = ""
    app.goto("achievements")
    await frames(3)
    var t2: String = _gather_text(app.screens.content)
    check(t2.contains("RELICS (16)") and t2.contains("PETS (8)") and t2.contains("Gem Moth") and t2.contains("Crystal Queen"), "43.7", "compendium lists relics (16) + pets (8) sections and the new boss")
    app.screens.ach_tab = "records"
    app.goto("achievements")
    await frames(3)
    check(_gather_text(app.screens.content).contains("RUN HISTORY (last 40)") and _gather_text(app.screens.content).contains("[Rush Gold Rush]"), "43.8", "Records tab shows the run history section with mode tags")
    app.screens.ach_tab = "awards"
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

## Log 44.x: v0.38.0 - modes pack (Boss Blitz, Relic Rush, daily events, weekly events, endless tiers).
func _t_features33() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(D.DAILY_MODS.size() == 6 and D.WEVENTS.size() == 6 and D.OD_TIERS.size() == 6 and int(D.OD_TIERS[5]) == 190000 and D.BLITZ_PAY > 0 and D.RELIC_RUSH_N == 2, "44.1", "modes pack data: 6 daily events, 6 weekly events, 6 endless tiers, blitz pay + relic rush constants")
    var dm: Dictionary = Save.daily_modifier()
    var dm2: Dictionary = Save.daily_modifier()
    check(dm.has("id") and dm.has("name") and dm.has("desc") and str(dm["id"]) == str(dm2["id"]) and D.DAILY_MODS.any(func(e): return str(e["id"]) == str(dm["id"])), "44.2", "daily event resolves deterministically (%s)" % str(dm.get("name", "")))
    app.start_run({"stage": "clover_park", "hero": "pip", "chaos": true, "daily": true, "no_boon": true, "mutators": []})
    await frames(4)
    var run = app.run
    check(str(run.daily_mod.get("id", "")) == str(dm["id"]) and absf(run.coin_boost - D.CHAOS_COINS * float(dm.get("coins", 1.0))) < 0.001, "44.3", "daily challenge run carries today's event (%s)" % str(dm["id"]))
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    app.start_run({"blitz": true, "medal": 0, "asc": 0, "mutators": []})
    await frames(4)
    var run2 = app.run
    check(run2.blitz and absf(run2.diff - D.BLITZ_DIFF) < 0.01 and run2.weapon_pool.has("prism") and run2.weapon_pool.has("gumdrop"), "44.4", "Boss Blitz starts at x%.2f diff with the full weapon pool" % float(D.BLITZ_DIFF))
    Save.set_cheat("god", true)
    run2.boss_delay = 0.0
    await frames(3)
    var b1_on: bool = run2.boss_on and run2.blitz_i == 0
    run2.debug_damage_boss(run2.boss_hp + 10.0)
    await frames(3)
    check(b1_on and run2.blitz_n == 1 and run2.blitz_i == 1 and absf(run2.diff - (D.BLITZ_DIFF + D.BLITZ_RAMP)) < 0.001, "44.5", "blitz boss 1 spawns; killing it counts (+1) and ramps difficulty")
    run2.boss_delay = 0.0
    await frames(3)
    check(run2.boss_on and run2.blitz_i == 1, "44.6", "next blitz boss spawns right after")
    var c0: int = Save.coins()
    run2._finish(false)
    await frames(3)
    check(int(Save.data.get("blitz", {}).get("best", 0)) == 1 and Save.coins() >= c0 + D.BLITZ_PAY and str(Save.data["history"][0].get("mode", "")) == "Blitz 1", "44.7", "blitz finish: record saved, +%d coins paid, history tagged Blitz 1" % D.BLITZ_PAY)
    app.overlays._on_return_pressed()
    Save.set_cheat("god", false)
    await frames(3)
    Save.reset_progress()
    app.start_run({"endless": true, "seed": "t44", "stage": "clover_park", "no_boon": true, "mutators": [], "medal": 0, "asc": 0})
    await frames(6)
    var run3 = app.run
    var rr0: int = int(run3.player.rerolls)
    run3.kills = int(D.OD_TIERS[0]) + 1
    await frames(3)
    check(run3.overdrive and run3.endless_tier == 1 and int(run3.player.rerolls) == rr0 + 1, "44.8", "endless tier-up at %d kills grants +1 reroll" % int(D.OD_TIERS[0]))
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    app.start_run({"relic_rush": true, "no_boon": true, "stage": "clover_park", "mutators": [], "medal": 0, "asc": 0, "chaos": false})
    await frames(4)
    var run4 = app.run
    check(run4.relic_rush and run4.relics_taken.size() == 2 and run4.coin_boost >= D.RELIC_RUSH_COINS - 0.001, "44.9", "Relic Rush starts with 2 random relics at +25%% coins")
    app.quit_to_title()
    await frames(2)
    app.goto("modes")
    await frames(3)
    var stxt: String = _gather_text(app.screens.content)
    check(stxt.contains("BOSS BLITZ") and stxt.contains("RELIC RUSH") and stxt.contains("TODAY'S EVENT") and stxt.contains(str(dm["name"])), "44.10", "Modes folder shows the Boss Blitz + Relic Rush cards and today's event")
    app.screens.ach_tab = "records"
    app.goto("achievements")
    await frames(3)
    check(_gather_text(app.screens.content).contains("Boss Blitz best"), "44.11", "Records tab lists the Boss Blitz record")
    app.screens.ach_tab = "awards"
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

## Log 45.x / 46.x: v0.39.0 - Odyssey (legs, carry-over, checkpoint) + iPad/browser polish + asc/overdrive fix.
func _t_features34() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    check(not Save.odyssey_unlocked() and not bool(Save.odyssey_state().get("active", false)) and D.odyssey_legs() == 12, "45.1", "Odyssey locked on a fresh save (12 legs defined)")
    Save.data["stages"]["best"]["eclipse_core"] = {"cleared": true, "best_time": 200.0}
    var legs_ok := true
    for li in D.odyssey_legs():
        var lstage: Dictionary = D.stage(D.odyssey_leg_stage(li))
        if str(lstage.get("biome", "")) != str(D.ODYSSEY_BIOMES[li]):
            legs_ok = false
    var last_grass := ""
    var last_crystal := ""
    for st in D.STAGES:
        if str(st.get("biome", "")) == "grass":
            last_grass = str(st["id"])
        if str(st.get("biome", "")) == "crystal":
            last_crystal = str(st["id"])
    check(Save.odyssey_unlocked() and legs_ok and D.odyssey_leg_stage(0) == last_grass and D.odyssey_leg_stage(11) == last_crystal, "45.2", "clearing Eclipse Core unlocks the Odyssey; legs run through all 12 biomes (%s -> %s)" % [D.odyssey_leg_stage(0), D.odyssey_leg_stage(11)])
    Save.odyssey_start()
    check(bool(Save.odyssey_state()["active"]) and int(Save.odyssey_state()["leg"]) == 0, "45.3", "odyssey_start begins at leg 0")
    var carry1 := {"starter": "gumdrop", "weapons": [["gumdrop", 5, 1], ["prism", 3, 0]], "passives": {"muscle": 3}, "relics": ["whetstone"]}
    app.start_run({"odyssey": 0, "carry": carry1, "stage": D.odyssey_leg_stage(0), "hero": "pip", "chaos": false, "medal": 0, "asc": 0, "mutators": []})
    await frames(6)
    var run = app.run
    run.hazard_t = 9999.0
    var gw = null
    var pw = null
    for w in run.player.weapons:
        if str(w["id"]) == "gumdrop":
            gw = w
        if str(w["id"]) == "prism":
            pw = w
    check(run.odyssey == 0 and gw != null and int(gw["lvl"]) == 5 and int(gw["evo"]) == 1 and pw != null and int(pw["lvl"]) == 3 and int(run.player.passives.get("muscle", 0)) == 3 and run.relics_taken.has("whetstone") and absf(run.diff - float(run.stage["diff"])) < 0.01 and run.weapon_pool.has("beacon"), "45.4", "Odyssey leg carries the build: weapons + levels + evolution, passives, relics; full weapon pool, stage diff")
    Save.set_cheat("god", true)
    var cpre: int = Save.coins()
    run.cheat_action("boss")
    await frames(3)
    run.debug_damage_boss(run.boss_hp + 10.0)
    await frames(3)
    await _run_for(run, 2.6)
    var od1: Dictionary = Save.odyssey_state()
    check(app.overlays.state() == "results" and int(od1["leg"]) == 1 and bool(od1["active"]) and int(od1["best_leg"]) == 1 and Save.coins() >= cpre + D.ODYSSEY_PAY and str(Save.data["history"][0].get("mode", "")) == "Odyssey 1", "45.5", "clearing a leg banks +%d coins, saves the checkpoint (leg -> 1), history tagged Odyssey 1" % D.ODYSSEY_PAY)
    check(not bool(Save.stage_best(D.odyssey_leg_stage(0)).get("cleared", false)), "45.6", "an Odyssey leg does not mark the stage cleared")
    var carry_saved: Dictionary = od1["carry"]
    check(carry_saved.get("weapons", []).size() >= 2 and str(carry_saved.get("starter", "")) == "gumdrop" and carry_saved.get("relics", []).has("whetstone") and int(carry_saved.get("passives", {}).get("muscle", 0)) == 3, "45.7", "checkpoint stores the carried build snapshot")

    app.overlays._on_return_pressed()
    await frames(3)
    app.start_run({"odyssey": 1, "carry": carry_saved, "stage": D.odyssey_leg_stage(1), "hero": "pip", "chaos": false, "medal": 0, "asc": 0, "mutators": []})
    await frames(6)
    var run2 = app.run
    run2.hazard_t = 9999.0
    var pw2 = null
    for w2 in run2.player.weapons:
        if str(w2["id"]) == "prism":
            pw2 = w2
    check(run2.odyssey == 1 and pw2 != null and int(pw2["lvl"]) == 3 and run2.relics_taken.has("whetstone"), "45.8", "leg 2 loads the stored checkpoint build (prism lvl 3 + whetstone carried)")
    run2._finish(false)
    await frames(3)
    var od2: Dictionary = Save.odyssey_state()
    check(int(od2["leg"]) == 1 and bool(od2["active"]) and str(Save.data["history"][0].get("mode", "")) == "Odyssey 2", "45.9", "losing a leg keeps the checkpoint (leg stays 1, active)")
    app.overlays._on_return_pressed()
    await frames(3)
    Save.data["odyssey"]["leg"] = 11
    var cpre2: int = Save.coins()
    app.start_run({"odyssey": 11, "carry": od2["carry"], "stage": D.odyssey_leg_stage(11), "hero": "pip", "chaos": false, "medal": 0, "asc": 0, "mutators": []})
    await frames(6)
    var run3 = app.run
    run3.hazard_t = 9999.0
    run3.cheat_action("boss")
    await frames(3)
    run3.debug_damage_boss(run3.boss_hp + 10.0)
    await frames(3)
    await _run_for(run3, 2.6)
    var od3: Dictionary = Save.odyssey_state()
    check(app.overlays.state() == "results" and int(od3["clears"]) == 1 and int(od3["best_leg"]) == 12 and not bool(od3["active"]) and int(od3["leg"]) == 0 and Save.coins() >= cpre2 + D.ODYSSEY_CLEAR_PAY and str(Save.data["history"][0].get("mode", "")) == "Odyssey 12", "45.10", "clearing leg 12 completes the Odyssey: clears 1, best 12, +%d bonus, back to idle" % D.ODYSSEY_CLEAR_PAY)
    Save.set_cheat("god", false)
    app.overlays._on_return_pressed()
    await frames(3)
    app.goto("modes")
    await frames(3)
    var stxt: String = _gather_text(app.screens.content)
    check(stxt.contains("ODYSSEY  -  12 BIOMES, ONE BUILD"), "45.11", "Modes folder shows the Odyssey card (idle state)")
    Save.odyssey_start()
    Save.data["odyssey"]["leg"] = 3
    app.goto("modes")
    await frames(3)
    var stxt2: String = _gather_text(app.screens.content)
    check(stxt2.contains("ODYSSEY  -  LEG 4 / 12  (CHECKPOINT SAVED)") and stxt2.contains("CONTINUE"), "45.12", "active Odyssey shows LEG n / 12 + a CONTINUE button")
    app.screens._abandon_odyssey()
    await frames(3)
    check(not bool(Save.odyssey_state()["active"]) and int(Save.odyssey_state()["leg"]) == 0, "45.13", "_abandon_odyssey clears the active checkpoint")
    Save.reset_progress()

func _t_features35() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var fd: float = float(D.stage("frosty_fjord")["diff"])
    app.start_run({"asc": 3, "no_boon": true, "stage": "frosty_fjord", "chaos": false, "medal": 0, "mutators": []})
    await frames(6)
    var ra = app.run
    check(absf(ra.diff - fd * float(D.ASC_DIFF[3])) < 0.01 and absf(ra.base_diff - fd) < 0.01, "46.1", "ascension now multiplies the stage difficulty (x%.2f * x%.2f = x%.2f)" % [fd, float(D.ASC_DIFF[3]), ra.diff])
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    app.start_run({"no_boon": true, "stage": "frosty_fjord", "chaos": false, "medal": 0, "mutators": []})
    await frames(6)
    var rb = app.run
    rb.hazard_t = 9999.0
    rb.boss_kill_targets = [9999990, 9999990, 9999990]
    rb._start_overdrive()
    await frames(2)
    check(absf(rb.base_diff - fd) < 0.01 and absf(rb.diff - fd) < 0.1, "46.2", "Overdrive ramps from the cleared stage's difficulty (base x%.2f, diff x%.2f)" % [rb.base_diff, rb.diff])
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()
    check(Save.defaults().has("odyssey") and Save.defaults()["settings"].has("joy_scale") and str(Save.setting("joy_scale", "normal")) == "normal", "46.3", "new save defaults: odyssey block + joy_scale setting")
    Save.set_setting("joy_scale", "large")
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(4)
    var rj = app.run
    check(rj.hud._js > 1.1 and rj.hud.joy_base.size.x > 200.0 and rj.hud.joy_knob.size.x > 85.0, "46.4", "Joystick Size Large scales the HUD stick (base %.0fpx, knob %.0fpx)" % [rj.hud.joy_base.size.x, rj.hud.joy_knob.size.x])
    app.quit_to_title()
    await frames(2)
    app.screens._cycle_joy_scale()
    check(str(Save.setting("joy_scale", "normal")) == "small", "46.5", "joystick size cycles large -> small")
    Save.set_setting("joy_scale", "normal")
    var ep: String = FileAccess.get_file_as_string("res://export_presets.cfg")
    check(ep.contains("progressive_web_app/orientation=2") and ep.contains("apple-mobile-web-app-capable") and ep.contains("wakeLock"), "46.6", "web export: PWA portrait orientation (2) + iOS standalone meta + wake-lock script")
    var dp: String = FileAccess.get_file_as_string("res://.github/workflows/deploy-pages.yml")
    check(dp.contains("Patch PWA manifest") and dp.contains("short_name"), "46.7", "Pages workflow patches the generated manifest (short_name / theme_color / scope)")
    Save.reset_progress()

## Log 47.x: v0.39.2 - Stages screen redesign: 2-column stage grid + pinned DAILY button + MODES folder screen.
func _find_grids(root: Node) -> Array:
    var out := []
    var stack: Array = [root]
    while not stack.is_empty():
        var nd: Node = stack.pop_back()
        if nd is GridContainer:
            out.append(nd)
        for c in nd.get_children():
            stack.append(c)
    return out

func _find_button(root: Node, label: String) -> Button:
    var stack: Array = [root]
    while not stack.is_empty():
        var nd: Node = stack.pop_back()
        if nd is Button and str(nd.text) == label:
            return nd
        for c in nd.get_children():
            stack.append(c)
    return null

func _t_features36() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.goto("stages")
    await frames(3)
    var stxt: String = _gather_text(app.screens.content)
    check(stxt.contains("MODES") and stxt.contains("DAILY!") and stxt.contains("Clover Park") and stxt.contains("Prism Palace") and not stxt.contains("BOSS BLITZ") and not stxt.contains("RELIC RUSH"), "47.1", "Stages screen: toolbar (MODES + DAILY!) + stage cards; mode cards moved to the folder")
    var grids: Array = _find_grids(app.screens.content)
    var cell_count := 0
    var all_two := true
    for gc in grids:
        cell_count += int(gc.get_child_count())
        if int(gc.columns) != 2:
            all_two = false
    check(all_two and grids.size() >= 12 and cell_count == D.STAGES.size(), "47.2", "stage cards laid out in a 2-column grid (%d grids, %d cards)" % [grids.size(), cell_count])
    var dbtn: Button = _find_button(app.screens.content, "DAILY!")
    var in_scroll := false
    var dpos := Vector2.ZERO
    if dbtn != null:
        dpos = dbtn.get_global_rect().position
        var par: Node = dbtn.get_parent()
        while par != null:
            if par is ScrollContainer:
                in_scroll = true
            par = par.get_parent()
    check(dbtn != null and not in_scroll and dpos.x > 400.0 and dpos.y < 200.0, "47.3", "DAILY button pinned top-right outside the scroll (x %.0f, y %.0f)" % [dpos.x, dpos.y])
    app.screens._open_modes()
    await frames(3)
    await shot("modes")
    var mtxt: String = _gather_text(app.screens.content)
    check(app.screens.cur == "modes" and mtxt.contains("BOSS BLITZ") and mtxt.contains("RELIC RUSH") and mtxt.contains("ODYSSEY") and mtxt.contains("BOSS RUSH") and mtxt.contains("SANDBOX") and mtxt.contains("MUTATORS") and mtxt.contains("SEED:") and mtxt.contains("WEEKLY CHALLENGE") and mtxt.contains("TODAY'S EVENT") and mtxt.contains("CLOVER PARK RUMBLE") and mtxt.contains("SPEEDRUN") and mtxt.contains("BOSS PRACTICE") and mtxt.contains("CHAOS LOADOUT") and mtxt.contains("DAILY GAUNTLET"), "47.4", "MODES folder screen holds every special mode card")
    app.screens._go_back("stages")
    await frames(3)
    check(app.screens.cur == "stages", "47.5", "MODES back button returns to Stages (header back)")
    Save.reset_progress()

## Log 48.x: v0.39.3 - fix: pressing ROLL on the boss relic pick froze the run (next pick was hidden right after opening).
func _t_features37() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    app.start_run({"no_boon": true, "stage": "clover_park", "mutators": [], "asc": 0, "medal": 0})
    await frames(4)
    var run = app.run
    run.hazard_t = 9999.0
    run.boss_kill_targets = [9999990, 9999990, 9999990]
    run.relic_rerolls = 1
    var relics0: int = run.relics_taken.size()
    run._open_relic_pick()
    await frames(2)
    check(run.pick_kind == "relic" and run.paused and app.overlays.state() == "pick" and int(run.pick_ctx.get("reroll_idx", -1)) == 3, "48.1", "boss relic pick opens with 3 relics + a ROLL option")
    app.overlays._on_pick2_pressed(3)
    await frames(2)
    check(run.pick_kind == "relic" and run.paused and app.overlays.state() == "pick" and run.relic_rerolls == 0 and int(run.pick_ctx.get("reroll_idx", -1)) == -1, "48.2", "ROLL keeps a fresh pick open (UI visible, run paused, reroll spent, no second ROLL)")
    app.overlays._on_pick2_pressed(0)
    await frames(2)
    check(run.relics_taken.size() == relics0 + 1 and run.pick_kind == "" and not run.paused and app.overlays.state() == "", "48.3", "taking a relic after the reroll applies it, closes the pick and unpauses the run")
    var gopts := [{"title": "Roll", "desc": "50% +120 coins / 50% -60", "icon": "ui_star", "color": Color("ffd23f"), "label": "ROLL"}, {"title": "Walk", "desc": "Leave", "icon": "ui_star", "color": Color("8a9bb8"), "label": "WALK"}]
    run._open_pick("gamble", "GAMBLER'S DICE", "Double or nothing, friend", gopts, "WALK AWAY")
    run.choosing = true
    run._open_pick("gamble", "GAMBLER'S DICE", "Second pick queued", gopts, "WALK AWAY")
    run.choosing = false
    await frames(2)
    app.overlays._on_pick2_pressed(-1)
    await frames(2)
    check(run.pick_kind == "gamble" and app.overlays.state() == "pick" and run.paused, "48.4", "a queued pick opens right after the first one resolves (still paused with UI)")
    app.overlays._on_pick2_pressed(-1)
    await frames(2)
    check(run.pick_kind == "" and not run.paused and app.overlays.state() == "", "48.5", "closing the last pick unpauses the run")
    app.quit_to_title()
    await frames(2)
    Save.reset_progress()

## Log 49.x / 50.x: v0.40.0 - Sugarpocalypse Talent Tree + Odyssey camp.
func _t_features38() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    var ok_t := D.TALENT_ORDER.size() == 16 and D.TALENT_BRANCHES.size() == 4
    var cost_sum := 0
    for tid in D.TALENT_ORDER:
        if not D.TALENTS.has(tid):
            ok_t = false
            continue
        var t: Dictionary = D.TALENTS[tid]
        cost_sum += int(t["cost"])
        var req: String = str(t.get("req", ""))
        if req != "" and (not D.TALENTS.has(req) or str(D.TALENTS[req]["branch"]) != str(t["branch"])):
            ok_t = false
    check(ok_t and cost_sum == 25 and Save.defaults().has("talents") and Save.data.get("talents", []) == [], "49.1", "talent tree data: 16 talents in 4 branches, chains valid, 25 tokens total, save default []")
    Save.data["rebirth"]["tokens"] = 5
    var b_noreq: bool = Save.buy_talent("t_might2")
    var b1: bool = Save.buy_talent("t_might1")
    var b_dup: bool = Save.buy_talent("t_might1")
    check(not b_noreq and b1 and not b_dup and Save.has_talent("t_might1") and Save.rebirth_tokens() == 4, "49.2", "buy_talent: needs the previous tier, spends 1 token, no double-buy")
    var b2: bool = Save.buy_talent("t_might2")
    var b3: bool = Save.buy_talent("t_might3")
    var b4: bool = Save.buy_talent("t_might4")
    check(b2 and b3 and not b4 and Save.rebirth_tokens() == 1 and Save.has_talent("t_might3") and not Save.has_talent("t_might4"), "49.3", "talent chain: unlocks in order, denied when tokens run out (1 left)")
    var back: int = Save.respec_talents()
    check(back == 4 and Save.talent_count() == 0 and Save.rebirth_tokens() == 5, "49.4", "respec refunds every spent token (%d) and clears the tree" % back)
    Save.data["rebirth"]["tokens"] = 30
    Save.buy_talent("t_might1")
    Save.buy_talent("t_spirit1")
    app.start_run({"no_boon": true, "stage": "clover_park", "chaos": false, "medal": 0, "mutators": [], "asc": 0})
    await frames(4)
    var r1 = app.run
    r1.hazard_t = 9999.0
    var d1: float = float(r1.player.dmg_mult)
    var rr_t: int = int(r1.player.rerolls)
    app.quit_to_title()
    await frames(2)
    Save.respec_talents()
    app.start_run({"no_boon": true, "stage": "clover_park", "chaos": false, "medal": 0, "mutators": [], "asc": 0})
    await frames(4)
    var r2 = app.run
    r2.hazard_t = 9999.0
    var d2: float = float(r2.player.dmg_mult)
    check(absf(d1 / d2 - 1.05) < 0.002 and rr_t == int(r2.player.rerolls) + 1, "49.5", "talents apply in runs: Sharpened Fangs +5%% damage, Second Wind +1 reroll (ratio %.3f)" % (d1 / d2))
    app.quit_to_title()
    await frames(2)
    Save.buy_talent("t_might1")
    Save.buy_talent("t_might2")
    Save.buy_talent("t_relic1")
    Save.buy_talent("t_relic2")
    app.start_run({"no_boon": true, "stage": "clover_park", "chaos": false, "medal": 0, "mutators": [], "asc": 0})
    await frames(4)
    var r3 = app.run
    r3.hazard_t = 9999.0
    var sw3 = null
    for w in r3.player.weapons:
        if str(w["id"]) == str(r3.player.start_weapon):
            sw3 = w
    check(sw3 != null and int(sw3["lvl"]) == 2 and r3.relics_taken.size() == 1 and r3.relic_rerolls == 2, "49.6", "Fresh Start = starter lv 2; Lucky Charm = 1 starting relic; Second Opinion = 2 relic rerolls")
    app.quit_to_title()
    await frames(2)
    Save.buy_talent("t_relic3")
    Save.buy_talent("t_relic4")
    check(absf(Save.talent_sum("greater") - 0.15) < 0.001 and absf(Save.talent_sum("relic_power") - 0.20) < 0.001, "49.7", "Greater Fortune (+15%%) and Relic Mastery (+20%%) register in talent_sum")
    app.start_run({"no_boon": true, "stage": "clover_park", "chaos": false, "medal": 0, "mutators": [], "asc": 0})
    await frames(4)
    var r4 = app.run
    r4.hazard_t = 9999.0
    r4.relics_taken.clear()
    r4.boon_dmg = 1.0
    r4._apply_relic("whetstone", 1.0)
    check(absf(r4.boon_dmg - 1.12) < 0.001, "49.8", "Relic Mastery: Whetstone +10%% becomes +12%% (boon_dmg %.3f)" % r4.boon_dmg)
    app.quit_to_title()
    await frames(2)
    Save.data["stages"]["best"]["inferno_peak"] = {"cleared": true, "best_time": 100.0}
    var tk0: int = Save.rebirth_tokens()
    var rbk: bool = Save.do_rebirth()
    check(rbk and Save.has_talent("t_might1") and Save.has_talent("t_relic4") and Save.rebirth_tokens() == tk0 + 1 and Save.rebirth_level() == 1, "49.9", "talents survive Rebirth (kept across the reset, +1 token for rebirthing)")
    Save.data["rebirth"]["tokens"] = 3
    app.screens.upg_tab = "talents"
    app.goto("upgrades")
    await frames(3)
    var tt: String = _gather_text(app.screens.content)
    check(app.screens.cur == "upgrades" and tt.contains("SUGARPOCALYPSE TALENT TREE") and tt.contains("MIGHT") and tt.contains("FORTUNE") and tt.contains("RELICS") and tt.contains("SPIRIT") and tt.contains("RESPEC") and tt.contains("Sharpened Fangs") and tt.contains("Talents"), "49.10", "Upgrades > Talents tab builds: tree header, 4 branches, nodes + RESPEC + the 6th tab")
    app.screens.upg_tab = "gear"
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)

func _t_features39() -> void:
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)
    Save.data["odyssey"] = {"active": true, "leg": 1, "carry": {"starter": "gumdrop", "weapons": [["gumdrop", 2, 0], ["prism", 4, 1]], "passives": {}, "relics": ["whetstone"]}, "best_leg": 1, "clears": 0, "runs": 1}
    var opts: Array = Save.odyssey_camp_opts(1)
    check(opts.size() == 3 and str(opts[0]["id"]) == "repair" and str(opts[1]["id"]) == "relic" and str(opts[2]["id"]) == "coins" and str(opts[0]["desc"]).contains("Gumdrop") and str(opts[0]["desc"]).contains("Lv 2 -> Lv 3"), "50.1", "Odyssey camp offers 3 gifts (repair targets the lowest weapon: %s)" % str(opts[0]["desc"]))
    var m1: String = Save.odyssey_camp_apply("repair", 1)
    var cw: Array = Save.odyssey_state()["carry"]["weapons"]
    check(int(cw[0][1]) == 3 and m1.contains("Lv 3") and int(cw[1][1]) == 4, "50.2", "Field Repairs: lowest carried weapon +1 level (%s)" % m1)
    var m2: String = Save.odyssey_camp_apply("relic", 1)
    var cr: Array = Save.odyssey_state()["carry"]["relics"]
    check(cr.size() == 2 and cr.has("whetstone") and str(cr[1]) != "whetstone" and D.RELICS.has(str(cr[1])) and m2.contains("Relic gained"), "50.3", "Relic Satchel: adds a new relic to the carried build (%s)" % m2)
    var cc0: int = Save.coins()
    var m3: String = Save.odyssey_camp_apply("coins", 1)
    check(Save.coins() == cc0 + 150 + 60 * 1 and m3 == "+210 coins", "50.4", "War Chest pays 150 + 60/leg coins (%s)" % m3)
    app._camp_stats = {"odyssey": 1, "win": true}
    app.quit_to_title()
    await frames(3)
    var ctxt: String = _gather_text(app.overlays.pick_box) if app.overlays.pick_box != null else ""
    var camp_on: bool = app.overlays.state() == "pick" and ctxt.contains("ODYSSEY CAMP") and ctxt.contains("War Chest")
    var cc1: int = Save.coins()
    app.overlays._on_pick2_pressed(2)
    await frames(2)
    check(camp_on and app.overlays.state() == "" and Save.coins() == cc1 + 150 + 60 * 1 and app.screens.cur == "title", "50.5", "dismissing an Odyssey leg-win result shows the ODYSSEY CAMP pick; War Chest pays out and closes it")
    Save.reset_progress()
    app.quit_to_title()
    await frames(2)

func _t_corrupt() -> void:
    Save.reset_progress()
    Save.add_coins(777)
    Save.save_now()
    var f := FileAccess.open(Save.path, FileAccess.WRITE)
    f.store_string("{ this is not json !!! ")
    f.close()
    var cb0: int = Save.corrupt_backups
    Save.load_game()
    check(Save.corrupt_backups == cb0 + 1, "10.1", "corrupt save backed up")
    check(Save.coins() == 0 and Save.data["missions"]["list"].size() == 3, "10.2", "defaults restored after corrupt save")
    var f2 := FileAccess.open(Save.path, FileAccess.WRITE)
    f2.store_string("{\"version\": 1, \"coins\": 123}")
    f2.close()
    Save.load_game()
    check(Save.coins() == 123 and Save.data.has("cheats") and Save.data["stats"].has("runs"), "10.3", "defaults-merge fills missing keys")

func _t_soak() -> void:
    Save.reset_progress()
    app.start_run()
    await frames(4)
    var run = app.run
    Save.set_cheat("god", true)
    for k in 190:
        run.debug_spawn("chonk", -330.0 + float(k % 38) * 18.0, -300.0 + float(k / 38) * 56.0)
    for k in 160:
        run.debug_spawn("wobble", -330.0 + float(k % 40) * 17.0, -300.0 + float(k / 40) * 56.0)
    run.debug_reset_weapons("gumdrop", true)
    run.player.add_weapon("moon", 5)
    run.player.evolve_weapon("moon")
    run.player.add_weapon("petal", 5)
    run.player.evolve_weapon("petal")
    run.player.dmg_mult = 0.02
    await _run_for(run, 0.6)
    var t0 := Time.get_ticks_usec()
    var n := 180
    await _run_for(run, float(n) / 60.0)
    var ms := float(Time.get_ticks_usec() - t0) / 1000.0 / float(n)
    check(run.ecount > 100, "11.1", "soak: %d enemies active, %d bullets" % [run.ecount, run.bcount])
    print("   soak avg frame: %.2f ms (headless CPU time)" % ms)
    await shot("soak")
    Save.set_cheat("god", false)

