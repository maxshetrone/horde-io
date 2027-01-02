extends Node2D
## Hero controller: movement, stats, XP, weapon runtime.

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")

var run
var hero: Dictionary = {}
var body: Sprite2D
var shadow: Sprite2D

var x := 0.0
var y := 0.0
var r := 24.0
var facing := 0
var flip := false
var anim := 0.0
var _face := -1
var _flip := false

var hp := 100.0
var level := 1
var xp := 0.0
var xp_next := 10.0
var pending_picks := 0
var revives := 1
var invuln := 0.0
var alive := true
var bubble := false
var bubble_left := 0
var start_weapon := ""
var magnet_t := 0.0
var hurt_flash := 0.0
var ult_charge := 0.0
var ult_max := 45.0
var banish_left := 1
var dash_cd := 0.0
var dash_t := 0.0
var dash_dx := 1.0
var dash_dy := 0.0
var _last_dir := Vector2.ZERO

var max_hp := 100.0
var base_speed := 260.0
var dmg_mult := 1.0
var aspd_mult := 1.0
var crit := 0.05
var crit_mult := 2.0
var armor := 0.0
var regen := 0.0
var pickup_r := 90.0
var xp_mult := 1.0
var gold_mult := 1.0
var split_extra := 0
var range_mult := 1.0
var area_mult := 1.0
var leech := 0.0
var nova_dmg := 0.0
var aura := 0.0
var gear_b: Dictionary = {}
var trinkets: Array = []
var set_procs: Array = []

var weapons: Array = []
var passives := {}
var rerolls := 1
var upgrades_taken := 0

func setup(run_ref, hero_data: Dictionary) -> void:
    run = run_ref
    hero = hero_data
    gear_b = Save.gear_bonus()
    trinkets = Save.data["trinkets"]["equipped"].duplicate()
    set_procs = Save.item_set_procs()
    shadow = Sprite2D.new()
    shadow.texture = Sp.kit("shadow")
    shadow.show_behind_parent = true
    shadow.scale = Vector2(0.62, 0.5)
    shadow.position = Vector2(0, 2)
    add_child(shadow)
    body = Sprite2D.new()
    body.scale = Vector2(0.62, 0.62)
    body.offset = Sp.anchor_offset("heroes", "pip")
    add_child(body)
    rerolls = 2 if Save.has_perk("reroll") else 1
    rerolls += int(Save.talent_sum("rerolls"))
    if trinkets.has("lucky_cat"):
        rerolls += Save.trinket_level("lucky_cat")
    if set_procs.has("free_reroll"):
        rerolls += 1
    if trinkets.has("crown"):
        rerolls += 2
    for tk in trinkets:
        if D.TRINKET_MODS.has(str(tk)):
            rerolls += int(float(D.TRINKET_MODS[str(tk)].get("rerolls", 0.0))) * Save.trinket_level(str(tk))
    banish_left = 1
    ult_charge = 0.0
    ult_max = float(D.ULT_KILLS)
    dash_cd = 0.0
    dash_t = 0.0
    _last_dir = Vector2.ZERO
    if trinkets.has("bubble_wrap"):
        bubble = true
        bubble_left = Save.trinket_level("bubble_wrap")
    for tk in trinkets:
        if D.TRINKET_PASSIVE.has(str(tk)):
            var pkey: String = str(D.TRINKET_PASSIVE[str(tk)])
            passives[pkey] = maxi(int(passives.get(pkey, 0)), Save.trinket_level(str(tk)))
    if trinkets.has("head_start"):
        var hsl := Save.trinket_level("head_start")
        pending_picks += hsl
        level = 1 + hsl
    recompute()
    hp = max_hp
    xp_next = float(D.xp_need(level))
    revives = 1 + int(gear_b.get("revives", 0)) + (1 if Save.has_perk("revive") else 0)
    if int(run.asc) >= 13:
        revives = 0
    if trinkets.has("crown"):
        revives += 2
    for tk in trinkets:
        if D.TRINKET_MODS.has(str(tk)):
            revives += int(float(D.TRINKET_MODS[str(tk)].get("revives", 0.0))) * Save.trinket_level(str(tk))
    var start_wid: String = Save.starter_pick(str(hero["id"]))
    if str(run.starter_override) != "" and D.WEAPONS.has(str(run.starter_override)):
        start_wid = str(run.starter_override)
    start_weapon = start_wid
    add_weapon(start_wid, maxi(wm_start_lvl(start_wid), 1 + int(Save.talent_sum("starter_lvl"))))
    if int(run.starter_evo) > 0:
        var sw = null
        for w in weapons:
            if w["id"] == start_wid:
                sw = w
        if sw != null:
            sw["lvl"] = 5
            sw["evo"] = clampi(int(run.starter_evo), 1, 2)
            _on_weapons_changed()
    if Save.has_perk("arsenal"):
        for wid in D.WEAPON_ORDER:
            if wid != start_wid and add_weapon(wid, maxi(2, wm_start_lvl(wid))):
                break
    body.modulate = Save.skin_tint(str(hero["id"]))
    _update_visual(0.0)

