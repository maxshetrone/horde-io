<div align="center">

# Horde!.io

**A bright, cartoony, fully offline top-down horde-survival roguelite — tiny blobs, big hordes.**

Built with **Godot 4.8** (GL Compatibility renderer) — **GDScript only**, no plugins, no external assets:
every sprite is hand-authored SVG and every sound is synthesized at runtime.

[![Godot](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
![Language](https://img.shields.io/badge/language-GDScript%20100%25-2ec4b6)
![Platform](https://img.shields.io/badge/runs%20in-the%20browser%20%2B%20desktop-9b5de5)

[**▶ Play in your browser**](https://maxshetrone.github.io/horde-io/) · [Controls](#controls) · [Run locally](#run-locally) · [Design doc](DESIGN.md)

</div>

> **Note:** the browser link above goes live after the first push (see [Hosting on GitHub Pages](#hosting-on-github-pages-browser-build)) —
> replace `YOUR-USERNAME` with your GitHub username.

---

## Screenshots

*(Captured by the in-repo `--shots` self-test run.)*

| | | |
|:---:|:---:|:---:|
| ![Title screen](docs/screenshots/title.png) | ![Early gameplay](docs/screenshots/gameplay.png) | ![Choose a boon](docs/screenshots/boon.png) |
| ![Boss incoming](docs/screenshots/boss.png) | ![Overdrive](docs/screenshots/overdrive.png) | ![Stage clear results](docs/screenshots/results.png) |
| ![Heroes screen](docs/screenshots/heroes.png) | ![Stages screen](docs/screenshots/stages.png) | |

## About the game

Horde!.io is an original, fan-style take on the top-down horde-survival ("survivors-like") genre.
Pick a hero, dive into a stage, and let your auto-firing weapons melt an ever-growing horde:
collect XP gems, pick upgrades, evolve your weapons, fight mini-bosses and a final boss, then keep
going into a ramping **Overdrive** mode — or chase medals, Ascension tiers, daily challenges and the
full meta-progression between runs.

No assets, names, UI copy or data from any commercial game are used: all art is hand-authored SVG,
all audio is synthesized at runtime, and every hero, weapon, enemy, boss, stage and line of text is
original.

### Feature highlights

- **10 heroes** — each with a unique trait, a signature ultimate and unlockable skins (plus hero mastery).
- **24 weapons × 3 modes = 72 weapon builds** — every weapon has a primary **EVOLVE** path and an
  alternate **MUTATE** path (weapon Lv 5 + its paired passive at max Lv). Plus **OVERCHARGE** stacks for
  fully evolved weapons.
- **16 passives**, 6 weapon + 6 passive slots, level-up card picker with rerolls and a once-per-run banish.
- **13 enemy types** (swarmers, shooters, splitters, bombers, healers, tanks, fleeing coin goblins, summoners,
  lungers…), random **elite affixes**, hordes, ambushes and **7 three-phase bosses** with kill-driven
  mini-boss → final-boss rosters.
- **19 stages across 8 biomes** (grass, street, sand, snow, lava, marsh, toy, sky) with per-biome hazards,
  breakable props, tinted remix variants, **medals** (Bronze / Silver / Gold), and **Ascension 0–10**.
- **Game modes:** Overdrive endless (quadratic difficulty ramp + extra bosses), Chaos mode, Daily Challenge,
  Daily Gauntlet, Weekly Challenge, Weekly Endless, Boss Rush Gauntlet, Boss Practice, Hero Trials and
  shareable run seeds.
- **Meta progression:** coins, permanent gear upgrades, hero training, **Rebirth** + Sanctum perks,
  **42 items** across 6 slots (merge, awaken to ★★★, reforge, scrap), trinkets, **6 companion pets**,
  chests + a daily traveling merchant, daily missions, weekly contracts and **46 achievements** with a
  Compendium and stats tabs.
- **Run variety:** start-of-run boons, optional mutators, weapon charms, evolution augments, mystery
  events (run peddler, rift surge, shrines, treasure goblin), gift chests, revives and per-hero ultimates.
- **Comfort & accessibility:** keyboard, mouse-drag / touch virtual joystick and gamepad; text scaling,
  colorblind palette, reduce-flashing mode, hint toggle, fullscreen and auto-pause on focus loss.
- **Offline cheats panel** (`~`): god mode, one-hit kills, multipliers, unlock-all, upgrade browser and more.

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
| Gamepad | Left stick/D-pad move · Start pause · X/RB ultimate · B/LB dash · A/X/Y pick cards 1–3 · RB reroll · A/B revive confirm/cancel |

## Run locally

Requires [**Godot 4.8**](https://godotengine.org/download) (standard build, GL Compatibility renderer).

1. Open Godot 4.8 and **Import** this folder's `project.godot`.
2. Press **F5** (or the ▶ Play button).

That's it — no plugins, no package downloads, no external assets to fetch.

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

This repository is set up to export itself to the web and publish it with GitHub Pages —
every push to `main` rebuilds and redeploys the playable game.

- **Export preset:** `export_presets.cfg` contains a `Web` preset (single-threaded export, adaptive canvas,
  output to `build/web/index.html`).
- **Workflow:** `.github/workflows/deploy-pages.yml` uses the `barichello/godot-ci:4.8` image to run the
  Godot import + `--export-release "Web"` in CI, uploads `build/web` as a Pages artifact and deploys it.

**One-time setup after you create the GitHub repository:**

1. Push this project to a repository (branch `main`).
2. In the repository, open **Settings ▸ Pages** and set **Build and deployment ▸ Source** to
   **GitHub Actions**.
3. Wait for the *Deploy web build to GitHub Pages* workflow run to finish (you can start it manually from
   the **Actions** tab via *Run workflow*).

The game will be live at `https://<your-username>.github.io/<repo-name>/`
(e.g. `https://YOUR-USERNAME.github.io/horde-io/`). Update the link at the top of this README to match.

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
├─ export_presets.cfg     "Web" export preset used by the Pages workflow
├─ .github/workflows/     deploy-pages.yml (export web build → GitHub Pages)
├─ DESIGN.md              full design document + development log (features, numbers, self-test coverage)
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

## Credits

Design, code, art (hand-authored SVG) and synthesized audio: original work created for this project.
No third-party assets, addons or libraries are used.

## License

Free to use, download, modify and share — do whatever you want with the game. The one condition:
if you post or publish it anywhere, you **must** include credit to the original author
(*"Horde!.io by vo1d"*). See [`LICENSE`](LICENSE) for the full text.
