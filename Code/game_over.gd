extends Control

@onready var retry: Button = $Buttons/Retry
@onready var Menu: Button = $Buttons/Menu
@onready var final_score: Label = $Score

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
 


func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()


func set_score(score: int) -> void:
	final_score.text = "Score: " + str(score)