func recompute() -> void:
    var h := hero
    var p := passives
    var ib: Dictionary = Save.item_bonus()
    var pb: Dictionary = Save.pet_bonus()
    for pk in pb:
        ib[pk] = float(ib.get(pk, 0.0)) + float(pb[pk])
    var tmul: float = Save.training_mult(str(h["id"])) * Save.rebirth_stat_mult()
    var new_max: float = (float(h["hp"]) + float(gear_b.get("hp", 0.0)) + 22.0 * float(p.get("iron", 0))) * tmul * (1.0 + float(ib.get("hp", 0.0))) * float(run.boon_hp) * (1.0 + Save.talent_sum("hp"))
    if new_max > max_hp and alive:
        hp = minf(new_max, hp + (new_max - max_hp))
    max_hp = new_max
    hp = minf(hp, max_hp)
    base_speed = float(h["speed"]) * (1.0 + float(gear_b.get("speed", 0.0)) + 0.06 * float(p.get("boots", 0))) * (1.08 if Save.has_perk("swift") else 1.0) * (1.0 + float(ib.get("speed", 0.0))) * float(run.boon_spd) * (1.0 + Save.talent_sum("speed"))
    dmg_mult = float(h["dmg"]) * (1.0 + float(gear_b.get("dmg", 0.0)) + 0.08 * float(p.get("muscle", 0))) * tmul * (1.0 + float(ib.get("dmg", 0.0))) * float(run.boon_dmg) * (1.0 + Save.talent_sum("dmg"))
    aspd_mult = float(h["aspd"]) * (1.0 + float(gear_b.get("aspd", 0.0)) + 0.07 * float(p.get("trigger", 0))) * (1.0 + float(ib.get("aspd", 0.0))) * float(run.pact_aspd) * float(run.relic_aspd) * (1.0 + Save.talent_sum("aspd"))
    crit = float(h["crit"]) + float(gear_b.get("crit", 0.0)) + 0.04 * float(p.get("clover", 0)) + float(ib.get("crit", 0.0)) + float(run.relic_crit)
    crit_mult = float(h["crit_mult"]) + 0.25 * float(p.get("whetstone", 0)) + float(ib.get("critdmg", 0.0))
    range_mult = 1.0 + 0.09 * float(p.get("scope", 0))
    area_mult = 1.0 + 0.09 * float(p.get("chunky", 0))
    leech = 0.15 * float(p.get("leech", 0)) + float(ib.get("leech", 0.0)) + float(run.relic_leech)
    nova_dmg = 8.0 * float(p.get("nova", 0))
    armor = float(h["armor"]) + 1.0 * float(p.get("hat", 0)) + float(ib.get("armor", 0.0)) + float(run.relic_armor)
    regen = float(h["regen"]) + 0.4 * float(p.get("cocoa", 0)) + float(ib.get("regen", 0.0)) + float(run.relic_regen)
    pickup_r = D.PICKUP_BASE * (1.0 + float(gear_b.get("pickup", 0.0)) + 0.22 * float(p.get("magnet", 0)) + float(ib.get("pickup", 0.0))) * float(run.boon_pickup) * (1.0 + Save.talent_sum("pickup"))
    xp_mult = (1.0 + 0.10 * float(p.get("brain", 0))) * (1.0 + float(h.get("xpt", 0.0))) * (1.25 if Save.has_perk("scholar") else 1.0) * (1.0 + float(ib.get("xp", 0.0))) * (1.0 + Save.talent_sum("xp"))
    gold_mult = (1.0 + float(gear_b.get("gold", 0.0)) + 0.08 * float(p.get("purse", 0))) * Save.rebirth_coin_mult() * (1.15 if Save.has_perk("gold") else 1.0) * (1.0 + float(ib.get("gold", 0.0))) * (1.0 + Save.talent_sum("gold"))
    if trinkets.has("piggy_bank"):
        gold_mult *= 1.0 + 0.10 * float(Save.trinket_level("piggy_bank"))
    if trinkets.has("crown"):
        dmg_mult *= 1.5
        aspd_mult *= 1.2
        crit += 0.10
        max_hp *= 1.4
        base_speed *= 1.15
        gold_mult *= 1.25
        xp_mult *= 1.25
    for tk in trinkets:
        if D.TRINKET_MODS.has(str(tk)):
            var tm: Dictionary = D.TRINKET_MODS[str(tk)]
            var tlv: float = float(Save.trinket_level(str(tk)))
            dmg_mult *= 1.0 + float(tm.get("dmg", 0.0)) * tlv
            aspd_mult *= 1.0 + float(tm.get("aspd", 0.0)) * tlv
            base_speed *= 1.0 + float(tm.get("speed", 0.0)) * tlv
            max_hp *= 1.0 + float(tm.get("hp", 0.0)) * tlv
            gold_mult *= 1.0 + float(tm.get("gold", 0.0)) * tlv
            xp_mult *= 1.0 + float(tm.get("xp", 0.0)) * tlv
            pickup_r *= 1.0 + float(tm.get("pickup", 0.0)) * tlv
            crit += float(tm.get("crit", 0.0)) * tlv
            armor += float(tm.get("armor", 0.0)) * tlv
            regen += float(tm.get("regen", 0.0)) * tlv
            leech += float(tm.get("leech", 0.0)) * tlv
    split_extra = D.split_bonus(int(p.get("split", 0)))
    aura = float(h.get("aura", 0.0))

