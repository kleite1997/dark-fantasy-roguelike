# State

_Last updated: 2026-12-29 by Studio Director (main session)._

## The Vale (current work, branch `claude/project-thread-py52qx`, 2026-12-29)
VAELORN, dark fantasy action RPG: `godot --path game` opens it. Newest code 62075b7: rushes and roles, weight of the lid, candles,
night edge, way round walls (ADR 0021, with its corrections). Every Vale suite passes; the test runner now fails on any script error.
Not done: Windows run and sound by ear for this code, a person playing it, open points at the end of ADR 0021.
Joined 2026-12-29: leap B, bodies and impacts, combos and arts (ADR 0022), the wolf's low wind-up at a gallop, blows that stop on the lid
(`tests/board_audit.tscn`; the measured path of each swing is in `iron.json`, measure again when a pose changes). Next: Keanu's verdicts
(The Last Sin's four ways behind `--sin=`, arts' damage, the group of enemies), then his PC: this build was never run on Windows.

### Bodies and impacts (branch `claude/project-thread-lzmak4`, 2026-12-29, on top of 62075b7)
A hand that lets go of the pole lets go at once and passes round the ribs (`Passage.trunk`); better keys for 18 blows of the man and 8 of the wolf
(`pose_mend`, `mend_keys.py`); blows end on the lid where it is drawn, and the wake with them; wood, metal, stone and iron answer differently
(`Matter`); trunk that goes on after a blow, and breath, small in the man and large in the wolf (`Burden`). All checks pass in the cloud.
Not done: independent audit (T2), Windows, sound by ear, Keanu's verdict. Open: KI-010, KI-011, KI-018.

### The wolf's leap (branch `claude/project-thread-khzg0i`, 2026-12-29, on top of ff4510d)
Keanu chose B, Investida Predatoria: it is the leap now (`vault.gd`, `bound.gd`), A and C kept behind `--leap=a|c`, C for a heavy art. Refined as he
asked, and it measures what lies in its way. Not done: independent audit (T2), Windows, big prey ("maul") and the jump on two legs, which are as before.

## Current milestone
M0 Proof of Concept (2.5D tech), with pre-production in parallel. Vision pivoted to tactical action RPG in 2.5D (ADR 0006). See `docs/production/milestones.md`.

## Approved by Keanu (2026-12-12)
Godot 4.7.2 + typed GDScript, private GitHub, six subagents, hybrid cloud/local, docs in English,
solo + Claude base scenario (ADR 0004); anime character art with hybrid skeletal + hand-drawn cut-ins
(ADR 0003); AI final assets allowed behind gates (ADR 0005); 2.5D vision with combat as hypotheses
(ADR 0006); 2.5D art pipeline direction, technique chosen after M0 spikes (ADR 0007).

## Last validated checkpoint
M0 first playable slice (branch `m0/poc`): isometric lit arena with heights and holes, option B placeholder
character (move, attack, dodge, climb), training dummies, 4 camera angles, Tactical Mode with grid overlay
and move orders, input replay, debug overlay, screenshot and video capture.
Evidence (cloud, 2026-12-12): `python tools/check_poc.py --render` passed (14 tests, replay hash identical
over 2 runs, 8 screenshots byte-identical). Windows PC (Keanu, 2026-12-12): `--perf` ran at 165 FPS (V-Sync cap, ~6 ms/frame) on an RTX 3060 Ti with 8 characters
and 2 shadowed lights, no errors. The 60 FPS part of the ADR 0007 engine exit test is met. Not yet validated: sorting review, Windows export.

## Next steps (in dependency order)
1. Character technique (ADR 0007 A/B/C) deferred by Keanu (2026-12-12) until real animated art is tested in M1; keep both A and B selectable (`--sprite=a|b`). Performance does not decide it: on his PC A ~1730 FPS, B ~1950 FPS uncapped with 8 characters.
2. Godot native Skeleton2D rig works inside option A (`--sprite=rig`, cloud verified). Next: Keanu checks its FPS on PC; test with real painted art in M1. Spine only if native rigging proves too slow to author and Keanu approves its licence cost.
3. GdUnit4 and gdtoolkit verification (needs install approval).
4. M0 exit review (T3) incl. engine test; re-estimate timelines. Then M1 Combat Lab (variants V1-V4).

