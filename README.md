<div align="center">

# Horde!.io

**A bright, cartoony, fully offline top-down horde-survival roguelite — tiny blobs, big hordes.**

Built with **Godot 4.8** (GL Compatibility renderer) — **GDScript only**, no plugins, no external assets:
every sprite is hand-authored SVG and every sound is synthesized at runtime.

[![Godot](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
![Language](https://img.shields.io/badge/language-GDScript%20100%25-2ec4b6)
![Platform](https://img.shields.io/badge/runs%20in-the%20browser%20%2B%20desktop-9b5de5)

[**▶ Play in your browser**](https://maxshetrone.github.io/horde-io/) · [Controls](#controls) · [Run locally](#run-locally) · [Changelog](CHANGELOG.md) · [Design doc](DESIGN.md)

</div>

---

## Screenshots

*(Captured by the in-repo `--shots` self-test run.)*

| | | |
|:---:|:---:|:---:|
| ![Title screen](docs/screenshots/title.png) | ![Early gameplay](docs/screenshots/gameplay.png) | ![Choose a boon](docs/screenshots/boon.png) |
| ![Boss incoming](docs/screenshots/boss.png) | ![Overdrive](docs/screenshots/overdrive.png) | ![Stage clear results](docs/screenshots/results.png) |
| ![Heroes screen](docs/screenshots/heroes.png) | ![Stages screen](docs/screenshots/stages.png) | ![Crystal Caverns](docs/screenshots/crystal.png) |
| ![Compendium](docs/screenshots/compendium.png) | ![Modes folder](docs/screenshots/modes.png) | ![Talents](docs/screenshots/talents.png) |

## About the game

Horde!.io is an original, fan-style take on the top-down horde-survival ("survivors-like") genre.
Pick a hero, dive into a stage, and let your auto-firing weapons melt an ever-growing horde:
collect XP gems, pick upgrades, evolve your weapons, fight mini-bosses and a final boss, then keep
going into a ramping **Overdrive** mode — or chase medals, Ascension tiers, daily challenges and the
full meta-progression between runs.

No assets, names, UI copy or data from any commercial game are used: all art is hand-authored SVG,
all audio is synthesized at runtime, and every hero, weapon, enemy, boss, stage and line of text is
original.

### How long to beat

Rough estimate, **no cheats**: about **20-25 hours** to unlock everything and finish the story (clear Sugar
Spire), roughly 10-15 hours to reach the ending, and 30-40+ hours for all medals, Ascension 15 and achievements.
With the offline cheats panel (~) you can see the ending in about an hour.

### Feature highlights

- **14 heroes** — each with a unique trait, a signature ultimate and unlockable skins (plus hero mastery).
- **32 weapons × 3 modes = 96 weapon builds** — every weapon has a primary **EVOLVE** path and an
  alternate **MUTATE** path (weapon Lv 5 + its paired passive at max Lv). Plus **OVERCHARGE** stacks for
  fully evolved weapons and **20 weapon FUSIONS** that combine two evolved weapons into tier-3 hybrids —
  every weapon sits in at least one recipe (Storm Pipe, Lava Breaker, Gumball Hurricane, Petal Cyclone,
  Frostfire Field, Black Moon, Ricochet Top, Toy Fortress, Honey Bombard, Scald Geyser, Thunder Comet,
  Storm Blades, Flail Storm, Spirit Guide, Prism Wheel, Totem Quake, Glass Cannon, Gem Storm, Chime Rush,
  Shard Wheel).
- **16 passives**, 6 weapon + 6 passive slots, level-up card picker with rerolls and a once-per-run banish.
- **18 enemy types** (swarmers, shooters, splitters, bombers, healers, tanks, fleeing coin goblins, summoners,
  lungers, barrier-projecting **Wardens**, moon **Ghouls** and **Sparks**, crystal **Geodes** and **Lancers**…),
  random **elite affixes**, hordes, ambushes and **11 three-phase
  bosses** with kill-driven mini-boss → final-boss rosters.
- **31 stages across 12 biomes** (grass, street, sand, snow, lava, marsh, toy, sky, castle, candy, moon, crystal) unlocked by
  **chapter progression** — clear a stage to unlock the next one. Per-biome hazards, breakable props, tinted
  remix variants, **medals** (Bronze / Silver / Gold), and **Ascension 0–15** (11–15 change the rules:
  no hearts, armoured hordes, no revives, cursed starts, a rising speed ramp).
- **Game modes:** **Odyssey** (12 checkpointed legs through every biome, carrying your build leg to leg),
  Overdrive endless (quadratic difficulty ramp + extra bosses + tier-up rewards), Chaos mode (unlocks after
  Sunny Dunes), **Boss Blitz** (bosses back-to-back, a relic after every win), **Relic Rush** (start your
  stage with 2 random relics), Daily Challenge + **daily events**, Daily Gauntlet, Weekly Challenge + weekly
  events, Weekly Endless, Boss Rush Gauntlet (Bronze/Silver/Gold tiers), Boss Practice, Hero Trials,
  **SANDBOX** custom runs, **CHAOS LOADOUT** (random evolved starter + mutators), shareable run seeds and
  **local leaderboards** (Awards ▸ Records). Mutators unlock after Brick Boulevard.
- **Meta progression:** coins, permanent gear upgrades, hero training, **Rebirth** + Sanctum perks, the
  **Sugarpocalypse Talent Tree** (16 nodes, 4 branches, RESPEC, permanent across Rebirth),
  **42 items** across 6 slots (merge, awaken to ★★★, reforge, scrap) with **6 named item sets** that add
  real procs at 4 pieces, **11 trinkets** (10 from chests/achievements + the ending Crown; duplicates upgrade
  them to Lv 3), **8 companion pets with level-scaling abilities**, chests + a
  daily traveling merchant, a **daily gift** on the title screen, **lifetime-kill milestone chests**
  (every 500 kills), daily missions, weekly contracts and **72 achievements** with a Compendium, stats and
  records tabs.
- **Run variety:** start-of-run boons, optional mutators, weapon charms, evolution augments and cut-ins,
  **in-run bounties** (2 random mini-objectives per run paying bonus coins), **4 blood pacts**
  (Blood / Glass / Greed / Frenzy), mystery events (run peddler, rift surge, shrines, treasure goblin,
  gambler's dice, cursed chests), gift chests, revives and per-hero ultimates.
- **Comfort & accessibility:** keyboard, mouse-drag / touch virtual joystick and gamepad; **left-handed
  mode**, **low-effects mode**, **key rebinding** (Settings ▸ Keys), text scaling, colorblind palette,
  reduce-flashing mode, hint toggle, fullscreen (F11 on desktop, FULLSCREEN button in the browser build), auto-pause on focus loss
  and clipboard **save export/import** (Settings ▸ Data).
- **New in v0.40:** **Sugarpocalypse Talent Tree** — 16 permanent nodes across MIGHT / FORTUNE / RELICS /
  SPIRIT bought with Rebirth tokens, with RESPEC; plus the **Odyssey camp** (a 3-gift intermission between
  legs: Field Repairs, Relic Satchel or War Chest).
- **New in v0.39:** **Odyssey (preview)** — a checkpointed run through all 12 biomes: every leg keeps your
  weapons, passives and relics; coin payouts per leg + a 3,000-coin clear bonus; unlock after Eclipse Core.
  Plus a balance fix (Ascension now multiplies stage difficulty, Overdrive ramps from the cleared stage),
  iPad/browser polish (portrait PWA manifest, iOS standalone meta + Screen Wake Lock, Joystick Size setting)
  and a **redesigned Stages screen**: 2-column stage grid, a DAILY button pinned top-right and a MODES
  folder that holds every special mode.
- **New in v0.38:** **modes pack** — **Boss Blitz** (bosses back-to-back, a relic after every win, 70 coins
  per boss + a saved record), **Relic Rush** (selected stage + 2 random relics), **daily events** (6 rotating
  rules on the Daily Challenge), 2 more weekly events (6 total) and **endless tiers** (6 tiers, each tier-up
  grants +1 reroll).
- **New in v0.37:** **content pack #2 — Crystal Caverns** (biome #12, stages 29-31, boss #11 the Crystal Queen,
  4 new weapons + 4 fusions, 4 relics + 4 synergies, pet #8 Gem Moth, 2 enemies, 3 achievements = 72 total)
  plus a **QoL pack**: compendium search + relics/pets sections, run history with mode tags, trinket presets.
- **New in v0.36:** **Boss Rush 2.0** (Bronze/Silver/Gold tiers with mutators + per-tier records), **weekly
  events**, 4 new achievements (69 total); **Modding v3** (modded weapon evolutions, relics + synergies,
  pets); **scenes** (new-save intro, Credits, new-hero and new-stage unlock celebrations).
- **New in v0.35:** bug-fix batch — stuck input on focus loss, `~` cheat toggle, centred results stats, new
  hero art for Lumen / Astra / Quartz, FPS hitch fixes (music/SFX synthesised off the main thread, cached
  weapon stats), and optional **Discord Rich Presence** (set `APP_ID` in `scripts/discord.gd`).
- **New in v0.34:** **mod packs** - every mod entry can use its own SVG/PNG icon file (`"icon": "art.svg"`),
  plus a top-level `"author"` shown in Settings > Mods; the example mod is now a mini pack.
- **New in v0.33:** **Modding v2** - mods can add **weapons** (13 behaviour kinds), **trinkets** (stat mods)
  and **stages** (biomes, bosses, spawn mix) on top of heroes/enemies/bosses; new **Settings > Mods** manager
  (what each mod adds, broken-JSON report, Open Mods Folder); rewritten `mods/README.md` + bigger example mod.
- **New in v0.32:** **desktop self-updater** - exported Windows/Linux builds check GitHub Releases on launch and
  show an **UPDATE** button on the title screen (one click downloads, swaps exe+pck and restarts; saves and
  mods untouched); **Check for Updates** in Settings > Game; web builds keep auto-updating via GitHub Pages.
- **New in v0.31:** **Trophy Room** (new Trophies tab) + **8 selectable titles** shown on the title screen and
  results; **Screen Shake: FULL / HALF / OFF**; **Render Scale: 100% / 75% / 50%**; pause screen lists your
  relics.
- **New in v0.30:** **4 new weapons** (Boomerang, Spike Flail, Spirit Totem, Prism Wand) + **4 new fusions**
  (Flail Storm, Spirit Guide, Prism Wheel, Totem Quake); **heroes #13-14** — **Astra** (Meteor Rain ultimate)
  and **Quartz** (Prism Blast cross-beam); **biome #11: Moon** with stages 26-28 (Crater Cove, Starfield Ridge,
  Eclipse Core), moon tiles/props, the SHOOTING STARS! hazard and **boss #10 the Star Devourer**; **2 new
  enemies** (Ghoul, Spark); 3 new achievements (65 total) and an "Equipped:" compare hint on the Items screen.
- **New in v0.29:** **Easy Modding** (drop a `mod.json` + `icon.svg` into the `mods/` folder to add heroes,
  enemies and bosses - see [mods/README.md](mods/README.md)), separate `HordeIO.pck`, **relic synergies +
  reroll**, **NG+ "Second Serving"**, a **Speedrun mode** with boss splits, a **Weekly Quest Board**,
  **Overdrive events + score tiers**, pet #7 the **Tiny Turtle**, **3 save profiles + share codes** and a
  frame-time watchdog for smoother FPS.
- **New in v0.28:** dedicated art for every **pet** (new Upgrades > Pets tab), **relic** and **trinket**; **hero #12
  Lumen** with a new dome ultimate; **Greater Relics** + 3 new relics with HUD relic pips; **Rumble records**;
  6 new achievements for the new systems; and **the ending**: clear Sugar Spire for a special ending scene and the
  insanely overpowered **Sugarpocalypse Crown** (kept through "Reset Career", gone only on a full "Reset ALL Data").
- **New in v0.27:** a 10-step **Quest Line** (guided one-time goals on the Awards tab), **Clover Park Rumble**
  (free rotating daily mutator with +25% coins), **starter-weapon goals** (+100 coins per first win),
  **mini-boss relics** (1-of-3 run-long blessings), **6 item sets**, **trinket levels** (Lv 1-3), an optional
  **Speedrun Timer** with stage PB + live delta and "NEW RECORD TIME!" callouts, **gamepad menu navigation**,
  biome #10 **Candy** with stages 23-25 and boss #9 the **Cupcake Colossus**, plus Windows/Linux desktop builds
  on the Releases page.
- **Mobile web ready:** the browser build blocks page scroll/pinch/zoom, uses swipe scrolling in menus
  (press-hold-swipe, no scrollbar), a one-finger virtual joystick in runs, a landscape "rotate your
  device" prompt, and is installable as a PWA with an add-to-home-screen hint. On PC/desktop the game
  detects the platform and hides the touch-only UI (joystick, left-handed mode, rotate prompt, mobile
  hints) automatically.
- **Offline cheats panel** (`~`): god mode, one-hit kills, multipliers, unlock-all, upgrade browser and more.

## Modding

Desktop builds ship with a `mods/` folder next to `HordeIO.exe` / `HordeIO.x86_64`. Drop in a folder with a
`mod.json` (+ an `icon.svg`) that defines heroes, enemies, bosses, **weapons, trinkets or stages** and they
show up in the game - no tools needed. **Settings > Mods** lists what's loaded. A guide and a copyable
template live in [mods/README.md](mods/README.md) and `mods/example_mod/`.

## Controls

| Action | Input |
|---|---|
| Move | `WASD` / arrow keys / left stick + D-pad / drag the left ~64% of the screen (touch or mouse, virtual joystick) |
| Attack | Automatic — weapons pick their own targets |
| Pause | `Esc` / `P` / gamepad `Start` / HUD pause button |
| Ultimate | `Space` (or the lightning HUD button) — charge fills with kills (45 kills) |
| Dash | `Shift` (or the HUD boots button) — 0.16 s burst with i-frames, 2.4 s cooldown |
| Level-up cards | Click, or `1` / `2` / `3`; reroll with `R` |
| Fullscreen | `F11` |
| Revive prompt | `Enter` = revive, `Esc` = give up |
| Cheat panel | `` ` `` / `~` in a run (in menus it opens Settings ▸ Cheats) |
| Key rebinding | Settings ▸ Keys — remap move, pause, ultimate and dash (Reset to Defaults included) |
| Gamepad | Left stick/D-pad move · Start pause · X/RB ultimate · B/LB dash · A/X/Y pick cards 1–3 · RB reroll · A/B revive confirm/cancel · menus: D-pad/stick navigate, A select, B back, Start pause |

## Run locally

Requires [**Godot 4.8**](https://godotengine.org/download) (standard build, GL Compatibility renderer).

1. Open Godot 4.8 and **Import** this folder's `project.godot`.
2. Press **F5** (or the ▶ Play button).

That's it — no plugins, no package downloads, no external assets to fetch.

Prefer a download? Grab the latest **Windows / Linux desktop builds** from the
[Releases page](https://github.com/maxshetrone/horde-io/releases) (built automatically for every version tag).

### Automated self-tests

The project ships with a self-test harness (`scripts/selftest.gd`):

```bash
# Headless full suite (exit code 0 = pass, prints "SELFTEST PASS (n checks)")
godot --path . --headless --fixed-fps 60 -- --selftest

# Windowed run that also saves a PNG of every screen to user://shots/
godot --path . --fixed-fps 60 -- --selftest --shots

# Performance soak: add --soak to spawn 350+ enemies with evolved weapons
godot --path . --headless --fixed-fps 60 -- --selftest --soak
```

On Windows `user://` is `%APPDATA%\Godot\app_userdata\Horde!.io\`. The self-test uses an isolated
save file (`user://selftest/save.json`), so it never touches your real progress.

## Hosting on GitHub Pages (browser build)

This repository exports itself to the web and publishes it with GitHub Pages — every push to `main`
rebuilds and redeploys the playable game at **<https://maxshetrone.github.io/horde-io/>**.

- **Export preset:** `export_presets.cfg` contains a `Web` preset (single-threaded export, adaptive canvas,
  **PWA enabled** — installable with an offline page — output to `build/web/index.html`).
- **Workflow:** `.github/workflows/deploy-pages.yml` first runs the **headless self-test gate** (a failing
  test blocks the deploy), then uses the `barichello/godot-ci:4.8` image to run the Godot import +
  `--export-release "Web"`, uploads `build/web` as a Pages artifact and deploys it.
- **First-run gate:** the browser build opens with a "tap to start" screen (unlocks audio, portrait hint).

**Hosting your own copy:** push the project to a GitHub repository (branch `main`), open
**Settings ▸ Pages** and set **Build and deployment ▸ Source** to **GitHub Actions**. The
*Deploy web build to GitHub Pages* workflow runs on every push, and can also be started manually
from the **Actions** tab via *Run workflow*.

> The export is **single-threaded** (`variant/thread_support=false`), so it runs on GitHub Pages without
> the cross-origin-isolation headers that multi-threaded web builds require.

### Manual web export

- **Editor:** install the export templates (*Editor ▸ Manage Export Templates*), then
  *Project ▸ Export… ▸ Web ▸ Export Project* to `build/web/index.html`.
- **CLI:**

  ```bash
  godot --headless --import
  godot --headless --export-release "Web" build/web/index.html
  ```

  Then serve `build/web/` over HTTP (opening `index.html` straight from disk will not work) — e.g.
  `python -m http.server --directory build/web` and open <http://localhost:8000>.

## Project layout

```
horde-io/
├─ project.godot          Godot project settings (autoloads: Save, Audio)
├─ main.tscn / main.gd    app root: boot, state machine, input routing, run lifecycle
├─ export_presets.cfg     "Web" export preset used by the Pages workflow (PWA enabled)
├─ .github/workflows/     deploy-pages.yml (self-test gate → export web build → GitHub Pages)
├─ DESIGN.md              full design document + development log (features, numbers, self-test coverage)
├─ CHANGELOG.md           version history (v[major].[minor].[patch])
├─ LICENSE                free-use-with-credit license (see the License section)
├─ scripts/
│  ├─ data.gd             all content tables (heroes, weapons, passives, enemies, bosses, stages, items…)
│  ├─ save.gd             [autoload Save] save/load, meta economy, dailies, achievements, settings, cheats
│  ├─ audio.gd            [autoload Audio] runtime synth: 36 SFX + per-biome music loops
│  ├─ run.gd              run orchestrator: pooled SoA arrays, spatial hash, spawner, bosses, pickups, waves
│  ├─ player.gd           hero controller: movement, stats, XP, ultimate/dash, weapon runtime
│  ├─ hud.gd              in-run HUD, virtual joystick, banners, boss bar
│  ├─ overlays.gd         level-up picker, pause, revive, results, cheat panel, upgrade browser
│  ├─ screens.gd          title, heroes, stages, upgrades, chests, items, missions, awards, settings
│  ├─ world.gd            tiled ground, procedural props, camera follow + shake
│  ├─ fx.gd               pooled particles, damage numbers, rings/telegraphs, lightning lines
│  ├─ sprites.gd          sprite manifest (sheets, cells, anchors, UI kit rects)
│  ├─ ui.gd               UI kit helpers (fonts, buttons, panels, bars)
│  └─ selftest.gd         automated test harness (--selftest / --shots / --soak)
├─ assets/
│  ├─ icon.svg            app icon
│  ├─ sprites/*.svg       sprite sheets: heroes, monsters, bosses, items, tiles, props, icons
│  └─ ui/kit.svg|theme.tres  UI 9-slice kit + project theme
├─ tools/render_svg.gd    dev helper: rasterize a sprite-sheet SVG to PNG for previewing
└─ docs/screenshots/      README screenshots (captured by the --shots self-test)
```

(Godot generates `*.import` / `*.uid` sidecar files next to assets and scripts — those are committed on
purpose; the `.godot/` cache is ignored.)

## How it's built

- **Simulation:** fixed 60 Hz `_physics_process`; structure-of-arrays pools with pooled sprites
  (enemies, bullets, pickups, zones), swap-remove, a rebuilt-per-frame spatial hash for collisions, and
  no physics bodies anywhere — everything is manual math for horde-scale performance.
- **Rendering:** one scene (`main.tscn`) rooted at `main.gd`; everything else is built in code.
  World tiles and props are pooled and deterministic per chunk; Y-sorted entities; camera follow + shake.
- **Art pipeline:** `scripts/sprites.gd` is the single manifest — swap an SVG at the same path and keep the
  grid layout to reskin the game.
- **Audio:** all SFX and music loops are `AudioStreamWAV` buffers synthesized in GDScript at startup
  (no audio files shipped).
- **Saving:** `user://save.json` with defaults-merge, corruption fallback and debounced autosave.

## Design document

[`DESIGN.md`](DESIGN.md) is the living spec + development log: every hero, weapon, evolution, enemy,
boss, stage, item, achievement, save key, cheat, tuneable number and the self-test coverage list.

Version history lives in [`CHANGELOG.md`](CHANGELOG.md) — semver `v[major].[minor].[patch]`, currently
**v0.23.0** (also shown on the title screen and in Settings ▸ Data).

## Credits

Design, code, art (hand-authored SVG) and synthesized audio: original work created for this project.
No third-party assets, addons or libraries are used.

## License

Free to use, download, modify and share — do whatever you want with the game. The one condition:
if you post or publish it anywhere, you **must** include credit to the original author
(*"Horde!.io by vo1d"*). See [`LICENSE`](LICENSE) for the full text.
