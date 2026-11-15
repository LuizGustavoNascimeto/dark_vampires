extends CharacterBody2D

@export var speed := 40.0
@export var detect_range := 150.0
@export var attack_range := 28.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox

var target: Node2D
var facing_up := false

func _ready() -> void:
	target = get_tree().get_first_node_in_group("player")

func to_target() -> Vector2:
	return target.global_position - global_position if target else Vector2.ZERO

func face(dir: Vector2) -> void:
	if dir.x != 0:
		sprite.flip_h = dir.x < 0
	if dir.y != 0:
		facing_up = dir.y < 0

func play(anim: String) -> void:
	sprite.play(anim + ("_up" if facing_up else "_down"))
