extends Node2D

signal hovered
signal hovered_off

@onready var coord_label: Label = $CoordLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# All cards must be a child of CardManager or this will error
	add_to_group("cards")
	get_parent().connect_card_signals(self)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	coord_label.text = "X: %d  Y: %d" % [int(position.x), int(position.y)]


func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
