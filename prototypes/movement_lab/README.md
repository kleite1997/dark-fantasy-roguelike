# Movement lab

The proof of concept behind the VAELORN Technical Movement & Combat Research Bible (https://claude.ai/artifact/A9RPQJnu4cCNM2Zwg4qySZ).
Throwaway: the game never imports it. It runs against any checkout of the game without changing it. Results were taken on c9aa390
(branch `claude/project-thread-spz2j8`); it needs a game with `ArtsWolf` and `BodyRoom`, so this branch's own `game/` is too old for it.

    git worktree add ../guard c9aa390 && godot --headless --path ../guard/game --import
    ./all.sh ../guard/game /tmp/arms                    # arms: every move, today and trial
    ./run.sh ../guard/game trials_compare.gd            # turn, thrust, leap, ramp
    ./film.sh ../guard/game leap /tmp/films --bare      # walk turn heavy thrust parry leap ramp arms; --show draws the rods

| File | What it is |
| --- | --- |
| `drive.gd`, `trials.gd` | plays a move, a path or a slope on either body; the eight trials |
| `volumes.gd`, `anatomy_audit.gd` | the body as ovals; what is inside it, tick by tick |
| `arm_room.gd`, `arm_plan.gd` | collar, hands and elbows; the plan of a whole blow |
| `man_new.gd`, `wolf_new.gd` | the bodies on trial (arms, turns, soles, low leap) |
| `arms_compare.gd`, `trials_compare.gd`, `film.gd` | today beside the trial, in numbers and on film |

Known limits: steps are not solved (180 mm inside the edge); riposte, drive and abyssal_rise get deeper in part; plans cover single blows, and
chains fall back to correcting on the tick.
