# Horde!.io Roadmap

This file is the single source of truth for the next batches. If you are a fresh chat/agent: read this file,
then read the top sections of `DESIGN.md` (per-version logs) and `CHANGELOG.md`, then continue with the first
unchecked batch using the normal pipeline (selftest green -> `docs/releases/<tag>.md` -> tag -> auto-release).

## Current state

- **v0.28.2** (latest): faster progression (coin income x2.5, ~20-25h to finish), item awakening 4 stars,
  README time-to-beat estimate. Selftest: 333 checks (log 1.x-29.x).
- Pipeline: `--selftest` headless + windowed `--shots` must pass; bump `data.gd VERSION`, `project.godot`
  version, selftest 23.1, CHANGELOG, DESIGN; write `docs/releases/v<tag>.md`; commit + tag + push (`main` + tag);
  `.github/workflows/release.yml` publishes Windows/Linux zips + the notes file as the release body.
- Exact content counts live in selftest (2.2, 22.1, 22.13, 23.1, 24.1, 27.12, 28.4...): 24 weapons, 16 passives,
  12 heroes, 25 stages, 14 enemies, 9 bosses, 10 biomes, 12 fusions, 62 achievements, 10+1 trinkets, 12 relics,
  10 quests, 7 pets (turtle art still pending in v0.29.0).

## v0.29.0 - Modding + Systems (NEXT)

1. **Easy Modding** - `mods/<name>/mod.json` + `icon.svg` adds heroes, enemies, bosses. Convert moddable tables
   in `data.gd` to `static var` (HEROES, ENEMY_ORDER/ENEMIES/ENEMY_DESC, BOSS_ORDER/BOSSES/BOSS_DESC) + add
   `MOD_ENEMY_MIX` / `MOD_BOSS_MIX`; new `scripts/mods.gd` (load_all from exe-dir/mods, res://mods, user://mods;
   skip web); `sprites.gd` mod texture registry (whole-image textures + `tex()` / `hero_tex()` hooks); run.gd:
   modded enemies in `_pick_enemy`, modded bosses replace the final boss of `boss_roster`; ship `mods/` folder
   with guide + example mod; export presets `binary_format/embed_pck=false` (HordeIO.exe + HordeIO.pck) and zip
   the mods folder with releases.
2. **Relic synergies + relic reroll** - `D.RELIC_SYNERGIES` pairs (Static Coil+Crit Lens = Storm Crown, etc.)
   applied in `_apply_relic`; reroll card option in `_open_relic_pick` (1 per run).
3. **NG+ "Second Serving"** - unlocks at the ending: Stages toggle, `opts.ng` -> diff x1.8, coins x1.5, results line.
4. **Formal Speedrun mode** - Stages card: Clover Park, timer forced on, boss splits (`boss_splits`), saved PB.
5. **Weekly Quest Board** - 3 rotating weekly quests (kills/runs/bosses/gems/chests), claim coins, Missions UI.
6. **Overdrive events + score tiers** - Gold Rush / Meteor Shower / Elite Rush every ~45s in Overdrive;
   `D.OD_TIERS` payouts in `flush_run`, results line.
7. **Pet #7 Turtle** - +1 armor, free bubble every 22s, unlocks at Sugar Spire clear; new pets.svg cell (cols 7).
8. **Save profiles (3 slots) + compressed share codes** - `Save.set_slot`, `share_code()`/`import_share()` (HIO1:
   base64+deflate), wire into the existing Copy/Paste save buttons + Settings Data.
9. **Frame-time watchdog / Performance Mode** - auto-throttle FX + damage numbers when FPS < ~50 (any platform).
10. **Item depth** - equipped-compare hint line in the Items screen.

## v0.30.0 - Content pack

- Weapons #25-28 + 4 fusions (boomerang, flail, totem, prism; reuse existing kinds: boomerang/orbit/lob/spray).
- Heroes #13-14 with two new ultimates (meteor "rain" + cross "beam" modes in `run.try_ult`).
- Biome #11 (Moon) + boss #10 + stages 26-28 (after Sugar Spire) + 3 achievements.
- Enemies #15-16 (new monster cells + AI reuse).
- Update ALL count assertions + README/DESIGN/CHANGELOG.

## v0.31.0 - Meta / Accessibility

- Trophy Room + selectable titles (title screen + results).
- Accessibility pack: text scale, shake slider, HiDPI opt-in toggle, pause build summary.

## v1.0.0 (hold until ~v0.40-0.45)

Capstone: full modding for everything (weapons/stages/trinkets), localization, story/campaign mode, finale boss
rush, final polish + credits.
