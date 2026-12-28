extends ColorRect


@onready var label: Label = $Label

var red = 1
var blue = 1
var green = 1
var decrease_r = true
var decrease_g = true
var decrease_b = true
var node_rotation: float = 0
var start := false


func _ready() -> void:
	$"../Button".restart.connect(active)
	print('ready')


func active():
	start = not start


func _physics_process(delta: float) -> void:
	if start:
		red += -randf_range(0.1, 1.0) * delta if decrease_r else randf_range(0.1, 1.0) * delta
		green += -randf_range(0.1, 1.0) * delta if decrease_g else randf_range(0.1, 1.0) * delta
		blue += -randf_range(0.1, 1.0) * delta if decrease_b else randf_range(0.1, 1.0) * delta

		node_rotation += 10 * delta

		if red <= 0.2: decrease_r = false; print('using')
		elif red >= 1: decrease_r = true
		if green <= 0.2: decrease_g = false
		elif green >= 1: decrease_g = true
		if blue <= 0.2: decrease_b = false
		elif blue >= 1: decrease_b = true

		label.label_settings.shadow_color = Color(red, green, blue, 0.6)
		label.label_settings.shadow_offset = Vector2(2,0).rotated(node_rotation)

		$Control/AnimatedSprite2D.material.set_shader_parameter('color', Color(red, green, blue))
 
