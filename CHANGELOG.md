# Changelog

All notable changes to Horde!.io are documented here.
The version format is **v[major].[minor].[patch]** (current version lives in `scripts/data.gd` → `VERSION`,
`project.godot` → `config/version`, and is shown on the title screen and Settings ▸ Data).

## v0.40.0 - Sugarpocalypse Talent Tree + Odyssey camp (the last stop before 1.0)

**Sugarpocalypse Talent Tree** (new **Talents** tab in Upgrades, 6 tabs now):

- **16 nodes in 4 branches** (4 tiers each; a node needs the tier above it):
  - **MIGHT** (weapons & damage): Sharpened Fangs (+5% dmg, 1) -> Fresh Start (starter weapon starts at
    Lv 2, 1) -> Quick Hands (+6% attack speed, 2) -> Slayer's Oath (+10% dmg, 2).
  - **FORTUNE** (coins & XP): Lucky Coin (+8% coins, 1) -> Scholar's Note (+8% XP, 1) -> Merchant's Eye
    (+10% coins, 2) -> King's Ransom (+15% coins, +5% XP, 2).
  - **RELICS** (relic luck): Lucky Charm (start every run with 1 random relic, 2) -> Second Opinion (+1
    relic reroll, 1) -> Greater Fortune (+15% greater-relic chance, 2) -> Relic Mastery (relics 20%
    stronger, 2).
  - **SPIRIT** (heroes & pets): Second Wind (+1 level-up reroll, 1) -> Thick Hide (+10% max HP, 1) ->
    Fleet Feet (+6% speed, +10% pickup, 2) -> Best Friend (pet counts 1 level higher, 2).
- Costs **Rebirth tokens** (same pool as the Sanctum: 1 per Rebirth, 1 per Daily Gauntlet win, Compendium
  rewards); 25 tokens to own everything. **Talents are permanent - they survive Rebirth.**
- **RESPEC** button refunds every spent token (two-tap confirm).
- Effects are wired into the live game: damage / HP / attack speed / move speed / pickup / XP / coins in
  `player.recompute()`, +rerolls in `player.setup()`, starter Lv 2, starting relics (stacks with Relic
  Rush), +relic rerolls, greater-relic chance, relic power (`_apply_relic` scales every relic effect) and
  pet level.

**Odyssey camp** (intermission between legs):

- After a leg win, dismissing the results screen opens the **ODYSSEY CAMP** pick: choose 1 of 3 gifts -
  **Field Repairs** (+1 level on your lowest carried weapon; coins if all are Lv 5), **Relic Satchel** (a
  new relic for the rest of the Odyssey, deterministic per leg) or **War Chest** (150 + 60/leg coins).
  The gift is applied to the carried build / bank and the Odyssey continues from the saved checkpoint.

Selftest 49.1-49.10 + 50.1-50.5 (510 checks). New screenshot: docs/screenshots/talents.png.

## v0.39.3 - Fix: pressing ROLL on the boss relic pick froze the game

- **Root cause**: the boss relic pick's ROLL option calls `run.resolve_pick(idx)` -> `_open_relic_pick()`
  -> `pick_opened` -> `overlays.show_pick()` (which frees the old box and builds the fresh 1-of-3). But
  `main._on_pick_result()` then unconditionally called `overlays.hide_pick()` AFTER `resolve_pick()`
  returned - freeing the brand-new pick box. The run stayed `paused = true` with `pick_kind = "relic"` and
  no overlay: a frozen game with no UI. Pressing ESC opened the pause menu, and Resume unpaused the run
  (leaving the pick permanently lost).
- **Fix**: `_on_pick_result()` only calls `overlays.hide_pick()` when no new pick is waiting
  (`run.pick_kind == ""`). The same guard also fixes **queued picks** (a pick opened while the level-up
  picker is up), which were being hidden the moment they appeared.
- Selftest 48.1-48.5 (495 checks): relic pick opens with 3 relics + ROLL; ROLL keeps a fresh pick open
  (overlay visible, run paused, reroll spent, no second ROLL); taking a relic applies it and unpauses; a
  queued pick opens after the first resolves; closing the last pick unpauses.

## v0.39.2 - Stages screen redesign: 2-column stage grid + pinned DAILY + MODES folder

- **Stages screen is now a grid**: stage cards are compact 2-column tiles grouped by biome (Clover Meadows
  shows Clover Park + Moonlit Meadow side by side, etc.) - 8 cards visible at once instead of ~2. Each card
  keeps the tile swatch, name, difficulty + final boss, desc, clear/unlock status, best ascension, medal
  pips + Medal/Asc buttons and the Select/LOCKED button.
- **DAILY button pinned top-right**: the Daily Challenge button now lives in a fixed toolbar outside the
  scroll, always visible on the right ("DAILY!" / "DAILY DONE"); hover/tip shows the stage, hero and
  TODAY'S EVENT. No more scrolling past the daily card.
- **Special modes moved into a MODES "folder"**: the new MODES button (left of the toolbar) opens a MODES
  sub-screen with every optional mode card - Daily Challenge + Daily Gauntlet, Clover Park Rumble, Speedrun,
  Weekly Challenge + event, Weekly Endless, Boss Rush (tier picker), Boss Blitz, Relic Rush, Odyssey, Boss
  Practice, Chaos Loadout, Sandbox, Mutators and the seed box - with a back button to Stages.
- Toolbar also fixes the old header overlap: CHAOS / NG+ toggles now sit in their own row (STAGES title is
  fully readable).

Selftest 47.1-47.5 (490 checks); 44.10 / 45.11 / 45.12 now look at the MODES screen. New screenshot:
docs/screenshots/modes.png.

## v0.39.1 - Fix: PWA manifest orientation was landscape (now portrait)

