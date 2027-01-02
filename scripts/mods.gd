extends RefCounted
## Easy modding: a folder inside mods/ with a mod.json (+ icon.svg) adds heroes, enemies, bosses,
## weapons, trinkets and stages. Desktop only (web builds have no mods folder). Folders scanned in order:
##   <exe dir>/mods, res://mods (project folder), user://mods
## See mods/README.md for the guide and mods/example_mod for a template.
## MOD_INFO / ERRORS feed the Settings > Mods tab.

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")

static var MOD_INFO: Array = []
static var ERRORS: Array = []

static func load_all() -> Dictionary:
    var loaded := {"mods": 0, "heroes": 0, "enemies": 0, "bosses": 0, "weapons": 0, "trinkets": 0, "stages": 0, "relics": 0, "pets": 0}
    MOD_INFO.clear()
    ERRORS.clear()
    if OS.has_feature("web"):
        return loaded
    var dirs := []
    var exe_dir := OS.get_executable_path().get_base_dir()
    if exe_dir != "":
        dirs.append(exe_dir.path_join("mods"))
    dirs.append(ProjectSettings.globalize_path("res://mods"))
    dirs.append("user://mods")
    var seen := {}
    for base in dirs:
        var d := DirAccess.open(base)
        if d == null:
            continue
        for sub in d.get_directories():
            _load_dir(base.path_join(sub), seen, loaded)
        for f in d.get_files():
            if f.ends_with(".json"):
                _load_file(base, f, seen, loaded, null)
    if int(loaded["mods"]) > 0:
        print("[Mods] %s" % str(loaded))
    return loaded

static func _load_dir(p: String, seen: Dictionary, loaded: Dictionary) -> void:
    var d := DirAccess.open(p)
    if d == null:
        return
    var folder_icon: Texture2D = null
    for fn in ["icon.svg", "icon.png"]:
        var ip := p.path_join(fn)
        if FileAccess.file_exists(ip):
            folder_icon = _tex_from_file(ip)
            break
    for f in d.get_files():
        if f.ends_with(".json"):
            _load_file(p, f, seen, loaded, folder_icon)

static func _tex_from_svg(txt: String, size: int = 256) -> Texture2D:
    var img := Image.new()
    if img.load_svg_from_string(txt, float(size) / 256.0) != OK:
        return null
    img.resize(size, size, Image.INTERPOLATE_BILINEAR)
    return ImageTexture.create_from_image(img)

## Rasterizes an .svg or decodes a .png/.webp/.jpg file from the mod folder into a square texture.
static func _tex_from_file(p: String, size: int = 256) -> Texture2D:
    if p.to_lower().ends_with(".svg"):
        return _tex_from_svg(FileAccess.get_file_as_string(p), size)
    var img := Image.new()
    if img.load(ProjectSettings.globalize_path(p)) != OK:
        return null
    img.resize(size, size, Image.INTERPOLATE_BILINEAR)
    return ImageTexture.create_from_image(img)

## Per-entry "icon" file (relative to the mod folder), cached per mod; falls back to the mod icon.
static func _icon_for(dir_path: String, entry: Dictionary, fallback: Texture2D, cache: Dictionary) -> Texture2D:
    var rel := str(entry.get("icon", ""))
    if rel == "":
        return fallback
    if cache.has(rel):
        var hit = cache[rel]
        return hit if hit != null else fallback
    var tex: Texture2D = null
    var p := dir_path.path_join(rel)
    if FileAccess.file_exists(p):
        tex = _tex_from_file(p)
        if tex == null:
            ERRORS.append("%s: could not read icon %s" % [dir_path.get_file(), rel])
    else:
        ERRORS.append("%s: icon file not found: %s" % [dir_path.get_file(), rel])
    cache[rel] = tex
    return tex if tex != null else fallback

static func _num(d: Dictionary, k: String, def: float) -> float:
    return float(d.get(k, def))

