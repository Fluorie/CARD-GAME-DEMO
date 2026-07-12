extends Node2D

const COLLISION_MASK_CARD = 1

var screen_size
var card_being_dragged
var is_hovering_on_card
var is_battling = false

var left_slot: Node2D
var right_slot: Node2D # Ô phải để thả lá bài, cùng với ô trái tạo thành 2 vị trí đặt bài
var fight_button: Button
var card_slot_map: Dictionary = {}

@onready var ui_layer: CanvasLayer = $UILayer


func _ready() -> void:
	process_priority = 10
	screen_size = get_viewport_rect().size
	_setup_slots()
	_setup_fight_button()


func _setup_slots() -> void:
	var slot_scene = preload("res://CardSlot.tscn")
	left_slot = slot_scene.instantiate()
	right_slot = slot_scene.instantiate()

	left_slot.position = Vector2(screen_size.x * 0.2, screen_size.y * 0.5)
	right_slot.position = Vector2(screen_size.x * 0.8, screen_size.y * 0.5)
	left_slot.z_index = 0
	right_slot.z_index = 0

	left_slot.get_node("SlotLabel").text = "Ô trái"
	right_slot.get_node("SlotLabel").text = "Ô phải"

	add_child(left_slot)
	add_child(right_slot)

	left_slot.connect("card_placed", _on_slot_changed)
	left_slot.connect("card_removed", _on_slot_changed)
	right_slot.connect("card_placed", _on_slot_changed)
	right_slot.connect("card_removed", _on_slot_changed)


func _setup_fight_button() -> void:
	fight_button = Button.new()
	fight_button.text = "Chiến đấu"
	fight_button.visible = false
	fight_button.custom_minimum_size = Vector2(220, 56)

	var container = CenterContainer.new()
	container.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	container.offset_top = -100.0
	container.add_child(fight_button)
	ui_layer.add_child(container)
	fight_button.pressed.connect(_on_fight_pressed)


func _process(_delta: float) -> void:
	if card_being_dragged and not is_battling:
		var mouse_pos = get_global_mouse_position()
		card_being_dragged.global_position = Vector2(
			clamp(mouse_pos.x, 0, screen_size.x),
			clamp(mouse_pos.y, 0, screen_size.y)
		)


func _input(event):
	if is_battling:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_check_for_card()
			if card:
				card_being_dragged = card
		else:
			if card_being_dragged:
				_handle_card_drop(card_being_dragged)
			card_being_dragged = null


func _handle_card_drop(card: Node2D) -> void:
	var old_slot = card_slot_map.get(card)
	if old_slot:
		old_slot.remove_card(card)
		card_slot_map.erase(card)

	var global_pos = card.global_position
	var target_slot = _get_slot_at_position(global_pos)

	if target_slot and target_slot.can_accept_card():
		target_slot.place_card(card)
		card_slot_map[card] = target_slot

	_update_fight_button()


func _get_slot_at_position(global_pos: Vector2) -> Node2D:
	if left_slot.is_position_in_slot(global_pos):
		return left_slot
	if right_slot.is_position_in_slot(global_pos):
		return right_slot
	return null


func _on_slot_changed(_card: Node2D) -> void:
	_update_fight_button()


func _update_fight_button() -> void:
	fight_button.visible = (
		left_slot.occupied_card != null
		and right_slot.occupied_card != null
		and not is_battling
	)


func _on_fight_pressed() -> void:
	if is_battling:
		return
	var left_card = left_slot.occupied_card
	var right_card = right_slot.occupied_card
	if left_card == null or right_card == null:
		return

	is_battling = true
	fight_button.visible = false
	left_card.z_index = 3
	right_card.z_index = 3
	_start_battle_animation(left_card, right_card)


func _start_battle_animation(left_card: Node2D, right_card: Node2D) -> void:
	var left_home = left_slot.global_position
	var right_home = right_slot.global_position
	var center = Vector2(screen_size.x * 0.5, screen_size.y * 0.5)
	var meet_offset = 60.0

	var left_target = Vector2(center.x - meet_offset, center.y)
	var right_target = Vector2(center.x + meet_offset, center.y)

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(left_card, "global_position", left_target, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(right_card, "global_position", right_target, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

	tween.set_parallel(false)
	tween.tween_interval(0.15)

	tween.set_parallel(true)
	tween.tween_property(left_card, "global_position", left_home, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(right_card, "global_position", right_home, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

	tween.finished.connect(func():
		left_card.z_index = 1
		right_card.z_index = 1
		is_battling = false
		_update_fight_button()
	)


func connect_card_signals(card):
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)


func on_hovered_over_card(card):
	if is_battling:
		return
	if !is_hovering_on_card:
		is_hovering_on_card = true
		highlight_card(card, true)


func on_hovered_off_card(card):
	if is_battling:
		return
	highlight_card(card, false)
	var new_card_hovered = raycast_check_for_card()
	if new_card_hovered:
		highlight_card(new_card_hovered, true)
	else:
		is_hovering_on_card = false


func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(1.05, 1.05)
		card.z_index = 2
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 1


func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	for hit in result:
		var candidate = hit.collider.get_parent()
		if candidate.is_in_group("cards"):
			return candidate
	return null