- Godot's `progressive_web_app/orientation` enum is 0 = any, **1 = landscape, 2 = portrait** - v0.39.0 set 1,
  so the installed PWA locked to landscape. Now `2` (portrait), matching the 720x1280 game.
- The Pages workflow's manifest patch uses `sed` (the runner image has no python3, which failed the first
  deploy run).

Selftest 46.6 updated (485 checks).

## v0.39.0 - Odyssey (preview) + iPad/browser polish + ascension/Overdrive fix

**Odyssey (preview)** - the v1.0 headline mode, playable early:

- **12 legs, one build**: one checkpointed run through all 12 biomes (grass -> crystal, the biome's hardest
  stage per leg). Unlocks after clearing Eclipse Core. New **Odyssey card** on Stages: START / CONTINUE with
  "LEG n / 12 (CHECKPOINT SAVED)" + ABANDON.
- **Carry-over**: every leg keeps your weapons (level + evolution tier), passives and relics. Cleared legs
  pay 180 + 60/leg coins; finishing leg 12 pays a 3000-coin bonus and counts an Odyssey clear. Dying keeps
  the checkpoint at the current leg. Legs don't mark stages cleared and don't touch stage records.
- Records tab: "Odyssey: best leg N / 12 | clears N"; history tags legs "Odyssey N"; results show ODYSSEY
  LEG rows + a "LEG CLEARED! +coins" / "ODYSSEY COMPLETE!" banner.

**Balance fix (ascension + Overdrive scaling)**:

- `base_diff` was only set for NG+ runs, so an Ascension run on any stage used `ASC_DIFF[asc]` as an
  absolute difficulty (Asc 1 on Prism Palace set the run to x1.12!), and Overdrive after a stage clear
  always restarted from x1.0 instead of the stage's difficulty. `base_diff` is now set for every run:
  Ascension multiplies the stage difficulty properly and Overdrive ramps from what you just cleared.

**iPad / browser polish**:

