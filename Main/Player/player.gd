extends CharacterBody2D


signal laser(pos: Vector2)
var mouse: bool = true
var can_laser: bool = false
const SPEED := 300.0


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()
	await Global.done
	$LaserCooldownTimer.set_deferred('process_mode', PROCESS_MODE_INHERIT)

func _on_viewport_resized() -> void:
	var vh: float = get_viewport_rect().size.y
	global_position.y = vh - 30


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
		can_laser = false; laser.emit($LaserStartPositions/Marker2D.global_position)

	# accelerating
	if Input.is_action_pressed("accelerate"):
		$AnimatedSprite2D.play("accelerate")
	else: $AnimatedSprite2D.play("default")


func _on_laser_cooldown_timer_timeout() -> void:
	can_laser = true
