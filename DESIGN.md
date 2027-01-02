# Horde!.io - Design Document (Milestone 1 build)

An original, fully offline, fan-style take on the top-down horde-survival genre. No assets, names,
UI copy or data from any commercial game are used: all art is hand-authored SVG, all audio is
synthesized at runtime, and every hero, weapon, enemy, boss, stage and line of text is original.

Engine: Godot 4.8 (GL Compatibility) - GDScript only - Portrait 720x1280 logical (canvas_items, expand).

## How to run

- Editor / normal play: open the project folder in Godot 4.8 and press Play (F5).
- Headless self-test: `godot --path . --headless --fixed-fps 60 -- --selftest`
  (exit code 0 = pass; prints `ok <id> <what>` / `FAIL <id> <what>` and `SELFTEST PASS (n checks)`).
- Windowed self-test + screenshots: `godot --path . --fixed-fps 60 -- --selftest --shots`
  (PNG screenshots of every screen go to `user://shots/`; in `--shots` mode the exhaustive 72-mode
  weapon matrix (24 weapons x base/evolve/mutate) is trimmed to 3 weapons x 3 modes so the screenshot
  pass stays quick - the headless run always covers all of them).
- Performance soak: add `--soak` to the headless run (spawns 350+ enemies with evolved weapons).

## Controls

- Move: WASD / arrows / gamepad left stick + d-pad / touch-drag (or mouse-drag) the left ~64% of the screen (virtual joystick).
- Auto-fire is always on; weapons pick the nearest targets themselves.
- Pause: Esc / P / gamepad Start / HUD button.
- Level-up cards: click or keys 1 / 2 / 3, reroll with R.
- Cheats: `~` (backquote) in a run opens the cheat panel; in menus it opens Settings > Cheats. Esc closes panels.
- Revive prompt: Enter = revive, Esc = give up.
- Fullscreen: F11 anytime (or the Settings > Game > Fullscreen toggle). The HUD and menus rebuild themselves to fit
  the new window size (including on manual window resizes).
- Ultimate: Space in a run, or the round lightning button at the bottom-right of the HUD. Charge fills with kills
  (45 kills for a full cast).
- Dash: Shift, the boots button above the ultimate button, or gamepad B/LB. 0.16s burst with brief invulnerability,
  2.4s cooldown (the HUD shows the remaining seconds).
- Gamepad: left stick/D-pad move, Start pauses, X/RB casts the ultimate, B/LB dashes, A/X/Y pick boon and level-up
  cards 1-3, RB rerolls, A/B confirm/cancel the revive prompt.

## Visual direction

Bright cartoony casual-mobile look. Everything visible is sprite art loaded from SVG sheets through
`scripts/sprites.gd` (AtlasTexture regions + anchors + kit rects). Palette: ink `#2B2140`,
sky `#4FC3F7`, grass `#7ED957`, sun yellow `#FFD23F`, candy pink `#FF6FAE`, tangerine `#FF9F43`,
grape `#9B5DE5`, teal `#2EC4B6`. Text is a rounded system font (SystemFont fallback chain) with thick
ink outlines. All UI uses the 9-slice kit sheet (`assets/ui/kit.svg`): chunky buttons with pressed bounce,
cream panels/cards, rarity-tinted cards, pills, badges, slots, banners, joystick, chests, logo burst.

## Heroes (9) - all playable in this build

| Hero | Trait | HP | Spd | Dmg | AtkSpd | Crit | Start weapon | Unlock |
|---|---|---|---|---|---|---|---|---|
| Pip | Beginner's Luck: +15% XP | 100 | 260 | x1.00 | x1.00 | 5% | Gumdrop Blaster | Free |
| Bramble | Regrowth: +0.5 HP/s | 110 | 250 | x1.00 | x1.00 | 5% | Petal Storm | 400 |
| Volt | Overclock: -12% cooldowns | 85 | 270 | x0.95 | x1.12 | 5% | Zap Coil | 900 |
| Mochi | Chill Aura: foes within 120px slowed 12% | 90 | 280 | x1.05 | x1.00 | 8% | Snowcone Slinger | 1,400 |
| Boulder | Thick Skin: armor 2 | 140 | 235 | x1.10 | x0.90 | 5% | Quake Hammer | 2,200 |
| Nyx | Night Owl: crits deal x2.5 | 80 | 275 | x1.15 | x1.05 | 15% | Moon Orb | 3,200 |
| Honey | Sweet Aura: nearby foes slowed 15% + 0.3 HP/s regen | 95 | 255 | x1.00 | x1.00 | 5% | Bee Buddy | 4,500 |
| Dizzy | Tricky Crits: +10% crit chance, +8% move speed | 90 | 281 | x1.00 | x1.05 | 15% | Spinning Top | 6,000 |
| Splash | Cozy Glow: +20% XP from gems + 0.2 HP/s regen | 88 | 268 | x1.05 | x1.00 | 5% | Firefly Jar | 8,000 |

Base: crit x2, pickup radius 90px, 1 free revive per run (+1 with Guardian Angel gear). Heroes can be
trained (+2% dmg & HP per level, Upgrades > Training).

## Weapons (24) + two evolution paths each (weapon Lv 5 + paired passive at max Lv -> golden EVOLVE card for the primary path, "MUTATE" card for the alternate)

| Weapon | Kind | Evolution | Passive | Evolution effect |
|---|---|---|---|---|
| Gumdrop Blaster | pellets at nearest | Bubblegum Barrage | Trigger Finger | 3 sticky splash pellets, slow |
| Petal Storm | orbiting petals | Hurricane Bloom | Magnet Pal | 6 giant petals, knockback, shockwave ring |
| Zap Coil | chain lightning | Storm Spire | Lucky Clover | 6 jumps, stun, crits per jump |
| Quake Hammer | AoE slam | Tectonic Slam | Muscle Juice | bigger slam + magma cracks |
| Snowcone Slinger | lobbed chill AoE | Avalanche Split | Big Brain | shatters into 4 shards |
| Moon Orb | piercing orb | Eclipse Barrage | Split Shot | 3 big orbs |
| Bee Buddy | homing dart + gem vacuum | Hive Queen | Coin Purse | 3 bees, big vacuum |
| Spinning Top | boomerang pierce | Tornado Top | Zoom Boots | 2 tops that pull enemies in |
| Drip Sprinkler | drop puddles | Geyser Garden | Hard Hat | puddles erupt in geysers |
| Firefly Jar | lobbed burn zone | Sunburst Jar | Iron Guts | bigger jar, searing burn |
| Bubble Pipe | cone of fizzy bubbles at nearest | Bubble Storm | Chunky Rounds | wide cone, pierce 3, knockback |
| Comet Caller | comet strike on a random foe (telegraphed blast) | Star Shower | Whetstone | 3 comets per call, bigger blasts |
| Pocket Turret | deploys a stationary auto-turret (max 8, replaces oldest) | Gatling Nest | Trigger Finger | 2 turrets, fire every 0.3s, longer life |
| Vortex Orb | telegraphed purple vortex that pulls foes in and grinds them | Singularity | Chunky Rounds | 2 giant vortices, crushing pull |
| Bouncy Ball | ricochets between enemies (bounces at Lv 3 & 5, extra ball) | Pinball Panic | Zoom Boots | 2 faster balls, 6 bounces |
| Storm Kite | chain lightning arcs | Thunder Kite | Lucky Clover | 6 arcs, stun, crits per jump |
| Pinwheel | orbiting pinwheel blades (knockback) | Turbo Pinwheel | Trigger Finger | 4 fast blades that swat foes away |
| Tea Kettle | drop scalding tea puddles (burn) | Boiling Over | Hard Hat | big pools, hotter burn, steam pulses |

Alternate evolutions ("MUTATE" cards - same level-5 trigger, different passive):

| Weapon | Alt evolution | Passive | Effect |
|---|---|---|---|
| Gumdrop Blaster | Gumball Gatling | Muscle Juice | relentless stream of fast pellets |
| Petal Storm | Wide Orbit | Scope Lens | huge slow 5-petal ring (r190) |
| Zap Coil | Chain Reaction | Whetstone | 5 jumps, no falloff, can crit |
| Quake Hammer | Ground Zero | Zoom Boots | giant knockback slam, fast cooldown |
| Snowcone Slinger | Frost Field | Mosquito Pal | huge splash, 55% slow for 3.5s |
| Moon Orb | Big Moon | Chunky Rounds | one giant fast piercing orb |
| Bee Buddy | Bee Swarm | Split Shot | 3 bees per volley, fast |
| Spinning Top | Razor Top | Trigger Finger | fast long-range saw |
| Drip Sprinkler | Frost Sprinkler | Scope Lens | huge freezing puddles (slow) |
| Firefly Jar | Bonfire Blast | Firecracker | gigantic burst + long burn |
| Bubble Pipe | Bubble Lance | Whetstone | narrow piercing bubble jet |
| Comet Caller | Meteor Shower | Trigger Finger | 5 small comets per call |
| Pocket Turret | Sniper Post | Scope Lens | one long-range turret, piercing shots |
| Vortex Orb | Pulse Well | Hard Hat | rapid small vortexes that keep foes stuck |
| Bouncy Ball | Critter Ball | Lucky Clover | always crits, 6 bounces |
| Storm Kite | Sky Serpent | Scope Lens | 4 long arcs, no falloff |
| Pinwheel | Windmill | Chunky Rounds | 3 huge slow blades + shockwave ring |
| Tea Kettle | Tea Tempest | Scope Lens | massive scalding flood, slows |

A weapon evolves ONCE: primary or alternate, whichever passive requirement is met first.
Weapons level 1-5; max 6 weapons + 6 passives per run.

## Passives (16, max Lv 5)

Muscle Juice (+8% dmg) - Trigger Finger (+7% atk speed) - Zoom Boots (+6% move) - Iron Guts (+22 max HP) -
Magnet Pal (+22% pickup radius) - Lucky Clover (+4% crit) - Split Shot (+1 projectile at Lv 1/3/5) -
Big Brain (+10% XP) - Coin Purse (+8% coins) - Hard Hat (+1 armor) - Warm Cocoa (+0.4 HP/s regen) -
Scope Lens (+9% weapon range) - Chunky Rounds (+9% shot & blast size) - Mosquito Pal (+0.15 HP per kill) -
Firecracker (foes pop for 8 dmg on death) - Whetstone (+25% crit damage).

## Enemies, elites, bosses

Wobble (swarmer slime) - Grump (chunky zombie) - Zippy (zig-zag bug) - Spitter (strafes and shoots) -
Kaboom (fuses and explodes) - Splitter (splits into 3 minis) - Mini - Chonk (heavy tank) -
Shell (armored turtle: absorbs 45% of all damage) - Medic (keeps its distance and heals nearby foes
for 10 HP every 3s) - Goblin (flees with a coin bag; escapes after 14s, drops a 14-28 coin bag +
rainbow gem if killed) - Mama Slime (keeps mid range and births 2 minis every ~4s) - Bumper (coils up, flashing,
then lunges ~130px at you). Goblins join from stage 1, Shells from stage 2, Medics from stage 3; Mama Slime and
Bumper join the sky stages (17-19).
Elites: x1.45 size, 8x HP, 1.5x dmg, glowing ring, big XP gem + coin bag, announced "ELITE!".
Boss archetypes (3 phases each, pattern kits from data): King Wobble, Conezilla, Dune Maw, Slush King, Magma Golem,
Boom Cloud (lightning rain + spitter storms; joins the rosters of Brick Boulevard and Cinder Cone as the 2nd boss),
Kite Drake (GALE PULL! gust that drags you toward it, fans, bumper summons, rings).
Boss spawns are KILL-DRIVEN: every stage has a roster of 3 bosses with 3 kill thresholds. When your kill count
reaches the next threshold (and no boss is alive), the next boss enters. The first two are MINI-BOSSES (50% HP,
0.84x size, 0.8x damage, half loot, "MINI-BOSS!" banner, field is NOT cleared); killing one announces "BOSS DOWN!"
and gives a 2.5s breather. The third is the stage FINAL BOSS ("BOSS INCOMING!", full stats) - killing it clears the
stage and drops the full coin/gem shower. A boss that stays alive 75s enrages (+50% speed).

## Stages (19)

| Stage | Biome | Diff | Unlock (coins) | Boss roster -> final (kills needed) |
|---|---|---|---|---|
| Clover Park | grass | x1.0 | Free | Slush King, Conezilla, **King Wobble** (800 / 2200 / 5200) |
| Brick Boulevard | street | x1.35 | 500 | King Wobble, Dune Maw, **Conezilla** (920 / 2530 / 5980) |
| Sunny Dunes | sand | x1.75 | 900 | Conezilla, Magma Golem, **Dune Maw** (1040 / 2860 / 6760) |
| Frosty Fjord | snow | x2.2 | 1,400 | Dune Maw, King Wobble, **Slush King** (1160 / 3190 / 7540) |
| Cinder Cone | lava | x2.7 | 2,000 | Slush King, Conezilla, **Magma Golem** (1280 / 3520 / 8320) |
| Moonlit Meadow | grass (dusk tint) | x3.2 | 2,800 | Dune Maw, Magma Golem, **King Wobble** (1440 / 3960 / 9360) |
| Midnight Boulevard | street (night tint) | x3.8 | 3,600 | Slush King, Magma Golem, **Conezilla** (1600 / 4400 / 10400) |
| Scorched Dunes | sand (scorch tint) | x4.4 | 4,600 | Conezilla, Slush King, **Dune Maw** (1800 / 4950 / 11700) |
| Blizzard Fjord | snow (deep-freeze tint) | x5.0 | 5,800 | Magma Golem, King Wobble, **Slush King** (2000 / 5500 / 13000) |
| Inferno Peak | lava (inferno tint) | x5.8 | 7,200 | Dune Maw, Slush King, **Magma Golem** (2240 / 6160 / 14560) |
| Mushroom Marsh | marsh | x6.5 | 8,600 | King Wobble, Slush King, **Dune Maw** (2560 / 7040 / 16640) |
| Glowcap Grotto | marsh (gloom tint) | x7.4 | 10,200 | Magma Golem, Boom Cloud, **Conezilla** (2880 / 7920 / 18720) |
| Mycelium Core | marsh (ember tint) | x8.4 | 12,000 | Slush King, Magma Golem, **Boom Cloud** (3200 / 8800 / 20800) |
| Toybox Terrace | toy | x9.4 | 14,000 | Dune Maw, King Wobble, **Magma Golem** (3520 / 9680 / 22880) |
| Clockwork Closet | toy (dust tint) | x10.4 | 16,200 | Slush King, Conezilla, **Boom Cloud** (3840 / 10560 / 24960) |
| Grand Gearworks | toy (steel tint) | x11.4 | 18,600 | Magma Golem, Slush King, **Boom Cloud** (4160 / 11440 / 27040) |
| Cumulus Crossing | sky | x12.4 | 21,000 | Kite Drake, Boom Cloud, **Dune Maw** (4480 / 12320 / 29120) |
| Thunderhead Top | sky (storm tint) | x13.4 | 23,600 | Slush King, Kite Drake, **Conezilla** (4800 / 13200 / 31200) |
| Sky Citadel | sky (gold tint) | x14.4 | 26,400 | Magma Golem, Boom Cloud, **Kite Drake** (5120 / 14080 / 33280) |

Stages 6-10 remix the five biomes with a `tint` color (applied to tiles + props in world.gd and to the stage-select
swatch), a harsher enemy mix (chonk/splitter/kaboom early), faster elite/horde timelines and higher boss kill
thresholds. Stages 11-13 use a brand-new sixth biome, marsh: its own 4-tile set (marsh_a..d), 4 props
(shroom_red, shroom_blue, reed, stump) and the SHROOM POPS! eruption hazard; 12/13 add tints. Stages 14-16 use the
seventh biome, toy: pegboard/block tiles (toy_a..d), props block_tower/teddy/robot_toy/gear_pile and the
WIND-UP WHIRL! gust hazard; 15/16 add tints. Stages 17-19 use the eighth biome, sky: cloud tiles (sky_a..d), props
cloud_puff / sky_balloon / wind_vane / kite_stack and the THUNDER TROUBLE! bolt-strike hazard; Sky Citadel's final
boss is the new Kite Drake. Unlock is purely coin-gated. Once Mycelium Core is cleared, every stage's card gains an
ASC picker (see below).

## v0.40.0 - Sugarpocalypse Talent Tree + Odyssey camp (log 49.x / 50.x)