- **PWA**: manifest orientation is now portrait; the Pages workflow patches the generated manifest with
  `short_name` ("Horde!.io"), `theme_color` (#4FC3F7), `scope` and `id`.
- **iOS standalone meta** in the web head: `apple-mobile-web-app-capable`, status bar style, title; plus a
  **Screen Wake Lock** script (the screen stays on while you play on iPadOS / Android).
- **Joystick Size** setting (Settings > Game): Small / Normal / Large scales the on-screen stick (base,
  knob and throw radius).

Selftest 45.1-45.13 + 46.1-46.7 (485 checks).

## v0.38.0 - Modes pack: Boss Blitz, Relic Rush, daily events + endless tiers

- **Boss Blitz** (new mode card on Stages): bosses back to back with no stage to clear - every win drops a
  relic pick and ramps difficulty (x1.15 start, +0.10 diff per boss, boss HP +14%/boss, boss dmg +8%/boss).
  Ends when you fall; pays 70 coins per boss and keeps your record ("Boss Blitz best: N bosses" on Records).
- **Relic Rush** (new mode card): your selected stage, starting with 2 random relics and +25% coins.
- **Daily events**: the Daily Challenge (and Daily Gauntlet) now carry a deterministic daily modifier from
  the new `D.DAILY_MODS` table (Treasure / Horde / Speed / Tank / Glass / Scholar Day), shown on the daily
  card and in the results (`Save.daily_modifier()`).
- **Weekly events 4 -> 6**: Golden Week (+60% coins, +10% enemy HP) and Endless Tide Week (+45% density,
  -10% HP, +20% coins).
- **Endless tiers**: `OD_TIERS` extended to 6 (4000 / 12000 / 28000 / 60000 / 110000 / 190000). Crossing a
  tier in an Overdrive / endless run announces "ENDLESS TIER N!" and grants +1 level-up reroll.
- History mode tags for the new modes ("Blitz N", "Relic Rush", "Daily"); results show BOSS BLITZ / RELIC
  RUSH / DAILY EVENT rows and a "BOSS BLITZ - N bosses down!" banner.

Selftest 44.1-44.11 (465 checks). Refreshed docs/screenshots/stages.png.

## v0.37.0 - Content pack #2 (Crystal Caverns) + QoL pack

**Content pack #2**

- **Biome #12 "crystal"** - CRYSTAL CAVERNS: 4 new tiles (tiles.svg row 11, cells 44-47), CRYSTAL SPURS!
  eruption hazard, its own music variant `[134, -1]`, and a 10-weapon pool (shard, gem, chime, beacon, prism,
  flail, totem, boomer, sentry, vortex).
- **Stages 29-31** after Eclipse Core: Glitter Grotto (x26.4), Geode Gardens (x27.9) and **Prism Palace**
  (x29.5, final boss the Crystal Queen). Props: ice_crystal / star_crystal / moon_rock / ghost_crystal.
- **Boss #11 - Crystal Queen** (bosses.svg cell 10): crystal rain, prism fans, lancer guards, void rings,
  slams and charges.
- **Weapons 29-32** (each with EVOLVE + MUTATE paths, 8 new icon cells in icons.svg row 12):
  **Shard Slinger** (proj), **Gem Splitter** (bounce), **Crystal Chimes** (chain), **Prism Beacon** (turret).
- **Fusions 17-20**: Glass Cannon (beacon+sentry), Gem Storm (gem+top), Chime Rush (chime+zap), Shard Wheel
  (shard+shuriken) - every weapon is still in at least one recipe.
- **Relics 13-16** (relics.svg row 2, cells 12-15): Taffy Core (+6% dmg, +6% attack speed), Sugar Rush (+10%
  move speed, +10% pickup), Golden Spoon (+20% coins, +8% XP), Iron Cupcake (+1 armor, +0.4 regen).
  **4 new synergies** (Sweet Fire, Fleet Foot, Midas Feast, Fortified) -> 8 total.
- **Pet #8 - Gem Moth** (pets.svg cell 7): +3% crit chance, unlocks by clearing Prism Palace, dusts the
  nearest foe with a slow every 11s.
- **Enemies 17-18** (monsters.svg cells 16-17): **Geode** (armored brute, 35% damage soak) and **Lancer**
  (lunges across the screen).
- **3 new achievements** (clear Glitter Grotto / Geode Gardens / Prism Palace) -> 72 total.
- Modding: `crystal` added to the biome whitelist (`BIOME_ROW` 11, tile_row clamp 0-11).

**QoL pack**

- **Compendium search** (Awards > Compendium): a text box filters weapons, enemies, bosses, items, relics
  and pets live, with an X to clear and a no-match message; new RELICS and PETS sections.
- **Run history**: history keeps the last 40 runs (was 10) and tags each entry with its mode (Boss Rush
  tier, Weekly, Chaos, Sandbox, Practice); the Records tab has a RUN HISTORY section (with Asc tags).
- **Trinket presets**: save/load two trinket loadout presets on Upgrades > Loadout (`trinket_presets`
  setting, defaults to two empty slots).
- Stage-select biome headings for Candy Kingdom, The Moon and Crystal Caverns.

Selftest 42.1-42.14 + 43.1-43.8 (454 checks). New screenshot: `docs/screenshots/crystal.png` (+ a
refreshed `compendium.png`).

## v0.36.2 - Fix: scenes and menu toasts drew BEHIND the menus (intro was invisible)

- **Root cause of "the intro never shows"**: `overlays` (scenes, toasts - pause/levelup/results/cheat boxes)
  is a CanvasLayer on **layer 10**, while `screens` (all menu screens) is **layer 20**. In a run overlays
  work because `screens.visible` is false - but on any menu screen, overlays were drawn *underneath* the
  menu UI. That hid the new-save intro, the new-hero scene on Heroes, the new-stage scene on Stages, the
  Credits scene in Settings - and even menu toasts (daily gift, manual "Check for updates" feedback,
  update-available toast).
- **Fix**: `overlays.layer` 10 -> 30 (above `screens` 20, still above the HUD's layer 5).
- Selftest 41.5 asserts `overlays.layer > screens.layer`; the intro scene is captured as a screenshot
  (`docs/screenshots/intro.png`, page 1 of 3 rendered over the title screen).
- De-flaked selftest 12.8 (medic heal): the medic's first-heal delay is random (up to 1.6s) and the wounded
  wobble could walk out of the 130px heal radius before the heal landed - the test now sets
  `run.eshott[mi] = 0.05` so the heal fires immediately.

## v0.36.1 - RESET ALL DATA replays the intro right away

- "RESET ALL DATA" now behaves like a fresh install: `_reset_all_pressed()` calls `main._maybe_intro()`
  after the reset, so the new-save intro plays immediately (it used to only reappear after restarting the
  game - `intro_done` lives in settings and was already cleared by the reset). "Reset Career" still keeps
  settings, so it never replays the intro. `_maybe_intro()`'s selftest guard was dropped (the boot path
  already skips selftest) so this is testable.
- Selftest 41.1-41.4 (431 checks): Reset Career keeps `intro_done`, RESET ALL clears it, intro overlay shows
  with 3 pages on a fresh save and marks itself seen, does not replay once seen.

## v0.36.0 - Boss Rush 2.0 + endgame pack, Modding v3 (evolutions/relics/pets) and story scenes

- **Boss Rush tiers**: Bronze (8 bosses, x2.2, 1000 coins) / Silver (x2.6 + Fury, 2500) / Gold (all 10
  bosses, x3.1 + Fury + Swarm, 5000). Pick the tier with a cycle button on the Stages card; per-tier wins and
  best times are tracked (`Save.rush_tier_rec`), modded bosses join the rotation automatically.
- **Weekly events**: a deterministic event each week (Swarm / Bounty / Rush Hour / Tank) shown on the Weekly
  Challenge card and applied to the Weekly Challenge run (+coins, +spawns, +speed or +HP).
- **4 new achievements (65 -> 69)**: Silver Rush, Gold Rush (win those rush tiers), Medal Cabinet (5 gold
  medals), Synergist (trigger a relic synergy in a run - new `synergies_max` stat).
- **Modding v3**: weapons can now define evolutions (`evo_passive` + evo_name/evo_desc/evo_stats, plus
  evo2_* for the alternate form - stats merge over `base`); new `relics` section (built-in stat keys +
  optional `synergy` pairing with any relic, incl. built-ins); new `pets` section (stat bonus + generic
  `ability_kind`: none/heal/zap/nova/shield/coin/gems; auto-unlocked, levels like built-in pets).
  `RELICS`, `RELIC_ORDER`, `RELIC_SYNERGIES`, `PETS`, `PET_ORDER` became `static var` tables. Guide + example
  mod updated.
- **Scenes** (paged comic-style overlay, Enter/Space/Esc + buttons): new-save intro (3 pages, skippable, shown
  once), a **Credits** scene (Settings > Data), a **new hero** celebration with portrait + bio when you buy a
  hero, and a **new stage unlocked** scene (stage tile + blurb + final boss) the first time you visit Stages
  after clearing a stage.
- Selftest 39.1-39.12 + 40.1-40.9 (427 checks): rush tiers (diff/boss count/mutators/tier record +
  achievement), weekly event on the weekly run, Medal Cabinet, scene overlay paging/callback, intro pages,
  hero/stage unlock scenes, credits; modded relic + synergy, modded weapon evo + alt evo offers at Lv 5,
  modded pet bonus + ability tick, cleanup. (Count assertions updated 65 -> 69.)
- Localization is parked for v1.0.0.

## v0.35.2 - Fix: Discord presence stayed "in Horde!.io" after closing the game

- Discord keeps showing the last Rich Presence after the IPC pipe closes - the client has to clear it
  explicitly. `Discord` now sends a pid-only `SET_ACTIVITY` (no `activity`) in `_exit_tree` before closing
  the pipe, so the "playing Horde!.io" card disappears a moment after quitting.
- Selftest 38.1 (406 checks): the exit payload is a pid-only SET_ACTIVITY (no activity field).

## v0.35.1 - Settings tabs scroll (Game tab cut off) + Discord Rich Presence enabled

- **Settings now scroll inside the panel**: the Game tab grew to ~18 rows and got clipped at the panel
  bottom - the Colorblind Palette button was half off-screen and nothing could scroll. Every Settings tab
  (Audio / Game / Keys / Mods / Cheats / Data) now lives in a bar-less ScrollContainer inside the white panel:
  mouse wheel on desktop, swipe on touch. The menu swipe gesture now hit-tests the scroll's global rect so it
  also works inside the panel.
- **Discord Rich Presence enabled**: `scripts/discord.gd` ships with the Horde!.io Discord application's
  APP_ID filled in. Verified against the live Discord client: handshake READY + SET_ACTIVITY accepted
  ("Horde!.io" activity with details/state/timestamps).
- Selftest 37.1 (405 checks): the Game tab is scrollable and the Colorblind Palette button is fully visible
  after scrolling to the bottom.

## v0.35.0 - Bug-fix batch (stuck movement, cheat toggle, results layout, hero art, FPS hitches) + Discord Rich Presence

- **Stuck movement ("always walking up")**: if the window lost focus while a key/stick was held, the release
  event never arrived and the action stayed pressed. main.gd now releases all game actions on
  focus-out / app-pause (`release_inputs()`), before auto-pausing.
- **`~` won't close the cheat panel**: pressing `~` while another overlay was open (e.g. a level-up popping
  over the cheat panel - `overlays.state()` gives level-up priority) re-opened the cheat panel instead of
  closing it. `_on_cheat_key` now checks the cheat/browser boxes directly, and a `_input` hook closes
  cheat/browser on `~` before the GUI sees it (works even with a focused button, any layout).
