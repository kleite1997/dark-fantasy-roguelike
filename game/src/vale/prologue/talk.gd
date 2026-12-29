class_name Talk
extends RefCounted
## What is being said, line by line, with the silences between, and the questions that can be answered. The words are in
## data/vale/prologue.json. It runs on the ticks of the game, so a replay hears the same.

const SHOWS: float = 64.0         # ticks a line stays at least, and more for each letter of it
const LETTER: float = 2.7

var words: Dictionary
var asks: Dictionary
var line: Dictionary = {}         # what is being said now: {by, say, ...}
var age: int = 0                  # how long it has been there
var stays: int = 0                # and how long it will
var said: Dictionary = {}         # talks that have been begun
var ask: String = ""              # the question that is open
var left: Array[int] = []         # which of its answers can still be given
var ask_t: int = 0
var _next: Array[Dictionary] = []
var _wait: int = 0


func _init(all: Dictionary) -> void:
	words = all["talk"]
	asks = all["asks"]


func play(id: String) -> void:
	said[id] = true
	for one: Dictionary in words[id]:
		_next.append(one)
	if line.is_empty() and _next.size() == (words[id] as Array).size():
		_wait = int(_next[0]["wait"])


func once(id: String) -> bool:
	if said.has(id):
		return false
	play(id)
	return true


## Nothing is being said and nothing is about to be.
func over() -> bool:
	return line.is_empty() and _next.is_empty()


func cut() -> void:
	line = {}
	_next.clear()


func question(id: String, which: Array[int]) -> void:
	ask = id
	left.assign(which)
	ask_t = 0


func shut() -> void:
	ask = ""
	left.clear()


## Returns what begins to be said on this tick, or {}. `hears`: whether he is near enough for the other one's words.
func tick(hears: bool) -> Dictionary:
	if ask != "" and over():
		ask_t += 1
	if not line.is_empty():
		age += 1
		if age >= stays:
			line = {}
			_wait = int(_next[0]["wait"]) if not _next.is_empty() else 0
		return {}
	if _next.is_empty() or _next[0]["by"] == "v" and not hears:
		return {}
	_wait -= 1
	if _wait > 0:
		return {}
	line = _next.pop_front()
	age = 0
	stays = int(SHOWS + LETTER * (line["say"] as String).length() + float(line.get("stay", 0)))
	return line
