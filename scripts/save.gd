extends Node
## Autoload "Save": persistent progress, meta economy, dailies, achievements and cheat flags.

const D = preload("res://scripts/data.gd")

var path := "user://save.json"
var data: Dictionary = {}
var dirty := false
var _save_t := 0.0
var selftest := false
var corrupt_backups := 0
## True when running on a phone/tablet (native or mobile browser) - gates the touch-only UI.
var mobile := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var args := OS.get_cmdline_user_args()
    selftest = args.has("--selftest")
    mobile = _detect_mobile()
    if selftest:
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://selftest"))
        path = "user://selftest/save.json"
    data = defaults()

## Phones/tablets: native mobile builds, mobile web feature tags, or (for iPadOS Safari in
## desktop-mode) a mobile user agent / Mac + touch points check via JavaScriptBridge.
static func _detect_mobile() -> bool:
    if OS.has_feature("mobile"):
        return true
    if OS.has_feature("web_android") or OS.has_feature("web_ios"):
        return true
    if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
        var jb = Engine.get_singleton("JavaScriptBridge")
        if jb != null:
            var ua: String = str(jb.call("eval", "navigator.userAgent || ''"))
            if ua.contains("Android") or ua.contains("iPhone") or ua.contains("iPad") or ua.contains("iPod"):
                return true
            if ua.contains("Macintosh") and float(jb.call("eval", "navigator.maxTouchPoints || 0")) > 1.0:
                return true
    return false

func _process(delta: float) -> void:
    if dirty:
        _save_t -= delta
        if _save_t <= 0.0:
            save_now()

func _exit_tree() -> void:
    if dirty and not data.is_empty():
        save_now()

func defaults() -> Dictionary:
    var gear := {}
    for g in D.GEAR_ORDER:
        gear[g] = 0
    return {
        "version": 1,
        "coins": 0,
        "heroes": {"unlocked": ["pip"], "selected": "pip"},
        "stages": {"unlocked": ["clover_park"], "selected": "clover_park", "best": {}, "medal_pick": {}, "asc_pick": {}},
        "training": {},
        "mastery": {},
        "skins": {},
        "items": {},
        "items_eq": {},
        "items_star": {},
        "skins_owned": {},
        "trials": {},
        "pet_xp": {},
        "endless": {"key": "", "best": 0},
        "comp_claimed": [],
        "starter_pick": {},
        "dgauntlet": {"date": ""},
        "kill_chest": {"claimed": 0},
        "daily_gift": {"date": "", "streak": 0},
        "rush": {"best_time": 0.0, "wins": 0, "tiers": {}},
        "blitz": {"best": 0},
        "odyssey": {"active": false, "leg": 0, "carry": {}, "best_leg": 0, "clears": 0, "runs": 0},
        "boards": {},
        "hero_boards": {},
        "history": [],
        "challenge": {"date": "", "done": false},
        "weekly": {"key": "", "done": false},
        "contracts": {"key": "", "list": []},
        "merchant": {"date": "", "bought": []},
        "weapon_kills": {},
        "weapon_wins": {},
        "quests": [],
        "talents": [],
        "trinket_lv": {},
        "ending": false,
        "title": "",
        "speedrun": {"best_time": 0.0},
        "wquests": {"key": "", "list": []},
        "rumble": {"date": "", "best_time": 0.0, "wins": 0},
        "rebirth": {"level": 0, "tokens": 0, "perks": {}},
        "gear": gear,
        "trinkets": {"unlocked": [], "equipped": []},
        "chests": {"opened": {"wood": 0, "silver": 0, "gold": 0}, "pity": 0, "history": []},
        "missions": {"date": "", "list": [], "bonus_claimed": false},
        "achievements": {},
        "stats": {"runs": 0, "kills": 0, "coins_earned": 0, "coins_spent": 0, "boss_kills": 0,
            "elites": 0, "evolutions": 0, "chests_opened": 0, "dailies_done": 0, "best_level": 0,
            "best_od": 0, "daily_runs": 0, "chaos_clears": 0, "training_max": 0, "mastery_max": 0, "rush_wins": 0,
            "items_owned": 0, "item_max_level": 0, "wm_max": 0, "asc_best": 0,
            "fusions": 0, "pacts_max": 0, "sandbox_runs": 0, "rumble_wins": 0, "relics_max": 0, "trinket_lv_max": 1},
        "settings": {"music": 0.8, "sfx": 0.9, "shake": true, "damage_numbers": true, "joystick": "dynamic", "chaos": false, "fullscreen": false, "vibration": true, "pet": "", "mutators": [], "tutorial_done": false, "hints": true, "text_scale": 1.0, "recent_seeds": [], "colorblind": false, "reduce_flash": false, "auto_pick": false, "keys": {}, "left_handed": false, "low_fx": false, "speedrun": false, "ng": false, "render_scale": 1.0, "trinket_presets": [[], []], "joy_scale": "normal"},
        "cheats": {"god": false, "one_hit": false, "xp_mult": 1, "gold_mult": 1, "game_speed": 1.0, "unlock_all": false},
    }

func _merge(src: Dictionary, def: Dictionary) -> Dictionary:
    for k in def:
        var dv = def[k]
        if not src.has(k):
            src[k] = dv
            continue
        var sv = src[k]
        var td := typeof(dv)
        var ts := typeof(sv)
        if td == TYPE_DICTIONARY and ts == TYPE_DICTIONARY:
            src[k] = _merge(sv, dv)
        elif (td == TYPE_INT or td == TYPE_FLOAT) and (ts == TYPE_INT or ts == TYPE_FLOAT):
            src[k] = int(sv) if td == TYPE_INT else float(sv)
        elif td != ts:
            src[k] = dv
    return src


func load_game() -> void:
    data = defaults()
    if not FileAccess.file_exists(path):
        ensure_daily()
        save_now()
        return
    var f := FileAccess.open(path, FileAccess.READ)
    if f == null:
        ensure_daily()
        return
    var txt := f.get_as_text()
    f.close()
    var jp := JSON.new()
    var jerr := jp.parse(txt)
    var parsed = jp.data if jerr == OK else null
    if typeof(parsed) != TYPE_DICTIONARY:
        _backup_corrupt()
        ensure_daily()
        save_now()
        return
    data = _merge(parsed, defaults())
    ensure_daily()

func _backup_corrupt() -> void:
    corrupt_backups += 1
    var bak := path.replace(".json", ".corrupt-%d.json" % int(Time.get_unix_time_from_system()))
    DirAccess.rename_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(bak))
    print("[Save] corrupt save backed up to ", bak)

func save_now() -> void:
    var f := FileAccess.open(path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(data))
        f.close()
    dirty = false

func touch() -> void:
    dirty = true
    _save_t = 1.5

# ------------------------------------------------------------ save export / import
## Full save as a single JSON string (for clipboard / file backups - especially handy on the web build).
func export_text() -> String:
    save_now()
    return JSON.stringify(data)

## Import a save from JSON text. Returns false if the text isn't a valid Horde!.io save.
func import_text(txt: String) -> bool:
    if txt.strip_edges() == "":
        return false
    var jp := JSON.new()
    if jp.parse(txt) != OK:
        return false
    var parsed = jp.data
    if typeof(parsed) != TYPE_DICTIONARY:
        return false
    if not parsed.has("version") or not parsed.has("settings") or not parsed.has("stages"):
        return false
    data = _merge(parsed, defaults())
    ensure_daily()
    save_now()
    return true

# ------------------------------------------------------------ coins
func coins() -> int:
    return int(data["coins"])

func add_coins(n: int) -> void:
    data["coins"] = coins() + n
    data["stats"]["coins_earned"] = int(data["stats"]["coins_earned"]) + n
    touch()

func spend(n: int) -> bool:
    if coins() < n:
        return false
    data["coins"] = coins() - n
    data["stats"]["coins_spent"] = int(data["stats"]["coins_spent"]) + n
    touch()
    return true

# ------------------------------------------------------------ heroes & stages
func hero_unlocked(id: String) -> bool:
    return data["heroes"]["unlocked"].has(id) or bool(data["cheats"].get("unlock_all", false))

func hero_selected() -> String:
    return str(data["heroes"]["selected"])

func select_hero(id: String) -> bool:
    if not hero_unlocked(id):
        return false
    data["heroes"]["selected"] = id
    touch()
    return true

func unlock_hero(id: String) -> bool:
    if hero_unlocked(id):
        return false
    if not spend(int(D.hero(id)["cost"])):
        return false
    data["heroes"]["unlocked"].append(id)
    check_achievements()
    touch()
    return true

## Chapter progression: a stage is unlocked by CLEARING the stage before it (no coin cost).
func stage_unlocked(id: String) -> bool:
    if bool(data["cheats"].get("unlock_all", false)):
        return true
    if data["stages"]["unlocked"].has(id):
        return true
    var i := D.stage_index(id)
    if i <= 0:
        return true
    var sd: Dictionary = D.STAGES[i]
    if str(sd["id"]) != id:
        return true
    if bool(sd.get("mod", false)):
        var ua := str(sd.get("unlock_after", ""))
        return ua == "" or stage_cleared(ua)
    return stage_cleared(str(D.STAGES[i - 1]["id"]))

func stage_cleared(id: String) -> bool:
    return bool(data["stages"]["best"].get(id, {}).get("cleared", false))

## Name of the stage that must be cleared to unlock the given stage ("" for the first / unlocked).
func stage_requirement(id: String) -> String:
    var i := D.stage_index(id)
    if i <= 0 or stage_unlocked(id):
        return ""
    var sd: Dictionary = D.STAGES[i]
    if bool(sd.get("mod", false)):
        return str(D.stage(str(sd.get("unlock_after", "")))["name"])
    return str(D.STAGES[i - 1]["name"])

func stage_selected() -> String:
    return str(data["stages"]["selected"])

func select_stage(id: String) -> bool:
    if not stage_unlocked(id):
        return false
    data["stages"]["selected"] = id
    touch()
    return true

var pending_unlock := ""

## Adds a stage to the unlocked list (used by cheats / legacy saves). No coin cost.
func unlock_stage(id: String) -> bool:
    if data["stages"]["unlocked"].has(id):
        return false
    data["stages"]["unlocked"].append(id)
    touch()
    return true

func take_pending_unlock() -> String:
    var u := pending_unlock
    pending_unlock = ""
    return u

func stage_best(id: String) -> Dictionary:
    return data["stages"]["best"].get(id, {"cleared": false, "best_time": 0.0})

func mark_stage_cleared(id: String, t: float) -> void:
    var bests: Dictionary = data["stages"]["best"]
    var b: Dictionary = bests.get(id, {"cleared": false, "best_time": 0.0})
    if not bool(b.get("cleared", false)) or float(b.get("best_time", 0.0)) <= 0.0 or t < float(b.get("best_time", 0.0)):
        b["best_time"] = t
    b["cleared"] = true
    bests[id] = b
    var i := D.stage_index(id)
    if i >= 0 and i + 1 < D.STAGES.size():
        var nid: String = str(D.STAGES[i + 1]["id"])
        if not data["stages"]["unlocked"].has(nid):
            data["stages"]["unlocked"].append(nid)
            pending_unlock = nid
            data["stages"]["unseen_unlock"] = nid
    touch()

