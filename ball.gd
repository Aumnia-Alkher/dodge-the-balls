# Ball.gd
# This script controls the behavior of a single ball.

extends Area2D

# This signal will be sent to the Main scene when the mouse touches the ball.
signal hit_player

var direction: Vector2 = Vector2.ZERO
var speed: float = 300.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	# Add this ball to the "balls" group. This helps us delete all balls on restart.
	add_to_group("balls")
	
	sprite.modulate = Color(randf(), randf(), randf())
	
	# This is a 50% variance between min size and max size
	var random_scale: float = randf_range(0.75, 1.25)
	scale = Vector2(random_scale, random_scale)

func _process(delta: float) -> void:
	position += direction * speed * delta

# This function is called automatically when the ball leaves the screen.
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

# This function is called automatically when the mouse enters the ball's shape.
func _on_mouse_entered() -> void:
	emit_signal("hit_player")