- **Results stats not centred**: long values (Final build, Item drop) forced the stats panel wider than the
  620px column, pushing it off-centre. Stat values now expand, right-align and word-wrap inside the column.
- **Hero art**: Lumen, Astra and Quartz were palette-swapped copies of Boo's ghost (and Quartz's zig-zag crown
  was off-centre). They now have their own designs: Lumen is a lantern kid, Astra a star-beanie kid (centred
  star antenna + planet emblem), Quartz a crystal kid with a symmetric crystal crown. Boo stays the ghost.
- **FPS hitches**: music loops (~1M GDScript sample ops) and the SFX bank were synthesised on the main thread
  the first time each track played (menu, each biome, boss, overdrive -> up to ~1s freezes). Both now build
  on worker threads. Weapon stats are cached per weapon (rebuilt only on upgrades, not every frame), warden
  barrier pass hoists its radii (O(n*wardens) with precomputed r^2), and idle pickups no longer update their
  sprites every frame (~4x cheaper pickup tick in the heavy benchmark).
- **Discord Rich Presence** (new, optional): pure-GDScript Discord IPC client over the local named pipe
  (`\\?\pipe\discord-ipc-N`) - shows Main Menu / menu name, the stage + hero + kill count during a run (with
  elapsed time), and Stage Clear/Defeated on the results screen. Set `APP_ID` in `scripts/discord.gd` to your
  Discord application id to enable; stays silent without Discord / on web / Linux / selftests.
- Selftest 36.1-36.6 (404 checks): release_inputs clears stuck actions, `~` toggles the cheat panel and wins
  against an overlapping level-up, results stats wrap inside 620px, Discord frame codec, weapon stat cache
  invalidation, audio threads idle in selftest. Dev tools: `--selftest --bench` prints per-subsystem timings.

## v0.34.0 - Mod packs: multiple SVG/PNG icons per mod + mod author

- **Per-entry icon files (packs):** weapons, trinkets, heroes, enemies and bosses in mod.json can each set
  `"icon": "file.svg"` (relative to the mod folder) - put as many SVG files as you want in the folder to make
  a real content pack. PNG / WEBP / JPG icons also work now (decoded and resized to 256x256).
  Lookup order: entry `icon` -> top-level `"icon"` in mod.json -> folder `icon.svg` / `icon.png`.
  A missing or unreadable icon file is reported under Settings > Mods and falls back to the mod icon
  (the pack still loads).
- **Mod author:** new top-level `"author"` field - shown in Settings > Mods ("Name  by author  (id)") and used
  in default credit lines ("Added by mod: My Mod by yourname").
- Example mod is now a mini pack: `author: vo1d`, weapon Sparkler with `sparkler.svg`, trinket Lucky Star with
  `star.svg`, hero/stage using the folder `icon.svg`. Guide (`mods/README.md`) updated with the new
  "Icons + packs" section.
- Selftest 35.1-35.6 (397 checks): author in mods info + credit text, per-entry SVG and PNG icons are distinct
  textures, missing icon falls back + is reported, Mods tab builds with the author line, cleanup.

## v0.33.0 - Modding v2: weapons, trinkets and stages + a Mods manager

- **`weapons` in mod.json**: pick a behaviour `kind` (`proj`, `chain`, `slam`, `lob`, `bee`, `boomerang`,
  `drop`, `spray`, `meteor`, `turret`, `vortex`, `bounce`, `orbit`), override any `base` stat, add `per`-level
  growth and `mile` milestones; `base.cell` picks the projectile sprite from the item art. Modded weapons join
  every stage's weapon pool, appear in Upgrades and the Compendium, and can be the starting weapon of a modded
  hero (`"weapon": "sparkler"`). They don't evolve (no evo hint / evolve offer) but level + overcharge normally.
