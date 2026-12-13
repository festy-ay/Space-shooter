extends CanvasLayer


# Set global variables to be used across scenes
var time_spent := 0
var difficulty := 1
var high_score := 0
var score := 0
var laser_speed := 600
var next_level := 20
var player_health := 5


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# code to import objects
	#________________________

# wait for the intro:


	$Control/Label.text = "Game time: %smins\nPress 'Enter' or click the pause icon to pause the game" #{(self.time_spent / 1000) / 60:.2f}


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_pressed() -> void:
	# To pause the game
	get_tree().paused = true

	# To resume the game
	get_tree().paused = false