static func _load_file(dir_path: String, fname: String, seen: Dictionary, loaded: Dictionary, folder_icon: Texture2D) -> void:
    var j := JSON.new()
    if j.parse(FileAccess.get_file_as_string(dir_path.path_join(fname))) != OK or typeof(j.data) != TYPE_DICTIONARY:
        ERRORS.append("%s: not valid JSON (skipped)" % fname)
        return
    var parsed = j.data
    var mod: Dictionary = parsed
    var mid := str(mod.get("id", fname.get_basename()))
    if seen.has(mid):
        return
    seen[mid] = true
    loaded["mods"] = int(loaded["mods"]) + 1
    var icon_tex: Texture2D = folder_icon
    var irel := str(mod.get("icon", ""))
    if irel != "":
        if FileAccess.file_exists(dir_path.path_join(irel)):
            icon_tex = _tex_from_file(dir_path.path_join(irel))
        else:
            ERRORS.append("%s: icon file not found: %s" % [dir_path.get_file(), irel])
    var mod_name := str(mod.get("name", mid))
    var author := str(mod.get("author", ""))
    var credit := mod_name if author == "" else "%s by %s" % [mod_name, author]
    var icon_cache := {}
    var before := {}
    for k in ["heroes", "enemies", "bosses", "weapons", "trinkets", "stages", "relics", "pets"]:
        before[k] = int(loaded[k])
    # weapons + trinkets first so modded heroes can start with them; stages last so they can use modded bosses
    for w in mod.get("weapons", []):
        if typeof(w) == TYPE_DICTIONARY:
            _add_weapon(w, credit, _icon_for(dir_path, w, icon_tex, icon_cache), loaded)
    for t in mod.get("trinkets", []):
        if typeof(t) == TYPE_DICTIONARY:
            _add_trinket(t, credit, _icon_for(dir_path, t, icon_tex, icon_cache), loaded)
    for r in mod.get("relics", []):
        if typeof(r) == TYPE_DICTIONARY:
            _add_relic(r, credit, _icon_for(dir_path, r, icon_tex, icon_cache), loaded)
    for p in mod.get("pets", []):
        if typeof(p) == TYPE_DICTIONARY:
            _add_pet(p, credit, _icon_for(dir_path, p, icon_tex, icon_cache), loaded)
    for h in mod.get("heroes", []):
        if typeof(h) == TYPE_DICTIONARY:
            _add_hero(h, credit, _icon_for(dir_path, h, icon_tex, icon_cache), loaded)
    for e in mod.get("enemies", []):
        if typeof(e) == TYPE_DICTIONARY:
            _add_enemy(e, credit, _icon_for(dir_path, e, icon_tex, icon_cache), loaded)
    for b in mod.get("bosses", []):
        if typeof(b) == TYPE_DICTIONARY:
            _add_boss(b, credit, _icon_for(dir_path, b, icon_tex, icon_cache), loaded)
    for s in mod.get("stages", []):
        if typeof(s) == TYPE_DICTIONARY:
            _add_stage(s, credit, loaded)
    var info := {"id": mid, "name": mod_name, "author": author}
    for k in ["heroes", "enemies", "bosses", "weapons", "trinkets", "stages", "relics", "pets"]:
        info[k] = int(loaded[k]) - int(before[k])
    MOD_INFO.append(info)
