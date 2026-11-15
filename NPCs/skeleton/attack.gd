extends State

const REACH := 20.0

func enter() -> void:
	actor.velocity = Vector2.ZERO

	var d: Vector2 = actor.to_target()
	var diagonal := Vector2(1 if d.x >= 0 else -1, 1 if d.y >= 0 else -1)

	actor.face(diagonal)
	actor.hitbox.position = diagonal.normalized() * REACH
	actor.hitbox.set_deferred("monitoring", true)

	actor.play("attack")
	actor.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func exit() -> void:
	actor.hitbox.set_deferred("monitoring", false)

func _on_finished() -> void:
	machine.change_to("Idle")
