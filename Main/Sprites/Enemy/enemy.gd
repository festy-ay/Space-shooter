extends Spaceship


func _ready() -> void:
	super()
	rotate(PI)


func _process(delta: float) -> void:
	if global_position.x != Global.pla