# ------------------------------------------------------------ training / chaos / challenge / rebirth
func train_level(id: String) -> int:
    return int(data["training"].get(id, 0))

func buy_training(id: String) -> bool:
    if not hero_unlocked(id):
        return false
    var lvl := train_level(id)
    if lvl >= D.TRAIN_MAX:
        return false
    if not spend(train_price(id)):
        return false
    data["training"][id] = lvl + 1
    data["stats"]["training_max"] = maxi(int(data["stats"]["training_max"]), lvl + 1)
    check_achievements()
    touch()
    return true

func training_mult(id: String) -> float:
    return 1.0 + D.TRAIN_STEP * float(train_level(id))

## Pacing gates: mutators open after clearing Brick Boulevard, Chaos after Sunny Dunes.
func mutators_unlocked() -> bool:
    return stage_cleared("brick_boulevard") or bool(cheat("unlock_all", false))

func chaos_unlocked() -> bool:
    return stage_cleared("sunny_dunes") or bool(cheat("unlock_all", false))

func chaos_on() -> bool:
    return bool(setting("chaos", false)) and chaos_unlocked()

func set_chaos(v: bool) -> void:
    if v and not chaos_unlocked():
        return
    set_setting("chaos", v)

## Lifetime-kill milestone chests: every 500 total kills pays a small coin reward
## (every 4th milestone - 2000 kills - pays double).
func check_kill_chests() -> Array:
    var out := []
    var total := int(data["stats"].get("kills", 0))
    var kc: Dictionary = data["kill_chest"]
    var claimed := int(kc.get("claimed", 0))
    var guard := 0
    while total >= (claimed + 1) * 500 and guard < 40:
        guard += 1
        claimed += 1
        var rew := 100
        if (claimed * 500) % 2000 == 0:
            rew += 100
        add_coins(rew)
        out.append("+%d coins" % rew)
    if claimed != int(kc.get("claimed", 0)):
        kc["claimed"] = claimed
        touch()
    return out

## First title-screen visit each day: a tiny chest (coins, sometimes a trinket).
func daily_gift_available() -> bool:
    return str(data["daily_gift"].get("date", "")) != today_str()

func claim_daily_gift() -> Dictionary:
    if not daily_gift_available():
        return {}
    var yd := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
    var ystr := "%04d-%02d-%02d" % [int(yd["year"]), int(yd["month"]), int(yd["day"])]
    var prev: String = str(data["daily_gift"].get("date", ""))
    var streak := int(data["daily_gift"].get("streak", 0))
    streak = (streak + 1) if prev == ystr else 1
    data["daily_gift"]["date"] = today_str()
    data["daily_gift"]["streak"] = streak
    var rw := {"streak": streak}
    var pool := []
    for tid in D.TRINKET_ORDER:
        if not trinket_unlocked(tid):
            pool.append(tid)
    if not pool.is_empty() and (randi() % 100) < 25:
        var tid2 := str(pool[randi() % pool.size()])
        data["trinkets"]["unlocked"].append(tid2)
        rw["kind"] = "trinket"
        rw["name"] = str(D.TRINKETS[tid2]["name"])
    else:
        var cg := 60 + randi() % 61 + mini(streak, 7) * 10
        add_coins(cg)
        rw["kind"] = "coins"
        rw["coins"] = cg
    touch()
    return rw

func daily_challenge() -> Dictionary:
    ensure_daily()
    var today := today_str()
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-challenge:" + today)
    var stgs: Array = data["stages"]["unlocked"].duplicate()
    if stgs.is_empty():
        stgs = ["clover_park"]
    var sid: String = str(stgs[rng.randi_range(0, stgs.size() - 1)])
    var hs: Array = data["heroes"]["unlocked"].duplicate()
    if hs.is_empty():
        hs = ["pip"]
    var hid: String = str(hs[rng.randi_range(0, hs.size() - 1)])
    var done: bool = data["challenge"].get("date", "") == today and bool(data["challenge"].get("done", false))
    return {"date": today, "stage": sid, "hero": hid, "chaos": true, "done": done}

func claim_daily_challenge() -> bool:
    var today := today_str()
    if data["challenge"].get("date", "") == today and bool(data["challenge"].get("done", false)):
        return false
    data["challenge"] = {"date": today, "done": true}
    data["stats"]["daily_runs"] = int(data["stats"]["daily_runs"]) + 1
    add_coins(D.DAILY_CHALLENGE_REWARD)
    check_achievements()
    touch()
    return true

