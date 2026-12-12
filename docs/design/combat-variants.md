# Combat variants (M1 Combat Lab)

Owner: `game-designer`. Status: **hypotheses, not decisions**. Numbers are placeholders, estimated by hand,
**not simulated or playtested**. Playtests in M1 pick a winner (or a new variant they reveal). Audit: T3.

Mapping of the earlier hypotheses: V1 Command Pause = **A**. V3 Tempo Gauge = **B** (the gauge funds slow-mo
instead of a skill menu). V4 Plan & Clash = **C**. V2 (macro turns, real-time execution) is **parked**: it
needs an enemy-turn structure, not a thin mode layer; revive it only if C wins and testers ask for more rhythm.

## 0. Framing challenge (read first)
A-D differ on one axis only: *how the player buys thinking time* (pause, slow-mo, phases). Two other axes
matter as much for Pillar 1 and are untested by A-D: **how orders reach allies** (menu, live overlay, or
embodiment) and **how far ahead threats are visible** (information instead of time). D as briefed
("switch between everything") is a goal every variant claims, not a variant; it is redefined below as the
**no-time-manipulation control group**, which the lab needs anyway. E and F probe the two missing axes.

Shared core every mode sits on: `sim_time_scale` (0 / 0.25 / 1, applied to the deterministic sim tick, not
`Engine.time_scale`, so replays stay deterministic), an order queue per ally (Move cell, Attack target, Hold,
Guard ally, Special at cell, Resonate), ally AI, abilities with cooldowns, Resonance. A mode = input map +
time rules + UI panel. Allies use their special **only when ordered** in every mode (decisions stay with the player).

## 1. Shared test scenario
**Arena** `m1_lab_arena` (same format as `poc_arena.json`; `heights[z][x]`, cells `[x, z]`, walls are height 2 in the
built data (unclimbable, kept low so they do not hide the fight; the block below shows the first draft with 4), -1 = pit). Wall at x 5-6 with a 2-cell **chokepoint** (z 5-6) that continues as a
**pit-flanked bridge** (x 7-8): guardian heavy knockback (1.5 cells) can push grunts into pits. West
**plateau** (height 2, ramp 1) overlooks the choke at caster range. East plateau (height 2) is the only
place on the elite side immune to Grave Slam (2+ steps above the elite, which cannot climb).
```json
{ "id": "m1_lab_arena", "cell_size": 1.0, "step_height": 0.5,
  "heights": [
    [0,0,0,0,0,4,4,0,0,0,0,0], [0,0,0,0,0,4,4,0,0,0,0,0], [0,0,2,2,0,4,4,0,0,0,0,0],
    [0,0,2,2,0,4,4,0,0,0,0,0], [0,0,1,1,0,4,4,-1,-1,0,0,0], [0,0,0,0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0,0,0,0], [0,0,0,0,0,4,4,-1,-1,0,0,0], [0,0,0,0,0,4,4,0,0,1,1,0],
    [0,0,0,0,0,4,4,0,0,2,2,0], [0,0,0,0,0,4,4,0,0,2,2,0], [0,0,0,0,0,4,4,0,0,0,0,0] ],
  "party_start": { "striker": [2,6], "guardian": [3,5], "caster": [1,5] },
  "waves": [ { "frame": 0, "grunt": [[8,2],[9,6],[8,10]], "elite": [[10,5]] },
             { "frame": 1800, "grunt": [[0,11],[1,11]] } ] }
```
Wave 2 arrives **behind the party** at 30 s: it tests orders (who guards the caster) without new content.

