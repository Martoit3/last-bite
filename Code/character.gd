extends CharacterBody2D

@export var speed: float = 300
@export var acceleration: float = 1500
@export var friction: float = 1500


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		
	
func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("Left", "Right")
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	
	var collision := move_and_collide(velocity * delta)
	if collision:
		var collider := collision.get_collider()
		if collider is StaticBody2D:
			velocity = Vector2. ZERO
