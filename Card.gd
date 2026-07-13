extends Node2D

signal hovered
signal hovered_off

## A locked card remains hoverable but cannot be picked up again.
var is_locked := false
@export var card_name := "Card"
@export var attack := 0
@export var armor := 0
@export var max_hp := 1
@export var speed := 0

var current_hp := 1

@onready var stats_label: Label = $StatsLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# All cards must be a child of CardManager or this will error
	get_parent().connect_card_signals(self)
	current_hp = max_hp
	update_stats_display()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)


func take_damage(damage: int) -> void:
	current_hp = max(current_hp - damage, 0)
	update_stats_display()


func is_defeated() -> bool:
	return current_hp <= 0


func defeat() -> void:
	$Area2D.monitoring = false
	$Area2D.monitorable = false
	queue_free()


func update_stats_display() -> void:
	stats_label.text = "ATK %d  ARM %d\nHP %d/%d  SPD %d" % [attack, armor, current_hp, max_hp, speed]
