extends RefCounted
## Horde!.io - all content tables (pure data + tiny helpers).

const VERSION := "0.40.0"
const NG_DIFF := 1.8
const NG_COINS := 1.5
static var MOD_ENEMY_MIX: Array = []
static var MOD_BOSS_MIX: Array = []
static var MOD_WEAPON_POOL: Array = []
static var TRINKET_MODS: Dictionary = {}
## Global coin income multiplier: tuned so a full clear takes ~20h instead of ~70h.
const COIN_RATE := 2.5
const INK := Color("2b2140")
const WHITE := Color("ffffff")
const YELLOW := Color("ffd23f")
const PINK := Color("ff6fae")
const ORANGE := Color("ff9f43")
const PURPLE := Color("9b5de5")
const TEAL := Color("2ec4b6")
const SKY := Color("4fc3f7")
const GREEN := Color("4caf50")
const GREEN_L := Color("7ed957")
const RED := Color("ff5f6f")
const CREAM := Color("fff6e0")
const GREY := Color("8a9bb8")

const MAX_WEAPONS := 6
const MAX_PASSIVES := 6
const PICKUP_BASE := 90.0
const RUN_ENRAGE_T := 780.0
const REVIVE_SECONDS := 5.0
const TRAIN_MAX := 10
const TRAIN_STEP := 0.02
const DAILY_CHALLENGE_REWARD := 400
const CHAOS_DIFF := 1.5
const CHAOS_COINS := 1.5
const CHAOS_XP := 1.3
const OVERDRIVE_STEP := 1500
const OVERDRIVE_RAMP := 0.25
const OVERDRIVE_RAMP2 := 0.12
const OVERDRIVE_COIN_RATE := 1.2

static func train_cost(lvl: int) -> int:
    return int(round(200.0 * pow(1.45, float(lvl)) / 10.0)) * 10

const MEDAL_DIFF := [1.25, 1.6, 2.0]
const MEDAL_REWARD := [300, 700, 1500]
const MEDAL_NAMES := ["Bronze", "Silver", "Gold"]
const MEDAL_COLORS := [Color("cd7f32"), Color("c0c8d8"), Color("ffd23f")]
const RUSH_N := 8
const RUSH_DIFF := 2.2
const RUSH_REWARD := 1000
## Modes pack (v0.38): Boss Blitz + Relic Rush.
const BLITZ_DIFF := 1.15
const BLITZ_RAMP := 0.10
const BLITZ_HP := 0.14
const BLITZ_DMG := 0.08
const BLITZ_PAY := 70
const RELIC_RUSH_N := 2
const RELIC_RUSH_COINS := 1.25
## Odyssey (v0.39): one checkpointed run through every biome, carrying the build leg to leg.
const ODYSSEY_BIOMES := ["grass", "street", "sand", "snow", "lava", "marsh", "toy", "sky", "castle", "candy", "moon", "crystal"]
const ODYSSEY_PAY := 180
const ODYSSEY_PAY_STEP := 60
const ODYSSEY_CLEAR_PAY := 3000

## Sugarpocalypse Talent Tree (v0.40): Rebirth tokens spent on 4 branches (req = previous tier in the branch).
const TALENT_BRANCHES := ["might", "fortune", "relics", "spirit"]
const TALENT_BRANCH_INFO := {
    "might": {"name": "MIGHT", "tag": "weapons & damage", "color": Color("ff5f6f"), "icon": "w_spire"},
    "fortune": {"name": "FORTUNE", "tag": "coins & XP", "color": Color("ffd23f"), "icon": "p_purse"},
    "relics": {"name": "RELICS", "tag": "relic luck", "color": Color("9b5de5"), "icon": "relic:crit_lens"},
    "spirit": {"name": "SPIRIT", "tag": "heroes & pets", "color": Color("2ec4b6"), "icon": "nav_hero"},
}
const TALENT_ORDER := ["t_might1", "t_might2", "t_might3", "t_might4", "t_fortune1", "t_fortune2", "t_fortune3", "t_fortune4",
    "t_relic1", "t_relic2", "t_relic3", "t_relic4", "t_spirit1", "t_spirit2", "t_spirit3", "t_spirit4"]
const TALENTS := {
    "t_might1": {"name": "Sharpened Fangs", "desc": "+5% damage", "branch": "might", "tier": 0, "cost": 1, "req": "", "icon": "p_muscle", "dmg": 0.05},
    "t_might2": {"name": "Fresh Start", "desc": "Your starter weapon begins at Lv 2", "branch": "might", "tier": 1, "cost": 1, "req": "t_might1", "icon": "w_gumdrop", "starter_lvl": 1.0},
    "t_might3": {"name": "Quick Hands", "desc": "+6% attack speed", "branch": "might", "tier": 2, "cost": 2, "req": "t_might2", "icon": "p_trigger", "aspd": 0.06},
    "t_might4": {"name": "Slayer's Oath", "desc": "+10% damage", "branch": "might", "tier": 3, "cost": 2, "req": "t_might3", "icon": "w_spire", "dmg": 0.10},
    "t_fortune1": {"name": "Lucky Coin", "desc": "+8% coins", "branch": "fortune", "tier": 0, "cost": 1, "req": "", "icon": "p_purse", "gold": 0.08},
    "t_fortune2": {"name": "Scholar's Note", "desc": "+8% XP from gems", "branch": "fortune", "tier": 1, "cost": 1, "req": "t_fortune1", "icon": "p_brain", "xp": 0.08},
    "t_fortune3": {"name": "Merchant's Eye", "desc": "+10% coins", "branch": "fortune", "tier": 2, "cost": 2, "req": "t_fortune2", "icon": "p_clover", "gold": 0.10},
    "t_fortune4": {"name": "King's Ransom", "desc": "+15% coins, +5% XP", "branch": "fortune", "tier": 3, "cost": 2, "req": "t_fortune3", "icon": "ui_star", "gold": 0.15, "xp": 0.05},
    "t_relic1": {"name": "Lucky Charm", "desc": "Start every run with 1 random relic", "branch": "relics", "tier": 0, "cost": 2, "req": "", "icon": "relic:taffy_core", "start_relics": 1.0},
    "t_relic2": {"name": "Second Opinion", "desc": "+1 relic reroll per run", "branch": "relics", "tier": 1, "cost": 1, "req": "t_relic1", "icon": "ui_star", "relic_rerolls": 1.0},
    "t_relic3": {"name": "Greater Fortune", "desc": "Greater relic chance +15%", "branch": "relics", "tier": 2, "cost": 2, "req": "t_relic2", "icon": "relic:golden_spoon", "greater": 0.15},
    "t_relic4": {"name": "Relic Mastery", "desc": "Relics are 20% stronger", "branch": "relics", "tier": 3, "cost": 2, "req": "t_relic3", "icon": "relic:crit_lens", "relic_power": 0.20},
    "t_spirit1": {"name": "Second Wind", "desc": "+1 level-up reroll every run", "branch": "spirit", "tier": 0, "cost": 1, "req": "", "icon": "p_clover", "rerolls": 1.0},
    "t_spirit2": {"name": "Thick Hide", "desc": "+10% max HP", "branch": "spirit", "tier": 1, "cost": 1, "req": "t_spirit1", "icon": "p_iron", "hp": 0.10},
    "t_spirit3": {"name": "Fleet Feet", "desc": "+6% move speed, +10% pickup range", "branch": "spirit", "tier": 2, "cost": 2, "req": "t_spirit2", "icon": "p_boots", "speed": 0.06, "pickup": 0.10},
    "t_spirit4": {"name": "Best Friend", "desc": "Your pet counts as 1 level higher", "branch": "spirit", "tier": 3, "cost": 2, "req": "t_spirit3", "icon": "ui_heart", "pet_lvl": 1.0},
}
## Boss Rush tiers (v0.36): more bosses / harder / mutators / bigger payout. Index = ``rush_tier``.
const RUSH_TIERS := [
    {"id": "bronze", "name": "Bronze", "diff": 2.2, "n": 8, "reward": 1000, "muts": [], "color": Color("cd7f32"),
        "desc": "All 8 bosses back to back."},
    {"id": "silver", "name": "Silver", "diff": 2.6, "n": 8, "reward": 2500, "muts": ["fury"], "color": Color("c0c8d8"),
        "desc": "8 bosses at x2.6 with the Fury mutator (+35% enemy damage)."},
    {"id": "gold", "name": "Gold", "diff": 3.1, "n": 10, "reward": 5000, "muts": ["fury", "swarm"], "color": Color("ffd23f"),
        "desc": "All 10 bosses at x3.1 with Fury + Swarm. The real gauntlet."},
]
const MASTERY_XP := [0, 600, 1500, 3000, 5000, 8000, 12000, 18000, 26000, 36000]
const SKIN_NAMES := ["Default", "Gold", "Shadow", "Neon", "Trial"]
const SKIN_COLORS := [Color(1, 1, 1), Color(1.18, 1.06, 0.52), Color(0.52, 0.55, 0.95), Color(0.62, 1.18, 1.34), Color(1.3, 0.8, 1.12)]

const SANCTUM_ORDER := ["scholar", "reroll", "gold", "swift", "revive", "slots", "arsenal", "vault", "trainer"]
const SANCTUM := {
    "scholar": {"name": "Scholar", "icon": "p_brain", "cost": 1, "text": "+25% XP from gems, every run"},
    "reroll": {"name": "Lucky Die", "icon": "p_clover", "cost": 1, "text": "+1 free reroll every run"},
    "gold": {"name": "Midas Touch", "icon": "p_purse", "cost": 1, "text": "+15% coins, every run"},
    "swift": {"name": "Feather Boots", "icon": "p_boots", "cost": 1, "text": "+8% move speed, every run"},
    "revive": {"name": "Extra Life", "icon": "ui_heart", "cost": 2, "text": "+1 revive every run"},
    "slots": {"name": "Deep Pockets", "icon": "nav_upgrade", "cost": 2, "text": "+1 weapon slot (7 total)"},
    "arsenal": {"name": "Arsenal", "icon": "w_gumdrop", "cost": 2, "text": "Start every run with an extra Lv 2 weapon"},
    "vault": {"name": "Trinket Vault", "icon": "t_trinket", "cost": 2, "text": "Trinkets survive Rebirth"},
    "trainer": {"name": "Drill Sergeant", "icon": "nav_chest", "cost": 2, "text": "Gear & training cost -20%"},
}

const HAZARDS := {
    "grass": {"kind": "eruption", "name": "SPRINKLER BURST!", "color": Color("7fd8ff")},
    "street": {"kind": "eruption", "name": "STEAM VENTS!", "color": Color("c8c8d8")},
    "sand": {"kind": "push", "name": "SANDSTORM!", "color": Color("f0c890")},
    "snow": {"kind": "slow", "name": "BLIZZARD!", "color": Color("bfe8ff")},
    "lava": {"kind": "eruption", "name": "GEYSERS!", "color": Color("ffb060")},
    "marsh": {"kind": "eruption", "name": "SHROOM POPS!", "color": Color("ff9fd0")},
    "toy": {"kind": "wind", "name": "WIND-UP WHIRL!", "color": Color("8fe8ff")},
    "sky": {"kind": "bolt", "name": "THUNDER TROUBLE!", "color": Color("ffe066")},
    "castle": {"kind": "bolt", "name": "HAUNT!", "color": Color("c8a0ff")},
    "candy": {"kind": "eruption", "name": "SODA POP!", "color": Color("ff9fd0")},
    "moon": {"kind": "bolt", "name": "SHOOTING STARS!", "color": Color("c8d8ff")},
    "crystal": {"kind": "eruption", "name": "CRYSTAL SPURS!", "color": Color("b8f2ff")},
}

# ---------------------------------------------------------------- ultimates / pets / mutators / weekly
const ULT_KILLS := 45.0
const WEEKLY_REWARD := 1500
const ITEM_PULL_COST_F := 190
const ITEM_PULL10_COST_F := 1690
const ITEM_STAR_MAX := 4
const ITEM_STAR_COST := [2500, 4000, 6000, 9000]
const ITEM_SET_BONUS := {2: {"dmg": 0.05}, 4: {"hp": 0.10}, 6: {"gold": 0.15, "xp": 0.15}}
const ITEM_SET_TEXT := {2: "2 Legendary: +5% DMG", 4: "4 Legendary: +10% HP", 6: "6 Legendary: +15% coins & XP"}
const WM_KILLS := [100, 500, 2000, 8000, 25000]

static func wm_level(kills: int) -> int:
    var lv := 0
    for i in WM_KILLS.size():
        if kills >= int(WM_KILLS[i]):
            lv = i + 1
    return lv

static var PET_ORDER := ["pup", "cat", "owl", "bee", "ghost", "dragon", "turtle", "moth"]
static var PETS := {
    "pup": {"name": "Pip's Pup", "cell": "mini", "tint": Color(1.22, 0.95, 0.7), "stat": "pickup", "val": 0.08,
        "desc": "+8% pickup radius", "unlock": "Clear Clover Park", "ability": "Fetches nearby gems every 4s"},
    "cat": {"name": "Coin Cat", "cell": "mini", "tint": Color(1.3, 1.15, 0.55), "stat": "gold", "val": 0.05,
        "desc": "+5% coins", "unlock": "Clear Brick Boulevard", "ability": "Drops a bonus coin every 12s"},
    "owl": {"name": "Night Owl", "cell": "mini", "tint": Color(0.8, 0.75, 1.3), "stat": "xp", "val": 0.08,
        "desc": "+8% XP from gems", "unlock": "Earn any Gold medal", "ability": "Hurls a moon orb every 18s"},
    "bee": {"name": "Buzz Buddy", "cell": "wobble", "tint": Color(1.25, 1.2, 0.6), "stat": "aspd", "val": 0.04,
        "desc": "+4% attack speed", "unlock": "Win the Boss Rush Gauntlet", "ability": "Stings and slows a foe every 10s"},
    "ghost": {"name": "Rebirth Ghost", "cell": "wobble", "tint": Color(0.85, 0.9, 1.2), "stat": "dmg", "val": 0.05,
        "desc": "+5% damage", "unlock": "Rebirth once", "ability": "Heals you a little every 15s"},
    "dragon": {"name": "Master Dragon", "cell": "mini", "tint": Color(1.3, 0.6, 0.55), "stat": "hp", "val": 0.05,
        "desc": "+5% max HP", "unlock": "Reach hero mastery Lv 10", "ability": "Breathes fire on nearby foes every 9s"},
    "turtle": {"name": "Tiny Turtle", "cell": "mini", "tint": Color(0.7, 1.0, 0.8), "stat": "armor", "val": 1.0,
        "desc": "+1 armor", "unlock": "Clear Sugar Spire", "ability": "Pops a free shield bubble every 22s"},
    "moth": {"name": "Gem Moth", "cell": "moth", "tint": Color(0.85, 0.9, 1.25), "stat": "crit", "val": 0.03,
        "desc": "+3% crit chance", "unlock": "Clear Prism Palace", "ability": "Dusts the nearest foe, slowing it, every 11s"},
}

## In-run bounties: 2 random mini-objectives per run, paid in run coins.
const BOUNTY_TEMPLATES := [
    {"id": "kills", "text": "Pop %d enemies", "min": 60, "max": 140, "step": 20, "reward": 40},
    {"id": "coins", "text": "Bank %d coins", "min": 60, "max": 140, "step": 20, "reward": 40},
    {"id": "gems", "text": "Collect %d gems", "min": 60, "max": 120, "step": 20, "reward": 35},
    {"id": "props", "text": "Smash %d props", "min": 4, "max": 8, "step": 1, "reward": 30},
    {"id": "elites", "text": "Pop %d elites", "min": 1, "max": 2, "step": 1, "reward": 45},
]

const MUTATOR_ORDER := ["swarm", "glass", "speed", "fury"]
const MUTATORS := {
    "swarm": {"name": "Swarm", "text": "2x enemies, half HP", "coin": 0.15, "xp": 0.0},
    "glass": {"name": "Glass", "text": "You take double damage", "coin": 0.25, "xp": 0.0},
    "speed": {"name": "Speed Demons", "text": "Enemies +25% speed", "coin": 0.0, "xp": 0.25},
    "fury": {"name": "Fury", "text": "Enemies +35% damage", "coin": 0.20, "xp": 0.0},
}

const CONTRACT_TEMPLATES := [
    {"id": "kills", "icon": "ui_skull", "text": "Pop %d enemies", "min": 600, "max": 1400, "step": 100},
    {"id": "kills_weapon", "icon": "w_gumdrop", "text": "Get %d kills with %s", "min": 150, "max": 400, "step": 50},
    {"id": "clear_stage", "icon": "nav_stage", "text": "Clear %s", "need": 1},
    {"id": "gauntlet", "icon": "ui_bomb", "text": "Win the Boss Rush Gauntlet", "need": 1},
    {"id": "overdrive", "icon": "ui_clock", "text": "Survive %d seconds in Overdrive", "min": 60, "max": 180, "step": 30},
]

# ---------------------------------------------------------------- dash / ascension / boons / charms / tutorial
const DASH_TIME := 0.16
const DASH_CD := 2.4
const DASH_SPEED := 980.0

const ASC_MAX := 15
const ASC_DIFF := [1.0, 1.12, 1.22, 1.34, 1.48, 1.62, 1.78, 1.96, 2.16, 2.40, 2.66, 2.94, 3.24, 3.56, 3.90, 4.28]
const ASC_TEXT := [
    "Asc 1: enemies x1.12 difficulty, +12% coins, +6% XP",
    "Asc 2: also enemies +10% speed",
    "Asc 3: also healing -40%",
    "Asc 4: also enemies +20% damage",
    "Asc 5: also 1.3x spawn rate",
    "Asc 6: also enemies +12% HP",
    "Asc 7: also hazards fire 30% more often",
    "Asc 8: also hearts drop half as often",
    "Asc 9: also elites +30% HP and ambushes send 4 elites",
    "Asc 10: also bosses +25% HP and +15% damage",
    "Asc 11: RULE - hearts never drop",
    "Asc 12: RULE - enemies take 20% less damage",
    "Asc 13: RULE - revives are disabled",
    "Asc 14: RULE - start every run with a random blood pact",
    "Asc 15: RULE - enemies gain +1% speed every 5 seconds",
]

const BOON_ORDER := ["vigor", "swift", "fury", "magnet", "greed", "scholar", "reroll", "arsenal"]
const BOONS := {
    "vigor": {"name": "Vigor", "icon": "ui_heart", "desc": "+15% max HP"},
    "swift": {"name": "Quick Feet", "icon": "p_boots", "desc": "+10% move speed"},
    "fury": {"name": "Fury", "icon": "p_muscle", "desc": "+12% damage"},
    "magnet": {"name": "Magnet", "icon": "p_magnet", "desc": "+50% pickup radius"},
    "greed": {"name": "Greed", "icon": "p_purse", "desc": "+25% coins"},
    "scholar": {"name": "Scholar", "icon": "p_brain", "desc": "+20% XP"},
    "reroll": {"name": "Second Chance", "icon": "ui_star", "desc": "+1 level-up reroll"},
    "arsenal": {"name": "Arsenal", "icon": "w_gumdrop", "desc": "Start with an extra random weapon"},
}

const CHARM_ORDER := ["power", "rapid", "wide", "multi", "pierce"]
const CHARMS := {
    "power": {"name": "Power Core", "desc": "+12% weapon damage", "icon": "p_muscle"},
    "rapid": {"name": "Ticker", "desc": "-14% weapon cooldown", "icon": "ui_clock"},
    "wide": {"name": "Wide Lens", "desc": "+15% weapon range", "icon": "p_scope"},
    "multi": {"name": "Splitter", "desc": "+1 projectile/shot", "icon": "p_split"},
    "pierce": {"name": "Drill Bit", "desc": "+2 pierce", "icon": "p_whet"},
}

const TUTORIAL := [
    "Move with WASD / arrow keys, the left stick, or by dragging the left side of the screen.",
    "Your weapons fire automatically! Dodge enemies and grab green gems to level up and pick upgrades.",
    "Kills charge your ULTIMATE - tap the lightning button (or press Space). Shift / B dashes with brief invulnerability.",
    "Clear stages to unlock the next one. Good luck, survivor!",
]
## Desktop/PC wording of the tutorial cards (no touch instructions).
const TUTORIAL_PC := [
    "Move with WASD / arrow keys or your gamepad's left stick.",
    "Your weapons fire automatically! Dodge enemies and grab green gems to level up and pick upgrades.",
    "Kills charge your ULTIMATE - press Space (or click the lightning button). Shift / B dashes with brief invulnerability.",
    "Clear stages to unlock the next one. Good luck, survivor!",
]

# ---------------------------------------------------------------- curses / trials / shop / compendium / music
const CURSE_ORDER := ["blood", "glass", "greed", "frenzy"]
const CURSES := {
    "blood": {"name": "Blood Pact", "desc": "+25% damage for this run, but enemies move 10% faster", "icon": "ui_skull", "dmg": 1.25, "espeed": 1.10},
    "glass": {"name": "Glass Pact", "desc": "+35% damage for this run, but you lose 20% max HP", "icon": "ui_skull", "dmg": 1.35, "hp": 0.80},
    "greed": {"name": "Greed Pact", "desc": "+40% coins for this run, but enemies get 15% more HP", "icon": "p_purse", "coin": 1.40, "ehp": 1.15},
    "frenzy": {"name": "Frenzy Pact", "desc": "+22% attack speed for this run, but you take 15% more damage", "icon": "p_trigger", "aspd": 1.22, "taken": 1.15},
}
const CURSE := {"name": "Blood Pact", "desc": "+25% damage for this run, but enemies move 10% faster"}
const PET_XP_STEP := 400
const PET_MAX_LVL := 15
const SKIN_SHOP_COST := 2500
const COMP_MILESTONES := [25, 50, 75, 100]
const COMP_REWARDS := {25: {"coins": 500}, 50: {"coins": 1000}, 75: {"coins": 2000, "tokens": 1}, 100: {"coins": 5000, "tokens": 2}}
const BIOME_MUSIC := {
    "grass": [128.0, 0], "street": [132.0, -2], "sand": [118.0, 2], "snow": [122.0, 3],
    "lava": [144.0, -3], "marsh": [116.0, -4], "toy": [152.0, 5], "sky": [138.0, 4],
    "castle": [126.0, -5], "candy": [166.0, 2], "moon": [152.0, -6], "crystal": [134.0, -1],
}

# ---------------------------------------------------------------- items (equipment)
const ITEM_MAX := 100
const ITEM_PULL_COST := 150
const ITEM_PULL10_COST := 1350
const ITEM_SLOTS := ["armor", "gloves", "boots", "belt", "amulet", "ring"]
const ITEM_SLOT_NAMES := {"armor": "Armor", "gloves": "Gloves", "boots": "Boots", "belt": "Belt", "amulet": "Amulet", "ring": "Ring"}
const ITEM_RARITY_NAMES := ["COMMON", "RARE", "EPIC", "LEGENDARY"]
const ITEM_RARITY_KEYS := ["common", "rare", "epic", "legendary"]
const ITEM_RARITY_W := [8.0, 4.0, 1.8, 0.9]

