extends CanvasLayer


# Set global variables to be used across scenes
var time_spent := 0
var difficulty := 1
var high_score := 0
var score := 0
var laser_speed := 600
var next_level := 20
var player_health := 5
var reference_time: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# code to import assets
	#________________________

	# wait for the intro
	$Intro.intro()

	$Control/Label.text = "Game time: %smins\nPress 'Enter' or click the pause icon to pause the game" % (round(((time_spent / 1000) / 60) * 100) / 100)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_spent = Time.get_ticks_msec() - reference_time
	

func _on_button_pressed() -> void:
	# To pause the game
	get_tree().paused = true

	# To resume the game
	get_tree().paused = false


func _on_intro_through() -> void:
	set_deferred('$Control.process_mode', PROCESS_MODE_ALWAYS)
	reference_time = Time.get_ticks_msec()
