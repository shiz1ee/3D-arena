extends CharacterBody3D


const SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 8.0
const GRAVITY = 30.0
const DEATH_HEIGHT = -10.0
const NORMAL_FOV = 75.0
const SPRINT_FOV = 85.0
const FOV_SPEED = 8.0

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
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	
	var target_fov = NORMAL_FOV
	
	if Input.is_action_pressed("sprint") and direction.length() > 0:
		target_fov = SPRINT_FOV
	%Camera3D.fov = lerpf(
		%Camera3D.fov,
		target_fov,
		1.0 - exp(-FOV_SPEED * delta)
	)
	
	
	velocity.y -= GRAVITY * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	move_and_slide()

	if Input.is_action_just_pressed("shoot"):
		shoot_bullet()

func shoot_bullet():
	const BULLET_3D = preload("uid://3mfvaiv0rjuq")
	var new_bullet = BULLET_3D.instantiate()
	%Marker3D.add_child(new_bullet)
	
	new_bullet.global_transform = %Marker3D.global_transform
