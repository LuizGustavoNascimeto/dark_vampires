extends TileMapLayer

@export var damage := 20
@export var interval := 1.0

var _time := 0.0

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not _on_acid(player):
		_time = 0.0
		return
	_time += delta
	if _time < interval:
		return
	_time = 0.0
	if player.has_method("reduce_health"):
		player.reduce_health(damage, false)

func _on_acid(player: Node2D) -> bool:
	for offset in [Vector2.ZERO, Vector2(0, 8)]:
		var cell := local_to_map(to_local(player.global_position + offset))
		if get_cell_source_id(cell) != -1:
			return true
	return false
