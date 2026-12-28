---
name: behavioral-game-analysis
description: >
  Studies how movement and combat in another game behave, from the outside, and turns that into principles VAELORN can test. Use when
  asked how Elden Ring, Sekiro or another game does something, when a reference video is given, when a claim about another game needs
  a source, or before borrowing an idea. Keeps what was seen apart from what is guessed, and copies nothing. Not for making our own
  poses (`combat-bodies`) or measuring our own blows (`attack-timing-and-reach`).
---

# Looking at another game from the outside

We take the reason a thing works, never the thing. No poses, sequences, names, sounds, code, skeletons or files of another game. Never open or extract its files.

## Procedure

1. **Write the question first**, about one action: "how long from the first movement to contact in a heavy blow?" Not "why does it feel good?".
2. **Look for published work**: talks, papers, official documentation. Then player measurements. Open the page; a search result is not a source.
3. **Label every claim** with one of these words. A claim without one does not go into a document.

   | Label | Means |
   | --- | --- |
   | Measured | read off our own bodies by a script that can run again |
   | Published | paper, talk or official documentation; give the sample size |
   | Community | wiki, guide, player's spreadsheet; give the game version |
   | Seen | read off a recording by the procedure below; give the count and the spread |
   | Hypothesis | our explanation; say what would prove it wrong |

4. **If nobody has measured it, say so.** Never fill the hole with a likely number.
5. **Turn it into a principle** in one sentence with no name of a game in it. If it cannot be said without the game, it is a copy.
6. **Test it on our bodies** beside what we have: same camera, grid, tick, effects off. Decide what would count as failure before running it.

## Reading a recording

Keanu records their own play; we do not download footage of others to measure it. A fixed 60 frames a second, body side-on, tiled floor, input display visible, ten repeats.

- `ffmpeg -i in.mp4 -vf fps=60 out/%05d.png`, then step through the pictures.
- Note four frames: input shown, first movement, first contact, control returns. Report median and spread.
- One frame is 16.7 ms. Never claim finer. Ground speed comes from counting tiles, and is only as good as the guess of a tile's size: say so.
- Describe first ("the hips move two frames before the hands"), explain in another column.
- A slow-motion video on the web may be 30 frames, blended or edited. It can show order, not time.

## Example

Seen from outside: an enemy's blow in a slow game is readable. Community: one author's rule is about 340 ms to see and answer. Principle: *no blow lands on
the player sooner than they can see and answer it.* Test here: list first contact of every enemy blow in `game/data/`, flag what is under 340 ms.
It does not say what the game's code does, and we do not claim to know.

## Passes when

- every number has a label, and a link or a script;
- no sentence says how another game's code works without a published source;
- the principle names no game and describes no particular attack;
- there is a test in this repository which could fail.

Worked example with sources: the VAELORN Technical Movement & Combat Research Bible, https://claude.ai/artifact/A9RPQJnu4cCNM2Zwg4qySZ
