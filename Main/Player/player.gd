extends CharacterBody2D


signal laser(pos: Vector2)
var mouse: bool = true
var can_laser: bool = false
const SPEED := 300.0


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()
	await Global.done
	$LaserCooldownTimer.start(Global.laser_cooldown)
	if Global.damage_sound != null:
		$Damage.stream = Global.damage_sound

func _on_viewport_resized() -> void:
	var vh: float = get_viewport_rect().size.y
	global_position.y = vh - 30


func _process(_delta: float) -> void:
	# input
	var direction := Input.get_axis("ui_left", "ui_right")
	var mouse_pos: Vector2 = get_global_mouse_position()
	if direction:
		velocity.x = direction * SPEED; mouse = false; move_and_slide()
	elif round(mouse_pos.x/50) == round(global_position.x/50) or mouse:
		global_position.x = mouse_pos.x; mouse = true

	# accelerating
	if Input.is_action_pressed("accelerate") or Input.is_action_pressed('ui_up'):
		$AnimatedSprite2D.play("accelerate")
	else: $AnimatedSprite2D.play("default")

	# laser shooting input
	if can_laser and Input.is_action_pressed("attack"):
		can_laser = false
		laser.emit($LaserStartPositions/Marker2D.global_position)
		await get_tree().process_frame
		#print('laser ', can_laser)

	global_position.x = max(0, min(global_position.x, get_viewport_rect().size.x))


func _on_laser_cooldown_timer_timeout() -> void:
	can_laser = true
	$LaserCooldownTimer.start(Global.laser_cooldown)


func hit(value):
	Global.player_health += value
	$Damage.play()
