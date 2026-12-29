# Audit: narrative bible (T2)

- **Target:** `docs/narrative/` (README, timeline, story, endings, prologue, gameplay-links, `canon/*`), 15 files read in full
- **Author of the work:** another Claude session, 2026-12-29
- **Reviewer:** red-team
- **Lenses:** narrative; design and experience for the prologue and endings
- **Checked against:** `Cronologia_The_Last_Rite.csv` (C01-C27, E01-E27, cell by cell); Keanu's decisions of 2026-12-29, as paraphrased in the audit brief; `.claude/rules/narrative.md`; `VISION.md`, `PILLARS.md` (keyword search only)
- **Not checked:** IN GAME claims. The build branch could not be opened with the tools available, so `rules.json` and `game/src/vale` were not read. F07 uses the numbers the bible itself quotes. The Portuguese Claude Doc linked in README was not compared.

**Verdict: pass with fixes.** 0 critical, 13 high, 11 medium, 5 low. All findings open. The high ones should be fixed before anyone builds the prologue or writes D1.

Paths are relative to `docs/narrative/`.

## High

| # | File and passage | Problem | Smallest fix |
| --- | --- | --- | --- |
| F01 | `endings.md` "If Aurel does not want to share, he says so. The Wolf is told, and the rite is his if he wants it. Neither may be made to stay." / "How the Wolf's answer is decided... chosen by what he was offered on the last evening" | If Aurel refuses and the Wolf does not want unbinding, the Wolf has no third option: the network closes and he ends. That is forced. And when both agree to talk, his answer is picked by the player's object, so it is not his answer. Breaks the approved agency of both | State what happens to a Wolf who refuses the rite and is refused sharing (for example, he keeps his watch on what is left of the reserve until it runs out). Decide his answer from what he has shown across the game, not from the object offered |
| F02 | `canon/laws.md` "Every **intact** Vestige is proof of somebody. The rite can therefore be said for anyone." against `canon/enemies.md` Husk: "The Vestige was not intact" | By the bible's own words, Husks cannot be unbound. They are exactly the unrecorded and forgotten. Breaks the approved decision that they are not less deserving | "Every Vestige, whole or broken, is proof of somebody." |
| F03 | `canon/laws.md` line 3 "APPROVED (L1 to L4 and their clauses)", with README "A paragraph or table with no mark of its own takes the mark of its heading or lead sentence" | Unmarked inventions become APPROVED: "L4's losses grow with the size of the network"; the table "Two different things can be taken" (a skill, a face, the way home; years never returnable); "What nobody may answer in the game". Similar: README "Rules of the telling (APPROVED)" includes "What each body perceives is partial. The game does not say which reading is right"; `timeline.md` marks "stages of the story, not calendar days" APPROVED, when the decision was only that cycles must not contradict D0-D6 | Mark each of these PROPOSED, or have Keanu confirm them one by one |
| F04 | `canon/aurel.md` table: "Was not told: the false statement (C16), the real debits (C21), the fragments in the Wolf (C17, C24)", marked CANON | C17 says the donors gave no informed authorisation. It does not say Aurel was not told. The next row says he was handed a confidential annex and did not ask for it to be read, so he was told there was something. This softens an approved guilt under a CANON mark | CANON only for C16. Move the fragments to "Avoids": he knew an annex existed and chose not to ask |
| F05 | `canon/aurel.md` "Believes: a little from many"; `canon/iria.md` "I know what it is made of. Somebody would be made to pay for me who has not been asked", "In 260 PB people read the audit, agreed with it and went on" | He signed a warrant that aged one shelter, carries a paper saying who pays, and lived with the author of a public audit. He cannot still believe the pastoral version, and the public has already read the opposite. C21 stops being a discovery | Say what he believes: Sarn was the exception and ordinary levies are spread thin. Limit the 260 PB audit to unaudited losses and missing accounts, not to who pays |
| F06 | `canon/laws.md` "standing debit... authorised with the protocol of 269 PB and paid by a district", "The debt was fixed the day Aurel signed" | Did he read what he signed? If so, he knew his survival costs others, against the approved progressive learning. If not, it is a second unread document and nobody says so. Also, unlimited returns from a fixed levy look like free duration, which L1 and L4 forbid | State that the debit's source was in the annex he did not ask to read, and that the protocol said only "maintained by the network". Add one line: the levy keeps the bond open all the time, sized for the worst case, so a return draws on what is already paid |
| F07 | `prologue.md` "From start to bell, 12 to 18 minutes" against "170 of a 300 second day"; "the prologue should start the change from the door, not from the clock" | On its own numbers the prologue lasts 2.4 to 3.6 full days, but its beats need one dusk, one night and one dawn. The clock would change Aurel on the road and bring dawn mid-fight. "The change started by a place" does not solve this and the build list omits it | Add to the build list: the clock is held at late day until the door, and at night until the defence ends. Say how this respects the forced nightfall |
| F08 | `prologue.md` "The first understanding, which it breaks: 'I am a hunter with a beast inside'"; beats 5 and 6 | Nothing before beat 5 tells the player there is a beast. Vester salutes in the very next beat. The expectation is never built, so the revelation overturns nothing. This is the owner's stated priority | Plant it in beats 1 to 3 (Aurel ties his weapon hand or looks for a door that locks from outside as light fails) and let the player be the Wolf, feared or alone, for a short stretch before the salute |
| F09 | `prologue.md` "The Wolf... is a post... because the Vigil was drawn up from the same prolonged service", "Somebody designed him"; "D5 keeps its weight", "The debits stay for C21" | (a) If the player gets this, D5's origin of the Wolf is partly spent; if not, half of "the revelation" exists only in the author's note, since Vester says nothing that conveys it. (b) "WHEN IT IS TAKEN, I STOP", plus "the bell is refusing", plus the readable warrant, tell a player in D0 that duration is being taken. The compatibility claim is too strong | D0 should land only this: a guard greets the Wolf as a colleague. Keep the design link for D5. Say honestly that D0 reveals *that* it is taken, and the Bridge *from whom and how much* |
| F10 | `canon/iria.md` "past a certain load it stops answering the network" against the inscription "WHEN IT IS TAKEN, I STOP"; recast "between 260 and 264 PB" | Two triggers, load and consent. Levies have been taken without consent since 97 PB (C09), so by its inscription this bell would never have worked. `prologue.md` relies on the consent reading | Choose load as the mechanism and make the inscription her intention, for example "WHEN THEY TAKE MORE THAN I CAN CARRY, I STOP" |
| F11 | `canon/people.md` "He needs someone able to read Iria's bell, and Aurel is the only one left"; `canon/iria.md` "answers only whoever reads its inscription aloud", "Aurel saw her cut the letters" | The text is two plain lines, so anyone literate can read it, including Vester, who has been there 123 years. Vester must also have met Iria in 260-264 and never says so. Aurel saw it cut, so it is no discovery, and he should already know Vester or the bell. Nor is it said what Oren gains, or what "record of anomalies" (C20) is: nobody finds it, and nothing says why Aurel goes to the Bridge instead of reporting back | One paragraph: the record is the bell's own log, kept in founder's marks only Iria's circle reads; Oren wants the load at which it cut out. She cut the letters at the foundry. Vester remembers "the woman who changed the bell". The log names the Bridge, which gives D1 its motive |
| F12 | Whole folder. Only `canon/aurel.md` "When Sarn's node failed" and `canon/custody.md` "It was the city or the shelter" | The central act has no account: what the crisis was, who would have died, who was in the shelter, who was in the ward and why isolating it mattered, what Iria was ill with, whether the diversion worked. "He believed he was avoiding a larger tragedy" cannot be judged by the player, and D4, Requiem and three endings depend on it | Add half a page, "Sarn, 268 PB", to `canon/aurel.md` or a new canon file, PROPOSED, in order of events, with the alternative he rejected |
| F13 | `canon/laws.md` "Who rises again: only what is bound to the node" and `gameplay-links.md` "Enemies back after a rest: remnants bound to that node", against `canon/enemies.md`: Crown of Candles "Alive"; Coffin-lid bearer, a living donor buried; Gravestone bearer, an experiment victim; Cur, unknown | `laws.md` lists only Wardens and the Sexton as not rising. If the rest do, a living priest and living victims return after every rest, against irreversible death and against the table's own "remnants" | Either they do not rise, or they are explained separately (another priest of the same rite; the lid bearer is bound to the node by his closed account). Check the build first |