const ITEM_ORDER := ["armor_1", "armor_2", "armor_3", "armor_4", "armor_5", "armor_6", "armor_7",
    "gloves_1", "gloves_2", "gloves_3", "gloves_4", "gloves_5", "gloves_6", "gloves_7",
    "boots_1", "boots_2", "boots_3", "boots_4", "boots_5", "boots_6", "boots_7",
    "belt_1", "belt_2", "belt_3", "belt_4", "belt_5", "belt_6", "belt_7",
    "amulet_1", "amulet_2", "amulet_3", "amulet_4", "amulet_5", "amulet_6", "amulet_7",
    "ring_1", "ring_2", "ring_3", "ring_4", "ring_5", "ring_6", "ring_7"]

const ITEMS := {
    "armor_1": {"name": "Patch Vest", "slot": "armor", "icon": "i_armor", "rar": 0, "stats": {"hp": 0.0012}},
    "armor_2": {"name": "Snack Bib", "slot": "armor", "icon": "i_armor", "rar": 0, "stats": {"regen": 0.0045}},
    "armor_3": {"name": "Gardener Tunic", "slot": "armor", "icon": "i_armor", "rar": 1, "stats": {"hp": 0.0016}},
    "armor_4": {"name": "Slime Shell", "slot": "armor", "icon": "i_armor", "rar": 1, "stats": {"armor": 0.02}},
    "armor_5": {"name": "Dune Poncho", "slot": "armor", "icon": "i_armor", "rar": 2, "stats": {"hp": 0.0019, "armor": 0.01}},
    "armor_6": {"name": "Frostweave Coat", "slot": "armor", "icon": "i_armor", "rar": 2, "stats": {"regen": 0.006, "armor": 0.012}},
    "armor_7": {"name": "Titan Bubbleplate", "slot": "armor", "icon": "i_armor", "rar": 3, "stats": {"hp": 0.0024, "armor": 0.02}},
    "gloves_1": {"name": "Knit Mitts", "slot": "gloves", "icon": "p_trigger", "rar": 0, "stats": {"dmg": 0.0011}},
    "gloves_2": {"name": "Gym Wraps", "slot": "gloves", "icon": "p_trigger", "rar": 0, "stats": {"aspd": 0.0012}},
    "gloves_3": {"name": "Trigger Fingers", "slot": "gloves", "icon": "p_trigger", "rar": 1, "stats": {"dmg": 0.0014}},
    "gloves_4": {"name": "Slap Gauntlets", "slot": "gloves", "icon": "p_trigger", "rar": 1, "stats": {"crit": 0.0006}},
    "gloves_5": {"name": "Comet Catchers", "slot": "gloves", "icon": "p_trigger", "rar": 2, "stats": {"dmg": 0.0017, "aspd": 0.0008}},
    "gloves_6": {"name": "Crit Claws", "slot": "gloves", "icon": "p_trigger", "rar": 2, "stats": {"crit": 0.0007, "critdmg": 0.002}},
    "gloves_7": {"name": "Master Grips", "slot": "gloves", "icon": "p_trigger", "rar": 3, "stats": {"dmg": 0.0022, "aspd": 0.0012}},
    "boots_1": {"name": "Mud Sneakers", "slot": "boots", "icon": "p_boots", "rar": 0, "stats": {"speed": 0.0011}},
    "boots_2": {"name": "Sunny Sandals", "slot": "boots", "icon": "p_boots", "rar": 0, "stats": {"pickup": 0.0016}},
    "boots_3": {"name": "Zip Soles", "slot": "boots", "icon": "p_boots", "rar": 1, "stats": {"speed": 0.0014}},
    "boots_4": {"name": "Magnet Boots", "slot": "boots", "icon": "p_boots", "rar": 1, "stats": {"pickup": 0.002, "speed": 0.0005}},
    "boots_5": {"name": "Cloud Runners", "slot": "boots", "icon": "p_boots", "rar": 2, "stats": {"speed": 0.0017, "pickup": 0.0008}},
    "boots_6": {"name": "Blizzard Treads", "slot": "boots", "icon": "p_boots", "rar": 2, "stats": {"speed": 0.0019}},
    "boots_7": {"name": "Gale Striders", "slot": "boots", "icon": "p_boots", "rar": 3, "stats": {"speed": 0.0024, "pickup": 0.0015}},
    "belt_1": {"name": "Rope Belt", "slot": "belt", "icon": "i_belt", "rar": 0, "stats": {"gold": 0.0014}},
    "belt_2": {"name": "Snack Sash", "slot": "belt", "icon": "i_belt", "rar": 0, "stats": {"xp": 0.0014}},
    "belt_3": {"name": "Coin Clip", "slot": "belt", "icon": "i_belt", "rar": 1, "stats": {"gold": 0.0018}},
    "belt_4": {"name": "Study Strap", "slot": "belt", "icon": "i_belt", "rar": 1, "stats": {"xp": 0.0018}},
    "belt_5": {"name": "Collector Belt", "slot": "belt", "icon": "i_belt", "rar": 2, "stats": {"gold": 0.0016, "xp": 0.0012}},
    "belt_6": {"name": "Treasurekeeper", "slot": "belt", "icon": "i_belt", "rar": 2, "stats": {"gold": 0.0022}},
    "belt_7": {"name": "Golden Hoop", "slot": "belt", "icon": "i_belt", "rar": 3, "stats": {"gold": 0.0026, "xp": 0.002}},
    "amulet_1": {"name": "Lucky Tooth", "slot": "amulet", "icon": "i_amulet", "rar": 0, "stats": {"regen": 0.004}},
    "amulet_2": {"name": "Berry Charm", "slot": "amulet", "icon": "i_amulet", "rar": 0, "stats": {"hp": 0.0011, "regen": 0.002}},
    "amulet_3": {"name": "Siphon Pendant", "slot": "amulet", "icon": "i_amulet", "rar": 1, "stats": {"leech": 0.0008}},
    "amulet_4": {"name": "Crit Charm", "slot": "amulet", "icon": "i_amulet", "rar": 1, "stats": {"crit": 0.0005}},
    "amulet_5": {"name": "Slime Heart", "slot": "amulet", "icon": "i_amulet", "rar": 2, "stats": {"regen": 0.006, "hp": 0.0008}},
    "amulet_6": {"name": "Vampire Fang", "slot": "amulet", "icon": "i_amulet", "rar": 2, "stats": {"leech": 0.0012}},
    "amulet_7": {"name": "Heart of the Horde", "slot": "amulet", "icon": "i_amulet", "rar": 3, "stats": {"hp": 0.002, "regen": 0.006, "leech": 0.001}},
    "ring_1": {"name": "Plastic Ring", "slot": "ring", "icon": "i_ring", "rar": 0, "stats": {"crit": 0.0004}},
    "ring_2": {"name": "School Ring", "slot": "ring", "icon": "i_ring", "rar": 0, "stats": {"xp": 0.0013}},
    "ring_3": {"name": "Sharpshooter Ring", "slot": "ring", "icon": "i_ring", "rar": 1, "stats": {"crit": 0.0006}},
    "ring_4": {"name": "Star Ring", "slot": "ring", "icon": "i_ring", "rar": 1, "stats": {"critdmg": 0.003}},
    "ring_5": {"name": "Lucky Loop", "slot": "ring", "icon": "i_ring", "rar": 2, "stats": {"crit": 0.0007, "xp": 0.001}},
    "ring_6": {"name": "Eclipse Ring", "slot": "ring", "icon": "i_ring", "rar": 2, "stats": {"critdmg": 0.004, "crit": 0.0004}},
    "ring_7": {"name": "Omega Ring", "slot": "ring", "icon": "i_ring", "rar": 3, "stats": {"crit": 0.0008, "critdmg": 0.005}},
}

static func item_stat_text(id: String, lvl: int) -> String:
    var st: Dictionary = ITEMS[id]["stats"]
    var parts := []
    for k in st:
        var v: float = float(st[k]) * float(lvl)
        match str(k):
            "hp":
                parts.append("+%.1f%% HP" % (v * 100.0))
            "dmg":
                parts.append("+%.1f%% DMG" % (v * 100.0))
            "aspd":
                parts.append("+%.1f%% atk speed" % (v * 100.0))
            "speed":
                parts.append("+%.1f%% speed" % (v * 100.0))
            "pickup":
                parts.append("+%.1f%% pickup" % (v * 100.0))
            "xp":
                parts.append("+%.1f%% XP" % (v * 100.0))
            "gold":
                parts.append("+%.1f%% coins" % (v * 100.0))
            "crit":
                parts.append("+%.1f%% crit" % (v * 100.0))
            "critdmg":
                parts.append("+%.2f crit mult" % v)
            "armor":
                parts.append("+%.1f armor" % v)
            "regen":
                parts.append("+%.2f HP/s" % v)
            "leech":
                parts.append("+%.2f HP/kill" % v)
    return " · ".join(parts)

## Named item sets: equip 2 pieces for a stat bonus, 4 pieces for a unique proc.
const ITEM_SET_ORDER := ["slime", "astro", "forge", "rookie", "street", "garden"]
const ITEM_SETS := {
    "slime": {"name": "Slime Set", "pieces": ["armor_4", "amulet_5", "ring_1", "boots_2"],
        "b2": {"hp": 0.10}, "proc": "slime_trail",
        "b2_text": "2pc: +10% HP", "proc_text": "4pc: kills sometimes leave a goo puddle (14 dps)"},
    "astro": {"name": "Astro Set", "pieces": ["gloves_5", "ring_4", "amulet_4", "belt_5"],
        "b2": {"crit": 0.04}, "proc": "starfall",
        "b2_text": "2pc: +4% crit chance", "proc_text": "4pc: a star falls on a foe every 8s (55 dmg)"},
    "forge": {"name": "Forge Set", "pieces": ["armor_7", "gloves_7", "boots_7", "belt_7"],
        "b2": {"dmg": 0.08}, "proc": "bulwark",
        "b2_text": "2pc: +8% damage", "proc_text": "4pc: take 15% less damage"},
    "rookie": {"name": "Rookie Set", "pieces": ["armor_1", "gloves_1", "boots_1", "belt_1"],
        "b2": {"pickup": 0.15}, "proc": "coin_drop",
        "b2_text": "2pc: +15% pickup range", "proc_text": "4pc: 15% of kills drop a bonus coin"},
    "street": {"name": "Street Set", "pieces": ["gloves_2", "ring_2", "belt_2", "amulet_1"],
        "b2": {"aspd": 0.05}, "proc": "free_reroll",
        "b2_text": "2pc: +5% attack speed", "proc_text": "4pc: +1 free reroll every run"},
    "garden": {"name": "Garden Set", "pieces": ["armor_2", "amulet_2", "boots_4", "gloves_4"],
        "b2": {"regen": 0.3}, "proc": "gem_nova",
        "b2_text": "2pc: +0.3 HP/s regen", "proc_text": "4pc: rainbow gems burst for 50 damage"},
}

const RARITY := {"common": Color("fffdf6"), "rare": Color("b8e2ff"), "epic": Color("dcc2ff"), "legendary": Color("ffdf85")}
const RARITY_TAG := {"common": Color("8a9bb8"), "rare": Color("3b8fe8"), "epic": Color("7a4ee0"), "legendary": Color("e08a00")}
const RARITY_NAME := {"common": "COMMON", "rare": "RARE", "epic": "EPIC", "legendary": "EVOLUTION"}

# ---------------------------------------------------------------- heroes
static var HEROES := [
    {"id": "pip", "name": "Pip", "trait_name": "Beginner's Luck", "trait": "+15% XP from gems",
        "hp": 100.0, "speed": 260.0, "dmg": 1.0, "aspd": 1.0, "crit": 0.05, "crit_mult": 2.0, "armor": 0.0, "regen": 0.0,
        "xpt": 0.15, "aura": 0.0, "weapon": "gumdrop", "cost": 0, "color": Color("ff9f43"),
        "ult": {"name": "Gumball Meteor", "mode": "burst", "dmg": 160.0, "radius": 260.0, "knock": 90.0, "desc": "AoE blast around you"},
        "bio": "Scruffy kid with a big bubble-gum blaster."},
    {"id": "bramble", "name": "Bramble", "trait_name": "Regrowth", "trait": "+0.5 HP/s regen",
        "hp": 110.0, "speed": 250.0, "dmg": 1.0, "aspd": 1.0, "crit": 0.05, "crit_mult": 2.0, "armor": 0.0, "regen": 0.5,
        "xpt": 0.0, "aura": 0.0, "weapon": "petal", "cost": 250, "color": Color("4caf50"),
        "ult": {"name": "Thorn Bloom", "mode": "burst", "dmg": 140.0, "radius": 320.0, "knock": 60.0, "heal": 0.2, "desc": "Big AoE + heals 20%"},
        "bio": "Gardener kid whose petals never stop spinning."},
    {"id": "volt", "name": "Volt", "trait_name": "Overclock", "trait": "-12% weapon cooldowns",
        "hp": 85.0, "speed": 270.0, "dmg": 0.95, "aspd": 1.12, "crit": 0.05, "crit_mult": 2.0, "armor": 0.0, "regen": 0.0,
        "xpt": 0.0, "aura": 0.0, "weapon": "zap", "cost": 900, "color": Color("2ec4b6"),
        "ult": {"name": "Thunderstorm", "mode": "chain", "dmg": 85.0, "radius": 520.0, "n": 12.0, "desc": "Chains lightning to 12 foes"},
        "bio": "Tiny robot mechanic with a zappy coil gun."},
    {"id": "mochi", "name": "Mochi", "trait_name": "Chill Aura", "trait": "Nearby foes slowed 12%",
        "hp": 90.0, "speed": 280.0, "dmg": 1.05, "aspd": 1.0, "crit": 0.08, "crit_mult": 2.0, "armor": 0.0, "regen": 0.0,
        "xpt": 0.0, "aura": 0.12, "weapon": "snowcone", "cost": 1400, "color": Color("7fd0ff"),
        "ult": {"name": "Deep Freeze", "mode": "freeze", "dmg": 60.0, "radius": 300.0, "stun": 2.6, "desc": "Freezes nearby foes for 2.6s"},
        "bio": "Cat-eared kid in a snow poncho. Brrr."},
    {"id": "boulder", "name": "Boulder", "trait_name": "Thick Skin", "trait": "Armor 2",
        "hp": 140.0, "speed": 235.0, "dmg": 1.10, "aspd": 0.90, "crit": 0.05, "crit_mult": 2.0, "armor": 2.0, "regen": 0.0,
        "xpt": 0.0, "aura": 0.0, "weapon": "quake", "cost": 2200, "color": Color("ffd23f"),
        "ult": {"name": "Mega Quake", "mode": "burst", "dmg": 220.0, "radius": 320.0, "knock": 200.0, "desc": "Huge AoE + knockback"},
        "bio": "Stocky miner kid. Swings first, asks later."},
    {"id": "nyx", "name": "Nyx", "trait_name": "Night Owl", "trait": "Crits deal x2.5 damage",
        "hp": 80.0, "speed": 275.0, "dmg": 1.15, "aspd": 1.05, "crit": 0.15, "crit_mult": 2.5, "armor": 0.0, "regen": 0.0,
        "xpt": 0.0, "aura": 0.0, "weapon": "moon", "cost": 3200, "color": Color("9b5de5"),
        "ult": {"name": "Eclipse", "mode": "burst", "dmg": 190.0, "radius": 360.0, "knock": 40.0, "desc": "Wide void burst"},
        "bio": "Hooded night owl with a crescent launcher."},
    {"id": "honey", "name": "Honey", "trait_name": "Sweet Aura", "trait": "Nearby foes slowed 15% + 0.3 HP/s regen",
        "hp": 95.0, "speed": 255.0, "dmg": 1.0, "aspd": 1.0, "crit": 0.05, "crit_mult": 2.0, "armor": 0.0, "regen": 0.3,
        "xpt": 0.0, "aura": 0.15, "weapon": "bee", "cost": 4500, "color": Color("ffd23f"),
        "ult": {"name": "Honey Rain", "mode": "freeze", "dmg": 70.0, "radius": 340.0, "stun": 2.0, "heal": 0.3, "desc": "Freezes + heals 30%"},
        "bio": "Bee-keeper kid in a golden hood. Her bees bring the honey."},
    {"id": "dizzy", "name": "Dizzy", "trait_name": "Tricky Crits", "trait": "+10% crit chance, +8% move speed",
        "hp": 90.0, "speed": 281.0, "dmg": 1.0, "aspd": 1.05, "crit": 0.15, "crit_mult": 2.0, "armor": 0.0, "regen": 0.0,
        "xpt": 0.0, "aura": 0.0, "weapon": "top", "cost": 6000, "color": Color("e8506f"),
        "ult": {"name": "Spin Cycle", "mode": "burst", "dmg": 150.0, "radius": 280.0, "knock": 120.0, "heal": 0.15, "desc": "Spin blast + heals 15%"},
        "bio": "Wired little robot kid who never stops spinning."},
    {"id": "splash", "name": "Splash", "trait_name": "Cozy Glow", "trait": "+20% XP from gems + 0.2 HP/s regen",
        "hp": 88.0, "speed": 268.0, "dmg": 1.05, "aspd": 1.0, "crit": 0.05, "crit_mult": 2.0, "armor": 0.0, "regen": 0.2,
        "xpt": 0.20, "aura": 0.0, "weapon": "jar", "cost": 8000, "color": Color("4fb4e8"),
        "ult": {"name": "Flood", "mode": "burst", "dmg": 130.0, "radius": 300.0, "knock": 160.0, "heal": 0.25, "desc": "Wave + knockback + heals 25%"},
        "bio": "Hooded rain kid with a jar full of fireflies."},
    {"id": "widget", "name": "Widget", "trait_name": "Self-Repair", "trait": "+0.6 HP/s regen", "hp": 95.0, "speed": 265.0, "dmg": 1.0, "aspd": 1.0, "crit": 0.05, "crit_mult": 2.0,
        "armor": 0.0, "regen": 0.6, "xpt": 0.0, "aura": 0.0, "weapon": "turret", "cost": 10000, "color": Color("e8b84a"),
        "ult": {"name": "Toy Soldiers", "mode": "turret", "dmg": 40.0, "radius": 0.0, "dur": 12.0, "tdmg": 55.0, "desc": "Deploys 3 turrets for 12s"},
        "bio": "Clockwork kid who builds tiny friends out of spare parts."},
    {"id": "boo", "name": "Boo", "trait_name": "Poltergeist", "trait": "Dash cooldown -40%", "hp": 85.0, "speed": 285.0, "dmg": 1.05, "aspd": 1.05, "crit": 0.10, "crit_mult": 2.0,
        "armor": 0.0, "regen": 0.0, "xpt": 0.0, "aura": 0.0, "weapon": "shuriken", "cost": 12000, "color": Color("b89fff"), "dash_cd_mul": 0.6,
        "ult": {"name": "Soul Swarm", "mode": "freeze", "dmg": 90.0, "radius": 320.0, "stun": 2.0, "heal": 0.2, "desc": "Chilly ghost burst + heals 20%"},
        "bio": "Friendly little phantom who drifts through walls (and hates being seen)."},
    {"id": "lumen", "name": "Lumen", "trait_name": "Kind Light", "trait": "+15% XP from gems + 0.3 HP/s regen", "hp": 92.0, "speed": 274.0, "dmg": 1.08, "aspd": 1.05, "crit": 0.06, "crit_mult": 2.0,
        "armor": 0.0, "regen": 0.3, "xpt": 0.15, "aura": 0.0, "weapon": "pinwheel", "cost": 14000, "color": Color("fff0a0"),
        "ult": {"name": "Sanctuary", "mode": "dome", "dmg": 30.0, "radius": 250.0, "dur": 6.0, "slow": 0.5, "desc": "A burning light-dome slows and hurts foes for 6s"},
        "bio": "A little lantern-kid who keeps the dark (and the horde) at bay."},
    {"id": "astra", "name": "Astra", "trait_name": "Gravity Well", "trait": "Nearby foes slowed 12% + 15% XP", "hp": 90.0, "speed": 270.0, "dmg": 1.05, "aspd": 1.05, "crit": 0.06, "crit_mult": 2.0,
        "armor": 0.0, "regen": 0.0, "xpt": 0.15, "aura": 0.12, "weapon": "comet", "cost": 16000, "color": Color("9fb8ff"),
        "ult": {"name": "Meteor Rain", "mode": "rain", "dmg": 70.0, "radius": 300.0, "n": 10.0, "desc": "Calls 10 meteors down around you"},
        "bio": "A star-gazing kid who pulls trouble into orbit."},
    {"id": "quartz", "name": "Quartz", "trait_name": "Refraction", "trait": "+8% crit chance, crits +25% damage", "hp": 88.0, "speed": 276.0, "dmg": 1.08, "aspd": 1.0, "crit": 0.08, "crit_mult": 2.25,
        "armor": 0.0, "regen": 0.0, "xpt": 0.0, "aura": 0.0, "weapon": "prism", "cost": 18000, "color": Color("b8f2ff"),
        "ult": {"name": "Prism Blast", "mode": "beam", "dmg": 120.0, "radius": 560.0, "desc": "Fires a piercing cross of light"},
        "bio": "A living crystal who bends light into walls of pain."},
]

static func hero(id: String) -> Dictionary:
    for h in HEROES:
        if h["id"] == id:
            return h
    return HEROES[0]

# ---------------------------------------------------------------- weapons
static var WEAPON_ORDER := ["gumdrop", "petal", "zap", "quake", "snowcone", "moon", "bee", "top", "sprinkler", "jar", "bubblepipe", "comet", "turret", "vortex", "bounce", "dart", "acorn", "boltcaster", "shuriken", "stomp", "sentry", "kite", "pinwheel", "tea", "boomer", "flail", "totem", "prism", "shard", "gem", "chime", "beacon"]

## Weapon offers per biome: each stage's level-up pool only rolls NEW weapons from its biome list
## (different stages hand out different toys). Upgrades/overcharges work for any owned weapon.
const BIOME_WEAPONS := {
    "grass": ["gumdrop", "petal", "dart", "acorn", "bubblepipe", "sentry", "pinwheel"],
    "street": ["zap", "top", "bounce", "dart", "boltcaster", "shuriken", "kite"],
    "sand": ["quake", "moon", "acorn", "stomp", "vortex", "comet"],
    "snow": ["snowcone", "petal", "jar", "boltcaster", "shuriken", "sentry", "tea"],
    "lava": ["quake", "comet", "zap", "stomp", "bounce", "moon"],
    "marsh": ["jar", "sprinkler", "bee", "acorn", "vortex", "dart", "sentry", "bubblepipe", "tea"],
    "toy": ["top", "bounce", "comet", "turret", "shuriken", "boltcaster", "stomp", "bubblepipe"],
    "sky": ["kite", "pinwheel", "tea", "comet", "dart", "bubblepipe", "sentry", "top"],
    "castle": ["moon", "vortex", "bubblepipe", "turret", "dart", "tea", "shuriken", "bee"],
    "candy": ["gumdrop", "snowcone", "top", "bounce", "comet", "pinwheel", "bubblepipe", "tea"],
    "moon": ["moon", "comet", "prism", "boomer", "flail", "totem", "vortex", "top"],
    "crystal": ["shard", "gem", "chime", "beacon", "prism", "flail", "totem", "boomer", "sentry", "vortex"],
}

