extends Node
## Owns simulation time so every combat variant uses the same switches.
## `sim_scale` slows or freezes the deterministic combat tick (0, 0.25 or 1.0: exact binary fractions, so
## replays stay bit-identical). It never touches Engine.time_scale. `tactical` is the M0 PoC pause.

signal tactical_changed(active: bool)
signal sim_scale_changed(scale: float)

var tactical: bool = false
var sim_scale: float = 1.0


func set_tactical(active: bool) -> void:
	if tactical == active:
		return
	tactical = active
	tactical_changed.emit(active)


func set_sim_scale(scale: float) -> void:
	if is_equal_approx(sim_scale, scale):
		return
	sim_scale = scale
	sim_scale_changed.emit(scale)
