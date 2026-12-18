extends State

func enter() -> void:
	var body: Archer = actor as Archer
	body.velocity = Vector2.ZERO
	body.play("idle")

func physics_update(_delta: float) -> void:
	var body: Archer = actor as Archer
	if not body.can_move():
		return
	if body.should_flee():
		machine.change_to("Walk")
		return
	if body.wants_to_aim():
		machine.change_to("Aim")
		return
	if body.in_shoot_band():
		body.face(body.to_target())
	body.velocity = Vector2.ZERO
	body.play("idle")
