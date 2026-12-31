extends CharacterBody3D
class_name HorrorPlayer

@export var walk_speed := 3.4
@export var run_speed := 5.2
@export var crouch_speed := 1.65
@export var mouse_sensitivity := 0.0022
@export var acceleration := 13.0
@export var jump_velocity := 0.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var look_pitch := 0.0
var mobile_move := Vector2.ZERO
var mobile_run := false
var mobile_crouch := false
var mobile_flashlight := false
var flashlight_on := true
var is_hidden := false
var is_crouching := false
var health := 100
var damage_cooldown := 0.0
var camera: Camera3D
var lamp: SpotLight3D
var interact_ray: RayCast3D
var prompt_label: Label
var status_label: Label
var joystick_origin := Vector2.ZERO
var joystick_touch := -1
var joystick_value := Vector2.ZERO
var touch_look_id := -1

func _ready() -> void:
	name = "Player"
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.72
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.86
	add_child(collision)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.53, 0)
	camera.fov = 78.0
	camera.current = true
	add_child(camera)
	lamp = SpotLight3D.new()
	lamp.name = "Flashlight"
	lamp.light_color = Color(0.78, 0.86, 1.0)
	lamp.light_energy = 3.2
	lamp.spot_range = 19.0
	lamp.spot_angle = 31.0
	lamp.shadow_enabled = true
	camera.add_child(lamp)
	interact_ray = RayCast3D.new()
	interact_ray.target_position = Vector3(0, 0, -2.7)
	interact_ray.collide_with_areas = true
	interact_ray.enabled = true
	camera.add_child(interact_ray)
	_build_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 24)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-6, -14)
	layer.add_child(cross)
	prompt_label = Label.new()
	prompt_label.text = ""
	prompt_label.add_theme_font_size_override("font_size", 18)
	prompt_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.position = Vector2(-180, -92)
	prompt_label.size = Vector2(360, 42)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(prompt_label)
	status_label = Label.new()
	status_label.text = "AYUSH  •  NIGHT 01"
	status_label.position = Vector2(22, 18)
	status_label.add_theme_font_size_override("font_size", 15)
	layer.add_child(status_label)
	var help := Label.new()
	help.text = "WASD MOVE  •  SHIFT RUN  •  CTRL CROUCH  •  E INTERACT  •  F FLASHLIGHT"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	help.position = Vector2(18, -34)
	help.add_theme_font_size_override("font_size", 12)
	layer.add_child(help)
	var joystick_script = load("res://scripts/virtual_joystick.gd")
	var joystick: VirtualJoystick = joystick_script.new()
	joystick.name = "MovementJoystick"
	joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(22, -198)
	joystick.size = Vector2(176, 176)
	joystick.changed.connect(func(value: Vector2): mobile_move = value)
	layer.add_child(joystick)
	var mobile := HBoxContainer.new()
	mobile.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	mobile.position = Vector2(-390, -118)
	mobile.add_theme_constant_override("separation", 10)
	layer.add_child(mobile)
	for spec in [["LOOK", "look"], ["USE", "use"], ["LIGHT", "light"], ["RUN", "run"], ["HIDE", "hide"]]:
		var button := Button.new()
		button.text = spec[0]
		button.custom_minimum_size = Vector2(66, 58)
		button.add_theme_font_size_override("font_size", 12)
		mobile.add_child(button)
		button.button_down.connect(_mobile_button.bind(spec[1], true))
		button.button_up.connect(_mobile_button.bind(spec[1], false))

func _mobile_button(action: String, pressed: bool) -> void:
	match action:
		"use":
			if pressed: _interact()
		"light":
			if pressed: _toggle_flashlight()
		"run": mobile_run = pressed
		"hide": mobile_crouch = pressed

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			_rotate_view(event.relative * 1.25)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * mouse_sensitivity)
	look_pitch = clampf(look_pitch - delta.y * mouse_sensitivity, -1.35, 1.35)
	camera.rotation.x = look_pitch

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var input_2d := Vector2.ZERO
	input_2d.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	input_2d.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	input_2d += mobile_move
	input_2d = input_2d.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_2d.x, 0, input_2d.y)).normalized()
	var crouching := Input.is_key_pressed(KEY_CTRL) or mobile_crouch
	is_crouching = crouching
	if damage_cooldown > 0.0:
		damage_cooldown -= delta
	var running := Input.is_key_pressed(KEY_SHIFT) or mobile_run
	var target_speed := crouch_speed if crouching else (run_speed if running else walk_speed)
	if is_hidden:
		target_speed = 0.0
	var target := direction * target_speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	move_and_slide()
	if Input.is_key_pressed(KEY_E):
		_interact()
	if Input.is_key_pressed(KEY_F):
		_toggle_flashlight()
	if Input.is_key_pressed(KEY_C):
		mobile_crouch = true
	else:
		if not Input.is_key_pressed(KEY_CTRL):
			mobile_crouch = false
	_update_prompt()

func _update_prompt() -> void:
	if interact_ray.is_colliding():
		var target := interact_ray.get_collider()
		if target and target.has_method("interact"):
			prompt_label.text = "[E] " + str(target.get("interaction_text"))
			return
	prompt_label.text = ""

func _interact() -> void:
	if interact_ray.is_colliding():
		var target := interact_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact(self)

func _toggle_flashlight() -> void:
	flashlight_on = not flashlight_on
	lamp.visible = flashlight_on

func take_damage(amount: int) -> void:
	if damage_cooldown > 0.0 or health <= 0:
		return
	health = maxi(health - amount, 0)
	damage_cooldown = 1.1
	if status_label:
		status_label.text = "AYUSH  •  HEALTH " + str(health) + "%"
	if health <= 0:
		velocity = Vector3.ZERO
		set_physics_process(false)
		if get_tree().current_scene.has_method("player_caught"):
			get_tree().current_scene.player_caught()
