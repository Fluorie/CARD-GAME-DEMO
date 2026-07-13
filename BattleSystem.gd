class_name BattleSystem
extends Node

@export var left_slot_path: NodePath
@export var right_slot_path: NodePath
@export var battle_button_path: NodePath
@export var battle_status_path: NodePath

@onready var left_slot: CardSlot = get_node(left_slot_path)
@onready var right_slot: CardSlot = get_node(right_slot_path)
@onready var battle_button: Button = get_node(battle_button_path)
@onready var battle_status: Label = get_node(battle_status_path)

var battle_in_progress := false


func _ready() -> void:
	battle_button.pressed.connect(resolve_battle)
	set_status("Place a card in each slot, then battle.")


func resolve_battle() -> void:
	if battle_in_progress:
		return

	if not can_start_battle():
		set_status("Both slots need a card before battle can begin.")
		return

	var left_card: Node2D = left_slot.occupied_card
	var right_card: Node2D = right_slot.occupied_card
	if left_card.speed == right_card.speed:
		set_status("Speed tie: battle resolution is not available yet.")
		return

	battle_in_progress = true
	battle_button.disabled = true
	var first_attacker: Node2D = left_card if left_card.speed > right_card.speed else right_card
	var defender: Node2D = right_card if first_attacker == left_card else left_card
	var first_result: String = await execute_attack(first_attacker, defender)
	if defender.is_defeated():
		handle_defeat(defender)
		set_status(first_result + " " + defender.card_name + " was defeated!")
		finish_battle()
		return

	var counter_result: String = await execute_attack(defender, first_attacker)
	if first_attacker.is_defeated():
		handle_defeat(first_attacker)
		set_status(first_result + "\n" + counter_result + " " + first_attacker.card_name + " was defeated!")
	else:
		set_status(first_result + "\n" + counter_result)
	finish_battle()


func can_start_battle() -> bool:
	return not left_slot.is_empty() and not right_slot.is_empty()


func execute_attack(attacker: Node2D, defender: Node2D) -> String:
	var start_position := attacker.global_position
	await play_attack_lunge(attacker, defender)
	var damage := calculate_damage(attacker.attack, defender.armor)
	defender.take_damage(damage)
	await play_return_animation(attacker, start_position)
	return "%s deals %d damage to %s." % [attacker.card_name, damage, defender.card_name]


func calculate_damage(attack: int, armor: int) -> int:
	return max(attack - armor, 0)


func handle_defeat(card: Node2D) -> void:
	if left_slot.occupied_card == card:
		left_slot.clear_card()
	elif right_slot.occupied_card == card:
		right_slot.clear_card()
	card.defeat()


func play_attack_lunge(attacker: Node2D, defender: Node2D) -> void:
	var attack_direction := attacker.global_position.direction_to(defender.global_position)
	var impact_position := defender.global_position - attack_direction * 165.0
	var lunge := create_tween()
	lunge.set_trans(Tween.TRANS_QUAD)
	lunge.set_ease(Tween.EASE_IN)
	lunge.tween_property(attacker, "global_position", impact_position, 0.18)
	lunge.parallel().tween_property(attacker, "scale", Vector2(1.12, 1.12), 0.18)
	await lunge.finished


func play_return_animation(attacker: Node2D, start_position: Vector2) -> void:
	var return_tween := create_tween()
	return_tween.set_trans(Tween.TRANS_QUAD)
	return_tween.set_ease(Tween.EASE_OUT)
	return_tween.tween_property(attacker, "global_position", start_position, 0.24)
	return_tween.parallel().tween_property(attacker, "scale", Vector2.ONE, 0.24)
	await return_tween.finished


func finish_battle() -> void:
	battle_in_progress = false
	battle_button.disabled = false


func set_status(message: String) -> void:
	battle_status.text = message
