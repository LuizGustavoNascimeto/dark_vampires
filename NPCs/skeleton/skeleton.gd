extends CharacterBody2D

const DAMAGE_POPUP := preload("res://NPCs/dummy/damagePopup.tscn")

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
	_spawn_position = global_position
	target = get_tree().get_first_node_in_group("player")

func reset_to_spawn() -> void:
	_life_id += 1
	_apply_spawn_state()

func take_damage(amount: int, _attacker_pos: Vector2) -> void:
	if _dead or health <= 0:
		return
	health = maxi(health - amount, 0)
	_show_damage(amount)
	if health == 0:
		_die()
		return
	_flash()

func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	machine.change_to("Idle")
	machine.set_physics_process(false)
	visible = false
	_set_physics_active.call_deferred(false)
	if finale:
		call_deferred("_check_finale")

	# Respawn automático desligado. O botão Reviver chama reset_to_spawn().
	# var life := _life_id
	# await get_tree().create_timer(respawn_time).timeout
	# if life != _life_id or not is_inside_tree():
	# 	return
	# await _respawn(life)

func is_defeated() -> bool:
	return _dead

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
	_cooldown_left = 0.0
	_move_lock_left = 0.0
	facing_up = false
	sprite.flip_h = false
	sprite.modulate = Color.WHITE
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

func _show_damage(amount: int) -> void:
	var popup := DAMAGE_POPUP.instantiate()
	get_tree().current_scene.add_child(popup)
	popup.global_position = global_position + Vector2(0, -16)
	popup.setup(amount)

func _flash() -> void:
	sprite.modulate = Color(1, 0.35, 0.35)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.12)

func to_target() -> Vector2:
	return target.global_position - global_position if target else Vector2.ZERO

func face(dir: Vector2) -> void:
	if dir.x != 0:
		sprite.flip_h = dir.x < 0
	if dir.y != 0:
		facing_up = dir.y < 0

func play(anim: String) -> void:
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