- **`trinkets` in mod.json**: stat bonuses (`dmg, aspd, speed, hp, crit, armor, regen, leech, gold, xp,
  pickup, rerolls, revives`) that scale with the trinket's level, optional starting `passive`; auto-unlocked
  and equippable in Upgrades > Loadout.
- **`stages` in mod.json**: biome (11 built-in tile sets), difficulty, bosses (built-in or modded; last = final
  boss), boss_kills, spawn `mix`, props, elites/hordes, optional `tint` and `unlock_after` (default: unlocked
  right away). Modded stages show at the end of the Stages list; the Sugar Spire ending is unaffected by them.
- **Mods manager**: new Settings > Mods tab lists every loaded mod (name, id, what it adds - hero/weapon/stage/
  trinket/enemy/boss counts), reports broken JSON as problems instead of failing silently, and has an
  "Open Mods Folder" button on desktop.
- Modded ids get the `mod_` prefix as before; `WEAPONS`, `WEAPON_ORDER`, `TRINKETS`, `TRINKET_ORDER`,
  `TRINKET_PASSIVE` and `STAGES` are now `static var` tables so mods can extend them.
- Selftest 34.1-34.11 (391 checks): mod loader reads the new sections, broken JSON is reported, modded weapon
  stats/icon/hero start, auto-unlocked trinket + its stat mods applied in a run, stage unlock rules, a modded
  stage+hero+weapon run starts and fires, no evolution offer for modded weapons, Mods tab builds, cleanup.
  Also made the 84-weapon-mode test (5.1) more robust against a slow-orbit flake (third retry pass).
- Guides: rewritten `mods/README.md` (weapon kinds, trinket mods, stage fields, Mods tab), expanded
  `mods/example_mod/mod.json.example` (weapon + trinket + stage + hero starting with the modded weapon).

## v0.32.2 - Fix: title FULLSCREEN button covered the UPDATE button on desktop

- The title-screen **FULLSCREEN** button is now only shown in the browser build (mobile browsers have no
  F11). On Windows/Linux it sat in the same top-left corner as the updater's **UPDATE vX.Y.Z** button and
  blocked it. Desktop keeps fullscreen via F11 and Settings > Game > Fullscreen.
- Selftest 33.10: on desktop the title screen shows the UPDATE button and no FULLSCREEN button.

## v0.32.1 - Fix: overlapping icons (icon sheet grid)

- Fixed the `icons` sprite-sheet manifest: it declared **10 rows** while `icons.svg` actually has **11**
  (the 8 weapon icons added in v0.30 formed a new row). Every icon cell was read 12.8 px too tall, so icons
  from the second row down overlapped the row below - most visibly on the title menu buttons (Heroes showed
  hero + skull, Stages flag + clock, Awards medal + heart, ...). `rows` is now 11 (8 x 11 = 88 cells).
- New sprite-sheet integrity selftest (33.8/33.9): every sheet's SVG width/height must divide cleanly into
  cols x rows, and the row count must match the name list (animation-style sheets like heroes excluded) -
  so the manifest can't drift from the art again.

## v0.32.0 - Desktop self-updater (auto-update straight from GitHub Releases)

- New `Updater` autoload: on launch, exported desktop builds ask the GitHub Releases API for the latest
  release. If it is newer than the running version, an orange **UPDATE vX.Y.Z** button appears on the title
  screen. Pressing it downloads the release zip, verifies its sha256, extracts the new exe + pck and relaunches
  into the new version: a tiny helper script waits for the game to exit, swaps `HordeIO.exe`/`HordeIO.x86_64` +
  `HordeIO.pck`, starts the game again and deletes itself. Saves and the `mods/` folder are never touched.
- Settings > Game gained a **Check for Updates** button (manual check with toast feedback - "up to date" or
  "Update vX available").
- Web builds keep updating themselves via GitHub Pages (no updater UI there). Self-update only runs in the
  downloaded desktop build; the editor/selftest reports that gracefully.

## v0.31.0 - Trophy Room + titles, accessibility pack, pause relics, render scale

- **Trophy Room** (new "Trophies" tab on the Awards screen): your Sugarpocalypse Crown, medal counts, best
  relic run, Rumble wins, quest line and achievement progress at a glance, plus the **title picker**.
- **Selectable titles** (8, earned with achievements: Sugar Slayer, Eclipse Breaker, Moonwalker, Quest Master,
  Rumble Regular, Starter Collector, Crown Jewel, Ascender) - the chosen title shows on the title screen and on
  the results header.
- **Screen Shake: FULL / HALF / OFF** (was a plain ON/OFF toggle) - HALF scales every shake to 50%.
- **Render Scale** setting in Settings > Game: 100% / 75% / 50% (`Window.content_scale_factor`) - a built-in
  resolution knob for weaker devices (applies immediately, also at boot).
- **Pause screen** now lists the relics you hold alongside the weapon build.
- Text Size toggle confirmed for all labels/buttons (20px -> 23px at 115%).

## v0.30.0 - Content pack: weapons 25-28, heroes 13-14, Moon biome + boss #10 + stages 26-28, enemies 15-16

- **4 new weapons** (28 total, 84 evo modes): **Boomerang** (Cyclone Return / Twin Boomerang), **Spike Flail**
  (Iron Wrecker / Wide Flail), **Spirit Totem** (Ancestor Storm / Spirit Lance) and **Prism Wand** (Prism
  Cannon / Prism Nova) - each with its own pair of icons.
- **4 new fusions** (16 total): Flail Storm, Spirit Guide, Prism Wheel and Totem Quake.
- **2 new heroes** with brand-new ultimates: **Astra** (Meteor Rain - calls 10 meteors down around you; slow
  aura + 15% XP) and **Quartz** (Prism Blast - a piercing cross of light; crit build, starts with the Prism Wand).
