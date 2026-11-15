extends StaticBody2D

@export var popup_scene: PackedScene
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var spawn_point: Marker2D = $Marker2D

func take_damage(amount: int, attacker_pos: Vector2) -> void:
	var attacker_is_right := attacker_pos.x > global_position.x
	anim.flip_h = !attacker_is_right   # inverta se a arte base olhar para o outro lado

	anim.stop()
	anim.play("hit")

	var popup = popup_scene.instantiate()
	get_tree().current_scene.add_child(popup)
	popup.global_position = spawn_point.global_position
	popup.setup(amount)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if not area.is_in_group("player_hitbox"):
		return
	var player := area.get_parent()   # Hitbox é filho direto do player
	take_damage(player.ATTACK_DAMAGE, player.global_position)
