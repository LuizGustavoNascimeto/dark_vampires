extends Node

var cycle := 0

func health_multiplier() -> float:
	return 1.0 + 0.4 * cycle

func damage_multiplier() -> float:
	return 1.0 + 0.25 * cycle

func advance() -> void:
	cycle += 1
