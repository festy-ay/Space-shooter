extends ColorRect
## Drives the space background shader. Attach this to the ColorRect that has the ShaderMaterial.

@export var scroll_speed := 0.05    # SCROLL_SPEED from the pygame version
@export var idle_boost := 15.0      # background speed multiplier normally...
@export var accel_boost := 55.0     # ...and while the player accelerates (15 + 40)
@export var random_seed := true     # new sky every run; untick it and set `seed` in the material for a fixed sky

var accelerating := false           # set this from your player script
var _time := 0.0
var _scroll := Vector2.ZERO
var _mat: ShaderMaterial

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE      # don't swallow clicks and taps meant for the game
	_mat = material as ShaderMaterial
	if random_seed:
		_mat.set_shader_parameter("seed", randi() % 1000000)
	resized.connect(_update_size)
	_update_size()

func _update_size() -> void:
	_mat.set_shader_parameter("rect_size", size)

func _process(delta: float) -> void:
	_time += delta
	_scroll.y += scroll_speed * (accel_boost if accelerating else idle_boost) * delta
	_mat.set_shader_parameter("game_time", _time)
	_mat.set_shader_parameter("scroll", _scroll)
	
	if Input.is_action_pressed("accelerate"): accelerating = true
	else: accelerating = false
