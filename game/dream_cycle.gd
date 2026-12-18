extends Node

var cycle := 0

func health_multiplier(at_cycle: int = -1) -> float:
	var n := cycle if at_cycle < 0 else at_cycle
	return 1.0 + 0.4 * n

func damage_multiplier(at_cycle: int = -1) -> float:
	var n := cycle if at_cycle < 0 else at_cycle
	return 1.0 + 0.25 * n

func advance() -> void:
	cycle += 1