static var WEAPONS := {
    "gumdrop": {"name": "Gumdrop Blaster", "icon": "w_gumdrop", "kind": "proj", "color": Color("ff6fae"),
        "desc": "Rapid gum pellets at the nearest foe.",
        "up": "+damage, extra pellets at Lv 3 & 5",
        "base": {"dmg": 12.0, "cd": 0.42, "count": 1.0, "speed": 680.0, "range": 520.0, "pierce": 0.0, "size": 0.55},
        "per": {"dmg": 3.0, "speed": 20.0},
        "mile": {3: {"count": 1.0}, 5: {"count": 1.0}},
        "evo": "bubblegum", "evo_passive": "trigger", "evo_name": "Bubblegum Barrage", "evo_icon": "w_bubblegum",
        "evo_desc": "Sticky bombs: splash damage + slow.",
        "evo_stats": {"dmg": 21.0, "cd": 0.30, "count": 3.0, "speed": 640.0, "range": 560.0, "pierce": 0.0, "size": 0.62, "splash": 70.0, "splash_pct": 0.8, "slow": 0.25, "slow_t": 1.5},
        "evo2_passive": "muscle", "evo2_name": "Gumball Gatling", "evo2_icon": "w_gumdrop",
        "evo2_desc": "A relentless stream of fast pellets.",
        "evo2_stats": {"dmg": 9.0, "cd": 0.11, "count": 1.0, "speed": 820.0, "range": 560.0, "pierce": 0.0, "size": 0.5}},
    "petal": {"name": "Petal Storm", "icon": "w_petal", "kind": "orbit", "color": Color("ff6fae"),
        "desc": "Petals spin around you, slicing foes.",
        "up": "+1 petal at Lv 2 & 4, +damage, +radius",
        "base": {"dmg": 10.0, "cd": 0.1, "count": 3.0, "radius": 106.0, "speed": 150.0, "size": 0.5},
        "per": {"dmg": 3.0, "radius": 6.0},
        "mile": {2: {"count": 1.0}, 4: {"count": 1.0}},
        "evo": "hurricane", "evo_passive": "magnet", "evo_name": "Hurricane Bloom", "evo_icon": "w_hurricane",
        "evo_desc": "Giant petals + knockback + shockwave ring.",
        "evo_stats": {"dmg": 18.0, "cd": 0.1, "count": 6.0, "radius": 140.0, "speed": 170.0, "size": 0.8, "knock": 60.0, "wave_cd": 3.0, "wave_dmg": 30.0, "wave_r": 130.0},
        "evo2_passive": "scope", "evo2_name": "Wide Orbit", "evo2_icon": "w_petal",
        "evo2_desc": "A huge, slow ring of petals.",
        "evo2_stats": {"dmg": 14.0, "cd": 0.1, "count": 5.0, "radius": 190.0, "speed": 120.0, "size": 0.5}},
    "zap": {"name": "Zap Coil", "icon": "w_zap", "kind": "chain", "color": Color("4fc3f7"),
        "desc": "Zaps the nearest foe and chains on.",
        "up": "+1 jump, -cooldown, +damage",
        "base": {"dmg": 16.0, "cd": 1.6, "count": 3.0, "range": 420.0, "jump": 180.0, "falloff": 0.7, "stun": 0.0, "size": 0.5},
        "per": {"dmg": 5.0, "cd": -0.16, "count": 1.0},
        "mile": {},
        "evo": "spire", "evo_passive": "clover", "evo_name": "Storm Spire", "evo_icon": "w_spire",
        "evo_desc": "Faster, 6 jumps, stuns foes, crits each jump.",
        "evo_stats": {"dmg": 26.0, "cd": 1.0, "count": 6.0, "range": 460.0, "jump": 210.0, "falloff": 0.8, "stun": 0.4, "size": 0.62},
        "evo2_passive": "whetstone", "evo2_name": "Chain Reaction", "evo2_icon": "w_zap",
        "evo2_desc": "Jumps never lose power and can crit.",
        "evo2_stats": {"dmg": 22.0, "cd": 0.9, "count": 5.0, "range": 460.0, "jump": 230.0, "falloff": 1.0, "stun": 0.0, "size": 0.6, "crit": 1.0}},
    "quake": {"name": "Quake Hammer", "icon": "w_quake", "kind": "slam", "color": Color("ff9f43"),
        "desc": "Slams the ground all around you.",
        "up": "+radius, +damage, -cooldown",
        "base": {"dmg": 30.0, "cd": 2.4, "count": 0.0, "range": 150.0, "knock": 80.0, "size": 0.5},
        "per": {"dmg": 9.0, "range": 14.0, "cd": -0.15},
        "mile": {},
        "evo": "tectonic", "evo_passive": "muscle", "evo_name": "Tectonic Slam", "evo_icon": "w_tectonic",
        "evo_desc": "Bigger slam that leaves burning magma cracks.",
        "evo_stats": {"dmg": 48.0, "cd": 2.2, "count": 0.0, "range": 190.0, "knock": 110.0, "size": 0.62, "crack_dps": 14.0, "crack_r": 58.0, "crack_t": 3.0, "crack_n": 3.0},
        "evo2_passive": "boots", "evo2_name": "Ground Zero", "evo2_icon": "w_quake",
        "evo2_desc": "A giant knockback slam on a fast cooldown.",
        "evo2_stats": {"dmg": 24.0, "cd": 1.4, "count": 0.0, "range": 230.0, "knock": 150.0, "size": 0.55}},

    "snowcone": {"name": "Snowcone Slinger", "icon": "w_snowcone", "kind": "lob", "color": Color("7fd0ff"),
        "desc": "Lobs shaved ice that splashes and chills.",
        "up": "+radius, +damage, -cooldown",
        "base": {"dmg": 18.0, "cd": 1.4, "count": 1.0, "range": 380.0, "size": 0.55, "radius": 80.0, "slow": 0.30, "slow_t": 2.0, "delay": 0.45, "splash_pct": 1.0},
        "per": {"dmg": 6.0, "radius": 8.0, "cd": -0.1},
        "mile": {},
        "evo": "avalanche", "evo_passive": "brain", "evo_name": "Avalanche Split", "evo_icon": "w_avalanche",
        "evo_desc": "Shatters into icy shards on impact.",
        "evo_stats": {"dmg": 30.0, "cd": 1.3, "count": 1.0, "range": 400.0, "size": 0.66, "radius": 100.0, "slow": 0.35, "slow_t": 2.2, "delay": 0.45, "splash_pct": 1.0, "shards": 4.0, "shard_dmg": 14.0, "shard_range": 180.0},
        "evo2_passive": "leech", "evo2_name": "Frost Field", "evo2_icon": "w_snowcone",
        "evo2_desc": "Huge splash that chills foes for days.",
        "evo2_stats": {"dmg": 26.0, "cd": 1.2, "count": 1.0, "range": 420.0, "size": 0.6, "radius": 130.0, "slow": 0.55, "slow_t": 3.5, "delay": 0.45, "splash_pct": 1.0}},
    "moon": {"name": "Moon Orb", "icon": "w_moon", "kind": "proj", "color": Color("9b5de5"),
        "desc": "Hurls a slow orb that pierces everything.",
        "up": "+damage, +1 orb at Lv 4, bigger",
        "base": {"dmg": 14.0, "cd": 1.8, "count": 1.0, "speed": 230.0, "range": 620.0, "pierce": 999.0, "size": 0.6, "life": 3.2},
        "per": {"dmg": 5.0, "size": 0.05},
        "mile": {4: {"count": 1.0}},
        "evo": "eclipse", "evo_passive": "split", "evo_name": "Eclipse Barrage", "evo_icon": "w_eclipse",
        "evo_desc": "Three big orbs fan out and pierce all.",
        "evo_stats": {"dmg": 22.0, "cd": 1.7, "count": 3.0, "speed": 250.0, "range": 660.0, "pierce": 999.0, "size": 0.8, "life": 3.4},
        "evo2_passive": "chunky", "evo2_name": "Big Moon", "evo2_icon": "w_moon",
        "evo2_desc": "One giant, fast orb that pierces everything.",
        "evo2_stats": {"dmg": 34.0, "cd": 1.2, "count": 1.0, "speed": 420.0, "range": 700.0, "pierce": 999.0, "size": 1.0, "life": 1.8}},
    "bee": {"name": "Bee Buddy", "icon": "w_bee", "kind": "bee", "color": Color("ffd23f"),
        "desc": "A buddy bee darts at foes and fetches gems.",
        "up": "+damage, +1 bee at Lv 4, faster darts",
        "base": {"dmg": 12.0, "cd": 1.1, "count": 1.0, "range": 420.0, "speed": 520.0, "size": 0.55, "vacuum": 140.0},
        "per": {"dmg": 4.0, "cd": -0.08},
        "mile": {4: {"count": 1.0}},
        "evo": "hive", "evo_passive": "purse", "evo_name": "Hive Queen", "evo_icon": "w_hive",
        "evo_desc": "Three bees, chaining stings, huge gem vacuum.",
        "evo_stats": {"dmg": 20.0, "cd": 0.7, "count": 3.0, "range": 460.0, "speed": 600.0, "size": 0.66, "vacuum": 260.0, "chain": 2.0},
        "evo2_passive": "split", "evo2_name": "Bee Swarm", "evo2_icon": "w_bee",
        "evo2_desc": "Three bees per volley at a furious pace.",
        "evo2_stats": {"dmg": 14.0, "cd": 0.5, "count": 3.0, "range": 440.0, "speed": 620.0, "size": 0.55, "vacuum": 160.0}},
    "top": {"name": "Spinning Top", "icon": "w_top", "kind": "boomerang", "color": Color("3b8fe8"),
        "desc": "Spins out and back, slicing everything.",
        "up": "+range, +damage, -cooldown",
        "base": {"dmg": 16.0, "cd": 1.6, "count": 1.0, "range": 300.0, "speed": 520.0, "pierce": 999.0, "size": 0.58},
        "per": {"dmg": 5.0, "range": 24.0, "cd": -0.1},
        "mile": {},
        "evo": "tornado", "evo_passive": "boots", "evo_name": "Tornado Top", "evo_icon": "w_tornado",
        "evo_desc": "Two tops that pull foes into the storm.",
        "evo_stats": {"dmg": 24.0, "cd": 1.5, "count": 2.0, "range": 360.0, "speed": 560.0, "pierce": 999.0, "size": 0.72, "pull": 70.0},
        "evo2_passive": "trigger", "evo2_name": "Razor Top", "evo2_icon": "w_top",
        "evo2_desc": "A fast, long-range saw that hits hard.",
        "evo2_stats": {"dmg": 32.0, "cd": 1.1, "count": 1.0, "range": 420.0, "speed": 640.0, "pierce": 999.0, "size": 0.66}},
    "sprinkler": {"name": "Drip Sprinkler", "icon": "w_sprinkler", "kind": "drop", "color": Color("5fc7e8"),
        "desc": "Drops puddles that soak nearby foes.",
        "up": "+dps, -cooldown, +radius",
        "base": {"dmg": 0.0, "cd": 1.2, "count": 1.0, "range": 300.0, "size": 0.55, "radius": 70.0, "dps": 8.0, "zone_t": 3.0, "delay": 0.15, "splash_pct": 0.0},
        "per": {"dps": 3.0, "cd": -0.1, "radius": 5.0},
        "mile": {},
        "evo": "geyser", "evo_passive": "hat", "evo_name": "Geyser Garden", "evo_icon": "w_geyser",
        "evo_desc": "Puddles erupt in damaging geysers.",
        "evo_stats": {"dmg": 0.0, "cd": 1.05, "count": 1.0, "range": 320.0, "size": 0.66, "radius": 86.0, "dps": 14.0, "zone_t": 3.2, "delay": 0.15, "splash_pct": 0.0, "pulse_cd": 2.0, "pulse_dmg": 25.0, "pulse_r": 110.0},
        "evo2_passive": "scope", "evo2_name": "Frost Sprinkler", "evo2_icon": "w_sprinkler",
        "evo2_desc": "Huge freezing puddles that slow foes.",
        "evo2_stats": {"dmg": 0.0, "cd": 1.0, "count": 1.0, "range": 340.0, "size": 0.58, "radius": 120.0, "dps": 12.0, "zone_t": 4.0, "delay": 0.15, "splash_pct": 0.0, "slow": 0.4, "slow_t": 1.2}},
    "jar": {"name": "Firefly Jar", "icon": "w_jar", "kind": "lob", "color": Color("ffb84f"),
        "desc": "Throws a jar of fireflies that burns.",
        "up": "+radius, +burn, -cooldown",
        "base": {"dmg": 12.0, "cd": 3.0, "count": 1.0, "range": 340.0, "size": 0.6, "radius": 110.0, "dps": 6.0, "zone_t": 3.0, "delay": 0.5, "splash_pct": 1.0, "burn_dps": 6.0, "burn_t": 3.0},
        "per": {"dmg": 4.0, "dps": 2.5, "cd": -0.2},
        "mile": {},
        "evo": "sunjar", "evo_passive": "iron", "evo_name": "Sunburst Jar", "evo_icon": "w_sunjar",
        "evo_desc": "A blazing jar with searing burn.",
        "evo_stats": {"dmg": 20.0, "cd": 2.6, "count": 1.0, "range": 360.0, "size": 0.72, "radius": 150.0, "dps": 12.0, "zone_t": 3.5, "delay": 0.5, "splash_pct": 1.0, "burn_dps": 12.0, "burn_t": 4.0},
        "evo2_passive": "nova", "evo2_name": "Bonfire Blast", "evo2_icon": "w_jar",
        "evo2_desc": "A gigantic burst of fire with a long burn.",
        "evo2_stats": {"dmg": 30.0, "cd": 2.6, "count": 1.0, "range": 360.0, "size": 0.72, "radius": 170.0, "dps": 16.0, "zone_t": 4.0, "delay": 0.5, "splash_pct": 1.0, "burn_dps": 4.0, "burn_t": 3.0}},
    "bubblepipe": {"name": "Bubble Pipe", "icon": "w_bubblepipe", "kind": "spray", "color": Color("5fc7e8"),
        "desc": "Blows a cone of fizzy bubbles at nearby foes.",
        "up": "+damage, +bubbles, pierce at Lv 3 & 5",
        "base": {"dmg": 6.0, "cd": 0.34, "count": 3.0, "range": 250.0, "speed": 520.0, "size": 0.46, "pierce": 0.0, "cone": 0.5, "life": 0.42},
        "per": {"dmg": 1.6, "count": 1.0},
        "mile": {3: {"pierce": 1.0}, 5: {"pierce": 1.0}},
        "evo": "bubblestorm", "evo_passive": "chunky", "evo_name": "Bubble Storm", "evo_icon": "w_bubblestorm",
        "evo_desc": "A wide cone of big bubbles that pierce and knock foes back.",
        "evo_stats": {"dmg": 10.0, "cd": 0.28, "count": 7.0, "range": 290.0, "speed": 560.0, "size": 0.6, "pierce": 3.0, "cone": 0.85, "life": 0.5, "knock": 40.0},
        "evo2_passive": "whetstone", "evo2_name": "Bubble Lance", "evo2_icon": "w_bubblepipe",
        "evo2_desc": "A narrow jet of bubbles that pierces everything.",
        "evo2_stats": {"dmg": 14.0, "cd": 0.22, "count": 2.0, "range": 360.0, "speed": 760.0, "size": 0.5, "pierce": 999.0, "cone": 0.06, "life": 0.46}},
    "comet": {"name": "Comet Caller", "icon": "w_comet", "kind": "meteor", "color": Color("6a5acd"),
        "desc": "Calls a comet down on a random foe.",
        "up": "+damage, +radius, -cooldown, extra comet at Lv 4",
        "base": {"dmg": 40.0, "cd": 2.4, "count": 1.0, "range": 420.0, "size": 0.66, "radius": 90.0, "delay": 0.75},
        "per": {"dmg": 12.0, "radius": 8.0, "cd": -0.2},
        "mile": {4: {"count": 1.0}},
        "evo": "starshower", "evo_passive": "whetstone", "evo_name": "Star Shower", "evo_icon": "w_starshower",
        "evo_desc": "Three comets per call with bigger blasts.",
        "evo_stats": {"dmg": 55.0, "cd": 2.2, "count": 3.0, "range": 460.0, "size": 0.8, "radius": 110.0, "delay": 0.8},
        "evo2_passive": "trigger", "evo2_name": "Meteor Shower", "evo2_icon": "w_comet",
        "evo2_desc": "Five small comets rain down every call.",
        "evo2_stats": {"dmg": 30.0, "cd": 1.6, "count": 5.0, "range": 460.0, "size": 0.6, "radius": 70.0, "delay": 0.5}},
    "turret": {"name": "Pocket Turret", "icon": "w_turret", "kind": "turret", "color": Color("8a9bb8"),
        "desc": "Deploys a little turret that shoots on its own.",
        "up": "+damage, +duration, 2nd turret at Lv 4",
        "base": {"dmg": 12.0, "cd": 6.0, "count": 1.0, "life": 7.0, "range": 380.0, "turret_cd": 0.55, "size": 0.5},
        "per": {"dmg": 4.0, "life": 0.8},
        "mile": {4: {"count": 1.0}},
        "evo": "gatling", "evo_passive": "trigger", "evo_name": "Gatling Nest", "evo_icon": "w_turret",
        "evo_desc": "Two fast-firing turrets that last longer.",
        "evo_stats": {"dmg": 18.0, "cd": 5.5, "count": 2.0, "life": 9.0, "range": 420.0, "turret_cd": 0.3, "size": 0.56},
        "evo2_passive": "scope", "evo2_name": "Sniper Post", "evo2_icon": "w_turret",
        "evo2_desc": "One long-range turret with piercing shots.",
        "evo2_stats": {"dmg": 42.0, "cd": 6.0, "count": 1.0, "life": 10.0, "range": 620.0, "turret_cd": 1.2, "size": 0.6, "pierce": 2.0}},
    "vortex": {"name": "Vortex Orb", "icon": "w_vortex", "kind": "vortex", "color": Color("6a3ae0"),
        "desc": "Opens a swirling hole that drags foes in and grinds them.",
        "up": "+dps, +radius, -cooldown",
        "base": {"dmg": 0.0, "cd": 3.4, "count": 1.0, "range": 320.0, "size": 0.6, "radius": 90.0, "dps": 10.0, "zone_t": 2.2, "delay": 0.3, "pull": 0.8},
        "per": {"dps": 4.0, "radius": 6.0, "cd": -0.25},
        "mile": {},
        "evo": "singularity", "evo_passive": "chunky", "evo_name": "Singularity", "evo_icon": "w_vortex",
        "evo_desc": "Two giant vortices with a crushing pull.",
        "evo_stats": {"dmg": 0.0, "cd": 3.0, "count": 2.0, "range": 340.0, "size": 0.72, "radius": 120.0, "dps": 18.0, "zone_t": 2.8, "delay": 0.3, "pull": 1.3},
        "evo2_passive": "hat", "evo2_name": "Pulse Well", "evo2_icon": "w_vortex",
        "evo2_desc": "Rapid small vortexes that keep foes stuck.",
        "evo2_stats": {"dmg": 0.0, "cd": 1.5, "count": 1.0, "range": 300.0, "size": 0.52, "radius": 62.0, "dps": 12.0, "zone_t": 1.2, "delay": 0.15, "pull": 0.7}},
    "bounce": {"name": "Bouncy Ball", "icon": "w_bounce", "kind": "bounce", "color": Color("5fc7e8"),
        "desc": "Throws a ball that ricochets between foes.",
        "up": "+damage, extra ball at Lv 3 & 5, bounces at Lv 3 & 5",
        "base": {"dmg": 16.0, "cd": 1.5, "count": 1.0, "speed": 560.0, "range": 520.0, "size": 0.6, "bounces": 2.0},
        "per": {"dmg": 5.0, "speed": 20.0},
        "mile": {3: {"bounces": 1.0}, 5: {"bounces": 1.0, "count": 1.0}},
        "evo": "pinball", "evo_passive": "boots", "evo_name": "Pinball Panic", "evo_icon": "w_bounce",
        "evo_desc": "Two faster balls that bounce 6 times.",
        "evo_stats": {"dmg": 26.0, "cd": 1.1, "count": 2.0, "speed": 640.0, "range": 560.0, "size": 0.7, "bounces": 6.0},
        "evo2_passive": "clover", "evo2_name": "Critter Ball", "evo2_icon": "w_bounce",
        "evo2_desc": "Always crits and bounces 6 times.",
        "evo2_stats": {"dmg": 30.0, "cd": 1.2, "count": 1.0, "speed": 600.0, "range": 560.0, "size": 0.66, "bounces": 6.0, "crit": 1.0}},
    "dart": {"name": "Dart Bow", "icon": "w_dart", "kind": "proj", "color": Color("ff9f43"),
        "desc": "Snappy piercing darts at the nearest foe.",
        "up": "+damage, +1 dart at Lv 3 & 5",
        "base": {"dmg": 15.0, "cd": 0.62, "count": 1.0, "speed": 780.0, "range": 560.0, "pierce": 2.0, "size": 0.42},
        "per": {"dmg": 4.0, "speed": 24.0},
        "mile": {3: {"count": 1.0}, 5: {"count": 1.0}},
        "evo": "arrowstorm", "evo_passive": "whetstone", "evo_name": "Arrow Storm", "evo_icon": "w_arrowstorm",
        "evo_desc": "Four darts per volley, deep pierce.",
        "evo_stats": {"dmg": 20.0, "cd": 0.5, "count": 4.0, "speed": 800.0, "range": 600.0, "pierce": 3.0, "size": 0.46},
        "evo2_passive": "split", "evo2_name": "Piercing Line", "evo2_icon": "w_arrowstorm",
        "evo2_desc": "Two heavy lances that skewer everything in line.",
        "evo2_stats": {"dmg": 34.0, "cd": 0.8, "count": 2.0, "speed": 900.0, "range": 640.0, "pierce": 6.0, "size": 0.56}},
    "acorn": {"name": "Acorn Lobber", "icon": "w_acorn", "kind": "lob", "color": Color("c98a5a"),
        "desc": "Lobs acorns that splat into sticky puddles.",
        "up": "+damage, +blast radius",
        "base": {"dmg": 22.0, "cd": 1.5, "count": 1.0, "range": 360.0, "size": 0.55, "radius": 78.0, "slow": 0.15, "slow_t": 1.2, "delay": 0.45, "splash_pct": 1.0},
        "per": {"dmg": 6.0, "radius": 8.0, "cd": -0.1},
        "mile": {},
        "evo": "oakheart", "evo_passive": "chunky", "evo_name": "Oakheart Toss", "evo_icon": "w_oak",
        "evo_desc": "Bigger, harder-hitting splats.",
        "evo_stats": {"dmg": 36.0, "cd": 1.3, "count": 1.0, "range": 380.0, "size": 0.7, "radius": 116.0, "slow": 0.3, "slow_t": 1.6, "delay": 0.45, "splash_pct": 1.0},
        "evo2_passive": "nova", "evo2_name": "Shatter Nut", "evo2_icon": "w_oak",
        "evo2_desc": "Bursts into a ring of shards on impact.",
        "evo2_stats": {"dmg": 26.0, "cd": 1.4, "count": 1.0, "range": 380.0, "size": 0.62, "radius": 90.0, "slow": 0.2, "slow_t": 1.2, "delay": 0.45, "splash_pct": 1.0, "shards": 7.0, "shard_dmg": 9.0, "shard_range": 170.0}},
    "boltcaster": {"name": "Bolt Caster", "icon": "w_boltcaster", "kind": "chain", "color": Color("4fa3f7"),
        "desc": "Zaps two nearby foes with short arcs.",
        "up": "+damage, +1 arc, faster",
        "base": {"dmg": 13.0, "cd": 1.3, "count": 2.0, "range": 360.0, "jump": 150.0, "falloff": 0.7, "stun": 0.0, "size": 0.46},
        "per": {"dmg": 4.0, "cd": -0.12, "count": 1.0},
        "mile": {},
        "evo": "stormcrown", "evo_passive": "clover", "evo_name": "Storm Crown", "evo_icon": "w_stormcrown",
        "evo_desc": "Five arcs that briefly stun.",
        "evo_stats": {"dmg": 20.0, "cd": 1.0, "count": 5.0, "range": 400.0, "jump": 190.0, "falloff": 0.8, "stun": 0.35, "size": 0.56},
        "evo2_passive": "trigger", "evo2_name": "Rapid Bolts", "evo2_icon": "w_stormcrown",
        "evo2_desc": "Ultra-fast triple bolts.",
        "evo2_stats": {"dmg": 14.0, "cd": 0.55, "count": 3.0, "range": 380.0, "jump": 170.0, "falloff": 0.85, "stun": 0.0, "size": 0.48}},
    "shuriken": {"name": "Shuriken", "icon": "w_shuriken", "kind": "boomerang", "color": Color("8a9bb8"),
        "desc": "Spins two blades out and back through foes.",
        "up": "+damage, +speed",
        "base": {"dmg": 14.0, "cd": 1.1, "count": 2.0, "range": 250.0, "speed": 620.0, "pierce": 999.0, "size": 0.44},
        "per": {"dmg": 4.5, "speed": 20.0},
        "mile": {},
        "evo": "kunai", "evo_passive": "boots", "evo_name": "Kunai Storm", "evo_icon": "w_kunai",
        "evo_desc": "Four blades that drag foes in.",
        "evo_stats": {"dmg": 18.0, "cd": 1.05, "count": 4.0, "range": 290.0, "speed": 680.0, "pierce": 999.0, "size": 0.5, "pull": 60.0},
        "evo2_passive": "whetstone", "evo2_name": "Razor Ring", "evo2_icon": "w_kunai",
        "evo2_desc": "Three heavy blades, big crits.",
        "evo2_stats": {"dmg": 30.0, "cd": 1.2, "count": 3.0, "range": 280.0, "speed": 640.0, "pierce": 999.0, "size": 0.56}},
    "stomp": {"name": "Stomp Boots", "icon": "w_stomp", "kind": "slam", "color": Color("e8a83c"),
        "desc": "Stomps the ground around you.",
        "up": "+damage, +radius, faster",
        "base": {"dmg": 26.0, "cd": 2.2, "count": 0.0, "range": 145.0, "knock": 60.0, "size": 0.5},
        "per": {"dmg": 8.0, "range": 12.0, "cd": -0.14},
        "mile": {},
        "evo": "quaker", "evo_passive": "iron", "evo_name": "Earthshaker", "evo_icon": "w_quaker",
        "evo_desc": "Cracks the ground into burning fault lines.",
        "evo_stats": {"dmg": 40.0, "cd": 2.0, "count": 0.0, "range": 185.0, "knock": 100.0, "size": 0.6, "crack_dps": 12.0, "crack_r": 54.0, "crack_t": 3.0, "crack_n": 3.0},
        "evo2_passive": "nova", "evo2_name": "Aftershock", "evo2_icon": "w_quaker",
        "evo2_desc": "Rapid quakes with a huge knockback ring.",
        "evo2_stats": {"dmg": 22.0, "cd": 1.15, "count": 0.0, "range": 210.0, "knock": 190.0, "size": 0.55}},
    "sentry": {"name": "Sentry Pod", "icon": "w_sentry", "kind": "turret", "color": Color("9fb4c8"),
        "desc": "Drops a long-lived sentry that covers you.",
        "up": "+damage, +duration, 2nd pod at Lv 4",
        "base": {"dmg": 11.0, "cd": 7.0, "count": 1.0, "life": 9.0, "range": 400.0, "turret_cd": 0.45, "size": 0.5},
        "per": {"dmg": 4.0, "life": 1.0},
        "mile": {4: {"count": 1.0}},
        "evo": "cannon", "evo_passive": "scope", "evo_name": "Cannon Pods", "evo_icon": "w_cannon",
        "evo_desc": "Long-range pods that pierce through foes.",
        "evo_stats": {"dmg": 22.0, "cd": 6.0, "count": 2.0, "life": 11.0, "range": 520.0, "turret_cd": 0.5, "size": 0.62, "pierce": 2.0},
        "evo2_passive": "trigger", "evo2_name": "Gatling Pods", "evo2_icon": "w_cannon",
        "evo2_desc": "Three rapid-fire pods.",
        "evo2_stats": {"dmg": 14.0, "cd": 5.0, "count": 3.0, "life": 10.0, "range": 420.0, "turret_cd": 0.28, "size": 0.5}},
    "kite": {"name": "Storm Kite", "icon": "w_kite", "kind": "chain", "color": Color("ffe066"),
        "desc": "A kite on a string that arcs lightning through foes.",
        "up": "+damage, +1 arc, faster",
        "base": {"dmg": 14.0, "cd": 1.5, "count": 3.0, "range": 400.0, "jump": 190.0, "falloff": 0.75, "stun": 0.0, "size": 0.5},
        "per": {"dmg": 4.5, "cd": -0.14, "count": 1.0},
        "mile": {},
        "evo": "thunderkite", "evo_passive": "clover", "evo_name": "Thunder Kite", "evo_icon": "w_kite",
        "evo_desc": "Storm arcs that stun foes and crit each jump.",
        "evo_stats": {"dmg": 22.0, "cd": 1.0, "count": 6.0, "range": 440.0, "jump": 220.0, "falloff": 0.85, "stun": 0.35, "size": 0.6},
        "evo2_passive": "scope", "evo2_name": "Sky Serpent", "evo2_icon": "w_kite",
        "evo2_desc": "Four long arcs that never lose power.",
        "evo2_stats": {"dmg": 24.0, "cd": 1.1, "count": 4.0, "range": 520.0, "jump": 260.0, "falloff": 1.0, "stun": 0.0, "size": 0.58}},
    "pinwheel": {"name": "Pinwheel", "icon": "w_pinwheel", "kind": "orbit", "color": Color("6fcf97"),
        "desc": "A pinwheel spins around you, batting foes away.",
        "up": "+1 blade at Lv 2 & 4, +damage, +radius",
        "base": {"dmg": 12.0, "cd": 0.1, "count": 2.0, "radius": 92.0, "speed": 200.0, "size": 0.52, "knock": 45.0, "cell": "top"},
        "per": {"dmg": 3.5, "radius": 6.0},
        "mile": {2: {"count": 1.0}, 4: {"count": 1.0}},
        "evo": "turbopin", "evo_passive": "trigger", "evo_name": "Turbo Pinwheel", "evo_icon": "w_pinwheel",
        "evo_desc": "Four fast blades that swat foes away.",
        "evo_stats": {"dmg": 20.0, "cd": 0.1, "count": 4.0, "radius": 118.0, "speed": 300.0, "size": 0.6, "knock": 90.0, "cell": "top"},
        "evo2_passive": "chunky", "evo2_name": "Windmill", "evo2_icon": "w_pinwheel",
        "evo2_desc": "Huge slow blades that kick up shockwaves.",
        "evo2_stats": {"dmg": 30.0, "cd": 0.1, "count": 3.0, "radius": 150.0, "speed": 140.0, "size": 0.86, "knock": 130.0, "wave_cd": 4.0, "wave_dmg": 40.0, "wave_r": 150.0, "cell": "top"}},
    "tea": {"name": "Tea Kettle", "icon": "w_tea", "kind": "drop", "color": Color("e8b46a"),
        "desc": "Splashes scalding tea puddles that burn foes.",
        "up": "+burn, -cooldown, +radius",
        "base": {"dmg": 0.0, "cd": 1.3, "count": 1.0, "range": 300.0, "size": 0.55, "radius": 74.0, "dps": 7.0, "zone_t": 3.0, "delay": 0.15, "splash_pct": 0.0, "burn_dps": 5.0, "burn_t": 2.5, "tint": Color("e8b46a")},
        "per": {"dps": 2.5, "cd": -0.1, "radius": 5.0},
        "mile": {},
        "evo": "boiling", "evo_passive": "hat", "evo_name": "Boiling Over", "evo_icon": "w_tea",
        "evo_desc": "Giant scalding pools that burn hotter.",
        "evo_stats": {"dmg": 0.0, "cd": 1.15, "count": 1.0, "range": 320.0, "size": 0.66, "radius": 100.0, "dps": 13.0, "zone_t": 3.4, "delay": 0.15, "splash_pct": 0.0, "burn_dps": 10.0, "burn_t": 3.2, "pulse_cd": 2.2, "pulse_dmg": 20.0, "pulse_r": 110.0, "tint": Color("e8b46a")},
        "evo2_passive": "scope", "evo2_name": "Tea Tempest", "evo2_icon": "w_tea",
        "evo2_desc": "Huge tea floods that scald everything.",
        "evo2_stats": {"dmg": 0.0, "cd": 1.1, "count": 1.0, "range": 340.0, "size": 0.6, "radius": 135.0, "dps": 11.0, "zone_t": 4.0, "delay": 0.15, "splash_pct": 0.0, "burn_dps": 6.0, "burn_t": 3.0, "slow": 0.25, "slow_t": 1.0, "tint": Color("e8b46a")}},
    "boomer": {"name": "Boomerang", "icon": "w_boomer", "kind": "boomerang", "color": Color("ffb03c"),
        "desc": "A heavy boomerang that sweeps out and back.",
        "up": "+damage, +range, -cooldown",
        "base": {"dmg": 20.0, "cd": 1.2, "count": 1.0, "range": 340.0, "speed": 560.0, "pierce": 999.0, "size": 0.6},
        "per": {"dmg": 6.0, "range": 26.0, "cd": -0.08},
        "mile": {3: {"count": 1.0}},
        "evo": "cyclone", "evo_passive": "boots", "evo_name": "Cyclone Return", "evo_icon": "w_whirl",
        "evo_desc": "Two boomerangs that drag foes in as they return.",
        "evo_stats": {"dmg": 30.0, "cd": 1.05, "count": 2.0, "range": 400.0, "speed": 600.0, "pierce": 999.0, "size": 0.72, "pull": 60.0},
        "evo2_passive": "trigger", "evo2_name": "Twin Boomerang", "evo2_icon": "w_boomer",
        "evo2_desc": "A fast, long-range glider that hits hard.",
        "evo2_stats": {"dmg": 38.0, "cd": 0.9, "count": 1.0, "range": 460.0, "speed": 660.0, "pierce": 999.0, "size": 0.68}},
    "flail": {"name": "Spike Flail", "icon": "w_flail", "kind": "orbit", "color": Color("9fb8c8"),
        "desc": "Spiked balls swing around you, crushing foes.",
        "up": "+1 flail at Lv 2 & 4, +damage, +radius",
        "base": {"dmg": 14.0, "cd": 0.1, "count": 2.0, "radius": 100.0, "speed": 170.0, "size": 0.62},
        "per": {"dmg": 4.0, "radius": 6.0},
        "mile": {2: {"count": 1.0}, 4: {"count": 1.0}},
        "evo": "wrecker", "evo_passive": "muscle", "evo_name": "Iron Wrecker", "evo_icon": "w_spike",
        "evo_desc": "Spiked wreckers + knockback + shockwave ring.",
        "evo_stats": {"dmg": 24.0, "cd": 0.1, "count": 4.0, "radius": 135.0, "speed": 190.0, "size": 0.85, "knock": 70.0, "wave_cd": 3.0, "wave_dmg": 35.0, "wave_r": 140.0},
        "evo2_passive": "chunky", "evo2_name": "Wide Flail", "evo2_icon": "w_flail",
        "evo2_desc": "A huge, slow ring of heavy flails.",
        "evo2_stats": {"dmg": 20.0, "cd": 0.1, "count": 3.0, "radius": 185.0, "speed": 130.0, "size": 0.6}},
    "totem": {"name": "Spirit Totem", "icon": "w_totem", "kind": "spray", "color": Color("e8b44a"),
        "desc": "Blasts a cone of spirit bolts at nearby foes.",
        "up": "+damage, +bolts, pierce at Lv 3 & 5",
        "base": {"dmg": 9.0, "cd": 0.4, "count": 4.0, "range": 260.0, "speed": 540.0, "size": 0.5, "pierce": 0.0, "cone": 0.55, "life": 0.42},
        "per": {"dmg": 2.4, "count": 1.0},
        "mile": {3: {"pierce": 1.0}, 5: {"pierce": 1.0}},
        "evo": "ancestors", "evo_passive": "chunky", "evo_name": "Ancestor Storm", "evo_icon": "w_spirit",
        "evo_desc": "A wide cone of spirit bolts that pierce and stagger.",
        "evo_stats": {"dmg": 13.0, "cd": 0.32, "count": 8.0, "range": 300.0, "speed": 580.0, "size": 0.62, "pierce": 3.0, "cone": 0.9, "life": 0.5, "knock": 36.0},
        "evo2_passive": "whetstone", "evo2_name": "Spirit Lance", "evo2_icon": "w_totem",
        "evo2_desc": "A narrow jet of spirits that pierces everything.",
        "evo2_stats": {"dmg": 17.0, "cd": 0.26, "count": 2.0, "range": 370.0, "speed": 760.0, "size": 0.5, "pierce": 999.0, "cone": 0.07, "life": 0.46}},
    "prism": {"name": "Prism Wand", "icon": "w_prism", "kind": "lob", "color": Color("7fe7ff"),
        "desc": "Tosses light shards that crack into slowing bursts.",
        "up": "+radius, +damage, -cooldown",
        "base": {"dmg": 22.0, "cd": 1.5, "count": 1.0, "range": 400.0, "size": 0.58, "radius": 88.0, "slow": 0.15, "slow_t": 1.2, "delay": 0.4, "splash_pct": 1.0},
        "per": {"dmg": 7.0, "radius": 8.0, "cd": -0.1},
        "mile": {},
        "evo": "prismc", "evo_passive": "scope", "evo_name": "Prism Cannon", "evo_icon": "w_prismc",
        "evo_desc": "Bursts into five piercing shards on impact.",
        "evo_stats": {"dmg": 36.0, "cd": 1.35, "count": 1.0, "range": 430.0, "size": 0.72, "radius": 112.0, "slow": 0.25, "slow_t": 1.6, "delay": 0.4, "splash_pct": 1.0, "shards": 5.0, "shard_dmg": 15.0, "shard_range": 190.0},
        "evo2_passive": "brain", "evo2_name": "Prism Nova", "evo2_icon": "w_prism",
        "evo2_desc": "A huge splash of refracted light.",
        "evo2_stats": {"dmg": 30.0, "cd": 1.25, "count": 1.0, "range": 450.0, "size": 0.64, "radius": 140.0, "slow": 0.4, "slow_t": 2.6, "delay": 0.4, "splash_pct": 1.0}},
    "shard": {"name": "Shard Slinger", "icon": "w_shard", "kind": "proj", "color": Color("7fe7ff"),
        "desc": "Snappy crystal shards that pierce through foes.",
        "up": "+damage, +1 shard at Lv 3 & 5, pierce at Lv 4",
        "base": {"dmg": 16.0, "cd": 0.7, "count": 1.0, "speed": 800.0, "range": 560.0, "pierce": 1.0, "size": 0.46},
        "per": {"dmg": 4.5, "speed": 22.0},
        "mile": {3: {"count": 1.0}, 4: {"pierce": 1.0}, 5: {"count": 1.0}},
        "evo": "shardstorm", "evo_passive": "scope", "evo_name": "Shard Storm", "evo_icon": "w_shardstorm",
        "evo_desc": "Four long-range shards with deep pierce.",
        "evo_stats": {"dmg": 21.0, "cd": 0.55, "count": 4.0, "speed": 840.0, "range": 620.0, "pierce": 3.0, "size": 0.5},
        "evo2_passive": "split", "evo2_name": "Shard Fan", "evo2_icon": "w_shard",
        "evo2_desc": "Two heavy lances of crystal that skewer everything.",
        "evo2_stats": {"dmg": 36.0, "cd": 0.85, "count": 2.0, "speed": 900.0, "range": 640.0, "pierce": 6.0, "size": 0.6}},
    "gem": {"name": "Gem Splitter", "icon": "w_gem", "kind": "bounce", "color": Color("b06ef0"),
        "desc": "Throws a gem that ricochets between foes.",
        "up": "+damage, +1 bounce at Lv 3 & 5",
        "base": {"dmg": 18.0, "cd": 1.4, "count": 1.0, "speed": 580.0, "range": 520.0, "size": 0.58, "bounces": 3.0},
        "per": {"dmg": 5.5, "speed": 20.0},
        "mile": {3: {"bounces": 1.0}, 5: {"bounces": 1.0}},
        "evo": "gemburst", "evo_passive": "clover", "evo_name": "Gem Burst", "evo_icon": "w_gemburst",
        "evo_desc": "Two gems that always crit and ricochet 6 times.",
        "evo_stats": {"dmg": 28.0, "cd": 1.1, "count": 2.0, "speed": 640.0, "range": 560.0, "size": 0.66, "bounces": 6.0, "crit": 1.0},
        "evo2_passive": "trigger", "evo2_name": "Gem Barrage", "evo2_icon": "w_gem",
        "evo2_desc": "Three fast gems that ricochet 5 times.",
        "evo2_stats": {"dmg": 22.0, "cd": 0.9, "count": 3.0, "speed": 660.0, "range": 560.0, "size": 0.54, "bounces": 5.0}},
    "chime": {"name": "Crystal Chimes", "icon": "w_chime", "kind": "chain", "color": Color("9fd8ff"),
        "desc": "Ringing bolts that chain between nearby foes.",
        "up": "+damage, +1 jump at Lv 3 & 5",
        "base": {"dmg": 13.0, "cd": 0.9, "count": 4.0, "range": 440.0, "jump": 210.0, "falloff": 0.9, "size": 0.56},
        "per": {"dmg": 4.0},
        "mile": {3: {"count": 1.0}, 5: {"count": 1.0}},
        "evo": "resochime", "evo_passive": "cocoa", "evo_name": "Resonant Chimes", "evo_icon": "w_chimering",
        "evo_desc": "Chains 8 bolts that stun and crit on every jump.",
        "evo_stats": {"dmg": 19.0, "cd": 0.75, "count": 8.0, "range": 500.0, "jump": 240.0, "falloff": 0.92, "size": 0.62, "stun": 0.25},
        "evo2_passive": "brain", "evo2_name": "Chime Chorus", "evo2_icon": "w_chime",
        "evo2_desc": "Six loud bolts that jump far and hit hard.",
        "evo2_stats": {"dmg": 22.0, "cd": 0.8, "count": 6.0, "range": 480.0, "jump": 260.0, "falloff": 0.95, "size": 0.58, "stun": 0.3}},
    "beacon": {"name": "Prism Beacon", "icon": "w_beacon", "kind": "turret", "color": Color("8fd8f0"),
        "desc": "Drops a glowing beacon that fires at nearby foes.",
        "up": "+damage, +duration, 2nd beacon at Lv 4",
        "base": {"dmg": 12.0, "cd": 6.5, "count": 1.0, "life": 10.0, "range": 420.0, "turret_cd": 0.4, "size": 0.52},
        "per": {"dmg": 4.2, "life": 1.0},
        "mile": {4: {"count": 1.0}},
        "evo": "beaconarray", "evo_passive": "chunky", "evo_name": "Beacon Array", "evo_icon": "w_beaconx",
        "evo_desc": "Two big beacons that pierce through foes.",
        "evo_stats": {"dmg": 20.0, "cd": 5.5, "count": 2.0, "life": 12.0, "range": 500.0, "turret_cd": 0.45, "size": 0.64, "pierce": 2.0},
        "evo2_passive": "muscle", "evo2_name": "Prism Bastion", "evo2_icon": "w_beacon",
        "evo2_desc": "Three heavy beacons that fire fast.",
        "evo2_stats": {"dmg": 15.0, "cd": 5.0, "count": 3.0, "life": 10.0, "range": 440.0, "turret_cd": 0.3, "size": 0.54}},
}

