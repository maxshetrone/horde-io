# Horde!.io Roadmap

Planned batches for the game, newest first. Shipped versions are logged in `CHANGELOG.md` and `DESIGN.md`.

## Shipped

- **v0.40.0** - Sugarpocalypse Talent Tree (16 nodes, 4 branches, Rebirth-token costs, permanent across
  Rebirth, RESPEC; effects wired into recompute/setup/relics/pets) + Odyssey camp (3-gift intermission pick
  after each cleared leg: Field Repairs / Relic Satchel / War Chest); selftest 49.1-49.10 / 50.1-50.5
  (510 checks); docs/screenshots/talents.png added.
- **v0.39.3** - fix: pressing ROLL on the boss relic pick froze the run (main._on_pick_result hid the fresh
  pick box opened by the reroll; also fixed for queued picks); selftest 48.1-48.5 (495 checks).
- **v0.39.2** - Stages screen redesign: 2-column stage grid grouped by biome, DAILY button pinned top-right
  (fixed toolbar), special modes moved into a MODES folder sub-screen (with back button); selftest 47.1-47.5
  (490 checks); docs/screenshots/modes.png added.
- **v0.39.1** - fix: PWA manifest orientation 1 (landscape) -> 2 (portrait); Pages manifest patch uses sed
  (no python3 in the runner image); selftest 46.6 (485 checks).
- **v0.39.0** - Odyssey (preview): 12 checkpointed legs (one per biome), carry-over of weapons/passives/relics
  between legs, coin payouts + 3000 clear bonus, records/history tags; balance fix: ascension now multiplies
  stage difficulty and Overdrive ramps from the cleared stage (base_diff); iPad/browser polish: PWA portrait
  manifest patch, iOS standalone meta + Screen Wake Lock, Joystick Size setting; selftest 45.1-45.13 /
  46.1-46.7 (485 checks).
- **v0.38.0** - modes pack: Boss Blitz (bosses back-to-back, relic after each, 70 coins per boss, best record),
  Relic Rush (selected stage + 2 random relics + 25% coins), daily events (6 rotating DAILY_MODS), weekly
  events 6, endless tiers 6 (tier-ups grant +1 reroll); selftest 44.1-44.11 (465 checks).
- **v0.37.0** - content pack #2: Crystal Caverns (biome 12, stages 29-31, boss 11 Crystal Queen, weapons 29-32
  + 4 fusions, relics 13-16 + 4 synergies, pet 8 Gem Moth, enemies Geode + Lancer, 72 achievements) + QoL pack
  (compendium search + relics/pets sections, run history with mode tags, trinket presets); selftest 42.1-42.14
  / 43.1-43.8 (454 checks).
- **v0.36.2** - fix: overlays layer 10 -> 30 so scenes (intro / hero / stage / credits) and menu toasts draw
  ABOVE the menus (they were invisible before); selftest 41.5 + de-flaked medic 12.8 (432 checks);
  docs/screenshots/intro.png added.
- **v0.36.1** - fix: RESET ALL DATA replays the new-save intro immediately (Reset Career keeps it seen);
  selftest 41.1-41.4 (431 checks).
- **v0.36.0** - Boss Rush 2.0 (tiered rushes: Bronze/Silver/Gold, mutators, per-tier records) + weekly events
  + 4 achievements (69 total); Modding v3 (weapon evolutions, relics + synergies, pets); scenes (new-save
  intro, Credits, new-hero & new-stage unlock scenes); selftest 39.1-39.12 / 40.1-40.9 (427 checks).
- **v0.35.2** - fix: Discord Rich Presence clears on exit (was lingering as "playing Horde!.io"); selftest 38.1
  (406 checks).
- **v0.35.1** - fix: Settings tabs scroll inside the panel (Game tab / Colorblind button was cut off); Discord
  Rich Presence enabled (APP_ID filled in); selftest 37.1 (405 checks).
