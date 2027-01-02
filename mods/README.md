# Horde!.io Modding Guide

Mods are just a folder with a **`mod.json`** file (and an optional **`icon.svg`**) inside the `mods/` folder
that ships next to `HordeIO.exe` / `HordeIO.x86_64`. No tools, no compiling - start the game and the content
is in. **Settings > Mods** lists every loaded mod (and any broken JSON), with an *Open Mods Folder* button.

```
HordeIO.exe
HordeIO.pck
mods/
  example_mod/
    icon.svg        <- default icon for everything the mod adds (square, simple SVG)
    sparkler.svg    <- optional per-entry icons; many files = a pack
    star.svg
    mod.json        <- rename mod.json.example -> mod.json to enable the example
  my_mod/
    icon.svg        <- (or icon.png)
    mod.json
```

## mod.json format

```json
{
  "id": "my_mod",
  "name": "My Mod",
  "author": "yourname",
  "weapons": [
    { "id": "sparkler", "name": "Sparkler", "kind": "proj", "color": "ffd23f", "icon": "sparkler.svg",
      "desc": "Fast bouncing sparks.", "up": "+damage every level",
      "base": { "dmg": 14, "cd": 0.45, "count": 1, "speed": 700, "range": 520, "pierce": 1, "size": 0.5, "cell": "gem_blue" },
      "per": { "dmg": 3, "cd": -0.02 }, "mile": { "4": { "count": 1 } },
      "evo_passive": "trigger", "evo_name": "Sparkler Burst", "evo_desc": "Twin piercing sparks.",
      "evo_stats": { "dmg": 24, "count": 2, "pierce": 2 } }
  ],
  "trinkets": [
    { "id": "lucky_star", "name": "Lucky Star", "text": "+10% damage", "mods": { "dmg": 0.10 } }
  ],
  "relics": [
    { "id": "sugar_charm", "name": "Sugar Charm", "desc": "+12% damage for the run", "dmg": 1.12,
      "synergy": { "with": "crit_lens", "name": "Sugar Storm", "desc": "+15% attack speed", "aspd": 1.15 } }
  ],
  "pets": [
    { "id": "blobpet", "name": "Blob Buddy", "stat": "dmg", "val": 0.05, "ability_kind": "zap" }
  ],
  "stages": [
    { "id": "test_meadow", "name": "Test Meadow", "biome": "grass", "diff": 1.5,
      "bosses": ["bigblip"], "desc": "A quiet modded meadow." }
  ],
  "heroes": [
    { "id": "blip", "name": "Blip", "weapon": "sparkler", "cost": 0,
      "hp": 130, "dmg": 1.1, "ult": { "name": "Blip Blast", "mode": "burst", "dmg": 180, "radius": 300 } }
  ],
  "enemies": [
    { "id": "bloblet", "name": "Bloblet", "hp": 30, "speed": 100, "dmg": 10, "r": 22, "xp": 1.5 }
  ],
  "bosses": [
    { "id": "bigblip", "name": "Big Blip", "hp": 6000, "speed": 60, "dmg": 28, "r": 100 }
  ]
}
```

Every section is optional; include only what you want. **All modded ids get a `mod_` prefix** internally
(`sparkler` becomes `mod_sparkler`) so they never clash with built-in content. Sections load in this order:
weapons, trinkets, relics, pets, heroes, enemies, bosses, stages - so a hero can start with a modded weapon and a stage can
use a modded boss from the same file. `"author"` is your name/handle: it shows in Settings > Mods and in
default credit lines ("Added by mod: My Mod by yourname"). Icons + packs: see below.

### Weapons
`kind` picks the behaviour (default `proj`): `proj` (shots), `chain` (lightning jumps), `slam` (ground AoE),
`lob` (thrown AoE), `bee` (homing stingers), `boomerang` (out-and-back blades), `drop` (lingering pools),
`spray` (cones of bolts), `meteor` (telegraphed crashes), `turret` (deployed guns), `vortex` (pulling wells),
`bounce` (ricochets), `orbit` (petals spinning around you). Each kind has sane `base` defaults - override
any keys you like (`dmg, cd, count, speed, range, pierce, size, radius, delay, slow, dps, zone_t, bounces...`).
`per` is the per-level growth (default `+25%` of base damage), `mile` is extra stats at a level
(`"4": {"count": 1}` = +1 shot at Lv 4). `base.cell` picks the projectile sprite from the built-in item art
(`gum_pellet, gum_bomb, moon_orb, petal, spark, snowcone, gem_green, gem_blue, gem_rainbow, star, sparkle, ...`);
`base.tint` is a hex colour for pools. Modded weapons join every stage's weapon pool; modded heroes can start
with them: `"weapon": "sparkler"`.

**Evolutions:** add `"evo_passive": "trigger"` (any id from `PASSIVE_ORDER`) plus `"evo_name"`, `"evo_desc"`
and `"evo_stats"` (stat overrides merged over `base`) and the weapon gets a normal **EVOLVE** offer at Lv 5
once that passive is maxed (it reuses your icon). Add `"evo2_passive"` + `"evo2_name"` / `"evo2_desc"` /
`"evo2_stats"` for the alternate **MUTATE** evolution too.

