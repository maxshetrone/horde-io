extends RefCounted
## Sprite manifest: sheets, cells, anchors and UI kit rects. Single source of truth for art lookups.
## Swap art by replacing the SVG (or a PNG) at the same path and keeping the grid layout.

const SHEETS := {
    "heroes": {"path": "res://assets/sprites/heroes.svg", "cols": 14, "rows": 3, "anchor": Vector2(0.5, 0.86), "scale": 0.62,
        "names": ["pip", "bramble", "volt", "mochi", "boulder", "nyx", "honey", "dizzy", "splash", "widget", "boo", "lumen", "astra", "quartz"]},
    "pets": {"path": "res://assets/sprites/pets.svg", "cols": 8, "rows": 1, "anchor": Vector2(0.5, 0.88), "scale": 1.0,
        "names": ["pup", "cat", "owl", "bee", "ghost", "dragon", "turtle", "moth"]},
    "relics": {"path": "res://assets/sprites/relics.svg", "cols": 6, "rows": 3, "anchor": Vector2(0.5, 0.5), "scale": 1.0,
        "names": ["whetstone", "wind_charm", "magnet_stone", "coin_charm", "scholar_eye", "bubble_plate",
            "regen_root", "crit_lens", "quick_clock", "static_coil", "vamp_fangs", "mystic_die",
            "taffy_core", "sugar_rush", "golden_spoon", "iron_cupcake", "", ""]},
    "trinkets": {"path": "res://assets/sprites/trinkets.svg", "cols": 6, "rows": 2, "anchor": Vector2(0.5, 0.5), "scale": 1.0,
        "names": ["lucky_cat", "bubble_wrap", "head_start", "snack_pack", "magnet_charm", "piggy_bank",
            "clover_chain", "iron_shell", "scope_sight", "zoom_springs", "crown", ""]},
    "monsters": {"path": "res://assets/sprites/monsters.svg", "cols": 18, "rows": 1, "anchor": Vector2(0.5, 0.85), "scale": 1.0,
        "names": ["wobble", "grump", "zippy", "spitter", "kaboom", "splitter", "mini", "chonk", "shell", "medic", "goblin", "mama", "bumper", "warden", "ghoul", "spark", "geode", "lancer"]},
    "bosses": {"path": "res://assets/sprites/bosses.svg", "cols": 11, "rows": 1, "anchor": Vector2(0.5, 0.88), "scale": 1.0,
        "names": ["king_wobble", "conezilla", "dune_maw", "slush_king", "magma_golem", "boom_cloud", "kite_drake", "phantom_king", "cupcake", "star_devourer", "crystal_queen"]},
    "items": {"path": "res://assets/sprites/items.svg", "cols": 10, "rows": 3, "anchor": Vector2(0.5, 0.5), "scale": 1.0,
        "names": ["gum_pellet", "gum_bomb", "petal", "spark", "snowcone", "moon_orb", "top", "puddle", "firefly_jar", "hammer_wave",
            "bee", "shockwave_ring", "warning_circle", "shadow_blob", "elite_ring", "boss_shot", "sand_globe", "snowball", "meteor", "fire_ring",
            "gem_green", "gem_blue", "gem_rainbow", "coin", "coin_bag", "heart", "magnet", "bomb", "star", "sparkle"]},
    "tiles": {"path": "res://assets/sprites/tiles.svg", "cols": 4, "rows": 12, "anchor": Vector2(0.0, 0.0), "scale": 1.0,
        "names": ["grass_a", "grass_b", "grass_c", "grass_d", "street_a", "street_b", "street_c", "street_d",
            "sand_a", "sand_b", "sand_c", "sand_d", "snow_a", "snow_b", "snow_c", "snow_d", "lava_a", "lava_b", "lava_c", "lava_d",
            "marsh_a", "marsh_b", "marsh_c", "marsh_d", "toy_a", "toy_b", "toy_c", "toy_d",
            "sky_a", "sky_b", "sky_c", "sky_d", "castle_a", "castle_b", "castle_c", "castle_d",
            "candy_a", "candy_b", "candy_c", "candy_d",
            "moon_a", "moon_b", "moon_c", "moon_d",
            "crystal_a", "crystal_b", "crystal_c", "crystal_d"]},
    "props": {"path": "res://assets/sprites/props.svg", "cols": 12, "rows": 4, "anchor": Vector2(0.5, 0.92), "scale": 0.68,
        "names": ["bush_berry", "flower_tuft", "tree_round", "rock_small", "trash_can", "hydrant", "bench", "cone", "crate", "street_lamp", "", "",
            "cactus", "desert_rock", "tumbleweed", "pine_snow", "snowman", "ice_crystal", "lava_rock", "geyser", "dead_tree", "skull_sign", "", "",
            "shroom_red", "shroom_blue", "reed", "stump",
            "block_tower", "teddy", "robot_toy", "gear_pile",
            "cloud_puff", "sky_balloon", "wind_vane", "kite_stack",
            "candle", "armor_stand", "cobweb", "ghost_crystal", "lollipop", "candy_cane", "gum_arch", "cake_slice", "moon_rock", "flag_moon", "rover", "star_crystal"]},
    "icons": {"path": "res://assets/sprites/icons.svg", "cols": 8, "rows": 12, "anchor": Vector2(0.5, 0.5), "scale": 1.0,
        "names": ["w_gumdrop", "w_bubblegum", "w_petal", "w_hurricane", "w_zap", "w_spire", "w_quake", "w_tectonic",
            "w_snowcone", "w_avalanche", "w_moon", "w_eclipse", "w_bee", "w_hive", "w_top", "w_tornado",
            "w_sprinkler", "w_geyser", "w_jar", "w_sunjar", "p_muscle", "p_trigger", "p_boots", "p_iron",
            "p_magnet", "p_clover", "p_split", "p_brain", "p_purse", "p_hat", "p_cocoa", "t_trinket",
            "nav_hero", "nav_stage", "nav_upgrade", "nav_chest", "nav_mission", "nav_achieve", "nav_settings", "nav_play",
            "ui_skull", "ui_clock", "ui_lock", "ui_check", "ui_star", "ui_heart", "ui_bomb", "ui_gift",
            "w_bubblepipe", "w_bubblestorm", "w_comet", "w_starshower", "p_scope", "p_chunky", "p_leech", "p_nova",
            "p_whet", "w_turret", "w_vortex", "w_bounce", "i_armor", "i_belt", "i_amulet", "i_ring",
            "w_dart", "w_arrowstorm", "w_acorn", "w_oak", "w_boltcaster", "w_stormcrown", "w_shuriken", "w_kunai",
            "w_stomp", "w_quaker", "w_sentry", "w_cannon", "w_kite", "w_pinwheel", "w_tea", "w_spare4",
            "w_boomer", "w_whirl", "w_flail", "w_spike", "w_totem", "w_spirit", "w_prism", "w_prismc",
            "w_shard", "w_shardstorm", "w_gem", "w_gemburst", "w_chime", "w_chimering", "w_beacon", "w_beaconx"]},
}

