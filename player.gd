extends CharacterBody2D

const SPEED := 100.0

func _physics_process(delta: float) -> void:
	# Build a 2D input vector (x = left/right, y = up/down)
	var input_dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)

	# Normalize so diagonals aren't faster
	if input_dir.length() > 0:
		input_dir = input_dir.normalized()

	velocity = input_dir * SPEED
	move_and_slide()
