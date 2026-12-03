extends CharacterBody3D


const SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 8.0
const GRAVITY = 30.0
const DEATH_HEIGHT = -10.0
const NORMAL_FOV = 75.0
const SPRINT_FOV = 85.0
const FOV_SPEED = 8.0
const COYOTE_TIME = 0.12
const JUMP_BUFFER_TIME = 0.15
const ACCELERATION = 35.0
const DECELERATION = 45.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

func _ready():
	add_to_group("player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * 0.2
		%Camera3D.rotation_degrees.x -= event.relative.y * 0.2
		%Camera3D.rotation_degrees.x = clamp(
			%Camera3D.rotation_degrees.x, -80.0, 80.0
		)
	elif event.is_action_pressed("Esc"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float):
	if global_position.y < DEATH_HEIGHT:
		GameState.reset_run()
		get_tree().call_deferred("reload_current_scene")
		return
	
	var input_direction_2D = Input.get_vector(
		 "move_left", "move_right","move_forward","move_back"
	)
	var input_direction_3D = Vector3(
		input_direction_2D.x, 0.0, input_direction_2D.y
	)
	var direction = transform.basis * input_direction_3D
	
	var current_speed  = SPEED
	
	if Input.is_action_pressed("sprint"):
		current_speed = SPRINT_SPEED
	
	var target_velocity = direction * current_speed
	var movement_rate = ACCELERATION
	
	if direction.is_zero_approx():
		movement_rate = DECELERATION
	
	velocity.x = move_toward(
		velocity.x, target_velocity.x, movement_rate * delta
	)
	velocity.z = move_toward(
		velocity.z, target_velocity.z, movement_rate * delta
	)
	
	var target_fov = NORMAL_FOV
	
	if Input.is_action_pressed("sprint") and direction.length() > 0:
		target_fov = SPRINT_FOV
	%Camera3D.fov = lerpf(
		%Camera3D.fov,
		target_fov,
		1.0 - exp(-FOV_SPEED * delta)
	)
	
	
	velocity.y -= GRAVITY * delta
	
	# Coyote time
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else: 
		coyote_timer = maxf(coyote_timer - delta, 0.0)
	
	#jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else: 
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	
	# Execute jump
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
	
	move_and_slide()

	if Input.is_action_just_pressed("shoot"):
		shoot_bullet()

func shoot_bullet():
	const BULLET_3D = preload("uid://3mfvaiv0rjuq")
	var new_bullet = BULLET_3D.instantiate()
	%Marker3D.add_child(new_bullet)
	
	new_bullet.global_transform = %Marker3D.global_transform

func spawn_at(spawn_transform: Transform3D) -> void:
	global_transform = spawn_transform
	velocity = Vector3.ZERO
	
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	
	%Camera3D.rotation_degrees.x = 0.0
	%Camera3D.fov = NORMAL_FOV
	
	reset_physics_interpolation()