## M1 Art Lab (branch `claude/project-thread-81pw8h`, 2026-12-12)
Original character Seris Vaun (draft vector art by Claude, not final quality) on a data-driven rig
(`ArtPuppet`, ADR 0008 proposed): 25 bones, skinned cloth, deterministic spring hair/cape, transformable
weapon, 8 clips, 4 facings, VFX; ruined-chapel set. Play: `godot --path game res://scenes/art_lab.tscn`
(`-- --demo` for the showcase); `-- --sprite=art` in combat scenes. Pipeline and AI tool research:
`docs/art/art-lab-pipeline.md`. Cloud verified (tests, contact sheets, screenshots, video); PC FPS not yet.
Next: Keanu plays it and chooses the real-art route (local open models vs illustrator).

## Combat look: small pixel art (branch `claude/project-thread-t2j6rh`, PR 14, 2026-12-25)
Seris is redrawn from scratch as 64x64 pixel art (ADR 0013). Front-right clips are built from generated drawings, one per
pose, with drag, light and falling debris worked out per tick: `heavy_attack.py` (approved standard), `special_attack.py`,
`moves.py`, `transform.py`, `dark_moves.py` in `tools/art_pipeline/`. `python tools/art_pipeline/animate_set.py` rebuilds the whole set.
The other three facings still use the older cut-out animation. The dark form (A, approved look) has all its moves
from the front right (`dark_moves.py`, 18 drawings) in the Art Lab (T turns her, T again brings her back).
In the Combat Lab it is the Pact (ADR 0014, key T as the striker): stronger, but it drinks life and silences Resonance;
numbers not playtested, and the missing facings are the front-right drawings turned over.
Play: `godot --path game res://scenes/art_lab.tscn -- --pixel=res://assets/characters/seris/pixel/seris_64`
(`--pixel-demo` every clip, `--pixel-demo=special` one clip, `--pixel-demo=dark` the whole dark form, `--no-flash` without whole-screen impact frames).
The Combat Lab arena is dressed as a ruined night chapel (`props` in `m1_lab_arena.json`) and its 3D is drawn at Seris's own
pixel size, after Keanu found her strange on the map (2026-12-26). Companions and enemies are still placeholder shapes.
Keanu moved the world towards a dark ruined place seen from behind her and kept this sprite with new scene light (2026-12-26):
`SpriteQuad.scene_light` reads the scene's ambient light, strongest DirectionalLight3D and nearest `firelight` lamp at run
time, casts her shadow the way the sun falls and darkens the ground under her boots; shown by `res://scenes/seris_night.tscn` (`-- --side=back|front --clips=idle,heavy_attack`). The heavy
attack is drawn from behind (`heavy_back.py`), a sample for his verdict. The left facings show it turned over for now
(`turned_over` in sheet.json; ADR 0009 asks for four drawn facings, he is asked). `--side=all` shows all four.
Next: his verdict, then the other moves from behind; independent T2 audit before merge.

## Horde Lab: Megabonk-style experiment (branch `claude/project-thread-py52qx`, 2026-12-26)
A separate playable test of Keanu's idea for map, camera and play; the tactical modes are untouched and nothing is decided.
One six-minute night in a ruined gothic valley: chase camera, run, jump and dash, automatic attacks, one card of three per level
(odds shown, Epic guaranteed by pity), silent bells, reliquaries, the Last Rite as ultimate, a boss behind the bell gate, and a
permanent three-branch skill tree whose capstones change the ultimate. Rules in `game/data/horde/`, code in `game/src/horde/`.
Play: `godot --path game res://scenes/horde_lab.tscn` (`-- --bot` watches a bot; `--tree=reaper|toller|debtor`).
Balance: `godot --headless --path game -s res://tests/horde_balance.gd -- --nights=6`.
Missing: sound, final foes (placeholders), Seris's new moves from behind, a human playtest, FPS on his PC, T2 audit.
Next: Keanu plays it and says whether this direction continues, and whether it replaces or joins the tactical combat.