- **Biome #11: Moon** + stages 26-28 after Sugar Spire (**Crater Cove**, **Starfield Ridge**, **Eclipse Core**):
  new moon tiles + 4 moon props, the SHOOTING STARS! hazard, a new music variant, a new weapon pool and
  **boss #10: the Star Devourer** (meteor rain / fan / spark summons / void rings / slam / charge) as Eclipse
  Core's final boss. Clearing the last stage also triggers the ending scene.
- **2 new enemies**: the **Ghoul** (tough moon husk) and the **Spark** (zigzagging wisp).
- **3 new achievements** (65 total): Moonwalker, Ridge Runner, Eclipse Breaker.
- Items screen now shows an "Equipped: <item> Lv N" compare hint on items sharing a slot with an equipped one.

## v0.29.0 - Easy modding, relic synergies + reroll, NG+, speedrun mode, weekly quests, Overdrive events, turtle pet, save profiles

- **Easy Modding**: drop a folder with `mod.json` (+ `icon.svg`) into `mods/` next to the game to add heroes,
  enemies and bosses - no tools needed. Modded heroes are fully playable with your icon as their portrait;
  modded enemies join every stage's spawn pool (~8% chance); modded bosses replace stage final bosses (and
  appear in Boss Practice). Ships with `mods/README.md` (guide) and `mods/example_mod` (template).
- **Separate .pck**: Windows/Linux downloads now contain `HordeIO.exe` + `HordeIO.pck` + `mods/`.
- **Relic synergies**: owning matching relic pairs grants extra run-long bonuses (Storm Crown, Bloodstone,
  Gilded Pact, Iron Will) + a **relic reroll** card on the pick (once per run).
- **NG+ "Second Serving"**: unlocked by clearing Sugar Spire - a Stages toggle; NG+ runs are x1.8 difficulty
  for x1.5 coins with a results banner.
- **Speedrun mode**: a Stages card that starts Clover Park with the timer forced on, records boss splits,
  keeps a saved PB and calls out new records.
- **Weekly Quest Board** on the Missions screen: 3 rotating weekly quests with coin rewards.
- **Overdrive events**: every ~45s in Overdrive - Gold Rush (coins x2 for 20s), Meteor Shower, Elite Rush -
  plus **Overdrive score tiers** that pay out at run end.
- **Pet #7 Tiny Turtle**: +1 armor and a free shield bubble every 22s (unlocks with the ending).
- **Save profiles (3 slots)** in Settings Data + **compressed share codes**: the Copy/Paste save buttons now
  use a compact `HIO1:` code (plain JSON is still accepted on paste).
- **Performance**: frame-time watchdog - if FPS stays under 50, particle bursts are cut further automatically.
- Added `docs/ROADMAP.md` with the planned batches (v0.30 content pack next).

## v0.28.2 - Faster progression + 4th item star

- Global coin income x2.5 (`D.COIN_RATE` applied in `run._finish`) - a full run to the ending is now roughly a
  20h journey instead of 70h+.
- Items can now be awakened to 4 stars (`ITEM_STAR_MAX 3 -> 4`, 4th awakening costs 9000).

## v0.28.1 - Performance patch

- **Rendering**: HiDPI is disabled (`allow_hidpi=false`) - phones, tablets and retina displays now draw the
  720x1280 canvas at 1x pixel density instead of 2x-3x, i.e. up to 4x fewer pixels per frame (the biggest
  frame-rate win on iPad / mobile browsers).
- **Autosave**: the save file is now compact single-line JSON (no pretty printing) and `touch()` coalesces
  saves over 1.5s instead of 0.25s, so bursts of progress updates no longer cause write hitches.
- **Adaptive FX**: when the horde grows past ~110 enemies, particle bursts switch to a 40% budget (hysteresis
  at 80) so particle spam can't tank the frame rate, and return to full when the horde thins.
- **Enemy loop**: per-enemy tint writes are skipped when unchanged (fewer rendering-server calls per frame).

## v0.28.0 - Visual pass, Hero #12, Relic depth, Rumble records, the ending + Crown

- **New art sheets**: `pets.svg` (6 unique pet sprites, used in-run and in the menus), `relics.svg` (12 relic
  icons) and `trinkets.svg` (10 trinket icons + the Crown). Icons can now point at those sheets.
- **Upgrades > Pets tab**: all 6 companions with their own sprites, bonus, ability, level/XP, unlock source and
  a SET button (the heroes-screen companion card shows the new art too).
- **Relic depth**: 3 new relics - **Static Coil** (every 10s zaps 3 nearby foes), **Vamp Fangs** (+2% lifesteal),
  **Mystic Die** (+1 reroll) - plus **Greater Relics** (30% of picks offer one doubled, gold-bordered option) and
  relic pips under the kills counter on the HUD.
- **Hero #12: Lumen** (14,000 coins) with a brand-new **"dome"** ultimate - Sanctuary drops a burning slow-field -
  plus her own 3-pose sprite column and hero trial.
- **Rumble records**: today's best Rumble time + win count on the Stages card; results show "NEW RUMBLE RECORD!".
- **Goals for the new systems** (56 -> 62 achievements): Quest Master, Reliquary, Trinket Tinker, Rumble Regular,
  Starter Collector and Crown Jewel.
- **The ending**: clearing Sugar Spire (final stage) plays a special ending scene and unlocks the
  **Sugarpocalypse Crown** - an insanely overpowered trinket (+50% damage, +40% HP, +20% attack speed, +2 rerolls,
  +2 revives, +25% coins & XP). Results gain a "Final build" recap and a "Relics taken" row.
- **Reset options** (Settings > Data): **Reset Career** wipes progress but keeps settings, the ending flag and the
  Crown; **Reset ALL Data** wipes everything including the Crown.

## v0.27.0 - Quests, relics, Rumble, speedrun timer, candy biome, trinket levels, desktop builds

- New **Quest Line**: 10 one-time guided goals (finish a run, clear Brick Boulevard, evolve a weapon, ...) shown
  at the top of the Awards tab; they complete automatically and pay coins on the results screen.