- D: TALENT_BRANCHES [might, fortune, relics, spirit], TALENT_BRANCH_INFO (name/tag/color/icon), TALENT_ORDER
  (16), TALENTS: id -> {name, desc, branch, tier, cost, req, icon, effect keys}. Chains within a branch; total
  25 tokens. Effect keys: dmg/aspd/hp/speed/pickup/xp/gold (multipliers), rerolls, starter_lvl, start_relics,
  relic_rerolls, greater, relic_power, pet_lvl.
- save.gd: defaults "talents": []; do_rebirth keeps talents; has_talent / talent_count / talent_sum(key) /
  talent_req_ok / buy_talent(id) (req + cost in rebirth tokens) / respec_talents() -> refunded int.
  pet_level adds int(talent_sum("pet_lvl")).
- Hooks: player.setup (rerolls += talent rerolls; starter level maxi(wm_start_lvl, 1 + starter_lvl));
  player.recompute appends (1 + talent_sum(key)) to max_hp/speed/dmg/aspd/pickup/xp/gold; run begin
  relic_rerolls = 1 + relic_rerolls; _open_relic_pick greater chance 0.30 + greater; _ready start relics =
  talent start_relics (+ RELIC_RUSH_N when relic_rush); _apply_relic multiplies every effect by
  rp = 1 + talent_sum("relic_power").
- screens.gd: Upgrades tabs 128 -> 104 wide, hbox 10 -> 8, 6th tab "Talents" (2ec4b6); dispatch
  upg_tab == "talents" -> _build_talents_tab(list) (header w/ tokens + owned/16, RESPEC two-tap via
  _confirm_respec + _respec_pressed, per-branch header + tier cards + "▼" connectors, BUY/OWNED/LOCKED
  buttons); _buy_talent. _confirm_respec reset in show_screen.
- Odyssey camp: save odyssey_camp_opts(leg) = [repair (lowest carried weapon +1 lvl, or coins if maxed),
  relic (deterministic un-owned relic via hash("camp:leg:owned"), or 150 coins), coins (150+60*leg)];
  odyssey_camp_apply(id, leg) -> msg string mutating carry / add_coins. main: _camp_stats set in _on_results
  for winning non-final odyssey legs (not in selftest); quit_to_title -> _open_odyssey_camp(leg) ->
  overlays.show_pick("ODYSSEY CAMP", ...) with _on_camp_pick(idx, leg) -> hide_pick + apply + toast. start_run
  clears _camp_stats.
- Selftest _t_features38 (49.1-49.10) + _t_features39 (50.1-50.5) + shot("talents") (08_talents.png).
  Total 510 checks. v0.40.0.

## v0.39.3 - fix: relic pick ROLL froze the run (log 48.x)

- BUG: main._on_pick_result() did `run.resolve_pick(idx)` then `overlays.hide_pick()` unconditionally. For
  the relic pick's ROLL option resolve_pick -> _open_relic_pick -> _open_pick -> _open_pick_now emits
  pick_opened -> main._on_pick_opened -> overlays.show_pick() (hide_pick + new pick_box), and then the
  outer hide_pick() freed the new box: run paused + pick_kind "relic" + no overlay = frozen until ESC/resume
  (pick lost). Same for pick_queue pops. FIX: only hide when `run.pick_kind == ""` after resolve_pick.
  (Level-up already had this guard via `if not run.choosing`.)
- Selftest _t_features37 (48.1-48.5: relic pick opens w/ ROLL at idx 3; ROLL keeps a pick open, reroll
  spent, no second ROLL; take applies relic + unpauses; choosing=true queues a pick which opens after the
  first resolves; last close unpauses). Total 495 checks. v0.39.3.

## v0.39.2 - Stages screen redesign: 2-col grid + pinned DAILY + MODES folder (log 47.x)

- screens.gd: `_build_stages()` now renders a fixed toolbar (y 116, h 64: MODES 168w at x18, CHAOS 128w at
  x194, NG+ 122w at x328, DAILY 232w pinned at vs.x-18-232) + `_scroll(192, 150)` with stages grouped BY
  BIOME (bio_order / bio_stages dicts, since biomes repeat non-contiguously: grass = clover_park +
  moonlit_meadow etc.) - one 22pt header + a GridContainer(columns=2, sep 10) per biome, cards from the new
  `_stage_card(s)` helper (swatch 58, name 19, "x.. | Boss: ..", desc 12, status line, best asc, 20px medal
  pips + Medal 96x46 / Asc 84x46 buttons, Select/SELECTED/LOCKED 58 tall, weapon-pool tip). Bottom START bar
  unchanged.
- The old mode cards (daily card, rumble, speedrun, weekly, weekly endless, boss rush, blitz, relic rush,
  odyssey, boss practice, chaos loadout, sandbox, mutators, seed box) moved verbatim into `_build_modes()`
  (cur = "modes", `_header("MODES", "stages")`, scroll(122)); dispatch added in show_screen; `_open_modes()`
  from the MODES button.
- Selftest: 44.10 / 45.11 / 45.12 now goto("modes"); new `_t_features36` (47.1-47.5: toolbar + stage names,
  12 2-col grids with 31 cards, DAILY button outside any ScrollContainer at x>400/y<200, MODES screen holds
  every card, back returns to stages) + `shot("modes")` (41_modes.png). Total 490 checks. v0.39.2.

## v0.39.1 - PWA orientation fix (log 46.6)

- Godot web export `progressive_web_app/orientation`: 0 any / 1 landscape / 2 portrait -> set 2 (v0.39.0 set 1
  and the manifest came out landscape). deploy-pages.yml manifest patch switched from python3 (missing in
  the runner image) to sed. Selftest 46.6 checks orientation=2.

## v0.39.0 - Odyssey (preview) + iPad/browser polish + asc/Overdrive fix (log 45.x / 46.x)

- D: ODYSSEY_BIOMES (12), ODYSSEY_PAY 180, ODYSSEY_PAY_STEP 60, ODYSSEY_CLEAR_PAY 3000; odyssey_legs();
  odyssey_leg_stage(leg) = last STAGES entry of that biome (leg 0 = last grass stage, leg 11 = last crystal).
- save.gd: defaults odyssey {"active": false, "leg": 0, "carry": {}, "best_leg": 0, "clears": 0, "runs": 0};
  odyssey_unlocked() (eclipse_core cleared), odyssey_state(), odyssey_start(), odyssey_abandon();
  flush_run: odyssey block (win -> leg+1, carry = rs.carry_out, best_leg, pay 180+60*leg, leg 12 -> +3000,
  clears+1, back to idle; loss keeps checkpoint; runs+1); stage-best update excluded for odyssey runs;
  history tag "Odyssey N". settings default joy_scale "normal".
- run.gd: vars odyssey (-1) / carry; opts odyssey + carry; full weapon pool; _ready -> _apply_carry() when
  carry present (weapons: match starter or add_weapon then set lvl/evo, passives clamps, recompute,
  _on_weapons_changed, relics via _apply_relic); cleared branch -> _finish(true) for odyssey legs;
  _note_stage_clear excluded; rs gets "odyssey" + "carry_out" (_carry_snapshot: starter/weapons [id,lvl,evo]/
  passives/relics).
- BALANCE FIX: base_diff was only set inside the ng branch -> asc runs used ASC_DIFF as an absolute diff and
  Overdrive restarted from x1.0. Now base_diff = diff for every run (before asc), so asc multiplies stage
  diff and _start_overdrive ramps from the cleared stage's difficulty.
- screens.gd: Odyssey card on Stages (locked / idle START / active "LEG n / 12 (CHECKPOINT SAVED)" + CONTINUE
  + ABANDON) -> _start_odyssey / _continue_odyssey / _abandon_odyssey; Records "Odyssey: best leg ...";
  Settings > Game "Joystick Size" button -> _cycle_joy_scale (small/normal/large).
- hud.gd: _js scale (0.85 / 1.0 / 1.2 from joy_scale) applied to joystick base 190, knob 78, throw 86,
  _fixed_center / _reset_stick_ui / _show_stick / _drag_to.
- overlays.gd: results ODYSSEY LEG row + "ODYSSEY LEG n CLEARED! +coins" / "ODYSSEY COMPLETE!" banner.
- Web: export_presets progressive_web_app/orientation 0 -> 1 (portrait); head_include gains apple-mobile-
  web-app meta + Screen Wake Lock script; deploy-pages.yml step "Patch PWA manifest" (short_name, theme_color,
  scope, id via python3).
- Selftest _t_features34 (45.1-45.13) + _t_features35 (46.1-46.7); total 485 checks. v0.39.0.

## v0.38.0 - modes pack: Boss Blitz, Relic Rush, daily events, endless tiers (log 44.x)

- D: BLITZ_DIFF 1.15 / BLITZ_RAMP 0.10 / BLITZ_HP 0.14 / BLITZ_DMG 0.08 / BLITZ_PAY 70 / RELIC_RUSH_N 2 /
  RELIC_RUSH_COINS 1.25; WEVENTS 4 -> 6 (golden, tide); new DAILY_MODS (6: treasure, horde, speedy, tank,
  glass, scholar); OD_TIERS 4 -> 6 (append 110000, 190000).
- run.gd: opts blitz / relic_rush (vars blitz, blitz_i, blitz_n, relic_rush, daily_mod, endless_tier);
  blitz diff = BLITZ_DIFF (x1.5 chaos) and base_diff = diff; full weapon pool; _ready sets boss_delay 1.2
  and (relic rush) applies 2 random relics via _apply_relic over a shuffled pool; _check_boss_spawn blitz
  branch cycles BOSS_ORDER[blitz_i] and scales hp/dmg per index; _boss_die: fin excludes blitz, blitz_i/n
  += 1, diff += BLITZ_RAMP, boss_delay 2.6, relic pick after each boss (existing _open_relic_pick path,
  skipped in selftest); _finish adds blitz / blitz_kills / relic_rush / daily / daily_mod to rs; daily runs
  apply the daily event multipliers (coins/spawn/espd/ehp/dmg_taken/xp); overdrive loop: endless tier-ups
  (while kills >= OD_TIERS[endless_tier]: tier += 1, player.rerolls += 1, announce + fx ring).
- save.gd: defaults blitz {"best": 0}; daily_modifier() = hash("sn-dmod:" + today); flush_run: blitz record +
  BLITZ_PAY per boss + rs blitz_bonus / blitz_best; history mode tags Blitz N / Relic Rush / Daily.
- screens.gd: daily card shows "TODAY'S EVENT: ..."; new Boss Blitz + Relic Rush cards after Boss Rush;
  _start_blitz / _start_relic_rush; Records line "Boss Blitz best: N bosses | Relic Rush: ...".
- overlays.gd: results rows BOSS BLITZ / RELIC RUSH / DAILY EVENT + "BOSS BLITZ - N bosses down!" banner.
- Selftest _t_features33 (44.1-44.11); total 465 checks. v0.38.0.

## v0.37.0 - content pack #2 (Crystal Caverns) + QoL pack (log 42.x / 43.x)

- BIOME #12 "crystal": HAZARDS (eruption CRYSTAL SPURS!), BIOME_MUSIC [134,-1], BIOME_WEAPONS pool (10),
  tile_row 11 (tiles.svg row 11: crystal_a..d, height 3072). mods.gd BIOME_ROW crystal 11, tile_row clamp 0-11.
- WEAPONS 28 -> 32: shard (proj, 16 dmg 0.7s, pierce 1; evo Shard Storm + scope, evo2 Shard Fan + split),
  gem (bounce, 18 dmg, 3 bounces; evo Gem Burst + clover always-crit 6 bounces, evo2 Gem Barrage + trigger),
  chime (chain, 4 jumps; evo Resonant Chimes + cocoa 8 jumps stun 0.25, evo2 Chime Chorus + brain 6 jumps
  stun 0.3), beacon (turret, 12 dmg, life 10; evo Beacon Array + chunky pierce 2, evo2 Prism Bastion + muscle).
  icons.svg row 12 (height 1536; names w_shard, w_shardstorm, w_gem, w_gemburst, w_chime, w_chimering,
  w_beacon, w_beaconx).
- FUSIONS 16 -> 20: glasscannon (turret: beacon+sentry), gemstorm (bounce always-crit: gem+top), chimerush
  (chain 10 jumps stun 0.3: chime+zap), shardwheel (boomerang pull: shard+shuriken). Every weapon still covered.
- RELICS 12 -> 16 (multi-key relics already supported by _apply_relic): taffy_core (dmg 1.06 + aspd 1.06),
  sugar_rush (spd 1.10 + pickup 1.10), golden_spoon (coin 1.20 + xp 1.08), iron_cupcake (armor 1 + regen 0.4).
  relics.svg rows 2 -> 3 (height 768, cells 12-15 + 2 blank names). RELIC_SYNERGIES 4 -> 8: sweetfire,
  fleetfoot, midas, fortified.
- PET #8 "moth" (Gem Moth): stat crit 0.03, pets.svg cols 7 -> 8 (moth cell 7), unlock = prism_palace cleared
  (pet_unlocked), run.gd _pet_ability "moth": every 11s slows nearest foe in 420px (32 dmg * pl, slow 0.5/1.8s).
- ENEMIES 16 -> 18: geode (chase, armor 0.35, hp 185), lancer (lunger, lunge 860, cd 2.4); monsters.svg cols
  18 (cells 16, 17). BOSS #11 crystal_queen (hp 12500, rain/fan/summon lancer/ring/slam/charge); bosses.svg
  cols 10 -> 11 (width 4224, cell 10).
- STAGES 28 -> 31: glitter_grotto (26.4), geode_gardens (27.9), prism_palace (29.5 - crystal_queen final),
  tile_row 11, mixed with geode + lancer. ACHIEVEMENTS 69 -> 72 (clear_glitter_grotto / clear_geode_gardens /
  clear_prism_palace).
- QoL: screens.gd _build_compendium -> search LineEdit (var _comp_query, _fill_compendium rebuilds dyn vbox;
  filters weapons/enemies/bosses/items/relics/pets) + new RELICS/PETS sections. save.gd history 10 -> 40
  entries with "mode" + "asc" (flush_run); Records tab adds RUN HISTORY (last 40, mode tags). Trinket presets:
  save.gd trinket_preset / save_trinket_preset / apply_trinket_preset, settings.trinket_presets [[], []],
  Upgrades > Loadout rows SAVE n / LOAD n. BIOME_TITLES += candy / moon / crystal.
- Selftest counts bumped (2.2, 18.23, 19.1, 22.1, 22.13, 23.1, 24.1, 27.12, 27.24, 27.26, 28.1, 28.4, 28.14,
  30.9, 31.1, 40.9) + new _t_features31 (42.1-42.14) and _t_features32 (43.1-43.8). Total 454 checks. v0.37.0.

## v0.36.2 - overlays layer fix: scenes/toasts above menus (log 42.x)

- BUG: overlays.gd `layer = 10` < screens.gd `layer = 20`. Overlays only ever showed in runs because
  main.start_run sets screens.visible = false; on menus (title/heroes/stages/settings) every overlay box and
  toast was painted behind the visible menu layer -> intro/hero-unlock/stage-unlock/credits scenes invisible,
  daily-gift + updater toasts invisible. Fix: overlays.layer = 30 (screens 20, hud 5). Verified by rendering
  the intro scene in a windowed --shots run (previously the shot showed only the title screen; now the scene
  panel is on top - saved as docs/screenshots/intro.png).
- Selftest 41.5: overlays.layer > screens.layer. Also de-flaked 12.8: medic first-heal cooldown is
  rng.randf()*1.6 and the wounded test wobble walks ~95px/s out of the medic's 130px heal radius when the
  roll is late -> test sets run.eshott[mi] = 0.05. Total 432 checks. v0.36.2.

## v0.36.1 - RESET ALL DATA replays the intro (log 41.x)

- main._maybe_intro: dropped the Save.selftest early-return (main only calls it on the non-selftest boot
  path; screens only on the real reset button) so tests can drive it.
- screens._reset_all_pressed: calls app._maybe_intro() after Save.reset_progress() -> the fresh-save intro
  scene shows right after "ALL data reset!" (intro_done is stored in data["settings"], so a full reset
  clears it; Reset Career keeps settings and never replays the intro).
- Selftest _t_features30 (41.1-41.4, total 431). v0.36.1.

## v0.36.0 - Boss Rush 2.0 + endgame, Modding v3, scenes (log 39.x / 40.x)