## The Vale: open region (same branch, 2026-12-26)
Keanu on the Horde Lab: he liked it but wants dark fantasy, an open-world action RPG; death like Dark Souls, with the loot left
where she died. First region: seven places joined by roads, light and heavy blows, dodge, stamina, phials, lock-on, Last Rite, skill
tree bought with embers at bells, seven relics, three Wardens (two open the gate), the Sexton. The world is saved; embers and unbound
relics fall where she dies; a second death loses the older pile (all under `death` in `game/data/vale/rules.json`).
Code `game/src/vale/` (extends the Horde Lab classes), scene `res://scenes/vale.tscn`; flags are listed in `vale_lab.gd`.
Look: low sun behind the chapel, fires, mist. Keanu: "melhor", and "quanto mais dark e sinistro melhor". Seris does not fit, he says:
a new character is being proposed in PR 14's thread, she is a stand-in here. Foes (`vale_foes.gd`) are code-built stand-ins too.
Bot runs, seeds 1, 2, 3, 5 (20 minutes each): three wins, after 3, 1 and 1 deaths; seed 2 died four times without winning.
Keanu, 2026-12-27: "amei a jogabilidade e os mobs". Protect the combat feel and these foes in later changes.
Sound: `vale_sound.gd` plays files synthesised by `tools/vale/sounds.py` (no samples, nothing to license); volumes in the pause screen.
Nobody has judged the sound by ear yet: it was checked by levels and spectrograms only.
Day and night (Keanu, 2026-12-27: the game moves between them, and the main character is a man who becomes a beast): the clock is in
`ValeSim` (`clock`, `hour()`, `is_night()`, `night_k()`, `until_turn()`; events `dusk`, `nightfall`, `dawn`; `begin_turn()` for the change
of body), looks in `vale_hours.gd`, lengths in `hours` in the rules (300 s day, 20 dusk, 180 night, 20 dawn; proposal, not confirmed).
At night the dead see 35% further and give 50% more embers; their blows and life are unchanged. A bell can be waited at.
The main character (2026-12-27): the Pierced, `game/src/vale/heroes/pierced_sim.gd` and `pierced_view.gd`. By day a man whose first blow
pulls his own sword out of his chest; F drives it back in. By night the Hound: claws, leap, and F rolls round the sword. The change is
forced by the hour (confirmed only by silence). Tree, relics, ultimate, death, saves and bells work in both bodies. The other heroes in that
folder are rejected candidates used only by `scenes/hero_demo.tscn`; strip them before the T2 audit.
Films must use `forward_plus`: the character was tuned in Compatibility and came out white in the real renderer (fixed in `vale_hero.gdshader`).
The Hound holds on to a big foe only after three claws in it: leaping over and over no longer beats a Warden (bot, three seeds).
Bot with him, seeds 1, 2, 3, 5, 23 minutes at most: three wins, after 2, 1 and 1 deaths; seed 3 died four times without winning.
**The main character is now the Reeve** (merged from `claude/project-thread-lzmak4`; models, change, hands and idles approved by
Keanu 2026-12-27): `reeve_sim.gd`, `hero_reeve.gd`, `wolf_reeve.gd`, shown by `KnightsView.new("reeve")`. The Pierced is no longer in the Vale. By day a forked polearm: points
bite, the shaft only shoves, F throws a chain that hauls, lifts and slams. By night on two legs it swings the fork in one hand
(Right click splits the ground); at a run it goes on all fours with claws and leap. Walks are keyed in `data/vale/walks.json`, feet by `gait.gd`.
Stable reference of the walks: commit `2f27f05` (the clips Keanu accepted with four small notes, 2026-12-27); go back to it if a later change to them fails.
His blows were shown to Keanu, no verdict yet; numbers estimated by hand.
Bot with him, seeds 1, 2, 3, 5: four wins, after 1, 0, 0 and 1 deaths (the Pierced: three wins). Straight at the Sexton with no upgrades, 16 tries:
man 5, wolf 1 (the Pierced: 0 and 0). Repeating one blow does not beat the Sexton or, but for the wolf's roll once in three, a Warden.
**Impacts** (branch `claude/project-thread-lzmak4`, phase 3 of Keanu's brief of 2026-12-28, no verdict yet): they live in the world (`src/vale/impact/`):
wake, wound, sparks, drops, dust, cracks, light; tuned in `data/vale/impacts.json`. Method and numbers: `.claude/skills/game-feel/references/impact-frames.md`.
2026-12-29: also for the new enemies (blow on the lid, nail thrown, stuck, sent back), and the wolf's run to leap no longer jumps a hand; neither audited nor judged.
Audit with findings fixed: `audits/m1/2026-12-28-impact-stage-code-qa.md`. The refined change is off unless `--change=refined`; Keanu chooses. Not measured: frame time on a real card.
**Bodies that do not pass through themselves** (same branch, 2026-12-28; steps 1 to 3 of Keanu's movement brief, not judged by him yet): `anatomy.gd` measures, `clearance.gd`
mends, move by move (`admits`), F4 shows it in the game. Limb-ticks inside the body in everything they do: man 7203 without it, 1872 with it; wolf 4339 and 1533. Riposte redrawn as a thrust
with both hands. Feet: stairs, an uneven flight and a slope that bends are in the Yard; planted soles at most 5 cm in the ground, 6 in one blow on stairs. Audit `audits/m1/2026-12-28-anatomy-code-qa.md`; the fixes
after it are not audited. What is left: KI-010 to KI-014. On 2026-12-29: a blow throws him back over three ticks, not one (`HeroView.THROWN`), the pole goes over his shoulder when he starts to run, the wolf's feet stay put as it turns into a dodge; `AnatomyTest.PASSES` holds them. Films: project files, `nova-personagem/anatomia/`.
Not run: FPS on a real card, sound by ear.
Audit: `audits/m1/2026-12-27-reeve-code-qa.md`; what was done about each finding is at its end. HeroReeve still extends `hero_gleaner.gd`,
and the shroud needs `hero_martyr.gd` and `hero_vigil.gd`: those three cannot be stripped yet.
Missing: FPS on his PC, a fairness verdict, the sound judged by ear, `/code-review` and the T2 audit before any merge.

Technical polish (2026-12-28, Keanu's brief): one rule moves every body (`ValeTerrain.travel`) and one decides who a blow reaches
(`ValeSim.struck`), so nobody passes stone; the camera (`vale_eye.gd`) steps in before a wall and its shake tires; bodies get a cold
edge at night (`ValeView.BODIES`); pause menu dials for flashes, impact frames and shake (`comfort.gd`). Audits, all in `game/tests/`:
`wall_audit`, `body_audit`, `overlap_audit` (what only the picture shows in stone), `eye_audit`, `crowd_audit` (1, 3, 5, 10 foes).
`--bench=file` measures frames a second (`bench.gd`). Known: the fork's points still sink into a wall for moments when he strikes
against it; the wolf's hands and head do when it rolls into one. Skill: `.claude/skills/walls-and-camera`.
His PC (2026-12-28, 1080p, V-Sync off): 355 to 438 FPS on average, slowest 1% above 156. Missing: a person playing it, T2 audit, code review.

Phases 4 and 5 of the 2026-12-28 brief (collisions, camera, light): the Yard (`src/vale/yard/`, `--yard[=station]`) holds 22 kinds of obstacle and
`tests/yard_audit.gd` throws every move, in both bodies and while changing, at each (3872 runs, 0 faults). F3 shows solids, F3 again blows, path and states.
White outlines on bodies were a hard emissive rim; edges now come from the lights behind a body. `tools/vale/contrast.py` measures who can be told
from what is behind him. Weakest point: the man by day indoors (74 to 76% of his outline parted by light, from 50 to 57%; 83 to 95% counting colour).

## Arts, combos and ultimates (branch `claude/project-thread-spz2j8`, 2026-12-27)
Keanu's eight-phase brief for skills, three paths and three ultimates. **Phase 1 (foundation) is built; phase 2 has its first six
arts playable but not judged by him.** Architecture and rules: ADR 0015. Code `game/src/vale/arts/`, data `game/data/vale/arts/`.
Man: Headsman's Reap (three grades), Guard Piercer, Iron Verdict. Wolf: Abyssal Fury (three blows), Beast's Charge, Earthbreaker.
**Rework, 2026-12-28 (Keanu's quality brief, phases 1 and 2):** all six redrawn: planted feet, held grips, distinct silhouettes, the wolf fights as an animal.
How and why: skill `combat-bodies`; measure with `game/tests/pose_audit.tscn`. His review of phases 1 to 5 comes before combos, the parry, the tree and ultimates.
Play: `godot --path game res://scenes/vale.tscn -- --arts=all` (keys 1, 2, 3; `--hour=night` for the wolf). Since 2026-12-29 a normal game learns them at a bell (ADR 0019).
Film: `res://scenes/arts_show.tscn -- --reel=/abs/reel.json --alone --near` (format in `arts_show.gd`). Tests: `--only=arts`; walls: `body_audit.gd`.
The old tree was replaced on 2026-12-29 (ADR 0019).

**2026-12-28, step 2 and the corrections he asked for first.** Guard and parry with the pole (Left Ctrl or mouse side button, 10 ticks = 167 ms, ADR 0016,
`src/vale/defence/`, `data/vale/rules.json player.guard`): built and audited, not shown to him yet; they wait for the anatomy work of the knights thread.
Corrections: bodies give way beside walls (`src/vale/heroes/body_room.gd`, suite `--only=room`), Charge lays its iron on its back by hand, Verdict stands up
from two planted feet and breaks posture (118 damage since ADR 0022, 120 posture, provisional), Earthbreaker no longer lights the night. How: skill `combat-bodies`.
Checked, with the feet on terrain merged in: 604 tests, `yard_audit` 4400 runs, `body_audit --every=3` 6204 runs, no fault; audit with answers in `audits/m1/2026-12-28-walls-and-fixes-code-qa.md`. Known: beside a wall the wolf can still show up to 0.3 m of a paw or jaw in stone for some ticks; a wolf that runs against a wall holds one foot up (gait).
Next: anatomy (other thread), then counters, combos (ADR 0017 to write), tree, new skills, three ultimates, interface.

**2026-12-29, skills, ultimates and the new tree** (ADR 0018, 0019). Damage follows the iron; 4 more Hunter, 4 Wolf and 6 Curse skills; three
ultimates (`src/vale/arts/ultimate_poses.gd`, rules in `data/vale/arts/`); the three paths on one page (`art_page.gd`, `tree_page.json`, marks in
`art_signs.gd`, moving picture in `art_mirror.gd`) in the place of the old tree. Try: `res://scenes/vale.tscn -- --page=last_sin --embers=500`,
`--tree=hunter|wolf|curse`, `--arts=all --charged`. Tests: `--only=ultimate,page,curse,wild,called,arts`; bots: `tests/vale_balance.gd -- --who=arts|reeve`.
Not judged by him yet: the 14 newer skills, the ultimates, the page. Not heard by anyone: their sounds. Never run: frame rate on his PC with them.
Ground (`ground_audit -- --act=newer [--art=id]`) and passages (`transition_audit -- --arts=id`) of the newer skills measured 2026-12-29: like the six he
approved. Known, in those too: on stairs and the steep ramp a foot of a wide stance can hang up to 0.16 m for 5 to 17 ticks; single ticks up to 3.5
times the passage limit (Last Sin struck as the wolf). The wolf's wheel now wounds only where a claw passes (1 of 23 hits in the air, before 7 of 37). Costs and numbers are by hand.
Audited and answered: `audits/m1/2026-12-29-paths-ultimates-code-qa.md`; `check_poc.py` passes (989 tests, all replays). Balance is open: in 12 minutes the
bot beat the region 2 times in 12 with the new paths and 5 in 8 with the old tree, whose percentages are gone. Numbers wait for him to play.

**2026-12-29, evening** (ADR 0022). Combos go from where one blow left him into the next (`data/vale/combos.json`, `keyed.gd take_up`). The Last Sin has four
ways on trial, `--sin=a|b|c|d`; the one in the game is unchanged until Keanu picks. Films: project files `arts/ultimo_pecado/`. Hunter's Requiem stops after the
third stroke and is signed on the stone; Soul Devourer hunts on one hand and is seen to feed (`morsels.gd`); damage of both unchanged
(`arts/requiem_e_devorador/`). 23 arts do more damage, provisional. Not done: sounds by ear, Windows, balance played by a person.

## Open decisions (need Keanu)
- The Last Sin: a, b, c or the combination d (asked 2026-12-29).
- "Perfect defence" in his combo list: use the perfect dodge he has, or add a parry.
- Fate of the tactical combat, party and gacha now that the direction is an open-world action RPG.
- Seris geometry: confirm the ChatGPT prompt named no existing game (ADR 0005 gate 3).
- Character technique (ADR 0007 option A/B/C) and rigging tool, after the M0 spikes.
- Combat variant, after M1 playtests.
- Real character art route (Art Lab): local open models (ComfyUI, needs install approval) and/or a paid illustrator.

## Metrics
First weekly entry due at end of M0 week 1 (`docs/production/metrics.md`).

## VAELORN, step 1 of the combat brief: camera, light, change of body (branch `claude/project-thread-py52qx`, 2026-12-28)
The game's title is VAELORN (window, pause); the region stays the Vale. The Windows build keeps the older builds' save folder:
make it with `python tools/vale/export_windows.py OUT`, which also sets that up; `tools/vale/windows/` goes beside the game.
Merged here: guard, walls, Earthbreaker (38ee330) and feet on terrain (b21d89a). New: stone opens round him, closer camera when few
fight him, light on bodies only, contact shadows, no change into the wolf without room, benchmark by parts.
Measured (cloud): `sight_audit` in the yard's gap, pictures with under a third of him showing: 33% before, 0% now; `yard_audit` 4400 runs,
`body_audit --every=3` 6204 runs, 0 faults; 611 tests. Audit: `audits/m1/2026-12-28-camera-light-change-code-qa.md` (its fixes not re-audited).
Open: limbs through the body (knights' thread, next merge), real frame rate on Keanu's PC, saves surviving the new name on a real Windows,
`diagnostico.ps1` never run, nobody has played it. Next here: enemies (step 8) with the attack categories of `src/vale/defence`.

After the measurement on Keanu's PC (82fdd9f, RTX 3060 Ti: fights 286 to 339 FPS on average, worst frame 12.2 ms), for step 9 of the
movement brief: ribbons, warning circles and shock rings are prepared while the place loads (`ValeView._warm`), because the first of
each compiled five pipelines in the middle of play, at the same three places where the PC stopped for 84 to 103 ms. Seen in the
engine's own counters with software drawing; not measured on the PC yet. A new effect with its own shader or vertex format needs its
speck there. The 3.2 s frame while loading remains. A life bar beside the camera no longer gets coordinates in the millions
("triangulation failed").

**Regression and films (2026-12-29, brief steps 9 and 10).** What was asked, its test and its result:
`audits/m1/2026-12-29-combat-regression.md`. Tool `tests/regress_audit.gd`: every art at every obstacle, against groups, and random keys. Fixed on
the way: some of the dead began inside walls (both lid bearers, in the seed the game uses), and the wolf's leap could catch
up 1.7 m in one tick behind a corner. Joint version 8653e5a, with the knights thread's impacts for shield and nails. Ten demo films, with and without effects
(`--plain`, or `"plain"` in a reel of `arts_show.tscn`): project files, `vale/filmes_combate/`. Not done: a person playing, frames on his PC.

**Enemies (2026-12-29, brief step 8).** `FoeMind` decides what they do between blows (ADR 0020, skill `enemy-combat-ai`): two blows never begin
or land together, those who wait circle and threaten, a parry, a broken guard, a Warden's fall and the change make them hesitate. New: the lid
bearer (shield) and the mourner (throws nails), in place of husks at the graves, keep and tower. Life, damage and blows of the others unchanged.
`--old-minds` plays the old way. Bot, 10 seeds: blows within 12 ticks of each other from up to 18% to 0%; more of them come from behind; life lost
about the same. Audit: `audits/m1/2026-12-29-foe-minds-code-qa.md`, pass with fixes, fixes not re-audited. Includes the arts thread's 677850a.
Nobody has played it; the look, names and numbers wait for Keanu.

**Joint version 01153ad (2026-12-29).** The movement version below plus option C, the newer arts, the ultimates, the page of the paths
(arts thread, ADR 0018, 0019) and the body fixes of 91833a6. Checked: 1013 tests; walls and yard 0 faults; crowds overlap 1.5% at most;
`blow_audit`, hits with over 15 cm of air: man light 14 to 0, heavy 24 to 1, Verdict 6 to 0, wolf light 18 to 2 (KI-013 closed). The page of
the paths took about 8 s of frames the first time it opened in the cloud, 1.4 s now that it is prepared while loading (`page_stop.tscn`).
The bot now fights against the tower's corners for longer, where the camera stands in stone that is not drawn (2.3% against 0.3%).
Not checked: ramps and stairs with the newer arts, Windows, a person playing.

**Joint version of the movement brief, steps 1 to 10 (8073cfe, 2026-12-29).** Holds the anatomy layer (51a9ea7), shared turns and the low
leap, the reworked blows, parry and combos (b6b580c). Not in it: the eight new arts, the Curse and `true_iron` as the rule (04ce99f). Also:
sounds are read while loading, an old turn is not kept through a change of body, `--bold` makes the bot parry, answer and use arts for films.
Independent audit: `audits/m1/2026-12-28-joint-movement-code-qa.md`, pass with fixes; the fixes are not re-audited. Against 82fdd9f:
buttons answer on the same tick and blows count on the same tick (Guard Piercer one later at 1.9 m); the most a standing foot slides in a tick
in a half turn: 115 to 21 mm at rest and walking, 115 to 43 running; `body_audit` 6204 runs and `yard_audit` 0 faults. `anatomy_audit` on both, 11 moves with their cuts (limb-ticks inside the body, worst depth):
man's chain 973 to 279 (20 to 19 cm), Reap 200 to 6 (15 to 9 cm), Verdict 144 to 14 (17 to 11 cm), wolf's chain 1058 to 252 (21 to 17 cm),
Earthbreaker 324 to 25 (21 to 7 cm). Worse than before: the man's pole grazes a thigh for one tick starting to run (9 cm, 0 before), and the
wolf's elbows shake more in chains (29 against 17). Open: KI-010 to KI-015,
Windows frame rate, nobody has played it.

Reproducible benchmark (`src/vale/bench.gd`, started by `tools/vale/windows/medir_fluidez.bat [paragens|1080|1440|jogo]`): native
1080p and 1440p, roads on the real map, 1, 5, 10 and 20 enemies, changes of body, with and without effects, every stop with its
cause, cases counted in ticks and a mark that shows two runs played the same. Cold runs use an empty folder of their own and shaders
with a new number in them, so that the driver has not seen them. In the cloud, over the same three minutes: without the preparation
15 pipelines in three stops on the road, with it none; a fourth, single one (`vale_hush`) was found and is prepared too. Whether the
stops are gone on Keanu's PC is not known until it runs there. The PowerShell script has not run on Windows yet.
