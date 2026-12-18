extends CharacterBody2D

# ───────────── "Constantes" ─────────────
const SPEED := 125.0
const DASH_POWER := 2.5
const DASH_ROTATION_SPEED := 30.0
const DASH_COST := 45
const ATTACK_COST := 20
const ATTACK_DAMAGE := 24
var STAMINA_RECOVER_RATE := 90.0 # por segundo
const HEAL_AMOUNT := 120 # ajuste como quiser
const FLASK_CHARGES := 3
const INTRO_BODY := "You open your eyes on the threshold of the veil. You are a dreamer. It falls to you to tear out the evils rotting this world.

The dream filters mark the place your soul can return to. When the skeletons rise, strike them."
const RETURN_BODY := "You close your eyes and the veil opens again. The evils remember your name and come back harder."
const FLASK_BODY := "The glass warms in your hand. Three sips of this red close the flesh. They are yours now. Drink when the pain closes in."
const ENDING_BODY := "The last evil falls to dust. The veil grows quiet... for a moment.

Dream again, and the skeletons will know you, and they will hurt more."
const HIT_FRAMES := [2, 3]
const KEY_E := preload("res://ui/teclas/tecla-e.png")
const KEY_A := preload("res://ui/teclas/tecla-a.png")
var hit_targets: Array[Node] = [] 
# ───────────── Nodes ─────────────
@onready var body_sprite: AnimatedSprite2D = $Visual/BodySprite
@onready var sword_sprite: AnimatedSprite2D = $Visual/SwordSprite
@onready var shield_sprite: AnimatedSprite2D = $Visual/ShieldSprite
@onready var visual: Node2D = $Visual

@onready var swing_sword: AudioStreamPlayer2D = $SwingSword

@onready var sprites: Array[AnimatedSprite2D] = [body_sprite, sword_sprite, shield_sprite]

@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $Hitbox


@onready var health_bar = $CanvasLayer/Healthbar
@onready var stamina_bar = $CanvasLayer/Staminabar
@onready var flasks: HBoxContainer = $CanvasLayer/Flasks
@onready var story: Control = $CanvasLayer/StoryPanel
@onready var inventory: Control = %Inventory  
@onready var interaction_box: PanelContainer = %InteractionBox
@onready var interaction_label: Label = %InteractionLabel
@onready var interaction_key: TextureRect = $CanvasLayer/InteractionBox/HBoxContainer/TextureRect

@onready var dust_particles: GPUParticles2D = $Particles/DustParticles
@onready var blood_particles_2d: GPUParticles2D = $Particles/BloodParticles2D

@onready var dash_timer: Timer = $Timers/DashTimer
@onready var dash_cooldown_timer: Timer = $Timers/DashCooldownTimer
@onready var attack_cooldown_timer: Timer = $Timers/AttackCooldownTimer
@onready var stamina_cooldown_timer: Timer = $Timers/StmCooldownTimer
@onready var invencible_timer: Timer = $Timers/InvencibleTimer
@onready var damage_style := stamina_bar.damage_bar.get_theme_stylebox("fill") as StyleBoxFlat

# ───────────── Estado ─────────────
enum States_enum { IDLE, WALK, DASH, ATTACK, HEAL }
var state: States_enum = States_enum.IDLE

# Vida
var max_health: int = 300
var health: int

# Stamina
var max_stamina: float = 200.0
var stamina: float
var is_recovering_stamina := false

# Direção / dash
var last_move_direction := Vector2.RIGHT # também usada como "para onde está olhando"
var move_speed_multiplier := 1.0
var _acid_slow_count := 0
const ACID_FILTER := Color(0, 1, 0, 1)
var dash_direction := Vector2.ZERO
var animate_dash := 0 # 0 = nenhum, 1 = rolando, 2 = recuo

var is_invencible := false
var _dead := false

#INVETORY
var equipped_charm: ItemData = null
var berserk_active := false
var _body_material: ShaderMaterial
var _ruby_left := 0
var _ruby_cap := 0
var _ruby_step := 0
var _ruby_flash: Tween
const BERSERK_OUTLINE := Color(0.9, 0.05, 0.04, 1.0)
const RUBY_OUTLINE := Color(0.92, 0.05, 0.22, 1.0)
var _using_pad := false
var has_flask := false
var flask_charges := 0
var _intro_shown := false
var _ending_shown := false

# VISUALS
var _curr_order: String = ""