- data.gd: RUSH_TIERS [{bronze 2.2/8/1000/[], silver 2.6/8/2500/[fury], gold 3.1/10/5000/[fury,swarm]}];
  WEVENTS (swarm/bounty/rushhour/tank: spawn/coins/espd/ehp mults); ACHIEVEMENTS + rush_silver, rush_gold,
  gold_5 (special gold_medals_5), synergist (stat synergies_max). RELICS/RELIC_ORDER/RELIC_SYNERGIES/
  PETS/PET_ORDER became static var (mods extend them).
- save.gd: rush default gains "tiers": {}; rush_tier_rec(id); flush_run records per-tier wins/best_time
  (rs["rush_tier_best"]) + stats.synergies_max; check_achievements + ach_state handle the 3 new specials;
  weekly_event() = D.WEVENTS[hash("sn-wevent:"+week_key()) % n]; mark_stage_cleared also stores
  data["stages"]["unseen_unlock"]; take_unseen_unlock() consumes it; pet_unlocked() true for "mod" pets.
- run.gd: rush_tier/rush_n/weekly_event fields; begin() reads rush_tier (diff from tier), weekly applies the
  event mults; _check_boss_spawn/_boss_die/_finish use rush_n + tier reward; rs carries rush_tier(_id/_name),
  synergies, weekly_event. _pet_ability: mod_ pets -> _pet_ability_mod(ability_kind).
- main.gd: start_run merges tier "muts" into opts.mutators for rush; Sp preload; scenes: _maybe_intro
  (fresh save, intro_done setting), intro_pages (3 pages), _maybe_unlock_scene (called from goto("stages"),
  not in selftest), show_hero_unlock_scene, show_credits; _unhandled_input scene keys (Enter/Space next,
  Esc skip).
- overlays.gd: generic scene overlay - scene_box/_scene_pages/_scene_i/_cb_scene, show_scene(pages, cb),
  _render_scene (title/img/text/NEXT-or-CONTINUE + SKIP + page counter), _on_scene_next/_on_scene_skip/
  _finish_scene/hide_scene; state() "scene" (after ending); hide_all includes it.
- screens.gd: Stages rush card shows tier name/desc/reward/record + cycle button (rush_tier_sel) and passes
  rush_tier to start_run; weekly card shows the week's event; _buy_hero opens the hero unlock scene;
  Settings > Data got a Credits button (_open_credits).
- mods.gd v3: _merge_stats(target, src) helper (base + evo_stats reuse); _add_weapon reads evo_passive /
  evo_name / evo_desc / evo_stats and evo2_* (evo icon = mod icon); _add_relic (RELIC_STAT_KEYS, "mods" alt
  dict, "synergy" {with,name,desc,...} -> D.RELIC_SYNERGIES id "modsyn_<a>_<b>"); _add_pet (stat whitelist,
  ability_kind whitelist, PET_ABILITY_TEXT default, register "pets" sheet, "mod": true); loaded/info counts
  gain relics/pets; _load_file order now weapons, trinkets, relics, pets, heroes, enemies, bosses, stages.
- Selftest: _t_features28 (39.1-39.12), _t_features29 (40.1-40.9); count asserts 65 -> 69 (22.13, 24.1,
  27.26, 28.14, 31.1); total 427 checks. v0.36.0.

## v0.35.2 - Discord presence clears on exit (log 38.x)

- Discord keeps the last activity for an app id after the socket closes; only an explicit
  SET_ACTIVITY {args:{pid}} (no activity) removes it. discord.gd: `clear()` (writes clear_payload(nonce)
  + _drain) called from `_exit_tree` before closing the pipe; static `clear_payload(nonce)` ->
  '{"cmd":"SET_ACTIVITY","args":{"pid":%d},"nonce":"%s"}'. Verified live: clear reply is data:null.
- Selftest _t_features27 (38.1, total 406). v0.35.2.

## v0.35.1 - settings scroll + Discord APP_ID (log 37.x)

- screens._build_settings: the white panel now hosts a bar-less ScrollContainer (scroll_deadzone 16, empty
  scrollbar styleboxes, h-scroll disabled) with the body VBox inside; `_cur_scroll = sc` so the swipe
  gesture + wheel work. screens._input now hit-tests `_cur_scroll.get_global_rect()` (the old local-rect
  test assumed the scroll was a direct child of the full-rect content; inside the panel local != global).
  Fixes the clipped Game tab (Colorblind Palette button half off-screen, nothing scrollable).
