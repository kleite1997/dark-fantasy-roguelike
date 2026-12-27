class_name Comfort
extends RefCounted
## How much of what is hard on the eyes a player wants, 0 (none) to 1 (as made). Read by whoever draws; the settings write it.

static var flashes: float = 0.0 if Args.has("no-flash") else 1.0   # sudden light: struck foes going pale, bright cores
static var impact: float = 0.0 if Args.has("no-flash") else 1.0    # impact frames: ink, lines, bending
static var shake: float = 1.0                                       # the camera