static func weapon_stats(id: String, lvl: int) -> Dictionary:
    var w: Dictionary = WEAPONS[id]
    var st: Dictionary = w["base"].duplicate()
    var per: Dictionary = w["per"]
    for k in per:
        st[k] = float(st.get(k, 0.0)) + float(per[k]) * float(lvl - 1)
    var mile: Dictionary = w["mile"]
    for m in mile:
        if lvl >= int(m):
            for k in mile[m]:
                st[k] = float(st.get(k, 0.0)) + float(mile[m][k])
    return st

static func evo_stats(id: String) -> Dictionary:
    return WEAPONS[id]["evo_stats"].duplicate()

# ---------------------------------------------------------------- weapon fusion (tier 3)
## Fuse two EVOLVED weapons into one fused weapon. "a" is the weapon that is upgraded in place,
## "b" is consumed. Fused weapons keep their weapon id but carry a "fuse" key on the runtime dict.
const FUSION_ORDER := ["stormpipe", "lavabreaker", "gumball_hurricane", "petal_cyclone", "frostfire", "black_moon", "ricochet_top", "fortress",
    "honeybomb", "scaldgeyser", "thundercomet", "stormblades",
    "flailstorm", "spiritguide", "prismwheel", "totemquake",
    "glasscannon", "gemstorm", "chimerush", "shardwheel"]