func update(delta: float, move: Vector2) -> void:
    if not alive:
        return
    invuln = maxf(0.0, invuln - delta)
    hurt_flash = maxf(0.0, hurt_flash - delta)
    magnet_t = maxf(0.0, magnet_t - delta)
    if regen > 0.0 and hp < max_hp:
        hp = minf(max_hp, hp + regen * delta)
    var mv := move
    if mv.length() > 1.0:
        mv = mv.normalized()
    if mv.length_squared() > 0.01:
        _last_dir = mv
    dash_cd = maxf(0.0, dash_cd - delta)
    if dash_t > 0.0:
        dash_t -= delta
        x += dash_dx * D.DASH_SPEED * delta + run.wind.x * delta
        y += dash_dy * D.DASH_SPEED * delta + run.wind.y * delta
        mv = Vector2(dash_dx, dash_dy)
    else:
        var hsp: float = base_speed * float(run.hazard_speed)
        x += mv.x * hsp * delta + run.wind.x * delta
        y += mv.y * hsp * delta + run.wind.y * delta
    if run.pull_t > 0.0:
        x += run.pull_v.x * delta
        y += run.pull_v.y * delta
    if mv.length_squared() > 0.01:
        anim += delta * 11.0
        if absf(mv.x) > absf(mv.y) * 0.9:
            facing = 2
            flip = mv.x < 0.0
        elif mv.y < 0.0:
            facing = 1
            flip = false
        else:
            facing = 0
            flip = false
    else:
        anim = lerpf(anim, 0.0, 0.15)
    run.orbit_cx = x
    run.orbit_cy = y - 44.0
    _update_visual(delta)
    _update_weapons(delta)

func _update_visual(delta: float) -> void:
    position = Vector2(x, y)
    if _face != facing:
        _face = facing
        body.texture = Sp.hero_tex(str(hero["id"]), facing)
    if _flip != flip or body.flip_h != flip:
        _flip = flip
        body.flip_h = flip
    var hop := sin(anim) * 0.04
    var sc := 0.62
    body.scale = Vector2(sc * (1.0 + hop), sc * (1.0 - hop))
    body.position = Vector2(0.0, -absf(sin(anim)) * 3.0)
    if hurt_flash > 0.0:
        body.self_modulate = Color(2.6, 1.5, 1.5)
    elif invuln > 0.0 and alive:
        var bl := 1.0 if bool(Save.setting("reduce_flash", false)) else 0.8 + 0.25 * sin(run.run_time * 38.0)
        body.self_modulate = Color(bl + 0.25, bl + 0.25, bl + 0.25)
    else:
        body.self_modulate = Color(1, 1, 1)

func add_ult(n: float) -> void:
    if alive:
        ult_charge = minf(ult_max, ult_charge + n)

