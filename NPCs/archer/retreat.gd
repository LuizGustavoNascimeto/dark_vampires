extends State

const SIDESTEP_TIME := 0.35
const STUCK_FRACTION := 0.4

var _sidestep_left: float = 0.0
var _sidestep_dir := Vector2.RIGHT
var _sidestep_sign := 1.0

func enter() -> void:
	var body: Archer = actor as Archer
	_sidestep_left = 0.0
	body.play("walk")

func physics_update(delta: float) -> void:
	var body: Archer = actor as Archer
	if not body.can_move():
		body.velocity = Vector2.ZERO
		return
	if not body.should_flee():
		machine.change_to("Idle")
		return

	var away: Vector2 = -body.to_target()
	if away.length_squared() < 1.0:
		away = Vector2.RIGHT
	var dir: Vector2 = away.normalized()
	if _sidestep_left > 0.0:
		_sidestep_left = maxf(_sidestep_left - delta, 0.0)
		body.velocity = _sidestep_dir * body.speed
	else:
		body.velocity = dir * body.speed
	var before: Vector2 = body.global_position
	if body.to_target().length_squared() > 1.0:
		body.face(body.to_target())
	body.play("walk")
	body.move_and_slide()
	_sidestep_if_stuck(body, dir, before, delta)

func _sidestep_if_stuck(body: Archer, dir: Vector2, before: Vector2, delta: float) -> void:
	if _sidestep_left > 0.0:
		return
	var expected: float = body.speed * delta
	if expected <= 0.0 or body.get_slide_collision_count() == 0:
		return
	if body.global_position.distance_to(before) >= expected * STUCK_FRACTION:
		return
	_sidestep_sign *= -1.0
	var side: Vector2 = Vector2(-dir.y, dir.x) * _sidestep_sign
	if side.length_squared() < 0.001:
		side = Vector2.RIGHT * _sidestep_sign
	_sidestep_dir = side.normalized()
	_sidestep_left = SIDESTEP_TIME