const KIT_PATH := "res://assets/ui/kit.svg"
const KIT := {
    "btn": {"rect": Rect2(0, 0, 160, 128), "m": Vector4(56, 48, 56, 64)},
    "btn_round": {"rect": Rect2(160, 0, 128, 128), "m": Vector4(64, 52, 64, 68)},
    "pill": {"rect": Rect2(288, 0, 128, 64), "m": Vector4(32, 18, 32, 26)},
    "tab_on": {"rect": Rect2(416, 0, 128, 96), "m": Vector4(40, 32, 40, 40)},
    "tab_off": {"rect": Rect2(544, 0, 128, 96), "m": Vector4(40, 32, 40, 40)},
    "slot": {"rect": Rect2(672, 0, 128, 128), "m": Vector4(40, 32, 40, 44)},
    "badge": {"rect": Rect2(800, 0, 128, 128)},
    "panel": {"rect": Rect2(0, 128, 192, 192), "m": Vector4(64, 56, 64, 72)},
    "card": {"rect": Rect2(192, 128, 192, 256), "m": Vector4(64, 52, 64, 72)},
    "card_frame": {"rect": Rect2(384, 128, 192, 256), "m": Vector4(64, 52, 64, 72)},
    "bar_back": {"rect": Rect2(576, 128, 160, 64), "m": Vector4(30, 18, 30, 26)},
    "bar_fill": {"rect": Rect2(736, 128, 160, 64), "m": Vector4(30, 18, 30, 26)},
    "banner": {"rect": Rect2(576, 192, 384, 128), "m": Vector4(96, 44, 96, 60)},
    "chest_wood": {"rect": Rect2(576, 320, 160, 160)},
    "chest_silver": {"rect": Rect2(736, 320, 160, 160)},
    "chest_gold": {"rect": Rect2(896, 320, 160, 160)},
    "logo_burst": {"rect": Rect2(0, 448, 640, 384)},
    "shadow": {"rect": Rect2(640, 448, 128, 64)},
    "ring": {"rect": Rect2(768, 448, 128, 128)},
    "spark": {"rect": Rect2(896, 448, 64, 64)},
    "glow": {"rect": Rect2(960, 448, 128, 128)},
    "joystick_base": {"rect": Rect2(640, 576, 224, 224)},
    "joystick_knob": {"rect": Rect2(864, 576, 128, 128)},
    "chevron": {"rect": Rect2(992, 576, 64, 64)},
    "btn_s": {"rect": Rect2(1088, 448, 128, 96), "m": Vector4(30, 28, 30, 40)},
}

static var _tex_cache := {}
static var _atlas_cache := {}
## Modded content registers whole-image textures under "<sheet>:<cell>" (see scripts/mods.gd).
static var mod_tex := {}

static func register_mod(sheet: String, cell: String, tex: Texture2D) -> void:
    mod_tex[sheet + ":" + cell] = tex