**Combat data** `m1_lab.json` (frames at 60 Hz, distances in cells). Paste into `game/data/combat/`.
```json
{ "id": "m1_lab", "comment": "Placeholder, hand-estimated, not simulated. Tune from telemetry.",
  "rules": { "hitstop": {"light": 3, "heavy": 6, "resonance": 10}, "input_buffer": 6, "swap_lockout": 30,
    "elevation": {"damage_bonus_per_step_above": 0.10, "max_bonus": 0.30, "ranged_range_per_step": 0.5},
    "perfect_dodge_window": 6, "pit": {"grunt": "kill", "elite": "cannot_enter", "party_damage": 20, "party_respawn": 60},
    "downed": "out_for_fight", "win": "all_enemies_dead", "lose": "all_party_downed", "lab_cap_seconds": 180 },
  "ally_ai": { "reaction": 36, "follow_distance": 3, "engage_radius": {"aggressive": 4, "defensive": 2},
    "leave_telegraph": true, "leave_telegraph_except": "hold", "use_special": "only_when_ordered" },
  "party": {
    "striker": { "hp": 100, "move_speed": 5.0, "element": "steel",
      "light": {"startup": 5, "active": 3, "recovery": 10, "combo_damage": [9, 9, 14], "finisher_recovery": 18, "range": 1.6, "arc": 100, "poise": 8},
      "heavy": {"startup": 18, "active": 5, "recovery": 22, "damage": 26, "range": 1.8, "arc": 140, "poise": 30},
      "dodge": {"duration": 12, "iframes": [2, 10], "speed": 9.0, "cooldown": 30},
      "special": {"id": "rend", "startup": 8, "dash_cells": 4, "iframes": 12, "damage": 20, "poise": 25, "cooldown": 480} },
    "guardian": { "hp": 160, "move_speed": 3.8, "element": "stone",
      "light": {"startup": 8, "active": 4, "recovery": 14, "damage": 8, "range": 1.5, "arc": 120, "poise": 10},
      "heavy": {"startup": 22, "active": 6, "recovery": 26, "damage": 22, "range": 1.7, "arc": 160, "poise": 40, "knockback": 1.5},
      "dodge": {"duration": 14, "iframes": [3, 8], "speed": 7.0, "cooldown": 36},
      "special": {"id": "bulwark", "startup": 12, "radius": 3, "duration": 240, "taunt": true, "damage_taken_mult": 0.5, "cooldown": 900} },
    "caster": { "hp": 80, "move_speed": 4.2, "element": "fire",
      "light": {"startup": 10, "active": 1, "recovery": 14, "damage": 7, "range": 6, "projectile_speed": 14, "poise": 4},
      "heavy": {"startup": 30, "active": 4, "recovery": 20, "damage": 24, "range": 6, "radius": 1.2, "poise": 20},
      "dodge": {"type": "blink", "duration": 10, "iframes": [0, 8], "distance": 3, "cooldown": 45},
      "special": {"id": "cinder_field", "startup": 20, "range": 6, "radius": 1.5, "tick": 30, "tick_damage": 6, "duration": 240, "slow": 0.4, "cooldown": 840} } },
  "enemies": {
    "grunt": { "count": 5, "hp": 50, "move_speed": 3.2, "poise": 20, "stagger": 30, "aggro_radius": 6, "attack_tokens_per_target": 2,
      "attack": {"startup": 24, "active": 4, "recovery": 30, "damage": 8, "range": 1.4, "arc": 90} },
    "elite": { "count": 1, "hp": 900, "move_speed": 2.8, "max_climb_steps": 0, "poise": 120, "poise_regen_per_s": 10, "poise_regen_delay": 180, "stagger": 120,
      "cleave": {"startup": 28, "active": 5, "recovery": 30, "damage": 18, "range": 2.0, "arc": 120, "cooldown": 180},
      "grave_slam": {"target": "self_after_closing_on_controlled_character", "radius": 2.5, "telegraph": 75, "active": 6, "damage": 35,
        "knockdown": 40, "recovery": 80, "cooldown": 600, "first_use": 480, "immune_if_steps_above": 2,
        "interrupted_by": ["resonance", "stagger"]} } },
  "resonance": { "pair": ["caster", "striker"], "mark": "kindle", "mark_applied_by": "caster_any_hit", "mark_duration": 120,
    "trigger": "striker_hits_marked_target", "ready_window": 60, "input": "resonate", "max_pair_distance": 6,
    "startup": 20, "rooted_both": true, "radius": 2.0, "damage": 45, "poise": 80, "interrupts_telegraph": true,
    "cost": {"both_specials_to_full_cooldown": true}, "cooldown": 900, "requires_both_alive": true } }
```
Fight-length estimate (by hand): theoretical striker light DPS ~35, realistic party DPS ~30 at 40-60 % uptime;
1150 enemy HP + approach + wave 2 at 30 s gives ~50 s for an expert, ~75-110 s expected median.
**Acceptance:** median clear 60-120 s on a tester's 3rd attempt, P10/P90 reported; every hit taken from the elite
was telegraphed >= 75 f; grunts never attack one target 3 at a time; input-to-first-active-frame = startup + <= 1 f.

## 2. Resonance for M1: Ashbrand (caster + striker)
- **Pillar:** 3 (bonds are power and a burden), 1. **Trigger:** any caster hit applies *Kindle* (120 f, game
  time, visible sigil). A striker hit on a Kindled target opens a **60 f Ready window** (both portraits flash).
