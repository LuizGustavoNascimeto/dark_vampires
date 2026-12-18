extends Area2D

@export var wall: TileMapLayer
@export var hidden_until_open: Array[NodePath] = []
@export var also_hide: Array[NodePath] = []

var _opened := false
var _hidden_nodes: Array[Node] = []
var _covers: Array[CanvasItem] = []

func _ready() -> void:
	if wall == null:
		wall = get_node_or_null("../Cave") as TileMapLayer
	for path in hidden_until_open:
		var node := get_node_or_null(path)
		if node == null:
			continue
		_hidden_nodes.append(node)
		_set_revealed(node, false)
	for path in also_hide:
		var cover := get_node_or_null(path)
		if cover is CanvasItem:
			_covers.append(cover)
	monitoring = true
	collision_layer = 0
	body_entered.connect(_on_body_entered)
	call_deferred("_keep_hidden")

func _keep_hidden() -> void:
	if _opened:
		return
	for node in _hidden_nodes:
		_set_revealed(node, false)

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
	for cover in _covers:
		cover.visible = false
	for node in _hidden_nodes:
		_set_revealed(node, true)
	set_physics_process(false)

func _set_revealed(node: Node, revealed: bool) -> void:
	if node is CanvasItem:
		node.visible = revealed
	if node is CollisionObject2D:
		if revealed:
			node.collision_layer = node.get_meta("saved_layer", node.collision_layer)
			node.collision_mask = node.get_meta("saved_mask", node.collision_mask)
			node.process_mode = Node.PROCESS_MODE_INHERIT
		else:
			node.set_meta("saved_layer", node.collision_layer)
			node.set_meta("saved_mask", node.collision_mask)
			node.collision_layer = 0
			node.collision_mask = 0
			node.process_mode = Node.PROCESS_MODE_DISABLED
	var hurtbox := node.get_node_or_null("Hurtbox")
	if hurtbox is Area2D:
		hurtbox.monitorable = revealed