const FUSIONS := {
    "stormpipe": {"name": "Storm Pipe", "icon": "w_spire", "color": Color("4fc3f7"), "a": "zap", "b": "bubblepipe", "kind": "chain",
        "desc": "Chains 8 stunning bolts that crit on every jump.",
        "stats": {"dmg": 30.0, "cd": 0.75, "count": 8.0, "range": 500.0, "jump": 250.0, "falloff": 0.92, "stun": 0.5, "size": 0.68, "crit": 1.0}},
    "lavabreaker": {"name": "Lava Breaker", "icon": "w_tectonic", "color": Color("ff9f43"), "a": "quake", "b": "stomp", "kind": "slam",
        "desc": "A colossal slam that splits the ground into burning cracks.",
        "stats": {"dmg": 64.0, "cd": 1.7, "count": 0.0, "range": 215.0, "knock": 140.0, "size": 0.72, "crack_dps": 20.0, "crack_r": 64.0, "crack_t": 3.6, "crack_n": 4.0}},
    "gumball_hurricane": {"name": "Gumball Hurricane", "icon": "w_bubblegum", "color": Color("ff6fae"), "a": "gumdrop", "b": "dart", "kind": "proj",
        "desc": "A relentless twin stream of piercing gum pellets.",
        "stats": {"dmg": 17.0, "cd": 0.09, "count": 2.0, "speed": 860.0, "range": 640.0, "pierce": 1.0, "size": 0.52, "cell": "gum_pellet"}},
    "petal_cyclone": {"name": "Petal Cyclone", "icon": "w_hurricane", "color": Color("ff6fae"), "a": "petal", "b": "pinwheel", "kind": "orbit",
        "desc": "A howling ring of 8 petals with shockwave blasts.",
        "stats": {"dmg": 28.0, "cd": 0.1, "count": 8.0, "radius": 150.0, "speed": 260.0, "size": 0.72, "knock": 80.0, "wave_cd": 2.6, "wave_dmg": 45.0, "wave_r": 160.0}},
    "frostfire": {"name": "Frostfire Field", "icon": "w_sunjar", "color": Color("bfe8ff"), "a": "jar", "b": "snowcone", "kind": "drop",
        "desc": "Freezing, burning, erupting pools of blue flame.",
        "stats": {"dmg": 0.0, "cd": 0.9, "count": 1.0, "range": 360.0, "size": 0.68, "radius": 155.0, "dps": 16.0, "zone_t": 4.0, "delay": 0.15, "splash_pct": 0.0,
            "burn_dps": 10.0, "burn_t": 3.0, "slow": 0.35, "slow_t": 1.5, "pulse_cd": 2.0, "pulse_dmg": 30.0, "pulse_r": 135.0, "tint": Color("bfe8ff")}},
    "black_moon": {"name": "Black Moon", "icon": "w_eclipse", "color": Color("6a3ae0"), "a": "moon", "b": "vortex", "kind": "vortex",
        "desc": "Three devouring moon-wells that drag the horde in.",
        "stats": {"dmg": 0.0, "cd": 2.2, "count": 3.0, "range": 360.0, "size": 0.74, "radius": 112.0, "dps": 20.0, "zone_t": 2.8, "delay": 0.3, "pull": 1.4}},
    "ricochet_top": {"name": "Ricochet Top", "icon": "w_tornado", "color": Color("5fc7e8"), "a": "top", "b": "bounce", "kind": "bounce",
        "desc": "Three humming tops that ricochet 8 times.",
        "stats": {"dmg": 34.0, "cd": 0.9, "count": 3.0, "speed": 640.0, "range": 600.0, "size": 0.7, "bounces": 8.0}},
    "fortress": {"name": "Toy Fortress", "icon": "w_cannon", "color": Color("8a9bb8"), "a": "turret", "b": "sentry", "kind": "turret",
        "desc": "Three rapid-fire cannons that never stop.",
        "stats": {"dmg": 24.0, "cd": 4.5, "count": 3.0, "life": 12.0, "range": 460.0, "turret_cd": 0.25, "size": 0.56, "pierce": 0.0}},
    "honeybomb": {"name": "Honey Bombard", "icon": "w_acorn", "color": Color("e8b44a"), "a": "acorn", "b": "bee", "kind": "lob",
        "desc": "Sticky honey bombs that burst into buzzing shards.",
        "stats": {"dmg": 46.0, "cd": 1.0, "count": 1.0, "range": 420.0, "size": 0.72, "radius": 124.0, "slow": 0.45, "slow_t": 2.2, "delay": 0.45, "splash_pct": 1.0,
            "shards": 4.0, "shard_dmg": 13.0, "shard_range": 170.0}},
    "scaldgeyser": {"name": "Scald Geyser", "icon": "w_geyser", "color": Color("7fd8c8"), "a": "sprinkler", "b": "tea", "kind": "drop",
        "desc": "Burning tea pools that erupt in scalding geysers.",
        "stats": {"dmg": 0.0, "cd": 0.85, "count": 1.0, "range": 340.0, "size": 0.68, "radius": 130.0, "dps": 15.0, "zone_t": 3.6, "delay": 0.15, "splash_pct": 0.0,
            "burn_dps": 8.0, "burn_t": 3.0, "slow": 0.25, "slow_t": 0.8, "pulse_cd": 1.8, "pulse_dmg": 28.0, "pulse_r": 125.0, "tint": Color("7fd8c8")}},
    "thundercomet": {"name": "Thunder Comet", "icon": "w_comet", "color": Color("6a9af0"), "a": "comet", "b": "boltcaster", "kind": "meteor",
        "desc": "Three charged comets crash down every call.",
        "stats": {"dmg": 52.0, "cd": 1.7, "count": 3.0, "range": 480.0, "size": 0.74, "radius": 96.0, "delay": 0.7}},
    "stormblades": {"name": "Storm Blades", "icon": "w_kunai", "color": Color("8fb8e8"), "a": "shuriken", "b": "kite", "kind": "boomerang",
        "desc": "Four crackling blades that sweep out and drag foes in.",
        "stats": {"dmg": 30.0, "cd": 0.8, "count": 4.0, "range": 320.0, "speed": 700.0, "pierce": 999.0, "size": 0.54, "pull": 55.0}},
    "flailstorm": {"name": "Flail Storm", "icon": "w_spike", "color": Color("8fb8e8"), "a": "boomer", "b": "flail", "kind": "orbit",
        "desc": "A howling ring of 8 spiked flails with shockwave blasts.",
        "stats": {"dmg": 34.0, "cd": 0.1, "count": 8.0, "radius": 160.0, "speed": 280.0, "size": 0.78, "knock": 90.0, "wave_cd": 2.4, "wave_dmg": 50.0, "wave_r": 170.0}},
    "spiritguide": {"name": "Spirit Guide", "icon": "w_spirit", "color": Color("e8b44a"), "a": "totem", "b": "prism", "kind": "lob",
        "desc": "Totem bombs that burst into homing spirit shards.",
        "stats": {"dmg": 52.0, "cd": 0.95, "count": 1.0, "range": 440.0, "size": 0.74, "radius": 130.0, "slow": 0.4, "slow_t": 2.0, "delay": 0.45, "splash_pct": 1.0,
            "shards": 5.0, "shard_dmg": 15.0, "shard_range": 180.0}},
    "prismwheel": {"name": "Prism Wheel", "icon": "w_prismc", "color": Color("b8f2ff"), "a": "prism", "b": "boomer", "kind": "boomerang",
        "desc": "Three prism blades that sweep out and drag foes in.",
        "stats": {"dmg": 34.0, "cd": 0.75, "count": 3.0, "range": 340.0, "speed": 720.0, "pierce": 999.0, "size": 0.58, "pull": 60.0}},
    "totemquake": {"name": "Totem Quake", "icon": "w_totem", "color": Color("ff9f43"), "a": "totem", "b": "quake", "kind": "slam",
        "desc": "A spirit-charged slam that splits the ground into burning cracks.",
        "stats": {"dmg": 70.0, "cd": 1.6, "count": 0.0, "range": 220.0, "knock": 150.0, "size": 0.74, "crack_dps": 22.0, "crack_r": 66.0, "crack_t": 3.8, "crack_n": 4.0}},
    "glasscannon": {"name": "Glass Cannon", "icon": "w_beaconx", "color": Color("b8f2ff"), "a": "beacon", "b": "sentry", "kind": "turret",
        "desc": "Three crystal cannons that fire piercing shards.",
        "stats": {"dmg": 26.0, "cd": 4.2, "count": 3.0, "life": 12.0, "range": 500.0, "turret_cd": 0.22, "size": 0.6, "pierce": 2.0}},
    "gemstorm": {"name": "Gem Storm", "icon": "w_gemburst", "color": Color("b06ef0"), "a": "gem", "b": "top", "kind": "bounce",
        "desc": "Three humming gems that always crit and ricochet 8 times.",
        "stats": {"dmg": 34.0, "cd": 0.85, "count": 3.0, "speed": 660.0, "range": 620.0, "size": 0.68, "bounces": 8.0, "crit": 1.0}},
    "chimerush": {"name": "Chime Rush", "icon": "w_chimering", "color": Color("9fd8ff"), "a": "chime", "b": "zap", "kind": "chain",
        "desc": "Chains 10 ringing bolts that stun and crit on every jump.",
        "stats": {"dmg": 26.0, "cd": 0.7, "count": 10.0, "range": 520.0, "jump": 250.0, "falloff": 0.92, "size": 0.66, "stun": 0.3}},
    "shardwheel": {"name": "Shard Wheel", "icon": "w_shardstorm", "color": Color("7fe7ff"), "a": "shard", "b": "shuriken", "kind": "boomerang",
        "desc": "Four crystal shards that sweep out and drag foes in.",
        "stats": {"dmg": 32.0, "cd": 0.78, "count": 4.0, "range": 340.0, "speed": 720.0, "pierce": 999.0, "size": 0.56, "pull": 55.0}},
}

## Does a weapon runtime dict carry a fusion?
static func weapon_fusion(w: Dictionary):
    var fid: String = str(w.get("fuse", ""))
    return FUSIONS[fid] if FUSIONS.has(fid) else null

# ---------------------------------------------------------------- passives
const PASSIVE_ORDER := ["muscle", "trigger", "boots", "iron", "magnet", "clover", "split", "brain", "purse", "hat", "cocoa", "scope", "chunky", "leech", "nova", "whetstone"]

const PASSIVES := {
    "muscle": {"name": "Muscle Juice", "icon": "p_muscle", "max": 5, "step": 0.08, "text": "+8% damage", "color": Color("e84a4a")},
    "trigger": {"name": "Trigger Finger", "icon": "p_trigger", "max": 5, "step": 0.07, "text": "+7% attack speed", "color": Color("ff7a3c")},
    "boots": {"name": "Zoom Boots", "icon": "p_boots", "max": 5, "step": 0.06, "text": "+6% move speed", "color": Color("4fc38a")},
    "iron": {"name": "Iron Guts", "icon": "p_iron", "max": 5, "step": 22.0, "text": "+22 max HP", "color": Color("e8506f")},
    "magnet": {"name": "Magnet Pal", "icon": "p_magnet", "max": 5, "step": 0.22, "text": "+22% pickup radius", "color": Color("d94a5a")},
    "clover": {"name": "Lucky Clover", "icon": "p_clover", "max": 5, "step": 0.04, "text": "+4% crit chance", "color": Color("4fb85a")},
    "split": {"name": "Split Shot", "icon": "p_split", "max": 5, "step": 1.0, "text": "+1 shot at Lv 1, 3, 5", "color": Color("5f9fe8")},
    "brain": {"name": "Big Brain", "icon": "p_brain", "max": 5, "step": 0.10, "text": "+10% XP", "color": Color("8f6fe0")},
    "purse": {"name": "Coin Purse", "icon": "p_purse", "max": 5, "step": 0.08, "text": "+8% coins", "color": Color("e8a83c")},
    "hat": {"name": "Hard Hat", "icon": "p_hat", "max": 5, "step": 1.0, "text": "+1 armor", "color": Color("f2b03c")},
    "cocoa": {"name": "Warm Cocoa", "icon": "p_cocoa", "max": 5, "step": 0.4, "text": "+0.4 HP/s regen", "color": Color("c97a4a")},
    "scope": {"name": "Scope Lens", "icon": "p_scope", "max": 5, "step": 0.09, "text": "+9% weapon range", "color": Color("4f9fe0")},
    "chunky": {"name": "Chunky Rounds", "icon": "p_chunky", "max": 5, "step": 0.09, "text": "+9% shot & blast size", "color": Color("ff9f43")},
    "leech": {"name": "Mosquito Pal", "icon": "p_leech", "max": 5, "step": 0.15, "text": "+0.15 HP per kill", "color": Color("d94a5a")},
    "nova": {"name": "Firecracker", "icon": "p_nova", "max": 5, "step": 8.0, "text": "Foes pop for 8 dmg on death", "color": Color("e84a2e")},
    "whetstone": {"name": "Whetstone", "icon": "p_whet", "max": 5, "step": 0.25, "text": "+25% crit damage", "color": Color("8a9bb8")},
}

static func split_bonus(passive_lvl: int) -> int:
    var n := 0
    for m in [1, 3, 5]:
        if passive_lvl >= m:
            n += 1
    return n

# ---------------------------------------------------------------- enemies
static var ENEMY_ORDER := ["wobble", "grump", "zippy", "spitter", "kaboom", "splitter", "mini", "chonk", "shell", "medic", "goblin", "mama", "bumper", "warden", "ghoul", "spark", "geode", "lancer"]
static var ENEMIES := {
    "wobble": {"cell": "wobble", "hp": 18.0, "speed": 95.0, "dmg": 8.0, "r": 22.0, "xp": 1.0, "coin": 0.04, "coin_v": 1, "scale": 0.52, "ai": "chase"},
    "grump": {"cell": "grump", "hp": 46.0, "speed": 70.0, "dmg": 14.0, "r": 26.0, "xp": 3.0, "coin": 0.07, "coin_v": 2, "scale": 0.58, "ai": "chase"},
    "zippy": {"cell": "zippy", "hp": 14.0, "speed": 150.0, "dmg": 7.0, "r": 18.0, "xp": 1.0, "coin": 0.035, "coin_v": 1, "scale": 0.46, "ai": "zigzag", "burst": 240.0},
    "spitter": {"cell": "spitter", "hp": 30.0, "speed": 75.0, "dmg": 10.0, "r": 24.0, "xp": 4.0, "coin": 0.08, "coin_v": 2, "scale": 0.56, "ai": "spitter", "keep": 380.0, "shot_cd": 2.2, "shot_speed": 240.0, "shot_dmg": 10.0},
    "kaboom": {"cell": "kaboom", "hp": 22.0, "speed": 110.0, "dmg": 20.0, "r": 22.0, "xp": 2.0, "coin": 0.05, "coin_v": 2, "scale": 0.52, "ai": "kaboom", "fuse": 0.6, "blast": 90.0},
    "splitter": {"cell": "splitter", "hp": 92.0, "speed": 62.0, "dmg": 14.0, "r": 34.0, "xp": 6.0, "coin": 0.10, "coin_v": 3, "scale": 0.68, "ai": "chase", "split": "mini", "split_n": 3},
    "mini": {"cell": "mini", "hp": 10.0, "speed": 120.0, "dmg": 5.0, "r": 16.0, "xp": 1.0, "coin": 0.012, "coin_v": 1, "scale": 0.42, "ai": "chase"},
    "chonk": {"cell": "chonk", "hp": 225.0, "speed": 46.0, "dmg": 22.0, "r": 38.0, "xp": 12.0, "coin": 0.20, "coin_v": 4, "scale": 0.78, "ai": "chase", "heavy": true},
    "shell": {"cell": "shell", "hp": 120.0, "speed": 55.0, "dmg": 18.0, "r": 30.0, "xp": 8.0, "coin": 0.16, "coin_v": 3, "scale": 0.66, "ai": "chase", "armor": 0.55},
    "medic": {"cell": "medic", "hp": 70.0, "speed": 80.0, "dmg": 10.0, "r": 26.0, "xp": 5.0, "coin": 0.08, "coin_v": 2, "scale": 0.58, "ai": "medic", "keep": 130.0, "shot_cd": 3.0, "heal": 10.0},
    "goblin": {"cell": "goblin", "hp": 42.0, "speed": 185.0, "dmg": 6.0, "r": 18.0, "xp": 3.0, "coin": 0.0, "coin_v": 1, "scale": 0.52, "ai": "flee"},
    "mama": {"cell": "mama", "hp": 160.0, "speed": 70.0, "dmg": 14.0, "r": 30.0, "xp": 9.0, "coin": 0.16, "coin_v": 3, "scale": 0.66, "ai": "summon", "keep": 170.0, "shot_cd": 4.2, "summon": "mini", "summon_n": 2},
    "bumper": {"cell": "bumper", "hp": 58.0, "speed": 105.0, "dmg": 18.0, "r": 24.0, "xp": 4.0, "coin": 0.08, "coin_v": 2, "scale": 0.56, "ai": "lunger", "shot_cd": 2.8, "lunge": 820.0},
    "warden": {"cell": "warden", "hp": 115.0, "speed": 70.0, "dmg": 10.0, "r": 27.0, "xp": 7.0, "coin": 0.12, "coin_v": 3, "scale": 0.6, "ai": "shielder", "keep": 150.0, "shot_cd": 2.6, "shield_r": 150.0},
    "ghoul": {"cell": "ghoul", "hp": 120.0, "speed": 88.0, "dmg": 20.0, "r": 28.0, "xp": 5.0, "coin": 0.1, "coin_v": 3, "scale": 0.6, "ai": "chase"},
    "spark": {"cell": "spark", "hp": 40.0, "speed": 160.0, "dmg": 12.0, "r": 20.0, "xp": 3.0, "coin": 0.06, "coin_v": 2, "scale": 0.5, "ai": "zigzag", "burst": 260.0},
    "geode": {"cell": "geode", "hp": 185.0, "speed": 54.0, "dmg": 22.0, "r": 32.0, "xp": 10.0, "coin": 0.16, "coin_v": 3, "scale": 0.68, "ai": "chase", "armor": 0.35},
    "lancer": {"cell": "lancer", "hp": 74.0, "speed": 112.0, "dmg": 20.0, "r": 24.0, "xp": 5.0, "coin": 0.09, "coin_v": 2, "scale": 0.56, "ai": "lunger", "shot_cd": 2.4, "lunge": 860.0},
}

static var BOSS_ORDER := ["king_wobble", "conezilla", "dune_maw", "slush_king", "magma_golem", "boom_cloud", "kite_drake", "phantom_king", "cupcake_colossus", "star_devourer", "crystal_queen"]

static var ENEMY_DESC := {
    "wobble": "Swarmer slime. Comes in packs.",
    "grump": "Chunky zombie. Slow but sturdy.",
    "zippy": "Zig-zag bug. Fast and erratic.",
    "spitter": "Keeps its distance and shoots sparks.",
    "kaboom": "Fuses up close, then explodes.",
    "splitter": "Pops into three minis when defeated.",
    "mini": "Tiny splitter spawn.",
    "chonk": "Heavy tank. Hard to knock back.",
    "shell": "Armored turtle. Absorbs 45% of damage.",
    "medic": "Heals nearby foes for 10 HP every 3s.",
    "goblin": "Flees with a coin bag. Catch it in 14s!",
    "mama": "Keeps birthing minis every few seconds.",
    "bumper": "Coils up, then lunges across the screen.",
    "warden": "Projects a barrier: nearby foes take 45% less damage. Kill it first!",
    "ghoul": "Tough moon husk that soaks up hits.",
    "spark": "Crackling wisp that zigzags at you.",
    "geode": "Crystal brute. Absorbs 35% of damage.",
    "lancer": "Coils up, then skewers across the screen.",
}
static var BOSS_DESC := {
    "king_wobble": "Ring blasts, charges and wobble summons.",
    "conezilla": "Charges, fan shots and traffic-cone rain.",
    "dune_maw": "Burrows underground, fans and ring shots.",
    "slush_king": "Slush fans, slams and grump reinforcements.",
    "magma_golem": "Magma rain, big slams and ring bursts.",
    "boom_cloud": "Lightning rain, fans and spitter storms.",
    "kite_drake": "Gale pulls, fans and bumper drops.",
    "phantom_king": "Blinks through walls, will-o-wisp fans and ghost healers.",
    "cupcake_colossus": "Sprinkle rain, frosting slams and exploding cupcake minions.",
    "star_devourer": "Swallows the light: meteor rain, void rings and spark swarms.",
    "crystal_queen": "Crystal rain, prism fans, lancer guards and charging slams.",
}