- **Input:** `R` (or a queued Resonate order in A/C). **Effect:** striker brands the target: 45 dmg + 80 poise in
  radius 2, **cancels any telegraph in progress** (an Ashbrand on the elite during Grave Slam's 75 f cancels it).
- **Cost:** both specials go to full cooldown, both rooted 20 f (not invulnerable), 15 s bond cooldown; needs
  both alive and <= 6 cells apart, so the guardian has a reason to protect the pair.
- **Decision / mastery:** spend specials now or save Ashbrand to break the next slam; experts kindle the elite
  about 2 s before the slam is due and fire on the telegraph. **Windows are game time**, so A and C make it
  easier: that difference is data, not a bug.
- **Rejected:** shared meter filled by damage (passive, no positioning decision); both-press-the-button-at-once
  (impossible with one controlled character in real time); elemental lookup table (no content to fill it in M1).
- **Acceptance:** median 2-5 Ashbrands per fight; >= 30 % of testers cancel a slam with it by fight 3; testers name it unprompted.

## 3. Variants A-D
Global keys: WASD move, LMB/J light, RMB/K heavy, Space dodge, F special at cursor, R Resonate, 1/2/3 swap
(30 f lockout), Q/E camera, F3 debug. Planning cursor (A, B, C): **click a portrait or 1/2/3 to select** a
character, RMB ground = Move, RMB enemy = Attack, F = that character's Special at the cursor, Shift+RMB =
queue (max 3), wheel = cycle stance Aggressive / Defensive / Hold. All modes log the same telemetry (section 5).

### A. Tactical Pause (V1)
- Fight in real time as one character; allies follow standing orders. `Tab` freezes the world anytime.
- In pause: grid, threat zones and queued orders appear; give orders to anyone, including yourself; `Tab` resumes.
- Ally orders run until done, then the ally falls back to its stance.
- **Time:** pause = scale 0, unlimited, no cost, no cooldown (the pure version; measure the spam honestly).
- **UI:** grid, order paths and queue numbers, telegraph decals with remaining frames, cooldowns, Kindle timers.
- **Bet:** total freedom to think. **Risk:** pause-spam turns the action into optional filler; the fight becomes a slideshow.

### B. Tactical Time Dilation (V1 + V3)
- Real time. Hold `Shift`: the world, **including your character**, slows to 0.25x; grid and planning cursor appear.
- Focus gauge 100: drains 25 per real second while dilated (max 4 s), regen 4 per game second, +15 per
  perfect dodge, +2 per hit landed; cannot start below 20. One order per ally (no queue: Shift is busy).
- **Decision / mastery:** when to spend Focus; experts earn it with perfect dodges and spend it right as the slam telegraph starts.
- **UI:** Focus gauge by the controlled portrait, desaturated world tint (must stay readable: no darkness, ANTI_GOALS).
- **Bet:** thinking happens under pressure and action skill funds it. **Risk:** a 4 s window is too short for three
  orders; players spend it all on their own dodges (a bullet-time power, not tactics).

### C. Tactical Execution (V4 Plan & Clash)
- **Plan:** world frozen; set up to 2 orders per character (Move + one action), facing with the wheel, pre-commit
  one Resonate (fires itself on Ready). `Tab` starts the Clash.
- **Clash:** 600 f (10 s) of real time; you control one character (can swap); allies run the plan, then their stance AI.
  `Tab` ends the Clash early after 180 f. Then back to Plan.
- Telegraphs carry across phases (frozen during Plan, remaining frames shown), so a Plan can be built around a slam.
- **UI:** Plan: grid, ghost paths, predicted enemy positions are **not** shown (only current intents); Clash: 10 s ring timer.
- **Bet:** the plan quality decides the fight and the Clash tests your hands; clean rhythm for the roguelike.
- **Risk:** the phase boundary breaks combos and feels arbitrary; skipping Plan with `Tab Tab` makes it a worse D.

### D. Live Command (redefined Dynamic Hybrid, the control group)
- Time **never** changes. Hold `Tab`: command overlay at 1.0x; WASD still moves you; LMB = Move order and
  RMB = Attack order for the **commanded ally** (wheel cycles it), F = that ally's special. Release = fight.
- Switching cost is attention and exposure, not time: you cannot attack while commanding.
- **UI:** small overlay, commanded ally outlined, order line on the ground; nothing freezes.
- **Bet:** the purest flow; if it is deep enough, A-C are unnecessary. **Risk:** too much at once for a 3-character
  party; testers stop commanding and play a solo brawler (watch orders per minute).

## 4. Original alternatives
### E. Anchors (orders by embodiment)
- **No order menu at all.** When you swap away, the character you leave becomes an **Anchor**: it holds its
  cell, fights what enters its reach, and fires the special you armed with `F` before leaving (first enemy in range).
- You position the party by *living in each body*: walk the guardian into the choke, swap; put the caster on the
  plateau, arm Cinder Field, swap; duel as the striker. `Tab` = Rally (all anchors walk to you, then re-anchor).
- Heavy attack on an enemy = the party's focus target for 4 s (anchors in range switch to it).
- **Time:** always 1.0x; swap lockout 30 f; an anchor left alone > 20 s is flagged in telemetry, not punished.
- **Decision / mastery:** where to leave each body and when to swap in; experts chain swaps so each character
  delivers its best moment (into guardian as the slam lands, back to striker for the 80 f punish window).
- **UI:** anchor pin with reach ring per ally, armed special icon; no grid unless F3.
- **Why it might beat A-D:** Pillar 1 without a mode switch (positioning *is* dueling); Pillar 3 is physical (you
  feel the pair is apart); cheapest UI; builds attach to anchors (relics: "anchors taunt", "anchors heal").
- **Risk:** low strategic ceiling; allies may feel passive or dumb; swap-spam.
- **Rejected:** allies mirror your inputs (unreadable chaos); gesture orders via dodge direction (too ambiguous).

### F. Omen (information instead of time), a layer toggled on D and E
- Every enemy shows its **next action** as a ground glyph with a countdown: grunts at startup (24 f), the elite
  shows its next **two** actions up to 180 f ahead (intent queue). Never paused, never slowed.
- Tactics become reading the future and moving the party into it: a real-time, readable "solve" every 3 s.
- **Time:** 1.0x. **UI:** glyph per enemy, elite queue strip above its head, glyph color by target.
- **Why it might beat A-D:** time manipulation lets players out-think a fast game; Omen keeps the game fast
  and makes it fair (Pillar 2: no unreadable attacks) and is a build axis (Pillar 4: a pact trades HP for a
  longer horizon; Pillar 6: forbidden sight fits the fiction). Reuses the telegraph decal system already needed.
- **Risk:** visual noise with 6 enemies; solved fights feel scripted; a weak horizon changes nothing.
- **Rejected:** Omen as a paid pause (that is A again); full turn order bar (pure tactics, loses the duel).

## 5. Evaluation sheet (same for every mode)
Auto = logged by telemetry in every fight (with replay). Rating = tester 1-5 after each mode. A mode is
**cut** if median Readability or Responsiveness < 3, regardless of other scores.

| Criterion | Auto telemetry | Tester rating 1-5 (question) | Pass bar |
| --- | --- | --- | --- |
| Game feel | hits landed/min, hitstop count, combo completion % | "Hitting things felt good" | rating >= 3.5 |
| Strategic depth | distinct winning order patterns (clustered), elevation hits %, pit kills, choke hold time | "My plan changed the outcome" | >= 2 distinct wins across testers |
| Fluidity | % real time at scale 1 vs frozen/slowed, mean frozen stretch length, phase breaks | "The fight flowed" | rating >= 3.5 |
| Responsiveness | input-to-active-frame (frames), buffered-input drops, swap latency | "The game did what I asked" | <= startup + 1 f; rating >= 4 |
| Readability | hits taken from telegraphed vs untelegraphed sources, slam hits after fight 2 | "I knew why I got hit" | 100 % telegraphed; rating >= 4 |
| Learning curve | attempts and minutes to first win, help requests | "I understood the controls by fight 2" | first win by attempt 3 |
| Cognitive load | inputs/min, idle-ally seconds, orders abandoned before done | NASA-TLX short (mental demand item) | not 5 for > 1 tester |
| Build potential | knobs a relic can change (counted by designer per mode) | "Name an upgrade you would want" (count) | >= 5 knobs |
| Character synergy | Ashbrands fired / Ready windows, slam cancels, guard-the-pair time | "The characters needed each other" | 2-5 Ashbrands median |
| Replayability | spread of strategies per tester across fights 1-3 | "I want one more fight" (yes/no + 1-5) | >= 60 % yes |
| Roguelike fit | fight length P10/P50/P90, deaths and their causes | "I would play 10 of these in a run" | P50 60-120 s |
| Originality | none | red-team + Keanu: "this feels like its own game" | Keanu call |
| Tech / art feasibility | eng-days to build the mode, new anims/VFX/UI widgets needed | none (designer + tech estimate) | <= 3 eng-days per mode |

**Procedure:** each tester plays a fixed tutorial fight, then 3 modes x 3 fights in Latin-square order
(fatigue and learning effects spread across modes), >= 4 testers per mode, replays saved, logged in `PLAYTESTS.md`.
**Pillar 1 check** (from `PILLARS.md`) after each mode: "Name one plan you made and one dodge you landed."

**Build order (cheapest to learn first):** A (M0 Tactical Mode with move orders already exists) -> D (A without
freeze, plus Tab overlay) -> B (one time-scale value + gauge on A's UI) -> F toggle (reuses elite telegraph decals)
-> C (phase controller over A's planning UI) -> E (anchor AI; cheap code but the riskiest idea, build once the
core and AI are trusted).