- **v0.35.0** - bug-fix batch: stuck input on focus loss, `~` cheat-panel toggle (+ level-up overlap),
  results stats centred (value wrap), new hero art for Lumen/Astra/Quartz (Boo stays the ghost), audio
  music/SFX synthesis on worker threads + cached weapon stats + cheaper barrier/pickup passes (FPS hitches),
  Discord Rich Presence (optional, APP_ID in scripts/discord.gd); selftest 36.1-36.6 (404 checks).
- **v0.34.0** - mod packs: per-entry SVG/PNG icons ("icon" file per weapon/hero/trinket/enemy/boss) + top-level
  "author" (shown in Settings > Mods + default credits); example mod is a pack; selftest 35.1-35.6 (397 checks).
- **v0.33.0** - modding v2: weapons, trinkets and stages in mod.json (13 weapon kinds, trinket stat mods,
  stages with biomes/bosses/mix/unlock_after), Settings > Mods manager (info + errors + open folder), rewritten
  mod guide + example; selftest 34.1-34.11 (391 checks).
- **v0.32.2** - fix: title FULLSCREEN button is browser-only (it covered the desktop UPDATE button); selftest 33.10.
- **v0.32.1** - fix: icons sheet manifest rows 10 -> 11 (menu/upgrade icons overlapped the next row's icon);
  selftest 33.8/33.9 sprite-sheet integrity (svg dims divide the grid, rows match the name list).
- **v0.32.0** - desktop self-updater: `Updater` autoload checks GitHub Releases at launch, orange UPDATE
  button on the title screen (download + sha256 verify + swap exe/pck + relaunch), "Check for Updates" in
  Settings > Game; web builds keep auto-updating via GitHub Pages.
- **v0.31.0** - Trophy Room (Trophies tab) + 8 selectable titles (title screen + results), accessibility pack
  (Screen Shake FULL/HALF/OFF, Render Scale 100/75/50%, text size), pause screen relic list.
- **v0.30.0** - content pack: weapons 25-28 (Boomerang, Spike Flail, Spirit Totem, Prism Wand) + 4 fusions,
  heroes 13-14 (Astra - Meteor Rain; Quartz - Prism Blast), Moon biome + stages 26-28 (Crater Cove, Starfield
  Ridge, Eclipse Core), boss #10 Star Devourer, enemies Ghoul + Spark, 3 achievements (65 total).
- **v0.29.0** - Easy modding (`mods/<name>/mod.json` + `icon.svg` adds heroes/enemies/bosses; separate
  `HordeIO.pck`; `mods/` folder + guide + example), relic synergies + reroll, NG+ "Second Serving", speedrun
  mode (splits + PB), weekly quest board, Overdrive events + score tiers, pet #7 Tiny Turtle, 3 save profiles +
  compressed share codes, frame-time watchdog.
- **v0.28.x** - visual pass (pet/relic/trinket art, Upgrades > Pets tab), hero #12 Lumen, the ending +
  Sugarpocalypse Crown, reset career/all, performance patch (HiDPI off, coalesced saves, adaptive FX),
  faster progression (coin income x2.5, ~20-25h to finish), 4th item star.

## v1.0.0 - what is left (v0.40.0 shipped the big features)

The feature freeze is here: v0.40.0 was the last minor. Remaining for 1.0.0:

- **Localization**: CSV string tables + `tr()` pass over all UI strings, language picker in Settings > Game
  (EN + one more language to start), locale-aware time/number formatting; ids stay stable for saves/mods.
- **Finale content**: "Sugarpocalypse Rush" - the final boss rush (every boss, awakened modifiers), an
  ending recap scene, updated credits.
- **Story-lite**: optional chapter intro card on first visit to each biome (scenes only, no campaign).
- **Music box**: let players pick any generated loop freely (menu/run/boss/overdrive).
- **Small polish**: more talent nodes / Odyssey rewards (unique trinket or title), balance touch-ups, bug
  bash, save-migration + profile/share-code compatibility checks.
- **Packaging**: 1.0 metadata, refreshed README/screenshots/press blurb, "what's new in 1.0" release notes,
  save-compatibility guarantee with a migration selftest, final tutorial polish.
- **Final QA**: full selftest + windowed shots + `--bench` numbers recorded, changelog rollup, bug bash.

## v1.0.0 scope (LOCKED - all major features shipped by v0.40.0)

Picked by the player: **Odyssey mode** (preview v0.39, camp v0.40) + **Sugarpocalypse Talent Tree** (v0.40)
+ Localization + Finale + Story-lite + Music box + Packaging + Final QA. Local co-op and the branching
adventure map stay parked for after 1.0.

- **Odyssey mode** - SHIPPED: 12 checkpointed legs + carry-over (v0.39), camp intermission gifts (v0.40).
  1.0 polish: a unique reward (trinket/title), achievements, leg-ramp tuning.
- **Sugarpocalypse Talent Tree** - SHIPPED (v0.40): 16 nodes / 4 branches / respec / permanent.
- Everything else in the list above is the 1.0.0 batch itself.

## Run-up plan to v1.0.0 (COMPLETE)

- ~~**v0.37**: content pack #2 + QoL pack~~ (shipped).
- ~~**v0.38**: modes pack (Boss Blitz, Relic Rush, daily events, endless tiers)~~ (shipped).
- ~~**v0.39**: iPad/browser polish + balance fix + Odyssey (preview: legs, carry-over, checkpoint)~~ (shipped).
- ~~**v0.40**: Sugarpocalypse Talent Tree + Odyssey camp intermission~~ (shipped).
- **v1.0.0**: localization + finale + story-lite + music box + packaging + final QA.

## v1.0.0 scope (LOCKED)

Picked by the player: **Odyssey mode** + **Sugarpocalypse Talent Tree** + Localization + Finale + Story-lite +
Music box + Packaging + Final QA (the two other big-feature candidates - local co-op and the branching
adventure map - are parked).

- **Odyssey mode** (THE big one #1) - **preview shipped in v0.39**: 12 checkpointed legs, carry-over, payouts.
  Remaining for 1.0: intermission **camp** between legs (spend coins on boon / weapon upgrade / heal /
  reroll), a unique reward + achievements, polish.
- **Sugarpocalypse Talent Tree** (THE big one #2): a big meta skill tree spent with Rebirth tokens / crowns
  - nodes for every system (weapons, relics, pets, economy), respec option; a whole new progression layer.
- **Localization** (planned): CSV string tables + `tr()` pass over all UI strings, language picker in
  Settings > Game, start with EN + one more language (ES or DE), locale-aware time/number formatting;
  data tables keep ids stable so saves/mods stay compatible.
- **Finale content**: "Sugarpocalypse Rush" - the final boss rush (every boss, awakened modifiers), an
  ending recap scene, updated credits.
- **Story-lite**: stays at scenes - optional chapter intro card on first visit to each biome; no campaign.
- **Music box**: let players pick any generated loop freely (menu/run/boss/overdrive are all synthesized).
- **Packaging**: 1.0 metadata, refreshed README/screenshots/press blurb, "what's new in 1.0" release notes,
  save-compatibility guarantee with a migration selftest, final tutorial polish.
- **Final QA**: full selftest + windowed shots + `--bench` numbers recorded, changelog rollup, bug bash.

## Parked for after 1.0 (not in v1.0.0)

- **Local 2-player co-op**: shared-screen second hero (P2 keyboard/gamepad, or touch on iPad), shared
  camera + separate XP, revive each other; doubles the fun on the couch but touches player/run/UI deeply.
- **Branching adventure map**: node-map adventures (fight/elite/shop/event/boss) with carry-over loadouts -
  a Slay-the-Spire-shaped mode using existing combat.
