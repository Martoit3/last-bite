extends Area2D

signal collected (points: int)
signal missed

@export var fall_gravity: float = 250
@export var score_value: int = 10


var velocity_y: float = 0.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("falling")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	velocity_y += fall_gravity * delta
	position.y += velocity_y * delta
	



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit(score_value)
		queue_free()
	elif body.is_in_group("killbox"):
		missed.emit()
		queue_free()
