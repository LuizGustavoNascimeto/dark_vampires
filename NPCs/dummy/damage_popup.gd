extends Node2D

@onready var label: Label = $Label

func setup(amount: int) -> void:
	label.text = str(amount)
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 40, 0.6)
	tween.tween_property(self, "modulate:a", 0.0, 1)
	tween.chain().tween_callback(queue_free)
