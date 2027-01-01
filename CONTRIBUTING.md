# Contributing to Horde!.io

Thanks for wanting to help! Horde!.io is a small, fully offline Godot 4.8 project: **GDScript only**, no plugins,
no imported art or audio — every sprite is hand-authored SVG and every sound is synthesized at runtime.

## Quick start

1. Install [Godot 4.8](https://godotengine.org/download) (standard build, GL Compatibility renderer).
2. Import `project.godot`, press F5.
3. Run the self-test before and after your change (it must pass):

```
godot --path . --headless --fixed-fps 60 -- --selftest
```

`--shots` (windowed) also writes reference screenshots to `user://shots/`; `--soak` runs the long endurance loop.

## Ground rules

- **Original content only.** No assets, names, sounds or text from any commercial game. New art = new SVG shapes
  in the existing sheets; new audio = new synthesized entries in `audio.gd`.
- **Keep the self-test green.** Add `check(...)` assertions for anything new (the log ids are sections like `27.x`).
- **Keep content counts in sync** — `README.md`, `DESIGN.md`, the CHANGELOG and the count assertions in
  `selftest.gd` (2.2, 22.1, 22.13, 23.1, 18.23, 19.1, 24.1) are exact.
- **Bump the version** in `scripts/data.gd` (`VERSION`), `project.godot` (`config/version`), the CHANGELOG and
  the 23.1 self-test, and add a `DESIGN.md` log entry.
- **Style:** most files use 4 spaces (`run.gd` and `hud.gd` are tab-indented); data-driven over hard-coded;
  small focused functions; comments explain *why*.
- By contributing you agree your work is released under the repository's licence (free use with credit).

## Code map

| File | What lives there |
|---|---|
| `scripts/data.gd` | All content tables + tiny pure helpers (weapons, passives, heroes, enemies, bosses, stages, items, sets, trinkets, fusions, achievements, quests, relics, mutators, pets, chests, balance constants). |
| `scripts/save.gd` (autoload `Save`) | Save file, `_merge` defaults/migration, coins, unlocks, dailies/weeklies, chests, achievements/quests checks, settings. |
| `scripts/run.gd` | One run: spawning, weapons, pickups, boss AI, level-ups, picks, results payload (`_finish`/`flush_run`). |
| `scripts/player.gd` | Stats (`recompute`), weapons, passives, trinkets/sets effects, damage, dash, ult. |
| `scripts/world.gd` | Tiles/props/camera (reads `stage["tile_row"]`, `stage["props"]`, `tint`). |
| `scripts/hud.gd` | In-run HUD (timer, speedrun PB label, kills, boss bar, joystick, buttons). |
| `scripts/overlays.gd` | Run overlays: pause, level-up cards, boons, pick cards, results, tutorial, cheats. |
| `scripts/screens.gd` | Meta screens: title, heroes, stages, upgrades/loadout, items, chests, missions, awards/compendium/stats/records, settings. |
| `scripts/ui.gd` | Shared widget factory (buttons, panels, labels, icons) + theme. |
| `scripts/sprites.gd` | Sprite-sheet manifest: for each sheet the **cell grid + ordered name list**; `Sp.tex(sheet, name)` maps names to cells. |
| `scripts/fx.gd`, `scripts/audio.gd` | Particles/rings/numbers; runtime-synthesized music + SFX. |
| `scripts/selftest.gd` | The `--selftest` harness (all checks; log sections 1.x … 27.x). |
| `main.gd` | App shell: screen switching, input routing (keys/gamepad), run lifecycle. |

## Modding guide (content lives in `scripts/data.gd`)

- **Weapon:** add an entry to `WEAPON_ORDER` + `WEAPONS` (`name`, `icon`, `desc`, `base`, `cd`, `count`, `kind`,
  `evo_name`/`evo_passive`/`evo2_name`/`evo2_passive`, optional `fuse`), paint its icon cell into
  `assets/sprites/icons.svg` (or reuse an existing icon name), add it to at least one `BIOME_WEAPONS` pool and a
  `FUSIONS` recipe. Firing behaviour is chosen by `kind` in `player.gd`/`run.gd`.
- **Enemy:** add to `ENEMY_ORDER` + `ENEMIES` (`cell`, `hp`, `speed`, `dmg`, `r`, `xp`, behaviour key), describe it
  in `ENEMY_DESC`, add its cell to `assets/sprites/monsters.svg` + the `sprites.gd` name list, and reference it
  from stage `mix` tables.
- **Boss:** add to `BOSS_ORDER` + `BOSSES` with a `patterns` list using the existing pattern types
  (`ring`, `fan`, `charge`, `slam`, `rain`, `summon`, `burrow`, `gust`), add `BOSS_DESC`, draw its 384x384 cell
  in `assets/sprites/bosses.svg` (append to the sheet, bump `cols` + `names` in `sprites.gd`) and make it a
  final boss in a stage's `bosses` list.
- **Stage:** append to `STAGES` (`id`, `name`, `biome`, `tile_row`, `diff`, `bosses`, `boss_kills`, `props`,
  `mix`, `elites`, `hordes`, optional `tint`, `desc`). Unlock is index-based: clear the previous stage.
- **Biome:** add `HAZARDS[biome]`, `BIOME_MUSIC[biome]`, `BIOME_WEAPONS[biome]`, a 4-tile row in
  `assets/sprites/tiles.svg` (+ `sprites.gd` names, bump `rows`), and 4 prop cells in `assets/sprites/props.svg`.
- **Achievement / quest / relic / item set / trinket:** straight entries in `ACHIEVEMENTS` (+ `ACH_ORDER`),
  `QUESTS` (+ `QUEST_ORDER`), `RELICS` (+ `RELIC_ORDER`), `ITEM_SETS` (+ `ITEM_SET_ORDER`), `TRINKETS`
  (+ `TRINKET_ORDER`, optional `TRINKET_PASSIVE`).
- **Save keys:** new persistent fields go into `Save.defaults()` — existing saves are auto-migrated by `_merge`.

## Pull requests

- One feature or fix per PR; describe what changed and which self-test ids cover it.
- CI runs the headless self-test (`deploy-pages.yml` on main, `release.yml` on `v*` tags — tags also publish
  Windows/Linux desktop builds to Releases). Release notes for a tag live in `docs/releases/<tag>.md` and are
  used verbatim as the GitHub Release description (a short fallback is used if the file is missing), so write
  that file before tagging.
- Questions or ideas? Open an issue on the repository.