## Medium

| # | File and passage | Problem | Smallest fix |
| --- | --- | --- | --- |
| F14 | `endings.md` "Who was asked: everyone who can still answer. Not all of them agree"; "Those who can answer are asked" | What does a "no" change? The network closes and they die anyway. The question the endings turn on becomes ceremony | Define it: whoever says no keeps a share of the reserve until it runs out, is not given the rite, and shortens it for others |
| F15 | `endings.md` "One remaining duration", "Aurel's remaining duration"; IV closes the Mother Bell | After dying and returning on the network, does Aurel have duration of his own? L3 needs a binding system and L4 a transfer, and in IV both are gone. II calls the same act "unsure that it works", IV offers it as settled | One line in `laws.md`: the debit holds the bond, Aurel's own years were never replaced, and one body needs no transfer. Then drop "L4 costs something even here" or say why it does |
| F16 | `gameplay-links.md` Soul Devourer "consumes duration" | A player will ask why the Wolf cannot live on what he devours instead of on donors or on Aurel | State the limit: devoured duration is lost almost entirely (L4) and lasts moments |
| F17 | `canon/laws.md` "Resting takes nothing new from anyone" against "the reserves have to be refilled for ever (C19)" | Resting drains the reserve and the reserve is refilled from people. The distinction approved by Keanu holds only at the moment of rest. Also, the chapel bell has stopped answering the network: what does the player rest on there, and what keeps Vester going? | Say that Aurel's use is covered by the standing debit already counted, and that a cut-off bell runs on what is stored in it and will run out |
| F18 | `canon/aurel.md` "Was not told: the false statement"; `canon/people.md` Mara "decided for Aurel that he could not bear the truth" | The false statement was public for eight years and he was the signatory. How did he not notice his order missing? And which truth did she spare him, since he knows the order? "He tells what he signed himself, early" would also expose the lie long before D4-D5 | Say what he assumed (that the Order sealed his name while an inquiry sat, and he did not ask) and name what Mara hid: the list of donors and their ages |
| F19 | `endings.md` "public admission... made before he knows whether it helps" against "panels show, before the choice, what is ready and what is missing" | If Nadir lists the admission, the player knows it helps. If not, the player loses IV without knowing why. It also adds a gate to the true ending beyond the approved ones | Make the admission happen in Sarn (D4) as a visible event; in Nadir show only its result, who came |
| F20 | `story.md` "Aurel has lived with the Wolf for seven years" against `canon/wolf.md` "It starts as an accident on the first morning", and Aurel "waking standing" as news in `prologue.md` | For seven years neither left the other anything, then it happens on the first morning of play | One line: until D0 he locked himself in at night, so the Wolf never had a door to use |
| F21 | `story.md` D3, "Vester calls it by its old name in D0" | `prologue.md` has no such line. The preparation claimed does not exist | Add the line to beat 8, or remove the claim |
| F22 | `canon/people.md` Dália: courier, "the only person who saw both sides", witness to Iria's refusal, holder of the list, sister of a dependent | One person carries every proof of D4: a coincidence. In `story.md` "two independent proofs" of the refusal are a paper she signed and her own word, so they are not independent | Give one role to someone else, for example a field nurse who copied the audit witnesses the refusal |
| F23 | `PILLARS.md` 5, "Death changes the world... marks on later runs"; `VISION.md`, summoning system; `BACKLOG.md`, Seris Vaun | The bible says no consequence is tied to the number of deaths, and never mentions summoning, runs or Seris. Not the bible's error where Keanu decided it, but two sources of truth now disagree | Ask Keanu. A pillar change is T3 and needs an ADR. Add an OPEN line on summoning to `gameplay-links.md` |
| F24 | `timeline.md` E18 "inscriptions, accounts, correspondence" | "Inscrições" here most likely means enrolments, next to civil records and as in C10 "é inscrito" (translated "is entered"). "Inscriptions" suggests carved text, confusable with the bell of C20 | "enrolments" |

