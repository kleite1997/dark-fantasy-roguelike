# Quality bar

What "good" means here, so that acceptance criteria need not be invented each time. Numbers live in the tests; this says which to use.

| Area | Good enough when | Show it with |
| --- | --- | --- |
| Rules | same end state twice; same rules at 30, 60 and 144 pictures a second | suites, replays in `check_poc.py` |
| Collisions | 0 faults: nobody passes or ends inside stone, camera included | `yard_audit`, `body_audit`, `wall_audit`, `eye_audit` |
| Feet and weight | feet planted as in the six approved skills | film; `ground_audit` and `pose_audit`, compared with the version before |
| Bodies | nothing passes through the trunk beyond the limits in `anatomy_test.gd` and `room_test.gd` | suites `anatomy`, `room`; film without effects, front, side and back |
| Passages | no limb jumps from one move to the next | `transition_audit`, film |
| Reach | no hit counted with the weapon in the air | `blow_audit` |
| Fights | always readable: who strikes next can be seen, even at night | film, `contrast.py` |
| Enemies | no two blows land together, no queue | `minds_audit`, film |
| Frame rate | on Keanu's PC: no stop he notices; that matters more than the average. No quality cut to raise it | `medir_fluidez.bat` |
| Story | agrees with the chronology and the laws; nothing PROPOSED used as canon | `red-team` |
| Feel, look, sound | **Keanu says so.** No measurement replaces this | film, build |

Most tools named `*_audit` only print. Those that fail by themselves: `yard_audit`, `body_audit`, `regress_audit`. `ground_audit` fails too, but
always: 33 of 102 rows on 2026-12-29, nearly all on slopes and stairs, one on flat ground (the man's light blow). So compare its rows with the version before instead of its exit code.

Rules for proving it:
- Never hide a fault with cloth, light, effects or the camera.
- An audit that only prints cannot hold a rule. What Keanu approved needs a check that **fails** when it breaks.
- Break the thing on purpose once: if the test stays green, the test is wrong.
- A film is evidence only with its commit and the flags it was made with.