# ───────────── Ciclo de vida ─────────────
func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	health = max_health
	health_bar.init_health(health)
	stamina = max_stamina
	stamina_bar.init_stamina(stamina)

	dash_timer.timeout.connect(finish_dash)
	stamina_cooldown_timer.timeout.connect(start_stamina_recovery)
	invencible_timer.timeout.connect(finish_invencibility)
	inventory.charm_equipped.connect(_on_charm_equipped)
	inventory.item_collected.connect(_on_item_collected)
	body_sprite.animation_finished.connect(_on_body_animation_finished)
	body_sprite.frame_changed.connect(_on_body_frame_changed)
	
	hitbox.monitoring = false
	if body_sprite.material != null:
		body_sprite.material = body_sprite.material.duplicate()
		_body_material = body_sprite.material as ShaderMaterial
	update_hitbox_rotation()
	interaction_box.visible = false
	_apply_interact_icon()
	call_deferred("_show_intro")


func _physics_process(delta: float) -> void:
	var input_direction := get_input_direction()

	if can_start_dash():
		start_dash(input_direction)
	if can_start_attack():
		attack()
	if can_start_heal():
		heal()

	if state == States_enum.DASH:
		apply_dash(delta)
	elif state == States_enum.ATTACK or state == States_enum.HEAL:
		velocity = Vector2.ZERO
	else:
		apply_movement(input_direction)
	
	update_animation()
	_apply_acid_tint()
	_apply_berserk_outline()

	if is_recovering_stamina:
		recover_stamina(delta)

	move_and_slide()


# ───────────── Input ─────────────
func get_input_direction() -> Vector2:
	return Input.get_vector("left", "right", "up", "down")


func can_start_dash() -> bool:
	return Input.is_action_just_pressed("dash") \
		and dash_cooldown_timer.is_stopped() \
		and (state == States_enum.IDLE || state == States_enum.WALK)

func can_start_attack() -> bool:
	return Input.is_action_just_pressed("attack") \
		and attack_cooldown_timer.is_stopped() \
		and (state == States_enum.IDLE || state == States_enum.WALK)


# ───────────── Movimento ─────────────
func apply_movement(input_direction: Vector2) -> void:
	if input_direction.is_zero_approx():
		state = States_enum.IDLE
		velocity = Vector2.ZERO
		dust_particles.emitting = false
		return
	state = States_enum.WALK
	last_move_direction = input_direction.normalized()
	velocity = last_move_direction * SPEED * move_speed_multiplier
	dust_particles.emitting = true
	update_hitbox_rotation()


func set_acid_slow(active: bool) -> void:
	if active:
		_acid_slow_count += 1
	else:
		_acid_slow_count = maxi(_acid_slow_count - 1, 0)
	move_speed_multiplier = 0.7 if _acid_slow_count > 0 else 1.0
	_apply_acid_tint()

func _apply_acid_tint() -> void:
	if _hurt_flash != null and _hurt_flash.is_running():
		return
	visual.modulate = _body_tint()

func _body_tint() -> Color:
	return ACID_FILTER if _acid_slow_count > 0 else Color.WHITE

func _apply_berserk_outline() -> void:
	if _ruby_flash != null and _ruby_flash.is_running():
		return
	if not berserk_active:
		return
	_set_outline(_rest_outline())

func _rest_outline() -> Color:
	if not berserk_active or max_health <= 0:
		return Color.WHITE
	var lost := clampf(1.0 - float(health) / float(max_health), 0.0, 1.0)
	return Color.WHITE.lerp(BERSERK_OUTLINE, lerpf(0.35, 1.0, lost))

func _set_outline(color: Color) -> void:
	if _body_material == null:
		return
	_body_material.set_shader_parameter("outline_color", color)

func _flash_ruby_outline() -> void:
	if _ruby_flash != null:
		_ruby_flash.kill()
	_set_outline(RUBY_OUTLINE)
	_ruby_flash = create_tween()
	_ruby_flash.tween_method(_mix_ruby_outline, 0.0, 1.0, 0.12)

func _mix_ruby_outline(amount: float) -> void:
	_set_outline(RUBY_OUTLINE.lerp(_rest_outline(), amount))

func _ruby_equipped() -> bool:
	return equipped_charm != null and equipped_charm.name_code == "ruby-ring"

