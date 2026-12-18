class_name ArcherArrow
extends Node2D

const ART_ANGLE := PI / 4.0

@export var scenery_time := 10.0

var _direction := Vector2.RIGHT
var _speed := 180.0
var _damage := 35
var _flight_left := 480.0
var _stuck := false
var _world_left := 0.0

func launch(direction: Vector2, speed: float, damage: int, flight: float) -> void:
	_direction = direction.normalized()
	_speed = speed
	_damage = damage
	_flight_left = flight
	rotation = _direction.angle() - ART_ANGLE

func _physics_process(delta: float) -> void:
	if _stuck:
		if is_in_group("stuck_arrow"):
			return
		_world_left -= delta
		if _world_left <= 0.0:
			queue_free()
		return

	var space := get_world_2d().direct_space_state
	if space == null:
		return
	var start := global_position
	var end := start + _direction * _speed * delta
	var none: Array[RID] = []
	var hit: Dictionary = _ray(space, start, end, none)
	if hit.is_empty():
		_advance(end, start.distance_to(end))
		return

	var body: Node = hit.collider as Node
	var hit_at: Vector2 = hit.position
	if _is_player(body) and bool(body.get("is_invencible")):
		var skip: Vector2 = hit_at + _direction
		if start.distance_to(skip) >= start.distance_to(end):
			_advance(end, start.distance_to(end))
			return
		var exclude: Array[RID] = []
		exclude.append((body as CollisionObject2D).get_rid())
		var past := _ray(space, skip, end, exclude)
		if past.is_empty():
			_advance(end, start.distance_to(end))
			return
		var past_at: Vector2 = past.position
		_stick_world(past_at)
		return
	if _is_player(body):
		global_position = hit_at
		if body.has_method("reduce_health"):
			body.reduce_health(_damage)
		_stick_player(body as Node2D)
		return
	_stick_world(hit_at)

func _ray(space: PhysicsDirectSpaceState2D, from: Vector2, to: Vector2, exclude: Array[RID]) -> Dictionary:
	var query := PhysicsRayQueryParameters2D.create(from, to)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = exclude
	return space.intersect_ray(query)

func _advance(to: Vector2, traveled: float) -> void:
	global_position = to
	_flight_left -= traveled
	if _flight_left <= 0.0:
		queue_free()

func _is_player(body: Node) -> bool:
	return body != null and body.is_in_group("player")

func _stick_player(player: Node2D) -> void:
	_stuck = true
	var host: Node = player.get_node_or_null("Visual")
	if host == null:
		host = player
	var keep := global_transform
	reparent(host)
	global_transform = keep
	z_index = 1
	add_to_group("stuck_arrow")

func _stick_world(at: Vector2) -> void:
	_stuck = true
	global_position = at
	_world_left = scenery_time