func try_dash() -> bool:
    if not alive or dash_cd > 0.0:
        return false
    var d := _last_dir
    if d.length_squared() < 0.01:
        d = Vector2(-1.0 if flip else 1.0, 0.0)
    dash_dx = d.x
    dash_dy = d.y
    dash_t = D.DASH_TIME
    dash_cd = D.DASH_CD * float(hero.get("dash_cd_mul", 1.0))
    invuln = maxf(invuln, D.DASH_TIME + 0.12)
    run.fx.ring(x, y - 14.0, 44.0, Color("bfe8ff"), 0.25)
    run.fx.burst(x, y - 8.0, Color("bfe8ff"), 6, 130.0, 0.3)
    Audio.play("card_pick", -6.0, 1.5)
    return true

func wm_start_lvl(id: String) -> int:
    var lv := D.wm_level(int(Save.data["weapon_kills"].get(id, 0)))
    return 1 + (1 if lv >= 3 else 0) + (1 if lv >= 5 else 0)

func hurt(dmg: float) -> void:
    if not alive:
        return
    if bool(Save.cheat("god", false)):
        return
    if invuln > 0.0:
        return
    if bubble:
        bubble_left -= 1
        if bubble_left <= 0:
            bubble = false
        invuln = 1.0
        run.fx.ring(x, y, 96.0, Color("8fd0ff"), 0.35)
        Audio.play("deny", -3.0, 0.7)
        return
    var taken := float(run.dmg_taken_mul) * (0.85 if set_procs.has("bulwark") else 1.0)
    var d := maxf(2.0, dmg * taken - armor)
    if bool(Save.setting("vibration", true)):
        Input.start_joy_vibration(0, 0.35, 0.35, 0.18)
    hp -= d
    invuln = 0.6
    hurt_flash = 0.0 if bool(Save.setting("reduce_flash", false)) else 0.18
    run.fx.num(x, y - 74.0, int(d), false, 0)
    run.hud.flash_hurt()
    run.world.shake(5.0)
    Audio.play("hurt", -3.0)
    if hp <= 0.0:
        hp = 0.0
        alive = false
        run.on_player_down()

func heal(v: float) -> void:
    if not alive:
        return
    v *= float(run.heal_mul)
    hp = minf(max_hp, hp + v)
    run.fx.num(x, y - 60.0, v, false, 1)

func gain_xp(amount: float) -> void:
    xp += amount * xp_mult * float(Save.cheat("xp_mult", 1))
    while xp >= xp_next:
        xp -= xp_next
        level += 1
        xp_next = float(D.xp_need(level))
        pending_picks += 1

# ------------------------------------------------------------ build
func add_weapon(id: String, lvl: int = 1) -> bool:
    for w in weapons:
        if w["id"] == id:
            return level_weapon(id)
    if weapons.size() >= D.MAX_WEAPONS:
        return false
    weapons.append({"id": id, "lvl": lvl, "evo": false, "t": 0.12 + randf() * 0.18, "wave_t": 0.0, "mods": {}})
    _on_weapons_changed()
    return true

func level_weapon(id: String) -> bool:
    for w in weapons:
        if w["id"] == id:
            if bool(w["evo"]) or int(w["lvl"]) >= 5:
                return false
            w["lvl"] = int(w["lvl"]) + 1
            _on_weapons_changed()
            return true
    return false

func evolve_weapon(id: String, tier: int = 1) -> bool:
    for w in weapons:
        if w["id"] == id and int(w["evo"]) == 0 and int(w["lvl"]) >= 5:
            w["evo"] = tier
            run.evolved_count += 1
            _on_weapons_changed()
            return true
    return false

func add_passive(id: String) -> bool:
    var cur := int(passives.get(id, 0))
    if cur >= int(D.PASSIVES[id]["max"]):
        return false
    if cur == 0 and passives.size() >= D.MAX_PASSIVES:
        return false
    passives[id] = cur + 1
    recompute()
    _on_weapons_changed()
    return true

func _weapon_kind(w: Dictionary) -> String:
    var fd = D.weapon_fusion(w)
    if fd != null:
        return str(fd["kind"])
    return str(D.WEAPONS[w["id"]]["kind"])

