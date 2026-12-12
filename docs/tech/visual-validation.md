# Visual validation pipeline

Goal: Claude and Keanu can see, reproduce and compare what the game does, without "trust me, it works".

1. **Deterministic simulation.** Gameplay runs on a fixed 60 Hz physics tick. All randomness goes through one
   seeded RNG service. No gameplay logic depends on render frame rate.
2. **Input recording and replay.** A recorder stores, per physics frame, the input actions pressed, plus seed,
   build commit and starting scene, in `*.replay.json`. A replayer feeds them back. Every bug report and
   playtest gets a replay file.
3. **Capture.** Replays can run with Godot's Movie Maker mode (`--write-movie`) for video at a fixed frame
   rate, and save PNG screenshots at tagged frames. Claude reviews the PNGs directly (readability, framing,
   contrast) and compares them with approved "golden" screenshots to catch regressions.
4. **Where it runs.** On Keanu's PC with a real GPU (local Claude Code or Remote Control). In the cloud, try
   Xvfb + Mesa software rendering with the Compatibility renderer. **Unverified:** spike in M0.
5. **Debug overlay** (toggle keys): hitboxes/hurtboxes, current state of each state machine, frame data
   (startup/active/recovery), seed, FPS and frame time.
6. **Telemetry log** (JSON lines, local only): deaths and cause, damage sources, time per room. Feeds PLAYTESTS.md.
