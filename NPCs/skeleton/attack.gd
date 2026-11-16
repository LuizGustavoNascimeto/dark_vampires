extends State

const REACH := 20.0
const HIT_DELAY := 0.25

func enter() -> void:
	actor.velocity = Vector2.ZERO

	var d: Vector2 = actor.to_target()
	var diagonal := Vector2(1 if d.x >= 0 else -1, 1 if d.y >= 0 else -1)
	var shape := actor.hitbox.get_node("CollisionShape2D") as CollisionShape2D
	var aim := d
	if aim.length() < 1.0:
		aim = diagonal

	actor.face(diagonal)
	actor.hitbox.position = aim.normalized() * minf(aim.length(), REACH) - shape.position
	actor.play("attack")
	actor.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)
	_arm_hitbox()

func _arm_hitbox() -> void:
	await get_tree().create_timer(HIT_DELAY).timeout
	if machine.current == self:
		actor.hitbox.set_deferred("monitorable", true)

func exit() -> void:
	if actor.sprite.animation_finished.is_connected(_on_finished):
		actor.sprite.animation_finished.disconnect(_on_finished)
	actor.hitbox.set_deferred("monitorable", false)
	actor.start_attack_cooldown()
	actor.start_recover()

func _on_finished() -> void:
	machine.change_to("Idle")
