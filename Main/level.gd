extends Node2D


var laser_scene: PackedScene = preload("res://Sprites/Laser/laser.tscn")
var meteor_scene: PackedScene = preload("res://Sprites/Meteor/meteor.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await Global.done
	$Meteors.set_deferred('process_mode', PROCESS_MODE_INHERIT)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_laser(pos: Vector2) -> void:
	var laser = laser_scene.instantiate()
	laser.position = pos
	$Lasers.add_child(laser)


func _on_meteor_spawn_timer_timeout() -> void:
	var meteor = meteor_scene.instantiate()
	meteor.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$Meteors.add_child(meteor)
