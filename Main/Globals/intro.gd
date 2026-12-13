extends Control

signal through()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = create_tween()
	tween.tween_property($TextureRect, 'modulate', 1, 2).from(0)
	await tween.finished
	tween.tween_property($TextureRect, 'modulate', 0, 2).from(1)
	await tween.finished
	tween.tween_property($Label, 'modulate', 1, 2).from(0)
	await tween.finished
	$Label/Indicator.visible = true
	if Input.is_action_just_pressed('attack'):
		through.emit()
		queue_free()