func _on_weapons_changed() -> void:
    for w in weapons:
        w.erase("_st")
    run.clear_orbit()
    for wi in weapons.size():
        var w: Dictionary = weapons[wi]
        if _weapon_kind(w) == "orbit":
            run.set_orbit(_weapon_stats(w), dmg_mult, bool(w["evo"]), area_mult, wi)
    if run.hud != null:
        run.hud.mark_dirty()

func _weapon_stats(w: Dictionary) -> Dictionary:
    var def: Dictionary = D.WEAPONS[w["id"]]
    var e := int(w["evo"])
    var base: Dictionary
    var fd = D.weapon_fusion(w)
    if fd != null:
        base = fd["stats"]
    elif e == 1:
        base = def["evo_stats"]
    elif e == 2:
        base = def["evo2_stats"]
    else:
        base = D.weapon_stats(w["id"], int(w["lvl"]))
    var wl := D.wm_level(int(Save.data["weapon_kills"].get(str(w["id"]), 0)))
    var mods: Dictionary = w.get("mods", {})
    var oc := int(w.get("oc", 0))
    if wl <= 0 and mods.is_empty() and oc <= 0:
        return base
    var st: Dictionary = base.duplicate()
    if oc > 0 and st.has("dmg"):
        st["dmg"] = float(st["dmg"]) * (1.0 + 0.08 * float(oc))
    if wl > 0 and st.has("dmg"):
        st["dmg"] = float(st["dmg"]) * (1.0 + 0.01 * float(wl))
    for cid in mods:
        var n: int = int(mods[cid])
        var cname := str(cid)
        if cname == "power" and st.has("dmg"):
            st["dmg"] = float(st["dmg"]) * pow(1.12, float(n))
        elif cname == "rapid" and st.has("cd"):
            st["cd"] = maxf(0.05, float(st["cd"]) * pow(0.86, float(n)))
        elif cname == "wide" and st.has("range"):
            st["range"] = float(st["range"]) * pow(1.15, float(n))
        elif cname == "multi" and st.has("count"):
            st["count"] = int(st["count"]) + n
        elif cname == "pierce" and st.has("pierce"):
            st["pierce"] = int(st["pierce"]) + 2 * n
        elif st.has("dmg"):
            st["dmg"] = float(st["dmg"]) * pow(1.10, float(n))
    return st

## Stats are cached on the weapon dict ("_st") and invalidated in _on_weapons_changed(), so the
## per-frame weapon loop doesn't rebuild the stat dictionary for every weapon every frame.
func _cached_stats(w: Dictionary) -> Dictionary:
    var st = w.get("_st")
    if st == null:
        st = _weapon_stats(w)
        w["_st"] = st
    return st

# ------------------------------------------------------------ firing
func _update_weapons(delta: float) -> void:
    for wi in weapons.size():
        var w: Dictionary = weapons[wi]
        run.cur_wid = wi
        var id: String = w["id"]
        var kind: String = _weapon_kind(w)
        var st := _cached_stats(w)
        if kind == "orbit":
            if st.has("wave_cd"):
                w["wave_t"] = float(w["wave_t"]) - delta
                if float(w["wave_t"]) <= 0.0:
                    w["wave_t"] = float(st["wave_cd"])
                    run.aoe_player(float(st["wave_dmg"]) * dmg_mult, float(st["wave_r"]), float(st.get("knock", 0.0)), Color("ff9fd0"), wi)
            continue
        w["t"] = float(w["t"]) - delta
        if float(w["t"]) > 0.0:
            continue
        w["t"] = float(st["cd"]) / maxf(aspd_mult, 0.2)
        match kind:
            "proj":
                _fire_proj(id, st)
            "chain":
                _fire_chain(st)
            "slam":
                _fire_slam(st)
            "lob":
                _fire_lob(id, st)
            "bee":
                _fire_bee(st)
            "boomerang":
                _fire_boomerang(st)
            "drop":
                _fire_drop(st)
            "spray":
                _fire_spray(st)
            "meteor":
                _fire_meteor(st)
            "turret":
                _fire_turret(st)
            "vortex":
                _fire_vortex(st)
            "bounce":
                _fire_bounce(st)