# ---------------------------------------------------------------- bosses
static var BOSSES := {
    "king_wobble": {"name": "King Wobble", "cell": "king_wobble", "hp": 2600.0, "speed": 62.0, "dmg": 25.0, "r": 104.0, "scale": 0.78, "xp": 150.0, "coins": 100,
        "patterns": [
            {"t": "ring", "n": 10, "dmg": 12.0, "speed": 220.0, "cd": 3.4, "phase": 1},
            {"t": "summon", "enemy": "wobble", "n": 6, "cd": 5.5, "phase": 1},
            {"t": "charge", "speed": 430.0, "cd": 5.0, "phase": 1},
            {"t": "ring", "n": 14, "dmg": 14.0, "speed": 250.0, "cd": 2.8, "phase": 2},
            {"t": "summon", "enemy": "grump", "n": 3, "cd": 7.0, "phase": 3},
        ]},
    "conezilla": {"name": "Conezilla", "cell": "conezilla", "hp": 3800.0, "speed": 70.0, "dmg": 26.0, "r": 100.0, "scale": 0.78, "xp": 180.0, "coins": 130,
        "patterns": [
            {"t": "charge", "speed": 480.0, "cd": 3.6, "phase": 1},
            {"t": "rain", "n": 4, "r": 74.0, "dmg": 16.0, "cd": 4.6, "phase": 1},
            {"t": "summon", "enemy": "zippy", "n": 5, "cd": 6.0, "phase": 1},
            {"t": "fan", "n": 5, "dmg": 12.0, "speed": 260.0, "cd": 3.0, "phase": 2},
            {"t": "charge", "speed": 560.0, "cd": 3.2, "phase": 3},
        ]},
    "dune_maw": {"name": "Dune Maw", "cell": "dune_maw", "hp": 5200.0, "speed": 60.0, "dmg": 28.0, "r": 104.0, "scale": 0.80, "xp": 200.0, "coins": 160,
        "patterns": [
            {"t": "burrow", "cd": 6.0, "phase": 1},
            {"t": "fan", "n": 5, "dmg": 14.0, "speed": 240.0, "cd": 3.4, "phase": 1},
            {"t": "summon", "enemy": "zippy", "n": 6, "cd": 6.5, "phase": 1},
            {"t": "ring", "n": 12, "dmg": 14.0, "speed": 230.0, "cd": 4.0, "phase": 2},
            {"t": "burrow", "cd": 4.2, "phase": 3},
        ]},
    "slush_king": {"name": "Slush King", "cell": "slush_king", "hp": 6800.0, "speed": 64.0, "dmg": 30.0, "r": 108.0, "scale": 0.80, "xp": 220.0, "coins": 190,
        "patterns": [
            {"t": "fan", "n": 5, "dmg": 14.0, "speed": 250.0, "cd": 3.0, "phase": 1},
            {"t": "slam", "r": 130.0, "dmg": 26.0, "cd": 4.4, "phase": 1},
            {"t": "summon", "enemy": "grump", "n": 4, "cd": 6.0, "phase": 1},
            {"t": "fan", "n": 9, "dmg": 14.0, "speed": 270.0, "cd": 2.8, "phase": 2},
            {"t": "rain", "n": 5, "r": 70.0, "dmg": 18.0, "cd": 4.2, "phase": 3},
        ]},
    "magma_golem": {"name": "Magma Golem", "cell": "magma_golem", "hp": 8500.0, "speed": 58.0, "dmg": 32.0, "r": 110.0, "scale": 0.82, "xp": 250.0, "coins": 220,
        "patterns": [
            {"t": "rain", "n": 6, "r": 76.0, "dmg": 20.0, "cd": 4.2, "phase": 1},
            {"t": "slam", "r": 150.0, "dmg": 28.0, "cd": 4.0, "phase": 1},
            {"t": "summon", "enemy": "kaboom", "n": 4, "cd": 6.0, "phase": 1},
            {"t": "ring", "n": 14, "dmg": 16.0, "speed": 240.0, "cd": 3.4, "phase": 2},
            {"t": "rain", "n": 9, "r": 76.0, "dmg": 22.0, "cd": 3.2, "phase": 3},
        ]},
    "boom_cloud": {"name": "Boom Cloud", "cell": "boom_cloud", "hp": 4200.0, "speed": 66.0, "dmg": 26.0, "r": 102.0, "scale": 0.80, "xp": 170.0, "coins": 115,
        "patterns": [
            {"t": "rain", "n": 4, "r": 70.0, "dmg": 14.0, "cd": 4.4, "phase": 1},
            {"t": "fan", "n": 5, "dmg": 12.0, "speed": 250.0, "cd": 3.0, "phase": 1},
            {"t": "summon", "enemy": "spitter", "n": 3, "cd": 6.5, "phase": 1},
            {"t": "ring", "n": 12, "dmg": 13.0, "speed": 225.0, "cd": 3.6, "phase": 2},
            {"t": "rain", "n": 7, "r": 70.0, "dmg": 17.0, "cd": 3.4, "phase": 3},
        ]},
    "kite_drake": {"name": "Kite Drake", "cell": "kite_drake", "hp": 7600.0, "speed": 62.0, "dmg": 30.0, "r": 106.0, "scale": 0.80, "xp": 230.0, "coins": 200,
        "patterns": [
            {"t": "gust", "force": 200.0, "dur": 1.1, "cd": 7.0, "phase": 1},
            {"t": "fan", "n": 5, "dmg": 13.0, "speed": 260.0, "cd": 3.2, "phase": 1},
            {"t": "summon", "enemy": "bumper", "n": 3, "cd": 6.5, "phase": 1},
            {"t": "ring", "n": 12, "dmg": 14.0, "speed": 235.0, "cd": 3.6, "phase": 2},
            {"t": "gust", "force": 260.0, "dur": 1.2, "cd": 5.5, "phase": 3},
        ]},
    "phantom_king": {"name": "Phantom King", "cell": "phantom_king", "hp": 9200.0, "speed": 66.0, "dmg": 32.0, "r": 106.0, "scale": 0.80, "xp": 250.0, "coins": 220,
        "patterns": [
            {"t": "burrow", "cd": 5.0, "phase": 1},
            {"t": "fan", "n": 7, "dmg": 14.0, "speed": 260.0, "cd": 3.0, "phase": 1},
            {"t": "summon", "enemy": "medic", "n": 3, "cd": 7.0, "phase": 1},
            {"t": "ring", "n": 16, "dmg": 15.0, "speed": 240.0, "cd": 3.2, "phase": 2},
            {"t": "rain", "n": 7, "r": 74.0, "dmg": 20.0, "cd": 3.6, "phase": 3},
        ]},
    "cupcake_colossus": {"name": "Cupcake Colossus", "cell": "cupcake", "hp": 10500.0, "speed": 60.0, "dmg": 34.0, "r": 108.0, "scale": 0.84, "xp": 265.0, "coins": 235,
        "patterns": [
            {"t": "rain", "n": 9, "r": 70.0, "dmg": 20.0, "cd": 4.0, "phase": 1},
            {"t": "slam", "r": 140.0, "dmg": 28.0, "cd": 4.4, "phase": 1},
            {"t": "summon", "enemy": "kaboom", "n": 4, "cd": 7.0, "phase": 1},
            {"t": "fan", "n": 9, "dmg": 15.0, "speed": 260.0, "cd": 2.8, "phase": 2},
            {"t": "ring", "n": 18, "dmg": 16.0, "speed": 240.0, "cd": 3.0, "phase": 2},
            {"t": "charge", "speed": 520.0, "cd": 4.6, "phase": 3},
        ]},
    "star_devourer": {"name": "Star Devourer", "cell": "star_devourer", "hp": 11500.0, "speed": 58.0, "dmg": 35.0, "r": 110.0, "scale": 0.86, "xp": 280.0, "coins": 250,
        "patterns": [
            {"t": "rain", "n": 10, "r": 72.0, "dmg": 20.0, "cd": 3.8, "phase": 1},
            {"t": "fan", "n": 9, "dmg": 15.0, "speed": 260.0, "cd": 2.9, "phase": 1},
            {"t": "summon", "enemy": "spark", "n": 4, "cd": 6.8, "phase": 1},
            {"t": "ring", "n": 18, "dmg": 16.0, "speed": 240.0, "cd": 3.0, "phase": 2},
            {"t": "slam", "r": 145.0, "dmg": 28.0, "cd": 4.2, "phase": 2},
            {"t": "charge", "speed": 530.0, "cd": 4.4, "phase": 3},
        ]},
    "crystal_queen": {"name": "Crystal Queen", "cell": "crystal_queen", "hp": 12500.0, "speed": 60.0, "dmg": 36.0, "r": 110.0, "scale": 0.86, "xp": 300.0, "coins": 280,
        "patterns": [
            {"t": "rain", "n": 10, "r": 72.0, "dmg": 21.0, "cd": 3.6, "phase": 1},
            {"t": "fan", "n": 9, "dmg": 16.0, "speed": 270.0, "cd": 2.8, "phase": 1},
            {"t": "summon", "enemy": "lancer", "n": 3, "cd": 7.0, "phase": 1},
            {"t": "ring", "n": 18, "dmg": 17.0, "speed": 245.0, "cd": 3.0, "phase": 2},
            {"t": "slam", "r": 150.0, "dmg": 29.0, "cd": 4.2, "phase": 2},
            {"t": "charge", "speed": 540.0, "cd": 4.4, "phase": 3},
        ]},
}

# ---------------------------------------------------------------- stages
static var STAGES := [
    {"id": "clover_park", "name": "Clover Park", "biome": "grass", "tile_row": 0, "diff": 1.0, "bosses": ["slush_king", "conezilla", "king_wobble"], "boss_kills": [600, 1700, 4200], "cost": 0,
        "desc": "A sunny meadow full of squishy trouble.",
        "props": ["bush_berry", "flower_tuft", "tree_round", "rock_small", "crate"],
        "mix": [{"id": "wobble", "from": 0, "w": 10}, {"id": "grump", "from": 0, "w": 4}, {"id": "zippy", "from": 30, "w": 5}, {"id": "kaboom", "from": 120, "w": 3}, {"id": "spitter", "from": 240, "w": 3}, {"id": "splitter", "from": 360, "w": 2}, {"id": "goblin", "from": 70, "w": 1.5}],
        "elites": [120.0, 300.0, 480.0], "hordes": [240.0, 480.0]},
    {"id": "brick_boulevard", "name": "Brick Boulevard", "biome": "street", "tile_row": 1, "diff": 1.35, "bosses": ["king_wobble", "boom_cloud", "conezilla"], "boss_kills": [800, 2200, 5200], "cost": 500,
        "desc": "Mean streets. Watch out for the big cone.",
        "props": ["trash_can", "hydrant", "bench", "cone", "crate", "street_lamp"],
        "mix": [{"id": "wobble", "from": 0, "w": 8}, {"id": "grump", "from": 0, "w": 6}, {"id": "zippy", "from": 20, "w": 5}, {"id": "spitter", "from": 90, "w": 4}, {"id": "kaboom", "from": 150, "w": 4}, {"id": "chonk", "from": 420, "w": 2}, {"id": "shell", "from": 120, "w": 3}, {"id": "goblin", "from": 60, "w": 1.5}],
        "elites": [120.0, 300.0, 480.0], "hordes": [240.0, 480.0]},
    {"id": "sunny_dunes", "name": "Sunny Dunes", "biome": "sand", "tile_row": 2, "diff": 1.75, "bosses": ["conezilla", "magma_golem", "dune_maw"], "boss_kills": [960, 2600, 6100], "cost": 900,
        "desc": "Hot sand, hungry sandworm.",
        "props": ["cactus", "desert_rock", "tumbleweed", "skull_sign"],
        "mix": [{"id": "zippy", "from": 0, "w": 7}, {"id": "grump", "from": 0, "w": 4}, {"id": "spitter", "from": 40, "w": 5}, {"id": "splitter", "from": 90, "w": 3}, {"id": "kaboom", "from": 150, "w": 4}, {"id": "chonk", "from": 300, "w": 3}, {"id": "medic", "from": 140, "w": 2}, {"id": "shell", "from": 90, "w": 3}, {"id": "goblin", "from": 60, "w": 1.5}],
        "elites": [100.0, 260.0, 420.0, 540.0], "hordes": [200.0, 440.0]},
    {"id": "frosty_fjord", "name": "Frosty Fjord", "biome": "snow", "tile_row": 3, "diff": 2.2, "bosses": ["dune_maw", "king_wobble", "slush_king"], "boss_kills": [1160, 3190, 7540], "cost": 1400,
        "desc": "No way out but through the Slush King.",
        "props": ["pine_snow", "snowman", "ice_crystal", "rock_small"],
        "mix": [{"id": "wobble", "from": 0, "w": 6}, {"id": "grump", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "splitter", "from": 60, "w": 4}, {"id": "spitter", "from": 90, "w": 4}, {"id": "kaboom", "from": 130, "w": 4}, {"id": "chonk", "from": 260, "w": 4}, {"id": "medic", "from": 90, "w": 2.5}, {"id": "shell", "from": 70, "w": 3}, {"id": "goblin", "from": 50, "w": 1.5}],
        "elites": [100.0, 240.0, 380.0, 520.0], "hordes": [180.0, 420.0]},
    {"id": "cinder_cone", "name": "Cinder Cone", "biome": "lava", "tile_row": 4, "diff": 2.7, "bosses": ["slush_king", "boom_cloud", "magma_golem"], "boss_kills": [1280, 3520, 8320], "cost": 2000,
        "desc": "The hottest horde this side of the volcano.",
        "props": ["lava_rock", "geyser", "dead_tree", "skull_sign"],
        "mix": [{"id": "wobble", "from": 0, "w": 5}, {"id": "grump", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 40, "w": 5}, {"id": "kaboom", "from": 70, "w": 6}, {"id": "splitter", "from": 100, "w": 4}, {"id": "chonk", "from": 200, "w": 5}, {"id": "medic", "from": 70, "w": 2.5}, {"id": "shell", "from": 60, "w": 3.5}, {"id": "goblin", "from": 50, "w": 2}],
        "elites": [90.0, 220.0, 350.0, 480.0], "hordes": [160.0, 400.0]},
    {"id": "moonlit_meadow", "name": "Moonlit Meadow", "biome": "grass", "tile_row": 0, "diff": 3.2, "bosses": ["dune_maw", "magma_golem", "king_wobble"], "boss_kills": [1440, 3960, 9360], "cost": 2800, "tint": Color(0.62, 0.66, 0.95),
        "desc": "Clover Park after dark. Everything hits harder.",
        "props": ["bush_berry", "flower_tuft", "tree_round", "rock_small", "crate"],
        "mix": [{"id": "wobble", "from": 0, "w": 5}, {"id": "grump", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 30, "w": 4}, {"id": "kaboom", "from": 40, "w": 5}, {"id": "splitter", "from": 80, "w": 4}, {"id": "chonk", "from": 120, "w": 4}, {"id": "medic", "from": 60, "w": 3}, {"id": "shell", "from": 30, "w": 4}, {"id": "goblin", "from": 40, "w": 2}],
        "elites": [90.0, 220.0, 350.0, 480.0], "hordes": [180.0, 420.0]},
    {"id": "midnight_boulevard", "name": "Midnight Boulevard", "biome": "street", "tile_row": 1, "diff": 3.8, "bosses": ["slush_king", "magma_golem", "conezilla"], "boss_kills": [1600, 4400, 10400], "cost": 3600, "tint": Color(0.55, 0.58, 0.85),
        "desc": "The city sleeps. The horde does not.",
        "props": ["trash_can", "hydrant", "bench", "cone", "crate", "street_lamp"],
        "mix": [{"id": "wobble", "from": 0, "w": 4}, {"id": "grump", "from": 0, "w": 6}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 5}, {"id": "kaboom", "from": 30, "w": 6}, {"id": "splitter", "from": 60, "w": 3}, {"id": "chonk", "from": 90, "w": 4}, {"id": "medic", "from": 50, "w": 3}, {"id": "shell", "from": 30, "w": 4}, {"id": "goblin", "from": 40, "w": 2}],
        "elites": [90.0, 210.0, 330.0, 450.0], "hordes": [170.0, 400.0]},
    {"id": "scorched_dunes", "name": "Scorched Dunes", "biome": "sand", "tile_row": 2, "diff": 4.4, "bosses": ["conezilla", "slush_king", "dune_maw"], "boss_kills": [1800, 4950, 11700], "cost": 4600, "tint": Color(1.0, 0.84, 0.74),
        "desc": "Heat waves and hungry sand.",
        "props": ["cactus", "desert_rock", "tumbleweed", "skull_sign"],
        "mix": [{"id": "wobble", "from": 0, "w": 3}, {"id": "grump", "from": 0, "w": 4}, {"id": "zippy", "from": 0, "w": 6}, {"id": "spitter", "from": 0, "w": 5}, {"id": "kaboom", "from": 0, "w": 5}, {"id": "splitter", "from": 40, "w": 4}, {"id": "chonk", "from": 70, "w": 5}, {"id": "medic", "from": 50, "w": 3}, {"id": "shell", "from": 30, "w": 4}, {"id": "goblin", "from": 30, "w": 2}],
        "elites": [80.0, 200.0, 320.0, 440.0], "hordes": [160.0, 380.0]},
    {"id": "blizzard_fjord", "name": "Blizzard Fjord", "biome": "snow", "tile_row": 3, "diff": 5.0, "bosses": ["magma_golem", "king_wobble", "slush_king"], "boss_kills": [2000, 5500, 13000], "cost": 5800, "tint": Color(0.78, 0.9, 1.0),
        "desc": "The deep freeze. Bring everything.",
        "props": ["pine_snow", "snowman", "ice_crystal", "rock_small"],
        "mix": [{"id": "wobble", "from": 0, "w": 4}, {"id": "grump", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 5}, {"id": "kaboom", "from": 0, "w": 6}, {"id": "splitter", "from": 30, "w": 5}, {"id": "chonk", "from": 60, "w": 6}, {"id": "medic", "from": 40, "w": 3}, {"id": "shell", "from": 20, "w": 4}, {"id": "goblin", "from": 30, "w": 2}],
        "elites": [80.0, 190.0, 300.0, 410.0], "hordes": [150.0, 360.0]},
    {"id": "inferno_peak", "name": "Inferno Peak", "biome": "lava", "tile_row": 4, "diff": 5.8, "bosses": ["dune_maw", "slush_king", "magma_golem"], "boss_kills": [2240, 6160, 14560], "cost": 7200, "tint": Color(0.95, 0.68, 0.64),
        "desc": "The last stand at the top of the world.",
        "props": ["lava_rock", "geyser", "dead_tree", "skull_sign"],
        "mix": [{"id": "wobble", "from": 0, "w": 3}, {"id": "grump", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 7}, {"id": "splitter", "from": 20, "w": 5}, {"id": "chonk", "from": 40, "w": 7}, {"id": "medic", "from": 30, "w": 3}, {"id": "shell", "from": 20, "w": 4}, {"id": "goblin", "from": 30, "w": 2}],
        "elites": [70.0, 180.0, 290.0, 400.0], "hordes": [140.0, 340.0]},
    {"id": "mushroom_marsh", "name": "Mushroom Marsh", "biome": "marsh", "tile_row": 5, "diff": 6.5, "bosses": ["king_wobble", "slush_king", "dune_maw"], "boss_kills": [2560, 7040, 16640], "cost": 8600,
        "desc": "Squishy spore-soaked swamp. Watch the caps.",
        "props": ["shroom_red", "shroom_blue", "reed", "stump"],
        "mix": [{"id": "wobble", "from": 0, "w": 3}, {"id": "grump", "from": 0, "w": 4}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 6}, {"id": "splitter", "from": 20, "w": 5}, {"id": "chonk", "from": 30, "w": 6}, {"id": "medic", "from": 20, "w": 3}, {"id": "shell", "from": 20, "w": 4}, {"id": "goblin", "from": 20, "w": 2}],
        "elites": [70.0, 170.0, 280.0, 390.0], "hordes": [130.0, 330.0]},
    {"id": "glowcap_grotto", "name": "Glowcap Grotto", "biome": "marsh", "tile_row": 5, "diff": 7.4, "bosses": ["magma_golem", "boom_cloud", "conezilla"], "boss_kills": [2880, 7920, 18720], "cost": 10200, "tint": Color(0.62, 0.6, 0.95),
        "desc": "A glowing cavern of angry fungi.",
        "props": ["shroom_red", "shroom_blue", "reed", "stump"],
        "mix": [{"id": "wobble", "from": 0, "w": 2}, {"id": "grump", "from": 0, "w": 4}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 7}, {"id": "splitter", "from": 15, "w": 5}, {"id": "chonk", "from": 25, "w": 7}, {"id": "medic", "from": 15, "w": 4}, {"id": "shell", "from": 15, "w": 4}, {"id": "goblin", "from": 15, "w": 2}],
        "elites": [65.0, 160.0, 270.0, 380.0], "hordes": [120.0, 320.0]},
    {"id": "mycelium_core", "name": "Mycelium Core", "biome": "marsh", "tile_row": 5, "diff": 8.4, "bosses": ["slush_king", "magma_golem", "boom_cloud"], "boss_kills": [3200, 8800, 20800], "cost": 12000, "tint": Color(1.0, 0.78, 0.82),
        "desc": "The heart of the marsh. Spores everywhere.",
        "props": ["shroom_red", "shroom_blue", "reed", "stump"],
        "mix": [{"id": "grump", "from": 0, "w": 4}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 8}, {"id": "splitter", "from": 10, "w": 5}, {"id": "chonk", "from": 20, "w": 8}, {"id": "medic", "from": 10, "w": 4}, {"id": "shell", "from": 10, "w": 5}, {"id": "goblin", "from": 10, "w": 2}],
        "elites": [60.0, 150.0, 260.0, 370.0], "hordes": [110.0, 310.0]},
    {"id": "toybox_terrace", "name": "Toybox Terrace", "biome": "toy", "tile_row": 6, "diff": 9.4, "bosses": ["dune_maw", "king_wobble", "magma_golem"], "boss_kills": [3520, 9680, 22880], "cost": 14000,
        "desc": "A giant playroom where the toys bite back.",
        "props": ["block_tower", "teddy", "robot_toy", "gear_pile"],
        "mix": [{"id": "grump", "from": 0, "w": 3}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 8}, {"id": "splitter", "from": 10, "w": 5}, {"id": "chonk", "from": 20, "w": 8}, {"id": "medic", "from": 10, "w": 4}, {"id": "shell", "from": 10, "w": 5}, {"id": "goblin", "from": 10, "w": 2}],
        "elites": [55.0, 140.0, 250.0, 360.0], "hordes": [100.0, 300.0]},
    {"id": "clockwork_closet", "name": "Clockwork Closet", "biome": "toy", "tile_row": 6, "diff": 10.4, "bosses": ["slush_king", "conezilla", "boom_cloud"], "boss_kills": [3840, 10560, 24960], "cost": 16200, "tint": Color(1.06, 0.9, 0.76),
        "desc": "Ticking gears in every dusty corner.",
        "props": ["block_tower", "teddy", "robot_toy", "gear_pile"],
        "mix": [{"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 8}, {"id": "splitter", "from": 10, "w": 6}, {"id": "chonk", "from": 15, "w": 8}, {"id": "medic", "from": 10, "w": 5}, {"id": "shell", "from": 10, "w": 5}, {"id": "goblin", "from": 10, "w": 3}],
        "elites": [50.0, 130.0, 240.0, 350.0], "hordes": [95.0, 290.0]},
    {"id": "grand_gearworks", "name": "Grand Gearworks", "biome": "toy", "tile_row": 6, "diff": 11.4, "bosses": ["magma_golem", "slush_king", "boom_cloud"], "boss_kills": [4160, 11440, 27040], "cost": 18600, "tint": Color(0.72, 0.86, 1.06),
        "desc": "The great machine at the heart of playtime.",
        "props": ["block_tower", "teddy", "robot_toy", "gear_pile"],
        "mix": [{"id": "spitter", "from": 0, "w": 5}, {"id": "kaboom", "from": 0, "w": 9}, {"id": "splitter", "from": 5, "w": 6}, {"id": "chonk", "from": 10, "w": 9}, {"id": "medic", "from": 5, "w": 5}, {"id": "shell", "from": 5, "w": 6}, {"id": "goblin", "from": 5, "w": 3}],
        "elites": [45.0, 120.0, 230.0, 340.0], "hordes": [90.0, 280.0]},
    {"id": "cumulus_crossing", "name": "Cumulus Crossing", "biome": "sky", "tile_row": 7, "diff": 12.4, "bosses": ["kite_drake", "boom_cloud", "dune_maw"], "boss_kills": [4480, 12320, 29120], "cost": 21000,
        "desc": "Fluffy cloud bridges with a nasty bite.",
        "props": ["cloud_puff", "sky_balloon", "wind_vane", "kite_stack"],
        "mix": [{"id": "bumper", "from": 0, "w": 4}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 5}, {"id": "kaboom", "from": 0, "w": 7}, {"id": "mama", "from": 10, "w": 3}, {"id": "splitter", "from": 10, "w": 5}, {"id": "chonk", "from": 15, "w": 8}, {"id": "medic", "from": 10, "w": 5}, {"id": "shell", "from": 10, "w": 5}, {"id": "goblin", "from": 10, "w": 3}],
        "elites": [40.0, 110.0, 215.0, 320.0], "hordes": [85.0, 270.0]},
    {"id": "thunderhead_top", "name": "Thunderhead Top", "biome": "sky", "tile_row": 7, "diff": 13.4, "bosses": ["slush_king", "kite_drake", "conezilla"], "boss_kills": [4800, 13200, 31200], "cost": 23600, "tint": Color(0.78, 0.8, 1.08),
        "desc": "Storm clouds boil overhead. Watch the sky!",
        "props": ["cloud_puff", "sky_balloon", "wind_vane", "kite_stack"],
        "mix": [{"id": "bumper", "from": 0, "w": 5}, {"id": "zippy", "from": 0, "w": 5}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 8}, {"id": "mama", "from": 5, "w": 4}, {"id": "splitter", "from": 5, "w": 6}, {"id": "chonk", "from": 10, "w": 8}, {"id": "medic", "from": 10, "w": 5}, {"id": "shell", "from": 10, "w": 5}, {"id": "goblin", "from": 10, "w": 3}],
        "elites": [38.0, 105.0, 205.0, 310.0], "hordes": [80.0, 260.0]},
    {"id": "sky_citadel", "name": "Sky Citadel", "biome": "sky", "tile_row": 7, "diff": 14.4, "bosses": ["magma_golem", "boom_cloud", "kite_drake"], "boss_kills": [5120, 14080, 33280], "cost": 26400, "tint": Color(1.08, 0.96, 0.8),
        "desc": "The floating fortress of the Kite Drake.",
        "props": ["cloud_puff", "sky_balloon", "wind_vane", "kite_stack"],
        "mix": [{"id": "bumper", "from": 0, "w": 6}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 9}, {"id": "mama", "from": 0, "w": 5}, {"id": "splitter", "from": 5, "w": 6}, {"id": "chonk", "from": 8, "w": 9}, {"id": "medic", "from": 8, "w": 6}, {"id": "shell", "from": 8, "w": 6}, {"id": "goblin", "from": 8, "w": 3}],
        "elites": [35.0, 100.0, 200.0, 300.0], "hordes": [75.0, 250.0]},
    {"id": "castle_crypt", "name": "Castle Crypt", "biome": "castle", "tile_row": 8, "diff": 15.6, "bosses": ["king_wobble", "slush_king", "phantom_king"], "boss_kills": [5760, 15840, 37440], "cost": 29000,
        "desc": "Dusty castle hallways and rattling bones.",
        "props": ["candle", "armor_stand", "cobweb", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 6}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 9}, {"id": "mama", "from": 0, "w": 5}, {"id": "splitter", "from": 5, "w": 6}, {"id": "chonk", "from": 8, "w": 9}, {"id": "medic", "from": 8, "w": 6}, {"id": "shell", "from": 8, "w": 6}, {"id": "goblin", "from": 8, "w": 3}, {"id": "warden", "from": 25, "w": 2.5}],
        "elites": [33.0, 95.0, 190.0, 290.0], "hordes": [72.0, 240.0]},
    {"id": "haunted_halls", "name": "Haunted Halls", "biome": "castle", "tile_row": 8, "diff": 16.8, "bosses": ["slush_king", "kite_drake", "phantom_king"], "boss_kills": [6400, 17600, 41600], "cost": 32000, "tint": Color(0.70, 0.62, 1.0),
        "desc": "The portraits are watching you. So is everything else.",
        "props": ["candle", "armor_stand", "cobweb", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 6}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 9}, {"id": "mama", "from": 0, "w": 5}, {"id": "splitter", "from": 4, "w": 6}, {"id": "chonk", "from": 6, "w": 10}, {"id": "medic", "from": 6, "w": 6}, {"id": "shell", "from": 6, "w": 6}, {"id": "goblin", "from": 6, "w": 3}, {"id": "warden", "from": 20, "w": 3}],
        "elites": [30.0, 90.0, 180.0, 280.0], "hordes": [68.0, 230.0]},
    {"id": "throne_of_shadows", "name": "Throne of Shadows", "biome": "castle", "tile_row": 8, "diff": 18.0, "bosses": ["magma_golem", "boom_cloud", "phantom_king"], "boss_kills": [7040, 19360, 45760], "cost": 35000, "tint": Color(1.0, 0.78, 0.9),
        "desc": "The Phantom King waits on his broken throne.",
        "props": ["candle", "armor_stand", "cobweb", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 10}, {"id": "mama", "from": 0, "w": 6}, {"id": "splitter", "from": 3, "w": 6}, {"id": "chonk", "from": 5, "w": 10}, {"id": "medic", "from": 5, "w": 7}, {"id": "shell", "from": 5, "w": 7}, {"id": "goblin", "from": 5, "w": 3}, {"id": "warden", "from": 15, "w": 3.5}],
        "elites": [28.0, 85.0, 175.0, 270.0], "hordes": [64.0, 220.0]},
    {"id": "gumdrop_gulch", "name": "Gumdrop Gulch", "biome": "candy", "tile_row": 9, "diff": 19.2, "bosses": ["boom_cloud", "magma_golem", "phantom_king"], "boss_kills": [7500, 21000, 50000], "cost": 38000, "tint": Color(1.0, 0.92, 0.97),
        "desc": "A pastel valley where the hills are frosted and sticky.",
        "props": ["lollipop", "candy_cane", "gum_arch", "cake_slice"],
        "mix": [{"id": "bumper", "from": 0, "w": 6}, {"id": "spitter", "from": 0, "w": 6}, {"id": "kaboom", "from": 0, "w": 9}, {"id": "mama", "from": 0, "w": 5}, {"id": "splitter", "from": 3, "w": 6}, {"id": "chonk", "from": 5, "w": 10}, {"id": "medic", "from": 5, "w": 6}, {"id": "shell", "from": 5, "w": 7}, {"id": "goblin", "from": 4, "w": 3}, {"id": "warden", "from": 12, "w": 3.5}],
        "elites": [27.0, 82.0, 170.0, 265.0], "hordes": [62.0, 215.0]},
    {"id": "licorice_labyrinth", "name": "Licorice Labyrinth", "biome": "candy", "tile_row": 9, "diff": 20.4, "bosses": ["magma_golem", "phantom_king", "boom_cloud"], "boss_kills": [8000, 22500, 53000], "cost": 41000, "tint": Color(0.93, 0.86, 1.0),
        "desc": "Twisting black-vine walls under a sherbet sky.",
        "props": ["lollipop", "candy_cane", "gum_arch", "cake_slice"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 10}, {"id": "mama", "from": 0, "w": 6}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 10}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 7}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 10, "w": 3.5}],
        "elites": [26.0, 80.0, 165.0, 260.0], "hordes": [60.0, 210.0]},
    {"id": "sugar_spire", "name": "Sugar Spire", "biome": "candy", "tile_row": 9, "diff": 21.6, "bosses": ["phantom_king", "boom_cloud", "cupcake_colossus"], "boss_kills": [8600, 24000, 57000], "cost": 44000, "tint": Color(1.0, 0.95, 0.9),
        "desc": "The Cupcake Colossus rules from the top of the sweetest tower.",
        "props": ["lollipop", "candy_cane", "gum_arch", "cake_slice"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 11}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 8}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 8, "w": 4}],
        "elites": [25.0, 78.0, 160.0, 255.0], "hordes": [58.0, 205.0]},
    {"id": "crater_cove", "name": "Crater Cove", "biome": "moon", "tile_row": 10, "diff": 22.8, "bosses": ["boom_cloud", "phantom_king", "cupcake_colossus"], "boss_kills": [9200, 25800, 61000], "cost": 26000, "tint": Color(0.85, 0.9, 1.0),
        "desc": "A quiet crater colony at the edge of the map.",
        "props": ["moon_rock", "flag_moon", "rover", "star_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 6}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 10}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 8}, {"id": "spark", "from": 6, "w": 5}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 8, "w": 4}],
        "elites": [25.0, 78.0, 160.0, 255.0], "hordes": [58.0, 205.0]},
    {"id": "starfield_ridge", "name": "Starfield Ridge", "biome": "moon", "tile_row": 10, "diff": 24.0, "bosses": ["magma_golem", "phantom_king", "boom_cloud"], "boss_kills": [9800, 27500, 65000], "cost": 29000, "tint": Color(0.92, 0.86, 1.05),
        "desc": "A silver ridge under a sky full of falling stars.",
        "props": ["moon_rock", "flag_moon", "rover", "star_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 7}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 3, "w": 11}, {"id": "medic", "from": 3, "w": 7}, {"id": "shell", "from": 3, "w": 8}, {"id": "spark", "from": 4, "w": 6}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 6, "w": 4}],
        "elites": [24.0, 76.0, 155.0, 250.0], "hordes": [56.0, 200.0]},
    {"id": "eclipse_core", "name": "Eclipse Core", "biome": "moon", "tile_row": 10, "diff": 25.2, "bosses": ["cupcake_colossus", "phantom_king", "star_devourer"], "boss_kills": [10400, 29200, 69000], "cost": 32000, "tint": Color(0.95, 0.8, 1.05),
        "desc": "The Star Devourer waits in the dark heart of the eclipse.",
        "props": ["moon_rock", "flag_moon", "rover", "star_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 8}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 3, "w": 11}, {"id": "medic", "from": 3, "w": 7}, {"id": "shell", "from": 3, "w": 8}, {"id": "spark", "from": 3, "w": 7}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 5, "w": 4}],
        "elites": [23.0, 74.0, 150.0, 245.0], "hordes": [55.0, 198.0]},
    {"id": "glitter_grotto", "name": "Glitter Grotto", "biome": "crystal", "tile_row": 11, "diff": 26.4, "bosses": ["boom_cloud", "phantom_king", "star_devourer"], "boss_kills": [11000, 30800, 73000], "cost": 32000, "tint": Color(0.9, 0.96, 1.06),
        "desc": "A glowing cave of humming crystals at the edge of the moon.",
        "props": ["ice_crystal", "star_crystal", "moon_rock", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 6}, {"id": "geode", "from": 0, "w": 6}, {"id": "lancer", "from": 3, "w": 5}, {"id": "spark", "from": 6, "w": 5}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 10}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 8}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 8, "w": 4}],
        "elites": [22.0, 72.0, 148.0, 240.0], "hordes": [54.0, 196.0]},
    {"id": "geode_gardens", "name": "Geode Gardens", "biome": "crystal", "tile_row": 11, "diff": 27.9, "bosses": ["cupcake_colossus", "star_devourer", "crystal_queen"], "boss_kills": [11600, 32400, 77000], "cost": 35000, "tint": Color(0.96, 0.9, 1.08),
        "desc": "Crystal gardens grown around the Queen's throne.",
        "props": ["ice_crystal", "star_crystal", "moon_rock", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 6}, {"id": "geode", "from": 0, "w": 7}, {"id": "lancer", "from": 3, "w": 6}, {"id": "spark", "from": 6, "w": 5}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 10}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 8}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 8, "w": 4}],
        "elites": [21.0, 70.0, 144.0, 235.0], "hordes": [52.0, 192.0]},
    {"id": "prism_palace", "name": "Prism Palace", "biome": "crystal", "tile_row": 11, "diff": 29.5, "bosses": ["star_devourer", "phantom_king", "crystal_queen"], "boss_kills": [12200, 34000, 81000], "cost": 38000, "tint": Color(1.0, 0.97, 1.05),
        "desc": "The Crystal Queen rules from a palace of living light.",
        "props": ["ice_crystal", "star_crystal", "moon_rock", "ghost_crystal"],
        "mix": [{"id": "bumper", "from": 0, "w": 7}, {"id": "spitter", "from": 0, "w": 7}, {"id": "kaboom", "from": 0, "w": 11}, {"id": "mama", "from": 0, "w": 6}, {"id": "ghoul", "from": 0, "w": 6}, {"id": "geode", "from": 0, "w": 7}, {"id": "lancer", "from": 3, "w": 6}, {"id": "spark", "from": 6, "w": 5}, {"id": "splitter", "from": 2, "w": 6}, {"id": "chonk", "from": 4, "w": 10}, {"id": "medic", "from": 4, "w": 7}, {"id": "shell", "from": 4, "w": 8}, {"id": "goblin", "from": 3, "w": 3}, {"id": "warden", "from": 7, "w": 5}],
        "elites": [20.0, 68.0, 140.0, 230.0], "hordes": [50.0, 188.0]},
]

