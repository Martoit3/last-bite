extends Area2D

signal collected

@export var fall_gravity: float = 100

var velocity_y: float = 0.0

func _ready() -> void:
	add_to_group("falling")

func _physics_process(delta: float) -> void:
	velocity_y += fall_gravity * delta
	position.y += velocity_y * delta
	



func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
	elif body.is_in_group("killbox"):
		queue_free()