func _fire_proj(id: String, st: Dictionary) -> void:
    var count := int(st.get("count", 1.0)) + split_extra
    var rng_r := float(st.get("range", 500.0)) * range_mult
    var spd := float(st.get("speed", 600.0))
    var targets := []
    run.nearest_enemies(x, y - 20.0, rng_r, count, targets)
    if targets.is_empty():
        return
    var cell := "gum_pellet"
    if id == "gumdrop":
        cell = "gum_bomb" if st.has("splash") else "gum_pellet"
    elif id == "moon":
        cell = "moon_orb"
    if st.has("cell"):
        cell = str(st["cell"])
    var ox := x
    var oy := y - 34.0
    var a0 := 0.0
    for k in count:
        var ti: int = targets[k % targets.size()]
        var tx: float = run.ex[ti]
        var ty: float = run.ey[ti] - 20.0
        var a := atan2(ty - oy, tx - ox)
        if k == 0:
            a0 = a
        elif k >= targets.size():
            a = a0 + (float(k - targets.size() + 1) * 0.22) * (1.0 if (k % 2) == 0 else -1.0)
        var ch := randf() < crit
        var dmg := float(st["dmg"]) * dmg_mult * (crit_mult if ch else 1.0)
        var life := float(st.get("life", 0.0))
        if life <= 0.0:
            life = rng_r / maxf(spd, 1.0)
        else:
            life *= range_mult
        run.add_pbullet(ox, oy, cos(a) * spd, sin(a) * spd, dmg, float(st.get("size", 0.55)) * area_mult, cell,
            float(st.get("pierce", 0.0)), ch, life, float(st.get("splash", 0.0)) * area_mult, float(st.get("splash_pct", 0.0)),
            float(st.get("slow", 0.0)), float(st.get("slow_t", 0.0)))
    Audio.play("pew_big" if st.has("splash") else "pew", -9.0, 0.92 + randf() * 0.2)
    run.fx.glow(ox + cos(a0) * 30.0, oy + sin(a0) * 30.0, 26.0, Color("ffe0f0"), 0.12)

func _fire_chain(st: Dictionary) -> void:
    var targets := []
    run.nearest_enemies(x, y - 20.0, float(st["range"]) * range_mult, 1, targets)
    if targets.is_empty():
        return
    var from := Vector2(x, y - 44.0)
    var cur: int = targets[0]
    var dmg := float(st["dmg"]) * dmg_mult
    var jumps := int(st["count"])
    var hit := {}
    var stun := float(st.get("stun", 0.0))
    var roll_crit := stun > 0.0 or float(st.get("crit", 0.0)) > 0.0
    for j in jumps:
        if cur < 0 or cur >= run.ecount or hit.has(cur):
            break
        hit[cur] = true
        var tx: float = run.ex[cur]
        var ty: float = run.ey[cur] - 22.0
        var p := Vector2(tx, ty)
        run.fx.line(from, p, Color("7fe7ff"), 0.14, 8.0 if j == 0 else 6.0)
        run.fx.burst(tx, ty, Color("bff3ff"), 3, 120.0, 0.3)
        var ch := roll_crit and randf() < crit
        run.damage_enemy(cur, dmg * (crit_mult if ch else 1.0), ch, stun, 0.0, 0.0, 0.0, 0.0, 0.0, true, run.cur_wid)
        dmg *= float(st["falloff"])
        from = p
        cur = run.nearest_enemy(tx, ty, float(st["jump"]) * range_mult, hit)
    Audio.play("zap", -6.0, 0.95 + randf() * 0.15)

func _fire_slam(st: Dictionary) -> void:
    run.aoe_player(float(st["dmg"]) * dmg_mult, float(st["range"]) * area_mult, float(st.get("knock", 0.0)), Color("ffe0a8"), run.cur_wid)
    run.world.shake(4.0)
    Audio.play("boss_slam", -12.0, 1.5)
    if st.has("crack_dps"):
        for k in int(st["crack_n"]):
            var a := randf() * TAU
            var rr := float(st["range"]) * (0.3 + 0.45 * randf())
            run.add_zone(x + cos(a) * rr, y + sin(a) * rr, float(st["crack_r"]) * area_mult, float(st["crack_dps"]) * dmg_mult,
                float(st["crack_t"]), 0.05, 0.0, 0.0, 0.0, "puddle", Color("ffb08a"))

