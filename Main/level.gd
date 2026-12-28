extends Node2D


var laser_scene: PackedScene = preload("res://Sprites/Laser/laser.tscn")
var meteor_scene: PackedScene = preload("res://Sprites/Meteor/meteor.tscn")
var orb_scene: PackedScene = preload("res://Sprites/Orb/orb.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await Global.done
	$FallingObjects.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	Global.event_change.connect(_on_global_event_change)
	Global


func _on_global_event_change() -> void:
	$FallingObjects/Meteors/MeteorSpawnTimer.wait_time = Global.meteor_event
	$FallingObjects/Orb/OrbSpawnTimer.wait_time = Global.orb_event


func _on_player_laser(pos: Vector2, shooter: CharacterBody2D) -> void:
	var laser = laser_scene.instantiate()
	laser.position = pos
	laser.shooter = shooter
	$Lasers.add_child(laser)


func _on_meteor_spawn_timer_timeout() -> void:
	var meteor = meteor_scene.instantiate()
	meteor.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$FallingObjects/Meteors.add_child(meteor)


func _on_orb_spawn_timer_timeout() -> void:
	var orb = orb_scene.instantiate()
	orb.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$FallingObjects/Orb.add_child(orb)