# ------------------------------------------------------------ weekly challenge & contracts
func week_key() -> String:
    var d := Time.get_date_dict_from_system()
    var mo := int(d["month"])
    var day := int(d["day"])
    var cum := [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    var doy := int(cum[clampi(mo - 1, 0, 11)]) + day
    return "%d-w%d" % [int(d["year"]), int((doy - 1) / 7)]

## Best record for one Boss Rush tier: {"wins": int, "best_time": float}.
func rush_tier_rec(tier_id: String) -> Dictionary:
    var t: Dictionary = data["rush"].get("tiers", {})
    return t.get(tier_id, {"wins": 0, "best_time": 0.0})

## Weekly rotating event (deterministic per ISO-ish week, see D.WEVENTS).
func weekly_event() -> Dictionary:
    var h := absi(hash("sn-wevent:" + week_key()))
    return D.WEVENTS[h % D.WEVENTS.size()]

## Today's daily event (deterministic per day, see D.DAILY_MODS).
func daily_modifier() -> Dictionary:
    var h := absi(hash("sn-dmod:" + today_str()))
    return D.DAILY_MODS[h % D.DAILY_MODS.size()]

## Odyssey: unlocked by clearing Eclipse Core; progress + carried build live in the save (checkpoint).
func odyssey_unlocked() -> bool:
    return bool(data["stages"]["best"].get("eclipse_core", {}).get("cleared", false))

func odyssey_state() -> Dictionary:
    return data["odyssey"]

func odyssey_start() -> void:
    data["odyssey"]["active"] = true
    data["odyssey"]["leg"] = 0
    data["odyssey"]["carry"] = {}
    touch()

func odyssey_abandon() -> void:
    data["odyssey"]["active"] = false
    data["odyssey"]["leg"] = 0
    data["odyssey"]["carry"] = {}
    touch()

## Odyssey camp (v0.40): after each leg the caravan offers 3 gifts - pick one.
func odyssey_camp_opts(leg: int) -> Array:
    var carry: Dictionary = data["odyssey"].get("carry", {})
    var out := []
    var ws: Array = carry.get("weapons", [])
    var low_i := -1
    var low_l := 99
    for i in ws.size():
        var e: Array = ws[i]
        if e.size() >= 2 and int(e[1]) < 5 and int(e[1]) < low_l:
            low_l = int(e[1])
            low_i = i
    if low_i >= 0 and D.WEAPONS.has(str(ws[low_i][0])):
        out.append({"id": "repair", "title": "Field Repairs", "desc": "%s: Lv %d -> Lv %d" % [str(D.WEAPONS[str(ws[low_i][0])]["name"]), low_l, low_l + 1], "icon": "w_spire", "color": Color("ff9f43"), "label": "TAKE"})
    else:
        out.append({"id": "repair", "title": "Spoils of War", "desc": "+%d coins" % (120 + 40 * leg), "icon": "p_purse", "color": Color("ff9f43"), "label": "TAKE"})
    var owned: Array = carry.get("relics", [])
    var pool := []
    for rid in D.RELIC_ORDER:
        if not owned.has(rid):
            pool.append(rid)
    if pool.is_empty():
        out.append({"id": "relic", "title": "Spare Satchel", "desc": "+150 coins", "icon": "p_purse", "color": Color("9b5de5"), "label": "TAKE"})
    else:
        var rid0: String = str(pool[absi(hash("camp:%d:%s" % [leg, str(owned)])) % pool.size()])
        out.append({"id": "relic", "title": "Relic Satchel", "desc": "Take %s for the rest of the Odyssey" % str(D.RELICS[rid0]["name"]), "icon": str(D.RELICS[rid0]["icon"]), "color": Color("9b5de5"), "label": "TAKE"})
    out.append({"id": "coins", "title": "War Chest", "desc": "+%d coins" % (150 + 60 * leg), "icon": "p_purse", "color": Color("ffd23f"), "label": "TAKE"})
    return out

func odyssey_camp_apply(id: String, leg: int) -> String:
    var od: Dictionary = data["odyssey"]
    if typeof(od.get("carry", null)) != TYPE_DICTIONARY:
        od["carry"] = {}
    var carry: Dictionary = od["carry"]
    var msg := ""
    if id == "repair":
        var ws: Array = carry.get("weapons", [])
        var low_i := -1
        var low_l := 99
        for i in ws.size():
            var e: Array = ws[i]
            if e.size() >= 2 and int(e[1]) < 5 and int(e[1]) < low_l:
                low_l = int(e[1])
                low_i = i
        if low_i >= 0:
            ws[low_i][1] = low_l + 1
            carry["weapons"] = ws
            msg = "%s upgraded to Lv %d" % [str(D.WEAPONS[str(ws[low_i][0])]["name"]), low_l + 1]
        else:
            var c1: int = 120 + 40 * leg
            add_coins(c1)
            msg = "+%d coins" % c1
    elif id == "relic":
        var owned: Array = carry.get("relics", [])
        var pool := []
        for rid in D.RELIC_ORDER:
            if not owned.has(rid):
                pool.append(rid)
        if pool.is_empty():
            add_coins(150)
            msg = "+150 coins"
        else:
            var rid1: String = str(pool[absi(hash("camp:%d:%s" % [leg, str(owned)])) % pool.size()])
            owned.append(rid1)
            carry["relics"] = owned
            msg = "Relic gained: %s" % str(D.RELICS[rid1]["name"])
    elif id == "coins":
        var c3: int = 150 + 60 * leg
        add_coins(c3)
        msg = "+%d coins" % c3
    od["carry"] = carry
    touch()
    return msg

## Stage id whose "new stage unlocked" scene hasn't been shown yet (consumed on read).
func take_unseen_unlock() -> String:
    var u := str(data["stages"].get("unseen_unlock", ""))
    if u != "":
        data["stages"].erase("unseen_unlock")
        touch()
    return u

func ensure_weekly() -> void:
    var wk := week_key()
    if data["weekly"].get("key", "") == wk and not data["contracts"].get("list", []).is_empty():
        return
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-week:" + wk)
    data["weekly"] = {"key": wk, "done": false}
    if str(data.get("endless", {}).get("key", "")) != wk:
        data["endless"] = {"key": wk, "best": 0}
    var stgs: Array = data["stages"]["unlocked"].duplicate()
    if stgs.is_empty():
        stgs = ["clover_park"]
    var sid: String = str(stgs[rng.randi_range(0, stgs.size() - 1)])
    data["weekly"]["stage"] = sid
    var hs: Array = data["heroes"]["unlocked"].duplicate()
    if hs.is_empty():
        hs = ["pip"]
    data["weekly"]["hero"] = str(hs[rng.randi_range(0, hs.size() - 1)])
    var pool := D.CONTRACT_TEMPLATES.duplicate()
    var list := []
    for i in 3:
        var pick: int = rng.randi_range(0, pool.size() - 1)
        var tpl: Dictionary = pool[pick]
        pool.remove_at(pick)
        var cid: String = str(tpl["id"])
        var entry := {"id": cid, "param": "", "target": 1, "progress": 0.0, "claimed": false}
        if cid == "kills" or cid == "overdrive" or cid == "kills_weapon":
            var step: int = int(tpl["step"])
            var steps: int = int((int(tpl["max"]) - int(tpl["min"])) / step) + 1
            entry["target"] = int(tpl["min"]) + rng.randi_range(0, steps - 1) * step
        if cid == "kills_weapon":
            entry["param"] = str(D.WEAPON_ORDER[rng.randi_range(0, D.WEAPON_ORDER.size() - 1)])
        elif cid == "clear_stage":
            entry["param"] = sid
        list.append(entry)
    data["contracts"] = {"key": wk, "list": list}
    touch()

func weekly_challenge() -> Dictionary:
    ensure_daily()
    ensure_weekly()
    var w: Dictionary = data["weekly"]
    return {"key": str(w.get("key", "")), "stage": str(w.get("stage", "clover_park")), "hero": str(w.get("hero", "pip")), "chaos": true, "done": bool(w.get("done", false))}

func claim_weekly_challenge() -> bool:
    ensure_weekly()
    if bool(data["weekly"].get("done", false)):
        return false
    data["weekly"]["done"] = true
    add_coins(D.WEEKLY_REWARD)
    touch()
    return true

func contract_event(cid: String, param: String, value: float) -> void:
    var lst: Array = data["contracts"].get("list", [])
    var changed := false
    for e in lst:
        if bool(e.get("claimed", false)) or str(e["id"]) != cid:
            continue
        if str(e["param"]) != "" and str(e["param"]) != param:
            continue
        e["progress"] = minf(float(e["target"]), float(e["progress"]) + value)
        changed = true
    if changed:
        touch()

func claim_contract(idx: int) -> bool:
    var lst: Array = data["contracts"].get("list", [])
    if idx < 0 or idx >= lst.size():
        return false
    var e: Dictionary = lst[idx]
    if bool(e.get("claimed", false)) or float(e["progress"]) < float(e["target"]):
        return false
    e["claimed"] = true
    data["rebirth"]["tokens"] = rebirth_tokens() + 1
    touch()
    return true

func contract_text(e: Dictionary) -> String:
    var tpl := {}
    for t in D.CONTRACT_TEMPLATES:
        if str(t["id"]) == str(e["id"]):
            tpl = t
            break
    var txt: String = str(tpl.get("text", str(e["id"])))
    match str(e["id"]):
        "kills", "overdrive":
            return txt % int(e["target"])
        "kills_weapon":
            var wname: String = str(D.WEAPONS.get(str(e["param"]), {}).get("name", str(e["param"])))
            return txt % [int(e["target"]), wname]
        "clear_stage":
            return txt % str(D.stage(str(e["param"]))["name"])
    return txt

# ------------------------------------------------------------ traveling merchant
func ensure_merchant() -> void:
    var today := today_str()
    if data["merchant"].get("date", "") != today:
        data["merchant"] = {"date": today, "bought": []}

func merchant_offers() -> Array:
    ensure_merchant()
    var today := today_str()
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-merch:" + today)
    var bought: Array = data["merchant"].get("bought", [])
    var out := []
    var total := 0.0
    for id in D.ITEM_ORDER:
        total += float(D.ITEM_RARITY_W[int(D.ITEMS[id]["rar"])])
    var r := rng.randf() * total
    var item_id: String = D.ITEM_ORDER[0]
    for id in D.ITEM_ORDER:
        r -= float(D.ITEM_RARITY_W[int(D.ITEMS[id]["rar"])])
        if r <= 0.0:
            item_id = id
            break
    var item_cost: int = [90, 200, 450, 1100][int(D.ITEMS[item_id]["rar"])]
    out.append({"kind": "item", "id": item_id, "cost": item_cost, "done": bought.has(0),
        "text": "Item: %s (%s)" % [str(D.ITEMS[item_id]["name"]), str(D.ITEM_RARITY_NAMES[int(D.ITEMS[item_id]["rar"])])], "icon": str(D.ITEMS[item_id]["icon"])})
    var gid: String = str(D.GEAR_ORDER[rng.randi_range(0, D.GEAR_ORDER.size() - 1)])
    var gl := gear_level(gid)
    if gl < int(D.GEAR[gid]["max"]):
        var gcost: int = int(round(float(gear_price(gid, gl)) * 0.7 / 10.0)) * 10
        out.append({"kind": "gear", "id": gid, "cost": maxi(10, gcost), "done": bought.has(1),
            "text": "Gear: %s Lv %d (30%% off)" % [str(D.GEAR[gid]["name"]), gl + 1], "icon": str(D.GEAR[gid]["icon"])})
    else:
        out.append({"kind": "coins", "id": "", "amount": 500, "cost": 350, "done": bought.has(1),
            "text": "500 coins for 350", "icon": "p_purse"})
    var locked_t := []
    for t in D.TRINKET_ORDER:
        if not trinket_unlocked(t):
            locked_t.append(t)
    if locked_t.is_empty():
        out.append({"kind": "coins", "id": "", "amount": 900, "cost": 600, "done": bought.has(2),
            "text": "900 coins for 600", "icon": "p_purse"})
    else:
        var tid: String = str(locked_t[rng.randi_range(0, locked_t.size() - 1)])
        out.append({"kind": "trinket", "id": tid, "cost": 800, "done": bought.has(2),
            "text": "Trinket: %s" % str(D.TRINKETS[tid]["name"]), "icon": str(D.TRINKETS[tid]["icon"])})
    return out

func buy_merchant(idx: int) -> bool:
    var offers := merchant_offers()
    if idx < 0 or idx >= offers.size():
        return false
    var o: Dictionary = offers[idx]
    if bool(o["done"]):
        return false
    if not spend(int(o["cost"])):
        return false
    match str(o["kind"]):
        "item":
            gain_item(str(o["id"]))
        "gear":
            var gid: String = str(o["id"])
            data["gear"][gid] = gear_level(gid) + 1
            check_achievements()
        "trinket":
            if not trinket_unlocked(str(o["id"])):
                data["trinkets"]["unlocked"].append(str(o["id"]))
        "coins":
            add_coins(int(o["amount"]))
    data["merchant"]["bought"].append(idx)
    touch()
    return true

func rebirth_level() -> int:
    return int(data["rebirth"].get("level", 0))

func can_rebirth() -> bool:
    return bool(data["stages"]["best"].get("inferno_peak", {}).get("cleared", false))

func rebirth_coin_mult() -> float:
    return 1.0 + 0.10 * float(rebirth_level())

func rebirth_stat_mult() -> float:
    return 1.0 + 0.05 * float(rebirth_level())

func do_rebirth() -> bool:
    if not can_rebirth():
        return false
    var old_rb: Dictionary = data.get("rebirth", {})
    var lvl := int(old_rb.get("level", 0)) + 1
    var tokens := int(old_rb.get("tokens", 0)) + 1
    var perks: Dictionary = old_rb.get("perks", {}).duplicate()
    var keep_settings: Dictionary = data["settings"].duplicate()
    var keep_talents: Array = data.get("talents", []).duplicate()
    var keep_trinkets = null
    if perks.has("vault"):
        keep_trinkets = data["trinkets"].duplicate(true)
    data = defaults()
    data["settings"] = keep_settings
    data["rebirth"] = {"level": lvl, "tokens": tokens, "perks": perks}
    data["talents"] = keep_talents
    if keep_trinkets != null:
        data["trinkets"] = keep_trinkets
    ensure_daily()
    check_achievements()
    save_now()
    return true

# ------------------------------------------------------------ sanctum / medals / mastery / skins
func rebirth_tokens() -> int:
    return int(data["rebirth"].get("tokens", 0))

func has_perk(id: String) -> bool:
    return bool(data["rebirth"].get("perks", {}).get(id, false))

func buy_sanctum(id: String) -> bool:
    if not D.SANCTUM.has(id) or has_perk(id):
        return false
    var cost: int = int(D.SANCTUM[id]["cost"])
    if rebirth_tokens() < cost:
        return false
    data["rebirth"]["tokens"] = rebirth_tokens() - cost
    data["rebirth"]["perks"][id] = true
    touch()
    return true

# ------------------------------------------------------------ sugarpocalypse talent tree (v0.40)
func has_talent(id: String) -> bool:
    return data.get("talents", []).has(id)

func talent_count() -> int:
    return data.get("talents", []).size()

## Sum of one effect key over every owned talent (e.g. "dmg" -> 0.15 for +15%).
func talent_sum(key: String) -> float:
    var total := 0.0
    for tid in data.get("talents", []):
        if D.TALENTS.has(str(tid)):
            total += float(D.TALENTS[str(tid)].get(key, 0.0))
    return total

func talent_req_ok(id: String) -> bool:
    var t: Dictionary = D.TALENTS.get(id, {})
    var req: String = str(t.get("req", ""))
    return req == "" or has_talent(req)

func buy_talent(id: String) -> bool:
    if not D.TALENTS.has(id) or has_talent(id) or not talent_req_ok(id):
        return false
    var cost: int = int(D.TALENTS[id]["cost"])
    if rebirth_tokens() < cost:
        return false
    data["rebirth"]["tokens"] = rebirth_tokens() - cost
    if not data.has("talents"):
        data["talents"] = []
    data["talents"].append(id)
    touch()
    return true

## Refund every spent talent token and clear the tree. Returns the refunded amount.
func respec_talents() -> int:
    var back := 0
    for tid in data.get("talents", []):
        if D.TALENTS.has(str(tid)):
            back += int(D.TALENTS[str(tid)]["cost"])
    data["talents"] = []
    data["rebirth"]["tokens"] = rebirth_tokens() + back
    touch()
    return back

func medal_pick(id: String) -> int:
    return int(data["stages"].get("medal_pick", {}).get(id, 0))

func cycle_medal_pick(id: String) -> int:
    var cur := medal_pick(id) + 1
    if cur > 3:
        cur = 0
    data["stages"]["medal_pick"][id] = cur
    touch()
    return cur

func medal_best(id: String) -> int:
    return int(data["stages"]["best"].get(id, {}).get("medal", 0))

func medal_reward_for(id: String, tier: int) -> int:
    var base: int = int(D.MEDAL_REWARD[tier - 1])
    return int(round(float(base) * (1.0 + 0.3 * float(D.stage_index(id)))))

func record_medal(id: String, tier: int) -> int:
    if tier <= 0 or tier > 3:
        return 0
    var bests: Dictionary = data["stages"]["best"]
    var b: Dictionary = bests.get(id, {"cleared": false, "best_time": 0.0})
    var old := int(b.get("medal", 0))
    b["cleared"] = true
    if tier <= old:
        bests[id] = b
        return 0
    b["medal"] = tier
    bests[id] = b
    var rew := medal_reward_for(id, tier)
    add_coins(rew)
    check_achievements()
    touch()
    return rew

func mastery_xp(id: String) -> int:
    return int(data["mastery"].get(id, 0))

func _mastery_level_for(xp: int) -> int:
    var lvl := 1
    for i in D.MASTERY_XP.size():
        if xp >= int(D.MASTERY_XP[i]):
            lvl = i + 1
    return lvl

func mastery_level(id: String) -> int:
    return _mastery_level_for(mastery_xp(id))

func skin_unlocked(id: String, idx: int) -> bool:
    if idx <= 0:
        return true
    if idx == 1:
        return mastery_level(id) >= 4
    if idx == 2:
        return mastery_level(id) >= 8
    if idx == 3:
        return data["skins_owned"].get(id, []).has(3)
    if idx == 4:
        return trial_done(id)
    return false

func buy_skin(id: String, idx: int) -> bool:
    if idx != 3 or str(D.hero(id)["id"]) != id or skin_unlocked(id, idx):
        return false
    if not spend(D.SKIN_SHOP_COST):
        return false
    var arr: Array = data["skins_owned"].get(id, [])
    if not arr.has(3):
        arr.append(3)
    data["skins_owned"][id] = arr
    touch()
    return true

# ------------------------------------------------------------ hero trials
func trial_stage(hero_id: String) -> String:
    var hi := 0
    for i in D.HEROES.size():
        if str(D.HEROES[i]["id"]) == hero_id:
            hi = i
            break
    return str(D.STAGES[hi % D.STAGES.size()]["id"])

func trial_done(hero_id: String) -> bool:
    return bool(data["trials"].get(hero_id, false))

func complete_trial(hero_id: String) -> bool:
    if trial_done(hero_id) or str(D.hero(hero_id)["id"]) != hero_id:
        return false
    data["trials"][hero_id] = true
    var arr: Array = data["skins_owned"].get(hero_id, [])
    if not arr.has(4):
        arr.append(4)
    data["skins_owned"][hero_id] = arr
    add_coins(500)
    touch()
    return true

# ------------------------------------------------------------ weapon affinity starters
func starter_options(hero_id: String) -> Array:
    var out := [str(D.hero(hero_id)["weapon"])]
    for wid in D.WEAPON_ORDER:
        if out.has(wid):
            continue
        if D.wm_level(int(data["weapon_kills"].get(wid, 0))) >= 3:
            out.append(wid)
    return out

func starter_pick(hero_id: String) -> String:
    var p := str(data["starter_pick"].get(hero_id, ""))
    if p != "" and starter_options(hero_id).has(p):
        return p
    return str(D.hero(hero_id)["weapon"])

func cycle_starter(hero_id: String) -> String:
    var opts := starter_options(hero_id)
    var cur := opts.find(starter_pick(hero_id))
    var nxt: String = str(opts[(cur + 1) % opts.size()])
    data["starter_pick"][hero_id] = nxt
    touch()
    return nxt

# ------------------------------------------------------------ compendium milestones
func comp_progress() -> Dictionary:
    var items_n := 0
    for id in D.ITEM_ORDER:
        if item_level(id) > 0:
            items_n += 1
    var heroes_n: int = data["heroes"]["unlocked"].size()
    var stages_n := 0
    for s in D.STAGES:
        if bool(data["stages"]["best"].get(str(s["id"]), {}).get("cleared", false)):
            stages_n += 1
    var pets_n := 0
    for pid in D.PET_ORDER:
        if pet_unlocked(pid):
            pets_n += 1
    var found: int = items_n + heroes_n + stages_n + pets_n
    var total: int = D.ITEM_ORDER.size() + D.HEROES.size() + D.STAGES.size() + D.PET_ORDER.size()
    return {"found": found, "total": total, "pct": int(floor(100.0 * float(found) / float(maxi(total, 1))))}

func check_compendium() -> Array:
    var claimed: Array = data["comp_claimed"]
    var out := []
    var pct: int = int(comp_progress()["pct"])
    for m in D.COMP_MILESTONES:
        if pct >= int(m) and not claimed.has(int(m)):
            claimed.append(int(m))
            var rw: Dictionary = D.COMP_REWARDS[int(m)]
            add_coins(int(rw.get("coins", 0)))
            var tk := int(rw.get("tokens", 0))
            if tk > 0:
                data["rebirth"]["tokens"] = rebirth_tokens() + tk
            out.append(int(m))
            touch()
    return out

# ------------------------------------------------------------ weekly endless / daily gauntlet / seeds
func weekly_endless() -> Dictionary:
    ensure_daily()
    var wk := week_key()
    var cur: Dictionary = data.get("endless", {"key": "", "best": 0})
    var best: int = int(cur.get("best", 0)) if str(cur.get("key", "")) == wk else 0
    return {"key": wk, "seed": "endless-" + wk, "best": best}

func record_endless(score: int) -> bool:
    var wk := week_key()
    var cur: Dictionary = data.get("endless", {"key": "", "best": 0})
    if str(cur.get("key", "")) != wk:
        cur = {"key": wk, "best": 0}
    var is_best: bool = score > int(cur.get("best", 0))
    if is_best:
        cur["best"] = score
    data["endless"] = cur
    touch()
    return is_best

func daily_plus_muts() -> Array:
    var today := today_str()
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-dplus:" + today)
    var pool := D.MUTATOR_ORDER.duplicate()
    var out := []
    for i in 2:
        var k: int = rng.randi_range(0, pool.size() - 1)
        out.append(str(pool[k]))
        pool.remove_at(k)
    return out

func daily_gauntlet_claimed() -> bool:
    return str(data.get("dgauntlet", {}).get("date", "")) == today_str()

func claim_daily_gauntlet() -> bool:
    if daily_gauntlet_claimed():
        return false
    data["dgauntlet"] = {"date": today_str()}
    data["rebirth"]["tokens"] = rebirth_tokens() + 1
    touch()
    return true

func note_seed(s: String) -> void:
    if s == "":
        return
    var arr: Array = data["settings"].get("recent_seeds", [])
    arr.erase(s)
    arr.push_front(s)
    while arr.size() > 5:
        arr.pop_back()
    data["settings"]["recent_seeds"] = arr
    touch()

func skin_selected(id: String) -> int:
    return int(data["skins"].get(id, 0))

func cycle_skin(id: String) -> bool:
    var cur := skin_selected(id)
    var nxt := (cur + 1) % D.SKIN_NAMES.size()
    if not skin_unlocked(id, nxt):
        nxt = 0
    data["skins"][id] = nxt
    touch()
    return true

func skin_tint(id: String) -> Color:
    return D.SKIN_COLORS[skin_selected(id)]

# ------------------------------------------------------------ items
func item_level(id: String) -> int:
    return int(data["items"].get(id, 0))

func item_equipped(slot: String) -> String:
    return str(data["items_eq"].get(slot, ""))

func equip_item(id: String) -> bool:
    if not D.ITEMS.has(id) or item_level(id) <= 0:
        return false
    data["items_eq"][str(D.ITEMS[id]["slot"])] = id
    touch()
    return true

func _note_item_stats(id: String) -> void:
    var st: Dictionary = data["stats"]
    st["items_owned"] = maxi(int(st["items_owned"]), data["items"].size())
    st["item_max_level"] = maxi(int(st["item_max_level"]), item_level(id))

func gain_item(id: String) -> Dictionary:
    if not D.ITEMS.has(id):
        return {"id": id, "new": false, "gain": 0, "refund": 0, "text": "?"}
    var nm: String = str(D.ITEMS[id]["name"])
    var lvl := item_level(id)
    if lvl <= 0:
        data["items"][id] = 1
        _note_item_stats(id)
        check_achievements()
        touch()
        return {"id": id, "new": true, "gain": 1, "refund": 0, "text": "New: %s (Lv 1)" % nm}
    if lvl >= D.ITEM_MAX:
        add_coins(60)
        touch()
        return {"id": id, "new": false, "gain": 0, "refund": 60, "text": "%s maxed! +60 coins" % nm}
    data["items"][id] = lvl + 1
    _note_item_stats(id)
    check_achievements()
    touch()
    return {"id": id, "new": false, "gain": 1, "refund": 0, "text": "%s +1 (Lv %d)" % [nm, lvl + 1]}

func roll_item(slot_filter: String = "") -> Dictionary:
    var total := 0.0
    for id in D.ITEM_ORDER:
        if slot_filter != "" and str(D.ITEMS[id]["slot"]) != slot_filter:
            continue
        total += float(D.ITEM_RARITY_W[int(D.ITEMS[id]["rar"])])
    if total <= 0.0:
        return gain_item(D.ITEM_ORDER[0])
    var r := randf() * total
    for id in D.ITEM_ORDER:
        if slot_filter != "" and str(D.ITEMS[id]["slot"]) != slot_filter:
            continue
        r -= float(D.ITEM_RARITY_W[int(D.ITEMS[id]["rar"])])
        if r <= 0.0:
            return gain_item(id)
    return gain_item(D.ITEM_ORDER[0])

func item_machine(n: int, focus: String = "") -> Dictionary:
    var cost: int = D.ITEM_PULL_COST if n <= 1 else D.ITEM_PULL10_COST
    if focus != "":
        cost = D.ITEM_PULL_COST_F if n <= 1 else D.ITEM_PULL10_COST_F
    if not spend(cost):
        return {}
    var parts := []
    var ids := []
    for i in n:
        var res: Dictionary = roll_item(focus)
        parts.append(str(res["text"]))
        ids.append(str(res.get("id", "")))
    touch()
    var txt := ", ".join(parts)
    if n > 1:
        txt = "%d pulls: %s" % [n, ", ".join(parts.slice(0, 4))]
        if parts.size() > 4:
            txt += " ..."
    return {"text": txt, "rolls": parts, "ids": ids}

func merge_item(fodder_id: String) -> int:
    var fl := item_level(fodder_id)
    if fl <= 0 or not D.ITEMS.has(fodder_id):
        return 0
    var slot: String = str(D.ITEMS[fodder_id]["slot"])
    var target_id := item_equipped(slot)
    if target_id == "" or target_id == fodder_id:
        return 0
    var tl := item_level(target_id)
    if tl <= 0 or tl >= D.ITEM_MAX:
        return 0
    var gain: int = mini(fl, D.ITEM_MAX - tl)
    data["items"][target_id] = tl + gain
    data["items"].erase(fodder_id)
    _note_item_stats(target_id)
    check_achievements()
    touch()
    return gain

func merge_all(slot: String) -> int:
    var target_id := item_equipped(slot)
    if target_id == "":
        return 0
    var tl := item_level(target_id)
    if tl <= 0 or tl >= D.ITEM_MAX:
        return 0
    var fed := 0
    for id in D.ITEM_ORDER:
        if id == target_id or str(D.ITEMS[id]["slot"]) != slot:
            continue
        var lv := item_level(id)
        if lv > 0:
            fed += lv
            data["items"].erase(id)
    if fed <= 0:
        return 0
    var gain: int = mini(fed, D.ITEM_MAX - tl)
    data["items"][target_id] = tl + gain
    _note_item_stats(target_id)
    check_achievements()
    touch()
    return gain

func item_bonus() -> Dictionary:
    var out := {}
    var legendaries := 0
    for slot in D.ITEM_SLOTS:
        var id := item_equipped(slot)
        if id == "" or item_level(id) <= 0 or not D.ITEMS.has(id):
            continue
        var st: Dictionary = D.ITEMS[id]["stats"]
        var lvl := float(item_level(id)) * (1.0 + 0.15 * float(item_star(id)))
        for k in st:
            out[k] = float(out.get(k, 0.0)) + float(st[k]) * lvl
        if int(D.ITEMS[id]["rar"]) == 3:
            legendaries += 1
    for tier in D.ITEM_SET_BONUS:
        if legendaries >= int(tier):
            var sb: Dictionary = D.ITEM_SET_BONUS[tier]
            for k in sb:
                out[k] = float(out.get(k, 0.0)) + float(sb[k])
    for set_id in D.ITEM_SET_ORDER:
        if item_set_count(set_id) >= 2:
            var b2: Dictionary = D.ITEM_SETS[set_id]["b2"]
            for k2 in b2:
                out[k2] = float(out.get(k2, 0.0)) + float(b2[k2])
    return out

## How many pieces of a named item set are equipped right now?
func item_set_count(set_id: String) -> int:
    if not D.ITEM_SETS.has(set_id):
        return 0
    var n := 0
    for id in D.ITEM_SETS[set_id]["pieces"]:
        var slot: String = str(D.ITEMS[id]["slot"])
        if item_equipped(slot) == id and item_level(id) > 0:
            n += 1
    return n

## Active 4-piece set procs for the current equipment (read by run.gd / player.gd).
func item_set_procs() -> Array:
    var out := []
    for set_id in D.ITEM_SET_ORDER:
        if item_set_count(set_id) >= 4:
            out.append(str(D.ITEM_SETS[set_id]["proc"]))
    return out

## Lines shown on the Items screen: legendary tiers + named set progress.
func item_set_lines_all() -> Array:
    var lines := item_set_lines()
    for set_id in D.ITEM_SET_ORDER:
        var sd: Dictionary = D.ITEM_SETS[set_id]
        var n := item_set_count(set_id)
        lines.append("%s (%d/4): %s | %s" % [str(sd["name"]), n, str(sd["b2_text"]), str(sd["proc_text"])])
    return lines

func equipped_legendaries() -> int:
    var n := 0
    for slot in D.ITEM_SLOTS:
        var id := item_equipped(slot)
        if id != "" and item_level(id) > 0 and D.ITEMS.has(id) and int(D.ITEMS[id]["rar"]) == 3:
            n += 1
    return n

func item_set_lines() -> Array:
    var n := equipped_legendaries()
    var lines := []
    for tier in D.ITEM_SET_TEXT:
        var line: String = str(D.ITEM_SET_TEXT[tier])
        if n >= int(tier):
            lines.append("ACTIVE  " + line)
        else:
            lines.append("(%d/%d)  %s" % [n, int(tier), line])
    return lines

# ------------------------------------------------------------ item stars / scrap / reforge
func item_star(id: String) -> int:
    return int(data["items_star"].get(id, 0))

func awaken_item(id: String) -> bool:
    if not D.ITEMS.has(id):
        return false
    if item_level(id) < D.ITEM_MAX or item_star(id) >= D.ITEM_STAR_MAX:
        return false
    var cost: int = int(D.ITEM_STAR_COST[item_star(id)])
    if not spend(cost):
        return false
    data["items_star"][id] = item_star(id) + 1
    data["items"][id] = 1
    touch()
    return true

func scrap_value(id: String) -> int:
    var lvl := item_level(id)
    if lvl <= 0:
        return 0
    return lvl * 25 + 10

func scrap_item(id: String) -> int:
    var lvl := item_level(id)
    if lvl <= 0 or not D.ITEMS.has(id):
        return 0
    var slot: String = str(D.ITEMS[id]["slot"])
    if item_equipped(slot) == id:
        return 0
    var gain := scrap_value(id)
    data["items"].erase(id)
    data["items_star"].erase(id)
    add_coins(gain)
    touch()
    return gain

func reforge_cost(id: String) -> int:
    var lvl := item_level(id)
    if lvl <= 0:
        return 0
    return 100 + 20 * lvl

func reforge_item(id: String) -> Dictionary:
    if not D.ITEMS.has(id) or item_level(id) <= 0:
        return {}
    var slot: String = str(D.ITEMS[id]["slot"])
    var cost := reforge_cost(id)
    if not spend(cost):
        return {}
    var pool := []
    for oid in D.ITEM_ORDER:
        if oid != id and str(D.ITEMS[oid]["slot"]) == slot:
            pool.append(oid)
    if pool.is_empty():
        add_coins(cost)
        return {}
    var nid: String = str(pool[randi() % pool.size()])
    var lvl := item_level(id)
    var star := item_star(id)
    var had_eq := item_equipped(slot) == id
    data["items"].erase(id)
    data["items_star"].erase(id)
    data["items"][nid] = mini(D.ITEM_MAX, item_level(nid) + lvl)
    if star > 0:
        data["items_star"][nid] = maxi(item_star(nid), star)
    if had_eq:
        data["items_eq"][slot] = nid
    _note_item_stats(nid)
    check_achievements()
    touch()
    return {"from": str(D.ITEMS[id]["name"]), "to": str(D.ITEMS[nid]["name"]), "cost": cost, "id": nid}

# ------------------------------------------------------------ ascension
func asc_unlocked() -> bool:
    return bool(data["stages"]["best"].get("mycelium_core", {}).get("cleared", false)) or bool(cheat("unlock_all", false))

func asc_pick(id: String) -> int:
    if not asc_unlocked():
        return 0
    return clampi(int(data["stages"].get("asc_pick", {}).get(id, 0)), 0, asc_max_avail())

## Asc 1-5 unlock with Mycelium Core; Asc 6-10 need Sky Citadel cleared; Asc 11-15 need Throne of Shadows.
func asc_max_avail() -> int:
    if bool(data["stages"]["best"].get("throne_of_shadows", {}).get("cleared", false)) or bool(cheat("unlock_all", false)):
        return D.ASC_MAX
    if bool(data["stages"]["best"].get("sky_citadel", {}).get("cleared", false)):
        return 10
    return 5

func cycle_asc_pick(id: String) -> int:
    if not asc_unlocked():
        return 0
    var cur := asc_pick(id) + 1
    if cur > asc_max_avail():
        cur = 0
    data["stages"]["asc_pick"][id] = cur
    touch()
    return cur

func asc_best(id: String) -> int:
    return int(data["stages"]["best"].get(id, {}).get("asc", 0))

func record_asc(id: String, tier: int) -> int:
    if tier <= 0:
        return 0
    var bests: Dictionary = data["stages"]["best"]
    var b: Dictionary = bests.get(id, {"cleared": false, "best_time": 0.0})
    var old := int(b.get("asc", 0))
    data["stats"]["asc_best"] = maxi(int(data["stats"].get("asc_best", 0)), tier)
    if tier <= old:
        bests[id] = b
        return 0
    b["asc"] = tier
    bests[id] = b
    var rew: int = (tier - old) * 150
    add_coins(rew)
    check_achievements()
    touch()
    return rew

# ------------------------------------------------------------ pets / mutators
func pet_unlocked(id: String) -> bool:
    if bool(D.PETS.get(id, {}).get("mod", false)):
        return true
    match id:
        "pup":
            return bool(data["stages"]["best"].get("clover_park", {}).get("cleared", false))
        "cat":
            return bool(data["stages"]["best"].get("brick_boulevard", {}).get("cleared", false))
        "owl":
            for sid in data["stages"]["best"]:
                if int(data["stages"]["best"][sid].get("medal", 0)) >= 3:
                    return true
            return false
        "bee":
            return int(data["rush"].get("wins", 0)) >= 1
        "ghost":
            return rebirth_level() >= 1
        "dragon":
            return int(data["stats"].get("mastery_max", 0)) >= 10
        "turtle":
            return bool(data["stages"]["best"].get("sugar_spire", {}).get("cleared", false))
        "moth":
            return bool(data["stages"]["best"].get("prism_palace", {}).get("cleared", false))
    return false

func pet_selected() -> String:
    return str(setting("pet", ""))

func cycle_pet() -> String:
    var cur := pet_selected()
    var idx := D.PET_ORDER.find(cur)
    for step in D.PET_ORDER.size() + 1:
        idx += 1
        if idx >= D.PET_ORDER.size():
            idx = -1
        if idx == -1:
            data["settings"]["pet"] = ""
            touch()
            return ""
        var pid: String = D.PET_ORDER[idx]
        if pet_unlocked(pid):
            data["settings"]["pet"] = pid
            touch()
            return pid
    return ""

func pet_xp(id: String) -> int:
    return int(data["pet_xp"].get(id, 0))

func pet_level(id: String) -> int:
    return clampi(1 + int(int(data["pet_xp"].get(id, 0)) / D.PET_XP_STEP) + int(talent_sum("pet_lvl")), 1, D.PET_MAX_LVL)

func pet_bonus() -> Dictionary:
    var pid := pet_selected()
    if pid == "" or not D.PETS.has(pid) or not pet_unlocked(pid):
        return {}
    return {str(D.PETS[pid]["stat"]): float(D.PETS[pid]["val"]) * (1.0 + 0.15 * float(pet_level(pid) - 1))}

func mutators() -> Array:
    return data["settings"].get("mutators", [])

func toggle_mutator(id: String) -> bool:
    var m: Array = data["settings"]["mutators"]
    if m.has(id):
        m.erase(id)
    else:
        m.append(id)
    touch()
    return m.has(id)

func mutator_bonus() -> Dictionary:
    var out := {"coin": 0.0, "xp": 0.0}
    for id in mutators():
        if D.MUTATORS.has(id):
            out["coin"] = float(out["coin"]) + float(D.MUTATORS[id].get("coin", 0.0))
            out["xp"] = float(out["xp"]) + float(D.MUTATORS[id].get("xp", 0.0))
    return out


# ------------------------------------------------------------ gear
func gear_level(id: String) -> int:
    return int(data["gear"].get(id, 0))

func cost_mult() -> float:
    return 0.8 if has_perk("trainer") else 1.0

func gear_price(id: String, lvl: int) -> int:
    return int(round(float(D.gear_cost(id, lvl)) * cost_mult() / 10.0)) * 10

func train_price(id: String) -> int:
    return int(round(float(D.train_cost(train_level(id))) * cost_mult() / 10.0)) * 10

func buy_gear(id: String) -> bool:
    var lvl := gear_level(id)
    if lvl >= int(D.GEAR[id]["max"]):
        return false
    if not spend(gear_price(id, lvl)):
        return false
    data["gear"][id] = lvl + 1
    check_achievements()
    touch()
    return true

func gear_bonus() -> Dictionary:
    var g: Dictionary = data["gear"]
    return {
        "dmg": 0.03 * float(g.get("blaster", 0)),
        "aspd": 0.025 * float(g.get("reload", 0)),
        "speed": 0.02 * float(g.get("sneakers", 0)),
        "hp": 8.0 * float(g.get("vitamins", 0)),
        "crit": 0.01 * float(g.get("lucky", 0)),
        "gold": 0.05 * float(g.get("coinjar", 0)),
        "pickup": 0.04 * float(g.get("magnetrig", 0)),
        "revives": int(g.get("angel", 0)),
    }

# ------------------------------------------------------------ trinkets
func trinket_unlocked(id: String) -> bool:
    if bool(D.TRINKETS.get(id, {}).get("mod", false)):
        return true
    return data["trinkets"]["unlocked"].has(id)

## Trinket levels: duplicates from chests raise a trinket to Lv 2 / Lv 3 (stronger effect).
func trinket_level(id: String) -> int:
    return clampi(int(data["trinket_lv"].get(id, 1)), 1, 3)

## Today's free Clover Park Rumble mutator (deterministic per day).
func rumble_mutator() -> String:
    var h := absi(hash("rumble:" + today_str()))
    return str(D.MUTATOR_ORDER[h % D.MUTATOR_ORDER.size()])

## Quest line: one-time guided goals that auto-complete and pay coins.
## Returns the human-readable texts of quests completed in this call.
func check_quests() -> Array:
    var newly := []
    for qid in D.QUEST_ORDER:
        if data["quests"].has(qid):
            continue
        var q: Dictionary = D.QUESTS[qid]
        var ok := false
        if q.has("stat"):
            ok = float(data["stats"].get(q["stat"], 0)) >= float(q["need"])
        elif q.has("stage"):
            ok = bool(data["stages"]["best"].get(str(q["stage"]), {}).get("cleared", false))
        if ok:
            data["quests"].append(qid)
            add_coins(int(q["reward"]))
            newly.append("%s (+%d coins)" % [str(q["text"]), int(q["reward"])])
            touch()
    return newly

func quest_state(qid: String) -> Vector2:
    var q: Dictionary = D.QUESTS[qid]
    if data["quests"].has(qid):
        return Vector2(1.0, 1.0)
    if q.has("stat"):
        return Vector2(minf(float(data["stats"].get(q["stat"], 0)), float(q["need"])), float(q["need"]))
    return Vector2(0.0, 1.0)

func trinket_equipped(id: String) -> bool:
    return data["trinkets"]["equipped"].has(id)

func equip_trinket(id: String) -> bool:
    if not trinket_unlocked(id):
        return false
    var eq: Array = data["trinkets"]["equipped"]
    if eq.has(id):
        eq.erase(id)
        touch()
        return true
    if eq.size() >= 2:
        return false
    eq.append(id)
    touch()
    return true

## Trinket loadout presets: snapshot / restore the equipped pair (2 slots).
func trinket_preset(i: int) -> Array:
    var ps: Array = data["settings"].get("trinket_presets", [[], []])
    while ps.size() < 2:
        ps.append([])
    return ps[clampi(i, 0, 1)]

func save_trinket_preset(i: int) -> void:
    var ps: Array = data["settings"].get("trinket_presets", [[], []])
    while ps.size() < 2:
        ps.append([])
    ps[clampi(i, 0, 1)] = data["trinkets"]["equipped"].duplicate()
    data["settings"]["trinket_presets"] = ps
    touch()

func apply_trinket_preset(i: int) -> bool:
    var ids: Array = trinket_preset(i)
    if ids.is_empty():
        return false
    var eq: Array = data["trinkets"]["equipped"]
    eq.clear()
    for id in ids:
        if trinket_unlocked(str(id)) and eq.size() < 2:
            eq.append(str(id))
    touch()
    return true

# ------------------------------------------------------------ chests
func open_chest(tier: String) -> Dictionary:
    var c: Dictionary = D.CHESTS[tier]
    if not spend(int(c["cost"])):
        return {}
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var r := rng.randf()
    var pity := int(data["chests"].get("pity", 0))
    var ge_start := float(c["p_voucher"]) + float(c["p_trinket"])
    if pity >= 9 and r >= ge_start + float(c["p_gear"]):
        r = ge_start + 0.0001
    var reward := {"tier": tier, "kind": "coins", "amount": 0, "text": ""}
    if r < float(c["p_voucher"]):
        var locked := []
        for h in D.HEROES:
            if not data["heroes"]["unlocked"].has(h["id"]):
                locked.append(h["id"])
        if locked.is_empty():
            add_coins(1000)
            reward["amount"] = 1000
            reward["text"] = "1,000 coins (all heroes owned!)"
        else:
            var pick: String = locked[rng.randi_range(0, locked.size() - 1)]
            data["heroes"]["unlocked"].append(pick)
            reward["kind"] = "voucher"
            reward["hero"] = pick
            reward["text"] = "New hero: %s!" % D.hero(pick)["name"]
    elif r < float(c["p_voucher"]) + float(c["p_trinket"]):
        var locked_t := []
        for t in D.TRINKET_ORDER:
            if not trinket_unlocked(t):
                locked_t.append(t)
        var dup_t := []
        for t in D.TRINKET_ORDER:
            if trinket_unlocked(t) and trinket_level(t) < 3:
                dup_t.append(t)
        if not locked_t.is_empty() and (dup_t.is_empty() or rng.randf() < 0.6):
            var pick2: String = locked_t[rng.randi_range(0, locked_t.size() - 1)]
            data["trinkets"]["unlocked"].append(pick2)
            data["trinket_lv"][pick2] = 1
            reward["kind"] = "trinket"
            reward["trinket"] = pick2
            reward["text"] = "Trinket: %s" % D.TRINKETS[pick2]["name"]
        elif not dup_t.is_empty():
            var pick3: String = dup_t[rng.randi_range(0, dup_t.size() - 1)]
            data["trinket_lv"][pick3] = trinket_level(pick3) + 1
            data["stats"]["trinket_lv_max"] = maxi(int(data["stats"].get("trinket_lv_max", 1)), trinket_level(pick3))
            reward["kind"] = "trinket"
            reward["trinket"] = pick3
            reward["text"] = "Trinket upgrade: %s Lv %d!" % [D.TRINKETS[pick3]["name"], trinket_level(pick3)]
        else:
            add_coins(250)
            reward["amount"] = 250
            reward["text"] = "250 coins"
    elif r < float(c["p_voucher"]) + float(c["p_trinket"]) + float(c["p_gear"]):
        var n: int = rng.randi_range(int(c["gear"][0]), int(c["gear"][1]))
        var gained := 0
        var names := []
        var tries := 0
        while gained < n and tries < 24:
            tries += 1
            var g: String = D.GEAR_ORDER[rng.randi_range(0, D.GEAR_ORDER.size() - 1)]
            var gl := gear_level(g)
            if gl >= int(D.GEAR[g]["max"]):
                continue
            data["gear"][g] = gl + 1
            gained += 1
            names.append(D.GEAR[g]["name"])
        if gained == 0:
            add_coins(200)
            reward["amount"] = 200
            reward["text"] = "200 coins (gear maxed!)"
        else:
            reward["kind"] = "gear"
            reward["gear"] = names
            reward["text"] = ("%s +1" % names[0]) if gained == 1 else ("Gear boost: " + ", ".join(names))
    else:
        var amt: int = rng.randi_range(int(c["coins"][0]), int(c["coins"][1]))
        add_coins(amt)
        reward["amount"] = amt
        reward["text"] = "%d coins" % amt
    data["chests"]["opened"][tier] = int(data["chests"]["opened"].get(tier, 0)) + 1
    data["stats"]["chests_opened"] = int(data["stats"]["chests_opened"]) + 1
    wquest_event("chests", 1.0)
    data["chests"]["pity"] = 0 if str(reward["kind"]) != "coins" else pity + 1
    var hist: Array = data["chests"]["history"]
    hist.push_front({"tier": tier, "text": reward["text"]})
    while hist.size() > 5:
        hist.pop_back()
    mission_event("chests_opened", 1.0)
    check_achievements()
    touch()
    return reward

func open_chest_x(tier: String, n: int) -> Dictionary:
    var texts := []
    var count := 0
    for i in n:
        var r: Dictionary = open_chest(tier)
        if r.is_empty():
            break
        count += 1
        texts.append(str(r["text"]))
    if count == 0:
        return {}
    var joined := ", ".join(texts.slice(0, 3))
    if texts.size() > 3:
        joined += " ..."
    return {"count": count, "text": "%d opened: %s" % [count, joined], "rewards": texts}


# ------------------------------------------------------------ missions
func today_str() -> String:
    var d := Time.get_date_dict_from_system()
    return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]

