extends Node2D

signal card_placed(card: Node2D)
signal card_removed(card: Node2D)

var occupied_card: Node2D = null

@onready var area: Area2D = $Area2D


func can_accept_card() -> bool:
	return occupied_card == null


func is_position_in_slot(global_pos: Vector2) -> bool:
	var collision_shape = area.get_node("CollisionShape2D") as CollisionShape2D
	var local_pos = collision_shape.to_local(global_pos)
	return collision_shape.shape.get_rect().has_point(local_pos)


func place_card(card: Node2D) -> void:
	if occupied_card != null and occupied_card != card:
		return
	occupied_card = card
	card.global_position = global_position
	emit_signal("card_placed", card)


func remove_card(card: Node2D) -> void:
	if occupied_card == card:
		occupied_card = null
		emit_signal("card_removed", card)
