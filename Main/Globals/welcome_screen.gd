extends ColorRect


var frame := true


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if frame:
		$TextureRect.visible = true
		$TextureRect2.visible = false
	else:
		$TextureRect.visible = false
		$TextureRect2.visible = true


func _on_timer_timeout() -> void:
	frame = not frame