- **Clover Park Rumble**: a free rotating daily mutator on Clover Park (+25% coins) - a new card on the Stages
  screen. Same mutator for everyone all day, no unlocks needed.
- **Starter-weapon goals**: the first win with each of the 24 starter weapons pays +100 coins (Compendium shows
  starter wins x/24, results show a banner).
- **Gamepad menu navigation**: D-pad / left stick move a visible focus ring between buttons, A / Enter presses,
  B backs out to the title. Menus auto-focus when a gamepad is connected.
- **"NEW RECORD TIME!"** callout on results for first/better clears, plus an optional **Speedrun Timer**
  (Settings > Game): stage PB + live delta under the kills counter and a "Stage PB" row on results.
- **Chest opening animation** when opening or bulk-opening chests.
- **Relic system**: every mini-boss now offers a 1-of-3 minor run-long relic (9 relics: damage, speed, pickup,
  coins, XP, armor, regen, crit, attack speed).
- **Item sets 3 -> 6**: Rookie Set (bonus coin drops), Street Set (+1 free reroll), Garden Set (rainbow gem nova).
- **Biome #10 CANDY + stages 23-25** (Gumdrop Gulch, Licorice Labyrinth, Sugar Spire) with 4 candy props, the
  SODA POP! hazard, new tiles and **boss #9 Cupcake Colossus**; 3 new achievements (56 total).
