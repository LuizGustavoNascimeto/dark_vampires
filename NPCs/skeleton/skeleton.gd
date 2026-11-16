extends CharacterBody2D

const DAMAGE_POPUP := preload("res://NPCs/dummy/damagePopup.tscn")

@export var speed := 40.0
@export var detect_range := 150.0
@export var attack_range := 16.0
@export var attack_cooldown := 1.2
@export var attack_damage := 10
@export var recover_time := 0.2
@export var max_health := 40
@export var respawn_time := 1.0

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

func _ready() -> void:
	health = max_health
	_spawn_position = global_position
	target = get_tree().get_first_node_in_group("player")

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
	body_shape.set_deferred("disabled", true)
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)

	await get_tree().create_timer(respawn_time).timeout
	if not is_inside_tree():
		return
	_respawn()

func _respawn() -> void:
	global_position = _spawn_position
	health = max_health
	velocity = Vector2.ZERO
	_cooldown_left = 0.0
	_move_lock_left = 0.0
	facing_up = false
	sprite.flip_h = false
	sprite.modulate = Color.WHITE
	body_shape.disabled = false
	hurtbox.monitorable = true
	hitbox.monitorable = false
	visible = true
	_dead = false
	machine.set_physics_process(true)
	machine.change_to("Idle")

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
