extends ProgressBar

@export var damage_delay := 0.5
@export var damage_reduce_rate := 400.0

@onready var timer = $Timer
@onready var damage_bar = $DamageBar

var health: int = 0 : set = _set_health
var is_health_reducing = false
var _keep_trail := false
var _pulse: Tween

func _ready() -> void:
	timer.wait_time = damage_delay

func _physics_process(delta: float) -> void:
	if is_health_reducing:
		reduce_damage_health(delta)

func _set_health(new_health):
	var prev_health = health
	health = min(max_value, new_health)
	self.value = health

	if health < prev_health:
		timer.start()
	elif _keep_trail:
		damage_bar.value = maxf(damage_bar.value, health)
	else:
		damage_bar.value = health


func init_health(_health):
	self.max_value = _health
	damage_bar.max_value = _health

	self.health = _health
	self.value = _health
	damage_bar.value = _health

func reduce_damage_health(delta: float) -> void:
	var tmp = maxf(damage_bar.value - damage_reduce_rate * delta, health)
	damage_bar.value = tmp
	if damage_bar.value <= health:
		is_health_reducing = false

func _on_timer_timeout() -> void:
	is_health_reducing = true

func has_wound_trail() -> bool:
	return damage_bar.value > float(health) + 0.01

func set_health_keep_trail(new_health: int) -> void:
	_keep_trail = true
	health = new_health
	_keep_trail = false

func pulse() -> void:
	if _pulse != null and _pulse.is_running():
		_pulse.kill()
	modulate = Color(1.35, 1.12, 1.12, 1.0)
	_pulse = create_tween()
	_pulse.tween_property(self, "modulate", Color.WHITE, 0.2)
