extends Node
## Owns tactical pause so every combat variant uses the same switch.

signal tactical_changed(active: bool)

var tactical: bool = false


func set_tactical(active: bool) -> void:
	if tactical == active:
		return
	tactical = active
	tactical_changed.emit(active)
