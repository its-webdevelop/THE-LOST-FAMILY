extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var hunter: CharacterBody3D
var message_label: Label
var clue_found := false
var game_over := false
var pause_layer: Control
var interactables: Array[Node3D] = []

func _ready() -> void:
	_build_world()
	_build_player()
	_build_hunter()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.008, 0.016, 0.04)
	sky_mat.sky_horizon_color = Color(0.12, 0.16, 0.22)
	sky_mat.ground_bottom_color = Color(0.008, 0.01, 0.012)
	sky_mat.ground_horizon_color = Color(0.045, 0.055, 0.07)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.27, 0.38)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.12, 0.16, 0.2)
	env.fog_density = 0.018
	world_env.environment = env
	add_child(world_env)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-42, -28, 0)
	moon.light_color = Color(0.48, 0.62, 0.9)
	moon.light_energy = 0.85
	moon.shadow_enabled = true
	add_child(moon)

	_make_box("Ground", Vector3(0, -0.55, 0), Vector3(90, 1, 90), Color(0.10, 0.12, 0.105), true)
	_make_box("Village path", Vector3(0, -0.02, -7), Vector3(5, 0.08, 48), Color(0.20, 0.19, 0.16), false)
	# Abandoned house shell
	_make_box("Mansion", Vector3(0, 2.1, -23), Vector3(15, 5, 10), Color(0.20, 0.19, 0.17), true)
	_make_box("Mansion roof", Vector3(0, 5.1, -23), Vector3(16, 1, 11), Color(0.075, 0.07, 0.065), true)
	_make_box("Front door", Vector3(0, 1.15, -17.92), Vector3(1.8, 2.3, 0.18), Color(0.075, 0.045, 0.028), true)
	for x in [-5.2, 5.2]:
		_make_box("Window", Vector3(x, 2.4, -17.88), Vector3(1.5, 1.5, 0.12), Color(0.015, 0.035, 0.045), false)
	# Trees and broken fence posts
	for i in range(34):
		var x := randf_range(-32, 32)
		var z := randf_range(-42, 22)
		if absf(x) < 4.5 and z > -28:
			continue
		_make_cylinder("Dead tree trunk", Vector3(x, 1.5, z), 0.22, 3.0, Color(0.105, 0.075, 0.052), true)
		for branch in 3:
			var limb := _make_cylinder("Bare branch", Vector3(x + randf_range(-0.7, 0.7), 2.4 + branch * 0.25, z), 0.07, 1.8, Color(0.09, 0.065, 0.05), false)
			limb.rotation_degrees.z = randf_range(-65, 65)
	for i in range(22):
		var px := -8.0 + i * 0.75
		_make_box("Broken fence", Vector3(px, 0.65, -11), Vector3(0.12, 1.3, 0.12), Color(0.13, 0.085, 0.05), true)
	# Lanterns
	for pos in [Vector3(-7, 2.1, -5), Vector3(7, 2.1, -19), Vector3(-8, 2.1, -31)]:
		var lamp := OmniLight3D.new()
		lamp.position = pos
		lamp.light_color = Color(1.0, 0.58, 0.25)
		lamp.light_energy = 1.2
		lamp.omni_range = 8
		add_child(lamp)
		_make_sphere("Lantern glow", pos, 0.16, Color(1.0, 0.55, 0.18), false)
	# clue
	var clue := _make_box("Family photograph", Vector3(2.2, 0.5, -5.5), Vector3(0.5, 0.08, 0.42), Color(0.72, 0.65, 0.48), false)
	clue.set_meta("clue", true)
	interactables.append(clue)
	var gate := _make_box("Old gate", Vector3(0, 1.3, -15.5), Vector3(4.5, 2.6, 0.22), Color(0.12, 0.1, 0.08), true)
	gate.set_meta("gate", true)
	interactables.append(gate)

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> MeshInstance3D:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh.material_override = mat
	body.add_child(mesh)
	if collision:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	return mesh

func _make_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color, collision: bool) -> MeshInstance3D:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius * 1.15
	cylinder.height = height
	mesh.mesh = cylinder
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mesh.material_override = mat
	body.add_child(mesh)
	if collision:
		var shape := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = radius
		cs.height = height
		shape.shape = cs
		body.add_child(shape)
	return mesh

func _make_sphere(label: String, pos: Vector3, radius: float, color: Color, collision: bool) -> MeshInstance3D:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	mesh.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	return mesh

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 4)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)

func _build_hunter() -> void:
	hunter = CharacterBody3D.new()
	hunter.name = "The Watcher"
	hunter.position = Vector3(0, 0.1, -29)
	hunter.set_script(ENEMY_SCRIPT)
	hunter.target = player
	add_child(hunter)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	message_label = Label.new()
	message_label.text = "FIND THE FAMILY PHOTOGRAPH  •  WASD MOVE  •  E INTERACT  •  F FLASHLIGHT"
	message_label.position = Vector2(24, 22)
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(0.9, 0.82, 0.68))
	root.add_child(message_label)
	var cross := Label.new()
	cross.text = "+"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-6, -14)
	cross.add_theme_font_size_override("font_size", 28)
	root.add_child(cross)
	var help := Label.new()
	help.text = "THE LOST FAMILY  |  CHAPTER I: THE ABANDONED VILLAGE"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	help.position = Vector2(24, -42)
	help.add_theme_color_override("font_color", Color(0.65, 0.67, 0.7))
	root.add_child(help)

func _process(_delta: float) -> void:
	if game_over:
		return
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if player and hunter and player.global_position.distance_to(hunter.global_position) < 1.35:
		game_over = true
		message_label.text = "THE WATCHER FOUND YOU  •  PRESS ESC TO RELEASE THE MOUSE"

func _try_interact() -> void:
	var camera: Camera3D = player.get_node_or_null("Head/Camera3D")
	if camera == null:
		return
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * 3.2)
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var obj: Object = hit.collider
	if obj is Node and obj.has_meta("clue"):
		clue_found = true
		message_label.text = "CLUE FOUND: YOUR FAMILY WAS HERE. NOW REACH THE MANSION GATE."
		obj.queue_free()
	elif obj is Node and obj.has_meta("gate"):
		if clue_found:
			message_label.text = "THE GATE CREAKS OPEN... THE HOUSE IS WAITING."
			obj.queue_free()
		else:
			message_label.text = "THE GATE IS LOCKED. FIND THE FAMILY PHOTOGRAPH FIRST."