func ensure_daily() -> bool:
    ensure_weekly()
    var today := today_str()
    var m: Dictionary = data["missions"]
    if m.get("date", "") == today and not m.get("list", []).is_empty():
        return false
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-daily:" + today)
    var pool := D.MISSION_TEMPLATES.duplicate()
    var list := []
    for i in 3:
        var pick: int = rng.randi_range(0, pool.size() - 1)
        var tpl: Dictionary = pool[pick]
        pool.remove_at(pick)
        var step: int = int(tpl["step"])
        var steps: int = int((int(tpl["max"]) - int(tpl["min"])) / step) + 1
        var target: int = int(tpl["min"]) + rng.randi_range(0, steps - 1) * step
        list.append({"id": tpl["id"], "target": target, "progress": 0.0, "need": float(target) * float(tpl.get("scale", 1)), "claimed": false})
    data["missions"] = {"date": today, "list": list, "bonus_claimed": false}
    touch()
    return true

func mission_event(stat: String, value: float, is_max: bool = false) -> void:
    var m: Dictionary = data["missions"]
    if not m.has("list"):
        return
    var changed := false
    for e in m["list"]:
        if e.get("claimed", false):
            continue
        var tpl: Dictionary = D.mission_template(e["id"])
        if tpl["stat"] != stat:
            continue
        if is_max:
            if value > float(e["progress"]):
                e["progress"] = value
                changed = true
        else:
            e["progress"] = float(e["progress"]) + value
            changed = true
    if changed:
        touch()

