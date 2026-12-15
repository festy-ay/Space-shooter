extends Control


signal done
var reduce_a := false
var alpha := 0.0
var finished := false


func _ready() -> void:
	await $TextureRect.done
	var tween = create_tween()
	$VBoxContainer.visible = true
	tween.tween_property($VBoxContainer, 'modulate', Color(1,1,1,1), 2).from(Color(1,1,1,0))
	await tween.finished
	$Indicator.visible = true
	finished = true


func _process(_delta: float) -> void:
	if not finished:
		return
	if Input.is_action_just_pressed("attack"):
		done.emit()
		queue_free()
