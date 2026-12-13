extends HBoxContainer

const FULL := preload("res://ui/health_bottle.png")
const EMPTY := preload("res://ui/bottle.png")

@onready var icons: Array[TextureRect] = [$Flask1, $Flask2, $Flask3]

func _ready() -> void:
	visible = false
	set_charges(0, false)

func set_charges(charges: int, owned: bool) -> void:
	visible = owned
	for i in icons.size():
		icons[i].texture = FULL if i < charges else EMPTY
