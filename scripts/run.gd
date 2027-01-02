extends Node2D
## Run controller: SoA pools, spatial hash, waves, boss, pickups, XP, cheats, results.

signal levelup_opened(choices: Array, pending: int, rerolls: int)
signal results_ready(stats: Dictionary)
signal revive_offered(left: int)

const D = preload("res://scripts/data.gd")
const Sp = preload("res://scripts/sprites.gd")
const WorldScript = preload("res://scripts/world.gd")
const PlayerScript = preload("res://scripts/player.gd")
const FxScript = preload("res://scripts/fx.gd")
const HudScript = preload("res://scripts/hud.gd")
const Ui = preload("res://scripts/ui.gd")

const MAXE := 420
const MAXB := 300
const MAXK := 320
const MAXZ := 28
const MAXT := 8
const CELL_SHIFT := 6
const SHIELD_MUL := 0.55
const PICKUP_KINDS := ["gem_green", "gem_blue", "gem_rainbow", "coin", "coin_bag", "heart", "magnet", "bomb", "star", "coin_bag", "coin_bag", "star", "sparkle", "coin_bag"]
const PICKUP_DEF := [1.0, 5.0, 25.0, 1.0, 25.0, 25.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
const PICKUP_SCALE := [0.42, 0.47, 0.58, 0.4, 0.5, 0.5, 0.5, 0.5, 0.64, 0.72, 0.66, 0.74, 0.66, 0.72]

var stage: Dictionary = {}
var stage_idx := 0
var disc_t := 3.0
var diff := 1.0
var hero: Dictionary = {}
var player
var world
var fx
var hud
var rng := RandomNumberGenerator.new()

var state := "play"
var paused := false
var choosing := false
var cur_choices: Array = []
var run_time := 0.0
var kills := 0
var elites_killed := 0
var coins := 0
var coins_picked := 0
var gems_collected := 0
var bombs_used := 0
var evolved_count := 0
var end_timer := 0.0
var coin_streak := 0
var coin_streak_t := 0.0
var ev_list: Array = []
var ev_i := 0
var spawn_acc := 0.0
var aoe_q: Array = []
var shard_q: Array = []
var grid := {}
var grid_keys: Array = []


# enemies (SoA)
var ecount := 0
var ex := PackedFloat32Array(); var ey := PackedFloat32Array()
var ekx := PackedFloat32Array(); var eky := PackedFloat32Array()
var ehp := PackedFloat32Array(); var espd := PackedFloat32Array()
var edmg := PackedFloat32Array(); var er := PackedFloat32Array()
var exx := PackedFloat32Array(); var eanim := PackedFloat32Array()
var eflash := PackedFloat32Array(); var eslow := PackedFloat32Array()
var eslow_t := PackedFloat32Array(); var eburn := PackedFloat32Array()
var eburn_t := PackedFloat32Array(); var eburn_tick := PackedFloat32Array()
var efuse := PackedFloat32Array(); var eorbit_cd := PackedFloat32Array()
var escale := PackedFloat32Array(); var eshott := PackedFloat32Array()
var etype := PackedInt32Array(); var eflags := PackedInt32Array(); var epuid := PackedInt32Array()
var espr: Array[Sprite2D] = []
var t_ids: Array = []
var t_def: Array = []
var t_ai := PackedInt32Array()
var t_burst := PackedFloat32Array()
var t_keep := PackedFloat32Array()
var t_shotcd := PackedFloat32Array()
var t_shotspeed := PackedFloat32Array()
var t_shotdmg := PackedFloat32Array()
var t_fuse := PackedFloat32Array()
var t_blast := PackedFloat32Array()
var t_split_n := PackedInt32Array()
var t_split_to := PackedInt32Array()
var t_sum_to := PackedInt32Array()
var t_sum_n := PackedInt32Array()
var t_lunge := PackedFloat32Array()
var t_shield_r := PackedFloat32Array()
var t_coin := PackedFloat32Array()
var t_coinv := PackedInt32Array()
var t_pop := PackedInt32Array()
var t_dr := PackedFloat32Array()
var t_heal := PackedFloat32Array()
var t_tex: Array = []
var t_off: Array = []
var t_col: Array = []

# bullets (SoA): btype 0 player, 1 enemy shot, 2 orbit petal, 3 boomerang
var bcount := 0
var buid_next := 0
var bx := PackedFloat32Array(); var by := PackedFloat32Array()
var bvx := PackedFloat32Array(); var bvy := PackedFloat32Array()
var bdmg := PackedFloat32Array(); var blife := PackedFloat32Array()
var bpierce := PackedFloat32Array(); var br := PackedFloat32Array()
var bslow := PackedFloat32Array(); var bslow_t := PackedFloat32Array()
var bsplash := PackedFloat32Array(); var bsplash_pct := PackedFloat32Array()
var bspeed := PackedFloat32Array(); var btravel := PackedFloat32Array()
var brange := PackedFloat32Array(); var bpull := PackedFloat32Array()
var bk := PackedFloat32Array(); var bcell := PackedInt32Array()
var btype := PackedInt32Array(); var bcrit := PackedInt32Array()
var bflags := PackedInt32Array(); var buid := PackedInt32Array()
var bspr: Array[Sprite2D] = []
var orbit_cx := 0.0
var orbit_cy := 0.0
var orbit_speed := 0.0

# pickups
var kcount := 0
var kx := PackedFloat32Array(); var ky := PackedFloat32Array()
var kval := PackedFloat32Array(); var kage := PackedFloat32Array()
var ktype := PackedInt32Array(); var kflags := PackedInt32Array()
var kspr: Array[Sprite2D] = []

# zones
var zcount := 0
var zx := PackedFloat32Array(); var zy := PackedFloat32Array()
var zr := PackedFloat32Array(); var zdps := PackedFloat32Array()
var zlife := PackedFloat32Array(); var zdelay := PackedFloat32Array()
var ztick := PackedFloat32Array(); var zburst := PackedFloat32Array()
var zslow := PackedFloat32Array(); var zslow_t := PackedFloat32Array()
var zburn := PackedFloat32Array(); var zburn_t := PackedFloat32Array()
var zpulse_cd := PackedFloat32Array(); var zpulse_dmg := PackedFloat32Array()
var zpulse_r := PackedFloat32Array(); var zpulse_t := PackedFloat32Array()
var zpull := PackedFloat32Array()
var zspr: Array[Sprite2D] = []

# boss
var boss_on := false
var boss_def: Dictionary = {}
var boss_x := 0.0
var boss_y := 0.0
var boss_hp := 0.0
var boss_max := 1.0
var boss_r := 100.0
var boss_spd := 60.0
var boss_dmg := 25.0
var boss_scale := 0.78
var boss_phase := 1
var boss_state := 0
var boss_t := 0.0
var boss_dx := 0.0
var boss_dy := 0.0
var boss_pat: Array = []
var boss_anim := 0.0
var boss_flash := 0.0
var boss_hit_cd := 0.0
var boss_spr: Sprite2D
var boss_roster: Array = []
var boss_kill_targets: Array = []
var boss_index := 0
var boss_is_final := false
var boss_delay := 0.0
var boss_age := 0.0
var boss_enraged := false
var boss_pat_mult := 1.0
var nova_busy := false
var chaos := false
var daily := false
var coin_boost := 1.0
var xp_boost := 1.0
var base_diff := 1.0
var overdrive := false
var stage_cleared := false
var clear_time := 0.0
var od_time := 0.0
var od_kills_next := 0
var od_wave := 0
var od_mul := 1.0
var rush := false
var rush_i := 0
var rush_tier := 0
var rush_n := 8
var weekly_event: Dictionary = {}
var blitz := false
var blitz_i := 0
var blitz_n := 0
var relic_rush := false
var daily_mod: Dictionary = {}
var endless_tier := 0
var odyssey := -1
var carry: Dictionary = {}
var medal_tier := 0
var medal_reward := 0
var hazard_kind := "eruption"
var hazard_name := ""
var hazard_color: Color = Color(1, 1, 1)
var hazard_t := 34.0
var hazard_speed := 1.0
var hazard_rate_mul := 1.0
var wind := Vector2.ZERO
var gust_t := 0.0
var pull_t := 0.0
var pull_v := Vector2.ZERO
var pull_force := 0.0
var shrine_t := 40.0
var chest_t := 65.0
var weekly := false
var mut_list: Array = []
var spawn_mul := 1.0
var ehp_mul := 1.0
var espd_mul := 1.0
var edmg_mul := 1.0
var dmg_taken_mul := 1.0
var cur_wid := -1
var kill_wid := -1
var wkills := {}
var wdmg := {}
var banished_ids: Array = []
var boss_awakened := false
var music_state := "run"
var eaffix := PackedInt32Array()
var bwid := PackedInt32Array()
var zwid := PackedInt32Array()
var tur_wid := PackedInt32Array()
var pet_spr: Sprite2D = null
var boon_hp := 1.0
var boon_spd := 1.0
var boon_dmg := 1.0
var boon_pickup := 1.0
var boon_choices: Array = []
var boon_picked := ""
var asc := 0
var seed_str := ""
var heal_mul := 1.0
var pick_kind := ""
var pick_ctx := {}
var pick_queue: Array = []
var peddler_t := 80.0
var rift_spawn_t := 60.0
var rift_t := 0.0
var chase_spawn_t := 140.0
var chase_e := -1
var chase_t := -1.0
var practice := ""
var trial := ""
var endless := false
var daily_plus := false
var freeze_t := 0.0
var weapon_pool: Array = []
var starter_override := ""
var starter_evo := 0
var sandbox := false
var curses_taken: Array = []
var no_hearts := false
var edr_mul := 1.0
var espd_base := 1.0
var pact_aspd := 1.0
var gamble_t := 0.0
var cursedchest_t := 0.0
var starfall_t := 8.0
var fusions_count := 0
var pet_ab_t := 4.0
var bounties: Array = []
var bounty_rev := 0
var props_smashed := 0
var eshield := PackedFloat32Array()
var rec_time := false
var speedrun := false
var pb_time := 0.0
var relic_armor := 0.0
var relic_regen := 0.0
var relic_crit := 0.0
var relic_aspd := 1.0
var relics_taken: Array = []
var rumble := false
var relic_leech := 0.0
var relic_rev := 0
var relic_coil_t := 10.0
var fx_throttled := false
var frame_bad := 0
var ng := false
var speed_mode := false
var relic_rerolls := 1
var boss_splits: Array = []
var synergies_done: Array = []
var od_ev_t := 30.0
var coin_rush_t := 0.0

signal pick_opened(title: String, sub: String, opts: Array, skip_label: String)
# turrets
var tur_count := 0
var tur_x := PackedFloat32Array(); var tur_y := PackedFloat32Array()
var tur_life := PackedFloat32Array(); var tur_cd := PackedFloat32Array()
var tur_rate := PackedFloat32Array(); var tur_dmg := PackedFloat32Array()
var tur_range := PackedFloat32Array(); var tur_size := PackedFloat32Array()
var tur_pierce := PackedFloat32Array()
var tur_spr: Array[Sprite2D] = []

func begin(stage_data: Dictionary, hero_data: Dictionary, opts: Dictionary = {}) -> void:
	stage = stage_data
	stage_idx = D.stage_index(stage["id"])
	chaos = bool(opts.get("chaos", false))
	daily = bool(opts.get("daily", false))
	rush = bool(opts.get("rush", false))
	rush_tier = clampi(int(opts.get("rush_tier", 0)), 0, D.RUSH_TIERS.size() - 1) if rush else 0
	blitz = bool(opts.get("blitz", false))
	odyssey = int(opts.get("odyssey", -1))
	carry = opts.get("carry", {})
	relic_rush = bool(opts.get("relic_rush", false))
	rush_n = int(D.RUSH_TIERS[rush_tier]["n"]) if rush else D.RUSH_N
	weekly = bool(opts.get("weekly", false))
	medal_tier = int(opts.get("medal", 0))
	coin_boost = D.CHAOS_COINS if chaos else 1.0
	xp_boost = D.CHAOS_XP if chaos else 1.0
	if blitz:
		diff = D.BLITZ_DIFF * (D.CHAOS_DIFF if chaos else 1.0)
		base_diff = diff
	elif rush:
		diff = float(D.RUSH_TIERS[rush_tier]["diff"]) * (D.CHAOS_DIFF if chaos else 1.0)
	else:
		diff = float(stage["diff"]) * (float(D.MEDAL_DIFF[medal_tier - 1]) if medal_tier > 0 and medal_tier <= 3 else 1.0) * (D.CHAOS_DIFF if chaos else 1.0)
	ng = bool(opts.get("ng", false))
	if ng:
		diff *= D.NG_DIFF
	base_diff = diff
	mut_list = []
	for mid in opts.get("mutators", []):
		var mid_s: String = str(mid)
		if not D.MUTATORS.has(mid_s):
			continue
		mut_list.append(mid_s)
		match mid_s:
			"swarm":
				spawn_mul *= 2.0
				ehp_mul *= 0.5
			"glass":
				dmg_taken_mul = 2.0
			"speed":
				espd_mul *= 1.25
			"fury":
				edmg_mul *= 1.35
	var mb: Dictionary = {"coin": 0.0, "xp": 0.0}
	for mid2 in mut_list:
		mb["coin"] = float(mb["coin"]) + float(D.MUTATORS[mid2].get("coin", 0.0))
		mb["xp"] = float(mb["xp"]) + float(D.MUTATORS[mid2].get("xp", 0.0))
	coin_boost *= 1.0 + float(mb["coin"])
	xp_boost *= 1.0 + float(mb["xp"])
	if weekly:
		weekly_event = Save.weekly_event()
		coin_boost *= float(weekly_event.get("coins", 1.0))
		spawn_mul *= float(weekly_event.get("spawn", 1.0))
		espd_mul *= float(weekly_event.get("espd", 1.0))
		ehp_mul *= float(weekly_event.get("ehp", 1.0))
	if daily:
		daily_mod = Save.daily_modifier()
		coin_boost *= float(daily_mod.get("coins", 1.0))
		spawn_mul *= float(daily_mod.get("spawn", 1.0))
		espd_mul *= float(daily_mod.get("espd", 1.0))
		ehp_mul *= float(daily_mod.get("ehp", 1.0))
		dmg_taken_mul *= float(daily_mod.get("dmg_taken", 1.0))
		xp_boost *= float(daily_mod.get("xp", 1.0))
	boss_awakened = medal_tier >= 3
	boon_hp = 1.0
	boon_spd = 1.0
	boon_dmg = 1.0
	boon_pickup = 1.0
	boon_choices = []
	boon_picked = ""
	heal_mul = 1.0
	hazard_rate_mul = 1.0
	pick_kind = ""
	pick_ctx = {}
	pick_queue.clear()
	rift_t = 0.0
	chase_e = -1
	chase_t = -1.0
	freeze_t = 0.0
	practice = str(opts.get("practice", ""))
	trial = str(opts.get("trial", ""))
	endless = bool(opts.get("endless", false))
	daily_plus = bool(opts.get("daily_plus", false))
	if practice != "":
		diff = 1.35
	if rush or blitz or odyssey >= 0 or endless or daily_plus or practice != "":
		weapon_pool = D.WEAPON_ORDER.duplicate()
	else:
		weapon_pool = D.BIOME_WEAPONS.get(str(stage.get("biome", "grass")), D.WEAPON_ORDER).duplicate()
	for mw in D.MOD_WEAPON_POOL:
		if not weapon_pool.has(mw):
			weapon_pool.append(mw)
	asc = clampi(int(opts.get("asc", 0)), 0, D.ASC_MAX)
	no_hearts = false
	edr_mul = 1.0
	pact_aspd = 1.0
	curses_taken = []
	starter_override = str(opts.get("starter", ""))
	starter_evo = int(opts.get("starter_evo", 0))
	sandbox = bool(opts.get("sandbox", false))
	if asc > 0:
		diff = base_diff * float(D.ASC_DIFF[asc])
		if asc >= 2:
			espd_mul *= 1.10
		if asc >= 3:
			heal_mul = 0.6
		if asc >= 4:
			edmg_mul *= 1.20
		if asc >= 5:
			spawn_mul *= 1.30
		if asc >= 6:
			ehp_mul *= 1.12
		if asc >= 7:
			hazard_rate_mul = 1.3
		if asc >= 11:
			no_hearts = true
		if asc >= 12:
			edr_mul = 0.8
		coin_boost *= 1.0 + 0.12 * float(asc)
		xp_boost *= 1.0 + 0.06 * float(asc)
	espd_base = espd_mul
	if sandbox:
		weapon_pool = D.WEAPON_ORDER.duplicate()
	cur_wid = -1
	kill_wid = -1
	wkills = {}
	wdmg = {}
	banished_ids = []
	music_state = ""
	var hz: Dictionary = D.HAZARDS.get(str(stage.get("biome", "grass")), D.HAZARDS["grass"])
	hazard_kind = str(hz["kind"])
	hazard_name = str(hz["name"])
	hazard_color = hz["color"]
	hazard_t = 34.0
	hazard_speed = 1.0
	wind = Vector2.ZERO
	gust_t = 0.0
	pull_t = 0.0
	pull_v = Vector2.ZERO
	pull_force = 0.0
	boss_roster = stage["bosses"].duplicate()
	if not D.MOD_BOSS_MIX.is_empty() and not rush:
		boss_roster[boss_roster.size() - 1] = str(D.MOD_BOSS_MIX[rng.randi_range(0, D.MOD_BOSS_MIX.size() - 1)])
	boss_kill_targets = stage["boss_kills"].duplicate()
	hero = hero_data
	seed_str = str(opts.get("seed", ""))
	if seed_str != "":
		rng.seed = hash("sn-seed:" + seed_str)
	else:
		rng.randomize()
		seed_str = str(100000 + (absi(int(rng.seed)) % 900000))
	peddler_t = 70.0 + rng.randf() * 45.0
	rift_spawn_t = 50.0 + rng.randf() * 40.0
	chase_spawn_t = 120.0 + rng.randf() * 60.0
	gamble_t = 95.0 + rng.randf() * 55.0
	cursedchest_t = 150.0 + rng.randf() * 60.0
	starfall_t = 8.0
	fusions_count = 0
	pet_ab_t = 4.0
	props_smashed = 0
	rec_time = false
	relic_armor = 0.0
	relic_regen = 0.0
	relic_crit = 0.0
	relic_aspd = 1.0
	relics_taken = []
	relic_leech = 0.0
	relic_rev = 0
	relic_coil_t = 10.0
	speed_mode = bool(opts.get("speed", false))
	speedrun = bool(Save.setting("speedrun", false)) or speed_mode
	boss_splits = []
	relic_rerolls = 1 + int(Save.talent_sum("relic_rerolls"))
	synergies_done = []
	blitz_i = 0
	blitz_n = 0
	endless_tier = 0
	od_ev_t = 30.0
	coin_rush_t = 0.0
	pb_time = 0.0
	if not rush and practice == "" and not sandbox:
		var pbb: Dictionary = Save.stage_best(str(stage["id"]))
		if bool(pbb.get("cleared", false)):
			pb_time = float(pbb.get("best_time", 0.0))
	rumble = bool(opts.get("rumble", false))
	ng = bool(opts.get("ng", false))
	speed_mode = bool(opts.get("speed", false))
	if rumble:
		coin_boost *= 1.25
	if relic_rush:
		coin_boost *= D.RELIC_RUSH_COINS
	if ng:
		coin_boost *= D.NG_COINS
	_init_bounties()
	_init_arrays()
	world = WorldScript.new()
	add_child(world)
	world.setup(stage)
	fx = FxScript.new()
	add_child(fx)
	fx.set_font(Ui.font())
	fx.low_fx = bool(Save.setting("low_fx", false))
	_init_pools()
	player = PlayerScript.new()
	world.ysort.add_child(player)
	player.setup(self, hero)
	if odyssey >= 0 and not carry.is_empty():
		_apply_carry()
	var pet_id: String = Save.pet_selected()
	if pet_id != "" and Save.pet_unlocked(pet_id) and D.PETS.has(pet_id):
		var pd: Dictionary = D.PETS[pet_id]
		pet_spr = Sp.make_sprite("pets", pet_id, 0.52)
		pet_spr.position = Vector2(player.x - 40.0, player.y + 8.0)
		world.ysort.add_child(pet_spr)
	hud = HudScript.new()
	add_child(hud)
	hud.setup(self)
	_init_events()
	hud.mark_dirty()
	if asc >= 14:
		_apply_curse(str(D.CURSE_ORDER[rng.randi_range(0, D.CURSE_ORDER.size() - 1)]))
	var pending_boon: String = str(opts.get("boon", ""))
	if pending_boon != "":
		_apply_boon(pending_boon)
	elif not bool(opts.get("no_boon", false)):
		var pool := D.BOON_ORDER.duplicate()
		for i in 3:
			var bi: int = rng.randi_range(0, pool.size() - 1)
			boon_choices.append(str(pool[bi]))
			pool.remove_at(bi)
		state = "boon"
		paused = true
	if blitz:
		boss_delay = 1.2
	var rr_n: int = int(Save.talent_sum("start_relics"))
	if relic_rush:
		rr_n += D.RELIC_RUSH_N
	if rr_n > 0:
		var rr_pool := D.RELIC_ORDER.duplicate()
		for rr_k in rr_n:
			if rr_pool.is_empty():
				break
			var rr_i: int = rng.randi_range(0, rr_pool.size() - 1)
			_apply_relic(str(rr_pool[rr_i]))
			rr_pool.remove_at(rr_i)
	if practice != "":
		boss_roster = [practice]
		boss_kill_targets = [9999990, 9999990, 9999990]
		boss_index = 0
		spawn_boss()
	elif endless and state == "play":
		state = "cleared"
		end_timer = 0.01
	if state == "play":
		announce(str(stage["name"]).to_upper() + " - GO!", Color("ffe066"))

func _init_events() -> void:
	ev_list.clear()
	for t in stage["elites"]:
		ev_list.append({"t": float(t), "kind": "elite"})
	for t in stage["hordes"]:
		ev_list.append({"t": float(t), "kind": "horde"})
	ev_list.append({"t": 190.0, "kind": "ambush"})
	ev_list.append({"t": 400.0, "kind": "ambush"})
	ev_list.sort_custom(func(a, b): return float(a["t"]) < float(b["t"]))
	ev_i = 0

## Roll 2 random in-run bounties (mini-objectives that pay bonus run coins).
func _init_bounties() -> void:
	bounties = []
	bounty_rev = 0
	var pool := D.BOUNTY_TEMPLATES.duplicate()
	for k in 2:
		if pool.is_empty():
			break
		var bi: int = rng.randi_range(0, pool.size() - 1)
		var t: Dictionary = pool[bi]
		pool.remove_at(bi)
		var steps: int = int((int(t["max"]) - int(t["min"])) / int(t["step"]))
		var target: int = int(t["min"]) + int(t["step"]) * rng.randi_range(0, steps)
		bounties.append({"id": str(t["id"]), "text": str(t["text"]) % target, "target": target, "progress": 0, "done": false, "reward": int(t["reward"])})

func _update_bounties() -> void:
	if bounties.is_empty():
		return
	for b in bounties:
		if bool(b["done"]):
			continue
		var prog := 0
		match str(b["id"]):
			"kills":
				prog = kills
			"coins":
				prog = coins_picked
			"gems":
				prog = gems_collected
			"props":
				prog = props_smashed
			"elites":
				prog = elites_killed
		var newp: int = mini(prog, int(b["target"]))
		if newp != int(b["progress"]):
			b["progress"] = newp
			bounty_rev += 1
		if prog >= int(b["target"]):
			b["done"] = true
			bounty_rev += 1
			var rew: int = int(round(float(b["reward"]) * player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost))
			coins += rew
			announce("BOUNTY: %s! +%d" % [str(b["text"]).to_upper(), rew], Color("ffe066"))
			Audio.play("purchase", -4.0)

## Size every pool array. Must run before the player (and its starter weapon) is created,
## so orbit weapons can register their bullets during player.setup().
func _init_arrays() -> void:
	tur_x.resize(MAXT); tur_y.resize(MAXT); tur_life.resize(MAXT); tur_cd.resize(MAXT)
	tur_rate.resize(MAXT); tur_dmg.resize(MAXT); tur_range.resize(MAXT); tur_size.resize(MAXT); tur_pierce.resize(MAXT)
	ex.resize(MAXE); ey.resize(MAXE); ekx.resize(MAXE); eky.resize(MAXE)
	ehp.resize(MAXE); espd.resize(MAXE); edmg.resize(MAXE); er.resize(MAXE)
	exx.resize(MAXE); eanim.resize(MAXE); eflash.resize(MAXE); eslow.resize(MAXE)
	eslow_t.resize(MAXE); eburn.resize(MAXE); eburn_t.resize(MAXE); eburn_tick.resize(MAXE)
	efuse.resize(MAXE); eorbit_cd.resize(MAXE); escale.resize(MAXE); eshott.resize(MAXE)
	etype.resize(MAXE); eflags.resize(MAXE); epuid.resize(MAXE)
	eaffix.resize(MAXE); bwid.resize(MAXB); zwid.resize(MAXZ); tur_wid.resize(MAXT)
	eshield.resize(MAXE)
	bx.resize(MAXB); by.resize(MAXB); bvx.resize(MAXB); bvy.resize(MAXB)
	bdmg.resize(MAXB); blife.resize(MAXB); bpierce.resize(MAXB); br.resize(MAXB)
	bslow.resize(MAXB); bslow_t.resize(MAXB); bsplash.resize(MAXB); bsplash_pct.resize(MAXB)
	bspeed.resize(MAXB); btravel.resize(MAXB); brange.resize(MAXB); bpull.resize(MAXB)
	bk.resize(MAXB); bcell.resize(MAXB); btype.resize(MAXB); bcrit.resize(MAXB)
	bflags.resize(MAXB); buid.resize(MAXB)
	kx.resize(MAXK); ky.resize(MAXK); kval.resize(MAXK); kage.resize(MAXK)
	ktype.resize(MAXK); kflags.resize(MAXK)
	zx.resize(MAXZ); zy.resize(MAXZ); zr.resize(MAXZ); zdps.resize(MAXZ)
	zlife.resize(MAXZ); zdelay.resize(MAXZ); ztick.resize(MAXZ); zburst.resize(MAXZ)
	zslow.resize(MAXZ); zslow_t.resize(MAXZ); zburn.resize(MAXZ); zburn_t.resize(MAXZ)
	zpulse_cd.resize(MAXZ); zpulse_dmg.resize(MAXZ); zpulse_r.resize(MAXZ); zpulse_t.resize(MAXZ)
	zpull.resize(MAXZ)

func _init_pools() -> void:
	t_ids = D.ENEMY_ORDER.duplicate()
	for id in t_ids:
		var def: Dictionary = D.ENEMIES[id]
		t_def.append(def)
		var ai := str(def["ai"])
		var ai_n := 0
		if ai == "zigzag":
			ai_n = 1
		elif ai == "spitter":
			ai_n = 2
		elif ai == "kaboom":
			ai_n = 3
		elif ai == "medic":
			ai_n = 4
		elif ai == "flee":
			ai_n = 5
		elif ai == "lunger":
			ai_n = 6
		elif ai == "summon":
			ai_n = 7
		elif ai == "shielder":
			ai_n = 8
		t_ai.append(ai_n)
		t_dr.append(float(def.get("armor", 1.0)))
		t_heal.append(float(def.get("heal", 0.0)))
		t_burst.append(float(def.get("burst", 0.0)))
		t_keep.append(float(def.get("keep", 300.0)))
		t_shotcd.append(float(def.get("shot_cd", 2.2)))
		t_shotspeed.append(float(def.get("shot_speed", 240.0)))
		t_shotdmg.append(float(def.get("shot_dmg", 10.0)))
		t_fuse.append(float(def.get("fuse", 0.6)))
		t_blast.append(float(def.get("blast", 90.0)))
		t_split_n.append(int(def.get("split_n", 0)))
		var stn: String = str(def.get("split", ""))
		t_split_to.append(t_ids.find(stn) if stn != "" else -1)
		var sumn: String = str(def.get("summon", ""))
		t_sum_to.append(t_ids.find(sumn) if sumn != "" else -1)
		t_sum_n.append(int(def.get("summon_n", 2)))
		t_lunge.append(float(def.get("lunge", 800.0)))
		t_shield_r.append(float(def.get("shield_r", 150.0)))
		t_coin.append(float(def.get("coin", 0.0)))
		t_coinv.append(int(def.get("coin_v", 1)))
		t_tex.append(Sp.tex("monsters", def["cell"]))
		t_off.append(Sp.anchor_offset("monsters", def["cell"]))
		var pi := 0
		if float(def["hp"]) >= 80.0:
			pi = 2
		elif float(def["hp"]) >= 30.0:
			pi = 1
		t_pop.append(pi)
		t_col.append(Color("ff9ccc") if pi == 1 else (Color("a8d8ff") if pi == 2 else Color("c4f59a")))
	for i in MAXE:
		var s: Sprite2D = Sp.make_sprite("monsters", 0)
		var sh := Sprite2D.new()
		sh.texture = Sp.kit("shadow")
		sh.show_behind_parent = true
		sh.scale = Vector2(0.44, 0.32)
		sh.position = Vector2(0, 2)
		s.add_child(sh)
		var ring := Sprite2D.new()
		ring.texture = Sp.tex("items", "elite_ring")
		ring.show_behind_parent = true
		ring.scale = Vector2(0.62, 0.42)
		ring.position = Vector2(0, 2)
		ring.visible = false
		s.add_child(ring)
		s.visible = false
		world.ysort.add_child(s)
		espr.append(s)
	var bullet_root := Node2D.new()
	bullet_root.z_index = 20
	add_child(bullet_root)
	for i in MAXB:
		var b := Sprite2D.new()
		b.visible = false
		b.z_index = 20
		bullet_root.add_child(b)
		bspr.append(b)
	for i in MAXK:
		var k := Sprite2D.new()
		k.visible = false
		world.ysort.add_child(k)
		kspr.append(k)
	var zone_root := Node2D.new()
	zone_root.z_index = -6
	add_child(zone_root)
	for i in MAXZ:
		var z := Sprite2D.new()
		z.visible = false
		zone_root.add_child(z)
		zspr.append(z)
	boss_spr = Sp.make_sprite("bosses", 0)
	var bsh := Sprite2D.new()
	bsh.texture = Sp.kit("shadow")
	bsh.show_behind_parent = true
	bsh.scale = Vector2(1.7, 1.1)
	bsh.position = Vector2(0, 8)
	boss_spr.add_child(bsh)
	boss_spr.visible = false
	world.ysort.add_child(boss_spr)
	var tur_root := Node2D.new()
	tur_root.z_index = 4
	add_child(tur_root)
	for i in MAXT:
		var ts := Sprite2D.new()
		ts.texture = Sp.tex("icons", "w_turret")
		ts.scale = Vector2(0.5, 0.5)
		ts.visible = false
		tur_root.add_child(ts)
		tur_spr.append(ts)
	pass


# ------------------------------------------------------------ main loop
func _physics_process(delta: float) -> void:
	if paused or state == "done":
		return
	if fx != null:
		if ecount > 110:
			fx_throttled = true
		elif ecount < 80:
			fx_throttled = false
		fx.budget = 0.4 if fx_throttled else 1.0
		var fps_now := Engine.get_frames_per_second()
		if fps_now > 1.0 and fps_now < 50.0 and not Save.selftest:
			frame_bad += 1
		elif fps_now >= 55.0:
			frame_bad = 0
		if frame_bad > 45:
			fx.budget = minf(fx.budget, 0.3)
	if freeze_t > 0.0:
		freeze_t -= delta
		return
	if state == "cleared":
		end_timer -= delta
		_update_bullets(delta)
		_update_pickups(delta)
		fx.update(delta)
		world.update_view(Vector2(player.x, player.y), delta)
		hud.tick()
		if end_timer <= 0.0:
			if rush or practice != "" or odyssey >= 0:
				_finish(true)
			else:
				_start_overdrive()
		return
	if state == "dead":
		return
	run_time += delta
	if asc >= 15:
		espd_mul = espd_base * (1.0 + run_time * 0.002)
	if player.set_procs.has("starfall"):
		starfall_t -= delta
		if starfall_t <= 0.0:
			starfall_t = 8.0
			if ecount > 0:
				var sfi := rng.randi_range(0, ecount - 1)
				var sfx_: float = ex[sfi]
				var sfy_: float = ey[sfi]
				fx.warn(sfx_, sfy_, 80.0, 0.75, Color("bfe8ff"))
				fx.ring(sfx_, sfy_, 80.0, Color("bfe8ff"), 0.4)
				add_zone(sfx_, sfy_, 80.0 * player.area_mult, 0.0, 0.25, 0.75, 55.0 * player.dmg_mult, 0.0, 0.0, "meteor", Color("bfe8ff"), 0.0, 0.0, 0.0, 0.0, 0.0)
				Audio.play("pew_big", -12.0, 0.7)
	if overdrive:
		od_time += delta
		var odm := od_time / 60.0
		od_mul = 1.0 + D.OVERDRIVE_RAMP * odm + D.OVERDRIVE_RAMP2 * odm * odm
		diff = base_diff * od_mul
		while endless_tier < D.OD_TIERS.size() and kills >= int(D.OD_TIERS[endless_tier]):
			endless_tier += 1
			player.rerolls = int(player.rerolls) + 1
			announce("ENDLESS TIER %d!  +1 REROLL" % endless_tier, Color("ffd23f"))
			fx.ring(player.x, player.y - 10.0, 130.0, Color("ffd23f"), 0.45)
			Audio.play("purchase", -4.0, 1.1)
		od_ev_t -= delta
		if od_ev_t <= 0.0:
			od_ev_t = 45.0
			_fire_od_event()
		if coin_rush_t > 0.0:
			coin_rush_t -= delta
	while ev_i < ev_list.size() and run_time >= float(ev_list[ev_i]["t"]):
		_fire_event(ev_list[ev_i])
		ev_i += 1
	_spawner(delta)
	_update_mystery(delta)
	_update_bounties()
	_update_hazards(delta)
	if boss_delay > 0.0:
		boss_delay = maxf(0.0, boss_delay - delta)
	_check_boss_spawn()
	var mv := Vector2.ZERO
	if not Save.selftest:
		mv = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if hud != null:
		mv += hud.move_vector()
	player.update(delta, mv)
	_update_enemies(delta)
	_update_boss(delta)
	_update_bullets(delta)
	_update_zones(delta)
	_update_turrets(delta)
	_update_pickups(delta)
	_update_queues(delta)
	fx.update(delta)
	world.update_view(Vector2(player.x, player.y), delta)
	hud.tick()
	_update_music()
	_update_pet(delta)
	_update_relics(delta)
	disc_t -= delta
	if disc_t <= 0.0:
		disc_t = 5.0
		Discord.set_run_kills(kills)
	if player.pending_picks > 0 and not choosing and pick_kind == "":
		_open_levelup()

func announce(text: String, color: Color = Color.WHITE) -> void:
	if hud != null:
		hud.announce(text, color)

func _check_boss_spawn() -> void:
	if boss_on or state != "play" or boss_delay > 0.0:
		return
	if rush:
		if rush_i < rush_n:
			var pick2: String = D.BOSS_ORDER[rush_i % D.BOSS_ORDER.size()]
			boss_roster = [pick2]
			boss_kill_targets = [1]
			boss_index = 0
			spawn_boss()
			boss_hp *= 1.0 + 0.12 * float(rush_i)
			boss_max = boss_hp
			boss_dmg *= 1.0 + 0.08 * float(rush_i)
			announce("BOSS RUSH  %d / %d" % [rush_i + 1, rush_n], Color("ff5f6f"))
		return
	if blitz:
		var bid: String = D.BOSS_ORDER[blitz_i % D.BOSS_ORDER.size()]
		boss_roster = [bid]
		boss_kill_targets = [1]
		boss_index = 0
		spawn_boss()
		boss_hp *= 1.0 + D.BLITZ_HP * float(blitz_i)
		boss_max = boss_hp
		boss_dmg *= 1.0 + D.BLITZ_DMG * float(blitz_i)
		announce("BOSS BLITZ  %d" % (blitz_i + 1), Color("ff5f6f"))
		return
	if overdrive:
		if kills >= od_kills_next:
			od_wave += 1
			od_kills_next = kills + D.OVERDRIVE_STEP
			var pick: String = D.BOSS_ORDER[od_wave % D.BOSS_ORDER.size()]
			boss_roster = [pick]
			boss_kill_targets = [1]
			boss_index = 0
			spawn_boss()
		return
	if boss_index >= boss_roster.size() or boss_kill_targets.size() < boss_roster.size():
		return
	if kills >= int(boss_kill_targets[boss_index]):
		spawn_boss()

func _start_overdrive() -> void:
	overdrive = true
	state = "play"
	od_time = 0.0
	od_mul = 1.0
	od_wave = 0
	od_kills_next = kills + D.OVERDRIVE_STEP
	var t0 := run_time + 60.0
	for k in 40:
		ev_list.append({"t": t0 + 70.0 * float(k), "kind": "horde"})
	ev_list.sort_custom(func(a, b): return float(a["t"]) < float(b["t"]))
	ev_i = 0
	while ev_i < ev_list.size() and float(ev_list[ev_i]["t"]) <= run_time:
		ev_i += 1
	announce("OVERDRIVE!", Color("ff5f6f"))
	Audio.play("boss_roar")
	world.shake(12.0)

func end_run_now() -> void:
	_finish(stage_cleared)

func set_paused(p: bool) -> void:
	paused = p

func _update_hazards(delta: float) -> void:
	if gust_t > 0.0:
		gust_t -= delta
		if gust_t <= 0.0:
			hazard_speed = 1.0
			wind = Vector2.ZERO
	if pull_t > 0.0:
		pull_t -= delta
		if pull_t <= 0.0:
			pull_v = Vector2.ZERO
	if run_time > 40.0:
		hazard_t -= delta
		if hazard_t <= 0.0:
			hazard_t = (26.0 + rng.randf() * 9.0) / hazard_rate_mul
			_trigger_hazard()
	if state == "play":
		var vs := get_viewport_rect().size
		var mx := maxf(vs.x * 0.5 - 76.0, 90.0)
		var my := maxf(vs.y * 0.5 - 110.0, 90.0)
		shrine_t -= delta
		if shrine_t <= 0.0 and kcount < MAXK - 24:
			shrine_t = 42.0 + rng.randf() * 26.0
			var a := rng.randf() * TAU
			var rad := 210.0 + rng.randf() * 120.0
			add_pickup(8, clampf(player.x + cos(a) * rad, player.x - mx, player.x + mx), clampf(player.y + sin(a) * rad, player.y - my, player.y + my), 1.0)
		chest_t -= delta
		if chest_t <= 0.0 and kcount < MAXK - 24:
			chest_t = 66.0 + rng.randf() * 34.0
			var a2 := rng.randf() * TAU
			var rad2 := 230.0 + rng.randf() * 120.0
			add_pickup(9, clampf(player.x + cos(a2) * rad2, player.x - mx, player.x + mx), clampf(player.y + sin(a2) * rad2, player.y - my, player.y + my), 1.0)
			announce("A GIFT CHEST APPEARED!", Color("ffd23f"))

func _trigger_hazard() -> void:
	if state != "play":
		return
	if hazard_kind == "eruption":
		var dmg := 14.0 * (1.0 + 0.3 * (diff - 1.0))
		for k in 4:
			var a := rng.randf() * TAU
			var rr := 150.0 + rng.randf() * 170.0
			var exx: float = player.x + cos(a) * rr
			var eyy: float = player.y + sin(a) * rr
			fx.warn(exx, eyy, 66.0, 0.95, hazard_color)
			aoe_q.append([exx, eyy, 66.0, 0.95, dmg, true, hazard_color])
		announce(hazard_name, hazard_color)
		Audio.play("horde_warn", -9.0, 1.25)
	elif hazard_kind == "bolt":
		var bolt_dmg := 16.0 * (1.0 + 0.3 * (diff - 1.0))
		for k in 5:
			var ba := rng.randf() * TAU
			var brr := 40.0 + rng.randf() * 170.0
			var bxx: float = player.x + cos(ba) * brr
			var byy: float = player.y + sin(ba) * brr
			fx.warn(bxx, byy, 56.0, 0.85, hazard_color)
			aoe_q.append([bxx, byy, 56.0, 0.85, bolt_dmg, true, hazard_color])
		announce(hazard_name, hazard_color)
		Audio.play("zap", -6.0, 0.7)
	elif hazard_kind == "slow":
		gust_t = 6.0
		hazard_speed = 0.72
		announce(hazard_name, hazard_color)
		Audio.play("horde_warn", -9.0, 0.7)
	else:
		gust_t = 6.0
		var wa := rng.randf() * TAU
		wind = Vector2(cos(wa), sin(wa)) * 95.0
		announce(hazard_name, hazard_color)
		Audio.play("horde_warn", -9.0, 0.9)

func debug_trigger_hazard() -> void:
	_trigger_hazard()

func try_ult() -> bool:
	if state != "play" or not player.alive or float(player.ult_charge) < float(player.ult_max):
		return false
	var ud: Dictionary = hero.get("ult", {})
	if ud.is_empty():
		return false
	player.ult_charge = 0.0
	var dmg: float = float(ud.get("dmg", 100.0)) * float(player.dmg_mult)
	var rad := float(ud.get("radius", 260.0))
	announce("%s!" % str(ud["name"]).to_upper(), Color("ffd23f"))
	Audio.play("evolve", -2.0)
	world.shake(10.0)
	fx.ring(player.x, player.y - 8.0, rad, Color("ffe066"), 0.5)
	match str(ud.get("mode", "burst")):
		"turret":
			var td: float = float(ud.get("tdmg", 45.0)) * float(player.dmg_mult)
			var saved_wid2 := cur_wid
			cur_wid = 0
			for k in 3:
				var ang := TAU * float(k) / 3.0
				add_turret(player.x + cos(ang) * 74.0, player.y + sin(ang) * 74.0, float(ud.get("dur", 12.0)), td, 0.35, 300.0, 0.5, 0.0)
			cur_wid = saved_wid2
			Audio.play("chest_open", -4.0, 1.3)
		"chain":
			var targets := []
			nearest_enemies(player.x, player.y - 20.0, rad, int(ud.get("n", 10.0)), targets)
			for t in targets:
				fx.line(Vector2(player.x, player.y - 40.0), Vector2(ex[t], ey[t] - 20.0), Color("7fe7ff"), 0.2, 8.0)
				damage_enemy(t, dmg, false, 0.0, player.x, player.y, 30.0)
			Audio.play("zap")
		"dome":
			add_zone(player.x, player.y - 8.0, rad, dmg * 0.45, float(ud.get("dur", 6.0)), 0.05, 0.0, float(ud.get("slow", 0.5)), 0.5, "shockwave_ring", Color("fff2a8"))
			Audio.play("freeze", -5.0)
		"rain":
			var rn := int(ud.get("n", 10.0))
			for k in rn:
				var ring_a := rng.randf() * TAU
				var rr2 := rad * sqrt(rng.randf())
				var rmx: float = player.x + cos(ring_a) * rr2
				var rmy: float = player.y + sin(ring_a) * rr2
				fx.warn(rmx, rmy, 70.0, 0.6, Color("bfe8ff"))
				add_zone(rmx, rmy, 70.0, 0.0, 0.25, 0.6, dmg * 0.8, 0.0, 0.0, "meteor", Color("bfe8ff"), 0.0, 0.0, 0.0, 0.0, 0.0)
			Audio.play("pew_big", -4.0, 0.7)
		"beam":
			var blen := rad
			fx.line(Vector2(player.x - blen, player.y - 8.0), Vector2(player.x + blen, player.y - 8.0), Color("b8f2ff"), 0.35, 26.0)
			fx.line(Vector2(player.x, player.y - 8.0 - blen), Vector2(player.x, player.y - 8.0 + blen), Color("b8f2ff"), 0.35, 26.0)
			var bi := ecount - 1
			while bi >= 0:
				var bdx: float = ex[bi] - player.x
				var bdy: float = ey[bi] - (player.y - 8.0)
				if (absf(bdx) < 64.0 and absf(bdy) < blen) or (absf(bdy) < 64.0 and absf(bdx) < blen):
					damage_enemy(bi, dmg, false, 0.0, player.x, player.y, 30.0)
				bi -= 1
			Audio.play("zap", -2.0)
		"freeze":
			_radial_damage(player.x, player.y - 8.0, rad, dmg, 0.0, 1.0, float(ud.get("stun", 2.0)), 0.0, 0.0, false, false)
		_:
			_radial_damage(player.x, player.y - 8.0, rad, dmg, float(ud.get("knock", 60.0)), 0.0, 0.0, 0.0, 0.0, false, false)
	if float(ud.get("heal", 0.0)) > 0.0:
		player.heal(player.max_hp * float(ud["heal"]))
	player.invuln = maxf(player.invuln, 1.2)
	fx.burst(player.x, player.y - 30.0, Color("ffe066"), 14, 300.0, 0.5, "sparkle")
	hit_stop(0.06)
	return true

func try_dash() -> bool:
	if state != "play" or not player.alive:
		return false
	return player.try_dash()

func choose_boon(idx: int) -> bool:
	if state != "boon" or idx < 0 or idx >= boon_choices.size():
		return false
	_apply_boon(str(boon_choices[idx]))
	state = "play"
	paused = false
	if endless:
		state = "cleared"
		end_timer = 0.01
	return true

func _apply_boon(bid: String) -> void:
	if not D.BOONS.has(bid):
		return
	boon_picked = bid
	match bid:
		"vigor":
			boon_hp = 1.15
		"swift":
			boon_spd = 1.10
		"fury":
			boon_dmg = 1.12
		"magnet":
			boon_pickup = 1.50
		"greed":
			coin_boost *= 1.25
		"scholar":
			xp_boost *= 1.20
		"reroll":
			player.rerolls = int(player.rerolls) + 1
		"arsenal":
			for wid in D.WEAPON_ORDER:
				if _owned_weapon(wid) == null:
					player.add_weapon(str(wid), player.wm_start_lvl(str(wid)))
					break
	if bid == "vigor" or bid == "swift" or bid == "fury" or bid == "magnet":
		player.recompute()
		if bid == "vigor":
			player.hp = player.max_hp
	announce("BOON: %s!" % str(D.BOONS[bid]["name"]).to_upper(), Color("8fe066"))

func grant_charm(forced_wid: String = "", forced_charm: String = "") -> String:
	if player.weapons.is_empty():
		return ""
	var w = null
	if forced_wid != "":
		w = _owned_weapon(forced_wid)
	if w == null:
		w = player.weapons[rng.randi_range(0, player.weapons.size() - 1)]
	var cid: String = forced_charm
	if cid == "" or not D.CHARMS.has(cid):
		cid = str(D.CHARM_ORDER[rng.randi_range(0, D.CHARM_ORDER.size() - 1)])
	if not w.has("mods"):
		w["mods"] = {}
	var mods: Dictionary = w["mods"]
	mods[cid] = int(mods.get(cid, 0)) + 1
	player._on_weapons_changed()
	announce("CHARM: %s -> %s" % [str(D.CHARMS[cid]["name"]).to_upper(), str(D.WEAPONS[w["id"]]["name"]).to_upper()], Color("7fe7ff"))
	return "%s:%s" % [w["id"], cid]

func hit_stop(t: float) -> void:
	if Save.selftest:
		return
	freeze_t = maxf(freeze_t, t)

## Evolution / mutation / fusion cut-in: brief freeze, flash + big HUD banner.
func _evolution_cutin(wname: String, icon: String, tag: String) -> void:
	hit_stop(0.22)
	fx.ring(player.x, player.y, 240.0, Color("ffd23f"), 0.55)
	fx.burst(player.x, player.y - 40.0, Color("ffe066"), 18, 300.0, 0.45, "sparkle")
	world.shake(10.0)
	if hud != null:
		hud.evo_banner(tag, wname, icon)

## After an evolution / fusion: open a 2-option augment pick (charm-style bonus for that weapon).
func _maybe_evolution_augment(ow, disp_name: String) -> void:
	if ow == null or pick_kind != "":
		return
	var pool2 := D.CHARM_ORDER.duplicate()
	var opts := []
	var opt_ids := []
	for k2 in 2:
		var ci: int = rng.randi_range(0, pool2.size() - 1)
		var cid2: String = str(pool2[ci])
		pool2.remove_at(ci)
		opt_ids.append(cid2)
		opts.append({"title": str(D.CHARMS[cid2]["name"]), "desc": str(D.CHARMS[cid2]["desc"]), "icon": str(D.CHARMS[cid2]["icon"]), "color": Color("7fe7ff"), "label": "PICK"})
	pick_ctx = {"weapon": ow, "opts": opt_ids}
	_open_pick("augment", "EVOLUTION AUGMENT!", "%s evolved - pick a bonus for it" % disp_name, opts)

func _open_pick(kind: String, title: String, sub: String, opts: Array, skip_label: String = "") -> void:
	if choosing or not pick_queue.is_empty():
		pick_queue.append({"kind": kind, "title": title, "sub": sub, "opts": opts, "skip": skip_label, "ctx": pick_ctx.duplicate()})
		return
	_open_pick_now(kind, title, sub, opts, skip_label)

func _open_pick_now(kind: String, title: String, sub: String, opts: Array, skip_label: String) -> void:
	pick_kind = kind
	paused = true
	pick_opened.emit(title, sub, opts, skip_label)

func resolve_pick(idx: int) -> bool:
	if pick_kind == "":
		return false
	var kind := pick_kind
	pick_kind = ""
	paused = false
	match kind:
		"augment":
			if idx >= 0 and idx < int(pick_ctx.get("opts", []).size()):
				var cid: String = str(pick_ctx["opts"][idx])
				var w = pick_ctx.get("weapon")
				if w != null:
					if not w.has("mods"):
						w["mods"] = {}
					var mods: Dictionary = w["mods"]
					mods[cid] = int(mods.get(cid, 0)) + 1
					player._on_weapons_changed()
					announce("AUGMENT: %s!" % str(D.CHARMS[cid]["name"]).to_upper(), Color("7fe7ff"))
		"peddler":
			if idx == 0:
				if coins >= 35:
					coins -= 35
					var target = null
					for w in player.weapons:
						if not bool(w["evo"]) and int(w["lvl"]) < 5:
							if target == null or int(w["lvl"]) < int(target["lvl"]):
								target = w
					if target != null:
						player.level_weapon(str(target["id"]))
						Audio.play("purchase", -3.0)
					else:
						coins += 35
				else:
					announce("NOT ENOUGH RUN COINS!", Color("ff5f6f"))
			elif idx == 1:
				if coins >= 50:
					coins -= 50
					grant_charm()
				else:
					announce("NOT ENOUGH RUN COINS!", Color("ff5f6f"))
		"curse":
			if idx == 0:
				_apply_curse(str(pick_ctx.get("curse", "blood")))
		"relic":
			var rids: Array = pick_ctx.get("relics", [])
			if idx >= 0 and idx == int(pick_ctx.get("reroll_idx", -1)):
				relic_rerolls = maxi(0, relic_rerolls - 1)
				_open_relic_pick()
			elif idx >= 0 and idx < rids.size():
				_apply_relic(str(rids[idx]), 2.0 if idx == int(pick_ctx.get("gt", -1)) else 1.0)
		"gamble":
			if idx == 0:
				if rng.randf() < 0.5:
					coins += 120
					announce("LUCKY ROLL! +120 COINS", Color("ffd23f"))
					Audio.play("coin", -2.0, 1.2)
				else:
					coins = maxi(0, coins - 60)
					announce("UNLUCKY! -60 COINS", Color("ff5f6f"))
					Audio.play("deny", -3.0)
	if player.pending_picks > 0 and player.alive and state == "play":
		_open_levelup()
	elif choosing:
		choosing = false
	if pick_kind == "" and not choosing and not pick_queue.is_empty():
		var q2: Dictionary = pick_queue.pop_front()
		pick_ctx = q2["ctx"]
		_open_pick_now(str(q2["kind"]), str(q2["title"]), str(q2["sub"]), q2["opts"], str(q2["skip"]))
	return true

func _open_peddler() -> void:
	var opts := [
		{"title": "Weapon Level +1", "desc": "Level up your weakest weapon (35 coins)", "icon": "nav_upgrade", "color": Color("4caf50"), "label": "BUY"},
		{"title": "Mystery Charm", "desc": "A random charm on a random weapon (50 coins)", "icon": "ui_star", "color": Color("9b5de5"), "label": "BUY"},
	]
	_open_pick("peddler", "RUN PEDDLER", "Spend the coins you picked up this run - you have %d" % coins, opts, "LEAVE")

func _apply_curse(cid: String) -> void:
	if not D.CURSES.has(cid) or curses_taken.has(cid):
		return
	curses_taken.append(cid)
	var cd: Dictionary = D.CURSES[cid]
	if cd.has("dmg"):
		boon_dmg *= float(cd["dmg"])
	if cd.has("espeed"):
		espd_mul *= float(cd["espeed"])
	if cd.has("hp"):
		boon_hp *= float(cd["hp"])
	if cd.has("coin"):
		coin_boost *= float(cd["coin"])
	if cd.has("ehp"):
		ehp_mul *= float(cd["ehp"])
	if cd.has("aspd"):
		pact_aspd *= float(cd["aspd"])
	if cd.has("taken"):
		dmg_taken_mul *= float(cd["taken"])
	player.recompute()
	announce("BLOOD PACT: %s!" % str(cd["name"]).to_upper(), Color("ff5f6f"))
	Audio.play("boss_roar", -8.0, 1.3)

func _open_curse() -> void:
	var cpool := []
	for cid in D.CURSE_ORDER:
		if not curses_taken.has(cid):
			cpool.append(cid)
	if cpool.is_empty():
		return
	var cid2: String = str(cpool[rng.randi_range(0, cpool.size() - 1)])
	pick_ctx["curse"] = cid2
	var cd: Dictionary = D.CURSES[cid2]
	var opts := [
		{"title": str(cd["name"]), "desc": str(cd["desc"]), "icon": str(cd.get("icon", "ui_skull")), "color": Color("ff5f6f"), "label": "ACCEPT"},
	]
	_open_pick("curse", "CURSE OR BLESSING?", "A risky bargain for this run only", opts, "LEAVE")

func _open_gamble() -> void:
	var opts := [
		{"title": "Roll the dice", "desc": "50/50: win +120 coins or lose 60", "icon": "ui_star", "color": Color("ffd23f"), "label": "ROLL"},
	]
	_open_pick("gamble", "GAMBLER'S DICE", "Double or nothing, friend", opts, "WALK AWAY")

func _start_rift() -> void:
	if rift_t > 0.0:
		return
	rift_t = 15.0
	announce("RIFT! SURVIVE 15s!", Color("b89fff"))
	Audio.play("boss_roar", -8.0)

func _rift_reward() -> void:
	announce("RIFT CLEARED!", Color("b89fff"))
	Audio.play("evolve", -5.0)
	for k in 12:
		var a := TAU * float(k) / 12.0
		add_pickup(k % 3, player.x + cos(a) * (60.0 + float(k % 4) * 22.0), player.y + sin(a) * (60.0 + float(k % 3) * 24.0), 6.0 + float(k % 3) * 8.0)

func _kind_on_field(k: int) -> bool:
	for i in kcount:
		if ktype[i] == k:
			return true
	return false

func _spawn_chase() -> void:
	var a := rng.randf() * TAU
	var ci := spawn_enemy("goblin", player.x + cos(a) * 320.0, player.y + sin(a) * 320.0)
	if ci >= 0:
		chase_e = ci
		chase_t = 12.0
		announce("TREASURE GOBLIN! CATCH IT!", Color("ffd23f"))

func _update_mystery(delta: float) -> void:
	if chase_t > 0.0:
		chase_t -= delta
		if chase_t <= 0.0:
			if chase_e >= 0 and chase_e < ecount:
				fx.burst(ex[chase_e], ey[chase_e] - 16.0, Color("c0c8d8"), 6, 130.0, 0.3)
				_remove_enemy(chase_e)
			chase_e = -1
			announce("GOBLIN ESCAPED!", Color("c0c8d8"))
	if pick_kind != "":
		return
	peddler_t -= delta
	if peddler_t <= 0.0:
		peddler_t = 99999.0
		if not _kind_on_field(10) and kcount < MAXK - 24:
			var vs := get_viewport_rect().size
			var mx := maxf(vs.x * 0.5 - 100.0, 90.0)
			var my := maxf(vs.y * 0.5 - 140.0, 90.0)
			add_pickup(10, player.x + clampf(cos(rng.randf() * TAU) * mx, -mx, mx), player.y + clampf(sin(rng.randf() * TAU) * my, -my, my), 0.0)
			announce("A PEDDLER APPEARED!", Color("ffd23f"))
	if rift_t > 0.0:
		rift_t -= delta
		spawn_acc += 7.0 * delta * (0.5 + 0.25 * diff)
		if rift_t <= 0.0:
			_rift_reward()
	else:
		rift_spawn_t -= delta
		if rift_spawn_t <= 0.0:
			rift_spawn_t = 99999.0
			if not _kind_on_field(11) and kcount < MAXK - 24:
				var vs2 := get_viewport_rect().size
				var mx2 := maxf(vs2.x * 0.5 - 100.0, 90.0)
				var my2 := maxf(vs2.y * 0.5 - 140.0, 90.0)
				add_pickup(11, player.x + clampf(cos(rng.randf() * TAU) * mx2, -mx2, mx2), player.y + clampf(sin(rng.randf() * TAU) * my2, -my2, my2), 0.0)
				announce("A RIFT OPENED!", Color("b89fff"))
	gamble_t -= delta
	if gamble_t <= 0.0:
		gamble_t = 99999.0
		if not _kind_on_field(12) and kcount < MAXK - 24:
			var vs3 := get_viewport_rect().size
			var mx3 := maxf(vs3.x * 0.5 - 100.0, 90.0)
			var my3 := maxf(vs3.y * 0.5 - 140.0, 90.0)
			add_pickup(12, player.x + clampf(cos(rng.randf() * TAU) * mx3, -mx3, mx3), player.y + clampf(sin(rng.randf() * TAU) * my3, -my3, my3), 0.0)
			announce("A GAMBLER'S DICE APPEARED!", Color("ffd23f"))
	cursedchest_t -= delta
	if cursedchest_t <= 0.0:
		cursedchest_t = 99999.0
		if not _kind_on_field(13) and kcount < MAXK - 24:
			var vs4 := get_viewport_rect().size
			var mx4 := maxf(vs4.x * 0.5 - 100.0, 90.0)
			var my4 := maxf(vs4.y * 0.5 - 140.0, 90.0)
			add_pickup(13, player.x + clampf(cos(rng.randf() * TAU) * mx4, -mx4, mx4), player.y + clampf(sin(rng.randf() * TAU) * my4, -my4, my4), 0.0)
			announce("A CURSED CHEST APPEARED!", Color("c8a0ff"))
	chase_spawn_t -= delta
	if chase_spawn_t <= 0.0:
		chase_spawn_t = 99999.0
		if chase_e < 0 and chase_t <= 0.0:
			_spawn_chase()

func banish_choice(idx: int) -> bool:
	if not choosing or idx < 0 or idx >= cur_choices.size() or int(player.banish_left) <= 0:
		return false
	var ch: Dictionary = cur_choices[idx]
	var t: String = str(ch["type"])
	if t != "weapon_new" and t != "passive_new":
		return false
	banished_ids.append(str(ch["id"]))
	player.banish_left = int(player.banish_left) - 1
	cur_choices = _build_choices()
	levelup_opened.emit(cur_choices, int(player.pending_picks), int(player.rerolls))
	return true

func _update_music() -> void:
	if Save.selftest:
		return
	var want := "run_" + str(stage.get("biome", "grass"))
	if overdrive:
		want = "overdrive"
	elif boss_on:
		want = "boss"
	if want != music_state:
		music_state = want
		Audio.music(want)

func _fire_od_event() -> void:
	var ev: Dictionary = D.OD_EVENTS[rng.randi_range(0, D.OD_EVENTS.size() - 1)]
	announce(str(ev["name"]), Color("ffd23f"))
	Audio.play("evolve", -6.0)
	match str(ev["id"]):
		"goldrush":
			coin_rush_t = float(ev.get("dur", 20.0))
		"meteors":
			for k in 8:
				var mx: float = player.x + rng.randf_range(-260.0, 260.0)
				var my: float = player.y + rng.randf_range(-300.0, 260.0)
				fx.warn(mx, my, 70.0, 0.6, Color("bfe8ff"))
				add_zone(mx, my, 70.0, 0.0, 0.25, 0.6, 45.0 * float(player.dmg_mult), 0.0, 0.0, "meteor", Color("bfe8ff"), 0.0, 0.0, 0.0, 0.0, 0.0)
		"elites":
			for k in 3:
				var ea := rng.randf() * TAU
				spawn_enemy("chonk", player.x + cos(ea) * 420.0, player.y + sin(ea) * 420.0, true)

func _update_relics(delta: float) -> void:
	if not relics_taken.has("static_coil"):
		return
	relic_coil_t -= delta
	if relic_coil_t > 0.0:
		return
	relic_coil_t = 10.0
	var targets := []
	nearest_enemies(player.x, player.y - 8.0, 300.0, 3, targets)
	for t in targets:
		fx.line(Vector2(player.x, player.y - 30.0), Vector2(ex[t], ey[t] - 20.0), Color("bfe8ff"), 0.16, 7.0)
		damage_enemy(t, 60.0 * float(player.dmg_mult), false, 0.0, player.x, player.y, 20.0)
	if not targets.is_empty():
		Audio.play("zap", -10.0)

func _update_pet(delta: float) -> void:
	if pet_spr == null:
		return
	var tx: float = player.x - 46.0 + cos(run_time * 2.2) * 10.0
	var ty: float = player.y + 6.0 + sin(run_time * 3.1) * 8.0
	pet_spr.position = pet_spr.position.lerp(Vector2(tx, ty), clampf(1.0 - exp(-6.0 * delta), 0.0, 1.0))
	pet_ab_t -= delta
	if pet_ab_t <= 0.0:
		_pet_ability()

## Each companion pet has a small periodic ability (scales with pet level).
func _pet_ability() -> void:
	var pet_id: String = Save.pet_selected()
	if pet_id == "" or not D.PETS.has(pet_id):
		pet_ab_t = 99999.0
		return
	var pl := 1.0 + 0.15 * float(maxi(0, Save.pet_level(pet_id) - 1))
	if pet_id.begins_with("mod_"):
		_pet_ability_mod(pet_id, pl)
		return
	match pet_id:
		"pup":
			pet_ab_t = 4.0
			var pulled := 0
			for i in kcount:
				if ktype[i] <= 2 and (kflags[i] & 1) == 0:
					var pdx: float = player.x - kx[i]
					var pdy: float = player.y - 24.0 - ky[i]
					if pdx * pdx + pdy * pdy <= 28900.0:
						kflags[i] = kflags[i] | 1
						pulled += 1
			if pulled > 0:
				fx.glow(pet_spr.position.x, pet_spr.position.y - 8.0, 30.0, Color("ffe066"), 0.25)
		"cat":
			pet_ab_t = 12.0
			add_pickup(3, player.x + rng.randf_range(-40.0, 40.0), player.y + rng.randf_range(-10.0, 40.0), 2.0 + float(Save.pet_level(pet_id)))
		"owl":
			pet_ab_t = 18.0
			var t1: int = nearest_enemy(player.x, player.y - 20.0, 420.0)
			if t1 >= 0:
				damage_enemy(t1, 35.0 * pl * player.dmg_mult, false, 0.0, pet_spr.position.x, pet_spr.position.y, 30.0)
				fx.ring(ex[t1], ey[t1] - 10.0, 40.0, Color("c8b0ff"), 0.3)
		"bee":
			pet_ab_t = 10.0
			var t2: int = nearest_enemy(player.x, player.y - 20.0, 360.0)
			if t2 >= 0:
				damage_enemy(t2, 26.0 * pl * player.dmg_mult, false, 0.0, pet_spr.position.x, pet_spr.position.y, 20.0, 0.4, 1.2)
		"ghost":
			pet_ab_t = 15.0
			if player.hp < player.max_hp:
				player.heal(4.0 * pl)
		"dragon":
			pet_ab_t = 9.0
			fx.ring(player.x, player.y - 10.0, 110.0, Color("ffb060"), 0.3)
			_radial_damage(player.x, player.y - 10.0, 110.0, 45.0 * pl * player.dmg_mult, 30.0, 0.0, 0.0, 0.0, 0.0, false, false)
		"turtle":
			pet_ab_t = 22.0
			if not player.bubble:
				player.bubble = true
				player.bubble_left = 1
				fx.ring(player.x, player.y - 8.0, 70.0, Color("8fd0ff"), 0.3)
				Audio.play("deny", -10.0, 1.2)
		"moth":
			pet_ab_t = 11.0
			var t3: int = nearest_enemy(player.x, player.y - 20.0, 420.0)
			if t3 >= 0:
				damage_enemy(t3, 32.0 * pl * player.dmg_mult, false, 0.0, pet_spr.position.x, pet_spr.position.y, 26.0, 0.5, 1.8)
				fx.ring(ex[t3], ey[t3] - 10.0, 44.0, Color("cdc3f4"), 0.3)


## Modded pets: pick a generic periodic ability via "ability_kind" (none|heal|zap|nova|shield|coin|gems).
func _pet_ability_mod(pet_id: String, pl: float) -> void:
	match str(D.PETS[pet_id].get("ability_kind", "none")):
		"heal":
			pet_ab_t = 15.0
			if player.hp < player.max_hp:
				player.heal(4.0 * pl)
		"zap":
			pet_ab_t = 18.0
			var t1: int = nearest_enemy(player.x, player.y - 20.0, 420.0)
			if t1 >= 0:
				damage_enemy(t1, 35.0 * pl * player.dmg_mult, false, 0.0, pet_spr.position.x, pet_spr.position.y, 30.0)
				fx.ring(ex[t1], ey[t1] - 10.0, 40.0, Color("c8b0ff"), 0.3)
		"nova":
			pet_ab_t = 9.0
			fx.ring(player.x, player.y - 10.0, 110.0, Color("ffb060"), 0.3)
			_radial_damage(player.x, player.y - 10.0, 110.0, 45.0 * pl * player.dmg_mult, 30.0, 0.0, 0.0, 0.0, 0.0, false, false)
		"shield":
			pet_ab_t = 22.0
			if not player.bubble:
				player.bubble = true
				player.bubble_left = 1
				fx.ring(player.x, player.y - 8.0, 70.0, Color("8fd0ff"), 0.3)
				Audio.play("deny", -10.0, 1.2)
		"coin":
			pet_ab_t = 12.0
			add_pickup(3, player.x + rng.randf_range(-40.0, 40.0), player.y + rng.randf_range(-10.0, 40.0), 2.0 + float(Save.pet_level(pet_id)))
		"gems":
			pet_ab_t = 4.0
			for i in kcount:
				if ktype[i] <= 2 and (kflags[i] & 1) == 0:
					var pdx: float = player.x - kx[i]
					var pdy: float = player.y - 24.0 - ky[i]
					if pdx * pdx + pdy * pdy <= 28900.0:
						kflags[i] = kflags[i] | 1
		_:
			pet_ab_t = 99999.0

func _evo_hint(def: Dictionary) -> String:
	var ep: String = str(def.get("evo_passive", ""))
	if ep == "" or not D.PASSIVES.has(ep):
		return ""
	var a: String = "Evo: %s + %s" % [str(def.get("evo_name", "")), str(D.PASSIVES[ep]["name"])]
	var ep2: String = str(def.get("evo2_passive", ""))
	if def.has("evo2_name") and ep2 != "" and D.PASSIVES.has(ep2):
		a += "  |  Alt: %s + %s" % [str(def["evo2_name"]), str(D.PASSIVES[ep2]["name"])]
	return a

func _spawner(delta: float) -> void:
	spawn_acc += D.spawn_budget(run_time, diff) * delta * (0.5 if rush else 1.0) * spawn_mul
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if ecount >= MAXE - 8:
			spawn_acc = 0.0
			break
		var eid := _pick_enemy()
		if eid == "":
			continue
		var a := rng.randf() * TAU
		var rad := 560.0 + rng.randf() * 140.0
		var n := 1
		if eid == "wobble" or eid == "zippy" or eid == "mini":
			if rng.randf() < 0.35:
				n = 2 + rng.randi_range(0, 1)
		for k in n:
			if ecount >= MAXE - 2:
				break
			var aa := a + float(k) * 0.13
			spawn_enemy(eid, player.x + cos(aa) * rad, player.y + sin(aa) * rad, false)

func _pick_enemy() -> String:
	if not D.MOD_ENEMY_MIX.is_empty() and rng.randf() < 0.08:
		return str(D.MOD_ENEMY_MIX[rng.randi_range(0, D.MOD_ENEMY_MIX.size() - 1)])
	var total := 0.0
	var opts := []
	for m in stage["mix"]:
		if run_time >= float(m["from"]):
			opts.append(m)
			total += float(m["w"])
	if opts.is_empty():
		return ""
	var r := rng.randf() * total
	for m in opts:
		r -= float(m["w"])
		if r <= 0.0:
			return str(m["id"])
	return str(opts[opts.size() - 1]["id"])

func _pick_elite() -> String:
	var total := 0.0
	var opts := []
	for m in stage["mix"]:
		if run_time >= float(m["from"]):
			opts.append(m)
			total += float(m["w"])
	if opts.is_empty():
		return ""
	var r := rng.randf() * total
	for m in opts:
		r -= float(m["w"])
		if r <= 0.0:
			return str(m["id"])
	return str(opts[opts.size() - 1]["id"])

func spawn_enemy(type_id: String, px: float, py: float, elite: bool = false) -> int:
	if ecount >= MAXE:
		return -1
	var ti := t_ids.find(type_id)
	if ti < 0:
		return -1
	var def: Dictionary = t_def[ti]
	var i := ecount
	ecount += 1
	var hs := D.hp_scale(run_time, diff)
	ex[i] = px
	ey[i] = py
	ekx[i] = 0.0
	eky[i] = 0.0
	ehp[i] = float(def["hp"]) * hs * (8.0 * (1.3 if asc >= 9 else 1.0) if elite else 1.0) * ehp_mul
	espd[i] = float(def["speed"]) * (0.92 if elite else 1.0) * (0.9 + rng.randf() * 0.2) * espd_mul
	edmg[i] = float(def["dmg"]) * (1.0 + 0.35 * (diff - 1.0)) * (1.5 if elite else 1.0) * edmg_mul * od_mul
	eaffix[i] = 0
	if elite:
		eaffix[i] = rng.randi_range(1, 3)
		if eaffix[i] == 1:
			espd[i] *= 1.45
		elif eaffix[i] == 3:
			ehp[i] *= 1.6
			edmg[i] *= 1.2
	er[i] = float(def["r"]) * (1.45 if elite else 1.0)
	exx[i] = float(def["xp"])
	eanim[i] = rng.randf() * TAU
	eflash[i] = 0.0
	eslow[i] = 0.0
	eslow_t[i] = 0.0
	eburn[i] = 0.0
	eburn_t[i] = 0.0
	eburn_tick[i] = 0.0
	efuse[i] = -1.0
	eshield[i] = 0.0
	if t_ai[ti] == 5:
		efuse[i] = 14.0
	eorbit_cd[i] = 0.0
	etype[i] = ti
	eflags[i] = 1 if elite else 0
	if bool(def.get("heavy", false)):
		eflags[i] = eflags[i] | 2
	epuid[i] = 0
	eshott[i] = rng.randf() * 1.6
	var sc: float = float(def["scale"]) * (1.45 if elite else 1.0)
	if elite and eaffix[i] == 3:
		sc *= 1.15
	escale[i] = sc
	var s := espr[i]
	s.texture = t_tex[ti]
	s.offset = t_off[ti]
	s.position = Vector2(px, py)
	s.scale = Vector2(sc, sc)
	s.rotation = 0.0
	s.modulate = Color(1, 1, 1)
	s.self_modulate = Color(1, 1, 1)
	s.flip_h = rng.randf() < 0.5
	s.visible = true
	var ring_s := s.get_child(1) as Sprite2D
	ring_s.visible = elite
	if elite:
		ring_s.modulate = Color("ffd23f") if eaffix[i] == 1 else (Color("7fd8ff") if eaffix[i] == 2 else Color("d0a0ff"))
	else:
		ring_s.modulate = Color(1, 1, 1)
	return i

func _fire_event(ev: Dictionary) -> void:
	if state != "play":
		return
	var kind: String = ev["kind"]
	if kind == "elite":
		var eid := _pick_elite()
		if eid != "":
			var a := rng.randf() * TAU
			spawn_enemy(eid, player.x + cos(a) * 500.0, player.y + sin(a) * 500.0, true)
			announce("ELITE!", Color("c8a0ff"))
			Audio.play("horde_warn", -5.0, 1.25)
	elif kind == "horde":
		announce("HORDE INCOMING!", Color("ff9f43"))
		Audio.play("horde_warn")
		world.shake(8.0)
		var n := 44 + 12 * stage_idx
		for k in n:
			if ecount >= MAXE - 6:
				break
			var a2 := TAU * float(k) / float(n) + rng.randf_range(-0.08, 0.08)
			var rad := 500.0 + rng.randf() * 130.0
			var eid2 := _pick_enemy()
			if eid2 != "":
				spawn_enemy(eid2, player.x + cos(a2) * rad, player.y + sin(a2) * rad, false)
	elif kind == "ambush":
		announce("AMBUSH!", Color("ff9f43"))
		Audio.play("horde_warn", -4.0, 1.1)
		var eid3 := _pick_elite()
		if eid3 != "":
			var n_el := 4 if asc >= 9 else 3
			for k in n_el:
				var a4 := TAU * float(k) / float(n_el) + rng.randf()
				spawn_enemy(eid3, player.x + cos(a4) * 440.0, player.y + sin(a4) * 440.0, true)


# ------------------------------------------------------------ enemies
func _update_enemies(delta: float) -> void:
	for k in grid_keys:
		grid[k].clear()
	grid_keys.clear()
	for i in ecount:
		var key := Vector2i(int(ex[i]) >> CELL_SHIFT, int(ey[i]) >> CELL_SHIFT)
		var arr = grid.get(key)
		if arr == null:
			arr = []
			grid[key] = arr
		if arr.is_empty():
			grid_keys.append(key)
		arr.append(i)
	var shielders := []
	for i in ecount:
		eshield[i] = 0.0
		if t_ai[etype[i]] == 8:
			shielders.append(i)
	if not shielders.is_empty():
		var srr2 := PackedFloat32Array()
		for si in shielders:
			var sr: float = t_shield_r[etype[si]]
			srr2.append(sr * sr)
		for i in ecount:
			var eix: float = ex[i]
			var eiy: float = ey[i]
			for kk in shielders.size():
				var si: int = shielders[kk]
				if si == i:
					continue
				var sdx: float = eix - ex[si]
				var sdy: float = eiy - ey[si]
				if sdx * sdx + sdy * sdy <= srr2[kk]:
					eshield[i] = 1.0
					break
	var px: float = player.x
	var py: float = player.y
	var pr: float = player.r
	var aura: float = player.aura
	var i2 := 0
	while i2 < ecount:
		eflash[i2] = maxf(0.0, eflash[i2] - delta)
		eorbit_cd[i2] = maxf(0.0, eorbit_cd[i2] - delta)
		if eslow_t[i2] > 0.0:
			eslow_t[i2] -= delta
			if eslow_t[i2] <= 0.0:
				eslow[i2] = 0.0
		if eburn_t[i2] > 0.0:
			eburn_t[i2] -= delta
			eburn_tick[i2] -= delta
			if eburn_tick[i2] <= 0.0:
				eburn_tick[i2] = 0.4
				ehp[i2] -= eburn[i2] * 0.4
				if ehp[i2] <= 0.0:
					kill_enemy(i2, true, true)
					continue
		var ti := etype[i2]
		var ai := t_ai[ti]
		var dx: float = px - ex[i2]
		var dy: float = py - ey[i2]
		var dist := sqrt(dx * dx + dy * dy)
		var inv := 1.0 / maxf(dist, 1.0)
		var dirx: float = dx * inv
		var diry: float = dy * inv
		var sp := espd[i2]
		if eslow_t[i2] > 0.0:
			sp *= (1.0 - eslow[i2])
		if aura > 0.0 and dist < 120.0:
			sp *= (1.0 - aura)
		var mvx := 0.0
		var mvy := 0.0
		if ai == 0:
			mvx = dirx * sp
			mvy = diry * sp
		elif ai == 1:
			var sw := sin(run_time * 7.0 + eanim[i2])
			var bst := maxf(0.0, sin(run_time * 3.2 + eanim[i2] * 2.0))
			var spb := sp + t_burst[ti] * bst
			mvx = (dirx - diry * sw * 0.7) * spb
			mvy = (diry + dirx * sw * 0.7) * spb
		elif ai == 2:
			var keep := t_keep[ti]
			var sx := 0.0
			var sy := 0.0
			if dist > keep + 30.0:
				sx = dirx
				sy = diry
			elif dist < keep - 30.0:
				sx = -dirx
				sy = -diry
			else:
				sx = -diry
				sy = dirx
			mvx = sx * sp
			mvy = sy * sp
			eshott[i2] -= delta
			if eshott[i2] <= 0.0 and dist < keep + 140.0:
				eshott[i2] = t_shotcd[ti] * (0.9 + rng.randf() * 0.25)
				var a := atan2(dy, dx)
				add_bullet(ex[i2], ey[i2] - 18.0, cos(a) * t_shotspeed[ti], sin(a) * t_shotspeed[ti],
					t_shotdmg[ti] * (1.0 + 0.3 * (diff - 1.0)), 0.55, "spark", 4.5)
				Audio.play("spitter_shot", -12.0, 1.0 + rng.randf() * 0.2)
		elif ai == 3:
			mvx = dirx * sp
			mvy = diry * sp
			if efuse[i2] < 0.0 and dist < 62.0:
				efuse[i2] = t_fuse[ti]
				Audio.play("fuse", -7.0, 1.0)
			if efuse[i2] >= 0.0:
				efuse[i2] -= delta
				if efuse[i2] <= 0.0:
					_kaboom_explode(i2)
					continue
		elif ai == 4:
			var keep2 := t_keep[ti]
			var sx2 := 0.0
			var sy2 := 0.0
			if dist > keep2 + 30.0:
				sx2 = dirx
				sy2 = diry
			elif dist < keep2 - 30.0:
				sx2 = -dirx
				sy2 = -diry
			else:
				sx2 = -diry
				sy2 = dirx
			mvx = sx2 * sp
			mvy = sy2 * sp
			eshott[i2] -= delta
			if eshott[i2] <= 0.0:
				eshott[i2] = t_shotcd[ti] * (0.85 + rng.randf() * 0.3)
				_medic_heal(i2)
		elif ai == 6:
			if efuse[i2] >= 0.0:
				efuse[i2] -= delta
				if efuse[i2] <= 0.0:
					efuse[i2] = -1.0
					ekx[i2] += dirx * t_lunge[ti]
					eky[i2] += diry * t_lunge[ti]
					eshott[i2] = t_shotcd[ti] * (0.85 + rng.randf() * 0.3)
					Audio.play("pew", -13.0, 1.45)
			else:
				mvx = dirx * sp
				mvy = diry * sp
				eshott[i2] -= delta
				if eshott[i2] <= 0.0 and dist < 360.0 and dist > 60.0:
					efuse[i2] = 0.5
		elif ai == 7:
			var keep3 := t_keep[ti]
			var sx3 := 0.0
			var sy3 := 0.0
			if dist > keep3 + 30.0:
				sx3 = dirx
				sy3 = diry
			elif dist < keep3 - 30.0:
				sx3 = -dirx
				sy3 = -diry
			else:
				sx3 = -diry
				sy3 = dirx
			mvx = sx3 * sp
			mvy = sy3 * sp
			eshott[i2] -= delta
			if eshott[i2] <= 0.0:
				eshott[i2] = t_shotcd[ti] * (0.85 + rng.randf() * 0.3)
				_summon_minis(i2)
		elif ai == 8:
			var keep4 := t_keep[ti]
			var sx4 := 0.0
			var sy4 := 0.0
			if dist > keep4 + 30.0:
				sx4 = dirx
				sy4 = diry
			elif dist < keep4 - 30.0:
				sx4 = -dirx
				sy4 = -diry
			else:
				sx4 = -diry
				sy4 = dirx
			mvx = sx4 * sp
			mvy = sy4 * sp
			eshott[i2] -= delta
			if eshott[i2] <= 0.0:
				eshott[i2] = t_shotcd[ti] * (0.85 + rng.randf() * 0.3)
				fx.ring(ex[i2], ey[i2] - 10.0, t_shield_r[ti], Color("9fd0ff"), 0.35)
				Audio.play("deny", -16.0, 1.5)
		else:
			var sw2 := sin(run_time * 5.0 + eanim[i2])
			mvx = (-dirx - diry * sw2 * 0.5) * sp
			mvy = (-diry + dirx * sw2 * 0.5) * sp
			efuse[i2] -= delta
			if efuse[i2] <= 0.0:
				fx.burst(ex[i2], ey[i2] - 12.0, Color("d8c8ff"), 6, 140.0, 0.3)
				Audio.play("deny", -8.0, 1.4)
				_remove_enemy(i2)
				continue
		ex[i2] += (mvx + ekx[i2]) * delta
		ey[i2] += (mvy + eky[i2]) * delta
		var kd := exp(-7.0 * delta)
		ekx[i2] *= kd
		eky[i2] *= kd
		eanim[i2] += delta * (4.0 + sp * 0.04)
		var ddx := px - ex[i2]
		var ddy := py - ey[i2]
		var rr := er[i2] + pr
		if ddx * ddx + ddy * ddy < rr * rr:
			player.hurt(edmg[i2])
		var s := espr[i2]
		var sq := 1.0 + 0.07 * sin(eanim[i2])
		s.position = Vector2(ex[i2], ey[i2])
		s.scale = Vector2(escale[i2] * (2.0 - sq), escale[i2] * sq)
		var want_mod := Color(1, 1, 1)
		if ai == 3 and efuse[i2] >= 0.0:
			want_mod = Color(2.4, 1.3, 0.7) if int(run_time * 22.0) % 2 == 0 else Color(1, 1, 1)
		elif ai == 6 and efuse[i2] >= 0.0:
			want_mod = Color(2.6, 2.0, 1.2) if int(run_time * 26.0) % 2 == 0 else Color(1, 1, 1)
		elif eflash[i2] > 0.0:
			want_mod = Color(2.6, 2.6, 2.6)
		elif eslow_t[i2] > 0.0:
			want_mod = Color(0.62, 0.85, 1.3)
		if s.self_modulate != want_mod:
			s.self_modulate = want_mod
		i2 += 1

func _medic_heal(i: int) -> void:
	var ti := etype[i]
	var hr := t_keep[ti]
	var amt := t_heal[ti] * (1.0 + 0.3 * (diff - 1.0))
	if amt <= 0.0:
		return
	var hs := D.hp_scale(run_time, diff)
	var mx := ex[i]
	var my := ey[i]
	var any := false
	for j in ecount:
		if j == i or (eflags[j] & 8) != 0:
			continue
		var dx: float = ex[j] - mx
		var dy: float = ey[j] - my
		if dx * dx + dy * dy > hr * hr:
			continue
		var jd: Dictionary = t_def[etype[j]]
		var cap := float(jd["hp"]) * hs * (8.0 if (eflags[j] & 1) != 0 else 1.0)
		if ehp[j] < cap:
			ehp[j] = minf(cap, ehp[j] + amt)
			any = true
	if any:
		fx.ring(mx, my - 10.0, hr, Color("7fe066"), 0.3)
		fx.burst(mx, my - 16.0, Color("9fe8b0"), 5, 130.0, 0.3)
		Audio.play("heart", -15.0, 1.5)

## Summoner enemies (Mama Slime): birth a few minis around themselves.
func _summon_minis(i: int) -> void:
	var ti := etype[i]
	var to := t_sum_to[ti]
	if to < 0:
		return
	var n := t_sum_n[ti]
	var mx := ex[i]
	var my := ey[i]
	var any := false
	for k in n:
		if ecount >= MAXE - 4:
			break
		var a := rng.randf() * TAU
		spawn_enemy(t_ids[to], mx + cos(a) * 34.0, my + sin(a) * 34.0, false)
		any = true
	if any:
		fx.ring(mx, my - 10.0, 60.0, Color("ff9fd0"), 0.3)
		fx.burst(mx, my - 14.0, Color("ffb0d8"), 5, 140.0, 0.3)
		Audio.play("summon", -12.0, 1.3)

func _kaboom_explode(i: int) -> void:
	var ti := etype[i]
	var px := ex[i]
	var py := ey[i]
	var rad := t_blast[ti]
	fx.burst(px, py - 10.0, Color("ffb060"), 12, 260.0, 0.4)
	fx.ring(px, py - 10.0, rad, Color("ffb060"), 0.3)
	world.shake(7.0)
	Audio.play("explosion", -3.0)
	var dx: float = player.x - px
	var dy: float = player.y - py
	if dx * dx + dy * dy <= (rad + player.r) * (rad + player.r):
		player.hurt(edmg[i])
	_remove_enemy(i)


func damage_enemy(j: int, dmg: float, crit: bool = false, stun: float = 0.0, from_x: float = 0.0, from_y: float = 0.0, knock: float = 0.0, slow: float = 0.0, slow_t: float = 0.0, show_num: bool = true, wid: int = -1) -> bool:
	if j < 0 or j >= ecount:
		return false
	if (eflags[j] & 8) != 0:
		return false
	if bool(Save.cheat("one_hit", false)):
		dmg = maxf(dmg, ehp[j] + 1.0)
	else:
		var dr := t_dr[etype[j]]
		if dr < 1.0:
			dmg *= dr
		if eaffix[j] == 2:
			dmg *= 0.6
		dmg *= edr_mul
		if eshield[j] > 0.0:
			dmg *= SHIELD_MUL
	ehp[j] -= dmg
	if wid >= 0 and wid < player.weapons.size():
		var wkey: String = str(player.weapons[wid]["id"])
		wdmg[wkey] = float(wdmg.get(wkey, 0.0)) + dmg
	eflash[j] = 0.09
	if show_num and bool(Save.setting("damage_numbers", true)):
		fx.num(ex[j] + rng.randf_range(-8.0, 8.0), ey[j] - 46.0 * escale[j], dmg, crit, 0)
	if slow_t > 0.0:
		eslow[j] = maxf(eslow[j], slow)
		eslow_t[j] = maxf(eslow_t[j], slow_t)
	if stun > 0.0:
		eslow[j] = 1.0
		eslow_t[j] = maxf(eslow_t[j], stun)
	if knock > 0.0 and (eflags[j] & 2) == 0:
		var dx: float = ex[j] - from_x
		var dy: float = ey[j] - from_y
		var d := maxf(1.0, sqrt(dx * dx + dy * dy))
		ekx[j] += dx / d * knock * 4.0
		eky[j] += dy / d * knock * 4.0
	if ehp[j] <= 0.0:
		kill_wid = wid
		kill_enemy(j, true, true)
		kill_wid = -1
		return true
	return false

func kill_enemy(i: int, fx_on: bool = true, drops: bool = true) -> void:
	var ti := etype[i]
	var flags := eflags[i]
	eflags[i] = flags | 8
	var px := ex[i]
	var py := ey[i]
	var was_elite := (flags & 1) != 0
	var dmgv := edmg[i]
	if drops:
		kills += 1
		_drops(px, py, ti, was_elite)
		if float(player.leech) > 0.0 and player.alive and player.hp < player.max_hp:
			player.hp = minf(player.max_hp, player.hp + float(player.leech))
		if player.alive:
			player.add_ult(1.0)
		if kill_wid >= 0 and kill_wid < player.weapons.size():
			var kwid: String = str(player.weapons[kill_wid]["id"])
			wkills[kwid] = int(wkills.get(kwid, 0)) + 1
		if i == chase_e:
			chase_e = -1
			chase_t = -1.0
			coins += 25
			for kc in 10:
				var ac := TAU * float(kc) / 10.0
				add_pickup(3, px + cos(ac) * 46.0, py + sin(ac) * 46.0, 5.0 + float(kc % 3) * 2.0)
			grant_charm()
	if fx_on:
		fx.burst(px, py - 18.0, t_col[ti], 8, 190.0, 0.34)
		fx.ring_fixed(px, py - 8.0, er[i] * 2.1, Color(1, 1, 1, 0.5), 0.22)
	Audio.play(["pop_s", "pop_m", "pop_l"][t_pop[ti]], -8.0 + rng.randf() * 3.0, 0.9 + rng.randf() * 0.25)
	if t_ai[ti] == 3 and drops:
		var rad := t_blast[ti]
		fx.burst(px, py - 10.0, Color("ffb060"), 10, 240.0, 0.38)
		fx.ring(px, py - 10.0, rad, Color("ffb060"), 0.28)
		world.shake(6.0)
		Audio.play("explosion", -6.0)
		var dx: float = player.x - px
		var dy: float = player.y - py
		if dx * dx + dy * dy <= (rad + player.r) * (rad + player.r):
			player.hurt(dmgv)
	if drops and t_split_to[ti] >= 0 and not was_elite:
		var n := t_split_n[ti]
		for k in n:
			var a := TAU * float(k) / float(n) + rng.randf()
			spawn_enemy(t_ids[t_split_to[ti]], px + cos(a) * 28.0, py + sin(a) * 28.0, false)
	if drops and world != null:
		var bp = world.break_near(px, py, 52.0)
		if bp != null:
			props_smashed += 1
			fx.burst(bp.x, bp.y - 10.0, Color("d8c8a8"), 6, 170.0, 0.3)
			Audio.play("pop_s", -10.0, 0.75)
			if rng.randf() < 0.42:
				_prop_drop(bp.x, bp.y)
	if was_elite:
		elites_killed += 1
	if drops and player.set_procs.has("slime_trail") and rng.randf() < 0.25:
		add_zone(px, py, 46.0, 14.0, 2.0, 0.05, 0.0, 0.0, 0.0, "puddle", Color("9fe8b0"))
	if drops and player.set_procs.has("coin_drop") and rng.randf() < 0.15:
		add_pickup(3, px + rng.randf_range(-14.0, 14.0), py + rng.randf_range(-10.0, 10.0), 2.0)
	_remove_enemy(i)
	if drops and float(player.nova_dmg) > 0.0 and not nova_busy:
		nova_busy = true
		fx.ring_fixed(px, py - 8.0, 68.0, Color("ffb060"), 0.2)
		fx.burst(px, py - 10.0, Color("ffcf8a"), 5, 150.0, 0.3)
		_radial_damage(px, py, 68.0, float(player.nova_dmg), 40.0, 0.0, 0.0, 0.0, 0.0, false, false)
		nova_busy = false

func _drops(px: float, py: float, ti: int, elite: bool) -> void:
	var xp := exx[ti]
	if elite:
		add_pickup(2, px + rng.randf_range(-24.0, 24.0), py + rng.randf_range(-24.0, 24.0), xp * 10.0)
		add_pickup(4, px, py, float(12 + rng.randi_range(0, 12)))
		if not no_hearts and rng.randf() < 0.5:
			add_pickup(5, px + 26.0, py, 25.0)
		return
	if t_ai[ti] == 5:
		add_pickup(2, px, py - 6.0, xp * 2.0)
		add_pickup(4, px + 16.0, py, float(14 + rng.randi_range(0, 14)))
		return
	var gem := 0
	if xp >= 10.0:
		gem = 2
	elif xp >= 3.0:
		gem = 1
	add_pickup(gem, px + rng.randf_range(-14.0, 14.0), py + rng.randf_range(-14.0, 14.0), xp)
	if rng.randf() < t_coin[ti]:
		add_pickup(3, px + rng.randf_range(-18.0, 18.0), py + rng.randf_range(-18.0, 18.0), float(t_coinv[ti]))
	var r := rng.randf()
	if r < 0.012:
		add_pickup(6, px, py, 1.0)
	elif r < 0.026:
		add_pickup(7, px, py, 1.0)
	elif r < (0.034 if asc >= 8 else 0.042) and not no_hearts and player.hp < player.max_hp * 0.75:
		add_pickup(5, px, py, 25.0)

func _remove_enemy(i: int) -> void:
	var last := ecount - 1
	var s := espr[i]
	s.visible = false
	if i != last:
		ex[i] = ex[last]; ey[i] = ey[last]; ekx[i] = ekx[last]; eky[i] = eky[last]
		ehp[i] = ehp[last]; espd[i] = espd[last]; edmg[i] = edmg[last]; er[i] = er[last]
		exx[i] = exx[last]; eanim[i] = eanim[last]; eflash[i] = eflash[last]; eslow[i] = eslow[last]
		eslow_t[i] = eslow_t[last]; eburn[i] = eburn[last]; eburn_t[i] = eburn_t[last]; eburn_tick[i] = eburn_tick[last]
		efuse[i] = efuse[last]; eorbit_cd[i] = eorbit_cd[last]; escale[i] = escale[last]; eshott[i] = eshott[last]
		etype[i] = etype[last]; eflags[i] = eflags[last]; epuid[i] = epuid[last]
		eshield[i] = eshield[last]
		espr[i] = espr[last]
	espr[last] = s
	ecount = last


# ------------------------------------------------------------ area damage
func aoe_player(dmg: float, radius: float, knock: float, color: Color, wid: int = -1) -> void:
	fx.ring(player.x, player.y - 8.0, radius, color, 0.34)
	_radial_damage(player.x, player.y - 8.0, radius, dmg, knock, 0.0, 0.0, 0.0, 0.0, false, true, wid)

func _radial_damage(x: float, y: float, radius: float, dmg: float, knock: float = 0.0, slow: float = 0.0, slow_t: float = 0.0, burn: float = 0.0, burn_t: float = 0.0, crit: bool = false, show_num: bool = false, wid: int = -1) -> void:
	var i := ecount - 1
	while i >= 0:
		var dx: float = ex[i] - x
		var dy: float = ey[i] - y
		var rr := radius + er[i]
		if dx * dx + dy * dy <= rr * rr:
			if burn > 0.0:
				eburn[i] = maxf(eburn[i], burn)
				eburn_t[i] = maxf(eburn_t[i], burn_t)
			damage_enemy(i, dmg, crit, 0.0, x, y, knock, slow, slow_t, show_num, wid)
		i -= 1
	if boss_on and boss_state != 3:
		var bdx := boss_x - x
		var bdy := boss_y - y
		var brr := radius + boss_r
		if bdx * bdx + bdy * bdy <= brr * brr:
			hit_boss(dmg, crit, slow, slow_t, knock, wid)

func _splash_at(bi: int, x: float, y: float) -> void:
	var r := bsplash[bi]
	var dmg := bdmg[bi] * bsplash_pct[bi]
	var crit := bcrit[bi] == 1
	var slow := bslow[bi]
	var slow_t := bslow_t[bi]
	fx.ring(x, y, r, Color("ffb0d8"), 0.24)
	fx.burst(x, y, Color("ff9ccc"), 5, 150.0, 0.3)
	_radial_damage(x, y, r, dmg, 40.0, slow, slow_t, 0.0, 0.0, crit, false, bwid[bi])

# ------------------------------------------------------------ targeting
func nearest_enemy(x: float, y: float, max_range: float, exclude: Dictionary = {}) -> int:
	var best := -1
	var best_d := max_range * max_range
	if exclude.is_empty():
		for i in ecount:
			var dx: float = ex[i] - x
			var dy: float = ey[i] - y
			var d := dx * dx + dy * dy
			if d < best_d:
				best_d = d
				best = i
	else:
		for i in ecount:
			if exclude.has(i):
				continue
			var dx2: float = ex[i] - x
			var dy2: float = ey[i] - y
			var d2 := dx2 * dx2 + dy2 * dy2
			if d2 < best_d:
				best_d = d2
				best = i
	return best

func nearest_enemies(x: float, y: float, max_range: float, n: int, out: Array) -> void:
	out.clear()
	var max_d := max_range * max_range
	var ids := []
	var ds := []
	for i in ecount:
		var dx: float = ex[i] - x
		var dy: float = ey[i] - y
		var d := dx * dx + dy * dy
		if d > max_d:
			continue
		if ids.size() < n:
			var k := ids.size()
			ids.append(i)
			ds.append(d)
			while k > 0 and ds[k] < ds[k - 1]:
				var td = ds[k]
				ds[k] = ds[k - 1]
				ds[k - 1] = td
				var ti = ids[k]
				ids[k] = ids[k - 1]
				ids[k - 1] = ti
				k -= 1
		elif d < ds[n - 1]:
			ids[n - 1] = i
			ds[n - 1] = d
			var k2 := n - 1
			while k2 > 0 and ds[k2] < ds[k2 - 1]:
				var td2 = ds[k2]
				ds[k2] = ds[k2 - 1]
				ds[k2 - 1] = td2
				var ti2 = ids[k2]
				ids[k2] = ids[k2 - 1]
				ids[k2 - 1] = ti2
				k2 -= 1
	for id in ids:
		out.append(id)
	if out.is_empty() and boss_on and boss_state != 3:
		pass


# ------------------------------------------------------------ bullets
func add_pbullet(px: float, py: float, vx: float, vy: float, dmg: float, size: float, cell: String, pierce: float = 0.0, crit: bool = false, life: float = 0.8, splash: float = 0.0, splash_pct: float = 0.0, slow: float = 0.0, slow_t: float = 0.0, home: bool = false, knock: float = 0.0) -> void:
	if bcount >= MAXB:
		return
	var i := bcount
	bcount += 1
	buid_next += 1
	buid[i] = buid_next
	bx[i] = px; by[i] = py; bvx[i] = vx; bvy[i] = vy
	bdmg[i] = dmg; blife[i] = life; bpierce[i] = pierce; br[i] = size
	bslow[i] = slow; bslow_t[i] = slow_t; bsplash[i] = splash; bsplash_pct[i] = splash_pct
	bcrit[i] = 1 if crit else 0
	btype[i] = 0
	bwid[i] = cur_wid
	bflags[i] = 1 if home else 0
	bcell[i] = Sp.cell_index("items", cell)
	bk[i] = knock
	bpull[i] = 0.0
	btravel[i] = 0.0
	brange[i] = 0.0
	bspeed[i] = sqrt(vx * vx + vy * vy)
	var s := bspr[i]
	s.texture = Sp.tex("items", bcell[i])
	s.position = Vector2(px, py)
	s.scale = Vector2(size * 1.15, size * 1.15)
	s.rotation = atan2(vy, vx) if bspeed[i] > 1.0 else 0.0
	s.modulate = Color(1, 1, 1)
	s.visible = true

func add_bullet(px: float, py: float, vx: float, vy: float, dmg: float, size: float, cell: String, life: float = 4.0) -> void:
	if bcount >= MAXB:
		return
	var i := bcount
	bcount += 1
	buid_next += 1
	buid[i] = buid_next
	bx[i] = px; by[i] = py; bvx[i] = vx; bvy[i] = vy
	bdmg[i] = dmg; blife[i] = life; bpierce[i] = 0.0; br[i] = size
	bslow[i] = 0.0; bslow_t[i] = 0.0; bsplash[i] = 0.0; bsplash_pct[i] = 0.0
	bcrit[i] = 0
	btype[i] = 1
	bwid[i] = -1
	bflags[i] = 0
	bcell[i] = Sp.cell_index("items", cell)
	bk[i] = 0.0
	bpull[i] = 0.0
	btravel[i] = 0.0
	brange[i] = 0.0
	bspeed[i] = sqrt(vx * vx + vy * vy)
	var s := bspr[i]
	s.texture = Sp.tex("items", bcell[i])
	s.position = Vector2(px, py)
	s.scale = Vector2(size * 1.15, size * 1.15)
	s.rotation = 0.0
	s.modulate = Color(1, 1, 1)
	s.visible = true

func add_boomerang(px: float, py: float, ang: float, speed: float, range_: float, dmg: float, size: float, crit: bool, pull: float) -> void:
	if bcount >= MAXB:
		return
	var i := bcount
	bcount += 1
	buid_next += 1
	buid[i] = buid_next
	bx[i] = px; by[i] = py; bvx[i] = cos(ang) * speed; bvy[i] = sin(ang) * speed
	bdmg[i] = dmg; blife[i] = 7.0; bpierce[i] = 999.0; br[i] = size
	bslow[i] = 0.0; bslow_t[i] = 0.0; bsplash[i] = 0.0; bsplash_pct[i] = 0.0
	bcrit[i] = 1 if crit else 0
	btype[i] = 3
	bwid[i] = cur_wid
	bflags[i] = 0
	bcell[i] = Sp.cell_index("items", "top")
	bk[i] = 0.0
	bpull[i] = pull
	btravel[i] = 0.0
	brange[i] = range_
	bspeed[i] = speed
	var s := bspr[i]
	s.texture = Sp.tex("items", bcell[i])
	s.position = Vector2(px, py)
	s.scale = Vector2(size * 1.15, size * 1.15)
	s.rotation = 0.0
	s.modulate = Color(1, 1, 1)
	s.visible = true

func add_turret(px: float, py: float, life: float, dmg: float, rate: float, rng_r: float, size: float, pierce: float) -> void:
	if tur_count >= MAXT:
		_remove_turret(0)
	var i := tur_count
	tur_count += 1
	tur_x[i] = px
	tur_y[i] = py
	tur_life[i] = life
	tur_cd[i] = 0.3
	tur_rate[i] = maxf(0.1, rate)
	tur_dmg[i] = dmg
	tur_range[i] = rng_r
	tur_size[i] = clampf(size, 0.1, 2.0)
	tur_pierce[i] = pierce
	tur_wid[i] = cur_wid
	var s := tur_spr[i]
	s.position = Vector2(px, py)
	s.modulate = Color(1, 1, 1, 1)
	s.visible = true
	fx.ring(px, py - 6.0, 44.0, Color("bfd8ff"), 0.25)

func _remove_turret(i: int) -> void:
	var last := tur_count - 1
	var s := tur_spr[i]
	s.visible = false
	if i != last:
		tur_x[i] = tur_x[last]; tur_y[i] = tur_y[last]; tur_life[i] = tur_life[last]; tur_cd[i] = tur_cd[last]
		tur_rate[i] = tur_rate[last]; tur_dmg[i] = tur_dmg[last]; tur_range[i] = tur_range[last]; tur_size[i] = tur_size[last]; tur_pierce[i] = tur_pierce[last]
		tur_spr[i] = tur_spr[last]
	tur_spr[last] = s
	tur_count = last

func _update_turrets(delta: float) -> void:
	var i := 0
	while i < tur_count:
		tur_life[i] -= delta
		if tur_life[i] <= 0.0:
			fx.burst(tur_x[i], tur_y[i] - 8.0, Color("c8d8ff"), 5, 130.0, 0.28)
			_remove_turret(i)
			continue
		tur_cd[i] -= delta
		if tur_cd[i] <= 0.0:
			var ti := nearest_enemy(tur_x[i], tur_y[i], tur_range[i], {})
			if ti >= 0:
				tur_cd[i] = tur_rate[i]
				var a := atan2(ey[ti] - 16.0 - tur_y[i], ex[ti] - tur_x[i])
				var saved_wid := cur_wid
				cur_wid = tur_wid[i]
				add_pbullet(tur_x[i], tur_y[i] - 22.0, cos(a) * 640.0, sin(a) * 640.0, tur_dmg[i], tur_size[i], "gum_pellet",
					tur_pierce[i], false, tur_range[i] / 640.0)
				cur_wid = saved_wid
				Audio.play("pew", -14.0, 1.25)
			else:
				tur_cd[i] = 0.12
		var s := tur_spr[i]
		s.position = Vector2(tur_x[i], tur_y[i])
		s.modulate.a = clampf(tur_life[i] / 0.5, 0.0, 1.0)
		i += 1

func add_bounce(px: float, py: float, ang: float, speed: float, range_: float, dmg: float, size: float, crit: bool, bounces: int) -> void:
	if bcount >= MAXB:
		return
	var i := bcount
	bcount += 1
	buid_next += 1
	buid[i] = buid_next
	bx[i] = px; by[i] = py; bvx[i] = cos(ang) * speed; bvy[i] = sin(ang) * speed
	bdmg[i] = dmg; blife[i] = range_ / maxf(speed, 1.0) + 0.15; bpierce[i] = float(bounces); br[i] = size
	bslow[i] = 0.0; bslow_t[i] = 0.0; bsplash[i] = 0.0; bsplash_pct[i] = 0.0
	bcrit[i] = 1 if crit else 0
	btype[i] = 4
	bwid[i] = cur_wid
	bflags[i] = 0
	bcell[i] = Sp.cell_index("items", "snowball")
	bk[i] = 0.0
	bpull[i] = 0.0
	btravel[i] = 0.0
	brange[i] = range_
	bspeed[i] = speed
	var s := bspr[i]
	s.texture = Sp.tex("items", bcell[i])
	s.position = Vector2(px, py)
	s.scale = Vector2(size * 1.15, size * 1.15)
	s.rotation = 0.0
	s.modulate = Color(1, 1, 1)
	s.visible = true

func _bounce_target(x: float, y: float, max_d: float, uid: int) -> int:
	var best := -1
	var best_d := max_d * max_d
	for j in ecount:
		if epuid[j] == uid or (eflags[j] & 8) != 0:
			continue
		var dx: float = ex[j] - x
		var dy: float = ey[j] - 8.0 - y
		var d := dx * dx + dy * dy
		if d < best_d:
			best_d = d
			best = j
	return best

func set_orbit(st: Dictionary, dmg_mult: float, evolved: bool, size_mult: float = 1.0, wid: int = -1) -> void:
	orbit_speed = deg_to_rad(float(st.get("speed", 150.0)))
	orbit_cx = player.x
	orbit_cy = player.y - 44.0
	var ocell := str(st.get("cell", "petal"))
	var count := int(st["count"])
	for k in count:
		if bcount >= MAXB:
			break
		var i := bcount
		bcount += 1
		buid[i] = 0
		bvx[i] = TAU * float(k) / float(count)
		bvy[i] = float(st["radius"])
		bdmg[i] = float(st["dmg"]) * dmg_mult
		br[i] = float(st["size"]) * (1.35 if evolved else 1.0) * size_mult
		bk[i] = float(st.get("knock", 0.0))
		blife[i] = 999999.0
		bpierce[i] = 0.0
		bsplash[i] = 0.0
		bsplash_pct[i] = 0.0
		bslow[i] = 0.0
		bslow_t[i] = 0.0
		bcrit[i] = 0
		btype[i] = 2
		bwid[i] = wid
		bflags[i] = 0
		bpull[i] = 0.0
		btravel[i] = 0.0
		brange[i] = 0.0
		bspeed[i] = orbit_speed
		bcell[i] = Sp.cell_index("items", ocell)
		var s := bspr[i]
		s.texture = Sp.tex("items", bcell[i])
		s.position = Vector2(orbit_cx, orbit_cy)
		var sc := float(st["size"]) * (1.5 if evolved else 1.15) * size_mult
		s.scale = Vector2(sc, sc)
		s.rotation = rng.randf() * TAU
		s.modulate = Color(1, 1, 1)
		s.visible = true

func clear_orbit() -> void:
	var i := bcount - 1
	while i >= 0:
		if btype[i] == 2:
			_remove_bullet(i)
		i -= 1

func _remove_bullet(i: int) -> void:
	var last := bcount - 1
	var s := bspr[i]
	s.visible = false
	if i != last:
		bx[i] = bx[last]; by[i] = by[last]; bvx[i] = bvx[last]; bvy[i] = bvy[last]
		bdmg[i] = bdmg[last]; blife[i] = blife[last]; bpierce[i] = bpierce[last]; br[i] = br[last]
		bslow[i] = bslow[last]; bslow_t[i] = bslow_t[last]; bsplash[i] = bsplash[last]; bsplash_pct[i] = bsplash_pct[last]
		bspeed[i] = bspeed[last]; btravel[i] = btravel[last]; brange[i] = brange[last]; bpull[i] = bpull[last]
		bk[i] = bk[last]; bcell[i] = bcell[last]; btype[i] = btype[last]; bcrit[i] = bcrit[last]
		bflags[i] = bflags[last]; buid[i] = buid[last]
		bspr[i] = bspr[last]
	bspr[last] = s
	bcount = last


func _update_bullets(delta: float) -> void:
	var px: float = player.x
	var py: float = player.y
	var i := 0
	while i < bcount:
		var bt := btype[i]
		if bt == 2:
			bvx[i] += bspeed[i] * delta
			var ang := bvx[i]
			var rad := bvy[i]
			var ox := orbit_cx + cos(ang) * rad
			var oy := orbit_cy + sin(ang) * rad
			bx[i] = ox
			by[i] = oy
			var s := bspr[i]
			s.position = Vector2(ox, oy)
			s.rotation += delta * 5.0
			_collide_bullet_enemies(i, true)
			i += 1
			continue
		if bt == 3:
			if (bflags[i] & 2) == 0:
				btravel[i] += bspeed[i] * delta
				if btravel[i] >= brange[i]:
					bflags[i] = bflags[i] | 2
			else:
				var dx: float = px - bx[i]
				var dy: float = py - 24.0 - by[i]
				var d := sqrt(dx * dx + dy * dy)
				if d < 38.0:
					_remove_bullet(i)
					continue
				bvx[i] = dx / d * bspeed[i] * 1.15
				bvy[i] = dy / d * bspeed[i] * 1.15
		elif (bflags[i] & 1) != 0:
			var ti := nearest_enemy(bx[i], by[i], 420.0, {})
			if ti >= 0:
				var hx := ex[ti] - bx[i]
				var hy := ey[ti] - by[i]
				var hd := maxf(1.0, sqrt(hx * hx + hy * hy))
				var hsp := bspeed[i]
				bvx[i] = lerpf(bvx[i], hx / hd * hsp, 0.18)
				bvy[i] = lerpf(bvy[i], hy / hd * hsp, 0.18)
		bx[i] += bvx[i] * delta
		by[i] += bvy[i] * delta
		blife[i] -= delta
		if blife[i] <= 0.0:
			if bt == 0 and bsplash[i] > 0.0:
				_splash_at(i, bx[i], by[i])
			_remove_bullet(i)
			continue
		var s2 := bspr[i]
		s2.position = Vector2(bx[i], by[i])
		if bt == 3 or bt == 4:
			s2.rotation += delta * 16.0
		if bt == 1:
			var pdx := bx[i] - px
			var pdy := by[i] - (py - 24.0)
			var prr := br[i] * 30.0 + 26.0
			if pdx * pdx + pdy * pdy <= prr * prr:
				player.hurt(bdmg[i])
				fx.burst(bx[i], by[i], Color("ff9fb0"), 4, 120.0, 0.3)
				_remove_bullet(i)
				continue
		else:
			var hit := _collide_bullet_enemies(i, false)
			if hit:
				if bt == 4:
					var nb := _bounce_target(bx[i], by[i], 300.0, buid[i])
					if bpierce[i] <= 0.0 or nb < 0:
						_remove_bullet(i)
						continue
					bpierce[i] -= 1.0
					var bdx2: float = ex[nb] - bx[i]
					var bdy2: float = ey[nb] - 8.0 - by[i]
					var bdd := maxf(1.0, sqrt(bdx2 * bdx2 + bdy2 * bdy2))
					bvx[i] = bdx2 / bdd * bspeed[i]
					bvy[i] = bdy2 / bdd * bspeed[i]
					fx.burst(bx[i], by[i], Color("bfe8ff"), 4, 110.0, 0.22)
					continue
				if bt == 0 and bsplash[i] > 0.0:
					_splash_at(i, bx[i], by[i])
					_remove_bullet(i)
					continue
				if bpierce[i] <= 0.0:
					_remove_bullet(i)
					continue
				bpierce[i] -= 1.0
		i += 1

func _collide_bullet_enemies(i: int, orbit_mode: bool) -> bool:
	var hit := false
	var brad := br[i] * 30.0
	var bxi := bx[i]
	var byi := by[i]
	var cx := int(bxi) >> CELL_SHIFT
	var cy := int(byi) >> CELL_SHIFT
	for oy in range(-1, 2):
		var ky := cy + oy
		for ox in range(-1, 2):
			var arr = grid.get(Vector2i(cx + ox, ky))
			if arr == null:
				continue
			for j in arr:
				if j >= ecount:
					continue
				if orbit_mode:
					if eorbit_cd[j] > 0.0:
						continue
				elif epuid[j] == buid[i]:
					continue
				var ddx := ex[j] - bxi
				var ddy := ey[j] - (byi + 8.0)
				var rr := er[j] + brad
				if ddx * ddx + ddy * ddy <= rr * rr:
					hit = true
					if orbit_mode:
						eorbit_cd[j] = 0.5
						damage_enemy(j, bdmg[i], false, 0.0, bxi, byi, bk[i], 0.0, 0.0, true, bwid[i])
					else:
						epuid[j] = buid[i]
						if bpull[i] > 0.0 and (eflags[j] & 2) == 0:
							ekx[j] += (bxi - ex[j]) * 0.7
							eky[j] += (byi - ey[j]) * 0.7
						damage_enemy(j, bdmg[i], bcrit[i] == 1, 0.0, bxi, byi, bk[i], bslow[i], bslow_t[i], true, bwid[i])
						if btype[i] != 2 and bsplash[i] > 0.0:
							return true
	if boss_on and boss_state != 3:
		var bdx := boss_x - bxi
		var bdy := boss_y - 30.0 - byi
		var brr := boss_r + brad
		if bdx * bdx + bdy * bdy <= brr * brr:
			if orbit_mode:
				if boss_hit_cd <= 0.0:
					boss_hit_cd = 0.45
					hit = true
					hit_boss(bdmg[i], false, 0.0, 0.0, bk[i], bwid[i])
			else:
				hit = true
				hit_boss(bdmg[i], bcrit[i] == 1, bslow[i], bslow_t[i], bk[i], bwid[i])
				if bsplash[i] > 0.0:
					return true
	return hit


# ------------------------------------------------------------ zones
func add_zone(px: float, py: float, radius: float, dps: float, life: float, delay: float, burst: float, slow: float, slow_t: float, cell: String, color: Color, burn: float = 0.0, burn_t: float = 0.0, pulse_cd: float = 0.0, pulse_dmg: float = 0.0, pulse_r: float = 0.0, pull: float = 0.0) -> void:
	if zcount >= MAXZ:
		_remove_zone(0)
	var i := zcount
	zcount += 1
	zx[i] = px
	zy[i] = py
	zr[i] = radius
	zdps[i] = dps
	zlife[i] = life + delay
	zdelay[i] = delay
	ztick[i] = 0.0
	zburst[i] = burst
	zslow[i] = slow
	zslow_t[i] = slow_t
	zburn[i] = burn
	zburn_t[i] = burn_t
	zpulse_cd[i] = pulse_cd
	zpulse_dmg[i] = pulse_dmg
	zpulse_r[i] = pulse_r
	zpulse_t[i] = pulse_cd
	zpull[i] = pull
	zwid[i] = cur_wid
	var s := zspr[i]
	s.texture = Sp.tex("items", cell)
	s.position = Vector2(px, py)
	s.scale = Vector2(radius / 44.0, radius / 44.0)
	s.modulate = Color(color.r, color.g, color.b, 0.75)
	s.visible = true
	if delay <= 0.02 and burst > 0.0:
		_zone_burst(i)

func _remove_zone(i: int) -> void:
	var last := zcount - 1
	var s := zspr[i]
	s.visible = false
	if i != last:
		zx[i] = zx[last]; zy[i] = zy[last]; zr[i] = zr[last]; zdps[i] = zdps[last]
		zlife[i] = zlife[last]; zdelay[i] = zdelay[last]; ztick[i] = ztick[last]; zburst[i] = zburst[last]
		zslow[i] = zslow[last]; zslow_t[i] = zslow_t[last]; zburn[i] = zburn[last]; zburn_t[i] = zburn_t[last]
		zpulse_cd[i] = zpulse_cd[last]; zpulse_dmg[i] = zpulse_dmg[last]; zpulse_r[i] = zpulse_r[last]; zpulse_t[i] = zpulse_t[last]
		zpull[i] = zpull[last]
		zwid[i] = zwid[last]
		zspr[i] = zspr[last]
	zspr[last] = s
	zcount = last

func _zone_burst(i: int) -> void:
	fx.ring(zx[i], zy[i], zr[i], Color("ffffff"), 0.3)
	fx.burst(zx[i], zy[i], Color("ffe6c8"), 6, 150.0, 0.3)
	if zburst[i] > 0.0:
		_radial_damage(zx[i], zy[i], zr[i], zburst[i], 30.0, zslow[i], zslow_t[i], zburn[i], zburn_t[i], false, false, zwid[i])
	if zpulse_cd[i] > 0.0:
		zpulse_t[i] = zpulse_cd[i]

func _update_zones(delta: float) -> void:
	var i := 0
	while i < zcount:
		zlife[i] -= delta
		if zlife[i] <= 0.0:
			_remove_zone(i)
			continue
		if zdelay[i] > 0.0:
			zdelay[i] -= delta
			if zdelay[i] <= 0.0 and zburst[i] > 0.0:
				_zone_burst(i)
		else:
			ztick[i] -= delta
			if ztick[i] <= 0.0:
				ztick[i] = 0.25
				if zdps[i] > 0.0:
					_radial_damage(zx[i], zy[i], zr[i], zdps[i] * 0.25, 0.0, zslow[i], zslow_t[i], 0.0, 0.0, false, false, zwid[i])
				if zpull[i] > 0.0:
					var prad2 := zr[i] * zr[i]
					for j in ecount:
						var pdx: float = zx[i] - ex[j]
						var pdy: float = zy[i] - ey[j]
						if pdx * pdx + pdy * pdy <= prad2 and (eflags[j] & 2) == 0:
							ekx[j] += pdx * zpull[i]
							eky[j] += pdy * zpull[i]
			if zpulse_cd[i] > 0.0:
				zpulse_t[i] -= delta
				if zpulse_t[i] <= 0.0:
					zpulse_t[i] = zpulse_cd[i]
					fx.ring(zx[i], zy[i], zpulse_r[i], Color("9fe8ff"), 0.32)
					fx.burst(zx[i], zy[i], Color("9fe8ff"), 6, 170.0, 0.32)
					world.shake(3.0)
					Audio.play("pew_big", -14.0, 1.5)
					_radial_damage(zx[i], zy[i], zpulse_r[i], zpulse_dmg[i], 40.0, 0.0, 0.0, 0.0, 0.0, false, false, zwid[i])
		var s := zspr[i]
		s.position = Vector2(zx[i], zy[i])
		var pu := 1.0 + 0.05 * sin(run_time * 5.0 + float(i) * 1.7)
		var sc := zr[i] / 44.0 * pu
		s.scale = Vector2(sc, sc)
		var base_a := 0.85 if zdelay[i] <= 0.0 else 0.6
		s.modulate.a = base_a * minf(1.0, zlife[i] / 0.4)
		i += 1

func _update_queues(delta: float) -> void:
	var i := 0
	while i < aoe_q.size():
		var e: Array = aoe_q[i]
		e[3] = float(e[3]) - delta
		if float(e[3]) <= 0.0:
			var ax := float(e[0])
			var ay := float(e[1])
			var r := float(e[2])
			var dmg := float(e[4])
			fx.ring(ax, ay, r, e[6], 0.3)
			fx.burst(ax, ay, e[6], 8, 200.0, 0.36)
			world.shake(6.0)
			Audio.play("boss_slam", -4.0)
			var dx: float = player.x - ax
			var dy: float = player.y - ay
			if dx * dx + dy * dy <= (r + player.r * 0.4) * (r + player.r * 0.4):
				player.hurt(dmg)
			aoe_q.remove_at(i)
			continue
		i += 1
	i = 0
	while i < shard_q.size():
		var sh: Array = shard_q[i]
		sh[2] = float(sh[2]) - delta
		if float(sh[2]) <= 0.0:
			var n: int = int(sh[3])
			var a0 := rng.randf() * TAU
			for k in n:
				var a := a0 + TAU * float(k) / float(n)
				var spd := float(sh[5]) / 0.5
				add_pbullet(float(sh[0]), float(sh[1]), cos(a) * spd, sin(a) * spd, float(sh[4]), 0.5, "snowcone", 0.0, false, 0.5)
			shard_q.remove_at(i)
			continue
		i += 1


# ------------------------------------------------------------ pickups
func add_pickup(kind_i: int, px: float, py: float, val: float) -> void:
	if kcount >= MAXK:
		return
	var i := kcount
	kcount += 1
	kx[i] = px + rng.randf_range(-5.0, 5.0)
	ky[i] = py + rng.randf_range(-5.0, 5.0)
	kval[i] = val if val > 0.0 else PICKUP_DEF[kind_i]
	kage[i] = 0.0
	kflags[i] = 0
	ktype[i] = kind_i
	var s := kspr[i]
	s.texture = Sp.tex("items", PICKUP_KINDS[kind_i])
	s.position = Vector2(kx[i], ky[i])
	s.scale = Vector2(PICKUP_SCALE[kind_i], PICKUP_SCALE[kind_i])
	s.modulate = Color(1, 1, 1)
	s.visible = true

func _remove_pickup(i: int) -> void:
	var last := kcount - 1
	var s := kspr[i]
	s.visible = false
	if i != last:
		kx[i] = kx[last]; ky[i] = ky[last]; kval[i] = kval[last]; kage[i] = kage[last]
		ktype[i] = ktype[last]; kflags[i] = kflags[last]
		kspr[i] = kspr[last]
	kspr[last] = s
	kcount = last

func _update_pickups(delta: float) -> void:
	var px: float = player.x
	var py: float = player.y - 24.0
	var pr: float = player.pickup_r
	var pr2 := pr * pr
	var pull_all: bool = player.magnet_t > 0.0
	var i := 0
	while i < kcount:
		kage[i] += delta
		var dx: float = px - kx[i]
		var dy: float = py - ky[i]
		var d2 := dx * dx + dy * dy
		var pulling := (kflags[i] & 1) != 0
		if not pulling and kage[i] > 0.12:
			if pull_all and ktype[i] <= 2:
				pulling = true
			elif d2 < pr2:
				pulling = true
			if pulling:
				kflags[i] = kflags[i] | 1
		if pulling:
			var d := sqrt(maxf(d2, 1.0))
			var sp := minf(700.0 + kage[i] * 300.0, 1600.0)
			var step := sp * delta
			if d <= step + 34.0:
				_collect_pickup(i)
				continue
			kx[i] += dx / d * step
			ky[i] += dy / d * step
		if pulling:
			kspr[i].position = Vector2(kx[i], ky[i])
		i += 1

func _collect_pickup(i: int) -> void:
	var kt := ktype[i]
	var val := kval[i]
	var px := kx[i]
	var py := ky[i]
	if kt <= 2:
		gems_collected += 1
		player.gain_xp(val * xp_boost)
		fx.burst(px, py, Color("9fe8b0") if kt == 0 else (Color("9fd0ff") if kt == 1 else Color("ffd6f0")), 3, 90.0, 0.24)
		Audio.play("gem", -14.0, 0.9 + minf(0.8, val * 0.05))
		if kt == 2 and player.set_procs.has("gem_nova"):
			fx.ring(px, py, 90.0, Color("ffd6f0"), 0.3)
			_radial_damage(px, py, 90.0, 50.0 * player.dmg_mult, 60.0)
	elif kt == 3 or kt == 4:
		var gain := int(round(val * player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost * (2.0 if coin_rush_t > 0.0 else 1.0)))
		coins += gain
		coins_picked += 1
		coin_streak += 1
		coin_streak_t = 0.8
		Audio.play("coin", -8.0, 0.9 + minf(0.7, float(coin_streak) * 0.03))
		if kt == 4 or coin_streak % 5 == 0:
			fx.num(px, py - 24.0, "+" + str(gain), false, 3)
		fx.burst(px, py, Color("ffe066"), 3, 110.0, 0.26)
	elif kt == 5:
		player.heal(25.0)
		Audio.play("heart", -4.0)
	elif kt == 6:
		player.magnet_t = 0.7
		Audio.play("magnet", -3.0)
		fx.ring(px, py, 160.0, Color("ff9fd0"), 0.4)
	elif kt == 7:
		_bomb_nuke()
	elif kt == 8:
		_shrine_blessing(px, py)
		if not Save.selftest and pick_kind == "" and rng.randf() < 0.35:
			_open_curse()
	elif kt == 9:
		player.pending_picks = int(player.pending_picks) + 1
		coins += int(round(40.0 * player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost))
		announce("GIFT CHEST! +1 LEVEL UP", Color("ffd23f"))
		Audio.play("chest_open", -3.0)
		fx.ring(px, py, 140.0, Color("ffd23f"), 0.4)
		fx.burst(px, py, Color("ffe066"), 10, 220.0, 0.4, "sparkle")
		grant_charm()
	elif kt == 10:
		_open_peddler()
	elif kt == 11:
		_start_rift()
	elif kt == 12:
		_open_gamble()
	elif kt == 13:
		player.pending_picks = int(player.pending_picks) + 1
		coins += int(round(30.0 * player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost))
		announce("CURSED CHEST! +1 LEVEL UP", Color("c8a0ff"))
		Audio.play("chest_open", -3.0, 0.8)
		var cpool := []
		for cid3 in D.CURSE_ORDER:
			if not curses_taken.has(cid3):
				cpool.append(cid3)
		if not cpool.is_empty():
			_apply_curse(str(cpool[rng.randi_range(0, cpool.size() - 1)]))
	_remove_pickup(i)

func _shrine_blessing(px: float, py: float) -> void:
	var roll := rng.randi_range(0, 3)
	Audio.play("levelup", -5.0, 1.25)
	fx.ring(px, py, 150.0, Color("ffe066"), 0.4)
	fx.burst(px, py, Color("fff0b0"), 10, 220.0, 0.4, "sparkle")
	if roll == 0:
		player.pending_picks = int(player.pending_picks) + 1
		announce("BLESSING: LEVEL UP!", Color("ffe066"))
	elif roll == 1:
		player.heal(player.max_hp * 0.35)
		announce("BLESSING: HEAL!", Color("7fe066"))
	elif roll == 2:
		coins += int(round(35.0 * player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost))
		announce("BLESSING: COINS!", Color("ffd23f"))
	else:
		announce("BLESSING: PURGE!", Color("ff9f43"))
		var dmg2 := 120.0 * diff
		fx.ring(player.x, player.y, 520.0, Color("ff9f43"), 0.45)
		world.shake(12.0)
		Audio.play("bomb", -4.0)
		var i2 := ecount - 1
		while i2 >= 0:
			damage_enemy(i2, dmg2, false, 0.0, player.x, player.y, 140.0, 0.0, 0.0, false)
			i2 -= 1
		if boss_on and boss_state != 3:
			hit_boss(260.0 * diff, false, 0.0, 0.0, 60.0)

func _prop_drop(px: float, py: float) -> void:
	var r := rng.randf()
	if r < 0.34:
		add_pickup(3, px, py, float(3 + rng.randi_range(0, 5)))
	elif r < 0.62:
		add_pickup(1, px, py, 3.0)
	elif r < 0.78:
		add_pickup(6, px, py, 1.0)
	elif r < 0.9:
		if player.hp < player.max_hp * 0.85:
			add_pickup(5, px, py, 25.0)
		else:
			add_pickup(3, px, py, 6.0)
	else:
		add_pickup(7, px, py, 1.0)

func _bomb_nuke() -> void:
	bombs_used += 1
	var dmg := 150.0 * diff
	fx.ring(player.x, player.y, 640.0, Color("ffd23f"), 0.5)
	fx.ring(player.x, player.y, 420.0, Color("ffffff"), 0.4)
	fx.burst(player.x, player.y - 20.0, Color("ffe066"), 16, 380.0, 0.5, "sparkle")
	world.shake(16.0)
	Audio.play("bomb", 0.0)
	var i := ecount - 1
	while i >= 0:
		damage_enemy(i, dmg, false, 0.0, player.x, player.y, 170.0, 0.0, 0.0, false)
		i -= 1
	if boss_on and boss_state != 3:
		hit_boss(420.0 * diff, false, 0.0, 0.0, 100.0)


# ------------------------------------------------------------ boss
func spawn_boss() -> void:
	if boss_on or boss_roster.is_empty():
		return
	var slot: int = mini(boss_index, boss_roster.size() - 1)
	boss_is_final = slot == boss_roster.size() - 1
	boss_def = D.BOSSES[boss_roster[slot]]
	boss_on = true
	boss_x = player.x + 340.0
	boss_y = player.y - 300.0
	boss_hp = float(boss_def["hp"]) * (0.8 + 0.2 * diff) * (1.0 if boss_is_final else 0.5) * (1.2 if boss_awakened and boss_is_final else 1.0) * od_mul * (1.25 if asc >= 10 else 1.0)
	boss_max = boss_hp
	boss_r = float(boss_def["r"]) * (1.0 if boss_is_final else 0.84)
	boss_spd = float(boss_def["speed"])
	boss_dmg = float(boss_def["dmg"]) * (1.0 + 0.3 * (diff - 1.0)) * (1.0 if boss_is_final else 0.8) * edmg_mul * od_mul * (1.15 if asc >= 10 else 1.0)
	boss_pat_mult = 1.0 if boss_is_final else 0.8
	boss_scale = float(boss_def["scale"]) * (1.0 if boss_is_final else 0.84)
	boss_phase = 1
	boss_state = 0
	boss_t = 0.0
	boss_age = 0.0
	boss_enraged = false
	boss_hit_cd = 0.0
	boss_pat.clear()
	for p in boss_def["patterns"]:
		boss_pat.append(1.0 + rng.randf() * 1.6)
	boss_spr.texture = Sp.tex("bosses", boss_def["cell"])
	boss_spr.offset = Sp.anchor_offset("bosses", boss_def["cell"])
	boss_spr.position = Vector2(boss_x, boss_y)
	boss_spr.visible = true
	boss_spr.self_modulate = Color(1, 1, 1)
	(boss_spr.get_child(0) as Sprite2D).visible = true
	if boss_index < boss_roster.size():
		boss_index += 1
	hud.boss_changed()
	announce("BOSS INCOMING!" if boss_is_final else "MINI-BOSS!", Color("ff5f6f") if boss_is_final else Color("ffd23f"))
	Audio.play("boss_roar")
	world.shake(16.0 if boss_is_final else 10.0)

func _update_boss(delta: float) -> void:
	if not boss_on:
		return
	boss_flash = maxf(0.0, boss_flash - delta)
	boss_hit_cd = maxf(0.0, boss_hit_cd - delta)
	boss_anim += delta * 3.0
	boss_age += delta
	if not boss_enraged and boss_age >= 75.0:
		boss_enraged = true
		boss_spd *= 1.5
		announce("ENRAGED!", Color("ff5f6f"))
		Audio.play("boss_roar", -4.0, 1.2)
	var dx: float = player.x - boss_x
	var dy: float = player.y - 60.0 - boss_y
	var dist := maxf(1.0, sqrt(dx * dx + dy * dy))
	var dirx: float = dx / dist
	var diry: float = dy / dist
	if boss_state == 0:
		if dist > boss_r * 0.85:
			boss_x += dirx * boss_spd * delta
			boss_y += diry * boss_spd * delta
		var ph := 1 + (1 if boss_hp < boss_max * 0.66 else 0) + (1 if boss_hp < boss_max * 0.33 else 0)
		if boss_awakened and boss_hp < boss_max * 0.15:
			ph = maxi(ph, 4)
		if ph != boss_phase:
			boss_phase = ph
			announce("PHASE %d!" % ph, Color("ff9f43"))
			world.shake(8.0)
			Audio.play("boss_roar", -3.0, 1.15)
		var speedup := 1.0 + 0.18 * float(boss_phase - 1)
		var pdefs: Array = boss_def["patterns"]
		for k in pdefs.size():
			var p: Dictionary = pdefs[k]
			if int(p.get("phase", 1)) > boss_phase:
				continue
			boss_pat[k] = float(boss_pat[k]) - delta * speedup
			if float(boss_pat[k]) <= 0.0:
				boss_pat[k] = float(p["cd"])
				_boss_pattern(p)
				if boss_state != 0:
					break
		var cdx: float = player.x - boss_x
		var cdy: float = player.y - boss_y
		var crr: float = boss_r * 0.8 + player.r
		if cdx * cdx + cdy * cdy < crr * crr:
			player.hurt(boss_dmg)
	elif boss_state == 1:
		boss_t -= delta
		if boss_t <= 0.0:
			boss_state = 2
			boss_t = 0.55
			Audio.play("pew_big", -2.0, 0.5)
	elif boss_state == 2:
		boss_x += boss_dx * delta
		boss_y += boss_dy * delta
		boss_t -= delta
		if boss_t <= 0.0:
			boss_state = 0
		var cdx2: float = player.x - boss_x
		var cdy2: float = player.y - boss_y
		var crr2: float = boss_r * 0.8 + player.r
		if cdx2 * cdx2 + cdy2 * cdy2 < crr2 * crr2:
			player.hurt(boss_dmg)
	elif boss_state == 3:
		boss_t -= delta
		boss_spr.visible = false
		(boss_spr.get_child(0) as Sprite2D).visible = false
		if boss_t <= 0.0:
			boss_x = player.x + 24.0
			boss_y = player.y + 6.0
			boss_state = 0
			boss_spr.visible = true
			(boss_spr.get_child(0) as Sprite2D).visible = true
			fx.warn(boss_x, boss_y, 140.0, 0.45, Color("ff8a8a"))
			aoe_q.append([boss_x, boss_y, 140.0, 0.45, boss_dmg, true, Color("ffb0a0")])
			world.shake(10.0)
			Audio.play("boss_slam")
	var sq := 1.0 + 0.05 * sin(boss_anim)
	boss_spr.position = Vector2(boss_x, boss_y)
	boss_spr.scale = Vector2(boss_scale * (2.0 - sq), boss_scale * sq)
	boss_spr.self_modulate = Color(2.4, 2.4, 2.4) if boss_flash > 0.0 else Color(1, 1, 1)
	if pull_t > 0.0:
		var gdx: float = boss_x - player.x
		var gdy: float = boss_y - player.y
		var gd := maxf(1.0, sqrt(gdx * gdx + gdy * gdy))
		pull_v = Vector2(gdx / gd, gdy / gd) * pull_force


func _boss_pattern(p: Dictionary) -> void:
	var t: String = str(p["t"])
	var dsc := (1.0 + 0.3 * (diff - 1.0)) * boss_pat_mult
	if t == "ring":
		var n := int(p["n"])
		var off := rng.randf() * TAU
		for k in n:
			var a := off + TAU * float(k) / float(n)
			add_bullet(boss_x, boss_y - 60.0, cos(a) * float(p["speed"]), sin(a) * float(p["speed"]), float(p["dmg"]) * dsc, 0.55, "boss_shot")
		Audio.play("boss_shot", -3.0)
	elif t == "fan":
		var n2 := int(p["n"])
		var base_a := atan2(player.y - 24.0 - (boss_y - 60.0), player.x - boss_x)
		for k in n2:
			var a2 := base_a + (float(k) - float(n2 - 1) * 0.5) * 0.22
			add_bullet(boss_x, boss_y - 60.0, cos(a2) * float(p["speed"]), sin(a2) * float(p["speed"]), float(p["dmg"]) * dsc, 0.55, "snowball")
		Audio.play("boss_shot", -3.0, 1.1)
	elif t == "summon":
		var n3 := int(p["n"])
		for k in n3:
			if ecount >= MAXE - 4:
				break
			var a3 := TAU * float(k) / float(n3) + rng.randf() * 0.6
			spawn_enemy(str(p["enemy"]), boss_x + cos(a3) * (boss_r + 46.0), boss_y + sin(a3) * (boss_r + 46.0), false)
		Audio.play("summon", -3.0)
		fx.ring(boss_x, boss_y - 40.0, boss_r + 60.0, Color("c8a0ff"), 0.4)
	elif t == "charge":
		boss_state = 1
		boss_t = 0.5
		var dx2: float = player.x - boss_x
		var dy2: float = player.y - boss_y
		var d2 := maxf(1.0, sqrt(dx2 * dx2 + dy2 * dy2))
		boss_dx = dx2 / d2 * float(p["speed"])
		boss_dy = dy2 / d2 * float(p["speed"])
		fx.warn(player.x, player.y, 84.0, 0.5, Color("ff8a8a"))
		Audio.play("horde_warn", -7.0, 1.4)
	elif t == "slam":
		var r := float(p["r"])
		fx.warn(player.x, player.y, r, 0.72, Color("ff8a8a"))
		aoe_q.append([player.x, player.y, r, 0.72, float(p["dmg"]) * dsc, true, Color("ffb0a0")])
		Audio.play("boss_roar", -8.0, 1.6)
	elif t == "rain":
		var n4 := int(p["n"])
		for k in n4:
			var rx: float = player.x + rng.randf_range(-230.0, 230.0)
			var ry: float = player.y + rng.randf_range(-230.0, 230.0)
			fx.warn(rx, ry, float(p["r"]), 0.95, Color("ff8a8a"))
			aoe_q.append([rx, ry, float(p["r"]), 0.95, float(p["dmg"]) * dsc, true, Color("ffb0a0")])
		Audio.play("boss_shot", -8.0, 0.7)
	elif t == "gust":
		pull_t = float(p.get("dur", 1.1))
		pull_force = float(p.get("force", 200.0))
		fx.ring(boss_x, boss_y - 40.0, 360.0, Color("bff3ff"), 0.4)
		fx.warn(player.x, player.y, 90.0, 0.45, Color("bff3ff"))
		announce("GALE PULL!", Color("bff3ff"))
		Audio.play("horde_warn", -6.0, 1.1)
	elif t == "burrow":
		boss_state = 3
		boss_t = 1.1
		fx.ring(boss_x, boss_y, 130.0, Color("ffe0a0"), 0.4)
		fx.burst(boss_x, boss_y - 30.0, Color("ffe0a0"), 12, 240.0, 0.4)
		Audio.play("summon", -2.0, 0.7)

func hit_boss(dmg: float, crit: bool = false, slow: float = 0.0, slow_t: float = 0.0, knock: float = 0.0, wid: int = -1) -> void:
	if not boss_on or boss_state == 3:
		return
	if bool(Save.cheat("one_hit", false)):
		dmg = maxf(dmg, 220.0)
	if wid >= 0 and wid < player.weapons.size():
		var wkey: String = str(player.weapons[wid]["id"])
		wdmg[wkey] = float(wdmg.get(wkey, 0.0)) + dmg
	boss_hp -= dmg
	boss_flash = 0.1
	if bool(Save.setting("damage_numbers", true)):
		fx.num(boss_x + rng.randf_range(-30.0, 30.0), boss_y - 190.0, dmg, crit, 0)
	if boss_hp <= 0.0:
		_boss_die()

func _boss_die() -> void:
	boss_on = false
	pull_t = 0.0
	pull_v = Vector2.ZERO
	boss_spr.visible = false
	(boss_spr.get_child(0) as Sprite2D).visible = false
	var fin := boss_is_final and not overdrive and not blitz and (not rush or rush_i >= rush_n - 1)
	var big: bool = fin or overdrive or rush or blitz
	var fs := 1.0 if big else 0.7
	fx.burst(boss_x, boss_y - 90.0, Color("ffe066"), int(24.0 * fs), 420.0, 0.6, "sparkle")
	fx.burst(boss_x, boss_y - 90.0, Color("ff9fd0"), int(16.0 * fs), 320.0, 0.5)
	fx.ring(boss_x, boss_y - 40.0, 440.0 * fs, Color("fff6c9"), 0.6)
	fx.ring(boss_x, boss_y - 40.0, 280.0 * fs, Color("ffd23f"), 0.45)
	world.shake(20.0 if big else 12.0)
	hud.boss_changed()
	kills += 1
	var loot_mul := 1.0 if big else 0.5
	var coin_total := float(boss_def["coins"]) * (0.8 + 0.4 * diff) * loot_mul
	var bags := 12 if big else 6
	for k in bags:
		var a := TAU * float(k) / float(bags)
		add_pickup(4, boss_x + cos(a) * (60.0 + rng.randf() * 120.0), boss_y + sin(a) * (60.0 + rng.randf() * 120.0), coin_total / float(bags))
	var gem_n := 5 if big else 3
	for k in gem_n:
		add_pickup(2, boss_x + rng.randf_range(-160.0, 160.0), boss_y + rng.randf_range(-160.0, 160.0), float(boss_def["xp"]) * loot_mul / float(gem_n))
	add_pickup(5, boss_x + 44.0, boss_y, 25.0)
	add_pickup(5, boss_x - 44.0, boss_y, 25.0)
	hit_stop(0.14)
	if not fin:
		Audio.play("purchase")
		if blitz:
			blitz_i += 1
			blitz_n += 1
			diff += D.BLITZ_RAMP
			boss_delay = 2.6
		elif rush:
			rush_i += 1
			boss_delay = 1.6
		else:
			boss_delay = 2.5
		announce("OVERDRIVE BOSS DOWN!" if overdrive else "BOSS DOWN!", Color("ffd23f"))
		if not rush and not overdrive and practice == "" and not Save.selftest:
			_open_relic_pick()
		boss_splits.append(run_time)
		return
	Audio.play("stage_clear")
	var i := ecount - 1
	while i >= 0:
		fx.burst(ex[i], ey[i] - 20.0, Color("fff6c9"), 4, 160.0, 0.3)
		_remove_enemy(i)
		i -= 1
	stage_cleared = true
	clear_time = run_time
	_note_stage_clear()
	state = "cleared"
	end_timer = 2.2
	announce("STAGE CLEAR!", Color("ffd23f"))

func _note_stage_clear() -> void:
	if rush or practice != "" or sandbox or odyssey >= 0:
		return
	var pb: Dictionary = Save.stage_best(str(stage["id"]))
	rec_time = (not bool(pb.get("cleared", false))) or float(pb.get("best_time", 0.0)) <= 0.0 or clear_time < float(pb.get("best_time", 0.0))
	Save.mark_stage_cleared(str(stage["id"]), clear_time)
	if medal_tier > 0:
		medal_reward = Save.record_medal(str(stage["id"]), medal_tier)

func _open_relic_pick() -> void:
	var pool := []
	for rid in D.RELIC_ORDER:
		if not relics_taken.has(rid):
			pool.append(rid)
	if pool.is_empty():
		return
	var opts := []
	var ids := []
	for k in 3:
		if pool.is_empty():
			break
		var ri: int = rng.randi_range(0, pool.size() - 1)
		var rid: String = str(pool[ri])
		pool.remove_at(ri)
		ids.append(rid)
		var rd: Dictionary = D.RELICS[rid]
		opts.append({"title": str(rd["name"]), "desc": str(rd["desc"]), "icon": str(rd["icon"]), "color": Color("ffd23f"), "label": "TAKE"})
	var gt := -1
	if rng.randf() < 0.30 + Save.talent_sum("greater"):
		gt = rng.randi_range(0, ids.size() - 1)
		var gd: Dictionary = D.RELICS[str(ids[gt])]
		opts[gt] = {"title": "GREATER " + str(gd["name"]), "desc": "DOUBLE effect - " + str(gd["desc"]), "icon": str(gd["icon"]), "color": Color("ffb03c"), "label": "TAKE"}
	var rridx := -1
	if relic_rerolls > 0:
		rridx = opts.size()
		opts.append({"title": "Reroll relics", "desc": "Once per run - roll a fresh 1-of-3", "icon": "ui_star", "color": Color("8a9bb8"), "label": "ROLL"})
	pick_ctx = {"relics": ids, "gt": gt, "reroll_idx": rridx}
	_open_pick("relic", "CHOOSE A RELIC!", "A mini-boss fell - take one run-long blessing", opts, "SKIP")

func _apply_relic(rid: String, mult: float = 1.0) -> void:
	if not D.RELICS.has(rid) or relics_taken.has(rid):
		return
	var rd: Dictionary = D.RELICS[rid]
	relics_taken.append(rid)
	relic_rev += 1
	var rp := 1.0 + Save.talent_sum("relic_power")
	if rd.has("dmg"):
		boon_dmg *= 1.0 + (float(rd["dmg"]) - 1.0) * mult * rp
	if rd.has("spd"):
		boon_spd *= 1.0 + (float(rd["spd"]) - 1.0) * mult * rp
	if rd.has("pickup"):
		boon_pickup *= 1.0 + (float(rd["pickup"]) - 1.0) * mult * rp
	if rd.has("coin"):
		coin_boost *= 1.0 + (float(rd["coin"]) - 1.0) * mult * rp
	if rd.has("xp"):
		xp_boost *= 1.0 + (float(rd["xp"]) - 1.0) * mult * rp
	if rd.has("armor"):
		relic_armor += float(rd["armor"]) * mult * rp
	if rd.has("regen"):
		relic_regen += float(rd["regen"]) * mult * rp
	if rd.has("crit"):
		relic_crit += float(rd["crit"]) * mult * rp
	if rd.has("leech"):
		relic_leech += float(rd["leech"]) * mult * rp
	if rd.has("reroll"):
		player.rerolls = int(player.rerolls) + int(round(float(rd["reroll"]) * mult * rp))
	if rd.has("aspd"):
		relic_aspd *= 1.0 + (float(rd["aspd"]) - 1.0) * mult * rp
	player.recompute()
	announce(("GREATER RELIC: " if mult > 1.0 else "RELIC: ") + str(rd["name"]).to_upper() + "!", Color("ffb03c") if mult > 1.0 else Color("ffd23f"))
	Audio.play("purchase", -2.0)
	for sy in D.RELIC_SYNERGIES:
		if synergies_done.has(str(sy["id"])):
			continue
		if (str(sy["a"]) == rid and relics_taken.has(str(sy["b"]))) or (str(sy["b"]) == rid and relics_taken.has(str(sy["a"]))):
			synergies_done.append(str(sy["id"]))
			_apply_synergy(sy)

func _apply_synergy(sy: Dictionary) -> void:
	if sy.has("dmg"):
		boon_dmg *= float(sy["dmg"])
	if sy.has("spd"):
		boon_spd *= float(sy["spd"])
	if sy.has("pickup"):
		boon_pickup *= float(sy["pickup"])
	if sy.has("coin"):
		coin_boost *= float(sy["coin"])
	if sy.has("xp"):
		xp_boost *= float(sy["xp"])
	if sy.has("armor"):
		relic_armor += float(sy["armor"])
	if sy.has("regen"):
		relic_regen += float(sy["regen"])
	if sy.has("crit"):
		relic_crit += float(sy["crit"])
	if sy.has("leech"):
		relic_leech += float(sy["leech"])
	if sy.has("aspd"):
		relic_aspd *= float(sy["aspd"])
	player.recompute()
	announce("SYNERGY: %s!" % str(sy["name"]).to_upper(), Color("ffd23f"))
	Audio.play("evolve", -6.0)

func _build_recap() -> String:
	var names := []
	for w in player.weapons:
		names.append(str(D.WEAPONS[str(w["id"])]["name"]))
	if names.size() > 4:
		var extra: int = names.size() - 4
		names = names.slice(0, 4)
		names.append("+%d more" % extra)
	return ", ".join(names)


# ------------------------------------------------------------ level up
func _open_levelup() -> void:
	if bool(Save.setting("auto_pick", false)):
		_auto_pick_all()
		return
	choosing = true
	paused = true
	cur_choices = _build_choices()
	Audio.play("levelup")
	levelup_opened.emit(cur_choices, int(player.pending_picks), int(player.rerolls))

func _auto_pick_idx() -> int:
	var best := 0
	var best_s := -1.0
	for i in cur_choices.size():
		var ch: Dictionary = cur_choices[i]
		var s := 10.0
		match str(ch["rarity"]):
			"legendary":
				s = 60.0
			"epic":
				s = 30.0
			"rare":
				s = 20.0
		var t := str(ch["type"])
		if t == "evolve" or t == "fuse":
			s += 500.0
		elif t == "weapon_oc":
			s += 15.0
		elif t == "weapon_up":
			s += 8.0
		elif t == "passive_up":
			s += 6.0
		elif t == "heal":
			s = 5.0 if player.hp < player.max_hp * 0.5 else 1.0
		elif t == "coins":
			s = 2.0
		if s > best_s:
			best_s = s
			best = i
	return best

## Auto-pick level-ups: consume every pending pick without showing the card screen.
func _auto_pick_all() -> void:
	choosing = true
	paused = true
	var guard := 0
	while int(player.pending_picks) > 0 and guard < 200:
		guard += 1
		cur_choices = _build_choices()
		_apply_choice(cur_choices[_auto_pick_idx()])
		player.pending_picks = maxi(0, int(player.pending_picks) - 1)
		player.upgrades_taken = int(player.upgrades_taken) + 1
	choosing = false
	Audio.play("card_pick", -8.0, 1.15)
	hud.mark_dirty()
	if pick_kind == "" and not pick_queue.is_empty():
		var q: Dictionary = pick_queue.pop_front()
		pick_ctx = q["ctx"]
		_open_pick_now(str(q["kind"]), str(q["title"]), str(q["sub"]), q["opts"], str(q["skip"]))
	else:
		paused = false

func reroll() -> bool:
	if not choosing or int(player.rerolls) <= 0:
		return false
	player.rerolls = int(player.rerolls) - 1
	cur_choices = _build_choices()
	Audio.play("reroll")
	return true

func pick_choice(idx: int) -> void:
	if not choosing or idx < 0 or idx >= cur_choices.size():
		return
	var ch: Dictionary = cur_choices[idx]
	_apply_choice(ch)
	player.pending_picks = maxi(0, int(player.pending_picks) - 1)
	player.upgrades_taken = int(player.upgrades_taken) + 1
	Audio.play("card_pick")
	if int(player.pending_picks) > 0:
		cur_choices = _build_choices()
		levelup_opened.emit(cur_choices, int(player.pending_picks), int(player.rerolls))
	else:
		choosing = false
		if pick_queue.is_empty():
			paused = false
		else:
			var q: Dictionary = pick_queue.pop_front()
			pick_ctx = q["ctx"]
			_open_pick_now(str(q["kind"]), str(q["title"]), str(q["sub"]), q["opts"], str(q["skip"]))

func _apply_choice(ch: Dictionary) -> void:
	var t: String = ch["type"]
	if t == "weapon_new":
		player.add_weapon(str(ch["id"]), 1)
	elif t == "weapon_up":
		player.level_weapon(str(ch["id"]))
	elif t == "passive_new" or t == "passive_up":
		player.add_passive(str(ch["id"]))
	elif t == "evolve":
		var tier: int = int(ch.get("tier", 1))
		player.evolve_weapon(str(ch["id"]), tier)
		Audio.play("evolve")
		var wdef: Dictionary = D.WEAPONS[str(ch["id"])]
		_evolution_cutin(str(wdef["evo2_name"] if tier == 2 else wdef["evo_name"]), str(wdef.get("evo2_icon", wdef["icon"]) if tier == 2 else wdef["evo_icon"]), "MUTATED!" if tier == 2 else "EVOLVED!")
		_maybe_evolution_augment(_owned_weapon(str(ch["id"])), str(wdef["name"]))
	elif t == "fuse":
		var fd3: Dictionary = D.FUSIONS[str(ch["id"])]
		var wa2 = _owned_weapon(str(fd3["a"]))
		var wb2 = _owned_weapon(str(fd3["b"]))
		if wa2 != null and wb2 != null:
			wa2["fuse"] = str(ch["id"])
			player.weapons.erase(wb2)
			evolved_count += 1
			fusions_count += 1
			player._on_weapons_changed()
			Audio.play("fusion")
			_evolution_cutin(str(fd3["name"]), str(fd3["icon"]), "FUSED!")
			_maybe_evolution_augment(wa2, str(fd3["name"]))
	elif t == "weapon_oc":
		var ow4 = _owned_weapon(str(ch["id"]))
		if ow4 != null:
			ow4["oc"] = mini(99, int(ow4.get("oc", 0)) + 1)
			player._on_weapons_changed()
	elif t == "heal":
		player.heal(player.max_hp * 0.3)
	elif t == "coins":
		coins += 40 * int(Save.cheat("gold_mult", 1))
	hud.mark_dirty()

func _owned_weapon(id: String) -> Variant:
	for w in player.weapons:
		if w["id"] == id:
			return w
	return null

func _build_choices() -> Array:
	var out := []
	for fid in D.FUSION_ORDER:
		var fdef: Dictionary = D.FUSIONS[fid]
		var wa = _owned_weapon(str(fdef["a"]))
		var wb = _owned_weapon(str(fdef["b"]))
		if wa == null or wb == null:
			continue
		if int(wa["evo"]) != 0 and int(wb["evo"]) != 0 and not wa.has("fuse"):
			out.append({"type": "fuse", "id": fid, "name": fdef["name"], "icon": fdef["icon"], "rarity": "legendary",
				"desc": str(fdef["desc"]), "pips": 5, "pips_max": 5, "tag": "FUSION"})
			break
	for w in player.weapons:
		var def: Dictionary = D.WEAPONS[w["id"]]
		if int(w["evo"]) != 0 or int(w["lvl"]) < 5:
			continue
		var ep: String = str(def.get("evo_passive", ""))
		if ep == "" or not D.PASSIVES.has(ep):
			continue
		if int(player.passives.get(ep, 0)) >= int(D.PASSIVES[ep]["max"]):
			out.append({"type": "evolve", "id": w["id"], "tier": 1, "name": def["evo_name"], "icon": def["evo_icon"], "rarity": "legendary",
				"desc": def["evo_desc"], "pips": 5, "pips_max": 5, "tag": "EVOLVE"})
			break
		var ep2: String = str(def.get("evo2_passive", ""))
		if ep2 != "" and D.PASSIVES.has(ep2) and int(player.passives.get(ep2, 0)) >= int(D.PASSIVES[ep2]["max"]):
			out.append({"type": "evolve", "id": w["id"], "tier": 2, "name": def["evo2_name"], "icon": def["evo2_icon"], "rarity": "legendary",
				"desc": def["evo2_desc"], "pips": 5, "pips_max": 5, "tag": "MUTATE"})
			break
	var cands := []
	var wcount: int = player.weapons.size()
	var wcap: int = D.MAX_WEAPONS + (1 if Save.has_perk("slots") else 0)
	var pcount: int = player.passives.size()
	for id in weapon_pool:
		var owned = _owned_weapon(id)
		if owned == null:
			if wcount < wcap and not banished_ids.has(id):
				cands.append({"w": 30.0, "type": "weapon_new", "id": id})
	for w2 in player.weapons:
		if not bool(w2["evo"]) and int(w2["lvl"]) < 5:
			cands.append({"w": 24.0, "type": "weapon_up", "id": w2["id"]})
		elif bool(w2["evo"]) and int(w2.get("oc", 0)) < 99:
			cands.append({"w": 20.0, "type": "weapon_oc", "id": w2["id"]})
	for id in D.PASSIVE_ORDER:
		var lv := int(player.passives.get(id, 0))
		if lv == 0:
			if pcount < D.MAX_PASSIVES and not banished_ids.has(id):
				cands.append({"w": 22.0, "type": "passive_new", "id": id})
		elif lv < int(D.PASSIVES[id]["max"]):
			cands.append({"w": 20.0, "type": "passive_up", "id": id})
	while out.size() < 3 and not cands.is_empty():
		var total := 0.0
		for c in cands:
			total += float(c["w"])
		var r := rng.randf() * total
		var sel := 0
		for k in cands.size():
			r -= float(cands[k]["w"])
			if r <= 0.0:
				sel = k
				break
		var c2: Dictionary = cands[sel]
		cands.remove_at(sel)
		out.append(_make_card(c2))
	var fb := 0
	while out.size() < 3:
		if fb % 2 == 0 and player.hp < player.max_hp * 0.85:
			out.append({"type": "heal", "id": "", "name": "Snack Break", "icon": "ui_heart", "rarity": "common", "desc": "Heal 30% of max HP", "pips": 0, "pips_max": 0, "tag": "HEAL"})
		else:
			out.append({"type": "coins", "id": "", "name": "Tip Jar", "icon": "p_purse", "rarity": "rare", "desc": "+40 coins", "pips": 0, "pips_max": 0, "tag": "LOOT"})
		fb += 1
	return out

func _make_card(c: Dictionary) -> Dictionary:
	var t: String = c["type"]
	var id: String = c["id"]
	if t == "weapon_new":
		var def: Dictionary = D.WEAPONS[id]
		var h1 := _evo_hint(def)
		return {"type": t, "id": id, "name": def["name"], "icon": def["icon"], "rarity": "rare", "desc": str(def["desc"]) + (("\n" + h1) if h1 != "" else ""), "pips": 1, "pips_max": 5, "tag": "NEW WEAPON"}
	if t == "weapon_up":
		var def2: Dictionary = D.WEAPONS[id]
		var ow = _owned_weapon(id)
		var nl := int(ow["lvl"]) + 1
		var h2 := _evo_hint(def2)
		return {"type": t, "id": id, "name": def2["name"], "icon": def2["icon"], "rarity": "epic" if nl >= 5 else "common",
			"desc": ("Lv %d to %d: %s" % [int(ow["lvl"]), nl, def2["up"]]) + (("\n" + h2) if h2 != "" else ""), "pips": nl, "pips_max": 5, "tag": "UPGRADE"}
	if t == "weapon_oc":
		var def3: Dictionary = D.WEAPONS[id]
		var ow3 = _owned_weapon(id)
		var cur_oc := int(ow3.get("oc", 0)) if ow3 != null else 0
		var oc_icon: String = str(def3["icon"])
		if ow3 != null and ow3.has("fuse"):
			oc_icon = str(D.FUSIONS[ow3["fuse"]]["icon"])
		elif ow3 != null and int(ow3["evo"]) == 1:
			oc_icon = str(def3.get("evo_icon", def3["icon"]))
		elif ow3 != null and int(ow3["evo"]) == 2:
			oc_icon = str(def3.get("evo2_icon", def3["icon"]))
		return {"type": t, "id": id, "name": def3["name"], "icon": oc_icon, "rarity": "epic",
			"desc": "OVERCHARGE: +8%% damage for this weapon (now +%d%%). Keeps going forever!" % (8 * (cur_oc + 1)),
			"pips": 5, "pips_max": 5, "tag": "OVERCHARGE"}
	var pdef: Dictionary = D.PASSIVES[id]
	var cur := int(player.passives.get(id, 0))
	var newl := cur + 1
	if t == "passive_new":
		return {"type": t, "id": id, "name": pdef["name"], "icon": pdef["icon"], "rarity": "rare" if newl >= 5 else "common",
			"desc": "Lv %d: %s" % [newl, pdef["text"]], "pips": newl, "pips_max": 5, "tag": "NEW PASSIVE"}
	return {"type": t, "id": id, "name": pdef["name"], "icon": pdef["icon"], "rarity": "epic" if newl >= 5 else "common",
		"desc": "Lv %d to %d: %s" % [cur, newl, pdef["text"]], "pips": newl, "pips_max": 5, "tag": "UPGRADE"}


# ------------------------------------------------------------ revive / end
func on_player_down() -> void:
	if state != "play":
		return
	if int(player.revives) > 0:
		state = "dead"
		paused = true
		Audio.play("die")
		world.shake(14.0)
		fx.burst(player.x, player.y - 30.0, Color("ff5f6f"), 16, 260.0, 0.4)
		revive_offered.emit(int(player.revives))
	else:
		_finish(false)

func do_revive() -> void:
	if state != "dead":
		return
	player.revives = int(player.revives) - 1
	player.alive = true
	player.hp = player.max_hp * 0.5
	player.invuln = 3.0
	state = "play"
	paused = false
	Audio.play("revive")
	fx.ring(player.x, player.y, 360.0, Color("7fe066"), 0.5)
	fx.ring(player.x, player.y, 240.0, Color("ffffff"), 0.4)
	world.shake(10.0)
	var i := ecount - 1
	while i >= 0:
		damage_enemy(i, 200.0 * diff, false, 0.0, player.x, player.y, 200.0, 0.0, 0.0, false)
		i -= 1
	announce("BACK IN ACTION!", Color("7fe066"))

func give_up() -> void:
	if state != "dead":
		return
	_finish(false)

## Odyssey: restore the carried build (weapons with level + evolution tier, passives, relics).
func _apply_carry() -> void:
	var cw: Array = carry.get("weapons", [])
	for entry in cw:
		if typeof(entry) != TYPE_ARRAY or entry.size() < 2:
			continue
		var wid: String = str(entry[0])
		if not D.WEAPONS.has(wid):
			continue
		var wlvl: int = clampi(int(entry[1]), 1, 5)
		var wevo: int = clampi(int(entry[2]) if entry.size() > 2 else 0, 0, 2)
		var w = null
		for ww in player.weapons:
			if ww["id"] == wid:
				w = ww
		if w == null:
			if not player.add_weapon(wid, wlvl):
				continue
			for ww2 in player.weapons:
				if ww2["id"] == wid:
					w = ww2
		if w == null:
			continue
		w["lvl"] = maxi(int(w["lvl"]), wlvl)
		if wevo > 0:
			w["evo"] = maxi(int(w["evo"]), wevo)
	var cp: Dictionary = carry.get("passives", {})
	for pid in cp:
		var ps: String = str(pid)
		if D.PASSIVES.has(ps):
			player.passives[ps] = clampi(int(cp[pid]), 1, int(D.PASSIVES[ps]["max"]))
	player.recompute()
	player._on_weapons_changed()
	for rid in carry.get("relics", []):
		_apply_relic(str(rid))

## Odyssey: snapshot the current build to carry into the next leg.
func _carry_snapshot() -> Dictionary:
	var ws := []
	for w in player.weapons:
		ws.append([str(w["id"]), int(w["lvl"]), int(w["evo"])])
	var ps := {}
	for pid in player.passives:
		ps[str(pid)] = int(player.passives[pid])
	return {"starter": str(player.start_weapon), "weapons": ws, "passives": ps, "relics": relics_taken.duplicate()}

func _finish(win: bool) -> void:
	if state == "done":
		return
	state = "done"
	paused = false
	pull_v = Vector2.ZERO
	pull_t = 0.0
	if stage_cleared:
		win = true
	var mult: float = player.gold_mult * float(Save.cheat("gold_mult", 1)) * coin_boost * D.COIN_RATE
	var od_bonus := int(round(od_time * D.OVERDRIVE_COIN_RATE * mult))
	var rush_bonus := 0
	if rush and win:
		rush_bonus = int(round(float(D.RUSH_TIERS[rush_tier]["reward"]) * mult))
	var bonus := int(round((float(kills) * 0.1 + 20.0 + 20.0 * float(stage_idx) + (50.0 if win else 0.0)) * mult)) + od_bonus + rush_bonus
	var total := coins + bonus
	if practice != "" or sandbox:
		bonus = 0
		od_bonus = 0
		total = coins
	var rs := {
		"win": win, "stage": stage["id"], "hero": hero["id"], "time": run_time, "kills": kills,
		"level": player.level, "elites": elites_killed, "coins_run": coins, "coins_bonus": bonus,
		"coins_total": total, "gems": gems_collected, "weapons": player.weapons.size(), "upgrades": player.upgrades_taken,
		"bombs": bombs_used, "evolved_count": evolved_count, "chaos": chaos,
		"od_time": od_time, "od_bonus": od_bonus, "clear_time": clear_time,
		"rush": rush, "rush_bonus": rush_bonus, "rush_tier": rush_tier, "medal_tier": medal_tier, "medal_reward": medal_reward,
		"rush_tier_id": str(D.RUSH_TIERS[rush_tier]["id"]) if rush else "", "rush_tier_name": str(D.RUSH_TIERS[rush_tier]["name"]) if rush else "",
		"mutators": mut_list, "wkills": wkills, "wdmg": wdmg.duplicate(),
		"asc": asc, "seed": seed_str, "boon": boon_picked,
		"practice": practice != "" or sandbox, "pet": Save.pet_selected(),
		"sandbox": sandbox, "unlocked_stage": Save.take_pending_unlock(),
		"fusions": fusions_count, "pacts": curses_taken.size(),
		"new_record_time": rec_time, "pb_time": pb_time, "start_weapon": player.start_weapon,
		"rumble": rumble, "relics": relics_taken.size(), "build": _build_recap(),
		"blitz": blitz, "blitz_kills": blitz_n, "relic_rush": relic_rush, "daily": daily, "daily_mod": str(daily_mod.get("id", "")),
		"odyssey": odyssey,
		"ng": ng, "speed_mode": speed_mode, "splits": boss_splits.duplicate(),
		"synergies": synergies_done.size(), "weekly_event": str(weekly_event.get("id", "")),
	}
	if odyssey >= 0 and win:
		rs["carry_out"] = _carry_snapshot()
	if win and not rush and not endless and practice == "" and str(stage["id"]) == "sugar_spire":
		rs["ending"] = true
	if daily and win:
		rs["daily_claimed"] = Save.claim_daily_challenge()
		rs["daily_reward"] = D.DAILY_CHALLENGE_REWARD
	if weekly and win:
		rs["weekly_claimed"] = Save.claim_weekly_challenge()
		rs["weekly_reward"] = D.WEEKLY_REWARD
	if endless:
		rs["endless_score"] = kills
		rs["endless_best"] = Save.record_endless(kills)
	if daily_plus and win:
		rs["plus_claimed"] = Save.claim_daily_gauntlet()
	if trial != "" and win:
		rs["trial_done"] = Save.complete_trial(trial)
	if win and not rush and asc > 0 and practice == "" and not sandbox:
		rs["asc_reward"] = Save.record_asc(str(stage["id"]), asc)
	if win and practice == "" and not sandbox:
		rs["item_drop"] = Save.roll_item()
	Save.add_coins(total)
	rs["new_achievements"] = Save.flush_run(rs)
	Save.save_now()
	results_ready.emit(rs)

# ------------------------------------------------------------ cheats & debug hooks
func cheat_action(action: String) -> void:
	if action == "levels":
		player.pending_picks = int(player.pending_picks) + 10
	elif action == "heal":
		player.hp = player.max_hp
		player.alive = true
	elif action == "boss":
		if not boss_on and not boss_roster.is_empty():
			boss_index = boss_roster.size() - 1
			boss_delay = 0.0
			spawn_boss()
	elif action == "clear_wave":
		var i := ecount - 1
		while i >= 0:
			fx.burst(ex[i], ey[i] - 18.0, Color("c8c8d8"), 4, 140.0, 0.28)
			_remove_enemy(i)
			i -= 1
	elif action == "kill_all":
		var i2 := ecount - 1
		while i2 >= 0:
			damage_enemy(i2, ehp[i2] + 1.0, false, 0.0, player.x, player.y, 0.0, 0.0, 0.0, false)
			i2 -= 1
	elif action == "complete":
		if state == "play" or state == "cleared":
			if boss_on:
				boss_on = false
				boss_spr.visible = false
				(boss_spr.get_child(0) as Sprite2D).visible = false
				hud.boss_changed()
			stage_cleared = true
			clear_time = run_time
			_note_stage_clear()
			announce("STAGE CLEAR!", Color("ffd23f"))
			_finish(true)

func grant(kind: String, id: String) -> bool:
	if kind == "w":
		var ow = _owned_weapon(id)
		if ow == null:
			return player.add_weapon(id, 1)
		if bool(ow["evo"]):
			return false
		if int(ow["lvl"]) < 5:
			ow["lvl"] = int(ow["lvl"]) + 1
		else:
			player.evolve_weapon(id)
		player._on_weapons_changed()
		return true
	return player.add_passive(id)

func debug_spawn(type_id: String, dx: float, dy: float, elite: bool = false) -> int:
	return spawn_enemy(type_id, player.x + dx, player.y + dy, elite)

func debug_hurt_player(dmg: float) -> void:
	player.bubble = false
	player.invuln = 0.0
	player.hurt(dmg)

func debug_damage_boss(dmg: float) -> void:
	if boss_on:
		boss_hp -= dmg
		if boss_hp <= 0.0:
			_boss_die()

func debug_reset_weapons(id: String, evolved = false) -> void:
	player.weapons.clear()
	player.weapons.append({"id": id, "lvl": 5, "evo": int(evolved), "t": 0.05, "wave_t": 0.0, "mods": {}})
	player._on_weapons_changed()

func debug_set_time(t: float) -> void:
	run_time = t
