# Animation principles, for bodies moved by code

The poses and the "two bouncing balls" idea follow `keyframe-coach` (github.com/Guilherme-M-Mateus/keyframe-coach, MIT, (c) 2026 Guilherme Mateus,
commit 9d21312), reworded and turned into 60 ticks. Values without a source are starting points.

## The walk is four poses

Left foot lands at 0, right at 50; the second half mirrors the first, plus the character's own unevenness.

| Share of stride | Pose | What must be true |
| --- | --- | --- |
| 0, 50 | Contact | Legs furthest apart, heel first, front knee nearly straight, back heel already up, weight between the feet |
| 12, 62 | Down | Hips **lowest**, front knee bent, whole foot flat. This is where weight shows |
| 25, 75 | Passing | Standing leg nearly straight, hips over that foot, the other knee leads, its hip a little lower |
| 37, 87 | Up | Hips highest, standing heel lifting, the push. Then the fall into the next contact |

A heavy walk goes down later and stays longer; a light one passes through. In a run the low point is while a foot is down,
the high point in the air: contact, down, push, flight.

Shape it by these poses. Sines are fine for joining them, but one cosine for the height of the hips puts the lowest hips midway between two
steps, just before landing, and a body whose hips are lowest *before* it lands seems to have no weight. The probe prints the moment.

## What each principle means here

- **Timing**: ticks per stride. **Spacing**: how far a part goes each tick. The foot is fast through the middle of its swing
  and slow at both ends; the hips never stop.
- **From the hips outwards.** Pelvis, then ribs (2 to 4 ticks later), shoulder, elbow, hand, then weapon and cloth. Delay
  by asking for the parent's phase a little earlier, and make each delay its own number.
- **Overlap**: no two joints reach their ends on the same tick. If all parts share one `cos(a)`, it is a clockwork toy.
- **Arcs**: hand, knee and toe draw curves from the side and from above. A corner in the curve is a snap in the joint.
- **Slow in, slow out**: into a landing fast, out of it slow. Equal easing on both sides looks weightless.
- **Anticipation and follow-through**: before a start the hips sink; after a stop ribs, arms and cloth go on.
- **Secondary action** (ears, jaw, claws, breath) must not run at the rate of the steps, and goes in last.
- **Balance**: in the passing pose the hips are over the standing foot. Seen from the front that is the whole weight shift.
- **Unevenness** has a reason (a weapon on one side, an old wound), stays the same every stride, and is small: 1 to 3 ticks
  or a few degrees. Random noise reads as trembling.
- **Silhouette**: judge in plain black, with no weapon and no cloth. If two manners look alike, the bodies are alike.

## Four legs: two balls

Hips ride on the hind legs and chest on the front ones, each rising and falling by its own legs, with the spine joining
them. Walking, the two are a quarter of a stride apart. The tail and head answer a few ticks later. Fore legs catch, hind
legs push; the push has to show as the back opening.