static func stage(id: String) -> Dictionary:
    for s in STAGES:
        if s["id"] == id:
            return s
    return STAGES[0]

static func stage_index(id: String) -> int:
    for i in STAGES.size():
        if STAGES[i]["id"] == id:
            return i
    return 0

## Odyssey legs: one stage per biome (the biome's last stage, i.e. its hardest).
static func odyssey_legs() -> int:
    return ODYSSEY_BIOMES.size()

static func odyssey_leg_stage(leg: int) -> String:
    var bio: String = str(ODYSSEY_BIOMES[posmod(leg, ODYSSEY_BIOMES.size())])
    var out: String = str(STAGES[0]["id"])
    for st in STAGES:
        if str(st.get("biome", "grass")) == bio:
            out = str(st["id"])
    return out

# ---------------------------------------------------------------- gear
const GEAR_ORDER := ["blaster", "reload", "sneakers", "vitamins", "lucky", "coinjar", "magnetrig", "angel"]
const GEAR := {
    "blaster": {"name": "Blaster Training", "icon": "p_muscle", "max": 14, "base": 60, "text": "+3% weapon damage", "color": Color("e84a4a")},
    "reload": {"name": "Quick Reload", "icon": "p_trigger", "max": 14, "base": 70, "text": "+2.5% attack speed", "color": Color("ff7a3c")},
    "sneakers": {"name": "Sneakers", "icon": "p_boots", "max": 12, "base": 70, "text": "+2% move speed", "color": Color("4fc38a")},
    "vitamins": {"name": "Vitamins", "icon": "p_iron", "max": 14, "base": 50, "text": "+8 max HP", "color": Color("e8506f")},
    "lucky": {"name": "Lucky Charm", "icon": "p_clover", "max": 10, "base": 110, "text": "+1% crit chance", "color": Color("4fb85a")},
    "coinjar": {"name": "Coin Jar", "icon": "p_purse", "max": 14, "base": 90, "text": "+5% coins earned", "color": Color("e8a83c")},
    "magnetrig": {"name": "Magnet Rig", "icon": "p_magnet", "max": 12, "base": 50, "text": "+4% pickup radius", "color": Color("d94a5a")},
    "angel": {"name": "Guardian Angel", "icon": "nav_achieve", "max": 2, "base": 3000, "text": "+1 revive per run", "color": Color("ffd23f")},
}

static func gear_cost(id: String, lvl: int) -> int:
    return int(round(float(GEAR[id]["base"]) * pow(1.26, float(lvl)) / 10.0)) * 10

# ---------------------------------------------------------------- trinkets
static var TRINKET_ORDER := ["lucky_cat", "bubble_wrap", "head_start", "snack_pack", "magnet_charm", "piggy_bank",
    "clover_chain", "iron_shell", "scope_sight", "zoom_springs"]
static var TRINKETS := {
    "lucky_cat": {"name": "Lucky Cat", "icon": "trinket:lucky_cat", "text": "+1 reroll each run", "color": Color("ffd23f"), "source": "Achievement: Evolution!"},
    "bubble_wrap": {"name": "Bubble Wrap", "icon": "trinket:bubble_wrap", "text": "Blocks the first hit each run", "color": Color("8fd0ff"), "source": "Achievement: Park Cleaner"},
    "head_start": {"name": "Head Start", "icon": "trinket:head_start", "text": "Start runs at level 2", "color": Color("ff9f43"), "source": "Achievement: Full Loadout"},
    "snack_pack": {"name": "Snack Pack", "icon": "trinket:snack_pack", "text": "Start with Warm Cocoa Lv1", "color": Color("c97a4a"), "source": "Chests"},
    "magnet_charm": {"name": "Magnet Charm", "icon": "trinket:magnet_charm", "text": "Start with Magnet Pal Lv1", "color": Color("d94a5a"), "source": "Chests"},
    "piggy_bank": {"name": "Piggy Bank", "icon": "trinket:piggy_bank", "text": "+10% coins", "color": Color("e8a83c"), "source": "Chests"},
    "clover_chain": {"name": "Clover Chain", "icon": "trinket:clover_chain", "text": "Start with Lucky Clover Lv1", "color": Color("4fb85a"), "source": "Chests"},
    "iron_shell": {"name": "Iron Shell", "icon": "trinket:iron_shell", "text": "Start with Hard Hat Lv1", "color": Color("f2b03c"), "source": "Chests"},
    "scope_sight": {"name": "Scope Sight", "icon": "trinket:scope_sight", "text": "Start with Scope Lens Lv1", "color": Color("4f9fe0"), "source": "Chests"},
    "zoom_springs": {"name": "Zoom Springs", "icon": "trinket:zoom_springs", "text": "Start with Zoom Boots Lv1", "color": Color("4fc38a"), "source": "Chests"},
    "crown": {"name": "Sugarpocalypse Crown", "icon": "trinket:crown", "text": "INSANELY OP: +50% dmg, +40% HP, +20% attack speed, +2 rerolls, +2 revives, +25% coins & XP", "color": Color("ffd23f"), "source": "Clear Sugar Spire (the ending)"},
}
## Trinkets that grant a starting passive at Lv 1 (applied in player.setup).
static var TRINKET_PASSIVE := {"snack_pack": "cocoa", "magnet_charm": "magnet", "clover_chain": "clover", "iron_shell": "hat", "scope_sight": "scope", "zoom_springs": "boots"}

# ---------------------------------------------------------------- chests
const CHEST_ORDER := ["wood", "silver", "gold"]
const CHESTS := {
    "wood": {"name": "Wooden Crate", "kit": "chest_wood", "cost": 250, "color": Color("b7773c"),
        "odds": "Coins 65% - Gear 30% - Trinket 5%",
        "coins": [60, 150], "gear": [1, 1], "p_gear": 0.30, "p_trinket": 0.05, "p_voucher": 0.0},
    "silver": {"name": "Silver Chest", "kit": "chest_silver", "cost": 700, "color": Color("8a9bb8"),
        "odds": "Coins 40% - Gear 40% - Trinket 15% - Hero 5%",
        "coins": [180, 380], "gear": [1, 2], "p_gear": 0.40, "p_trinket": 0.15, "p_voucher": 0.05},
    "gold": {"name": "Golden Chest", "kit": "chest_gold", "cost": 1800, "color": Color("ffd23f"),
        "odds": "Coins 25% - Gear 35% - Trinket 25% - Hero 15%",
        "coins": [450, 800], "gear": [2, 4], "p_gear": 0.35, "p_trinket": 0.25, "p_voucher": 0.15},
}

# ---------------------------------------------------------------- missions
const MISSION_TEMPLATES := [
    {"id": "kills", "icon": "ui_skull", "text": "Pop %d enemies", "stat": "kills", "min": 250, "max": 500, "reward": 100, "step": 50},
    {"id": "coins", "icon": "p_purse", "text": "Pick up %d coins", "stat": "coins_picked", "min": 250, "max": 600, "reward": 100, "step": 50},
    {"id": "survive", "icon": "ui_clock", "text": "Survive %d minutes in one run", "stat": "max_time", "min": 4, "max": 7, "reward": 110, "scale": 60, "step": 1},
    {"id": "runs", "icon": "nav_play", "text": "Finish %d runs", "stat": "runs", "min": 2, "max": 3, "reward": 90, "step": 1},
    {"id": "elites", "icon": "nav_achieve", "text": "Pop %d elites", "stat": "elites", "min": 4, "max": 8, "reward": 110, "step": 1},
    {"id": "level", "icon": "ui_star", "text": "Reach level %d in one run", "stat": "max_level", "min": 10, "max": 14, "reward": 105, "step": 1},
    {"id": "chests", "icon": "nav_chest", "text": "Open %d chests", "stat": "chests_opened", "min": 1, "max": 2, "reward": 95, "step": 1},
    {"id": "bosses", "icon": "ui_skull", "text": "Defeat %d stage bosses", "stat": "boss_kills", "min": 1, "max": 2, "reward": 130, "step": 1},
    {"id": "weapons", "icon": "w_gumdrop", "text": "Own %d weapons in one run", "stat": "max_weapons", "min": 4, "max": 5, "reward": 100, "step": 1},
    {"id": "gems", "icon": "p_brain", "text": "Collect %d XP gems", "stat": "gems", "min": 150, "max": 300, "reward": 95, "step": 25},
    {"id": "upgrades", "icon": "nav_upgrade", "text": "Take %d upgrades in one run", "stat": "max_upgrades", "min": 8, "max": 12, "reward": 100, "step": 1},
    {"id": "bombs", "icon": "ui_bomb", "text": "Use %d bombs", "stat": "bombs", "min": 2, "max": 3, "reward": 90, "step": 1},
]
const MISSION_BONUS := 150

static func mission_template(id: String) -> Dictionary:
    for m in MISSION_TEMPLATES:
        if m["id"] == id:
            return m
    return MISSION_TEMPLATES[0]

# ---------------------------------------------------------------- achievements
const ACH_ORDER := ["first_steps", "pop_100", "pop_1000", "pop_10000", "coins_1000", "big_spender", "level_10", "level_25", "evolve", "full_loadout",
    "clear_clover_park", "clear_brick_boulevard", "clear_sunny_dunes", "clear_frosty_fjord", "clear_cinder_cone",
    "clear_moonlit_meadow", "clear_midnight_boulevard", "clear_scorched_dunes", "clear_blizzard_fjord", "clear_inferno_peak",
    "clear_mushroom_marsh", "clear_glowcap_grotto", "clear_mycelium_core",
    "clear_toybox_terrace", "clear_clockwork_closet", "clear_gearworks", "ascender",
    "clear_cumulus_crossing", "clear_thunderhead_top", "clear_sky_citadel", "asc_10",
    "clear_castle_crypt", "clear_haunted_halls", "clear_throne_shadows",
    "overdriver", "chaos_clear", "daily_daredevil", "train_10", "rebirth_1",
    "medal_gold", "mastery_10", "gauntlet", "item_hoarder", "item_maxed", "weapon_master",
    "hero_collector", "chest_15", "boss_10", "daily_all",
    "fusion_master", "pact_bearer", "asc_15", "sandbox",
    "clear_gumdrop_gulch", "clear_licorice_labyrinth", "clear_sugar_spire",
    "quest_master", "reliquary", "trinket_master", "rumble_regular", "starter_collector", "crown_jewel",
    "clear_crater_cove", "clear_starfield_ridge", "clear_eclipse_core", "rush_silver", "rush_gold", "gold_5", "synergist",
    "clear_glitter_grotto", "clear_geode_gardens", "clear_prism_palace"]

