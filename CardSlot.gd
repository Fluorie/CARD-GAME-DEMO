class_name CardSlot
extends Area2D

## A single-card destination for cards placed from CardManager.
var occupied_card: Node2D = null


func is_empty() -> bool:
	return occupied_card == null


func try_place_card(card: Node2D) -> bool:
	if not is_empty():
		return false

	occupied_card = card
	card.global_position = global_position
	card.is_locked = true
	queue_redraw()
	return true


func clear_card() -> void:
	occupied_card = null
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(Vector2(-135, -155), Vector2(270, 310))
	var fill_color := Color("22324a") if is_empty() else Color("263c38")
	var border_color := Color("6e9fd1") if is_empty() else Color("79c99e")
	draw_rect(bounds, fill_color, true)
	draw_rect(bounds, border_color, false, 4.0)