func claim_mission(idx: int) -> int:
    var list: Array = data["missions"].get("list", [])
    if idx < 0 or idx >= list.size():
        return 0
    var e: Dictionary = list[idx]
    if e.get("claimed", false) or float(e["progress"]) < float(e["need"]):
        return 0
    e["claimed"] = true
    var rew: int = int(D.mission_template(e["id"])["reward"])
    add_coins(rew)
    var all_done := true
    for x in list:
        if not x.get("claimed", false):
            all_done = false
    if all_done and not data["missions"].get("bonus_claimed", false):
        data["missions"]["bonus_claimed"] = true
        data["stats"]["dailies_done"] = int(data["stats"]["dailies_done"]) + 1
        rew += D.MISSION_BONUS
        add_coins(D.MISSION_BONUS)
    check_achievements()
    touch()
    return rew

# ------------------------------------------------------------ achievements
func check_achievements() -> Array:
    check_compendium()
    check_quests()
    var newly := []
    for id in D.ACH_ORDER:
        if data["achievements"].has(id):
            continue
        var a: Dictionary = D.ACHIEVEMENTS[id]
        var ok := false
        if a.has("stat"):
            ok = float(data["stats"].get(a["stat"], 0)) >= float(a["need"])
        elif a.has("stage"):
            ok = bool(data["stages"]["best"].get(a["stage"], {}).get("cleared", false))
        elif a.get("special", "") == "all_heroes":
            ok = data["heroes"]["unlocked"].size() >= D.HEROES.size()
        elif a.get("special", "") == "rebirth":
            ok = rebirth_level() >= 1
        elif a.get("special", "") == "gold_medal":
            for sid in data["stages"]["best"]:
                if int(data["stages"]["best"][sid].get("medal", 0)) >= 3:
                    ok = true
                    break
        elif a.get("special", "") == "quests_all":
            ok = data["quests"].size() >= D.QUEST_ORDER.size()
        elif a.get("special", "") == "starter_8":
            ok = data["weapon_wins"].size() >= 8
        elif a.get("special", "") == "crown_eq":
            ok = data["trinkets"]["equipped"].has("crown")
        elif a.get("special", "") == "rush_silver":
            ok = int(rush_tier_rec("silver").get("wins", 0)) >= 1
        elif a.get("special", "") == "rush_gold":
            ok = int(rush_tier_rec("gold").get("wins", 0)) >= 1
        elif a.get("special", "") == "gold_medals_5":
            var gmc := 0
            for sid in data["stages"]["best"]:
                if int(data["stages"]["best"][sid].get("medal", 0)) >= 3:
                    gmc += 1
            ok = gmc >= 5
        if ok:
            data["achievements"][id] = {"t": int(Time.get_unix_time_from_system())}
            add_coins(int(a["reward"]))
            if a.has("trinket") and not trinket_unlocked(a["trinket"]):
                data["trinkets"]["unlocked"].append(a["trinket"])
            newly.append(id)
            touch()
    return newly

