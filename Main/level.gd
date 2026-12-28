extends Node2D


var laser_scene: PackedScene = preload("res://Sprites/Laser/laser.tscn")
var meteor_scene: PackedScene = preload("res://Sprites/Meteor/meteor.tscn")
var orb_scene: PackedScene = preload("res://Sprites/Orb/orb.tscn")
var enemy_scene: PackedScene = preload("res://Sprites/Enemy/enemy.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await Global.done
	$FallingObjects.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	Global.event_change.connect(_on_global_event_change)
	Global.add_enemy.connect(_on_global_add_enemy)


func _on_global_event_change() -> void:
	$FallingObjects/Meteors/MeteorSpawnTimer.wait_time = Global.meteor_event
	$FallingObjects/Orb/OrbSpawnTimer.wait_time = Global.orb_event


func _on_player_laser(pos: Vector2, shooter: CharacterBody2D, reverse_direction: bool = false) -> void:
	var laser = laser_scene.instantiate()
	laser.position = pos
	laser.shooter = shooter
	laser.reverse_direction = reverse_direction
	$Lasers.add_child(laser)


func _on_meteor_spawn_timer_timeout() -> void:
	var meteor = meteor_scene.instantiate()
	meteor.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$FallingObjects/Meteors.add_child(meteor)


func _on_orb_spawn_timer_timeout() -> void:
	var orb = orb_scene.instantiate()
	orb.position = Vector2(randf_range(0, get_viewport_rect().size.x), -100)
	$FallingObjects/Orb.add_child(orb)


func _on_global_add_enemy(health, level) -> void:
	var enemy = enemy_scene.instantiate()
	enemy.health = health
	enemy.level = level
	enemy.laser.connect(_on_player_laser)
	$FallingObjects/Enemies.add_child(enemy)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed('ui_cancel'):
		hide()