static func sheet_tex(sheet: String) -> Texture2D:
    if not _tex_cache.has(sheet):
        _tex_cache[sheet] = load(SHEETS[sheet]["path"])
    return _tex_cache[sheet]

static func kit_tex() -> Texture2D:
    if not _tex_cache.has("kit"):
        _tex_cache["kit"] = load(KIT_PATH)
    return _tex_cache["kit"]

static func cell_index(sheet: String, cell) -> int:
    if typeof(cell) == TYPE_INT or typeof(cell) == TYPE_FLOAT:
        return int(cell)
    return SHEETS[sheet]["names"].find(cell)

static func cell_region(sheet: String, idx: int) -> Rect2:
    var sh: Dictionary = SHEETS[sheet]
    var t := sheet_tex(sheet)
    var cw := float(t.get_width()) / float(sh["cols"])
    var chh := float(t.get_height()) / float(sh["rows"])
    return Rect2((idx % int(sh["cols"])) * cw, (idx / int(sh["cols"])) * chh, cw, chh)

## AtlasTexture for a named (or indexed) cell.
static func tex(sheet: String, cell) -> Texture2D:
    if typeof(cell) == TYPE_STRING and mod_tex.has(sheet + ":" + str(cell)):
        return mod_tex[sheet + ":" + str(cell)]
    var idx := cell_index(sheet, cell)
    if idx < 0:
        idx = 0
    var key := sheet + ":" + str(idx)
    if not _atlas_cache.has(key):
        var at := AtlasTexture.new()
        at.atlas = sheet_tex(sheet)
        at.region = cell_region(sheet, idx)
        at.filter_clip = true
        _atlas_cache[key] = at
    return _atlas_cache[key]

## AtlasTexture for a hero facing row (0 down, 1 up, 2 side).
static func hero_tex(hero_id: String, facing: int) -> Texture2D:
    if mod_tex.has("heroes:" + hero_id):
        return mod_tex["heroes:" + hero_id]
    var key := "hero:%s:%d" % [hero_id, facing]
    if not _atlas_cache.has(key):
        var t := sheet_tex("heroes")
        var cw := float(t.get_width()) / float(SHEETS["heroes"]["cols"])
        var chh := float(t.get_height()) / float(SHEETS["heroes"]["rows"])
        var col: int = SHEETS["heroes"]["names"].find(hero_id)
        if col < 0:
            col = 0
        var at := AtlasTexture.new()
        at.atlas = t
        at.region = Rect2(col * cw, facing * chh, cw, chh)
        at.filter_clip = true
        _atlas_cache[key] = at
    return _atlas_cache[key]

static func cell_size(sheet: String, cell) -> Vector2:
    var idx := cell_index(sheet, cell)
    return cell_region(sheet, idx if idx >= 0 else 0).size

## Offset that puts the sheet anchor at the node origin (unscaled units).
static func anchor_offset(sheet: String, cell) -> Vector2:
    if typeof(cell) == TYPE_STRING and mod_tex.has(sheet + ":" + str(cell)):
        return Vector2.ZERO
    var sh: Dictionary = SHEETS[sheet]
    var sz := cell_size(sheet, cell)
    var a: Vector2 = sh["anchor"]
    return Vector2((0.5 - a.x) * sz.x, (0.5 - a.y) * sz.y)

## Ready-to-use Sprite2D for a world entity.
static func make_sprite(sheet: String, cell, scale_mul: float = 1.0) -> Sprite2D:
    var s := Sprite2D.new()
    s.texture = tex(sheet, cell)
    var sc: float = float(SHEETS[sheet]["scale"]) * scale_mul
    s.scale = Vector2(sc, sc)
    s.offset = anchor_offset(sheet, cell)
    return s

## AtlasTexture for a UI kit widget.
static func kit(name: String) -> AtlasTexture:
    var key := "kit:" + name
    if not _atlas_cache.has(key):
        var at := AtlasTexture.new()
        at.atlas = kit_tex()
        at.region = KIT[name]["rect"]
        at.filter_clip = true
        _atlas_cache[key] = at
    return _atlas_cache[key]

static func kit_size(name: String) -> Vector2:
    return KIT[name]["rect"].size

## StyleBoxTexture from a kit widget, optionally tinted & padded.
static func stylebox(name: String, color: Color = Color.WHITE, pad: float = -1.0) -> StyleBoxTexture:
    var sb := StyleBoxTexture.new()
    sb.texture = kit(name)
    if KIT[name].has("m"):
        var m: Vector4 = KIT[name]["m"]
        sb.texture_margin_left = m.x
        sb.texture_margin_top = m.y
        sb.texture_margin_right = m.z
        sb.texture_margin_bottom = m.w
    sb.modulate_color = color
    if pad >= 0.0:
        sb.content_margin_left = pad
        sb.content_margin_right = pad
        sb.content_margin_top = pad * 0.65
        sb.content_margin_bottom = pad
    return sb