func _arm_ruby(before: int) -> void:
	if not _ruby_equipped():
		_clear_ruby()
		return
	var lost := before - health
	if lost <= 0:
		return
	_ruby_left = lost
	_ruby_cap = before
	_ruby_step = maxi(roundi(float(lost) * equipped_charm.numeric_buff), 1)

func _clear_ruby() -> void:
	_ruby_left = 0
	_ruby_cap = 0
	_ruby_step = 0

func _repay_ruby() -> void:
	if _ruby_left <= 0 or not _ruby_equipped():
		return
	if not health_bar.has_wound_trail():
		_clear_ruby()
		return
	var room := _ruby_cap - health
	if room <= 0:
		_clear_ruby()
		return
	var gain := mini(_ruby_step, mini(_ruby_left, room))
	if gain <= 0:
		return
	health = mini(health + gain, max_health)
	_ruby_left -= gain
	health_bar.set_health_keep_trail(health)
	_flash_ruby_outline()
	if _ruby_left <= 0:
		_clear_ruby()


# ───────────── Dash ─────────────
func start_dash(input_direction: Vector2) -> void:
	if stamina <= 0:
		stamina_bar.refuse()
		return
	if input_direction.is_zero_approx():
		# Parado: recua para trás
		dash_direction = -last_move_direction
		animate_dash = 2
	else:
		last_move_direction = input_direction.normalized()
		dash_direction = last_move_direction
		animate_dash = 1
	

	reduce_stamina(DASH_COST)
	state = States_enum.DASH
	dust_particles.emitting = false
	set_collision_mask_value(4, false)
	update_hurtbox_collision()
	dash_timer.start()
	dash_cooldown_timer.start()

func apply_dash(delta: float) -> void:
	velocity = dash_direction * SPEED * DASH_POWER
	if animate_dash == 1:
		body_sprite.rotate(DASH_ROTATION_SPEED * delta)
	elif animate_dash == 2:
		body_sprite.scale = Vector2(1.25, 0.75)

func finish_dash() -> void:
	state = States_enum.IDLE
	animate_dash = 0
	set_collision_mask_value(4, true)
	update_hurtbox_collision()
	body_sprite.rotation = 0.0
	body_sprite.scale = Vector2.ONE

# ───────────── Ataque  ─────────────
func attack() -> void:
	if stamina <= 0:
		stamina_bar.refuse()
		return
	hit_targets.clear()          # novo golpe, lista zerada
	update_hitbox_rotation()
	play_animation("attack", last_move_direction)
	swing_sword.play()
	reduce_stamina(ATTACK_COST)
	state = States_enum.ATTACK
	dust_particles.emitting = false
	#update_hurtbox_collision()
	attack_cooldown_timer.start()

func get_attack_damage() -> int:
	if not berserk_active:
		return ATTACK_DAMAGE
	var health_lost := 1.0 - float(health) / max_health   # 0.0 a 1.0
	var bonus := clampf(health_lost, 0.0, 1.0)            # teto de +100%
	return roundi(ATTACK_DAMAGE * (1.0 + bonus))

# ───────────── Animação ─────────────
func update_animation() -> void:
	if state == States_enum.ATTACK or state == States_enum.HEAL:
		return
	var prefix := "walk" if state == States_enum.WALK else "idle"
	play_animation(prefix, last_move_direction)


func play_animation(prefix: String, facing: Vector2) -> void:
	var suffix: String

	# Horizontal tem prioridade; senão cima/baixo
	if not is_zero_approx(facing.x):
		if facing.x > 0:
			suffix = "_right"
			_set_layer_order(suffix, [shield_sprite, body_sprite, sword_sprite])
		else:
			suffix = "_left"
			_set_layer_order(suffix, [sword_sprite, body_sprite, shield_sprite])
	elif facing.y < 0:
		suffix = "_up"
		_set_layer_order(suffix, [sword_sprite, shield_sprite, body_sprite])
	else:
		suffix = "_down"
		_set_layer_order(suffix, [body_sprite, sword_sprite, shield_sprite])

	var anim := prefix + suffix

	for s in sprites:
		s.flip_h = false
		if not s.sprite_frames.has_animation(anim):
			continue # ex: escudo sem animação de heal
		if s.animation != anim or not s.is_playing():
			s.play(anim)


# ───────────── Invencibilidade / Hurtbox ─────────────
func start_invencibility() -> void:
	is_invencible = true
	invencible_timer.start()
	update_hurtbox_collision()


