extends State

const REACH := 20.0
const HIT_FRAMES := [2, 3]

var _hit := false
var _committed := false

func enter() -> void:
	_hit = false
	_committed = false
	actor.velocity = Vector2.ZERO
	if actor.target_is_dashing():
		machine.change_to("Walk")
		return
	_committed = true

	var d: Vector2 = actor.to_target()
	var diagonal := Vector2(1 if d.x >= 0 else -1, 1 if d.y >= 0 else -1)
	var shape := actor.hitbox.get_node("CollisionShape2D") as CollisionShape2D
	var aim := d
	if aim.length() < 1.0:
		aim = diagonal

	actor.face(diagonal)
	actor.hitbox.position = aim.normalized() * minf(aim.length(), REACH) - shape.position
	if not actor.hitbox.area_entered.is_connected(_on_hitbox_area_entered):
		actor.hitbox.area_entered.connect(_on_hitbox_area_entered)
	if not actor.sprite.frame_changed.is_connected(_on_frame_changed):
		actor.sprite.frame_changed.connect(_on_frame_changed)
	actor.play("attack")
	actor.sprite.animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func _on_frame_changed() -> void:
	if machine.current != self:
		return
	var active: bool = actor.sprite.frame in HIT_FRAMES
	actor.hitbox.set_deferred("monitoring", active)
	if active:
		_check_overlap()

func _check_overlap() -> void:
	await get_tree().physics_frame
	if machine.current != self or actor.sprite.frame not in HIT_FRAMES:
		return
	for area in actor.hitbox.get_overlapping_areas():
		_try_damage(area)

func _on_hitbox_area_entered(area: Area2D) -> void:
	_try_damage(area)

func _try_damage(area: Area2D) -> void:
	if _hit or machine.current != self:
		return
	if not area.get_collision_layer_value(3) or not area.get_collision_mask_value(2):
		return
	var player := area.get_parent()
	if not player.has_method("reduce_health"):
		return
	_hit = true
	player.reduce_health(actor.get_damage_amount())

func exit() -> void:
	if not _committed:
		return
	if actor.sprite.frame_changed.is_connected(_on_frame_changed):
		actor.sprite.frame_changed.disconnect(_on_frame_changed)
	if actor.sprite.animation_finished.is_connected(_on_finished):
		actor.sprite.animation_finished.disconnect(_on_finished)
	actor.hitbox.set_deferred("monitoring", false)
	actor.start_attack_cooldown()
	actor.start_recover()

func _on_finished() -> void:
	machine.change_to("Idle")
