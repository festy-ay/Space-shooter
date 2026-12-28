extends Area2D
class_name Sprites


@export var speed: int
@export var hit_value: int


func _ready() -> void:
	Global.reset.connect(queue_free)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position.y += speed * delta
	if global_position.y > get_viewport_rect().size.y + 100:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if 'hit' in body:
		body.hit(hit_value)
	queue_free()

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func  hit():
	sprite.material.set_shader_parameter("progress", 1)
	await get_tree().create_timer(0.2).timeout
	sprite.material.set_shader_parameter("progress", 0)
