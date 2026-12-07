extends Area2D

@export var wall: TileMapLayer

var _opened := false

func _ready() -> void:
	if wall == null:
		wall = get_node_or_null("../Cave") as TileMapLayer
	monitoring = true
	collision_layer = 0
	body_entered.connect(_on_body_entered)

func _physics_process(_delta: float) -> void:
	if _opened or wall == null:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return
	var rect := shape_node.shape.get_rect()
	rect.position += shape_node.global_position
	if rect.grow(16.0).has_point(player.global_position):
		_hide_wall()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_hide_wall()

func _hide_wall() -> void:
	if _opened or wall == null:
		return
	_opened = true
	wall.visible = false
	set_physics_process(false)