const ACHIEVEMENTS := {
    "first_steps": {"name": "Hello, Horde", "text": "Finish your first run", "icon": "nav_play", "reward": 100, "stat": "runs", "need": 1.0},
    "pop_100": {"name": "Pop!", "text": "Pop 100 enemies", "icon": "ui_skull", "reward": 100, "stat": "kills", "need": 100.0},
    "pop_1000": {"name": "Pop Star", "text": "Pop 1,000 enemies", "icon": "ui_skull", "reward": 250, "stat": "kills", "need": 1000.0},
    "pop_10000": {"name": "Exterminator", "text": "Pop 10,000 enemies", "icon": "ui_skull", "reward": 600, "stat": "kills", "need": 10000.0},
    "coins_1000": {"name": "Coin Collector", "text": "Earn 1,000 coins", "icon": "p_purse", "reward": 100, "stat": "coins_earned", "need": 1000.0},
    "big_spender": {"name": "Big Spender", "text": "Spend 3,000 coins", "icon": "p_purse", "reward": 250, "stat": "coins_spent", "need": 3000.0},
    "level_10": {"name": "Double Digits", "text": "Reach level 10 in a run", "icon": "ui_star", "reward": 100, "stat": "best_level", "need": 10.0},
    "level_25": {"name": "Overachiever", "text": "Reach level 25 in a run", "icon": "ui_star", "reward": 300, "stat": "best_level", "need": 25.0},
    "evolve": {"name": "Evolution!", "text": "Evolve a weapon", "icon": "w_spire", "reward": 250, "stat": "evolutions", "need": 1.0, "trinket": "lucky_cat"},
    "full_loadout": {"name": "Full Loadout", "text": "Hold 6 weapons in one run", "icon": "w_gumdrop", "reward": 250, "stat": "max_weapons", "need": 6.0, "trinket": "head_start"},
    "clear_clover_park": {"name": "Park Cleaner", "text": "Clear Clover Park", "icon": "nav_stage", "reward": 150, "stage": "clover_park", "trinket": "bubble_wrap"},
    "clear_brick_boulevard": {"name": "Traffic Stopper", "text": "Clear Brick Boulevard", "icon": "nav_stage", "reward": 250, "stage": "brick_boulevard"},
    "clear_sunny_dunes": {"name": "Dune Rider", "text": "Clear Sunny Dunes", "icon": "nav_stage", "reward": 350, "stage": "sunny_dunes"},
    "clear_frosty_fjord": {"name": "Fjord Fighter", "text": "Clear Frosty Fjord", "icon": "nav_stage", "reward": 450, "stage": "frosty_fjord"},
    "clear_cinder_cone": {"name": "Ash Kicker", "text": "Clear Cinder Cone", "icon": "nav_stage", "reward": 600, "stage": "cinder_cone"},
    "clear_moonlit_meadow": {"name": "Meadow Master", "text": "Clear Moonlit Meadow", "icon": "nav_stage", "reward": 700, "stage": "moonlit_meadow"},
    "clear_midnight_boulevard": {"name": "Night Rider", "text": "Clear Midnight Boulevard", "icon": "nav_stage", "reward": 800, "stage": "midnight_boulevard"},
    "clear_scorched_dunes": {"name": "Dune Breaker", "text": "Clear Scorched Dunes", "icon": "nav_stage", "reward": 900, "stage": "scorched_dunes"},
    "clear_blizzard_fjord": {"name": "Frost Buster", "text": "Clear Blizzard Fjord", "icon": "nav_stage", "reward": 1000, "stage": "blizzard_fjord"},
    "clear_inferno_peak": {"name": "Inferno Tamer", "text": "Clear Inferno Peak", "icon": "nav_stage", "reward": 1200, "stage": "inferno_peak"},
    "clear_mushroom_marsh": {"name": "Marsh Mallow", "text": "Clear Mushroom Marsh", "icon": "nav_stage", "reward": 1300, "stage": "mushroom_marsh"},
    "clear_glowcap_grotto": {"name": "Glow Getter", "text": "Clear Glowcap Grotto", "icon": "nav_stage", "reward": 1400, "stage": "glowcap_grotto"},
    "clear_mycelium_core": {"name": "Fungus Among Us", "text": "Clear Mycelium Core", "icon": "nav_stage", "reward": 1500, "stage": "mycelium_core"},
    "clear_toybox_terrace": {"name": "Playtime's Over", "text": "Clear Toybox Terrace", "icon": "nav_stage", "reward": 1600, "stage": "toybox_terrace"},
    "clear_clockwork_closet": {"name": "Spring Cleaning", "text": "Clear Clockwork Closet", "icon": "nav_stage", "reward": 1700, "stage": "clockwork_closet"},
    "clear_gearworks": {"name": "Master Mechanic", "text": "Clear Grand Gearworks", "icon": "nav_stage", "reward": 1800, "stage": "grand_gearworks"},
    "clear_cumulus_crossing": {"name": "Cloud Walker", "text": "Clear Cumulus Crossing", "icon": "nav_stage", "reward": 1900, "stage": "cumulus_crossing"},
    "clear_thunderhead_top": {"name": "Storm Chaser", "text": "Clear Thunderhead Top", "icon": "nav_stage", "reward": 2000, "stage": "thunderhead_top"},
    "clear_sky_citadel": {"name": "Sky Breaker", "text": "Clear Sky Citadel", "icon": "nav_stage", "reward": 2200, "stage": "sky_citadel"},
    "clear_castle_crypt": {"name": "Crypt Creeper", "text": "Clear Castle Crypt", "icon": "nav_stage", "reward": 2300, "stage": "castle_crypt"},
    "clear_haunted_halls": {"name": "Ghost Buster", "text": "Clear Haunted Halls", "icon": "nav_stage", "reward": 2400, "stage": "haunted_halls"},
    "clear_throne_shadows": {"name": "Shadow Monarch", "text": "Clear Throne of Shadows", "icon": "nav_stage", "reward": 2500, "stage": "throne_of_shadows"},
    "ascender": {"name": "Ascender", "text": "Clear any stage at Ascension 3+", "icon": "ui_star", "reward": 800, "stat": "asc_best", "need": 3.0},
    "asc_10": {"name": "Ten Times the Trouble", "text": "Clear any stage at Ascension 10", "icon": "ui_star", "reward": 1200, "stat": "asc_best", "need": 10.0},
    "overdriver": {"name": "Overdriver", "text": "Survive 3 minutes in Overdrive", "icon": "ui_clock", "reward": 400, "stat": "best_od", "need": 180.0},
    "chaos_clear": {"name": "Chaos Theory", "text": "Clear a stage in Chaos Mode", "icon": "ui_skull", "reward": 300, "stat": "chaos_clears", "need": 1.0},
    "daily_daredevil": {"name": "Daredevil", "text": "Win a Daily Challenge", "icon": "nav_mission", "reward": 250, "stat": "daily_runs", "need": 1.0},
    "train_10": {"name": "Coach's Pet", "text": "Train any hero to Lv 10", "icon": "nav_upgrade", "reward": 300, "stat": "training_max", "need": 10.0},
    "rebirth_1": {"name": "Born Again", "text": "Rebirth once", "icon": "ui_star", "reward": 500, "special": "rebirth"},
    "medal_gold": {"name": "Gold Standard", "text": "Earn a Gold medal on any stage", "icon": "ui_star", "reward": 400, "special": "gold_medal"},
    "mastery_10": {"name": "Best Friends", "text": "Reach hero mastery Lv 10", "icon": "nav_hero", "reward": 500, "stat": "mastery_max", "need": 10.0},
    "gauntlet": {"name": "Gauntlet Runner", "text": "Win the Boss Rush Gauntlet", "icon": "ui_bomb", "reward": 500, "stat": "rush_wins", "need": 1.0},
    "item_hoarder": {"name": "Hoarder", "text": "Own 20 different items", "icon": "i_ring", "reward": 400, "stat": "items_owned", "need": 20.0},
    "item_maxed": {"name": "Perfect Gear", "text": "Fuse any item to Lv 100", "icon": "i_armor", "reward": 600, "stat": "item_max_level", "need": 100.0},
    "weapon_master": {"name": "Weapon Master", "text": "Reach weapon mastery Lv 5 with any weapon", "icon": "w_top", "reward": 600, "stat": "wm_max", "need": 5.0},
    "hero_collector": {"name": "Full Roster", "text": "Unlock all heroes", "icon": "nav_hero", "reward": 500, "special": "all_heroes"},
    "chest_15": {"name": "Treasure Hunter", "text": "Open 15 chests", "icon": "nav_chest", "reward": 250, "stat": "chests_opened", "need": 15.0},
    "boss_10": {"name": "Boss Slayer", "text": "Defeat 10 bosses", "icon": "nav_achieve", "reward": 350, "stat": "boss_kills", "need": 10.0},
    "daily_all": {"name": "Daily Devotee", "text": "Claim all 3 daily missions", "icon": "ui_check", "reward": 150, "stat": "dailies_done", "need": 1.0},
    "fusion_master": {"name": "Fusion Master", "text": "Fuse two evolved weapons", "icon": "w_spire", "reward": 400, "stat": "fusions", "need": 1.0},
    "pact_bearer": {"name": "Pact Bearer", "text": "Hold all 4 blood pacts in one run", "icon": "ui_skull", "reward": 500, "stat": "pacts_max", "need": 4.0},
    "asc_15": {"name": "Fifteen Layers Deep", "text": "Clear any stage at Ascension 15", "icon": "ui_star", "reward": 1500, "stat": "asc_best", "need": 15.0},
    "sandbox": {"name": "Mad Scientist", "text": "Try a SANDBOX run", "icon": "nav_play", "reward": 150, "stat": "sandbox_runs", "need": 1.0},
    "clear_gumdrop_gulch": {"name": "Sweet Tooth", "text": "Clear Gumdrop Gulch", "icon": "nav_stage", "reward": 2600, "stage": "gumdrop_gulch"},
    "clear_licorice_labyrinth": {"name": "Twist of Fate", "text": "Clear Licorice Labyrinth", "icon": "nav_stage", "reward": 2700, "stage": "licorice_labyrinth"},
    "clear_sugar_spire": {"name": "Sugar Slayer", "text": "Clear Sugar Spire", "icon": "nav_stage", "reward": 2800, "stage": "sugar_spire"},
    "quest_master": {"name": "Quest Master", "text": "Complete the whole Quest Line", "icon": "ui_check", "reward": 750, "special": "quests_all"},
    "reliquary": {"name": "Reliquary", "text": "Hold 4 relics in one run", "icon": "relic:crit_lens", "reward": 450, "stat": "relics_max", "need": 4.0},
    "trinket_master": {"name": "Trinket Tinker", "text": "Upgrade any trinket to Lv 3", "icon": "trinket:lucky_cat", "reward": 500, "stat": "trinket_lv_max", "need": 3.0},
    "rumble_regular": {"name": "Rumble Regular", "text": "Win Clover Park Rumble 5 times", "icon": "p_clover", "reward": 400, "stat": "rumble_wins", "need": 5.0},
    "starter_collector": {"name": "Starter Collector", "text": "Win runs with 8 different starter weapons", "icon": "w_gumdrop", "reward": 600, "special": "starter_8"},
    "crown_jewel": {"name": "Crown Jewel", "text": "Equip the Sugarpocalypse Crown", "icon": "trinket:crown", "reward": 1000, "special": "crown_eq"},
    "clear_crater_cove": {"name": "Moonwalker", "text": "Clear Crater Cove", "icon": "nav_stage", "reward": 2900, "stage": "crater_cove"},
    "clear_starfield_ridge": {"name": "Ridge Runner", "text": "Clear Starfield Ridge", "icon": "nav_stage", "reward": 3000, "stage": "starfield_ridge"},
    "clear_eclipse_core": {"name": "Eclipse Breaker", "text": "Clear Eclipse Core", "icon": "nav_stage", "reward": 3200, "stage": "eclipse_core"},
    "rush_silver": {"name": "Silver Rush", "text": "Win the Silver Boss Rush", "icon": "ui_bomb", "reward": 900, "special": "rush_silver"},
    "rush_gold": {"name": "Gold Rush", "text": "Win the Gold Boss Rush", "icon": "ui_bomb", "reward": 1600, "special": "rush_gold"},
    "gold_5": {"name": "Medal Cabinet", "text": "Earn Gold medals on 5 stages", "icon": "ui_star", "reward": 700, "special": "gold_medals_5"},
    "synergist": {"name": "Synergist", "text": "Trigger a relic synergy in a run", "icon": "relic:crit_lens", "reward": 450, "stat": "synergies_max", "need": 1.0},
    "clear_glitter_grotto": {"name": "Crystal Clear", "text": "Clear Glitter Grotto", "icon": "nav_stage", "reward": 3300, "stage": "glitter_grotto"},
    "clear_geode_gardens": {"name": "Geode Getter", "text": "Clear Geode Gardens", "icon": "nav_stage", "reward": 3500, "stage": "geode_gardens"},
    "clear_prism_palace": {"name": "Queen Slayer", "text": "Clear Prism Palace", "icon": "nav_stage", "reward": 4000, "stage": "prism_palace"},
}

# ---------------------------------------------------------------- relics (minor run-long rewards from mini-bosses)
static var RELIC_ORDER := ["whetstone", "wind_charm", "magnet_stone", "coin_charm", "scholar_eye", "bubble_plate", "regen_root", "crit_lens", "quick_clock", "static_coil", "vamp_fangs", "mystic_die", "taffy_core", "sugar_rush", "golden_spoon", "iron_cupcake"]
static var RELICS := {
    "whetstone": {"name": "Whetstone Shard", "icon": "relic:whetstone", "desc": "+10% damage for the rest of the run", "dmg": 1.10},
    "wind_charm": {"name": "Wind Charm", "icon": "relic:wind_charm", "desc": "+8% move speed for the rest of the run", "spd": 1.08},
    "magnet_stone": {"name": "Magnet Stone", "icon": "relic:magnet_stone", "desc": "+40% pickup range for the rest of the run", "pickup": 1.40},
    "coin_charm": {"name": "Coin Charm", "icon": "relic:coin_charm", "desc": "+15% coins for the rest of the run", "coin": 1.15},
    "scholar_eye": {"name": "Scholar Eye", "icon": "relic:scholar_eye", "desc": "+15% XP for the rest of the run", "xp": 1.15},
    "bubble_plate": {"name": "Bubble Plate", "icon": "relic:bubble_plate", "desc": "+2 armor for the rest of the run", "armor": 2.0},
    "regen_root": {"name": "Regen Root", "icon": "relic:regen_root", "desc": "+0.6 HP/s regen for the rest of the run", "regen": 0.6},
    "crit_lens": {"name": "Crit Lens", "icon": "relic:crit_lens", "desc": "+5% crit chance for the rest of the run", "crit": 0.05},
    "quick_clock": {"name": "Quick Clock", "icon": "relic:quick_clock", "desc": "+8% attack speed for the rest of the run", "aspd": 1.08},
    "static_coil": {"name": "Static Coil", "icon": "relic:static_coil", "desc": "Every 10s zaps up to 3 nearby foes (60 dmg)", "proc": "static_coil"},
    "vamp_fangs": {"name": "Vamp Fangs", "icon": "relic:vamp_fangs", "desc": "+2% of damage dealt heals you", "leech": 0.02},
    "mystic_die": {"name": "Mystic Die", "icon": "relic:mystic_die", "desc": "+1 level-up reroll", "reroll": 1},
    "taffy_core": {"name": "Taffy Core", "icon": "relic:taffy_core", "desc": "+6% damage, +6% attack speed", "dmg": 1.06, "aspd": 1.06},
    "sugar_rush": {"name": "Sugar Rush", "icon": "relic:sugar_rush", "desc": "+10% move speed, +10% pickup range", "spd": 1.10, "pickup": 1.10},
    "golden_spoon": {"name": "Golden Spoon", "icon": "relic:golden_spoon", "desc": "+20% coins, +8% XP", "coin": 1.20, "xp": 1.08},
    "iron_cupcake": {"name": "Iron Cupcake", "icon": "relic:iron_cupcake", "desc": "+1 armor, +0.4 HP/s regen", "armor": 1.0, "regen": 0.4},
}

## Selectable titles (earned with achievements, shown on the title screen + results).
const TITLES := [
    {"id": "sweet", "name": "Sugar Slayer", "ach": "clear_sugar_spire"},
    {"id": "eclipse", "name": "Eclipse Breaker", "ach": "clear_eclipse_core"},
    {"id": "moon", "name": "Moonwalker", "ach": "clear_crater_cove"},
    {"id": "quest", "name": "Quest Master", "ach": "quest_master"},
    {"id": "rumble", "name": "Rumble Regular", "ach": "rumble_regular"},
    {"id": "start", "name": "Starter Collector", "ach": "starter_collector"},
    {"id": "crown", "name": "Crown Jewel", "ach": "crown_jewel"},
    {"id": "asc", "name": "Ascender", "ach": "ascender"},
]

## Relic synergies: owning both relics of a pair grants an extra run-long bonus.
static var RELIC_SYNERGIES := [
    {"id": "stormcrown", "name": "Storm Crown", "a": "static_coil", "b": "crit_lens", "desc": "+15% attack speed", "aspd": 1.15},
    {"id": "bloodstone", "name": "Bloodstone", "a": "vamp_fangs", "b": "regen_root", "desc": "+0.6 HP/s regen", "regen": 0.6},
    {"id": "gilded", "name": "Gilded Pact", "a": "coin_charm", "b": "scholar_eye", "desc": "+10% damage", "dmg": 1.10},
    {"id": "ironwill", "name": "Iron Will", "a": "bubble_plate", "b": "magnet_stone", "desc": "+15% pickup range", "pickup": 1.15},
    {"id": "sweetfire", "name": "Sweet Fire", "a": "taffy_core", "b": "quick_clock", "desc": "+10% attack speed", "aspd": 1.10},
    {"id": "fleetfoot", "name": "Fleet Foot", "a": "sugar_rush", "b": "wind_charm", "desc": "+10% move speed", "spd": 1.10},
    {"id": "midas", "name": "Midas Feast", "a": "golden_spoon", "b": "coin_charm", "desc": "+15% coins", "coin": 1.15},
    {"id": "fortified", "name": "Fortified", "a": "iron_cupcake", "b": "bubble_plate", "desc": "+1 armor", "armor": 1.0},
]

## Weekly rotating event: applied to the Weekly Challenge run, deterministic per week.
const WEVENTS := [
    {"id": "swarm", "name": "SWARM WEEK", "desc": "+25% enemy density", "spawn": 1.25, "coins": 1.15},
    {"id": "bounty", "name": "BOUNTY WEEK", "desc": "+35% coins from everything", "coins": 1.35},
    {"id": "rushhour", "name": "RUSH HOUR WEEK", "desc": "Enemies 15% faster, +25% coins", "espd": 1.15, "coins": 1.25},
    {"id": "tank", "name": "TANK WEEK", "desc": "Enemies +20% HP, +40% coins", "ehp": 1.20, "coins": 1.40},
    {"id": "golden", "name": "GOLDEN WEEK", "desc": "+60% coins, enemies +10% HP", "coins": 1.60, "ehp": 1.10},
    {"id": "tide", "name": "ENDLESS TIDE WEEK", "desc": "+45% enemy density, enemies -10% HP, +20% coins", "spawn": 1.45, "ehp": 0.90, "coins": 1.20},
]

## Daily event rotation (v0.38): one deterministic modifier applied to the Daily Challenge / Daily Gauntlet.
const DAILY_MODS := [
    {"id": "treasure", "name": "TREASURE DAY", "desc": "+50% coins", "coins": 1.50},
    {"id": "horde", "name": "HORDE DAY", "desc": "+30% enemy density", "spawn": 1.30},
    {"id": "speedy", "name": "SPEED DAY", "desc": "enemies 15% faster", "espd": 1.15},
    {"id": "tank", "name": "TANK DAY", "desc": "enemies +20% HP", "ehp": 1.20},
    {"id": "glass", "name": "GLASS DAY", "desc": "you take double damage, +25% coins", "dmg_taken": 2.0, "coins": 1.25},
    {"id": "scholar", "name": "SCHOLAR DAY", "desc": "+30% XP, enemies +10% HP", "xp": 1.30, "ehp": 1.10},
]

## Overdrive bursts + end-of-run score tiers.
const OD_EVENTS := [
    {"id": "goldrush", "name": "GOLD RUSH!", "dur": 20.0},
    {"id": "meteors", "name": "METEOR SHOWER!"},
    {"id": "elites", "name": "ELITE RUSH!"},
]
const OD_TIERS := [4000, 12000, 28000, 60000, 110000, 190000]
const OD_TIER_PAY := 150

## Weekly Quest Board.
const WQUEST_TEMPLATES := [
    {"id": "kills", "text": "Pop %d enemies", "min": 2000, "max": 3000, "reward": 350},
    {"id": "runs", "text": "Finish %d runs", "min": 8, "max": 12, "reward": 300},
    {"id": "bosses", "text": "Defeat %d stage bosses", "min": 3, "max": 5, "reward": 300},
    {"id": "gems", "text": "Collect %d XP gems", "min": 1200, "max": 2000, "reward": 300},
    {"id": "chests", "text": "Open %d chests", "min": 4, "max": 7, "reward": 300},
]

# ---------------------------------------------------------------- quest line (one-time guided goals)
const QUEST_ORDER := ["q_first_run", "q_lv5", "q_250", "q_brick", "q_evolve", "q_chest", "q_pact", "q_daily", "q_fusion", "q_sunny"]
const QUESTS := {
    "q_first_run": {"text": "Finish your first run", "reward": 50, "stat": "runs", "need": 1.0},
    "q_lv5": {"text": "Reach level 5 in a run", "reward": 50, "stat": "best_level", "need": 5.0},
    "q_250": {"text": "Pop 250 enemies", "reward": 50, "stat": "kills", "need": 250.0},
    "q_brick": {"text": "Clear Brick Boulevard", "reward": 100, "stage": "brick_boulevard"},
    "q_evolve": {"text": "Evolve a weapon", "reward": 150, "stat": "evolutions", "need": 1.0},
    "q_chest": {"text": "Open a chest", "reward": 100, "stat": "chests_opened", "need": 1.0},
    "q_pact": {"text": "Accept a blood pact", "reward": 100, "stat": "pacts_max", "need": 1.0},
    "q_daily": {"text": "Win a Daily Challenge", "reward": 150, "stat": "daily_runs", "need": 1.0},
    "q_fusion": {"text": "Fuse two evolved weapons", "reward": 200, "stat": "fusions", "need": 1.0},
    "q_sunny": {"text": "Clear Sunny Dunes", "reward": 200, "stage": "sunny_dunes"},
}

# ---------------------------------------------------------------- helpers
static func xp_need(lvl: int) -> int:
    return 10 + 8 * (lvl - 1) + int(pow(float(lvl), 1.55))

static func fmt_time(t: float) -> String:
    var s := int(maxf(t, 0.0))
    return "%02d:%02d" % [int(s / 60.0), s % 60]

static func spawn_budget(t: float, diff: float) -> float:
    return (4.0 + (t / 600.0) * 26.0) * (0.82 + 0.18 * diff)

static func hp_scale(t: float, diff: float) -> float:
    return (1.0 + 0.18 * (t / 60.0)) * diff

