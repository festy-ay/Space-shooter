extends ColorRect


@onready var label: Label = $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().paused = true
	pass # Replace with function body.



#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass

var red = 1
var blue = 1
var green = 1
var decrease = true
var node_rotation: float = 0

func _physics_process(delta: float) -> void:
	if get_tree().paused == true:
		red += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta
		blue += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta
		green += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta

		node_rotation += 10 * delta

		if red <= 0: decrease = false
		elif red >= 1: decrease = true

		label.label_settings.shadow_color = Color(red, blue, green, 0.6)
		label.label_settings.shadow_offset = Vector2(1,0).rotated(node_rotation)
 
