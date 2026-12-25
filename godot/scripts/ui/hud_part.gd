class_name HudPart
extends Node2D
## A piece of the interface that keeps its drawing until what it shows changes. Every filled shape drawn anew costs the
## engine about 17 microseconds of a picture, a kept one next to nothing (measured 25.12.2026); the HUD has some 200.

const NONE := []                  # a state that shows nothing

var paint: Callable               # paint(part): draws the piece on it
var state: Callable               # what the piece shows, as a list: another list, another drawing. null: drawn every picture
var seen: Variant = NONE

static func make(p: Callable, s: Callable = Callable()) -> HudPart:
	var h := HudPart.new()
	h.paint = p
	h.state = s
	if not s.is_valid():
		h.seen = [0]                  # it never changes: drawn once
	return h

## Every picture: draws anew when the state is another one, or has none to compare; true when it does.
func look() -> bool:
	if not state.is_valid():
		return false
	var now: Variant = state.call()
	if now != null and now == seen:
		return false
	seen = now
	queue_redraw()
	return true

func _draw() -> void:
	if seen != null and (seen as Array).is_empty():
		return
	paint.call(self)