## Low

| # | File and passage | Problem | Fix |
| --- | --- | --- | --- |
| F25 | `timeline.md` C06 "a healer" | The original is a woman, "uma curadora". C26 "registers" is "registos", records, as in the other rows | "a woman healer"; "records" |
| F26 | `timeline.md` "The Portuguese original wins" against README "`timeline.md` wins" | Two orders of authority, and the original CSV is not in the repository | Commit the CSV and put it first in README |
| F27 | `canon/enemies.md` Cur: in a mosaic nine centuries old, "They lower their heads to the Wolf" | Reads as destiny, close to the banned prophecy and to "Aurel is not chosen" | Keep the mosaic or the bow, not both |
| F28 | `canon/enemies.md` Sexton: "He believes that he is waking them", then "he rang them so that the buried would not be alone" | Two motives in one paragraph | Keep one |
| F29 | `canon/custody.md` consent table | Skips C17, where consent was also bypassed: the step that made the Wolf | Add the row |

## Timeline, row by row

All 27 rows and all proofs are present. Dates, order and derived ages are correct. No omission, and no change of meaning beyond F24 and F25. "Shore" for "Margem" is the writer's choice, declared PROPOSED in the README glossary but shown inside a CANON table.

## What held up

- Iria: written refusal from D0, no late reveal, no fragment of her in the Wolf, no resurrection. Her aims are her own.
- Aurel knew about the missing consent, and nothing removes it apart from F04 and F06.
- No hidden counter; loss of what he carried is kept.
- Endings I to III have real cost and match the decisions. Geography matches.
- The proposed PB meaning, Toma, the physical Bridge and "duration is not a cure" do not contradict the chronology.