### Trinkets
`mods` is a dict of stat bonuses, **multiplied by the trinket's level** (dupes from chests upgrade it to
Lv 2 / 3): `dmg, aspd, speed, hp, crit, armor, regen, leech, gold, xp, pickup` (fractions, `0.10` = +10%) and
`rerolls, revives` (whole numbers). Optional `"passive": "cocoa"` grants a built-in passive at Lv 1 (any id
from `PASSIVE_ORDER` in `scripts/data.gd`). Modded trinkets are unlocked from the start and appear in
Upgrades > Loadout.

### Relics
Mini-boss rewards - they join the same 1-of-3 pick pool as the built-in relics. Keys use the built-in relic
numbers: `dmg, spd, pickup, coin, xp, aspd` are **multipliers** (`1.12` = +12%) and `armor, regen, crit,
leech, reroll` are flat values. Optional `"synergy": { "with": "crit_lens", "name": "...", "desc": "...",
"aspd": 1.15 }` adds a combo bonus that fires when both relics are held (`with` = any built-in relic id or
another relic from your mod; the synergy uses the same stat keys).

### Pets
Companions (Upgrades > Pets). `stat` is one of `pickup, gold, xp, aspd, dmg, hp, armor`; `val` is the bonus
(like built-in pets: `0.05` = +5%). Optional `"ability_kind"` picks a generic periodic ability: `none`
(default, passive only), `heal`, `zap`, `nova`, `shield`, `coin`, `gems`. Modded pets are unlocked from the
start and level up like the built-in ones.

### Stages
`biome` must be one of `grass, street, sand, snow, lava, marsh, toy, sky, castle, candy, moon, crystal` (it picks tiles,
hazard and music; `tile_row` defaults from it). `bosses` is a list of 1-3 boss ids - the **last one is the
final boss** (built-in or modded); missing entries are padded with classics. `boss_kills` are the 3 boss
spawn times in kills (default `600 / 1700 / 4200`). Optional: `props` (prop names from the built-in
`props.svg`), `mix` (`[{ "id": "wobble", "from": 0, "w": 8 }, ...]` spawn table - `from` = seconds,
`w` = weight), `elites` / `hordes` (seconds), `tint` (hex colour overlay like the night stages),
`cost`. Modded stages appear at the end of the Stages list. **Default: unlocked right away**; add
`"unlock_after": "clover_park"` to require clearing a stage first. Clearing Sugar Spire (the real ending)
is never affected by modded stages.

### Heroes
All fields optional except `name`. Defaults: `hp 100, speed 260, dmg 1.0, aspd 1.0, crit 0.05, crit_mult 2.0,
armor 0, regen 0, xpt 0, weapon "gumdrop", cost 15000`. Ult modes: `burst`, `freeze`, `chain`, `turret`
(add `dur`, `tdmg`), `dome` (add `dur`, `slow`). `weapon` can be a built-in id or another weapon from your mod.

### Enemies
Added to every stage's spawn pool at a small chance (about 8%). Fields: `hp, speed, dmg, r` (hit radius),
`xp, coin, coin_v, scale, desc`. Modded enemies use the chase AI.

### Bosses
A modded boss replaces the final boss of each stage while installed (and shows up in Boss Practice).
Fields: `name, hp, speed, dmg, r, scale, xp, coins`. Optional `patterns` array of
`{ "t": "ring|fan|slam|rain|charge|summon|burrow|gust", ... , "cd": 3.0, "phase": 1 }`.

### Icons + packs (SVG / PNG)
Add one square `icon.svg` (or `icon.png`) to the mod folder and it becomes the icon/portrait for everything
the mod adds. To build a **pack** with different art per item, drop as many SVG (or PNG / WEBP / JPG) files
in the folder as you like and point each entry at its own file: `"icon": "sparkler.svg"` in a weapon, hero,
enemy, boss or trinket entry (path relative to the mod folder). Lookup order: entry `icon` -> top-level
`"icon"` in mod.json -> folder `icon.svg` / `icon.png`. A missing or unreadable file is listed as a problem
in Settings > Mods and falls back to the mod icon, so the pack still loads. Keep the art square, cartoon
style with dark outlines - see `assets/sprites/` for the look. Icons are rasterized at 256x256.

## Where mods are loaded from (desktop builds)
1. `<folder with HordeIO.exe or HordeIO.x86_64>/mods/`
2. `<project folder>/mods/` (when running from the Godot editor)
3. `user://mods/` (app data folder, handy for testing)

Web builds do not load mods. Broken JSON is skipped and listed under Settings > Mods (and in the console).
New mods load on the next game start.

## Renaming / removing
Delete the mod's folder (or rename `mod.json` to something not ending in `.json`) and restart the game.
Saves are unaffected - modded content simply disappears from the lists (a save sitting on a modded stage or
hero just falls back to the defaults).
