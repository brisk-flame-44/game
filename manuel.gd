extends CharacterBody2D

@export var speed := 60.0
@export var repath_rate := 0.12
@export var catch_distance := 16.0
@export var stop_when_caught := true

# Stuck detection / recovery
@export var stuck_time_to_unstick := 1.0   # <-- only unstick after 1 second stuck
@export var stuck_speed_cutoff := 2.0      # if real speed below this, consider "not moving"
@export var unstuck_push := 20.0           # pixels to push away when unsticking

@onready var agent: NavigationAgent2D = $NavigationAgent2D

var player: Node2D
var t := 0.0
var caught := false

var stuck_time := 0.0
var last_pos := Vector2.ZERO

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	print("NPC found player? ", player)

	agent.path_desired_distance = 2.0
	agent.target_desired_distance = 4.0

	last_pos = global_position

func _physics_process(delta: float) -> void:
	if player == null:
		return

	if caught and stop_when_caught:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Repath
	t -= delta
	if t <= 0.0:
		agent.target_position = player.global_position
		t = repath_rate

	# If no nav path exists, stop
	if not agent.is_target_reachable():
		velocity = Vector2.ZERO
		move_and_slide()
		_reset_stuck_tracking()
		return

	# Follow nav path
	var next_pos := agent.get_next_path_position()
	var to_next := next_pos - global_position

	if to_next.length() > 1.0:
		velocity = to_next.normalized() * speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	# -------- STUCK DETECTION --------
	# "Trying to move" but "not actually moving"
	var trying_to_move := velocity.length() > 0.1
	var actually_slow := get_real_velocity().length() < stuck_speed_cutoff

	if trying_to_move and actually_slow:
		stuck_time += delta
	else:
		stuck_time = 0.0
		last_pos = global_position

	# Only unstick if stuck for > 1 second
	if stuck_time >= stuck_time_to_unstick:
		_unstick()
		stuck_time = 0.0
		t = 0.0  # force immediate repath

	# Catch once
	if not caught and global_position.distance_to(player.global_position) <= catch_distance:
		caught = true
		print("CAUGHT!")
		get_tree().paused = true
		
		

func _unstick() -> void:
	# Use collision normals if available to push away from walls
	var push_dir := Vector2.ZERO
	var n := get_slide_collision_count()

	if n > 0:
		for i in range(n):
			push_dir += get_slide_collision(i).get_normal()

	if push_dir.length() < 0.01:
		# Fallback: push in a random direction
		push_dir = Vector2.RIGHT.rotated(randf() * TAU)

	global_position += push_dir.normalized() * unstuck_push
	velocity = Vector2.ZERO

func _reset_stuck_tracking() -> void:
	stuck_time = 0.0
	last_pos = global_position
