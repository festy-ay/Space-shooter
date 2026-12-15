extends TextureRect


signal done
var reduce_a := false
var alpha := 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	modulate = Color(1,1,1,alpha)
	if alpha <= 1 and not reduce_a: self.alpha += 0.4 * delta
	else:
		alpha -= 0.4 * delta
		reduce_a = true
	if alpha < 0:
		done.emit()
		queue_free()