func ach_state(id: String) -> Vector2:
    var a: Dictionary = D.ACHIEVEMENTS[id]
    if a.has("stat"):
        var cur := float(data["stats"].get(a["stat"], 0))
        return Vector2(minf(cur, float(a["need"])), float(a["need"]))
    if a.has("stage"):
        return Vector2(1.0 if bool(data["stages"]["best"].get(a["stage"], {}).get("cleared", false)) else 0.0, 1.0)
    if a.get("special", "") == "rebirth":
        return Vector2(minf(float(rebirth_level()), 1.0), 1.0)
    if a.get("special", "") == "gold_medal":
        var mb := 0
        for sid in data["stages"]["best"]:
            mb = maxi(mb, int(data["stages"]["best"][sid].get("medal", 0)))
        return Vector2(float(mb), 3.0)
    if a.get("special", "") == "quests_all":
        return Vector2(minf(float(data["quests"].size()), float(D.QUEST_ORDER.size())), float(D.QUEST_ORDER.size()))
    if a.get("special", "") == "starter_8":
        return Vector2(minf(float(data["weapon_wins"].size()), 8.0), 8.0)
    if a.get("special", "") == "crown_eq":
        return Vector2(1.0 if data["trinkets"]["equipped"].has("crown") else 0.0, 1.0)
    if a.get("special", "") == "rush_silver":
        return Vector2(1.0 if int(rush_tier_rec("silver").get("wins", 0)) >= 1 else 0.0, 1.0)
    if a.get("special", "") == "rush_gold":
        return Vector2(1.0 if int(rush_tier_rec("gold").get("wins", 0)) >= 1 else 0.0, 1.0)
    if a.get("special", "") == "gold_medals_5":
        var gmc2 := 0
        for sid in data["stages"]["best"]:
            if int(data["stages"]["best"][sid].get("medal", 0)) >= 3:
                gmc2 += 1
        return Vector2(minf(float(gmc2), 5.0), 5.0)
    return Vector2(float(data["heroes"]["unlocked"].size()), float(D.HEROES.size()))