- **Trinket levels**: duplicate trinket pulls upgrade a trinket to Lv 2 / Lv 3 with stronger effects (Piggy Bank
  +10%/Lv, Lucky Cat +1 reroll/Lv, Bubble Wrap +1 shield charge/Lv, start-passive trinkets grant their passive at
  the trinket's level, Head Start +1 pick/Lv).
- **Desktop builds**: Windows and Linux exports are built and attached to a GitHub Release for every version tag.
- Added **CONTRIBUTING.md** with architecture notes and a modding/content guide.

## v0.26.1 - Results screen: scrollable stats, pinned buttons

- Fixed the results screen overflowing when many stats/banners show (Overdrive, Ascension, seed, item drop,
  achievements, kill chests...): the stats + banners now live in a bar-less ScrollContainer (press-hold-swipe
  or mouse wheel) and the header + Retry/Return buttons stay pinned on screen.

## v0.26.0 - PC/mobile detection: mobile-only UI hidden on desktop

- **Platform detection** (`Save.mobile`): native mobile builds, mobile web feature tags, or a user-agent /
  iPadOS-touch check via JavaScriptBridge (catches iPad Safari in desktop mode).
- **On PC/desktop browsers**: the virtual joystick and its "drag the side" hint are hidden (hint reads
  "WASD / arrows / left stick to move"), touch/mouse-drag joystick input is disabled, the Left-handed Mode
  setting is hidden and ignored, the landscape "rotate your device" prompt never appears, and the web
  start screen + tutorial cards use desktop wording (no "Add to Home Screen" or touch instructions).
- On phones/tablets nothing changes - the full mobile feature set stays active.

## v0.25.0 - Early-game batch: bounties, pacing, kill chests, daily gift

- **In-run BOUNTIES**: every run rolls 2 random mini-objectives (pop N enemies / bank N coins / collect N
  gems / smash N props / pop N elites), shown under the boss progress bar. Completing one pays bonus run
  coins on the spot with a banner.
- **Unlock pacing rework**: hero #2 Bramble costs 250 (was 400); **mutators** now unlock by clearing
  Brick Boulevard and **Chaos mode** by clearing Sunny Dunes (locked buttons say what to clear - the
  Daily/Weekly/Gauntlet chaos runs still work from day one).
- **Lifetime-kill milestone chests**: every 500 total kills pays +100 coins (every 4th milestone, 2,000
  kills, pays +200) and is announced on the results screen.
- **Daily gift**: the first title-screen visit each day gives a small chest - 60-130 coins (bigger with a
  login streak) or a 25% chance at an unowned trinket.

## v0.24.0 - Left-handed mode, landscape guard, Warden, pet abilities & more

- **Left-handed mode** (Settings ▸ Game): mirrors the run controls - the virtual joystick covers the right
  64% of the screen, the ult/dash buttons move to the left, and the hint text flips.
- **Landscape handling**: when the device is held sideways a "ROTATE YOUR DEVICE" prompt appears over menus
  and runs (a live run auto-pauses while it is up and resumes when you rotate back).
- **Low effects toggle** (Settings ▸ Game ▸ Effects: Full/Low): cuts particle burst counts to about a third
  for weaker phones - telegraph rings, damage numbers and critical feedback stay intact.
- **Install-as-app hint**: the first-run web screen now mentions Share ▸ Add to Home Screen.
- **4 more weapon fusions (12 total - every weapon now has a fusion recipe!)**: Honey Bombard (Acorn Lobber +
  Bee Buddy), Scald Geyser (Drip Sprinkler + Tea Kettle), Thunder Comet (Comet Caller + Bolt Caster),
  Storm Blades (Shuriken + Storm Kite).
- **Enemy #14 "Warden"** (new shielder AI): strafes at a distance and projects a barrier - nearby enemies
  take 45% less damage while it lives (the Warden itself is unshielded). Joins castle stages 20-22.
- **Pet abilities**: every companion now has a periodic active, scaling with pet level - Pip's Pup fetches
  nearby gems, Coin Cat drops coins, Night Owl hurls orbs, Buzz Buddy stings/slows, Rebirth Ghost heals,
  Master Dragon breathes fire. Shown in the Heroes-screen companion card.
- **4 new achievements (53 total)**: Fusion Master, Pact Bearer (all 4 blood pacts in one run),
  Fifteen Layers Deep (Ascension 15 clear), Mad Scientist (sandbox run).
- **Screen transitions**: meta screens slide/fade in when navigating.
- **Extra SFX variation**: every sound gets subtle random pitch/volume variation; new "fusion" fanfare.
- **Balance pass**: early stage boss-kill thresholds lowered ~15-20% (Clover Park 600/1700/4200,
  Brick Boulevard 800/2200/5200, Sunny Dunes 960/2600/6100) so early progression flows faster into the
  late-game loop.

## v0.23.2 - Swipe scrolling, no scrollbar

- **Press-hold-swipe scrolling everywhere**: drag any menu list up/down with a finger (or mouse) to
  scroll - works even when the drag starts on top of a button (a 14px deadzone keeps taps working, and
  swipes never click the button they started on). Horizontal drags are left alone.
- **Scrollbar hidden**: menu lists no longer draw a scrollbar or reserve width for one; mouse-wheel
  scrolling still works on desktop.
- v0.23.1 continues below.

## v0.23.1 - Mobile web fixes

- **Menu scrolling fixed on phones**: the browser page can no longer scroll/pinch/zoom or fire
  pull-to-refresh - the exported `index.html` now gets a mobile CSS/meta block via `html/head_include`
  (`touch-action: none`, `overscroll-behavior: none`, `overflow: hidden`, no tap highlight, no long-press
  context menu / iOS gesture-zoom).
- **Touch taps vs. scrolls**: menu ScrollContainers got a 16px touch `scroll_deadzone`, so a wobbling tap
  presses the button instead of scrolling. Scroll positions are remembered per screen and survive rebuilds
  (window resize / fullscreen / rotation).
- **Resize storms coalesced**: `main._on_window_size` is debounced (~150 ms), so the browser URL bar
  sliding away or a rotation no longer rebuilds the screen several times (which used to snap menus back
  to the top - the "can't scroll, acts weird" behavior).
- **No more double input on touch**: `pointing/emulate_mouse_from_touch` is now `false`, so a touch no
  longer fires a second emulated mouse event (this was breaking the in-run virtual joystick and
  double-firing menu buttons on mobile web).
- **On-screen FULLSCREEN button** on the title screen (phones have no F11 key).

## v0.23.0 - Content & infrastructure update

### New content
- **Hero #11 "Boo"** (12,000 coins) - a friendly phantom with *Poltergeist* (dash cooldown -40%) and the
  *Soul Swarm* ultimate (chilly burst + heal). New hero sprite column + arms added to the rounder heroes.
- **Castle of Shadows biome** + **stages 20-22**: Castle Crypt, Haunted Halls, Throne of Shadows - new tile set,
  four new props (candle, armor stand, cobweb, ghost crystal), the **HAUNT!** bolt hazard, its own weapon pool,
  music variant and 3 new achievements (49 total).
- **Boss #8 "Phantom King"** - blinks through walls, will-o-wisp fans, ghost healers, rain of soul bolts.
  Boss Rush is now 8 bosses.
- **Weapon FUSION (tier 3)**: combine two *evolved* weapons into a fused weapon - 8 recipes
  (Storm Pipe, Lava Breaker, Gumball Hurricane, Petal Cyclone, Frostfire Field, Black Moon, Ricochet Top,
  Toy Fortress). Fusion cards show up in the level-up picker with a FUSION cut-in banner.
- **4 Blood Pacts** (was 1): Blood, Glass, Greed and Frenzy - shrines and cursed chests offer random ones.
- **4 new trinkets** (10 total): Clover Chain, Iron Shell, Scope Sight, Zoom Springs (start with a passive Lv 1).
- **2 new mystery events**: the Gambler's Dice (50/50 coin bet) and the Cursed Chest (+1 level-up, +coins, random pact).
- **Named item sets with real effects** (Slime / Astro / Forge): 2 pieces give stats, 4 pieces give a unique proc
  (goo-trail puddles on kills, a star that falls on a foe every 8s, -15% damage taken).

### New systems & modes
- **Chapter progression**: stages now unlock by *clearing the previous stage* - no coin costs. Results announce
  "NEW STAGE UNLOCKED" and locked cards tell you what to clear.
- **Rule-changing Ascension 11-15** (gated behind Throne of Shadows): no hearts / enemies take -20% damage /
  revives disabled / random blood pact at start / enemy speed ramps +1% every 5s.
- **Local leaderboards** (Awards ▸ Records): per-stage best time/medal/asc/kills/level, per-hero bests,
  Boss Rush + Weekly Endless + Overdrive records.
- **SANDBOX runs** on the Stages screen: pick stage, hero, starter weapon and Chaos - no rewards recorded.
- **CHAOS LOADOUT**: one-tap random run - random hero/stage, a random EVOLVED starter weapon, 2 random mutators, Chaos.
- **Evolution cut-in**: slow-mo, flash and a big EVOLVED! / MUTATED! / FUSED! banner with the weapon icon.
- **Key rebinding** (Settings ▸ Keys): move, pause, ultimate and dash, saved per device; Reset to Defaults.
- **Save export/import** (Settings ▸ Data): copy the whole save to the clipboard / import it back.
- **First-run web gate**: a "tap to start" screen on the browser build (unlocks audio, portrait hint).
- **PWA enabled** on the web export (installable / offline-capable).

### Infrastructure
- **CI self-test gate**: the GitHub Pages workflow now runs the headless self-test (220+ checks) before
  exporting; a failing test blocks the deploy.
- Fixed the prop sprite manifest so desert/snow/lava/marsh/toy/sky props reference the correct sheet cells.
- Version numbers started at v0.23.0 (continuing the DESIGN.md log 22.x numbering).

## v0.22.0 and earlier

See [`DESIGN.md`](DESIGN.md) - the development log documents every earlier milestone (logs 1.x through 22.x:
core loop, heroes, weapons, evolutions, biomes, bosses, meta progression, Overdrive, Chaos, daily/weekly
challenges and everything else up to the sky biome update).
