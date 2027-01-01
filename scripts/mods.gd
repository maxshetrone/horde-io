extends RefCounted
## Easy modding: a folder inside mods/ with a mod.json (+ icon.svg) adds heroes, enemies and bosses.
## Desktop only (web builds have no mods folder). Folders scanned in order:
##   <exe dir>/mods, res://mods (project folder), user://mods
## See mods/README.md for the guide and mods/example_mod for a template.

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")

static func load_all() -> Dictionary:
    var loaded := {"mods": 0, "heroes": 0, "enemies": 0, "bosses": 0}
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
    var ip := p.path_join("icon.svg")
    if FileAccess.file_exists(ip):
        folder_icon = _tex_from_svg(FileAccess.get_file_as_string(ip))
    for f in d.get_files():
        if f.ends_with(".json"):
            _load_file(p, f, seen, loaded, folder_icon)

static func _tex_from_svg(txt: String, size: int = 256) -> Texture2D:
    var img := Image.new()
    if img.load_svg_from_string(txt, float(size) / 256.0) != OK:
        return null
    img.resize(size, size, Image.INTERPOLATE_BILINEAR)
    return ImageTexture.create_from_image(img)

static func _num(d: Dictionary, k: String, def: float) -> float:
    return float(d.get(k, def))

static func _load_file(dir_path: String, fname: String, seen: Dictionary, loaded: Dictionary, folder_icon: Texture2D) -> void:
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(dir_path.path_join(fname)))
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    var mod: Dictionary = parsed
    var mid := str(mod.get("id", fname.get_basename()))
    if seen.has(mid):
        return
    seen[mid] = true
    loaded["mods"] = int(loaded["mods"]) + 1
    var icon_tex: Texture2D = folder_icon
    var irel := str(mod.get("icon", ""))
    if irel != "" and FileAccess.file_exists(dir_path.path_join(irel)):
        icon_tex = _tex_from_svg(FileAccess.get_file_as_string(dir_path.path_join(irel)))
    var mod_name := str(mod.get("name", mid))
    for h in mod.get("heroes", []):
        _add_hero(h, mod_name, icon_tex, loaded)
    for e in mod.get("enemies", []):
        _add_enemy(e, mod_name, icon_tex, loaded)
    for b in mod.get("bosses", []):
        _add_boss(b, mod_name, icon_tex, loaded)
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
