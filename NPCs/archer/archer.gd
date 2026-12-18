class_name Archer
extends "res://NPCs/skeleton/skeleton.gd"

const ARROW_SCENE := preload("res://NPCs/archer/arrow.tscn")

@export var vision_range := 320.0
@export var safe_distance := 112.0
@export var aim_time := 0.7
@export var shot_cooldown := 1.4
@export var rethink_time := 0.45
@export var arrow_damage := 35
@export var arrow_speed := 180.0
@export var arrow_flight := 480.0
@export var arrow_scene: PackedScene

var _think_left := 0.0

func _apply_spawn_state() -> void:
	_think_left = 0.0
	super._apply_spawn_state()

func _ready() -> void:
	attack_damage = arrow_damage
	attack_cooldown = shot_cooldown
	super()
	arrow_damage = attack_damage

func should_flee() -> bool:
	if not is_instance_valid(target):
		return false
	return to_target().length() < safe_distance

func in_shoot_band() -> bool:
	if not is_instance_valid(target):
		return false
	var dist: float = to_target().length()
	return dist >= safe_distance and dist <= vision_range and sees_target()

func wants_to_aim() -> bool:
	if should_flee() or not in_shoot_band():
		return false
	if target_is_dashing() and not target_is_healing():
		return false
	if not can_attack():
		return false
	if target_is_healing():
		return true
	return _think_left <= 0.0

func commit_shot() -> bool:
	if should_flee() or not in_shoot_band():
		return false
	if target_is_dashing() and not target_is_healing():
		return false
	return true

func hold_shot(seconds: float) -> void:
	_think_left = maxf(_think_left, seconds)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_think_left = maxf(_think_left - delta, 0.0)

func start_attack_cooldown() -> void:
	_cooldown_left = shot_cooldown

func release_arrow() -> void:
	var aim: Vector2 = to_target()
	if aim.length_squared() < 1.0:
		aim = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	var arrow: ArcherArrow = _shot_scene().instantiate() as ArcherArrow
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = global_position + aim.normalized() * 12.0
	arrow.launch(aim.normalized(), arrow_speed, arrow_damage, arrow_flight)

func play(anim: String) -> void:
	if _dead or sprite.sprite_frames == null:
		return
	var suffix: String = "_up" if facing_up else "_down"
	var options: Array[String] = [anim + suffix, anim]
	if anim == "shoot" or anim == "aim":
		options.append("attack" + suffix)
	for anim_name in options:
		if not sprite.sprite_frames.has_animation(anim_name):
			continue
		if sprite.animation != anim_name or not sprite.is_playing():
			sprite.play(anim_name)
		return

func _shot_scene() -> PackedScene:
	return arrow_scene if arrow_scene != null else ARROW_SCENE
