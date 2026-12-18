extends State

const SIDESTEP_TIME := 0.35
const STUCK_FRACTION := 0.4

var _sidestep_left := 0.0
var _sidestep_dir := Vector2.RIGHT
var _sidestep_sign := 1.0

func enter() -> void:
	_sidestep_left = 0.0
	actor.play("walk")

func physics_update(delta: float) -> void:
	if not actor.can_move():
		actor.velocity = Vector2.ZERO
		return

	var to_target: Vector2 = actor.to_target()
	var dist := to_target.length()

	if dist > actor.chase_range() or not actor.sees_target():
		machine.change_to("Idle")
		return

	if dist <= actor.attack_range:
		if actor.target_is_dashing():
			_hold(to_target)
			return
		if actor.can_attack():
			machine.change_to("Attack")
			return
		_hold(to_target)
		return

	var dir := to_target.normalized()
	if _sidestep_left > 0.0:
		_sidestep_left = maxf(_sidestep_left - delta, 0.0)
		actor.velocity = _sidestep_dir * actor.speed
	else:
		actor.velocity = dir * actor.speed
	var before := actor.global_position
	actor.face(to_target)
	actor.play("walk")
	actor.move_and_slide()
	_sidestep_if_stuck(dir, before, delta)

func _hold(to_target: Vector2) -> void:
	actor.velocity = Vector2.ZERO
	actor.face(to_target)
	actor.play("idle")

func _sidestep_if_stuck(dir: Vector2, before: Vector2, delta: float) -> void:
	if _sidestep_left > 0.0:
		return
	var expected: float = float(actor.speed) * delta
	if expected <= 0.0 or actor.get_slide_collision_count() == 0:
		return
	if actor.global_position.distance_to(before) >= expected * STUCK_FRACTION:
		return
	_sidestep_sign *= -1.0
	var side := Vector2(-dir.y, dir.x) * _sidestep_sign
	if side.length_squared() < 0.001:
		side = Vector2.RIGHT * _sidestep_sign
	_sidestep_dir = side.normalized()
	_sidestep_left = SIDESTEP_TIME
