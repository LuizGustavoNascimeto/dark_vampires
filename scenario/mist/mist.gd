extends ParallaxBackground

@export_range(0.0, 1.0, 0.01) var density := 0.45

func _ready() -> void:
	var rect := $ParallaxLayer/ColorRect as ColorRect
	var source := rect.material as ShaderMaterial
	if source == null:
		return
	var mat := source.duplicate() as ShaderMaterial
	rect.material = mat
	mat.set_shader_parameter("density", density)