# ------------------------------------------------------------ run results
func flush_run(rs: Dictionary) -> Array:
    var pract: bool = bool(rs.get("practice", false))
    var st: Dictionary = data["stats"]
    st["runs"] = int(st["runs"]) + 1
    st["kills"] = int(st["kills"]) + int(rs.get("kills", 0))
    st["elites"] = int(st["elites"]) + int(rs.get("elites", 0))
    st["best_level"] = maxi(int(st["best_level"]), int(rs.get("level", 1)))
    st["evolutions"] = int(st["evolutions"]) + int(rs.get("evolved_count", 0))
    st["fusions"] = int(st.get("fusions", 0)) + int(rs.get("fusions", 0))
    st["pacts_max"] = maxi(int(st.get("pacts_max", 0)), int(rs.get("pacts", 0)))
    if rs.get("sandbox", false):
        st["sandbox_runs"] = int(st.get("sandbox_runs", 0)) + 1
    if rs.get("win", false) and not pract:
        st["boss_kills"] = int(st["boss_kills"]) + 1
    if float(rs.get("od_time", 0.0)) > 0.0:
        st["best_od"] = maxi(int(st["best_od"]), int(rs.get("od_time", 0.0)))
    if int(rs.get("synergies", 0)) > 0:
        st["synergies_max"] = maxi(int(st.get("synergies_max", 0)), int(rs.get("synergies", 0)))
    if rs.get("chaos", false) and rs.get("win", false) and not pract:
        st["chaos_clears"] = int(st["chaos_clears"]) + 1
    var hid: String = str(rs.get("hero", "pip"))
    var mxp: int = mastery_xp(hid) + int(rs.get("kills", 0)) * 2 + int(rs.get("level", 1)) * 15 + (150 if rs.get("win", false) else 0)
    data["mastery"][hid] = mxp
    st["mastery_max"] = maxi(int(st["mastery_max"]), _mastery_level_for(mxp))
    var wk: Dictionary = rs.get("wkills", {})
    for wid in wk:
        data["weapon_kills"][wid] = int(data["weapon_kills"].get(wid, 0)) + int(wk[wid])
        st["wm_max"] = maxi(int(st["wm_max"]), D.wm_level(int(data["weapon_kills"][wid])))
    var pet_id: String = str(rs.get("pet", ""))
    if pet_id != "" and D.PETS.has(pet_id):
        data["pet_xp"][pet_id] = int(data["pet_xp"].get(pet_id, 0)) + int(rs.get("kills", 0))
    contract_event("kills", "", float(rs.get("kills", 0)))
    for wid2 in wk:
        contract_event("kills_weapon", str(wid2), float(wk[wid2]))
    if rs.get("win", false) and not pract:
        if rs.get("rush", false):
            contract_event("gauntlet", "", 1.0)
        else:
            contract_event("clear_stage", str(rs.get("stage", "")), 1.0)
    if float(rs.get("od_time", 0.0)) > 0.0:
        contract_event("overdrive", "", float(rs.get("od_time", 0.0)))
    if rs.get("rush", false) and rs.get("win", false):
        st["rush_wins"] = int(st["rush_wins"]) + 1
        var rb: Dictionary = data["rush"]
        rb["wins"] = int(rb.get("wins", 0)) + 1
        var rt := float(rs.get("time", 0.0))
        if float(rb.get("best_time", 0.0)) <= 0.0 or rt < float(rb["best_time"]):
            rb["best_time"] = rt
        var rt_id: String = str(rs.get("rush_tier_id", "bronze"))
        var tmap: Dictionary = rb.get("tiers", {})
        var trec: Dictionary = tmap.get(rt_id, {"wins": 0, "best_time": 0.0})
        trec["wins"] = int(trec.get("wins", 0)) + 1
        var tbest: bool = float(trec.get("best_time", 0.0)) <= 0.0 or rt < float(trec["best_time"])
        if tbest:
            trec["best_time"] = rt
        tmap[rt_id] = trec
        rb["tiers"] = tmap
        rs["rush_tier_best"] = tbest
    var sid: String = str(rs.get("stage", "clover_park"))
    if not pract:
        var bd: Dictionary = data["boards"].get(sid, {})
        bd["kills"] = maxi(int(bd.get("kills", 0)), int(rs.get("kills", 0)))
        bd["level"] = maxi(int(bd.get("level", 0)), int(rs.get("level", 1)))
        data["boards"][sid] = bd
        var hb: Dictionary = data["hero_boards"].get(hid, {})
        hb["kills"] = maxi(int(hb.get("kills", 0)), int(rs.get("kills", 0)))
        hb["level"] = maxi(int(hb.get("level", 0)), int(rs.get("level", 1)))
        if rs.get("win", false):
            hb["wins"] = int(hb.get("wins", 0)) + 1
        data["hero_boards"][hid] = hb
    var hist: Array = data["history"]
    var mode_tag := ""
    if rs.get("rush", false):
        mode_tag = "Rush " + str(rs.get("rush_tier_name", ""))
    elif int(rs.get("odyssey", -1)) >= 0:
        mode_tag = "Odyssey %d" % (int(rs["odyssey"]) + 1)
    elif rs.get("blitz", false):
        mode_tag = "Blitz %d" % int(rs.get("blitz_kills", 0))
    elif rs.get("relic_rush", false):
        mode_tag = "Relic Rush"
    elif rs.get("sandbox", false):
        mode_tag = "Sandbox"
    elif rs.get("practice", false):
        mode_tag = "Practice"
    elif str(rs.get("weekly_event", "")) != "":
        mode_tag = "Weekly"
    elif rs.get("daily", false):
        mode_tag = "Daily"
    elif rs.get("chaos", false):
        mode_tag = "Chaos"
    hist.push_front({"stage": sid, "hero": hid, "win": bool(rs.get("win", false)), "time": float(rs.get("time", 0.0)), "kills": int(rs.get("kills", 0)), "coins": int(rs.get("coins_total", 0)), "mode": mode_tag, "asc": int(rs.get("asc", 0))})
    while hist.size() > 40:
        hist.pop_back()
    var bests: Dictionary = data["stages"]["best"]
    var b: Dictionary = bests.get(sid, {"cleared": false, "best_time": 0.0})
    if rs.get("win", false) and not rs.get("rush", false) and not pract and int(rs.get("odyssey", -1)) < 0:
        var t := float(rs.get("clear_time", rs.get("time", 0.0)))
        if not bool(b.get("cleared", false)) or float(b.get("best_time", 0.0)) <= 0.0 or t < float(b.get("best_time", 0.0)):
            b["best_time"] = t
        b["cleared"] = true
    bests[sid] = b
    mission_event("kills", float(rs.get("kills", 0)))
    mission_event("coins_picked", float(rs.get("coins_picked", 0)))
    mission_event("max_time", float(rs.get("time", 0.0)), true)
    mission_event("runs", 1.0)
    mission_event("elites", float(rs.get("elites", 0)))
    mission_event("max_level", float(rs.get("level", 1)), true)
    mission_event("boss_kills", 1.0 if rs.get("win", false) else 0.0)
    mission_event("max_weapons", float(rs.get("weapons", 0)), true)
    mission_event("gems", float(rs.get("gems", 0)))
    mission_event("max_upgrades", float(rs.get("upgrades", 0)), true)
    mission_event("bombs", float(rs.get("bombs", 0)))
    wquest_event("kills", float(rs.get("kills", 0)))
    wquest_event("runs", 1.0)
    wquest_event("gems", float(rs.get("gems", 0)))
    if rs.get("win", false) and not pract:
        wquest_event("bosses", 1.0)
    var kcs := check_kill_chests()
    if not kcs.is_empty():
        rs["kill_chests"] = kcs
    if rs.get("win", false) and not pract:
        var swid: String = str(rs.get("start_weapon", ""))
        if swid != "" and D.WEAPONS.has(swid) and not data["weapon_wins"].has(swid):
            data["weapon_wins"][swid] = true
            add_coins(100)
            rs["weapon_goal"] = str(D.WEAPONS[swid]["name"])
    var nq := check_quests()
    if not nq.is_empty():
        rs["new_quests"] = nq
    if rs.get("rumble", false) and rs.get("win", false) and not pract:
        var rb: Dictionary = data["rumble"]
        if str(rb.get("date", "")) != today_str():
            rb["date"] = today_str()
            rb["best_time"] = 0.0
        rb["wins"] = int(rb.get("wins", 0)) + 1
        st["rumble_wins"] = int(st.get("rumble_wins", 0)) + 1
        var rtime := float(rs.get("time", 0.0))
        if float(rb.get("best_time", 0.0)) <= 0.0 or rtime < float(rb["best_time"]):
            rb["best_time"] = rtime
            rs["rumble_record"] = true
    st["relics_max"] = maxi(int(st.get("relics_max", 0)), int(rs.get("relics", 0)))
    if rs.get("speed_mode", false) and rs.get("win", false) and not pract:
        var sb: Dictionary = data["speedrun"]
        var stime := float(rs.get("time", 0.0))
        if float(sb.get("best_time", 0.0)) <= 0.0 or stime < float(sb["best_time"]):
            sb["best_time"] = stime
            rs["speedrun_record"] = true
    var od_tier := 0
    for ti in D.OD_TIERS.size():
        if int(rs.get("endless_score", 0)) >= int(D.OD_TIERS[ti]):
            od_tier = ti + 1
    if od_tier > 0:
        rs["od_tier"] = od_tier
        add_coins(od_tier * D.OD_TIER_PAY)
        rs["coins_total"] = int(rs.get("coins_total", 0)) + od_tier * D.OD_TIER_PAY
    if rs.get("blitz", false):
        var bl_n := int(rs.get("blitz_kills", 0))
        var blb: Dictionary = data.get("blitz", {"best": 0})
        var bl_best: bool = bl_n > int(blb.get("best", 0))
        if bl_best:
            blb["best"] = bl_n
        data["blitz"] = blb
        if bl_n > 0:
            var bl_pay := bl_n * D.BLITZ_PAY
            add_coins(bl_pay)
            rs["coins_total"] = int(rs.get("coins_total", 0)) + bl_pay
            rs["blitz_bonus"] = bl_pay
        rs["blitz_best"] = bl_best
    if int(rs.get("odyssey", -1)) >= 0:
        var od: Dictionary = data["odyssey"]
        var oleg := int(rs["odyssey"])
        od["runs"] = int(od.get("runs", 0)) + 1
        if rs.get("win", false):
            od["active"] = true
            od["leg"] = oleg + 1
            od["carry"] = rs.get("carry_out", {})
            od["best_leg"] = maxi(int(od.get("best_leg", 0)), oleg + 1)
            var opay: int = D.ODYSSEY_PAY + D.ODYSSEY_PAY_STEP * oleg
            var odone: bool = oleg + 1 >= D.odyssey_legs()
            if odone:
                opay += D.ODYSSEY_CLEAR_PAY
                od["clears"] = int(od.get("clears", 0)) + 1
                od["active"] = false
                od["leg"] = 0
                od["carry"] = {}
                od["best_leg"] = D.odyssey_legs()
            add_coins(opay)
            rs["coins_total"] = int(rs.get("coins_total", 0)) + opay
            rs["odyssey_bonus"] = opay
            rs["odyssey_done"] = odone
        data["odyssey"] = od
    if rs.get("ending", false) and not pract:
        if not bool(data["ending"]):
            data["ending"] = true
        if not trinket_unlocked("crown"):
            data["trinkets"]["unlocked"].append("crown")
            data["trinket_lv"]["crown"] = 1
            rs["crown_unlocked"] = true
    touch()
    return check_achievements()

