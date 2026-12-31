extends CharacterBody3D

const WALK_SPEED := 3.4
const RUN_SPEED := 5.8
const CROUCH_SPEED := 1.65
const MOUSE_SENSITIVITY := 0.0018
var gravity := 18.0
var pitch := 0.0
var flashlight_on := true
var head: Node3D
var camera: Camera3D
var flashlight: SpotLight3D

func _ready() -> void:
	floor_snap_length = 0.25
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.75
	capsule.shape = shape
	capsule.position.y = 0.9
	add_child(capsule)
	head = Node3D.new()
	head.name = "Head"
	head.position.y = 1.58
	add_child(head)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.current = true
	camera.fov = 78
	head.add_child(camera)
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color(0.78, 0.86, 1.0)
	flashlight.light_energy = 3.4
	flashlight.spot_range = 24
	flashlight.spot_angle = 30
	flashlight.shadow_enabled = true
	camera.add_child(flashlight)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch = clampf(pitch - event.relative.y * MOUSE_SENSITIVITY, -1.35, 1.35)
		head.rotation.x = pitch
	if event.is_action_pressed("flashlight"):
		flashlight_on = not flashlight_on
		flashlight.visible = flashlight_on
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := CROUCH_SPEED if Input.is_action_pressed("crouch") else RUN_SPEED if Input.is_action_pressed("run") else WALK_SPEED
	if direction:
		velocity.x = move_toward(velocity.x, direction.x * speed, 16.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, 16.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0, 20.0 * delta)
	move_and_slide()