func finish_invencibility() -> void:
	is_invencible = false
	update_hurtbox_collision()


func update_hurtbox_collision() -> void:
	var should_be_off := is_invencible or state == States_enum.DASH
	hurtbox.set_collision_mask_value(2, not should_be_off)


# ───────────── Vida ─────────────
var _hurt_flash: Tween

func reduce_health(dmg: int, invincible := true) -> void:
	if _dead:
		return
	if invincible:
		start_invencibility()
	var before := health
	health = maxi(health - dmg, 0)
	_flash_hurt()
	blood_particles_2d.restart()
	health_bar.health = health
	if health <= 0:
		_clear_ruby()
		die()
		return
	_arm_ruby(before)

func _flash_hurt() -> void:
	if _hurt_flash != null:
		_hurt_flash.kill()
	visual.modulate = Color(1, 0.35, 0.35)
	_hurt_flash = create_tween()
	_hurt_flash.tween_method(_mix_hurt_flash, 0.0, 1.0, 0.12)

func _mix_hurt_flash(amount: float) -> void:
	visual.modulate = Color(1, 0.35, 0.35).lerp(_body_tint(), amount)

func die() -> void:
	if _dead:
		return
	_dead = true
	velocity = Vector2.ZERO
	# if Checkpoint.active_point != null:
	# 	Checkpoint.respawn_world(self)
	# 	return
	# health = 100
	# health_bar.health = health
	hide_interaction()
	$CanvasLayer/DeathScreen.open()

func revive_at_checkpoint() -> void:
	_dead = false
	restore_vitals()
	velocity = Vector2.ZERO
	state = States_enum.IDLE
	is_invencible = false
	hide_interaction()
	update_hurtbox_collision()

func restore_vitals() -> void:
	clear_stuck_arrows()
	_clear_ruby()
	health = max_health
	health_bar.health = health
	stamina = max_stamina
	stamina_bar.stamina = stamina
	if has_flask:
		flask_charges = FLASK_CHARGES
		flasks.set_charges(flask_charges, true)

func clear_stuck_arrows() -> void:
	for node in get_tree().get_nodes_in_group("stuck_arrow"):
		node.queue_free()


# ───────────── Stamina ─────────────
func reduce_stamina(stm: int) -> void:
	is_recovering_stamina = false
	stamina = maxf(stamina - stm, 0.0)
	stamina_bar.stamina = stamina
	stamina_cooldown_timer.start()


func start_stamina_recovery() -> void:
	is_recovering_stamina = true


func recover_stamina(delta: float) -> void:
	stamina = minf(stamina + STAMINA_RECOVER_RATE * delta, max_stamina)
	stamina_bar.stamina = stamina
	if stamina >= max_stamina:
		is_recovering_stamina = false
		
func _input(event: InputEvent) -> void:
	var pad := false
	if event is InputEventJoypadButton:
		pad = true
	elif event is InputEventJoypadMotion:
		if abs(event.axis_value) < 0.4:
			return
		pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		pad = false
	else:
		return
	if pad == _using_pad:
		return
	_using_pad = pad
	_apply_interact_icon()

func _apply_interact_icon() -> void:
	interaction_key.texture = KEY_A if _using_pad else KEY_E

func show_interaction(text: String) -> void:
	_apply_interact_icon()
	interaction_label.text = text
	interaction_box.visible = true

func hide_interaction() -> void:
	interaction_box.visible = false

# ───────────── Heal ─────────────
func can_start_heal() -> bool:
	return Input.is_action_just_pressed("heal") \
		and flask_charges > 0 \
		and (state == States_enum.IDLE or state == States_enum.WALK)

func heal() -> void:
	flask_charges -= 1
	flasks.set_charges(flask_charges, true)
	state = States_enum.HEAL
	dust_particles.emitting = false
	play_animation("heal", last_move_direction)

func _on_item_collected(item: ItemData) -> void:
	if item.name_code != "health-flask":
		return
	has_flask = true
	flask_charges = FLASK_CHARGES
	flasks.set_charges(flask_charges, true)
	story.open("The Flask", FLASK_BODY, "Keep", _close_story)

func _show_intro() -> void:
	if _intro_shown:
		return
	_intro_shown = true
	if DreamCycle.cycle == 0:
		story.open("The Dreamer", INTRO_BODY, "Continue", _close_story)
	else:
		story.open("The Dream Returns", _return_body(), "Continue", _close_story)

