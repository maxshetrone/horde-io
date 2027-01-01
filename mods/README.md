# Horde!.io Modding Guide

Mods are just a folder with a **`mod.json`** file (and an optional **`icon.svg`**) inside the `mods/` folder
that ships next to `HordeIO.exe` / `HordeIO.x86_64`. No tools, no compiling — start the game and the content
is in.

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
  "heroes": [
    { "id": "blip", "name": "Blip", "trait_name": "Modded", "trait": "+lots of HP",
      "hp": 130, "speed": 260, "dmg": 1.1, "aspd": 1.0, "crit": 0.08, "crit_mult": 2.0,
      "armor": 1, "regen": 0.4, "xpt": 0.1, "weapon": "gumdrop", "cost": 0, "color": "ff6fae",
      "ult": { "name": "Blip Blast", "mode": "burst", "dmg": 180, "radius": 300, "knock": 90, "heal": 0.1 },
      "bio": "A hero from a mod." }
  ],
  "enemies": [
    { "id": "bloblet", "name": "Bloblet", "hp": 30, "speed": 100, "dmg": 10, "r": 22, "xp": 1.5,
      "coin": 0.05, "scale": 0.5, "desc": "A tiny modded blob." }
  ],
  "bosses": [
    { "id": "bigblip", "name": "Big Blip", "hp": 6000, "speed": 60, "dmg": 28, "r": 100, "scale": 0.8,
      "xp": 200, "coins": 180, "desc": "A modded boss." }
  ]
}
```

Every section is optional; include only what you want to add. **All modded ids get a `mod_` prefix**
internally (e.g. hero `blip` becomes `mod_blip`) so they never clash with built-in content.

### Heroes
All fields are optional except `name`. Defaults: `hp 100, speed 260, dmg 1.0, aspd 1.0, crit 0.05,
crit_mult 2.0, armor 0, regen 0, xpt 0, weapon "gumdrop", cost 15000`.
Ult modes: `burst` (AoE around you), `freeze` (stun burst), `chain` (lightning to N foes), `turret`
(deploys 3 turrets - add `"dur"`, `"tdmg"`), `dome` (burning slow-field - add `"dur"`, `"slow"`).
Modded heroes show up in the hero roster with your `icon.svg` as their portrait.

### Enemies
Added to every stage's spawn pool at a small chance (about 8%). Fields: `hp, speed, dmg, r` (hit radius),
`xp, coin` (drop chance), `coin_v` (coin value), `scale` (visual size), `desc` (Compendium text).
Modded enemies use the chase AI.

### Bosses
A modded boss **replaces the final boss of each stage** while the mod is installed (and shows up in
Boss Practice). Fields: `name, hp, speed, dmg, r, scale, xp, coins`. Optional `"patterns"` array - if
omitted a ring/slam/fan/summon kit is used. Pattern types: `ring` (`n, dmg, speed`), `fan` (`n, dmg, speed`),
`slam` (`r, dmg`), `rain` (`n, r, dmg`), `charge` (`speed`), `summon` (`enemy, n`), `burrow`, `gust`.
Give each pattern a cooldown `"cd"` and a phase `"phase"` (1-3).

### Icons (`icon.svg`)
Put an `icon.svg` in the mod folder (or point `"icon": "my_icon.svg"` at a file). It is rasterized in-game
at 256x256 for enemies/bosses and 192x192 for heroes. Keep the art inside a square, cartoon style, dark
outlines - see the game's own sprites in `assets/sprites/` for the look.

## Where mods are loaded from (desktop builds)
1. `<folder with HordeIO.exe or HordeIO.x86_64>/mods/`
2. `<project folder>/mods/` (when running from the Godot editor)
3. `user://mods/` (app data folder, handy for testing)

Web builds do not load mods. If a JSON is broken it is silently skipped - check the log output printed
at startup (`[Mods] {...}` line) to see what was loaded.

## Renaming / removing
Delete the mod's folder (or rename `mod.json` to something not ending in `.json`) and restart the game.
Saves are unaffected - modded heroes/enemies simply disappear from the lists.
