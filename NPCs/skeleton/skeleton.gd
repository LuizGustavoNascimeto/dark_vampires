extends CharacterBody2D

const PLAYER_SCRIPT := preload("res://character/knight.gd")
const HEAL_RANGE_SCALE := 2.0

@export var speed := 40.0
@export var detect_range := 150.0
@export var attack_range := 16.0
@export var attack_cooldown := 1.2
@export var attack_damage := 100
@export var recover_time := 0.2
@export var max_health := 40
@export var respawn_time := 1.0
@export var finale := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var hurtbox: Area2D = $Hurtbox
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var machine: Node = $StateMachine
@onready var health_bar: ProgressBar = $Healthbar
@onready var death_smoke: GPUParticles2D = $DeathSmoke


var target: Node2D
var facing_up := false
var health: int
var _spawn_position: Vector2
var _cooldown_left := 0.0
var _move_lock_left := 0.0
var _dead := false
var _life_id := 0
var _collision_layer: int
var _collision_mask: int
var _hurt_tween: Tween
var _death_tween: Tween

func _ready() -> void:
	add_to_group("respawns_on_death")
	if finale:
		add_to_group("dream_finale")
	if DreamCycle.cycle > 0:
		max_health = maxi(int(round(max_health * DreamCycle.health_multiplier())), 1)
		attack_damage = maxi(int(round(attack_damage * DreamCycle.damage_multiplier())), 1)
	_collision_layer = collision_layer
	_collision_mask = collision_mask
	health = max_health
	health_bar.init_health(max_health)
	_spawn_position = global_position
	target = get_tree().get_first_node_in_group("player")

func reset_to_spawn() -> void:
	_life_id += 1
	if _death_tween != null:
		_death_tween.kill()
	_apply_spawn_state()

func take_damage(amount: int, _attacker_pos: Vector2) -> void:
	if _dead or health <= 0:
		return
	health = maxi(health - amount, 0)
	health_bar.health = health
	if health == 0:
		_die()
		return
	_flash()

func _die() -> void:
	_dead = true
	var life := _life_id
	velocity = Vector2.ZERO
	machine.change_to("Idle")
	machine.set_physics_process(false)
	_set_physics_active.call_deferred(false)
	if _hurt_tween != null:
		_hurt_tween.kill()
	sprite.pause()
	sprite.modulate = Color(1, 0.22, 0.22, 1)
	health_bar.visible = false
	death_smoke.emitting = true
	death_smoke.restart()
	if _death_tween != null:
		_death_tween.kill()
	_death_tween = create_tween()
	_death_tween.tween_interval(0.45)
	_death_tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	_death_tween.tween_interval(0.25)
	_death_tween.tween_callback(_finish_death.bind(life))

	# Respawn automático desligado. O botão Reviver chama reset_to_spawn().
	# var life := _life_id
	# await get_tree().create_timer(respawn_time).timeout
	# if life != _life_id or not is_inside_tree():
	# 	return
	# await _respawn(life)

func is_defeated() -> bool:
	return _dead

func _finish_death(life: int) -> void:
	if life != _life_id or not is_inside_tree():
		return
	visible = false
	death_smoke.emitting = false
	if finale:
		_check_finale()

func _check_finale() -> void:
	for node in get_tree().get_nodes_in_group("dream_finale"):
		if not node.has_method("is_defeated") or not node.is_defeated():
			return
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("show_ending"):
		player.show_ending()

func _respawn(life: int) -> void:
	_set_physics_active(false)
	global_position = _spawn_position
	velocity = Vector2.ZERO
	force_update_transform()
	PhysicsServer2D.body_set_state(get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, global_transform)
	await get_tree().physics_frame
	if life != _life_id or not is_inside_tree():
		return
	_apply_spawn_state()

func _apply_spawn_state() -> void:
	_dead = false
	global_position = _spawn_position
	velocity = Vector2.ZERO
	health = max_health
	health_bar.init_health(max_health)
	_cooldown_left = 0.0
	_move_lock_left = 0.0
	facing_up = false
	sprite.flip_h = false
	sprite.modulate = Color.WHITE
	health_bar.visible = true
	death_smoke.emitting = false
	_set_physics_active(true)
	hitbox.monitorable = false
	visible = true
	machine.set_physics_process(true)
	machine.change_to("Idle")

func _set_physics_active(active: bool) -> void:
	collision_layer = _collision_layer if active else 0
	collision_mask = _collision_mask if active else 0
	body_shape.disabled = not active
	hurtbox.monitorable = active

func chase_range() -> float:
	if target_is_healing():
		return detect_range * HEAL_RANGE_SCALE
	return detect_range

func _flash() -> void:
	if _dead:
		return
	if _hurt_tween != null:
		_hurt_tween.kill()
	sprite.modulate = Color(1, 0.35, 0.35)
	_hurt_tween = create_tween()
	_hurt_tween.tween_property(sprite, "modulate", Color.WHITE, 0.12)

func to_target() -> Vector2:
	return target.global_position - global_position if target else Vector2.ZERO

func sees_target() -> bool:
	if not is_instance_valid(target):
		return false
	if to_target().length_squared() < 1.0:
		return true
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var exclude: Array[RID] = [get_rid()]
	var body := target as CollisionObject2D
	if body != null:
		exclude.append(body.get_rid())
	query.exclude = exclude
	return space.intersect_ray(query).is_empty()

func target_is_dashing() -> bool:
	return _target_state() == PLAYER_SCRIPT.States_enum.DASH

func target_is_healing() -> bool:
	return _target_state() == PLAYER_SCRIPT.States_enum.HEAL

func _target_state() -> int:
	if not is_instance_valid(target):
		return -1
	var state = target.get("state")
	if state == null:
		return -1
	return int(state)

func face(dir: Vector2) -> void:
	if dir.x != 0:
		sprite.flip_h = dir.x < 0
	if dir.y != 0:
		facing_up = dir.y < 0

func play(anim: String) -> void:
	if _dead:
		return
	sprite.play(anim + ("_up" if facing_up else "_down"))

func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_move_lock_left = maxf(_move_lock_left - delta, 0.0)

func can_attack() -> bool:
	return _cooldown_left <= 0.0

func can_move() -> bool:
	return _move_lock_left <= 0.0

func start_attack_cooldown() -> void:
	_cooldown_left = attack_cooldown

func start_recover() -> void:
	_move_lock_left = recover_time
	
func get_damage_amount() -> int:
	return attack_damage
