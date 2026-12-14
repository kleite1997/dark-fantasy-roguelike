# 0009. Four drawn facings for asymmetric characters

- Status: accepted (Keanu, 2026-12-14, decision card)
- Context: Seris Vaun is asymmetric (Vigil in her right hand, bell pauldron on her right shoulder,
  lantern on her left hip, scar on her right cheek). The isometric board shows four diagonal
  facings. The rig and SpriteQuad mirror the left facings (`scale.x = -1`), which puts every
  asymmetric detail on the wrong side. Red-team audit `audits/m1/2026-12-14-seris-r2-audit-red-team.md`
  rated this critical for rig readiness.
- Options: (A) draw four facings; (B) draw two, mirror and swap asymmetric parts; (C) accept the mirror.
- Decision: (A). Each character gets art and rig parts for front-right, front-left, back-right
  and back-left 3/4 views. Mirroring is not used for characters whose design is asymmetric.
- Consequences: twice the art and rig data per character (cheap with the current generator,
  costly if hand-painted later). Rig data must be keyed per facing; `rig_puppet.gd` and
  `sprite_quad.gd` need a facing-to-asset map instead of `mirrored`. Symmetric enemies may still
  mirror. Revisit if art cost per character becomes the bottleneck.
