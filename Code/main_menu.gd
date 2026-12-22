extends Node2D

@onready var timer: Timer = $Timer
@onready var settings_panel: Control = $CanvasLayer/Settings

@export var food_scenes: Array[PackedScene] = []
@export var trash_scenes: Array[PackedScene] = []
@export_range(0.0, 1.0) var trash_chance: float = .1
@export var spawn_margin: float = 50
@export var spawn_y: float = -50

var settings_open := false
var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	settings_panel.close_requested.connect(close_settings)
	settings_panel.position = Vector2(
		(get_viewport_rect().size.x - settings_panel.size.x) / 2.0,
		get_viewport_rect().size.y)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	var screen_width: float = get_viewport_rect().size.x
	var random_x: float = randf_range(spawn_margin, screen_width - spawn_margin)
	var scene: PackedScene = null
	if not trash_scenes.is_empty() and randf() < trash_chance:
		scene = trash_scenes.pick_random()
	elif not food_scenes.is_empty():
		scene = food_scenes.pick_random()
		
	if scene == null:
		return
		
	var item = scene.instantiate()
	item.position = Vector2(random_x, spawn_y)
	add_child(item)

func open_settings() -> void:
	if settings_open:
		return
	settings_open = true
	var center: Vector2 = (get_viewport_rect().size - settings_panel.size) / 2
	_slide_to(center)
	
func close_settings() -> void:
	if not settings_open:
		return
	settings_open = false
	var off_screen := Vector2(settings_panel.position.x, get_viewport_rect().size.y)
	_slide_to(off_screen)
	
func _slide_to(target: Vector2) -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(settings_panel, "position", target, 0.5)


func _on_button_2_pressed() -> void:
	open_settings()



func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/root.tscn")