## Second pass

2026-12-29, red-team, after the author's fixes. All 17 files of `docs/narrative/` read in full, including `timeline.source.csv` and the new `canon/sarn.md`.
Not checked: IN GAME claims. The Vale scripts and `rules.json` are not in this checkout, so the author's own check is taken as reported. The Portuguese Claude Doc was not compared.

**Verdict: pass with fixes.** Of the 29 findings, 23 are closed, 5 partly closed, 1 open (F23, waiting for the owner). 12 new: 0 critical, 1 high, 8 medium, 3 low.
Fix F30 before the prologue is built, and settle F31, F32, F36 and F40 with it, since they touch the same scenes.

### Status of F01 to F29

| # | Status | Reason |
| --- | --- | --- |
| F01 | Closed | The Wolf answers from his own ties, and a third way exists when he is refused sharing. See F33 and F34 for what the new rule breaks |
| F02 | Closed | "Whole or broken", and a Husk is named |
| F03 | Closed | Inventions in `laws.md` now marked PROPOSED. The other two were approved by the owner |
| F04 | Closed | The annex moved to "Avoids", marked PROPOSED |
| F05 | Closed | Sarn is the exception in his mind; the audit could not show which people pay |
| F06 | Closed | Protocol and annex separated, and the levy is sized for the worst case |
| F07 | Closed | The clock is held and released, and it is in the build list. See F40 |
| F08 | Closed | Oren's order, the shackle marks, "stand away from me", then the Wolf alone |
| F09 | Closed | The design link is for writers only; D0 and Bridge are separated |
| F10 | Closed | Load is the only trigger, and the inscription agrees. See F31 |
| F11 | Partly closed | The record, Oren's need and Vester's memory now exist. Aurel's history with the bell still contradicts the prologue (F30), and the ring cannot say what D1 needs (F32) |
| F12 | Closed | `canon/sarn.md` gives the crisis, the people, the alternative and the result. See F37 |
| F13 | Closed | Living enemies are others, drawn by the toll. See F39 |
| F14 | Closed | A "no" keeps the anchor and costs those still waiting |
| F15 | Partly closed | Aurel's own years are defined and the bond needs no network. "L4 costs something even here" is still unexplained: one body has no transfer |
| F16 | Closed | Stated in `wolf.md` and `gameplay-links.md` |
| F17 | Closed | Stored reserve, no new levy, Vester on his own entry. See F36 for dying there |
| F18 | Partly closed | His assumption and what Mara hid are now clear. Still open: "He tells what he signed himself, early". The first listener who answers "what order?" ends his belief before D4 to D5, and no file says what happens then |
| F19 | Partly closed | The admission comes before the panels, so it is not bought. But the player learns that it mattered only when it is too late to make it, against "Nobody loses an ending without knowing why". It has no fixed scene |
| F20 | Closed | The locked cell. See F35 |
| F21 | Closed | The line is in beat 8 |
| F22 | Partly closed | The ward's register is now an independent proof. Dália is still courier, only witness, holder of the list and sister of a dependent |
| F23 | Open | Left for the owner. The OPEN line on summoning in `gameplay-links.md` has not been added either |
| F24 | Closed | "enrolments" |
| F25 | Closed | Both words corrected |
| F26 | Closed | The CSV is in the folder and first in the order |
| F27 | Closed | Mosaic and bow both removed |
| F28 | Closed | One motive |
| F29 | Closed | The C17 row is there |

### New findings

