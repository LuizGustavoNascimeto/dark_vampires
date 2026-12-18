extends State

var _time: float = 0.0

func enter() -> void:
	var body: Archer = actor as Archer
	_time = 0.0
	body.velocity = Vector2.ZERO
	body.face(body.to_target())
	body.play("aim")

func physics_update(delta: float) -> void:
	var body: Archer = actor as Archer
	body.velocity = Vector2.ZERO
	if body.should_flee():
		machine.change_to("Walk")
		return
	if not body.in_shoot_band():
		body.hold_shot(body.rethink_time)
		machine.change_to("Idle")
		return
	if body.target_is_dashing() and not body.target_is_healing():
		body.hold_shot(body.rethink_time)
		machine.change_to("Idle")
		return

	body.face(body.to_target())
	body.play("aim")
	_time += delta
	if _time < body.aim_time:
		return
	if body.commit_shot():
		machine.change_to("Shoot")
		return
	body.hold_shot(body.rethink_time)
	machine.change_to("Idle")