func _fire_lob(id: String, st: Dictionary) -> void:
    var targets := []
    run.nearest_enemies(x, y - 20.0, float(st["range"]) * range_mult, 1, targets)
    if targets.is_empty():
        return
    var tx: float = run.ex[targets[0]]
    var ty: float = run.ey[targets[0]]
    var cell := "snowcone" if id == "snowcone" else ("puddle" if id == "acorn" else "firefly_jar")
    var col := Color("bfe8ff") if id == "snowcone" else (Color("d8a860") if id == "acorn" else Color("ffcf8a"))
    if st.has("cell"):
        cell = str(st["cell"])
    run.add_zone(tx, ty, float(st["radius"]) * area_mult, float(st.get("dps", 0.0)) * dmg_mult, float(st.get("zone_t", 0.6)), float(st["delay"]),
        float(st["dmg"]) * dmg_mult, float(st.get("slow", 0.0)), float(st.get("slow_t", 0.0)), cell, col,
        float(st.get("burn_dps", 0.0)) * dmg_mult, float(st.get("burn_t", 0.0)))
    if st.has("shards"):
        run.shard_q.append([tx, ty, float(st["delay"]), int(st["shards"]), float(st["shard_dmg"]) * dmg_mult, float(st["shard_range"])])
    Audio.play("pew_big", -8.0, 1.15 if id == "snowcone" else 0.95)

func _fire_bee(st: Dictionary) -> void:
    var n := int(st.get("count", 1.0)) + split_extra
    var targets := []
    run.nearest_enemies(x, y - 20.0, float(st["range"]) * range_mult, n, targets)
    if targets.is_empty():
        return
    for k in n:
        var ti: int = targets[k % targets.size()]
        var a := atan2(run.ey[ti] - (y - 34.0), run.ex[ti] - x) + (0.0 if k == 0 else randf_range(-0.4, 0.4))
        var ch := randf() < crit
        var dmg := float(st["dmg"]) * dmg_mult * (crit_mult if ch else 1.0)
        run.add_pbullet(x, y - 40.0, cos(a) * float(st["speed"]), sin(a) * float(st["speed"]), dmg, float(st["size"]) * area_mult, "bee",
            0.0, ch, 0.55, 0.0, 0.0, 0.0, 0.0, true)
    Audio.play("petal", -9.0, 1.3 + randf() * 0.2)

func _fire_boomerang(st: Dictionary) -> void:
    var targets := []
    run.nearest_enemies(x, y - 20.0, 520.0 * range_mult, 1, targets)
    var base_a := 0.0
    if not targets.is_empty():
        base_a = atan2(run.ey[targets[0]] - (y - 34.0), run.ex[targets[0]] - x)
    var n := int(st.get("count", 1.0)) + split_extra
    for k in n:
        var a := base_a + (float(k) - float(n - 1) * 0.5) * 0.5
        run.add_boomerang(x, y - 34.0, a, float(st["speed"]), float(st["range"]) * range_mult, float(st["dmg"]) * dmg_mult,
            float(st["size"]) * area_mult, randf() < crit, float(st.get("pull", 0.0)))
    Audio.play("pew", -7.0, 0.8)

func _fire_drop(st: Dictionary) -> void:
    var targets := []
    run.nearest_enemies(x, y, float(st["range"]) * range_mult, 1, targets)
    var tx := x + randf_range(-60.0, 60.0)
    var ty := y + randf_range(-60.0, 60.0)
    if not targets.is_empty():
        var ti: int = targets[0]
        tx = run.ex[ti] + randf_range(-18.0, 18.0)
        ty = run.ey[ti] + randf_range(-18.0, 18.0)
    var tint: Color = st.get("tint", Color(1, 1, 1, 0.95))
    run.add_zone(tx, ty, float(st["radius"]) * area_mult, float(st.get("dps", 0.0)) * dmg_mult, float(st.get("zone_t", 0.6)), float(st["delay"]),
        0.0, float(st.get("slow", 0.0)), float(st.get("slow_t", 0.0)), "puddle", tint, float(st.get("burn_dps", 0.0)) * dmg_mult, float(st.get("burn_t", 0.0)), float(st.get("pulse_cd", 0.0)),
        float(st.get("pulse_dmg", 0.0)) * dmg_mult, float(st.get("pulse_r", 0.0)) * area_mult)
    Audio.play("pew", -12.0, 1.35)

