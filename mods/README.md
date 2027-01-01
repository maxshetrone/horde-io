# Horde!.io Modding Guide

Mods are just a folder with a **`mod.json`** file (and an optional **`icon.svg`**) inside the `mods/` folder
that ships next to `HordeIO.exe` / `HordeIO.x86_64`. No tools, no compiling - start the game and the content
is in. **Settings > Mods** lists every loaded mod (and any broken JSON), with an *Open Mods Folder* button.

```
HordeIO.exe
HordeIO.pck
mods/
  example_mod/
    icon.svg        <- your art (square, simple SVG)
    mod.json        <- rename mod.json.example -> mod.json to enable the example
  my_mod/
    icon.svg
    mod.json
```

## mod.json format

```json
{
  "id": "my_mod",
  "name": "My Mod",
  "weapons": [
    { "id": "sparkler", "name": "Sparkler", "kind": "proj", "color": "ffd23f",
      "desc": "Fast bouncing sparks.", "up": "+damage every level",
      "base": { "dmg": 14, "cd": 0.45, "count": 1, "speed": 700, "range": 520, "pierce": 1, "size": 0.5, "cell": "gem_blue" },
      "per": { "dmg": 3, "cd": -0.02 }, "mile": { "4": { "count": 1 } } }
  ],
  "trinkets": [
    { "id": "lucky_star", "name": "Lucky Star", "text": "+10% damage", "mods": { "dmg": 0.10 } }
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
weapons, trinkets, heroes, enemies, bosses, stages - so a hero can start with a modded weapon and a stage can
use a modded boss from the same file. Your `icon.svg` becomes the icon/portrait for everything you add.

### Weapons
`kind` picks the behaviour (default `proj`): `proj` (shots), `chain` (lightning jumps), `slam` (ground AoE),
`lob` (thrown AoE), `bee` (homing stingers), `boomerang` (out-and-back blades), `drop` (lingering pools),
`spray` (cones of bolts), `meteor` (telegraphed crashes), `turret` (deployed guns), `vortex` (pulling wells),
`bounce` (ricochets), `orbit` (petals spinning around you). Each kind has sane `base` defaults - override
any keys you like (`dmg, cd, count, speed, range, pierce, size, radius, delay, slow, dps, zone_t, bounces...`).
`per` is the per-level growth (default `+25%` of base damage), `mile` is extra stats at a level
(`"4": {"count": 1}` = +1 shot at Lv 4). `base.cell` picks the projectile sprite from the built-in item art
(`gum_pellet, gum_bomb, moon_orb, petal, spark, snowcone, gem_green, gem_blue, gem_rainbow, star, sparkle, ...`);
`base.tint` is a hex colour for pools. **Modded weapons don't evolve** (they still level to 5 + overcharge) and
join every stage's weapon pool. Modded heroes can start with them: `"weapon": "sparkler"`.

### Trinkets
`mods` is a dict of stat bonuses, **multiplied by the trinket's level** (dupes from chests upgrade it to
Lv 2 / 3): `dmg, aspd, speed, hp, crit, armor, regen, leech, gold, xp, pickup` (fractions, `0.10` = +10%) and
`rerolls, revives` (whole numbers). Optional `"passive": "cocoa"` grants a built-in passive at Lv 1 (any id
from `PASSIVE_ORDER` in `scripts/data.gd`). Modded trinkets are unlocked from the start and appear in
Upgrades > Loadout.

### Stages
`biome` must be one of `grass, street, sand, snow, lava, marsh, toy, sky, castle, candy, moon` (it picks tiles,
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

### Icons (`icon.svg`)
One square SVG in the mod folder (or `"icon": "my_icon.svg"` at the top level of mod.json) is rasterized
in-game for everything your mod adds. Keep it in a square, cartoon style with dark outlines - see
`assets/sprites/` for the look.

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
