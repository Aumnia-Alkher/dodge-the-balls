extends Node

const ball_scene = preload("res://ball.tscn")

var score: int = 0
var game_over: bool = false
var screen_size: Vector2

#region Difficulty Variables
# We calculate speed based on screen size.
var base_ball_speed: float
var ball_speed_scale: float = 1.0

# Start at 2 balls per second (1.0 / 2.0 = 0.5s wait time)
var base_spawn_rate: float = 2.0 
var spawn_rate_scale: float = 1.0
#endregion

@onready var score_label: Label = $ScoreLabel
@onready var game_over_screen: CanvasLayer = $CanvasLayer
@onready var final_score_label: Label = $CanvasLayer/VBoxContainer/FinalScoreLabel
@onready var score_timer: Timer = $ScoreTimer
@onready var ball_spawn_timer: Timer = $BallSpawnTimer
@onready var spawn_location: PathFollow2D = $SpawnPath/SpawnLocation


func _ready() -> void:
	screen_size = get_tree().root.size
	base_ball_speed = screen_size.x / 10.0
	
	randomize()
	start_game()

func start_game() -> void:
	# Reset all game variables to their defaults.
	score = 0
	game_over = false
	ball_speed_scale = 1.0
	spawn_rate_scale = 1.0
	
	score_label.text = "Score: 0"
	game_over_screen.hide()
	score_label.show()
	
	score_timer.start()
	ball_spawn_timer.wait_time = 1.0 / (base_spawn_rate * spawn_rate_scale)
	ball_spawn_timer.start()
	
	# Remove any balls left over from the previous game
	get_tree().call_group("balls", "queue_free")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		show_game_over()
	if game_over and event is InputEventMouseButton and event.pressed:
		start_game()

func spawn_ball() -> void:
	var ball = ball_scene.instantiate() as Area2D # Cast to Area2D
	
	#  Pick a random spot on the SpawnPath
	spawn_location.progress_ratio = randf()
	ball.position = spawn_location.position
	
	# Calculate its direction aiming towards the center of the screen
	# with some randomness so they don't all go to the exact center.
	var target_pos: Vector2 = screen_size / 2
	target_pos.x += randf_range(-screen_size.x * 0.3, screen_size.x * 0.3)
	target_pos.y += randf_range(-screen_size.y * 0.3, screen_size.y * 0.3)
	
	ball.direction = (target_pos - ball.position).normalized()
	ball.speed = base_ball_speed * ball_speed_scale
	
	ball.connect("hit_player", _on_ball_hit_player)
	add_child(ball)

func show_game_over() -> void:
	if game_over: # Make sure this only runs once
		return
		
	game_over = true
	score_timer.stop()
	ball_spawn_timer.stop()
	
	final_score_label.text = "Final Score: %s" % score
	game_over_screen.show()
	score_label.hide()


func _on_score_timer_timeout() -> void:
	score += 1
	score_label.text = "Score: %s" % score
	
	# Increase speed multiplier
	ball_speed_scale += 0.02
	# Increase spawn rate
	spawn_rate_scale += 0.01
	# Update the spawn timer to be faster
	ball_spawn_timer.wait_time = 1.0 / (base_spawn_rate * spawn_rate_scale)

func _on_ball_spawn_timer_timeout() -> void:
	spawn_ball()

func _on_ball_hit_player() -> void:
	show_game_over()
