extends Node2D


var laser_scene: PackedScene = preload("res://Other entities/Laser/laser.tscn")
var meteor_scene: PackedScene = preload("res://Other entities/Meteor/meteor.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Background/GameInfo.text = 'Player Health: %s' % $Player.health



func _on_player_laser(pos: Vector2) -> void:
	var laser = laser_scene.instantiate()
	laser.position = pos
	$Projectiles.add_child(laser)


func _on_meteor_event_timeout() -> void:
	var meteor = meteor_scene.instantiate()
	meteor.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$Meteors.add_child(meteor)


func _on_player_health_refresh() -> void:
	$Background/GameInfo.text = 'Player Health: %s' % $Player.health
