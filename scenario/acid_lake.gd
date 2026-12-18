extends TileMapLayer

@export var damage := 20
@export var interval := 0.5

var _time := 0.0
var _slowing := false

func _ready() -> void:
	process_physics_priority = -1

func _exit_tree() -> void:
	_sync_slow(null, false)

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var on_acid := player != null and _on_acid(player)
	_sync_slow(player, on_acid)
	if not on_acid:
		_time = 0.0
		return
	_time += delta
	if _time < interval:
		return
	_time = 0.0
	if player.has_method("reduce_health"):
		player.reduce_health(damage, false)

func _sync_slow(player: Node, on_acid: bool) -> void:
	if on_acid == _slowing:
		return
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("set_acid_slow"):
		player.set_acid_slow(on_acid)
		_slowing = on_acid
	elif not on_acid:
		_slowing = false

func _on_acid(player: Node2D) -> bool:
	for offset in [Vector2.ZERO, Vector2(0, 8)]:
		var cell := local_to_map(to_local(player.global_position + offset))
		if get_cell_source_id(cell) != -1:
			return true
	return false