- scripts/discord.gd APP_ID filled in (user's Discord application): verified live - handshake REPLY op=1
  DISPATCH READY, SET_ACTIVITY reply echoes name "Horde!.io", application_id, details/state/timestamps;
  clearing with {"pid":..} returns data null. Replies include "nonce" so _drain's nonce match works.
- Selftest _t_features26 (37.1, total 405): Game tab max_value > page + Colorblind button inside the scroll
  rect after scrolling to bottom. v0.35.1.

## v0.35.0 - bug-fix batch + Discord Rich Presence (log 36.x)

- INPUT STUCK: main.release_inputs() calls Input.action_release for move_*/ult/dash/pause; called from
  _notification on NOTIFICATION_APPLICATION_FOCUS_OUT / NOTIFICATION_APPLICATION_PAUSED (a held key whose
  release was missed while unfocused otherwise stays pressed -> "always walking up").
- CHEAT TOGGLE: overlays.state() prefers levelup/results/etc over "cheat", so ~ while a level-up was up
  re-opened the cheat panel. _on_cheat_key now checks overlays.cheat_box / browser_box directly; a main._input
  hook closes cheat/browser on ~ before GUI dispatch (focused buttons can't swallow it).
- RESULTS: overlays._stat_row now lets the value label expand/right-align/word-wrap (label no longer
  expands) -> the panel can't exceed the 620px column; stats stay centred.
- ART: heroes.svg columns 11-13 (lumen/astra/quartz) redrawn as distinct characters (lantern kid / star-beanie
  kid with centred star antenna / crystal kid with symmetric crystal crown); boo (col 10) kept as the ghost.
- PERF: audio.gd builds SFX + music loops on Thread workers (mutex-protected sfx dict; music_cache written on
  main in _process; _noise uses a local RNG; stop_all/_exit_tree join threads; fast/selftest keeps sync sfx
  only). player.gd caches weapon stats on the weapon dict ("_st", erased in _on_weapons_changed).
  run.gd: barrier pass precomputes r^2 per warden (measured 1025us vs 1324us in a 300-enemy/150-warden
  bench; a spatial-grid variant was slower - GDScript dict lookups ~12x a float check); idle pickups skip the
  per-frame bob/transform writes (25us -> 2us at 30-200 pickups). Dev: `--selftest --bench` prints
  per-subsystem timings (headless + real-windowed fps).
- DISCORD RPC: scripts/discord.gd autoload ("Discord"). Pure-GDScript IPC: FileAccess.open("\\\\?\\pipe\\
  discord-ipc-N", READ_WRITE) (the plain \\\\.\\pipe\\ form fails Godot's stat check; \\\\?\\ works),
  frames = u32LE op + u32LE len + JSON. Handshake {v:1, client_id}, waits for READY / CLOSE; SET_ACTIVITY
  with details/state/timestamps.start; throttled 4s via _process; replies drained synchronously (answers
  PING with PONG, bail on CLOSE). API: set_menu(screen) / set_run(stage, hero) / set_run_kills(k) (called
  every 5s from run) / set_result(win, stage, hero); hooks in main.goto/start_run/_on_results. Disabled when
  APP_ID == "" / web / non-Windows / selftest. Verified against the real Discord client: pipe opens, handshake
  written, Discord answered with a framed CLOSE {code 4000 Invalid Client ID} for the dummy id.
- Selftest _t_features25 (36.1-36.6, total 404) + _t_bench (--bench, not a check). v0.35.0.

## v0.34.0 - mod packs: per-entry icons + author (log 35.x)

- mods.gd: `_tex_from_file(p)` rasterizes .svg or decodes raster images (Image.load on the globalized path,
  resized 256) -> PNG/WEBP/JPG mod icons work; folder default is icon.svg or icon.png. `_icon_for(dir, entry,
  fallback, cache)` resolves an entry's `"icon"` relative to the mod folder (per-mod cache, one texture per
  file); missing file -> ERRORS "mod: icon file not found: x.svg" + fallback; unreadable -> "could not read
  icon". `_load_file` builds `author` / `credit` (name or "name by author"), passes credit to _add_* (default
  descs read "Added by mod: <name> by <author>"), stores "author" in MOD_INFO, and passes the per-entry icon
  to each _add_* call. Top-level `"icon"` now also uses _tex_from_file and reports a missing file.
- screens.gd Mods tab: title line "Name  by author  (id)".
- example_mod: sparkler.svg + star.svg added, mod.json.example has "author": "vo1d" and per-entry "icon"s.
- Selftest `_t_features24` (35.1-35.6, total 397): pack mod with icon.svg folder default + w.svg/h.svg/pic.png
  per-entry icons + a missing.svg; checks author info, credit bio, distinct icon textures, fallback + ERRORS,
  Mods tab, cleanup. v0.34.0.

## v0.33.0 - modding v2: weapons, trinkets, stages + Mods manager (log 34.x)

- data.gd: WEAPON_ORDER, WEAPONS, STAGES, TRINKET_ORDER, TRINKETS, TRINKET_PASSIVE became `static var` (const
  containers are read-only at runtime, mods must mutate them). New statics: MOD_WEAPON_POOL (ids appended to
  every run's weapon_pool in run._setup), TRINKET_MODS (id -> {stat: per-level fraction}).
- mods.gd: `_load_file` now parses with JSON.new() (a broken file lands in ERRORS instead of a console error),
  resets/records MOD_INFO + ERRORS (for Settings > Mods), loads sections in order weapons -> trinkets -> heroes
  -> enemies -> bosses -> stages so heroes can use mod weapons and stages can use mod bosses. New:
  `_add_weapon` (kind whitelist WEAPON_KINDS + per-kind WEAPON_BASE defaults; base overrides numeric stats,
  "cell" validated against the items sheet, "tint" -> Color; per defaults to +25% dmg/lvl; mile keys to int;
  evo_* fields empty so nothing offers an evolution), `_add_trinket` (def "mod": true, TRINKET_MODS,
  optional passive), `_add_stage` (biome whitelist + BIOME_ROW default tile_row, bosses padded to 3 keeping
  mod ids at the end = final boss, boss_kills, props validated against props sheet, mix validated against
  ENEMIES with >=2 entries, elites/hordes, tint, unlock_after; appended with "mod": true). `_add_hero` resolves
  "weapon": "sparkler" -> "mod_sparkler" before falling back to gumdrop.
- run.gd: weapon_pool += MOD_WEAPON_POOL; _evo_hint returns "" without a valid evo_passive; _build_choices
  skips evo offers for weapons without one (and guards PASSIVES.has); _make_card drops the trailing newline
  when no hint, oc icon falls back to def.icon; the ending condition is now id == "sugar_spire" only (was also
  "last stage in STAGES", which a modded stage appended at the end would have hijacked).
- player.gd: _fire_lob honours st.cell; recompute applies TRINKET_MODS (dmg/aspd/speed/hp/gold/xp/pickup
  mults, crit/armor/regen/leech adds) * trinket_level; setup adds rerolls/revives from TRINKET_MODS.
- save.gd: trinket_unlocked() -> true for defs with "mod": true; stage_unlocked()/stage_requirement() honour
  "mod" stages: unlock_after "" = unlocked, else require that stage cleared.
- screens.gd: Settings tabs now Audio/Game/Keys/Mods/Cheats/Data (tab width 106); `_build_mods_tab` lists
  MOD_INFO cards (Adds: N heroes, N weapons, ...), ERRORS lines, "Open Mods Folder" (OS.shell_open, desktop
  only); the Compendium weapon rows skip evo text when there is none and tag modded weapons "MOD WEAPON".
- Selftest `_t_features23` (34.1-34.11, total 391 checks): includes a bad-JSON mod in user://mods/selftestbad,
  checks all new tables + a real run on the modded stage with the modded hero/weapon, trinket +10% dmg applied
  (1.000 -> 1.100), mods list reset after cleanup. 5.1 weapon-mode loop got a third close-range retry pass
  (slow orbit modes occasionally missed all retries -> flake).
- Docs: mods/README.md rewritten, example_mod extended (weapon sparkler + trinket lucky_star + stage
  blips_meadow + hero starting with sparkler). v0.33.0.

## v0.32.2 - title FULLSCREEN is web-only (log 33.x, continued)

- BUG: the title FULLSCREEN button (14,16 214x56) shared its exact spot with the Updater UPDATE button
  (14,16 220x58) added in v0.32.0 -> on desktop the two stacked and the FULLSCREEN button swallowed the
  clicks. Fix: `_build_title` only adds the FULLSCREEN button when OS.has_feature("web"); desktop uses F11
  (main.gd) or Settings > Game > Fullscreen. `_title_fullscreen()` kept for the browser button.
- Selftest 33.10: with Updater.available set, a child scan of screens.content finds a Button whose text
  starts with "UPDATE v" and no "FULLSCREEN" button (desktop). Check count 379 -> 380. v0.32.2.

## v0.32.1 - icon sheet grid fix (log 33.x, continued)

- BUG: Sp.SHEETS["icons"] declared rows=10 while icons.svg is 1024x1408 = 8x11 cells of 128 px (row 11 =
  w_boomer..w_prismc added in v0.30; the names list was extended to 88 but rows was not). cell_region chh =
  1408/10 = 140.8 -> every cell drifted 12.8 px per row and was 12.8 px too tall, so each icon overlapped
  the next row's icon (title nav buttons showed nav_hero + ui_skull, nav_stage + ui_clock, ...). Fix: rows 11.
- Selftest 33.8/33.9: for every SHEETS entry the SVG's width % cols == 0 and height % rows == 0, and for all
  non-animated sheets (skip "heroes", where rows = animation frames) rows == ceil(names.size() / cols).
  Check count 377 -> 379. v0.32.1.

## v0.32.0 - desktop self-updater (log 33.x)

- NEW AUTOLOAD `Updater` (scripts/updater.gd, registered in project.godot [autoload]): on boot
  (main._ready -> `Updater.call_deferred("check_async", false)`) it GETs
  `api.github.com/repos/maxshetrone/horde-io/releases/latest`, parses `tag_name`/`assets`
  (parse_release: semver compare, asset suffix -windows.zip / -linux.zip, digest) and stores
  `available = {version, url, digest}`. Emits `checked(has_update)`; main._on_updater_checked toasts on manual
  checks and rebuilds the title screen when an update shows up.
- TITLE: orange "UPDATE vX.Y.Z" button (top-left) whenever `Updater.available` is non-empty ->
  `begin_install`: download zip (HTTPRequest.download_file to user://update/update.zip) -> sha256 verify ->
  extract_stage (ZIPReader, only exe + HordeIO.pck) -> write HordeIO_update.bat / .sh into the game dir ->
  OS.create_process launches it -> Save.save_now() + quit. The helper waits for the process to exit
  (tasklist/find on Windows, pgrep on Linux), copies exe + pck into place, relaunches the game, self-deletes.
  Saves (user://) + mods/ untouched; read-only game dir or unexpected zip -> toast fallback message.
- SETTINGS > GAME: "Check for Updates" button -> check_async(true) (toasts up-to-date / available / web note).
- Guards: can_self_update() false for web / editor / mobile / selftest; check_async skips in selftest + web;
  _cleanup_old() wipes user://update leftovers on boot.
- Selftest log 33.x: 33.1 semver compare, 33.2 release parse (per-OS asset, newer only), 33.3 zip extraction
  via ZIPPacker->ZIPReader roundtrip, 33.4 swap scripts content, 33.5 can_self_update false in editor,
  33.6 title builds with UPDATE button, 33.7 settings screen builds. Version 23.1 -> 0.32.0.
  Extra manual validation: exported a real Windows build, zipped exe+pck (40 MB) and extracted it with the
  same ZIPReader logic -> exact sizes (104,544,768 / 2,572,212).

## v0.31.0 - Trophy Room + accessibility (log 32.x)

- TITLES: `D.TITLES` x8 (id, name, ach). save `title` default ""; `set_title(id)` validates the achievement
  (empty id clears); `title_text()` resolves the display name. Shown appended to the title-screen
  hero/stage line and to the results header line (overlays show_results st_name).
- TROPHY ROOM: 5th Awards tab ("Trophies", tabs 128px/20f). `_build_trophies()`: stats rows (Crown, medals
  gold/silver/bronze, most relics run, Rumble wins, quest line n/10, achievements n/65) + title list with
  SET/ACTIVE (locked rows dimmed, "From: <achievement>"). `_set_title` handler.
- ACCESSIBILITY: Screen Shake is now a float setting (1.0/0.5/0.0) cycled in Settings > Game; `world.shake`
  scales `amount * shk`. Render Scale setting (1.0/0.75/0.5, default 1.0): `main.apply_render_scale()` sets
  `get_window().content_scale_factor` (called at boot + from `_cycle_render_scale`). Text scale already existed
  (Ui.fs + _cycle_text_scale + main.apply_text_scale) - covered by a selftest.
- PAUSE: show_pause lists owned relics ("Relics: a, b, c") after the damage line.
- Selftest log 32.x: 32.1 TITLES data, 32.2 set/reject titles, 32.3 Trophies tab builds, 32.4 title screen
  with title, 32.5 remove title, 32.6 shake half/off, 32.7 render scale -> content_scale_factor, 32.8 text
  scale sizes. Version 23.1 -> 0.31.0.

## v0.30.0 - content pack (log 31.x)

- WEAPONS 24 -> 28: boomer (boomerang kind), flail (orbit), totem (spray), prism (lob), each with evo+evo2 and
  8 new icons in a new icons.svg row (cols unchanged, rows implicit by height 1408; names appended after
  w_spare4). WEAPON_ORDER + BIOME_WEAPONS["moon"].
- FUSIONS 12 -> 16: flailstorm (orbit), spiritguide (lob), prismwheel (boomerang), totemquake (slam) - every
  weapon still in at least one recipe.
- HEROES 12 -> 14: astra (ult mode "rain": `n` meteor warn+zone drops; aura 0.12, xpt 0.15), quartz (ult mode
  "beam": cross-corridor damage + 2 fx.lines; starts with prism). New try_ult arms "rain"/"beam". heroes.svg
  cols 14 (6 new pose drawings).
- BIOME #11 "moon": HAZARDS (bolt SHOOTING STARS!), BIOME_MUSIC [152,-6], BYOME_WEAPONS pool, tile_row 10
  (tiles.svg row 10: moon_a..d, height 2816), props idx 44-47 (moon_rock/flag_moon/rover/star_crystal).
- ENEMIES 14 -> 16: ghoul (chase, tanky), spark (zigzag, burst 260); monsters.svg cols 16 (cell 160, new
  drawings scaled 0.625).
- BOSS #10 star_devourer (bosses.svg col 9, cell 384): rain/fan/summon spark/ring/slam/charge; final boss of
  eclipse_core. BOSS_ORDER/BOSSES/BOSS_DESC.
- STAGES 25 -> 28: crater_cove (22.8, cost 26000), starfield_ridge (24.0, 29000), eclipse_core (25.2, 32000,
  final boss star_devourer) with tints + mixes including ghoul/spark.
- ACHIEVEMENTS 62 -> 65: clear_crater_cove / clear_starfield_ridge / clear_eclipse_core.
- Ending trigger: `stage_idx == STAGES.size()-1 OR stage id == "sugar_spire"` so both the old finale and the
  new last stage show the ending.
- Items screen: "Equipped: name Lv N" hint for other items in the same slot (items_eq lookup).
- Selftest: counts bumped across 2.2/18.23/19.1/22.1/22.13/23.1/24.1/27.24/27.26/28.5/28.14; suite 31.1-31.12
  (content numbers, weapon icons, fusions+boss, moon stages, sprite cells, achievements, unlock chain,
  Crater Cove boot on moon tiles, Astra rain ult, Quartz prism start + beam ult, Items screen build). Mod test
  cleanup (pops modded rows) so later suites see vanilla counts; 30.2 index updated to 14.

## v0.29.0 - modding + systems batch (log 30.x)

- EASY MODDING: moddable tables in data.gd became `static var` (HEROES, ENEMY_ORDER/ENEMIES/ENEMY_DESC,
  BOSS_ORDER/BOSSES/BOSS_DESC) + `MOD_ENEMY_MIX`/`MOD_BOSS_MIX`. New `scripts/mods.gd`: scans
  `<exe>/mods`, `res://mods`, `user://mods` (skipped on web) for `<folder>/*.json` + `icon.svg`; ids get a
  `mod_` prefix; icons rasterize via `Image.load_svg_from_string` -> `ImageTexture`. sprites.gd: `mod_tex`
  registry + `register_mod()`; `tex()` and `hero_tex()` return mod textures; `anchor_offset` returns zero
  for mod cells. run.gd: `_pick_enemy` 8% mod-enemy roll; `boss_roster[last]` replaced by a modded boss.
  main._ready calls `preload(mods.gd).load_all()`. export presets `embed_pck=false` (HordeIO.exe/.x86_64 +
  HordeIO.pck); release.yml copies `mods/` into both zips. `mods/README.md` + `mods/example_mod/`.
- RELIC SYNERGIES: `D.RELIC_SYNERGIES` pairs; `_apply_relic` checks pairs against `relics_taken` ->
  `_apply_synergy` (same stat fields) + `synergies_done`. Reroll: `_open_relic_pick` appends a "Reroll
  relics" card when `relic_rerolls > 0`; `pick_ctx["reroll_idx"]`; the "relic" match arm re-opens the pick.
- NG+: `opts.ng` -> `run.ng`; diff & base_diff x `D.NG_DIFF` (1.8); coin_boost x `D.NG_COINS` (1.5);
  Stages button (locked until ending, setting `ng`); `_start_run` adds `ng` to opts; results banner.
- SPEEDRUN: Stages card -> `_start_speedrun` (`opts.speed`); `run.speed_mode` forces `speedrun` timer;
  `boss_splits` appended in `_boss_die`; rs keys `speed_mode`/`splits`; `flush_run` stores `speedrun.best_time`
  (`rs.speedrun_record`); results show time + splits.
- WEEKLY QUESTS: `D.WQUEST_TEMPLATES`; save `wquests{key,list}` via `ensure_wquests/wquest_event/claim_wquest`;
  hooks in flush_run + open_chest; Missions UI board + `_claim_wquest`.
- OVERDRIVE: `D.OD_EVENTS` every ~45s (`_fire_od_event`: goldrush `coin_rush_t` -> pickup x2, meteors zones,
  elite spawns) + `D.OD_TIERS` payouts in flush_run (`rs.od_tier`, +150/tier) + results line.
- PET #7 TURTLE: PETS entry (armor +1), pet_unlocked at sugar_spire, `_pet_ability` "turtle" bubble,
  pets.svg cell 7 (cols 7).
- SAVE PROFILES + SHARE CODES: `Save.slot/set_slot` (user://save.json + save_p1/p2.json, off in selftests);
  `share_code()` = "HIO1:" + base64(deflate(json)); `import_share()` accepts HIO1 or plain JSON; settings
  profile row + Copy/Paste buttons rewired.
- WATCHDOG: `run.frame_bad` counts sub-50fps physics ticks; >45 -> `fx.budget <= 0.3`.
- Selftest log 30.x: 30.1-30.17 (mod loader/data/sprite/playable hero, synergy, reroll, NG+, turtle, wquests,
  share code, profiles, 4-star items, speedrun x2, OD tier payout). Counts: pets 6 -> 7 (28.4).

## v0.28.1 - performance patch (log 29.x)

- `project.godot`: `display/window/dpi/allow_hidpi=false` (1x pixel density on retina/mobile -> far fewer
  pixels shaded per frame).
- `save.gd`: `save_now()` writes compact `JSON.stringify(data)` (no indent); `touch()` debounce 0.25s -> 1.5s.
- `fx.gd`: `budget` (1.0 default) scales `burst()` particle counts; `run._physics_process` sets it to 0.4 when
  `ecount > 110` and back to 1.0 below 80 (hysteresis, `run.fx_throttled`) - adaptive FX for big hordes.
- `run._update_enemies`: per-enemy `self_modulate` written only when it actually changes.
- Selftest log 29.x: 29.1 compact single-line save, 29.2 touch debounce >= 1s, 29.3 fx budget scaling.

## v0.28.0 - visual pass, hero 12, relic depth, rumble records, the ending + Crown (log 28.x)

- NEW ART SHEETS: `pets.svg` (6 pets, 256px cells), `relics.svg` (12 icons, 6x2), `trinkets.svg` (11 icons, 6x2)
  + Lumen column 12 appended to `heroes.svg` (heroes cols 11 -> 12, width 2304). `Ui.icon_rect("relic:x" /
  "trinket:x" / "pet:x")` routes prefixed names to those sheets; data icon fields updated; selftest 2.1 resolves
  prefixed icons + checks RELIC/PET/ACH name integrity.
- PETS UI: Upgrades gains a 5th tab "Pets" (tabs 128px wide): card per pet with sprite, bonus + ability, level/XP
  or unlock source, SET button (`Save.select_pet`). Heroes companion card shows `Sp.tex("pets", pet)`; in-run
  `pet_spr = Sp.make_sprite("pets", pet_id, 0.52)` (no more tinted monster blobs).
- RELIC DEPTH: RELIC_ORDER 9 -> 12: static_coil (proc: `_update_relics` zaps 3 foes for 60*dmg_mult every 10s),
  vamp_fangs (+2% leech via `run.relic_leech` -> `player.recompute`), mystic_die (+1 reroll). `_apply_relic(rid,
  mult=1.0)`: value = 1 + (v-1)*mult for mult stats, *mult for flats; `_open_relic_pick` rolls a 30% GREATER
  option (x2, gold), stored in pick_ctx["gt"]; HUD `relic_row` pips (`run.relic_rev` signature).
- HERO #12 LUMEN: cost 14000, start weapon pinwheel, xpt 0.15 + regen 0.3; new `try_ult` mode "dome":
  `add_zone(..., dmg * 0.45 dps, dur 6s, slow 0.5, "shockwave_ring")`.
- RUMBLE RECORDS: `data["rumble"] = {date, best_time, wins}`; flush_run counts wins + today's best (`rs.
  rumble_record`); Stages card appends "Best today: mm:ss (n wins)"; results banner.
- ACHIEVEMENTS 56 -> 62: quest_master (special quests_all), reliquary (stat relics_max), trinket_master (stat
  trinket_lv_max, bumped in chest dup upgrades), rumble_regular (stat rumble_wins), starter_collector (special
  starter_8), crown_jewel (special crown_eq). ach_state handles the specials.
- THE ENDING: `_finish` sets `rs.ending` when winning the last stage (not rush/endless/practice). flush_run:
  data["ending"]=true, unlocks trinket "crown" (NOT in TRINKET_ORDER so random pools skip it; Loadout appends it
  when owned), `rs.crown_unlocked`. `main._on_results` -> `overlays.show_ending(stats, cb)` on first clear;
  CONTINUE -> `_on_ending_done` -> show_results. Ending overlay = absolute layout: title, story, crown panel,
  credits, CONTINUE. CROWN = OP trinket: recompute x1.5 dmg, x1.2 aspd, +0.10 crit, x1.4 HP, x1.15 speed,
  x1.25 gold/xp; setup +2 rerolls, +2 revives (after asc-13 zeroing).
- RESETS: `Save.reset_career()` keeps settings + ending + crown (drops everything else); Settings > Data now has
  "Reset Career (keep Crown + settings)" and "Reset ALL Data" (separate confirms; `_confirm_reset` /
  `_confirm_reset_all`).
- RESULTS: "Final build" recap row (`run._build_recap()` -> `rs.build`), "Relics taken" row (`rs.relics`),
  "NEW RUMBLE RECORD!" / "CLOVER PARK RUMBLE WIN!", "SUGARPOCALYPSE CROWN UNLOCKED!", "GAME COMPLETE!".
- Selftest log 28.x: 28.1-28.22 (relics 12 + icons, trinket/pet icons, Lumen sprite/dome ult, Pets tab,
  relic procs, greater relic, rumble records + build recap, 6 new achievements, ending scene + crown + power +
  reset career/all). Counts bumped: 2.2/23.1 (12 heroes), 22.13/24.1/27.26 (62 achievements), 27.12 (12 relics).

## v0.27.0 - polish batch: quests, Rumble, relics, speedrun, candy biome, trinket levels, desktop builds (log 27.x)

- QUEST LINE (`D.QUESTS`/`D.QUEST_ORDER` x10; `Save.check_quests()`/`quest_state()`): one-time guided objectives
  (finish a run, reach Lv 5, 250 kills, clear Brick Boulevard, evolve, open a chest, accept a pact, win a Daily,
  fuse, clear Sunny Dunes). Evaluated from `data["stats"]` / cleared stages, auto-pay coins, called from
  `check_achievements()` + `flush_run()` (newly paid list lands in `rs.new_quests` -> results banner). Shown as a
  card at the top of the Awards tab (up to 4 unfinished quests + n/10 counter).
- CLOVER PARK RUMBLE: `Save.rumble_mutator()` = date-hash over `MUTATOR_ORDER`; Stages screen card starts
  `clover_park` with that mutator in `opts.mutators` + `opts.rumble`; `run.begin` multiplies `coin_boost` by 1.25.
- STARTER-WEAPON GOALS: `player.start_weapon` -> `rs.start_weapon`; first win per weapon stored in
  `data["weapon_wins"]` (+100 coins), `rs.weapon_goal` banner on results, Compendium shows starter wins n/24.
- GAMEPAD MENU NAV: `ui_*` defaults already bind D-pad/stick/A/B; `Screens.ensure_focus()` + `_first_button()`
  grab the first usable button; buttons auto-focus when a pad is connected (`show_screen`, deferred);
  `ui.gd` focus style = yellow outline StyleBoxFlat (replaces StyleBoxEmpty); `main._on_joy_button` menus
  branch: B = back to title (plays "back"), A/D-pad ensures focus, A accepts the web-start gate.
- RECORD + SPEEDRUN: `run._note_stage_clear()` (used by `_boss_die` + cheat complete) computes `rec_time`
  against the old PB before `Save.mark_stage_cleared`; `rs.new_record_time` -> "NEW RECORD TIME!" banner.
  Setting `speedrun` (Settings > Game toggle): `run.pb_time` from `Save.stage_best`, `hud.sp_lbl` shows
  "PB mm:ss +/-delta" (green ahead / red behind), results add a "Stage PB (delta)" row when `rs.pb_time > 0`.
- CHEST POP: `Screens._chest_pop(tier, big)` tween after `show_screen("chests")` (scale-in back-ease, hold, fade).
- RELICS (`D.RELICS` x9): `run._open_relic_pick()` offers 1-of-3 on mini-boss death (not rush/overdrive/practice);
  `resolve_pick` "relic" arm -> `_apply_relic` (boon_dmg/spd/pickup, coin_boost, xp_boost, run.relic_armor/
  relic_regen/relic_crit/relic_aspd read in `player.recompute()`); owned relics in `run.relics_taken`, never repeat.
- ITEM SETS 3 -> 6 (common/rare): rookie [armor_1,gloves_1,boots_1,belt_1] 2pc +15% pickup, 4pc coin_drop (15%
  kill chance add_pickup coin); street [gloves_2,ring_2,belt_2,amulet_1] 2pc +5% aspd, 4pc free_reroll
  (+1 reroll in `player.setup`); garden [armor_2,amulet_2,boots_4,gloves_4] 2pc +0.3 regen, 4pc gem_nova
  (rainbow gem pickup pops a 90px nova, 50 dmg).
- CANDY BIOME (#10) + STAGES 23-25: Gumdrop Gulch (19.2), Licorice Labyrinth (20.4), Sugar Spire (21.6) after
  Throne of Shadows; tiles row 9 (candy_a..d), props lollipop/candy_cane/gum_arch/cake_slice (props sheet row 3
  cols 4-7 = name indices 40-43), SODA POP! eruption hazard, music [166, 2], 8-weapon pool, wavering mixes incl.
  Warden; boss #9 CUPCAKE COLOSSUS (rain/slam/summon kaboom/fan/ring/charge, bosses sheet col 8, cell 384x384);
  clear achievements Sweet Tooth / Twist of Fate / Sugar Slayer -> 56 total.
- TRINKET LEVELS: `data["trinket_lv"]` (1-3, `Save.trinket_level`); chest trinket outcome prefers new unlocks
  (60%) else upgrades an owned trinket below Lv 3; piggy_bank +10%/Lv gold, lucky_cat +Lv rerolls, bubble_wrap
  Lv shield charges (`player.bubble_left`, hurt() decrements), `TRINKET_PASSIVE` grants its passive at the
  trinket's Lv, head_start +Lv picks & level 1+Lv; Loadout rows show "Lv N [MAX]".
- DESKTOP BUILDS: export presets "Windows Desktop" + "Linux" (embed_pck, x86_64, no code signing/rcedit);
  `.github/workflows/release.yml` (on tags v*): selftest gate -> export both -> zip -> softprops/action-gh-release
  where the body is `docs/releases/<tag>.md` used verbatim (short fallback when missing) - one notes file per
  batch, no manual copying. CONTRIBUTING.md added (architecture map + modding guide).
- Selftest log 27.x: 27.1-27.31 (quests, Rumble, weapon goal + record flag, speedrun PB/HUD/PB row, relics,
  sets + free reroll, gamepad focus/back, chest pop hook, candy content/art/unlock/boot, trinket levels).
  Count checks bumped: 2.2/22.1/22.13/23.1/18.23/19.1/24.1 (25 stages, 9 bosses, 10 biomes/pools, 56 achievements).

## v0.26.1 - results screen fix (log 26.1)

- show_results: the vertical column now spans the screen (y 76..vs.y-100); head + stage name pinned on top,
  Retry/Return pinned at the bottom, and everything in between (stats panel, coins total, banners, copy
  button) sits in a bar-less ScrollContainer (`_res_scroll`) with the same press-hold-swipe gesture as the
  menus (overlays._input/_sw_move/_sw_cancel). Fixes the buttons being pushed off-screen on big win runs.
- Selftest 26.6: overflow stats payload scrolls (bar 0 px) and the last column child is the pinned row.

## v0.26.0 - PC/mobile detection (log 26.x)

- `Save.mobile` (detected in Save._ready via `_detect_mobile()`): OS.has_feature("mobile") |
  web_android/web_ios | JavaScriptBridge UA check (Android/iPhone/iPad/iPod) + iPadOS desktop-mode
  fallback (Macintosh UA + maxTouchPoints > 1).
- PC paths gated by `Save.mobile`: hud hides joy_base/joy_knob + disables the pointer joystick input,
  `_left` forced false and the Settings left-handed toggle hidden, hint label switches to
  "WASD / arrows / left stick to move"; main._update_orientation_prompt returns early (no rotate prompt
  on desktop); overlays.show_web_start(on_go, mobile_mode) + show_tutorial(idx, cb, pc_mode) pick PC text
  (D.TUTORIAL_PC added). Low-effects toggle stays on PC (useful on weak devices).
- Selftest log 26.x: 26.1-26.5 (desktop detection, PC tutorial text, PC run hides joystick/ignores
  left-handed/ignores touch, mobile run keeps them, PC text overlays build) - 276 checks.

## v0.25.0 - early-game batch: bounties, pacing, kill chests, daily gift (log 25.x)

- IN-RUN BOUNTIES: `D.BOUNTY_TEMPLATES` (kills/coins/gems/props/elites); `run._init_bounties` rolls 2 per
  run from the seeded rng; `_update_bounties` ticks each frame (kills, coins_picked, gems_collected,
  props_smashed, elites_killed) and pays the reward in run coins x gold/coin multipliers with a BOUNTY
  banner. `bounty_rev` lets the HUD refresh its line without per-frame string building; `bounty_lbl` sits
  under the boss progress bar and hides while a boss is alive. `props_smashed` counts `world.break_near`.
- UNLOCK PACING: bramble cost 250; `Save.mutators_unlocked` (Brick Boulevard cleared) and
  `Save.chaos_unlocked` (Sunny Dunes cleared); `chaos_on()/set_chaos()` are gated, the stages screen shows
  a locked CHAOS button and a locked mutator card with hints; explicit `opts.chaos` (daily/weekly/gauntlet/
  chaos loadout) is unaffected.
- KILL MILESTONE CHESTS: save `kill_chest{claimed}`; `Save.check_kill_chests` pays 100 coins per 500
  lifetime kills (+100 extra every 4th milestone), called from `flush_run` -> `rs.kill_chests` -> results.
- DAILY GIFT: save `daily_gift{date,streak}`; `Save.daily_gift_available/claim_daily_gift` (60-130 coins
  scaled by streak up to +70, 25% unowned-trinket chance); `main._maybe_daily_gift` toasts it on the first
  title visit each day (skipped in selftests).
- Selftest log 25.x: 25.1-25.11 (data, gates open per stage clear, bounty roll + reward math, kill chest
  payouts + no double claim + 4th-milestone double, daily gift once per day) - 271 checks.

## v0.24.0 - mobile options, Warden, pet abilities (log 24.x)

- LEFT-HANDED MODE (settings.left_handed): hud._left mirrors the run controls - joystick zone becomes the
  right 64% (_in_move_zone), the fixed joystick centre flips (_fixed_center), ult/dash buttons + labels move
  left, and the hint label reads "drag the right side".
- LANDSCAPE GUARD: main._update_orientation_prompt (boot + debounced resize) shows overlays.show_rotate_prompt
  when width > height*1.08; a live run is paused while it is up and resumed on rotate-back; input is
  swallowed in the "rotate" overlay state.
- LOW EFFECTS (settings.low_fx): fx.low_fx (set in begin) cuts fx.burst counts to n/3 - telegraphs/rings and
  damage numbers untouched.
- FUSIONS 8 -> 12: honeybomb (acorn+bee, lob w/ shards), scaldgeyser (sprinkler+tea, drop w/ burn+slow+pulse),
  thundercomet (comet+boltcaster, meteor), stormblades (shuriken+kite, boomerang w/ pull). Every weapon now
  appears in at least one recipe (selftest 24.1).
- ENEMY #14 WARDEN (ai "shielder" = kind 8): strafes at keep range, pulses a barrier ring; run.eshield is
  recomputed per frame in _update_enemies (allies within shield_r of a Warden take SHIELD_MUL 0.55 damage in
  damage_enemy; the Warden is never shielded itself). monsters.svg grew to 14 cells (+warden). In castle mixes.
- PET ABILITIES: run._pet_ability fires on run.pet_ab_t inside _update_pet - pup pulls nearby gems (4s), cat
  drops a coin (12s), owl moon orb (18s), bee sting+slow (10s), ghost heal (15s), dragon AoE (9s); scales
  with pet level (+15%/level). Ability text lives in D.PETS[id].ability + shown in the companion card.
- ACHIEVEMENTS 49 -> 53: fusion_master (stats.fusions), pact_bearer (stats.pacts_max), asc_15 (asc_best 15),
  sandbox (stats.sandbox_runs). rs carries fusions + pacts; flush_run updates the stats.
- SCREEN TRANSITIONS: screens.show_screen slides/fades content in when the screen name changes (skipped in
  selftests); _nav_tw killed on rapid switches.
- SFX VARIATION: Audio.play adds +-4.5% pitch / -1.2 dB jitter; new "fusion" synth sfx used by fuse picks.
- BALANCE: Clover 600/1700/4200, Brick 800/2200/5200, Sunny 960/2600/6100 boss-kill thresholds.
- Selftest log 24.x: 24.1-24.9 (12 fusions coverage, new save keys, Warden barrier math, pet ability fires,
  low fx reaches fx, left-handed mirror + touch zone, rotate prompt, transitions settle) - 260 checks.

## v0.23.2 - swipe scrolling (log 23.2)

- `screens._input` swipe gesture: press-hold-drag anywhere in the current list scrolls it 1:1 with the
  finger/mouse (InputEventScreenTouch/Drag + mouse button/motion). 14px deadzone; horizontal gestures
  are ignored; when a swipe starts on a button the pending press is cancelled with a far-away synthetic
  release (`_cancel_swipe_press`) so swiping never clicks. Runs before GUI input so it works over
  any child control.
- The VScrollBar is restyled with StyleBoxEmpty overrides in `screens._scroll` - invisible, zero width;
  wheel scrolling still works. Selftest 23.29 guards the hidden bar + swipe scrolling.

## v0.23.1 - mobile web polish (log 23.1)

- `html/head_include` on the Web export: mobile viewport meta + CSS (`touch-action: none`,
  `overscroll-behavior: none`, `overflow: hidden`, no tap-highlight/selection/callout) + JS guards
  (context menu + iOS gesturestart). Stops the browser page from scrolling/zooming instead of the game.
- `input_devices/pointing/emulate_mouse_from_touch=false` - one touch no longer produces a second
  emulated mouse event (fixes the virtual joystick fighting its own mouse handler on phones).
- `ScrollContainer.scroll_deadzone = 16` in `screens._scroll` + per-screen scroll memory
  (`_saved_scroll`, restored two frames after a rebuild) - taps press buttons, drags scroll, and
  window-size rebuilds no longer snap menus back to the top.
- `main._on_window_size` debounced (~150 ms) so URL-bar/rotation resize flurries rebuild once.
- Title screen: on-screen FULLSCREEN button (mobile has no F11).

## v0.23.0 - fusion, castle biome, rule-changing Asc, sandbox, keybinds (log 23.x)

- VERSIONING: `D.VERSION` ("0.23.0"), `config/version`, `CHANGELOG.md` - semver v[major].[minor].[patch].
  The title footer and Settings > Data show the version.
- CHAPTER PROGRESSION: stages unlock by CLEARING the previous stage (no coin cost). `Save.stage_unlocked()`
  also accepts legacy unlocked entries; `Save.stage_requirement()` names the stage to clear;
  `mark_stage_cleared()` auto-unlocks the next stage (results show "NEW STAGE UNLOCKED");
  locked cards show LOCKED + the requirement.
- WEAPON FUSION (tier 3): `D.FUSIONS` - 8 recipes fusing two EVOLVED weapons (Storm Pipe zap+bubblepipe,
  Lava Breaker quake+stomp, Gumball Hurricane gumdrop+dart, Petal Cyclone petal+pinwheel, Frostfire Field
  jar+snowcone, Black Moon moon+vortex, Ricochet Top top+bounce, Toy Fortress turret+sentry). FUSION cards
  appear as golden level-up cards; the fused weapon keeps the primary id + a `fuse` key, fires with
  `FUSIONS` stats/kind (`player._weapon_kind/_weapon_stats`), consumes the partner weapon, counts as an
  evolution and still opens the evolution augment pick (`_maybe_evolution_augment`).
- BLOOD PACTS x4: `D.CURSES` (blood/glass/greed/frenzy) - shrines and cursed chests offer random untaken
  pacts; `run._apply_curse` applies each once (dmg/espeed/hp/coin/ehp/aspd/taken; `pact_aspd` feeds recompute).
- MYSTERY EVENTS: Gambler's Dice (pickup 12: 50/50 +120 / -60 run coins, "gamble" pick) and Cursed Chest
  (pickup 13: +1 level pick, +30 coins, random blood pact).
- TRINKETS 6 -> 10: clover_chain / iron_shell / scope_sight / zoom_springs (`D.TRINKET_PASSIVE` start
  passives; the chest pool picks them up automatically).
- ITEM SETS: `D.ITEM_SETS` slime/astro/forge (4 pieces each): 2 pieces = stat bonus merged into
  `Save.item_bonus()`, 4 pieces = proc (`slime_trail` goo puddles on kill, `starfall` meteor every 8s,
  `bulwark` -15% damage taken). Items screen shows named set progress (`Save.item_set_lines_all()`).
- ASCENSION 11-15 (ASC_MAX 15, ASC_DIFF .. 4.28): rule changes - A11 no hearts, A12 enemies take -20%
  damage (`run.edr_mul`), A13 revives disabled, A14 random blood pact at start, A15 enemy speed +1% per 5s
  (`run.espd_base` ramp). A11-15 are gated behind clearing Throne of Shadows (`Save.asc_max_avail`: 5/10/15).
- CASTLE BIOME (biome #9) + STAGES 20-22: Castle Crypt (15.6), Haunted Halls (16.8), Throne of Shadows
  (18.0) - castle tiles row 8 (`castle_a..d`), 4 new props (candle, armor_stand, cobweb, ghost_crystal),
  HAUNT! bolt hazard, castle weapon pool, castle music (126 bpm, -5), 3 achievements (49 total).
- BOSS #8 PHANTOM KING: burrow blinks, 7-way fans, medic summons, 16-bullet rings, soul rain; RUSH_N 8.
- HERO #11 BOO (12,000 coins): Poltergeist (dash cooldown -40% via `dash_cd_mul`), Soul Swarm ult.
  heroes.svg grew to 11 columns, nyx/honey/dizzy/splash got arm details; the props manifest gained
  blank-cell padding so every biome's props map to the right sheet cells (fixes stray blends since log 15).
- LOCAL LEADERBOARDS: save `boards{}` + `hero_boards{}` (recorded in `flush_run`), Awards > Records tab
  (per-stage bests, per-hero bests, rush/endless/overdrive records).
- SANDBOX + CHAOS LOADOUT cards on the Stages screen (opts `sandbox` / `starter` / `starter_evo`; sandbox =
  no rewards, no clears, no item drops; loadout = random evolved starter + 2 random mutators + Chaos).
- EVOLUTION CUT-IN: `run._evolution_cutin` (hit-stop + rings + `hud.evo_banner` panel with icon + tag).
  The HUD weapon strip shows a FUS badge + the fusion icon.
- KEY REBINDING: `settings.keys` per action; `main._key_for/_keys_or`; InputMap `ult`/`dash`/`pause`
  actions; Settings > Keys tab with press-a-key capture + reset.
- SAVE EXPORT/IMPORT: `Save.export_text/import_text` + clipboard buttons in Settings > Data.
- WEB: first-run "tap to start" gate on web builds (`overlays.show_web_start`); PWA enabled in the export
  preset (manifest + service worker + offline page).
- CI: `deploy-pages.yml` gained a `test` job that runs the headless selftest before the web export.
- Selftest log 23.x: 23.1-23.28 (content v3, castle unlock chain, asc 11-15 rules + gating, fusion
  offer/apply/stats, curses, gamble pick, trinket passive, item sets, export/import, boards, records tab,
  sandbox, cut-in, Phantom King, castle boot, key rebinding, keys tab) - 250 checks total.

## Horde update: sky biome, weapons 22-24, new foes, Asc 6-10 (log 22.x)

- 3 NEW WEAPONS (21 -> 24, 72 evo modes): Storm Kite (chain; Thunder Kite with stun+crit / Sky Serpent with no
  falloff), Pinwheel (orbit with knockback; Turbo Pinwheel / Windmill with a shockwave ring), Tea Kettle (drop;
  scalding tea puddles with burn; Boiling Over / Tea Tempest). Orbit weapons now take an optional "cell" and each
  orbit bullet carries its own spin speed (two orbit weapons can coexist); _fire_drop passes burn + tint. Icons:
  the 3 spare sheet cells became w_kite / w_pinwheel / w_tea. Pools: grass += pinwheel, street += kite,
  snow/marsh += tea, plus a new sky pool - 8 biome pools total.
- 2 NEW ENEMIES: Mama Slime (keeps ~170px range and births 2 minis every ~4s) and Bumper (coils for 0.5s while
  flashing, then lunges ~130px at you). New AI kinds "summon" (7) and "lunger" (6) with t_sum_to/t_sum_n/t_lunge
  type tables; monsters.svg grew to 13 cells.
- BOSS #7 KITE DRAKE: new "gust" pattern - "GALE PULL!" for ~1.1s drags the player toward the boss at 200-260 px/s
  (run.pull_v + pull_t, added to player movement), plus fans, bumper summons and rings. 7,600 HP. Boss Rush is now
  7 bosses (RUSH_N 7) and Overdrive cycles all 7.
- BIOME #8 "SKY KINGDOM" + STAGES 17-19: Cumulus Crossing (x12.4, 21,000), Thunderhead Top (x13.4, 23,600, storm
  tint), Sky Citadel (x14.4, 26,400, Kite Drake final boss; clearing it unlocks Asc 6-10). Tiles sky_a..d (tiles.svg
  row 8), props cloud_puff / sky_balloon / wind_vane / kite_stack (props.svg 12 cols), music run_sky (138 bpm, +4),
  3 clear achievements (1,900-2,200) -> 46 achievements. Hazard: THUNDER TROUBLE! (new "bolt" kind: 5 quick
  telegraphed lightning strikes around the player, zap sfx).
- ASCENSION 6-10 (ASC_MAX 10, ASC_DIFF ...2.40, 2.66): A6 enemies +12% HP; A7 hazards fire 30% more often
  (run.hazard_rate_mul); A8 hearts drop half as often; A9 elites +30% HP and ambushes send 4 elites; A10 bosses
  +25% HP & +15% damage. A6-10 are gated behind clearing Sky Citadel (Save.asc_max_avail clamps the picker; the
  tooltip says so). +12% coins / +6% XP per tier continues; new achievement "Ten Times the Trouble" (Asc 10 clear,
  +1,200). The stage card ascension line lists the new tiers.
- DAMAGE BY WEAPON: run.wdmg records damage per weapon id (damage_enemy + a wid param on hit_boss, fed by bullets,
  zones, orbits, turrets, booms and ults). Results gain a "Top damage" row; the pause screen prints
  "Damage: A 52% - B 31% - C 12%" (overlays.dmg_line).
- AUTO-PICK LEVEL-UPS: Settings > Game toggle (settings.auto_pick, default off). When on, run._auto_pick_all eats
  every pending pick instantly (evolve cards first, then rarity; overcharge > weapon > passive), still queueing
  augment picks.
- FIX (Toy Soldiers): Widget's ult passed 26.0 in add_turret's "size" slot, so its turrets fired gum_pellet bullets
  at ~30x sprite scale (3,800px pink balls covering the screen, 780px hit radius). The ult now passes 0.5 (same as
  Pocket Turret) and add_turret clamps size to 0.1-2.0. Selftest 22.14 guards the turret + bullet sizes.
- Selftest log 22.x: content v2 counts, asc gating + cycle wrap, asc 10 stacked modifiers, per-weapon damage
  attribution, auto-pick, Mama/Bumper AI, Kite Drake gust pull, sky stage hazard/pool/tile row, 46 achievements,
  toy-soldier turret bullet size.

## Combo removed + deadlier Overdrive (log 21.x)

- COMBO REMOVED: the combo streak feature is gone - no run.combo/combo_t/combo_max fields, no HUD "xN COMBO"
  label, no results "Best combo" row and no combo coin payout. (The payout was minting absurd coin sums: every
  kill at streak >= 10 paid combo/10 coins - e.g. ~27.7M coins over a 23.6k-kill run.) Selftest 18.1/18.2 dropped;
  the events screenshot is now run_events.
- OVERDRIVE RAMP v2: D.OVERDRIVE_RAMP 0.15 -> 0.25, D.OVERDRIVE_RAMP2 0.05 -> 0.12. Ramp ratio od_mul
  (= diff/base_diff): x1.37 @1min, x2.8 @3min, x5.25 @5min, x10.7 @8min, x15.5 @10min.
- OVERDRIVE MENACE: new run.od_mul (= the ramp ratio, 1.0 outside Overdrive) now also multiplies enemy contact
  damage, boss damage and overdrive boss HP - at 5 min a Wobble hits x13 harder and overdrive bosses carry x5.25
  HP. Overdrive is now a real survival timer instead of a victory lap.

## Overdrive acceleration + pick pause fix (log 20.x)

- OVERDRIVE RAMP: diff now grows quadratically - base_diff * (1 + 0.15*m + 0.05*m*m), m = overdrive minutes
  (new D.OVERDRIVE_RAMP2). Effective difficulty multiplier: x1.2 @1min, x1.5 @2min, x1.9 @3min, x2.4 @4min,
  x3.0 @5min, x5.4 @8min, x7.5 @10min (previously linear x1.15..x2.5). Enemy HP, hazard/boss damage and the
  spawn budget all key off diff, so overdrive now outpaces player upgrades and runs end on their own.
- PICK PAUSE FIX: taking an EVOLVE card opened the 2-option EVOLUTION AUGMENT screen and then pick_choice
  immediately set paused=false, so the run kept simulating under the power-up picker. run now has pick_queue:
  picks opened while a level-up screen is in flow (choosing) are deferred with their pick_ctx and popped when the
  level-up flow ends (_open_pick_now); resolve_pick also chains queued picks. pick_choice only unpauses when no
  pick was queued, so the augment screen stays frozen until resolved.
- RENAME: the project is now "Horde!.io" (was "Survivor! not io") - project.godot config/name, window title,
  title-screen logo (HORDE!.io), copy-result share text and doc header updated; the old "not io" tagline pill on
  the title screen now reads "tiny blobs, big hordes"; the Godot project folder is horde-io under the outer
  Horde!.io folder, and the user data folder moved to app_userdata/Horde!.io.

## Weapon expansion + overcharge (log 19.x)

- 6 NEW WEAPONS (15 -> 21, 63 evo modes): Dart Bow (proj, piercing darts; Arrow Storm / Piercing Line), Acorn Lobber
  (lob, sticky puddles; Oakheart Toss / Shatter Nut with shards), Bolt Caster (chain, 2 arcs; Storm Crown with
  stun / Rapid Bolts), Shuriken (boomerang, 2 blades; Kunai Storm with pull / Razor Ring), Stomp Boots (slam;
  Earthshaker with cracks / Aftershock), Sentry Pod (turret, long life; Cannon Pods with pierce / Gatling Pods).
  Art: icons.svg extended to 8x10 (16 new cells: 12 weapon icons + 4 spare), manifest updated.
- PER-BIOME WEAPON POOLS: D.BIOME_WEAPONS maps each biome to 6-8 weapon ids (every one of the 21 weapons appears
  in at least one pool). run.weapon_pool is set in begin(): normal stage runs roll NEW weapon offers from their
  biome's pool (different stages hand out different weapons); rush/endless/daily gauntlet/practice use the full
  list. Upgrades and overcharges work for ANY owned weapon regardless of pool. Stage cards show the pool in a
  tooltip.
- OVERCHARGE (endless post-evo upgrades): evolved weapons keep appearing in the level-up pool as OVERCHARGE cards
  (+8% damage per stack, unlimited to 99) - run.choices weight 20, applied in _apply_choice("weapon_oc") and
  _weapon_stats (8% per stack, multiplicative with mastery/charms). Keeps level-ups meaningful deep into Overdrive.
- _fire_proj now honours an optional "cell" stat; _fire_lob gives the Acorn Lobber the puddle cell and a brown
  tint.

## Mystery events, modes & goals (log 18.x)

- POST-EVOLUTION AUGMENTS: evolving/mutating a weapon opens the generic pick overlay ("EVOLUTION AUGMENT!") with 2
  random charm-style bonuses for that weapon (applied to its mods). The pick pauses the run; remaining level-up
  picks reopen afterwards; level-up overlay replay is suppressed while a pick is open.
- GENERIC PICK OVERLAY: overlays.show_pick + run._open_pick/resolve_pick + pick_opened signal. Used by augments,
  the run peddler and curses. run.pick_kind prevents level-up/auto-open overlap.
- MYSTERY EVENTS: a RUN PEDDLER pickup spawns once (70-115s, clamped into the viewport): buy Weapon Lv +1 for 35
  run coins or a random charm for 50. A RIFT pickup (50-90s) starts a 15s spawn surge that ends with a 12-gem
  shower. Shrines have a 35% chance (outside selftests) to offer the BLOOD PACT curse: +25% damage, enemies +10%
  speed - take or leave. A TREASURE GOBLIN appears at 120-180s, flees for 12s, and drops a coin ring + charm (or
  "GOBLIN ESCAPED!"). New pickup kinds 10 (coin_bag) / 11 (star).
- BOSS PRACTICE (Stages screen card): cycles through all bosses and fights the chosen one instantly (diff 1.35,
  no boon/mutator/medal/asc). The cleared->overdrive transition finishes practice runs instead; no stage clear,
  medals, contracts, boss-kill stats or item drops are recorded (rs.practice guards in run + flush_run). Results
  heading reads "BOSS DOWN!". No run bonus coins.
- HERO TRIALS (hero card "HERO TRIAL" button): win <trial stage> as that hero in Chaos Mode (trial_stage maps hero
  index -> stage index 0-9). First win: +500 coins + the "Trial" skin, permanent TRIAL: DONE.
- WEEKLY ENDLESS (Stages card): "endless-<week key>" seed, Overdrive from second zero (run starts in the cleared
  state with a 0.01s timer so _start_overdrive fires); score = kills, best stored per week (Save.endless, resets
  in ensure_weekly), results show "Endless score" + NEW BEST!.
- DAILY GAUNTLET: the Daily card's second row offers the same run with 2 date-seeded forced mutators
  (daily_plus_muts); winning pays +1 Rebirth token once/day (dgauntlet date).
- WEAPON AFFINITY: weapons at Weapon Mastery Lv 3+ unlock as starter choices for ANY hero (hero card SWAP button;
  Save.starter_pick; validated by starter_options). player.setup uses starter_pick; Arsenal perk excludes it.
- COMPENDIUM MILESTONES: comp_progress = owned items + heroes + cleared stages + pets over 42+10+19+6 = 77.
  check_compendium pays 25%:+500, 50%:+1000, 75%:+2000&1 token, 100%:+5000&2 tokens (comp_claimed); runs inside
  check_achievements. Compendium tab header shows progress + milestone marks.
- PET LEVELING: pet XP = kills earned while selected (flush_run, rs.pet); Pet Lv = 1 + xp/400 (max 15), perk value
  x(1 + 0.15 per level above 1). Companion card shows the level + XP bar text.
- SKINS + COIN SHOP: 2 new skins: Neon (buy 2500 coins, skins_owned) and Trial (hero trial reward).
- HIT-STOP + CRIT JUICE: run.hit_stop(t) freezes the sim briefly (boss death 0.14s, ult 0.06s; disabled in
  selftests); crit damage numbers pop (1.4x scale lerping to 1.0 with a center pivot; font 44->46).
- PER-BIOME MUSIC: run track = "run_<biome>"; D.BIOME_MUSIC maps each of the 7 biomes to bpm + melody transpose
  (grass 128/0, street 132/-2, sand 118/+2, snow 122/+3, lava 144/-3, marsh 116/-4, toy 152/+5).
- SEED SHARING QoL: results get a COPY RESULT button (clipboard text with stage/hero/result/kills/level/time/
  coins/seed, button flips to COPIED!); Stages screen lists the 5 recent seeds (Save.note_seed on seeded starts)
  as clickable chips that fill the seed box.
- ACCESSIBILITY: Settings > Game gains "Colorblind Palette" (crit numbers cyan, low-HP bar + vignette orange) and
  "Reduce Flashing" (no hurt-flash rect/sprite flash, steady invuln brightness, steady vignette, no banner pop).

## UI rework + polish pass (log 17.x)

- THEME: `assets/ui/theme.tres` is a real Godot Theme resource registered project-wide via
  `gui/theme/custom` — its SystemFont ("Segoe UI Variable Display / Segoe UI / SF Pro Display / ...", weight 600)
  replaces the old rounded font everywhere, and it styles LineEdit (rounded cream box with ink border, teal focus,
  caret/selection colors) + tooltip panels/labels. `Ui.theme()` returns it.
- WIDGETS: `scripts/ui.gd` was restyled with the same API: flat StyleBoxFlat buttons (3px ink border + a thicker
  bottom "lip" that collapses on press, hover lightens, disabled grays, no focus ring), flat rounded panels/cards
  with a soft drop shadow, circular flat icon buttons, slimmer text outlines.
- TEXT SCALE: Settings > Game > "Text Size: Normal/Large" (settings.text_scale 1.0/1.25). `Ui.fs()` scales every
  label/button font via the factory helpers; `main.apply_text_scale()` rebuilds the HUD or current screen.
- HINTS TOGGLE: Settings > Game > "Hints & Tooltips: ON/OFF" (settings.hints). `Ui.tip(ctrl, text)` attaches
  tooltips only while ON; the mutator/ascension inline descriptions also hide when OFF. Tips are wired on mutator
  buttons, the stage medal + Asc buttons, and the item AWAKEN/REFORGE/SCRAP buttons.
- READABILITY: mutator card lists the ACTIVE mutators' effects ("Swarm: 2x enemies, half HP | ...") and explains
  when none are on; stage cards show an Ascension summary line when Asc > 0 (plus the full tier list in a tooltip);
  HUD weapon strip shows a "+N" charm badge on weapons with mods; boss bar shows 3 (4 when Awakened) phase pips that
  light as phases start.
- JUICE: low-HP red vignette (shader-driven edge glow, pulses under 28% HP); stage intro banner
  ("<STAGE> - GO!") at run start; overlay pop-in (fade + back-ease scale, skipped in selftests); results count-up
  animation for Kills / Coins picked up / Run bonus / total coins (also skipped in selftests); HUD XP bar and coin
  counter lerp toward their targets instead of snapping.
- LAYOUT: Stages list is grouped under biome chapter headers (Clover Meadows, City Streets, Scorched Desert, Frozen
  North, Inferno, The Marsh, Toy Works); hero cards show the ultimate line ("ULT - Toy Soldiers: Deploys 3
  turrets...") and mini HP/DMG/SPD stat bars; pause overlay now shows a run summary (kills/level/coins + weapon list
  with EVO/MUT status and charms) above slightly smaller buttons; item row buttons got bigger fonts and the SEED
  field uses the themed LineEdit.
- CONFIRMS: reset progress and Rebirth already double-confirm; scrapping an item above Lv 20 now needs a second tap
  (button flips to "SURE? +N"); switching slot / any other item action cancels the confirmation.
- FIX (hero spawn): the pool arrays are now sized by `run._init_arrays()` and the sprite pools are built by
  `run._init_pools()` at the top of `begin()`, BEFORE the player (and starter weapon) is created. Previously
  `player.setup()` registered orbit bullets via `set_orbit()` before the pools existed, so any hero/weapon that
  STARTS with an orbit weapon (Bramble's Petal Storm, an Arsenal boon/perk pick) hit an out-of-bounds write and
  spawned with no weapon at all. Selftest 4.0 now starts a run with every hero and verifies the starter weapon
  exists (and orbit weapons have live orbit bullets).

## Ascension, boons, charms, dash, mastery perks (log 16.x)

- ASCENSION (not Rebirth - Rebirth stays the global prestige reset): after clearing Mycelium Core, each stage gets
  an Asc picker (0-10, cycled on the stage card; A6-10 are gated behind clearing Sky Citadel - Save.asc_max_avail).
  Tiers stack: A1 x1.12 difficulty & +12% coins/+6% XP; A2 +10% enemy speed; A3 healing -40%; A4 +20% enemy
  damage; A5 1.3x spawn rate; A6 enemies +12% HP; A7 hazards fire 30% more often; A8 hearts drop half as often;
  A9 elites +30% HP and ambushes send 4 elites; A10 bosses +25% HP & +15% damage (coin/XP bonuses scale with the
  tier: +12%/+6% per tier). Clearing at a new best tier pays (tier - old) x 150 coins; the card shows "Best
  Ascension", results show ASCENSION + ASC BONUS rows. "Ascender" at Asc 3+, "Ten Times the Trouble" at Asc 10.
- RUN-START BOON: every run opens with a pick-1-of-3 boon: Vigor (+15% max HP), Quick Feet (+10% speed), Fury
  (+12% dmg), Magnet (+50% pickup), Greed (+25% coins), Scholar (+20% XP), Second Chance (+1 reroll), Arsenal
  (extra random starter weapon). Applied via run.boon_* multipliers read by player.recompute. Runs started with
  {"boon": id} skip the picker; {"no_boon": true} skips boons entirely (selftests use this).
- WEAPON CHARMS: gift chests now also drop a random charm on a random owned weapon: Power Core (+12% dmg),
  Ticker (-14% cd), Wide Lens (+15% range), Splitter (+1 count), Drill Bit (+2 pierce); missing stats fall back to
  +10% dmg. Stored in weapon["mods"] and applied in _weapon_stats (duplicated stats, never mutates defs).
- DASH: see Controls. D.DASH_TIME 0.16s / D.DASH_SPEED 980 / D.DASH_CD 2.4s; brief i-frames, wind still pushes
  during a dash.
- WEAPON MASTERY PERKS: each mastery level now gives +1% damage with that weapon; Lv 3+ starts it at Lv 2 in-run;
  Lv 5 starts it at Lv 3 (applies to the starter weapon and Arsenal picks; also to boon-granted weapons).
- BOON/CHEAT rows in results: boons are announced in-run ("BOON: ..."), and rs carries asc/seed/boon.

## Hero #10, gamepad, seeds, tutorial, item economy (log 16.x)

- HERO #10 "Widget" (10,000 coins): Self-Repair (+0.6 HP/s regen), starts with the Pocket Turret weapon, ultimate
  "Toy Soldiers" deploys 3 timed turrets (12s, 55 dmg, 0.35s rate, 300 range) via the existing turret system.
  Sprites: heroes.svg grew to 10 columns (volt's 3 poses recolored gold as g_wgt_body/g_wgt_metal).
- GAMEPAD POLISH: see Controls. _on_joy_button handles START (pause/resume), face buttons for level-up/boon
  picks, RB reroll, revive confirm/cancel, X/RB ult, B/LB dash.
- RUN SEEDS: the run RNG is seeded from opts["seed"] when given (rng.seed = hash("sn-seed:"+seed)), otherwise a
  random 6-digit seed is generated and displayed. Stages screen has a SEED field that applies to Start Run; the
  results screen shows the seed; Restart keeps it.
- TUTORIAL: 4 first-run cards (move / auto-fire & gems / ult & dash / clear stages) shown once at the first run
  start (settings.tutorial_done; skipped in selftests, forced via _maybe_tutorial(true)). Settings > Game >
  "Replay Tutorial" resets the flag.
- ITEM STARS (PRESTIGE): a Lv 100 item can AWAKEN for 2,500/4,000/6,000 coins (up to 3 stars): level resets to 1
  and the item's stats get +15% per star (item_bonus multiplies lvl by 1 + 0.15*star). Names show "★" stars.
- ITEM SCRAP: unequipped items can be scrapped for 25 x level + 10 coins (button in the item row).
- ITEM REFORGE: the equipped item can be reforged (100 + 20 x level coins) into a random OTHER item of the same
  slot, keeping its level and stars (if the new item is already owned the levels add, capped at 100).

Timeline: hordes at 4:00 & 8:00 ("HORDE INCOMING!"), elites at 2:00/5:00/8:00 (time-based); bosses are kill-based.
The HUD progress bar fills toward the final boss kill count and shows "Next boss: x / y kills" / "MINI-BOSS (n/3)".
Pickups: XP gems (green/blue/rainbow), coins, coin bags, hearts, magnet (sucks all gems), bomb (screen nuke).

## Overdrive, Chaos and the Daily Challenge

- OVERDRIVE: the stage counts as CLEARED the moment the final boss dies (saved immediately). 2.2s later the run
  rolls into OVERDRIVE instead of ending. Difficulty ramps faster and faster (+25% per minute + another +12% per
  minute², ~x5.3 at 5 min, ~x15.5 at 10 min) and the ramp ratio (od_mul) also scales enemy contact damage, boss
  damage and overdrive boss HP; hordes keep coming every
  70s, and every 1,500 kills an extra full boss spawns (cycling all 7 bosses, full loot, no stage clear). Overdrive
  pays +1.2 coins/sec survived (scaled by coin multipliers) when the run finally ends. Die (revives still apply),
  use Pause > Finish Run & Bank, or the Complete Run cheat to bank the run - a later death never undoes the clear.
  The HUD progress bar switches to "OVERDRIVE - next boss in N kills".
- CHAOS MODE: toggle on the Stages screen. Difficulty x1.5, but coins x1.5 and XP x1.3. Chaos clears count for
  the Chaos Theory achievement. The in-run HUD progress label is prefixed "CHAOS!".
- DAILY CHALLENGE: a date-seeded card on top of the Stages list (hash of YYYYMMDD) that forces a stage (from your
  unlocked stages), a hero (from your unlocked heroes) and CHAOS MODE. Winning pays +400 coins once per day; the
  card flips to DONE. Tracked by the Daredevil achievement.

## Medals, Boss Rush, events & hazards

- STAGE MEDALS: every unlocked stage card has a medal picker (Off / Bronze x1.25 / Silver x1.6 / Gold x2.0). Clearing
  the stage at a chosen tier earns that medal (shown as 3 stars on the card) and a one-time bounty of
  300 / 700 / 1,500 coins, scaled +30% per stage index. Fastest medal is kept; re-clearing a lower tier pays nothing.
  Gold on any stage unlocks "Gold Standard".
- BOSS RUSH GAUNTLET: red card under the Daily Challenge on the Stages list. Fight all 7 bosses back-to-back on the
  selected stage's map at fixed x2.2 difficulty - each boss +12% HP and +8% dmg over the last, normal spawns halved,
  no stage clear/medal. Winning pays +1,000 coins (coin multipliers apply), tracks wins/best time (Stages card +
  Stats tab) and unlocks "Gauntlet Runner". No Overdrive after a rush win.
- IN-RUN EVENTS: a shrine star pickup every ~42-68s (random blessing: level up, heal 35%, +35 coins or a purge nuke),
  a gift chest pickup every ~66-100s (+1 level-up pick +40 coins), and two elite AMBUSH! events (3 elites) at 3:10
  and 6:40.
- STAGE HAZARDS: every stage has a biome hazard that fires every ~26-35s after 0:40 - grass SPRINKLER BURST and
  street STEAM VENTS and lava GEYSERS (4 telegraphed eruption blasts near you), snow BLIZZARD (6s, -28% move speed),
  sand SANDSTORM (6s, wind pushes you).
- BREAKABLE PROPS + GIFT CHESTS: stage props shatter when an enemy dies within ~52px of them; 42% of breaks drop a
  pickup (coins, gem, magnet, heart or bomb). Shrine and gift-chest spawns are clamped into the visible viewport so
  they always land on-screen.

## Ultimates, pets, mutators, weekly, merchant, mastery

- HERO ULTIMATES: kills fill an ultimate charge (45 kills). Space or the HUD's round lightning button casts a
  hero-specific ultimate: Pip Gumball Meteor (160 AoE) - Bramble Thorn Bloom (140 AoE + 20% heal) - Volt Thunderstorm
  (chains 85 dmg to 12 foes in 520px) - Mochi Deep Freeze (60 dmg + 2.6s freeze in 300px) - Boulder Mega Quake (220 AoE
  + 200 knockback) - Nyx Eclipse (190 dmg, 360px) - Honey Honey Rain (70 dmg + 2s freeze + 30% heal) - Dizzy Spin Cycle
  (150 + knock + 15% heal) - Splash Flood (130 + knockback + 25% heal). Casting also grants 1.2s invulnerability.
  The HUD shows the charge % and pulses "ULT!" when ready.
- COMPANION PETS (Heroes screen, CYCLE button): 6 collectible pets that follow the hero in-run (tinted sprite) and
  give a small permanent bonus: Pip's Pup +8% pickup (clear Clover Park) - Coin Cat +5% coins (clear Brick Boulevard) -
  Night Owl +8% XP (any Gold medal) - Buzz Buddy +4% atk speed (win the Gauntlet) - Rebirth Ghost +5% damage (Rebirth
  once) - Master Dragon +5% HP (hero mastery Lv 10).
- MUTATORS (Stages screen, optional toggles, normal stage runs only): Swarm (2x enemies, half HP, +15% coins) -
  Glass (you take double damage, +25% coins) - Speed Demons (enemies +25% speed, +25% XP) - Fury (enemies +35% damage,
  +20% coins). Stacks with Chaos; shown on the results screen.
- WEEKLY CHALLENGE: date-seeded by ISO-style week key, same stage/hero/chaos rules as the Daily but pays +1,500 coins
  once per week (card on the Stages screen).
- WEEKLY CONTRACTS (Missions screen): 3 per week from 5 templates (pop N enemies - N kills with a specific weapon -
  clear a specific stage - win the Gauntlet - survive N seconds in Overdrive). Each pays +1 Rebirth token, a second
  source of Sanctum tokens. Progress is fed from flush_run (weapon kills come from per-weapon kill attribution).
- TRAVELING MERCHANT (top of the Chests screen): 3 date-seeded daily deals, each buyable once: an item (90/200/450/
  1,100 coins by rarity), a random gear level at 30% off, and a locked trinket for 800 (or coin bags once everything
  is owned).
- WEAPON MASTERY: kills are attributed to the weapon that landed them (bullets, zones, booms, turrets and chains all
  carry the firing weapon's index). Per-weapon lifetime kills give mastery Lv 1-5 at 100 / 500 / 2,000 / 8,000 /
  25,000 kills, shown in the Compendium; "Weapon Master" achievement at Lv 5.
- BANISH + EVOLUTION HINTS: once per run, a new weapon or passive card in the level-up picker has a BANISH button -
  it is removed from that run's offer pool and the picker rerolls. Weapon cards now also print their evolution
  recipes ("Evo: X + Passive | Alt: Y + Passive").
- ELITE AFFIXES: elites roll sprint (1.45x speed, yellow ring), shielded (takes 40% less damage, blue ring) or giant
  (1.6x HP, +20% dmg, bigger, purple ring).
- AWAKENED BOSSES: on Gold-medal runs bosses have +20% HP and unlock a 4th phase below 15% HP (faster patterns);
  the boss bar shows *AWAKENED*.
- MUSIC: two new synthesized tracks - "boss" (150 bpm, minor, 4-on-the-floor kicks) while a boss is alive, and
  "overdrive" (164 bpm) in Overdrive - on top of the menu/run loops.
- RENDERING FIXES: the world tile grid now sizes itself to the viewport every frame (no more sidebars on wide
  windows/fullscreen), and shrine/chest spawns stay inside the visible screen.
- ACCESSIBILITY/QOL: Vibration toggle (gamepad buzz on hurt), fixed-vs-dynamic joystick option, chest x10 open
  buttons, chest pity counter (a coin roll after 9 coin rolls in a row is upgraded to the gear band), and a STAGE
  RECORDS table (best time + medal per stage) on the Stats tab.

## Items (equipment / character screen)

- 42 ITEMS across 6 slots (Armor, Gloves, Boots, Belt, Amulet, Ring) x 7 per slot: 12 Common, 12 Rare, 12 Epic,
  6 Legendary. Each item has 1-3 stats that scale with its level (up to Lv 100): HP%, DMG%, atk speed, move speed,
  crit, crit mult, armor, HP/s regen, HP/kill, pickup, XP%, coins%. Examples: Patch Vest (+0.12% HP/lv), Slime Shell
  (+0.02 armor/lv), Master Grips (+0.22% DMG +0.12% atk speed/lv), Heart of the Horde (+0.2% HP +0.006 regen
  +0.001 HP/kill/lv), Omega Ring (+0.08% crit +0.005 crit mult/lv).
- Items screen (title tile ITEMS): Item Machine bar at the top (x1 pull 150 coins, x10 pull 1,350), six slot tabs,
  an "Equipped total" readout, and the full 7-item collection for the selected slot (rarity-tinted cards, level bar
  and live stat text; unowned items shown dimmed).
- EQUIP: one item per slot; equipped bonuses apply to every run via the hero stat recompute.
- MERGE: duplicates auto-merge (+1 Lv on drop). On the Items screen any same-slot item can be MERGED into the
  equipped item of that slot - its whole level is added to the equipped item (capped at Lv 100) and the fodder is
  consumed. "MERGE ALL FODDER" feeds every other owned item in the slot at once. Rolling an item that is already
  Lv 100 converts to +60 coins. Every stage-clear win also drops one random item (shown on the results screen).
- Drop weights per item: Common 8, Rare 4, Epic 1.8, Legendary 0.9 (about 3% legendary per roll).
- Rarity set bonuses (equipped): 2 Legendary +5% DMG - 4 Legendary +10% HP - 6 Legendary +15% coins & XP; the Items
  screen shows which tiers are active.
- Slot-focus pulls: the Item Machine's ALL button cycles to a single slot; focused pulls cost 190 / 1,690 coins and
  only roll that slot.
- Achievements: Hoarder (own 20 different items) and Perfect Gear (fuse an item to Lv 100).

## Meta progression (offline, coins only - no servers, ads, money or timers)

- Coin income (tuned slow): a full Stage 1 clear pays roughly 280-360 coins - boss shower 100 (up to 220 for the
  biggest bosses) + elite bags 12-24 + end bonus = kills x 0.1 + 20 + 20 x stage index (+50 on a win). Losing early pays
  very little. Per-enemy coin drop chances are ~1-20%; chest duplicate fallbacks are 1,000 / 250 / 200 coins.

- Gear (permanent, Upgrades > Gear, cost = round10(base x 1.26^level)):
  Blaster Training (+3% dmg, 14 lv, 60) - Quick Reload (+2.5% atk speed, 14 lv, 70) - Sneakers (+2% move, 12 lv, 70) -
  Vitamins (+8 max HP, 14 lv, 50) - Lucky Charm (+1% crit, 10 lv, 110) - Coin Jar (+5% coins, 14 lv, 90) -
  Magnet Rig (+4% pickup radius, 12 lv, 50) - Guardian Angel (+1 revive, 2 lv, 3,000).
- Hero Training (permanent per hero, Upgrades > Training, cost = round10(200 x 1.45^level), 10 levels):
  +2% damage & HP per level for that hero (~17.8k coins to max one hero).
- Rebirth Sanctum (Upgrades > Sanctum, 1 token per Rebirth, 9 single-buy perks, 14 tokens total):
  Scholar (+25% XP) - Lucky Die (+1 reroll) - Midas Touch (+15% coins) - Feather Boots (+8% speed) [1 token each] -
  Extra Life (+1 revive) - Deep Pockets (+1 weapon slot, 7 total) - Arsenal (start with an extra Lv 2 weapon) -
  Trinket Vault (trinkets survive Rebirth) - Drill Sergeant (gear & training -20%) [2 tokens each].
- Hero Mastery & Skins (Heroes screen): runs earn mastery XP for the hero played (2/kill + 15/level + 150 on a win;
  Lv 1-10 at 0/600/1,500/3,000/5,000/8,000/12,000/18,000/26,000/36,000). Gold skin unlocks at Lv 4, Shadow skin at
  Lv 8; the skin button cycles unlocked skins and tints hero + title portrait + hero cards. "Best Friends" at Lv 10.
- Trinkets (up to 2 equipped per run): Lucky Cat (+1 reroll), Bubble Wrap (blocks first hit), Head Start (start at level 2
  with a free pick), Snack Pack (start with Warm Cocoa Lv1), Magnet Charm (start with Magnet Pal Lv1), Piggy Bank (+10% coins).
  Sources: achievements (Lucky Cat, Bubble Wrap, Head Start) and chest rolls (the rest).
- Chests (Chests screen, offline rolls): Wooden Crate 250 - Silver Chest 700 - Golden Chest 1,800.
  Rewards: coins, random gear levels, unowned trinkets, or a hero voucher (unlocks a random locked hero).
  History of the last 5 rolls is kept. x10 buttons open ten at once; a pity counter upgrades the roll to the gear
  band after 9 coin rolls in a row. The Traveling Merchant's 3 daily deals sit on top of the Chests screen.
- Daily missions: 3 per day, date-seeded (hash of YYYYMMDD), offline. 12 templates (pop enemies, collect coins, survive
  N minutes, finish runs, pop elites, reach level, open chests, defeat bosses, own weapons, collect gems, take upgrades,
  use bombs), rewards 90-130 coins, +150 bonus for claiming all 3.
- Achievements (46): first run, 100/1,000/10,000 kills, 1,000 coins earned, 3,000 coins spent, level 10/25, first
  evolution (Lucky Cat), 6 weapons in a run (Head Start), clear each of the 19 stages (Clover Park also gives Bubble
  Wrap; stages 6-10 pay 700-1,200, 11-13 pay 1,300-1,500, 14-16 pay 1,600-1,800, 17-19 pay 1,900-2,200), clear at
  Ascension 10 (1,200), survive 3:00 in Overdrive (400),
  clear a stage in Chaos Mode (300), win a Daily Challenge (250), train a hero to Lv 10 (300), Rebirth once (500),
  earn a Gold medal (400), reach hero mastery Lv 10 (500), win the Boss Rush Gauntlet (500), own 20 different items
  (400), fuse an item to Lv 100 (600), reach weapon mastery Lv 5 (600), clear any stage at Ascension 3+ (800), all
  heroes, 15 chests, 10 bosses, all 3 dailies.
  Rewards are granted automatically. The Awards screen also has Compendium and Stats tabs: an encyclopedia of every
  weapon (with both evolutions), enemy and boss, plus lifetime stats, a completion % (achievements / stages cleared /
  medals) and the last 10 runs.
- Rebirth (button in Upgrades > Sanctum AND Settings > Data; unlocks after clearing Inferno Peak): two-step confirm.
  Wipes coins, heroes, stages,
  gear, training, trinkets, chests, missions, medals, mastery and achievements, but grants Rebirth Lv +1: +10% coins
  and +5% damage & HP per level, forever, and +1 Sanctum token (keeps settings and Sanctum perks; Trinket Vault keeps
  trinkets; the Born Again achievement re-unlocks for +500).
- Reset Progress: Settings > Data, two-step confirmation, wipes the save to defaults (including Rebirth level,
  tokens and perks).
- QoL: pause now always offers "End Run & Bank"; the game auto-pauses when the window loses focus; results show the
  last 10 runs on the Stats tab.

## Cheats (offline game - everything persists in the save)

Settings > Cheats tab, AND `~` in a run for the full in-run panel:
- God Mode - One-Hit Kills - XP x1/x2/x5/x10 - Gold x1/x2/x5/x10 - Game Speed 0.5x-3x (Engine.time_scale) -
  Unlock All Heroes & Stages.
- Actions: +10 Levels, Heal to Full, Summon Boss, Clear Wave, Kill All, Complete Run, +5,000 Coins, Pick Any Upgrade
  (browser of every weapon/passive: +1 / max / evolve).
- "CHEATS" hazard header, "CHEATS ACTIVE" tag on the HUD while any cheat is on, `~` (tilde) hotkey, Esc closes.

## Save format (user://save.json, JSON, autosave on every change, debounced)

Defaults-merge on load (missing keys filled, wrong types replaced, ints/floats coerced). A corrupt file is renamed to
save.corrupt-<timestamp>.json and the game starts from defaults (logged). Selftest uses an isolated save
(user://selftest/save.json).

```
{ version, coins, heroes:{unlocked[],selected}, stages:{unlocked[],selected,best:{id:{cleared,best_time,medal}},medal_pick:{id:tier}},
  training:{hero:level}, mastery:{hero:xp}, skins:{hero:idx}, rush:{best_time,wins}, history:[{stage,hero,win,time,kills,coins}],
  items:{item:level}, items_eq:{slot:item}, items_star:{item:star}, challenge:{date,done}, weekly:{key,stage,hero,done},
  contracts:{key,list:[{id,param,target,progress,claimed}]}, merchant:{date,bought[]}, weapon_kills:{weapon:kills},
  stages.asc_pick:{stage:0-5}, stages.best[stage].asc, skins_owned:{hero:[idx]}, trials:{hero:true},
  pet_xp:{pet:xp}, endless:{key,best}, comp_claimed:[pct], starter_pick:{hero:weapon}, dgauntlet:{date},
  rebirth:{level,tokens,perks:{id:true}},
  gear:{id:level}, trinkets:{unlocked[],equipped[]}, chests:{opened:{wood,silver,gold},pity,history[]},
  missions:{date,list:[{id,target,progress,need,claimed}],bonus_claimed}, achievements:{id:{t}},
  stats:{runs,kills,coins_earned,coins_spent,boss_kills,elites,evolutions,chests_opened,dailies_done,best_level,
    best_od,daily_runs,chaos_clears,training_max,mastery_max,rush_wins,items_owned,item_max_level,wm_max,asc_best},
  settings:{music,sfx,shake,damage_numbers,joystick,chaos,fullscreen,vibration,pet,mutators[],tutorial_done,hints,text_scale,recent_seeds[],colorblind,reduce_flash}, cheats:{god,one_hit,xp_mult,gold_mult,game_speed,unlock_all} }
```

## Screens & flow

Title -> Heroes (companion pet card with pet Lv/XP + mastery/skins + Neon shop + HERO TRIAL + starter SWAP) |
Stages (start run with the optional SEED field + recent-seed chips; CHAOS toggle in the header; DAILY CHALLENGE with
its DAILY GAUNTLET row, WEEKLY CHALLENGE, WEEKLY ENDLESS, BOSS RUSH GAUNTLET and BOSS PRACTICE cards + MUTATOR
toggles on top of the list; per-stage medal picker, ASC picker once unlocked, + earned stars) | Upgrades
(Gear/Loadout/Training/Sanctum) | Chests (Traveling Merchant deals + x10 buttons) | Items (item machine with
slot-focus, 6 slot tabs, collection, equip/merge/scrap, AWAKEN at Lv 100, REFORGE the equipped item, set bonuses) |
Missions (daily missions + weekly contracts) | Awards (Awards / Compendium with completion % + milestone marks /
Stats incl. stage records & weapon mastery) | Settings (Audio/Game incl. vibration, joystick, Replay Tutorial, text
size, hints, Colorblind Palette, Reduce Flashing/Cheats/Data incl. Rebirth); below the nav grid: a CHEATS shortcut and
a QUIT button (saves, then quits). Runs open with the boon picker (first-run tutorial cards show once before it on a
brand-new save).
Run overlays: Level-Up picker (3 rarity-tinted cards, pips, key hints, reroll), Pause (Resume, End Run & Bank,
Restart/Cheats/Quit),
Revive (5s countdown), Results (win/lose, stat rows, coin breakdown, achievements, Retry/Return), in-run Cheat panel,
Upgrade browser, toast. HUD: XP bar + level badge, timer + stage progress, kills/coins, pause button, boss HP bar + name,
weapon strip with levels, magnet/bomb indicators, announcement banner, hurt vignette, virtual joystick + hint.
The hero also has a floating HP bar (112x22, turns red below 35%) drawn on the HUD layer above the hero's head so
no world art (enemies, petals, projectiles) can ever cover it.

## Architecture & performance

- Autoloads: `Save` (save + meta + cheat flags), `Audio` (procedural synth + buses + music).
- `run.gd`: Structure-of-Arrays pools (enemies 420, bullets/petals/orbs 300, pickups 320, zones 28) with pooled Sprite2Ds,
  swap-remove, a rebuilt-each-frame spatial hash (64px cells, reused arrays) for bullet/petal collision, brute-force
  nearest-target search, manual contact/AoE math, no physics bodies anywhere, no per-frame allocations in hot loops.
- Fixed 60Hz simulation in `_physics_process`; pausing is a run flag (no SceneTree pause), overlays and tweens keep running.
- World: pooled 256px ground tiles (hash-chosen variants per biome) and pooled props (deterministic per 512px chunk),
  Y-sorted entities, camera follow + shake.
- FX: pooled particles (200), floating damage labels (44), rings/telegraphs (22), lightning Line2Ds (10).
- Audio: `AudioStreamWAV` buffers synthesized at boot (36 SFX + 4 original music loops: relaxed menu (112 bpm) and
  run (128 bpm), plus minor-key boss (150 bpm) and overdrive (164 bpm) tracks; 8 bars, triangle bass, arp, square
  lead, noise drums; boss/overdrive use 4-on-the-floor kicks). Music is generated lazily and skipped in selftest.
- Swapping art: replace the SVG/PNG at the same path and keep the grid layout; `scripts/sprites.gd` is the single manifest.

## Sprite manifest (scripts/sprites.gd is the source of truth)

| Sheet | File | Pixels | Grid / cell | Anchor | Cell names (row-major) |
|---|---|---|---|---|---|
| heroes | assets/sprites/heroes.svg | 1152x576 | 6x3, 192px | (0.5, 0.86) | cols: pip, bramble, volt, mochi, boulder, nyx; rows: down, up, side (flip for left) |
| monsters | assets/sprites/monsters.svg | 2080x160 | 13x1, 160px | (0.5, 0.85) | wobble, grump, zippy, spitter, kaboom, splitter, mini, chonk, shell, medic, goblin, mama, bumper |
| bosses | assets/sprites/bosses.svg | 2688x384 | 7x1, 384px | (0.5, 0.88) | king_wobble, conezilla, dune_maw, slush_king, magma_golem, boom_cloud, kite_drake |
| items | assets/sprites/items.svg | 1280x384 | 10x3, 128px | (0.5, 0.5) | row0 projectiles: gum_pellet, gum_bomb, petal, spark, snowcone, moon_orb, top, puddle, firefly_jar, hammer_wave; row1 fx: bee, shockwave_ring, warning_circle, shadow_blob, elite_ring, boss_shot, sand_globe, snowball, meteor, fire_ring; row2 pickups: gem_green, gem_blue, gem_rainbow, coin, coin_bag, heart, magnet, bomb, star, sparkle |
| tiles | assets/sprites/tiles.svg | 1024x2048 | 4x8, 256px | (0, 0) | grass_a..d, street_a..d, sand_a..d, snow_a..d, lava_a..d, marsh_a..d, toy_a..d, sky_a..d |
| props | assets/sprites/props.svg | 1920x576 | 12x3, 160x192px | (0.5, 0.92) | row0: bush_berry, flower_tuft, tree_round, rock_small, trash_can, hydrant, bench, cone, crate, street_lamp; row1: cactus, desert_rock, tumbleweed, pine_snow, snowman, ice_crystal, lava_rock, geyser, dead_tree, skull_sign; row2: shroom_red, shroom_blue, reed, stump, block_tower, teddy, robot_toy, gear_pile, cloud_puff, sky_balloon, wind_vane, kite_stack |
| icons | assets/sprites/icons.svg | 1024x1280 | 8x10, 128px | (0.5, 0.5) | row0: w_gumdrop, w_bubblegum, w_petal, w_hurricane, w_zap, w_spire, w_quake, w_tectonic; row1: w_snowcone, w_avalanche, w_moon, w_eclipse, w_bee, w_hive, w_top, w_tornado; row2: w_sprinkler, w_geyser, w_jar, w_sunjar, p_muscle, p_trigger, p_boots, p_iron; row3: p_magnet, p_clover, p_split, p_brain, p_purse, p_hat, p_cocoa, t_trinket; row4: nav_hero, nav_stage, nav_upgrade, nav_chest, nav_mission, nav_achieve, nav_settings, nav_play; row5: ui_skull, ui_clock, ui_lock, ui_check, ui_star, ui_heart, ui_bomb, ui_gift; row6: w_bubblepipe, w_bubblestorm, w_comet, w_starshower, p_scope, p_chunky, p_leech, p_nova; row7: p_whet, w_turret, w_vortex, w_bounce, i_armor, i_belt, i_amulet, i_ring; row8: w_dart, w_arrowstorm, w_acorn, w_oak, w_boltcaster, w_stormcrown, w_shuriken, w_kunai; row9: w_stomp, w_quaker, w_sentry, w_cannon, w_kite, w_pinwheel, w_tea, w_spare4 |
| kit (UI) | assets/ui/kit.svg | 1280x832 | explicit rects | center/9-slice | btn, btn_round, pill, tab_on, tab_off, slot, badge, panel, card, card_frame, bar_back, bar_fill, banner, chest_wood, chest_silver, chest_gold, logo_burst, shadow, ring, spark, glow, joystick_base, joystick_knob, chevron, btn_s (compact 9-slice button for heights < 96px) (rects + 9-slice margins in KIT) |
| app icon | assets/icon.svg | 128x128 | - | - | crowned slime mascot |

## File layout (authored files)

```
horde-io/
  project.godot  main.tscn  main.gd  DESIGN.md
  scripts/data.gd      content tables + helpers
  scripts/save.gd      [autoload Save] save/merge/corrupt fallback, coins, heroes, stages, gear, trinkets,
                       chests, dailies, achievements, run flush, cheat flags, settings
  scripts/audio.gd     [autoload Audio] synth (36 SFX + 2 music loops), voice pool, buses, volumes
  scripts/sprites.gd   sprite manifest + AtlasTexture/kit/stylebox helpers
  scripts/ui.gd        UI kit: fonts, labels, buttons (bounce), nav buttons, panels, Bar widget
  scripts/fx.gd        pooled particles, damage numbers, rings/telegraphs, lightning lines
  scripts/world.gd     pooled ground tiles, prop chunks, camera follow + shake
  scripts/player.gd    hero controller, stats recompute, weapon runtime, XP/level state
  scripts/run.gd       run orchestrator: SoA pools, spatial hash, spawner, events, boss AI, pickups, zones,
                       level-up choices, revive, results, cheat actions, selftest hooks
  scripts/hud.gd       in-run HUD + virtual joystick + pause button + banners
  scripts/overlays.gd  level-up picker, pause, revive, results, in-run cheat panel, upgrade browser, toast
  scripts/screens.gd   title, heroes, stages, upgrades/loadout, chests, missions, awards, settings (incl. cheats tab)
  scripts/selftest.gd  automated harness (--selftest, --shots, --soak)
  assets/icon.svg
  assets/sprites/{heroes,monsters,bosses,items,tiles,props,icons}.svg
  assets/ui/kit.svg
```

(Plus Godot-generated `*.import` files next to each asset.)

## Audio

36 synthesized SFX (click, back, hover, card_pick, reroll, levelup, evolve, pew, pew_big, zap, petal, pop_s/m/l, coin,
gem, heart, magnet, bomb, explosion, spitter_shot, fuse, boss_roar, boss_slam, boss_shot, horde_warn, hurt, die, revive,
chest_rattle, chest_open, purchase, deny, stage_clear, defeat, summon) and 2 original loops (`menu` 112 BPM, `run`
128 BPM; 8 bars of I-V-vi-IV with bass bounce, arpeggio, lead melody and noise drums). Everything is generated at
runtime - no audio files.

## Self-test coverage (--selftest)

boot + isolated save - data/manifest integrity - all meta screens - run start, auto-fire kills, gems, level-up
(+reroll, pick, resume), magnet suck regression, pause/resume - all 72 weapon modes fire and kill (trimmed to 9 in
--shots) - cheat panel toggles + persistence, game speed, upgrade browser - kill-threshold bosses: mini-boss 1/3
spawns at its kill count and the stage continues when it dies, final boss spawns at the final kill count, HP
bar/patterns/clear -> results -> coins/achievement/stage clear -> retry - death -> revive -> death -> defeat results
-> return - save reload (coins, cheats, stats, achievements) - gear, hero unlock/select, chest roll, mission claim,
achievement, trinket, reset progress - corrupt save backup + defaults-merge - feature suites: Chaos/Daily/training,
Rebirth/Sanctum, items/machine/merge, events/hazards, mastery/skins, Boss Rush, Compendium/Stats, props/chests,
fullscreen - log 15.x: ultimates (charge/cast), per-weapon kill attribution, banish + evo hints, elite affixes,
awakened bosses (Gold medal, phase 4), Legendary set bonuses, slot-focus pulls, merchant, weekly challenge,
contracts (+1 token), pets, mutators (+pet+set in-run), chest x10 + pity, marsh biome/stages, tile-grid coverage
(no holes) - log 16.x: dash (distance + cooldown), weapon charms, run seeds, mastery perks (Lv 2 start + 4% dmg,
thresholds), boon picker + preset boon, ascension (lock/unlock/effects/record), item awaken + star math, scrap,
reforge, toy biome/stages/hero, Widget's 3-turret ult, gamepad buttons (X ult, B dash), tutorial show-once flow -
log 17.x: text-scale font math, hints toggle gating tooltips, theme.tres loads, high-level scrap double-tap, stage
intro banner, low-HP vignette strength, boss phase pips, pause summary overlay, description data -
log 18.x: evolution augment pick, peddler purchase, curse tradeoff, treasure goblin
spawn/kill, rift surge reward, crit number pop, hit-stop selftest gate, weekly endless start + score record, boss
practice spawn + no-clear guard, trial skin grant, Neon skin purchase, weapon affinity starter in-run, pet level
scaling, compendium milestone claims, daily gauntlet token, seed history + accessibility toggles, biome music
table - log 19.x: 21-weapon/biome-pool coverage, stage pool follows biome, OVERCHARGE cards offered for fully
evolved builds, overcharge +8% damage math (and the 63-mode weapon matrix) - log 20.x: evolve pick defers the
augment screen and keeps the run frozen, resolving resumes, overdrive quadratic ramp (~x3.0 at 5 min) - log 21.x:
combo feature gone (no fields/HUD/payout), steeper overdrive ramp (>x5 at 5 min), od_mul scales enemy/boss damage
and overdrive boss HP - log 22.x: content v2 (24 weapons / 72 modes, 8 biome pools, 13 enemies, 7 bosses, 19 stages,
sky biome), ascension 6-10 gating + cycle wrap + asc-10 stacked modifiers, per-weapon damage attribution, auto-pick
level-ups, Mama Slime / Bumper AI, Kite Drake gust pull, sky stage hazard/pool/tile row, 46 achievements - optional
--soak 350 enemies.

## Milestone plan

- M1 (this build): full playable loop with all 6 heroes, 10 weapons + 10 evolutions, 11 passives, 8 enemy types,
  elites, 5 bosses, 5 stages, pickups, level-up picker, HUD + joystick, pause/revive/results, save, gear/loadout,
  chests, dailies, achievements, settings, cheats (settings tab + `~` panel), procedural audio, sprite-art sheets,
  selftest + shots harness.
- Later passes: more polish (chest opening animation, screen transitions, extra SFX variation), balance tuning,
  optional joystick-fixed mode, more trinkets/events, optional real PNG art replacement (same manifest paths).