# ------------------------------------------------------------ cheats & misc
func cheat(key: String, def = null):
    return data["cheats"].get(key, def)

func set_cheat(key: String, v) -> void:
    data["cheats"][key] = v
    if key == "unlock_all" and bool(v):
        unlock_all_now()
    touch()

func unlock_all_now() -> void:
    for h in D.HEROES:
        if not data["heroes"]["unlocked"].has(h["id"]):
            data["heroes"]["unlocked"].append(h["id"])
    for s in D.STAGES:
        if not data["stages"]["unlocked"].has(s["id"]):
            data["stages"]["unlocked"].append(s["id"])
    touch()

func any_cheat_active() -> bool:
    var c: Dictionary = data["cheats"]
    return bool(c.get("god", false)) or bool(c.get("one_hit", false)) or int(c.get("xp_mult", 1)) > 1 \
        or int(c.get("gold_mult", 1)) > 1 or absf(float(c.get("game_speed", 1.0)) - 1.0) > 0.01

func setting(key: String, def = null):
    return data["settings"].get(key, def)

func set_setting(key: String, v) -> void:
    data["settings"][key] = v
    touch()

func reset_progress() -> void:
    data = defaults()
    ensure_daily()
    save_now()

## Career reset: wipes progress, coins, achievements etc. but keeps settings, the ending flag and the Crown.
func reset_career() -> void:
    var keep_settings: Dictionary = data["settings"].duplicate(true)
    var had_crown: bool = trinket_unlocked("crown")
    var had_ending: bool = bool(data.get("ending", false))
    data = defaults()
    data["settings"] = keep_settings
    data["ending"] = had_ending
    if had_crown:
        data["trinkets"]["unlocked"].append("crown")
    ensure_daily()
    save_now()

func rumble_best_today() -> float:
    if str(data["rumble"].get("date", "")) != today_str():
        return 0.0
    return float(data["rumble"].get("best_time", 0.0))

func rumble_wins() -> int:
    return int(data["rumble"].get("wins", 0))

func set_title(id: String) -> bool:
    if id == "":
        data["title"] = ""
        touch()
        return true
    for tt in D.TITLES:
        if str(tt["id"]) == id and data["achievements"].has(str(tt["ach"])):
            data["title"] = id
            touch()
            return true
    return false

func title_text() -> String:
    for tt in D.TITLES:
        if str(tt["id"]) == str(data.get("title", "")):
            return str(tt["name"])
    return ""

func ng_on() -> bool:
    return bool(setting("ng", false))

func speedrun_best() -> float:
    return float(data["speedrun"].get("best_time", 0.0))

func ensure_wquests() -> void:
    var wk := week_key()
    var w: Dictionary = data["wquests"]
    if str(w.get("key", "")) == wk and not w.get("list", []).is_empty():
        return
    var rng := RandomNumberGenerator.new()
    rng.seed = hash("sn-wq:" + wk)
    var pool := D.WQUEST_TEMPLATES.duplicate()
    var list := []
    for i in 3:
        if pool.is_empty():
            break
        var ti := rng.randi_range(0, pool.size() - 1)
        var tpl: Dictionary = pool[ti]
        pool.remove_at(ti)
        var target := rng.randi_range(int(tpl["min"]), int(tpl["max"]))
        list.append({"id": str(tpl["id"]), "text": str(tpl["text"]) % target, "target": float(target), "progress": 0.0, "reward": int(tpl["reward"]), "claimed": false})
    data["wquests"] = {"key": wk, "list": list}
    touch()

func wquest_event(stat: String, value: float) -> void:
    ensure_wquests()
    var changed := false
    for e in data["wquests"]["list"]:
        if bool(e["claimed"]) or str(e["id"]) != stat:
            continue
        e["progress"] = minf(float(e["target"]), float(e["progress"]) + value)
        changed = true
    if changed:
        touch()

func claim_wquest(idx: int) -> bool:
    ensure_wquests()
    var list: Array = data["wquests"]["list"]
    if idx < 0 or idx >= list.size():
        return false
    var e: Dictionary = list[idx]
    if bool(e["claimed"]) or float(e["progress"]) < float(e["target"]):
        return false
    e["claimed"] = true
    add_coins(int(e["reward"]))
    touch()
    return true

var slot := 0

## Save profiles: 3 slots (slot 0 = user://save.json, 1-2 = user://save_p1/p2.json). Disabled in selftests.
func set_slot(n: int) -> bool:
    if selftest or n == slot or n < 0 or n > 2:
        return false
    save_now()
    slot = n
    path = "user://save.json" if slot == 0 else "user://save_p%d.json" % slot
    data = defaults()
    load_game()
    return true

## Compact share code (base64 + deflate of the full save). import_share also accepts plain JSON exports.
func share_code() -> String:
    save_now()
    var raw := JSON.stringify(data).to_utf8_buffer()
    return "HIO1:" + Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE))

func import_share(code: String) -> bool:
    var c := code.strip_edges()
    if not c.begins_with("HIO1:"):
        return import_text(c)
    var dec := Marshalls.base64_to_raw(c.substr(5)).decompress_dynamic(-1, FileAccess.COMPRESSION_DEFLATE)
    if dec.is_empty():
        return false
    return import_text(dec.get_string_from_utf8())

func select_pet(id: String) -> bool:
    if id != "" and (not D.PETS.has(id) or not pet_unlocked(id)):
        return false
    data["settings"]["pet"] = id
    touch()
    return true