func _fire_spray(st: Dictionary) -> void:
    var targets := []
    run.nearest_enemies(x, y - 20.0, float(st["range"]) * range_mult, 1, targets)
    if targets.is_empty():
        return
    var ti: int = targets[0]
    var base_a := atan2(float(run.ey[ti]) - (y - 30.0), float(run.ex[ti]) - x)
    var count := int(st["count"])
    var cone := float(st["cone"])
    var ox := x
    var oy := y - 32.0
    var spd := float(st["speed"])
    var life := float(st["life"]) * range_mult
    var knock := float(st.get("knock", 0.0))
    for k in count:
        var t := 0.0 if count <= 1 else (float(k) / float(count - 1)) * 2.0 - 1.0
        var a := base_a + t * cone * (0.8 + randf() * 0.4)
        var sp := spd * (0.8 + randf() * 0.4)
        var ch := randf() < crit
        var dmg := float(st["dmg"]) * dmg_mult * (crit_mult if ch else 1.0)
        run.add_pbullet(ox, oy, cos(a) * sp, sin(a) * sp, dmg, float(st["size"]) * area_mult, "snowball",
            float(st.get("pierce", 0.0)), ch, life, 0.0, 0.0, 0.0, 0.0, false, knock)
    Audio.play("pew", -11.0, 1.35 + randf() * 0.2)

func _fire_meteor(st: Dictionary) -> void:
    var count := int(st["count"])
    var rng_r := float(st["range"]) * range_mult
    for k in count:
        var targets := []
        run.nearest_enemies(x, y - 20.0, rng_r, 6, targets)
        if targets.is_empty():
            return
        var ti: int = targets[randi() % targets.size()]
        var tx: float = float(run.ex[ti]) + randf_range(-24.0, 24.0)
        var ty: float = float(run.ey[ti]) + randf_range(-24.0, 24.0)
        var rad := float(st["radius"]) * area_mult
        run.add_zone(tx, ty, rad, 0.0, 0.25, float(st["delay"]), float(st["dmg"]) * dmg_mult, 0.0, 0.0,
            "meteor", Color("ffcf8a"), 0.0, 0.0, 0.0, 0.0, 0.0)
        run.fx.warn(tx, ty, rad, float(st["delay"]), Color("ffb36a"))
    Audio.play("pew_big", -8.0, 0.6 + randf() * 0.15)

func _fire_turret(st: Dictionary) -> void:
    var n := int(st.get("count", 1.0))
    for k in n:
        var ox := x + randf_range(-30.0, 30.0)
        var oy := y + randf_range(-6.0, 30.0)
        run.add_turret(ox, oy, float(st["life"]), float(st["dmg"]) * dmg_mult, float(st["turret_cd"]) / maxf(aspd_mult, 0.3),
            float(st["range"]) * range_mult, float(st.get("size", 0.5)) * area_mult, float(st.get("pierce", 0.0)))
    Audio.play("card_pick", -12.0, 1.3)

func _fire_vortex(st: Dictionary) -> void:
    var n := int(st.get("count", 1.0))
    var rng_r := float(st["range"]) * range_mult
    for k in n:
        var targets := []
        run.nearest_enemies(x, y - 20.0, rng_r, 6, targets)
        if targets.is_empty():
            return
        var ti: int = targets[randi() % targets.size()]
        var tx: float = float(run.ex[ti]) + randf_range(-20.0, 20.0)
        var ty: float = float(run.ey[ti]) + randf_range(-20.0, 20.0)
        run.add_zone(tx, ty, float(st["radius"]) * area_mult, float(st.get("dps", 0.0)) * dmg_mult, float(st["zone_t"]), float(st["delay"]),
            0.0, 0.0, 0.0, "puddle", Color("6a3ae0"), 0.0, 0.0, 0.0, 0.0, 0.0, float(st.get("pull", 0.8)))
    Audio.play("summon", -8.0, 1.5 + randf() * 0.2)

func _fire_bounce(st: Dictionary) -> void:
    var n := int(st.get("count", 1.0)) + split_extra
    var targets := []
    run.nearest_enemies(x, y - 20.0, float(st["range"]) * range_mult, 1, targets)
    var base_a := randf() * TAU
    if not targets.is_empty():
        base_a = atan2(run.ey[targets[0]] - (y - 34.0), run.ex[targets[0]] - x)
    var bounces := int(st.get("bounces", 2.0))
    var always_crit := float(st.get("crit", 0.0)) > 0.0
    for k in n:
        var a := base_a + (float(k) - float(n - 1) * 0.5) * 0.4
        var ch := always_crit or randf() < crit
        var dmg := float(st["dmg"]) * dmg_mult * (crit_mult if ch else 1.0)
        run.add_bounce(x, y - 34.0, a, float(st["speed"]), float(st["range"]) * range_mult, dmg, float(st["size"]) * area_mult, ch, bounces)
    Audio.play("pew", -8.0, 1.15)