static func _add_hero(h: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(h.get("id", "hero_%d" % D.HEROES.size()))
    for hh in D.HEROES:
        if str(hh["id"]) == id:
            return
    var ui: Dictionary = h.get("ult", {})
    var ult := {
        "name": str(ui.get("name", "Mod Blast")), "mode": str(ui.get("mode", "burst")),
        "dmg": _num(ui, "dmg", 150.0), "radius": _num(ui, "radius", 280.0), "knock": _num(ui, "knock", 80.0),
        "heal": _num(ui, "heal", 0.0), "desc": str(ui.get("desc", "A modded ultimate")),
    }
    var weapon := str(h.get("weapon", "gumdrop"))
    if not D.WEAPONS.has(weapon) and D.WEAPONS.has("mod_" + weapon):
        weapon = "mod_" + weapon
    if not D.WEAPONS.has(weapon):
        weapon = "gumdrop"
    D.HEROES.append({
        "id": id, "name": str(h.get("name", "Mod Hero")), "trait_name": str(h.get("trait_name", "Modded")),
        "trait": str(h.get("trait", "Custom rules")),
        "hp": _num(h, "hp", 100.0), "speed": _num(h, "speed", 260.0), "dmg": _num(h, "dmg", 1.0),
        "aspd": _num(h, "aspd", 1.0), "crit": _num(h, "crit", 0.05), "crit_mult": _num(h, "crit_mult", 2.0),
        "armor": _num(h, "armor", 0.0), "regen": _num(h, "regen", 0.0), "xpt": _num(h, "xpt", 0.0), "aura": _num(h, "aura", 0.0),
        "weapon": weapon, "cost": int(h.get("cost", 15000)), "color": Color(str(h.get("color", "ff6fae"))),
        "ult": ult, "bio": str(h.get("bio", "Added by mod: " + mod_name)),
    })
    if icon_tex != null:
        Sp.register_mod("heroes", id, icon_tex)
    loaded["heroes"] = int(loaded["heroes"]) + 1

static func _add_enemy(e: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(e.get("id", "enemy_%d" % D.ENEMY_ORDER.size()))
    if D.ENEMIES.has(id):
        return
    D.ENEMIES[id] = {
        "cell": id, "hp": _num(e, "hp", 40.0), "speed": _num(e, "speed", 90.0), "dmg": _num(e, "dmg", 12.0),
        "r": _num(e, "r", 24.0), "xp": _num(e, "xp", 2.0), "coin": _num(e, "coin", 0.06), "coin_v": int(e.get("coin_v", 2)),
        "scale": _num(e, "scale", 0.56), "ai": "chase",
    }
    D.ENEMY_ORDER.append(id)
    D.ENEMY_DESC[id] = str(e.get("desc", "Added by mod: " + mod_name))
    D.MOD_ENEMY_MIX.append(id)
    if icon_tex != null:
        Sp.register_mod("monsters", id, icon_tex)
    loaded["enemies"] = int(loaded["enemies"]) + 1

static func _add_boss(b: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(b.get("id", "boss_%d" % D.BOSS_ORDER.size()))
    if D.BOSSES.has(id):
        return
    var pats: Array = b.get("patterns", [])
    if pats.is_empty():
        pats = [
            {"t": "ring", "n": 12, "dmg": 14.0, "speed": 230.0, "cd": 3.2, "phase": 1},
            {"t": "slam", "r": 140.0, "dmg": 26.0, "cd": 4.5, "phase": 1},
            {"t": "fan", "n": 7, "dmg": 14.0, "speed": 260.0, "cd": 3.0, "phase": 2},
            {"t": "summon", "enemy": "wobble", "n": 4, "cd": 7.0, "phase": 3},
        ]
    D.BOSSES[id] = {
        "name": str(b.get("name", "Mod Boss")), "cell": id, "hp": _num(b, "hp", 8000.0), "speed": _num(b, "speed", 60.0),
        "dmg": _num(b, "dmg", 30.0), "r": _num(b, "r", 104.0), "scale": _num(b, "scale", 0.8),
        "xp": _num(b, "xp", 240.0), "coins": int(b.get("coins", 200)), "patterns": pats,
    }
    D.BOSS_ORDER.append(id)
    D.BOSS_DESC[id] = str(b.get("desc", "Added by mod: " + mod_name))
    D.MOD_BOSS_MIX.append(id)
    if icon_tex != null:
        Sp.register_mod("bosses", id, icon_tex)
    loaded["bosses"] = int(loaded["bosses"]) + 1

# ---------------------------------------------------------------- weapons (modding v2)

const WEAPON_KINDS := ["proj", "chain", "slam", "lob", "bee", "boomerang", "drop", "spray", "meteor", "turret", "vortex", "bounce", "orbit"]

## Required stats per weapon kind - a mod's "base" overrides any of these keys.
const WEAPON_BASE := {
    "proj": {"dmg": 12.0, "cd": 0.5, "count": 1.0, "speed": 650.0, "range": 500.0, "pierce": 0.0, "size": 0.55},
    "chain": {"dmg": 16.0, "cd": 1.5, "count": 3.0, "range": 420.0, "jump": 180.0, "falloff": 0.7, "stun": 0.0, "size": 0.5},
    "slam": {"dmg": 30.0, "cd": 2.4, "count": 0.0, "range": 150.0, "knock": 80.0, "size": 0.5},
    "lob": {"dmg": 18.0, "cd": 1.4, "count": 1.0, "range": 380.0, "radius": 80.0, "delay": 0.45, "slow": 0.25, "slow_t": 2.0, "dps": 0.0, "zone_t": 0.6, "splash_pct": 1.0, "size": 0.55},
    "bee": {"dmg": 12.0, "cd": 1.1, "count": 1.0, "range": 420.0, "speed": 520.0, "size": 0.55},
    "boomerang": {"dmg": 16.0, "cd": 1.2, "count": 1.0, "range": 320.0, "speed": 620.0, "pierce": 999.0, "size": 0.55, "pull": 0.0},
    "drop": {"dmg": 0.0, "cd": 1.2, "count": 1.0, "range": 340.0, "radius": 90.0, "delay": 0.2, "dps": 12.0, "zone_t": 3.0, "slow": 0.0, "slow_t": 0.0, "size": 0.6},
    "spray": {"dmg": 8.0, "cd": 1.2, "count": 5.0, "cone": 0.5, "speed": 560.0, "life": 0.4, "size": 0.5, "range": 420.0, "pierce": 0.0, "knock": 0.0},
    "meteor": {"dmg": 40.0, "cd": 2.0, "count": 2.0, "range": 440.0, "radius": 90.0, "delay": 0.7, "size": 0.6},
    "turret": {"dmg": 18.0, "cd": 4.5, "count": 1.0, "life": 8.0, "range": 420.0, "turret_cd": 0.4, "size": 0.5, "pierce": 0.0},
    "vortex": {"dmg": 0.0, "cd": 2.4, "count": 1.0, "range": 340.0, "radius": 100.0, "delay": 0.3, "dps": 14.0, "zone_t": 2.4, "pull": 1.0, "size": 0.6},
    "bounce": {"dmg": 20.0, "cd": 1.1, "count": 1.0, "speed": 620.0, "range": 520.0, "size": 0.55, "bounces": 3.0},
    "orbit": {"dmg": 10.0, "cd": 0.1, "count": 3.0, "radius": 106.0, "speed": 150.0, "size": 0.5},
}

## Merge numeric stat overrides (and the special "cell"/"tint" strings) into a stat dict.
static func _merge_stats(target: Dictionary, src) -> void:
    if typeof(src) != TYPE_DICTIONARY:
        return
    for k in src:
        var key := str(k)
        var v = src[k]
        if typeof(v) == TYPE_STRING:
            if key == "tint":
                target["tint"] = Color(str(v))
            elif key == "cell" and Sp.SHEETS["items"]["names"].has(str(v)):
                target["cell"] = str(v)
        else:
            target[key] = float(v)

static func _add_weapon(w: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(w.get("id", "weapon_%d" % D.WEAPON_ORDER.size()))
    if D.WEAPONS.has(id):
        return
    var kind := str(w.get("kind", "proj"))
    if not WEAPON_KINDS.has(kind):
        kind = "proj"
    var base: Dictionary = WEAPON_BASE[kind].duplicate()
    _merge_stats(base, w.get("base", {}))
    var per := {"dmg": maxf(1.0, roundf(float(base.get("dmg", 10.0)) * 0.25))}
    var pw = w.get("per", {})
    if typeof(pw) == TYPE_DICTIONARY and not pw.is_empty():
        per = {}
        for k in pw:
            per[str(k)] = float(pw[k])
    var mile := {}
    var mw = w.get("mile", {})
    if typeof(mw) == TYPE_DICTIONARY:
        for mk in mw:
            var lvl := int(str(mk))
            var entry := {}
            if typeof(mw[mk]) == TYPE_DICTIONARY:
                for k in mw[mk]:
                    entry[str(k)] = float(mw[mk][k])
            if lvl > 0 and not entry.is_empty():
                mile[lvl] = entry
    var wdef := {
        "name": str(w.get("name", "Mod Weapon")), "icon": id, "kind": kind,
        "color": Color(str(w.get("color", "ff6fae"))), "desc": str(w.get("desc", "Added by mod: " + mod_name)),
        "up": str(w.get("up", "+damage every level")),
        "base": base, "per": per, "mile": mile,
        "evo": "", "evo_passive": "", "evo_name": "", "evo_icon": id, "evo_desc": "", "evo_stats": base.duplicate(),
    }
    # Optional evolutions: "evo_passive" (built-in passive id) + evo_name/evo_desc/evo_stats, and evo2_*.
    var ep := str(w.get("evo_passive", ""))
    if ep != "" and D.PASSIVES.has(ep):
        wdef["evo_passive"] = ep
        wdef["evo_name"] = str(w.get("evo_name", str(wdef["name"]) + " EX"))
        wdef["evo_desc"] = str(w.get("evo_desc", "Evolved: stronger in every way."))
        var es: Dictionary = base.duplicate()
        _merge_stats(es, w.get("evo_stats", {}))
        wdef["evo_stats"] = es
    var ep2 := str(w.get("evo2_passive", ""))
    if ep2 != "" and D.PASSIVES.has(ep2):
        wdef["evo2_passive"] = ep2
        wdef["evo2_name"] = str(w.get("evo2_name", str(wdef["name"]) + " ALT"))
        wdef["evo2_icon"] = id
        wdef["evo2_desc"] = str(w.get("evo2_desc", "Alternate evolution."))
        var es2: Dictionary = base.duplicate()
        _merge_stats(es2, w.get("evo2_stats", {}))
        wdef["evo2_stats"] = es2
    D.WEAPONS[id] = wdef
    D.WEAPON_ORDER.append(id)
    D.MOD_WEAPON_POOL.append(id)
    if icon_tex != null:
        Sp.register_mod("icons", id, icon_tex)
    loaded["weapons"] = int(loaded["weapons"]) + 1

# ---------------------------------------------------------------- trinkets

## Stat mods on a modded trinket, multiplied by the trinket's level (dupes from chests):
## dmg, aspd, speed, hp, crit, armor, regen, leech, gold, xp, pickup, rerolls, revives.
static func _add_trinket(t: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(t.get("id", "trinket_%d" % D.TRINKET_ORDER.size()))
    if D.TRINKETS.has(id):
        return
    D.TRINKETS[id] = {"name": str(t.get("name", "Mod Trinket")), "icon": "trinket:" + id,
        "text": str(t.get("text", "Added by mod: " + mod_name)), "color": Color(str(t.get("color", "ffd23f"))),
        "source": str(t.get("source", "Mod: " + mod_name)), "mod": true}
    D.TRINKET_ORDER.append(id)
    var tm := {}
    var mw = t.get("mods", {})
    if typeof(mw) == TYPE_DICTIONARY:
        for k in mw:
            tm[str(k)] = float(mw[k])
    if not tm.is_empty():
        D.TRINKET_MODS[id] = tm
    var pas := str(t.get("passive", ""))
    if pas != "" and D.PASSIVES.has(pas):
        D.TRINKET_PASSIVE[id] = pas
    if icon_tex != null:
        Sp.register_mod("trinkets", id, icon_tex)
    loaded["trinkets"] = int(loaded["trinkets"]) + 1

# ---------------------------------------------------------------- stages

const BIOME_ROW := {"grass": 0, "street": 1, "sand": 2, "snow": 3, "lava": 4, "marsh": 5, "toy": 6, "sky": 7, "castle": 8, "candy": 9, "moon": 10, "crystal": 11}

static func _add_stage(s: Dictionary, mod_name: String, loaded: Dictionary) -> void:
    var id := "mod_" + str(s.get("id", "stage_%d" % D.STAGES.size()))
    for ss in D.STAGES:
        if str(ss["id"]) == id:
            return
    var biome := str(s.get("biome", "grass"))
    if not D.BIOME_WEAPONS.has(biome):
        biome = "grass"
    var bosses := []
    for b in s.get("bosses", []):
        if D.BOSSES.has(str(b)):
            bosses.append(str(b))
    var pad := ["king_wobble", "conezilla", "slush_king"]
    while bosses.size() < 3:
        bosses.push_front(pad[bosses.size() % 3])
    bosses = bosses.slice(bosses.size() - 3, bosses.size())
    var bk := []
    for v in s.get("boss_kills", [600, 1700, 4200]):
        bk.append(int(v))
    while bk.size() < 3:
        bk.append(int(bk[bk.size() - 1]) + 1000 if not bk.is_empty() else 600)
    bk = bk.slice(0, 3)
    var props := []
    for p in s.get("props", []):
        if Sp.SHEETS["props"]["names"].has(str(p)):
            props.append(str(p))
    if props.is_empty():
        props = ["bush_berry", "flower_tuft", "tree_round", "rock_small"]
    var mix := []
    for m in s.get("mix", []):
        if typeof(m) == TYPE_DICTIONARY and D.ENEMIES.has(str(m.get("id", ""))):
            mix.append({"id": str(m["id"]), "from": maxf(0.0, _num(m, "from", 0.0)), "w": maxf(0.1, _num(m, "w", 3.0))})
    if mix.size() < 2:
        mix = [{"id": "wobble", "from": 0.0, "w": 8.0}, {"id": "grump", "from": 0.0, "w": 4.0}]
    var elites := []
    for v in s.get("elites", [100.0, 240.0, 380.0, 520.0]):
        elites.append(float(v))
    var hordes := []
    for v in s.get("hordes", [200.0, 440.0]):
        hordes.append(float(v))
    var def := {
        "id": id, "name": str(s.get("name", "Mod Stage")), "biome": biome,
        "tile_row": clampi(int(s.get("tile_row", BIOME_ROW.get(biome, 0))), 0, 11),
        "diff": clampf(_num(s, "diff", 1.2), 0.5, 30.0),
        "bosses": bosses, "boss_kills": bk, "cost": int(s.get("cost", 0)),
        "desc": str(s.get("desc", "Added by mod: " + mod_name)),
        "props": props, "mix": mix, "elites": elites, "hordes": hordes,
        "mod": true, "unlock_after": str(s.get("unlock_after", "")),
    }
    if s.has("tint"):
        def["tint"] = Color(str(s["tint"]))
    D.STAGES.append(def)
    loaded["stages"] = int(loaded["stages"]) + 1

# ---------------------------------------------------------------- relics + pets (modding v3)

const RELIC_STAT_KEYS := ["dmg", "spd", "pickup", "coin", "xp", "armor", "regen", "crit", "leech", "reroll", "aspd"]
const PET_ABILITY_KINDS := ["none", "heal", "zap", "nova", "shield", "coin", "gems"]
const PET_ABILITY_TEXT := {"none": "No active ability (passive only)", "heal": "Heals you a little every 15s",
    "zap": "Hurls an orb at the nearest foe every 18s", "nova": "Burns nearby foes every 9s",
    "shield": "Pops a free shield bubble every 22s", "coin": "Drops a bonus coin every 12s", "gems": "Fetches nearby gems every 4s"}

## Modded relic: stat keys use the built-in relic numbers (dmg/spd/pickup/coin/xp/aspd are multipliers,
## e.g. 1.10 = +10%; armor/regen/crit/leech/reroll are flat). Optional "synergy":
## {"with": "<relic id>", "name": "...", "desc": "...", <stat keys>} -> added to D.RELIC_SYNERGIES.
static func _add_relic(r: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(r.get("id", "relic_%d" % D.RELIC_ORDER.size()))
    if D.RELICS.has(id):
        return
    var def := {"name": str(r.get("name", "Mod Relic")), "icon": "relic:" + id,
        "desc": str(r.get("desc", "Added by mod: " + mod_name)), "mod": true}
    for k in RELIC_STAT_KEYS:
        if r.has(k):
            def[k] = float(r[k])
    var md = r.get("mods", {})
    if typeof(md) == TYPE_DICTIONARY:
        for k in md:
            if RELIC_STAT_KEYS.has(str(k)):
                def[str(k)] = float(md[k])
    D.RELICS[id] = def
    D.RELIC_ORDER.append(id)
    if icon_tex != null:
        Sp.register_mod("relics", id, icon_tex)
    var sy = r.get("synergy", {})
    if typeof(sy) == TYPE_DICTIONARY:
        var wth := str(sy.get("with", ""))
        if wth != "" and not D.RELICS.has(wth) and D.RELICS.has("mod_" + wth):
            wth = "mod_" + wth
        if wth != "" and wth != id and D.RELICS.has(wth):
            var sdef := {"id": "modsyn_" + id + "_" + wth, "name": str(sy.get("name", "Mod Synergy")),
                "a": id, "b": wth, "desc": str(sy.get("desc", "Synergy bonus"))}
            for k in RELIC_STAT_KEYS:
                if sy.has(k):
                    sdef[k] = float(sy[k])
            D.RELIC_SYNERGIES.append(sdef)
    loaded["relics"] = int(loaded["relics"]) + 1

## Modded pet: passive stat bonus (+ optional generic periodic ability via "ability_kind").
static func _add_pet(p: Dictionary, mod_name: String, icon_tex: Texture2D, loaded: Dictionary) -> void:
    var id := "mod_" + str(p.get("id", "pet_%d" % D.PET_ORDER.size()))
    if D.PETS.has(id):
        return
    var stat := str(p.get("stat", "dmg"))
    if not ["pickup", "gold", "xp", "aspd", "dmg", "hp", "armor"].has(stat):
        stat = "dmg"
    var ak := str(p.get("ability_kind", "none"))
    if not PET_ABILITY_KINDS.has(ak):
        ak = "none"
    D.PETS[id] = {"name": str(p.get("name", "Mod Pet")), "cell": id, "tint": Color(1, 1, 1),
        "stat": stat, "val": float(p.get("val", 0.05)), "desc": str(p.get("desc", "Added by mod: " + mod_name)),
        "unlock": "Modded", "ability": str(p.get("ability_text", PET_ABILITY_TEXT[ak])),
        "ability_kind": ak, "mod": true, "scale": float(p.get("scale", 0.5))}
    D.PET_ORDER.append(id)
    if icon_tex != null:
        Sp.register_mod("pets", id, icon_tex)
    loaded["pets"] = int(loaded["pets"]) + 1
