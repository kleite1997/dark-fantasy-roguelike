# 0003 — Character art: high-end anime illustration, original IP

- Status: proposed (direction accepted by Keanu 2026-12-12; animation method pending his choice)

## Decision
Characters use high-quality anime illustration in the family of premium gacha RPGs (Keanu's
reference: Epic Seven), fused with the game's dark fantasy tone. Characters, designs, palettes and UI
are original; the reference informs quality bar and genre conventions only, never specific looks.

## Animation method (recommended, pending)
Hybrid:
- Gameplay characters and enemies: illustrated parts animated with skeletal/mesh deformation
  (Spine Professional, USD 379 per person, or Godot's free Skeleton2D/Polygon2D; to evaluate in Phase 1).
- Hand-drawn frame-by-frame only where the player looks longest: ultimates/skill cut-ins, summon reveals,
  boss introductions.

## Why
Epic Seven animates with hand-drawn cel animation in a custom tool (Smilegate, "YUNA Engine", 2018),
the most expensive method per character. In an action roguelike, characters are small on screen during
play; the illustration quality pays off most in summons, character screens and cut-ins.

## Open questions
- Spine vs Godot native rigging: licence terms of the Spine runtime, Godot 4.7 runtime support, pipeline cost.
- Who produces illustrations (Keanu, commissioned artist, or AI-assisted exploration only).
- How anime proportions coexist with the "readability beats darkness" rule in combat.
