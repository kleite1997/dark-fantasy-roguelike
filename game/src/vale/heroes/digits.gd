class_name Digits
extends RefCounted
## What a hand that holds nothing does of itself. The wrist comes after the forearm and the fingers after the wrist, each on
## a spring of its own, so they never move as one; and once in a while a finger or two draws in. The bodies ask for what is
## in `wrist` and `curl` and lay it over their own pose. All of it is driven by how the hand is moved: a still hand is still.

const SOFT: float = 0.0030            # metres a tick, a tick: beyond this more shaking does not bend it much more
const WRIST: Vector2 = Vector2(0.050, 0.27)     # stiffness and damping
const STIFF: PackedFloat32Array = [0.085, 0.064, 0.052, 0.045, 0.100]    # first finger to last, and the thumb
const GIVES: PackedFloat32Array = [0.75, 1.0, 1.15, 1.30, 0.45]

var wrist: Vector2                    # radians: about the hand's x (bent back, +) and about its z
var curl: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 0.0]   # radians more than the pose has, finger by finger
var _turns: Vector2                   # how fast the wrist goes
var _speed: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 0.0]
var _pull: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 0.0]  # a contraction, fading
var _at: Vector3
var _went: Vector3
var _ticks: int = 0
var _wait: int = 90
var _dice := RandomNumberGenerator.new()


func _init(number: int) -> void:
	_dice.seed = 40 + number


## `hand`: as the arm carries it, `about`: where the body is, so that going somewhere is not shaking. `restless`: radians a
## finger draws in by itself, 0 for none.
func tick(hand: Transform3D, about: Vector3, restless: float = 0.0) -> void:
	var at := hand.origin - about
	var goes := at - _at if _ticks > 0 else Vector3.ZERO
	var shaken := hand.basis.orthonormalized().inverse() * (goes - _went) if _ticks > 1 else Vector3.ZERO
	_at = at
	_went = goes
	_ticks += 1
	shaken /= 1.0 + shaken.length() / SOFT
	_turns += Vector2(shaken.z, -shaken.x) * 7.0 - wrist * WRIST.x - _turns * WRIST.y
	wrist = (wrist + _turns).clampf(-0.42, 0.42)
	_wait -= 1
	if _wait <= 0:
		_wait = _dice.randi_range(70, 260)
		var first := _dice.randi_range(0, 3)
		_pull[first] = _dice.randf_range(0.6, 1.0)
		_pull[mini(first + 1, 3)] = _dice.randf_range(0.2, 0.6)
	for i: int in 5:
		_pull[i] *= 0.955
		_speed[i] += -(shaken.z + absf(shaken.x) * 0.5) * 9.0 * GIVES[i] * STIFF[i] / 0.06 - (curl[i] - _pull[i] * restless) * STIFF[i] - _speed[i] * 0.33
		curl[i] = clampf(curl[i] + _speed[i], -0.50, 0.50)


## The wrist's own turn, for what is left of it when `k` of the hand is taken by something it holds.
func bent(k: float = 0.0, more: float = 1.0) -> Basis:
	var by := (wrist * more).limit_length(0.62) * (1.0 - k)
	return Basis(Vector3.RIGHT, by.x) * Basis(Vector3.BACK, by.y)
