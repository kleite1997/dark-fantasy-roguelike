class_name Vester
extends ValeSim.Dead
## Vester, who keeps the Hollow Chapel: where he is and what he is doing. He is one of the Vale's bodies so that weapons meet him, but
## nothing moves him, wounds him or makes him strike. What the poses look like is VesterRig's and VesterPoses'.

const PACE: float = 1.18 / 60.0        # metres a tick: old knees
const COVERS: int = 46                 # ticks his spear stays up after a blow

var pose: String = "sit"
var pose_t: int = 0
var then: String = "stand"             # what he does when the pose has run out, or when he arrives
var way: Array[Vector3] = []           # where he still has to go
var walked: float = 0.0                # metres
var spot: Vector3                      # his place: nothing but himself changes it
var was: Vector3
var turn_to: Vector2 = Vector2.ZERO    # where he wants to face; zero: he leaves it as it is
var eyes: Vector3 = Vector3.INF        # what he looks at; INF: nothing
var guard: int = 0                     # ticks his spear is still before him
var from: float = 0.0                  # the side the blow came from, -1 to 1
var struck: int = 0                    # how many he has turned aside
var struck_t: int = -99
var holds: Dictionary = {"broom": true, "candle": false, "book": false}
var away: bool = false                 # behind the door: nobody sees or meets him


func set_at(at: Vector3, look: Vector2) -> void:
	spot = at
	was = at
	pos = at
	prev = at
	face = look
	turn_to = Vector2.ZERO
	way.clear()


func take(p_pose: String, p_then: String = "") -> void:
	pose = p_pose
	pose_t = 0
	then = p_then


func go(to: Array[Vector3], p_then: String = "stand") -> void:
	way.assign(to)
	take("walk", p_then)


func going() -> bool:
	return not way.is_empty()


## True once a pose that ends has ended, or he has arrived.
func done() -> bool:
	return way.is_empty() and (not VesterPoses.LAST.has(pose) or pose_t >= int(VesterPoses.LAST[pose]))


func meet(at: Vector3) -> void:
	var d := at - spot
	from = clampf(Vector2(-face.y, face.x).dot(Vector2(d.x, d.z).normalized()), -1.0, 1.0)
	guard = COVERS


func tick(land: ValeTerrain) -> void:
	was = spot
	pose_t += 1
	guard = maxi(0, guard - 1)
	if not way.is_empty():
		var d := way[0] - spot
		d.y = 0.0
		if d.length() <= PACE * 1.5:
			way.pop_front()
			if way.is_empty():
				take(then if then != "" else "stand")
		else:
			var ahead := d.normalized()
			face = face.slerp(Vector2(ahead.x, ahead.z), 0.07).normalized() if face.dot(Vector2(ahead.x, ahead.z)) > -0.98 else face.rotated(0.08)
			var speed := PACE * clampf(face.dot(Vector2(ahead.x, ahead.z)), 0.15, 1.0) * smoothstep(0.0, 24.0, pose_t + 6.0)
			spot += ahead * minf(speed, d.length())
			walked += speed
	elif VesterPoses.LAST.has(pose) and pose_t >= int(VesterPoses.LAST[pose]) and then != "":
		take(then)
	elif turn_to != Vector2.ZERO and pose in ["stand", "keep"]:
		var off := face.angle_to(turn_to)
		if absf(off) > 0.03:
			var by := clampf(off * 0.05, -0.022, 0.022)
			face = face.rotated(by).normalized()
			walked += absf(by) * 0.7
	var ground := land.floor_at(spot, spot.y + 0.5, 0.7)
	spot.y = move_toward(spot.y, ground, 0.022)
	hold_still()


## Whatever the world did to him this tick, he is where he was.
func hold_still() -> void:
	prev = was
	pos = spot if not away else Vector3(spot.x, -200.0, spot.z)
	if away:
		prev = pos
	hp = max_hp
	poise = max_poise
	push = Vector3.ZERO
	state = "idle"
	windup = 0
	flash = 0
	lean = 0.0
