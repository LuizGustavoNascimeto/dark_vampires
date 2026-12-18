extends State

var _fired := false

func enter() -> void:
	var body: Archer = actor as Archer
	_fired = false
	body.velocity = Vector2.ZERO
	body.face(body.to_target())
	_stop_shoot_loop(body)
	body.play("shoot")
	if not body.sprite.frame_changed.is_connected(_on_frame):
		body.sprite.frame_changed.connect(_on_frame)
	if not body.sprite.animation_finished.is_connected(_on_finished):
		body.sprite.animation_finished.connect(_on_finished)
	_release_if_last_frame(body)

func exit() -> void:
	var body: Archer = actor as Archer
	if body.sprite.frame_changed.is_connected(_on_frame):
		body.sprite.frame_changed.disconnect(_on_frame)
	if body.sprite.animation_finished.is_connected(_on_finished):
		body.sprite.animation_finished.disconnect(_on_finished)
	if _fired:
		body.start_attack_cooldown()

func physics_update(_delta: float) -> void:
	if not _fired:
		return
	var body: Archer = actor as Archer
	if not body.sprite.is_playing():
		machine.change_to("Idle")

func _stop_shoot_loop(body: Archer) -> void:
	var frames: SpriteFrames = body.sprite.sprite_frames
	if frames == null:
		return
	if frames.has_animation("shoot_down"):
		frames.set_animation_loop("shoot_down", false)
	if frames.has_animation("shoot_up"):
		frames.set_animation_loop("shoot_up", false)

func _on_frame() -> void:
	if machine.current != self:
		return
	_release_if_last_frame(actor as Archer)

func _release_if_last_frame(body: Archer) -> void:
	if _fired or body.sprite.sprite_frames == null:
		return
	var anim: String = String(body.sprite.animation)
	if not body.sprite.sprite_frames.has_animation(anim):
		return
	var count: int = body.sprite.sprite_frames.get_frame_count(anim)
	if body.sprite.frame >= count - 1:
		_fired = true
		body.release_arrow()

func _on_finished() -> void:
	if machine.current != self:
		return
	var body: Archer = actor as Archer
	if not _fired:
		_fired = true
		body.release_arrow()
	machine.change_to("Idle")