func _close_story() -> void:
	get_tree().paused = false

func _return_body() -> String:
	var vida := roundi((DreamCycle.health_multiplier() - 1.0) * 100.0)
	var dano := roundi((DreamCycle.damage_multiplier() - 1.0) * 100.0)
	return RETURN_BODY + "\n\nDream %d. They bear %d%% more life, and their blows hurt %d%% more." % [DreamCycle.cycle, vida, dano]

func _ending_body() -> String:
	var next := DreamCycle.cycle + 1
	var vida := roundi((DreamCycle.health_multiplier(next) - 1.0) * 100.0)
	var dano := roundi((DreamCycle.damage_multiplier(next) - 1.0) * 100.0)
	return ENDING_BODY + "\n\nIn the next dream, their life sits %d%% above the first, and their damage %d%% above." % [vida, dano]

func show_ending() -> void:
	if _ending_shown:
		return
	_ending_shown = true
	story.open("The Quiet Veil", _ending_body(), "Dream Again", _dream_again)

func _dream_again() -> void:
	DreamCycle.advance()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://levels/main.tscn")

func update_hitbox_rotation() -> void:
	if not is_zero_approx(last_move_direction.x):
		if last_move_direction.x > 0:
			hitbox.rotation = 0.0
			hitbox.scale = Vector2(1, 1)     # direita: normal
		else:
			hitbox.rotation = PI
			hitbox.scale = Vector2(1, -1)    # esquerda: rotação + flip
	elif last_move_direction.y < 0:
		hitbox.rotation = -PI / 2
		hitbox.scale = Vector2(1, -1)        # cima: rotação + flip
	else:
		hitbox.rotation = PI / 2
		hitbox.scale = Vector2(1, -1)        # baixo: rotação + flip



func _set_layer_order(chave: String, ordem: Array[Node2D]) -> void:
	# Evita reordenar a árvore toda vez que a função é chamada
	if chave == _curr_order:
		return
	_curr_order = chave
	for i in ordem.size():
		visual.move_child(ordem[i], i)


func _on_charm_equipped(charm: ItemData) -> void:
	_remove_charm_effects(equipped_charm)
	equipped_charm = charm
	_apply_charm_effects(charm)


func _apply_charm_effects(charm: ItemData) -> void:
	if charm == null:
		return
	if charm.name_code == "cloranth-shield":
		STAMINA_RECOVER_RATE *= (1 + charm.numeric_buff)
		stamina_cooldown_timer.wait_time /= (1.0 + charm.numeric_buff)
		damage_style.bg_color = Color.YELLOW
		return
	elif charm.name_code == "berserk-plate":
		berserk_active = true
		return
	# example: speed += charm.speed_bonus


func _remove_charm_effects(charm: ItemData) -> void:
	if charm == null:
		return
	if charm.name_code == "cloranth-shield":
		STAMINA_RECOVER_RATE /= (1 + charm.numeric_buff)
		stamina_cooldown_timer.wait_time *= (1.0 + charm.numeric_buff)
		damage_style.bg_color = Color.WHITE
		return
	elif charm.name_code == "berserk-plate":
		berserk_active = false
		if _ruby_flash != null:
			_ruby_flash.kill()
		_set_outline(Color.WHITE)
		return
	elif charm.name_code == "ruby-ring":
		_clear_ruby()
		if _ruby_flash != null:
			_ruby_flash.kill()
		_set_outline(_rest_outline())
		return

func _on_body_animation_finished() -> void:
	hitbox.set_deferred("monitoring", false)
	match state:
		States_enum.ATTACK:
			hitbox.monitoring = false
		States_enum.HEAL:
			health = mini(health + HEAL_AMOUNT, max_health)
			health_bar.health = health
			health_bar.pulse()
	dust_particles.emitting = false
	state = States_enum.IDLE
	
func _on_body_frame_changed() -> void:
	var active := (state == States_enum.ATTACK) and (body_sprite.frame in HIT_FRAMES)
	hitbox.set_deferred("monitoring", active)

func _on_hitbox_area_entered(area: Area2D) -> void:
	var target := area.get_parent()   # a Hurtbox é filha direta do dummy
	if target in hit_targets or not target.has_method("take_damage"):
		return
	hit_targets.append(target)
	target.take_damage(get_attack_damage(), global_position)
	_repay_ruby()
