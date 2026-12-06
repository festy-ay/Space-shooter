extends CharacterBody2D

signal laser
var mouse: bool = true
var can_laser: bool = true
const SPEED = 300.0

#@onready var camera: Camera2D = $Camera2D
#
#func _ready() -> void:
	#camera.top_level = true   # detach from parent transform
	#var vh: float = get_viewport_rect().size.y
	#camera.position = Vector2(global_position.x, global_position.y + (vh * 0.5 - 50.0))
	#camera.make_current()
	#camera.global_position.x = global_position.x  # follow X only

func _process(_delta: float) -> void:

	# input
	var direction := Input.get_axis("left", "right")
	var mouse_pos: Vector2 = get_global_mouse_position()
	if direction:
		velocity.x = direction * SPEED; mouse = false; move_and_slide()
	elif round(mouse_pos.x/50) == round(global_position.x/50) or mouse:
		global_position.x = mouse_pos.x; mouse = true

	# laser shooting input
	if Input.is_action_pressed("attack") and can_laser:
		can_laser = false; $LaserCooldownTimer.start(); laser.emit()


func _on_timer_timeout() -> void:
	can_laser = true