| # | Severity | File and passage | Problem | Smallest fix |
| --- | --- | --- | --- | --- |
| F30 | High | `canon/iria.md` "Only she and Aurel, who held the lamp while she cut it" against `prologue.md` beat 9, Vester: "She swept up her own filings", and beats 3 and 4, "The chapel should be empty", Aurel refused as a stranger | Filings swept in front of Vester mean she cut the metal in the chapel. If Aurel held the lamp there, he has met Vester, who has been there since 153 PB. The first encounter of the game then makes no sense | She cut the ring at the foundry, with Aurel. She came alone to hang and file the bell, and Vester saw only that |
| F31 | Medium | `canon/iria.md` "It answers whoever strikes it by hand" against C20, "the bell answers to an inscription Aurel can recognise" | The inscription no longer does anything: Vester could have struck the bell at any time. The heading claims CANON for the answer while dropping its cause | The inscription tells whoever knows her hand where or how to strike. A plain blow gets nothing |
| F32 | Medium | `canon/iria.md`, the ring "wears a mark for each day's load"; `prologue.md` beat 9 and `story.md` "its own record says the load comes down the line from the Bridge" | A wear mark can give an amount per day. It cannot give a direction. The motive for D1 rests on information the object cannot hold | Iria cut the name of the line that feeds the bell beside the ring, or Vester says which line the bell hangs on |
| F33 | Medium | `endings.md` "If someone he has taken to sitting beside is still there (Vester, a Warden who was stood down, the remnant of the shelter), he wants to stay" | All three examples live on the network. In II and IV they end with it, so he stays for people who are about to go. In the true ending his reason is empty | Add at least one tie to someone who does not depend on an anchor (a survivor of the shelter, a child, Toma), or say that he stays to sit with them until they go |
| F34 | Low | `endings.md` "The Wolf wants to go...: the rite is said" against II, "without the rite" | The general rule cannot apply in II, where there is no rite and no time | "In III and IV" at the head of the rule, and one line for II |
| F35 | Medium | `canon/aurel.md` "a locked cell at dusk, opened only when the Vigil was wanted" against `canon/wolf.md` "a locked cell every dusk, so it could not happen before" and `aurel.md` "everything between the two of them begins on D0" | If the cell was opened for work, the Wolf had nights outside, and others have met him on duty. If it never was, a guard made to stand watch stood none for seven years, and `custody.md` "one guard where many had died" is unexplained | Say that he was let out under escort, to fight, and shackled again before dawn: he had nights but never a free one. Correct "every dusk" |
| F36 | Medium | `canon/laws.md` "the Vigil binds him again at the last bell where he rested", paid by the standing debit, against "The chapel's bell no longer answers the network" | The debit arrives through the network. If the player rests at the chapel and dies, nothing can bring him back there. This is a normal case in play from D0 on | One line: the bond is Aurel's own and the levy reaches him, not the bell. The bell only marks the place |
| F37 | Medium | `canon/sarn.md` "It does not know that it was saved, by whom, or out of whom" against "The first person who thanks him is the worst moment of the story" | Nobody in Sarn has anything to thank him for. The scene called the worst of the story has no cause | Name the person and how they know: for example a nurse of the infirmaries who saw the node recover and saw a Reeve sign |
| F38 | Medium | `endings.md` "If it was not, III and IV remain possible in name only" against the table, where III does not list the admission | III gains a hidden condition that the table omits | Limit the sentence to IV, or list the admission under III |
| F39 | Low | `canon/laws.md` "Husks, gravestone bearers and Curs are bound to the node" against `canon/enemies.md`: the gravestone bearer is anchored to his own stone, the Cur's origin "stays open"; `gameplay-links.md` "Remnants bound to that node" | An answer is given for the Cur, which must have none. The gravestone bearer has two anchors. The systems row still ignores the living ones | Curs: "come back, and nobody knows why". Gravestone bearer: the stone holds him, the toll wakes him. Update the row |
| F40 | Medium | `prologue.md` "the prologue holds the clock... night until the nave is won" | Nothing says what happens if the player dies or rests while the clock is held. The last bell is Pilgrim's Rest. Dying in the first great fight could replay the road, the refusal and the salute | State the return point and hour for beats 5 to 7. Smallest: after the salute, a death returns to the door, at night, and Vester does not repeat himself. Add it to the build list |
| F41 | Low | `canon/iria.md` "it exists in three hands, one of them the ward's" | The paper and the notebook are both in her hand. That is two hands, plus a witness | "In three places and two hands" |

### Checked and sound

- The standing debit: no count, no name per death, and consistent between `laws.md`, `gameplay-links.md` and the endings, apart from F36.
- Aurel believing that everyone knows does not contradict C16, and it gives Mara's betrayal a clear shape. Only F18 remains.
- `canon/sarn.md` keeps Aurel's guilt whole and marks its inventions PROPOSED.
- `timeline.md` still matches the CSV in all 27 rows.

## Author's answers to the second pass (not re-checked by the reviewer)

F11, F15, F18, F19, F30 to F41: text changed in `docs/narrative/`. F22: partly, Dália still carries much of D4 on purpose; the shelter's survivor and
Mara's copies now stand beside her. F23: open, listed in `gameplay-links.md` and `STATE.md` for Keanu.
