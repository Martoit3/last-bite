extends Node2D

@onready var timer: Timer = $SpawnTimer
@onready var scorelabel: Label = $Ui/Score
@onready var settings_panel: Control = $Ui/Settings
@onready var gameover_panel: Control = $Ui/GameOver
@onready var bitesfx: AudioStreamPlayer = $Sounds/Bite
@onready var wrongsfx: AudioStreamPlayer = $Sounds/Wrong


@export var food_scenes: Array[PackedScene] = []
@export var trash_scenes: Array[PackedScene] = []
@export var heart_scene: PackedScene
@export_range(0.0, 1.0) var heart_chance: float = 0.1
@export_range(0.0, 1.0) var trash_chance: float = 0.3
@export var spawn_margin: float = 50
@export var spawn_y: float = -50

var score: int = 0
var default_hearts: int = 4
var max_hearts: int = 4
var is_game_over: bool = false
var settings_open := false
var gameover_open := false
var tween: Tween


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_hearts(default_hearts)
	settings_panel.close_requested.connect(close_settings)
	settings_panel.position = Vector2(
		(get_viewport_rect().size.x - settings_panel.size.x) / 2.0,
		get_viewport_rect().size.y)
	gameover_panel.position = Vector2(
		(get_viewport_rect().size.x - settings_panel.size.x) / 2.0,
		get_viewport_rect().size.y)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Esc"):
		open_settings()
	if score >= 500:
		timer.wait_time = .8
	if score >= 1000:
		timer.wait_time = .6

func _on_spawn_timer_timeout() -> void:
	if is_game_over:
		return
	var screen_width: float = get_viewport_rect().size.x
	var random_x: float = randf_range(spawn_margin, screen_width - spawn_margin)
	
	if heart_scene != null and randf() < heart_chance and default_hearts != 4:
		var heart = heart_scene.instantiate()
		heart.position = Vector2(random_x, spawn_y)
		heart.collected.connect(increase_hearts)
		add_child(heart)
	elif not trash_scenes.is_empty() and randf() < trash_chance:
		var random_trash: PackedScene = trash_scenes.pick_random()
		var trash = random_trash.instantiate()
		trash.position = Vector2(random_x, spawn_y)
		trash.collected.connect(_on_trash_collected)
		add_child(trash)
	elif not food_scenes.is_empty():
		var random_scene: PackedScene = food_scenes.pick_random()
		var food = random_scene.instantiate()
		food.position = Vector2(random_x, spawn_y)
		food.collected.connect(_on_food_collected)
		food.missed.connect(decrease_hearts)
		add_child(food)

	
func _on_food_collected(points: int) -> void:
	score += points
	scorelabel.text = "Score: " + str(score)
	print("Score: ", score)
	play_randomized_bite()
		
func _on_trash_collected() -> void:
	score -= 20
	scorelabel.text = "Score: " + str(score)
	print("Hit Trash")
	play_randomized_wrong()

func decrease_hearts():
	if is_game_over:
		return
	default_hearts = max(default_hearts - 1, 0)
	set_hearts(default_hearts)
	if default_hearts == 0:
		game_over()

func increase_hearts():
	if is_game_over:
		return
	default_hearts = min(default_hearts + 1, max_hearts)
	set_hearts(default_hearts)

func set_hearts(num_of_hearts):
	$Ui/Hearts/TextureRect.size.x = 64 * num_of_hearts
	
func game_over():
	is_game_over = true
	timer.stop()
	get_tree().call_group("falling", "queue_free")
	print("Game Over")
	gameover_panel.set_score(score)
	open_gameover()
	
func open_settings() -> void:
	
	if settings_open:
		return
	settings_open = true
	get_tree().paused = true
	var center: Vector2 = (get_viewport_rect().size - settings_panel.size) / 2
	_slide_to(settings_panel, center)
	
func close_settings() -> void:
	if not settings_open:
		return
	settings_open = false
	var off_screen := Vector2(settings_panel.position.x, get_viewport_rect().size.y)
	_slide_to(settings_panel, off_screen)
	get_tree().paused = false
	
func _slide_to(panel: Control, target: Vector2) -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "position", target, 0.5)


func _on_settings_button_pressed() -> void:
	if settings_open or gameover_open == true:
		return
	open_settings()


func open_gameover() -> void:
	if gameover_open:
		return
	gameover_open = true
	var center: Vector2 = (get_viewport_rect().size - settings_panel.size) / 2
	_slide_to(gameover_panel, center)

func play_randomized_bite() -> void:
	bitesfx.pitch_scale = randf_range(.8, 1.2)
	bitesfx.play()
func play_randomized_wrong() -> void:
	wrongsfx.pitch_scale = randf_range(.8, 1.2)
	wrongsfx.play()
