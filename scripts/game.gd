extends Node3D

var message_layer: CanvasLayer
var message_label: Label
var message_token := 0
var player: HorrorPlayer
var watcher: TheWatcher
var collected_clue := false

func _ready() -> void:
	_build_atmosphere()
	_build_ground()
	_build_village()
	_build_landmarks()
	_build_player()
	_build_watcher()
	_build_message_ui()
	show_message("CHAPTER I — THE ABANDONED VILLAGE\nFind the old family diary. Something is watching you.")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_atmosphere() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.008, 0.014, 0.035)
	sky_mat.sky_horizon_color = Color(0.045, 0.055, 0.09)
	sky_mat.ground_bottom_color = Color(0.006, 0.008, 0.014)
	sky_mat.ground_horizon_color = Color(0.025, 0.03, 0.045)
	sky_mat.sun_angle_max = 8.0
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.27, 0.39)
	env.ambient_light_energy = 0.34
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.85
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_strength = 0.65
	env.fog_enabled = true
	env.fog_light_color = Color(0.16, 0.19, 0.28)
	env.fog_density = 0.018
	env.fog_sky_affect = 0.7
	world.environment = env
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.name = "ColdMoonlight"
	moon.rotation_degrees = Vector3(-48, -28, 0)
	moon.light_color = Color(0.56, 0.68, 1.0)
	moon.light_energy = 0.72
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 65.0
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(moon)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_color = Color(0.16, 0.24, 0.46)
	fill.light_energy = 0.18
	add_child(fill)

func _mat(color: Color, roughness := 0.9, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return material

func _build_ground() -> void:
	var ground_mat := _mat(Color(0.075, 0.085, 0.07), 1.0)
	var ground := StaticBody3D.new()
	ground.name = "VillageGround"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(150, 150)
	mesh.mesh = plane
	mesh.material_override = ground_mat
	ground.add_child(mesh)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(150, 0.5, 150)
	shape.shape = box
	shape.position.y = -0.25
	ground.add_child(shape)
	add_child(ground)
	_box(Vector3(0, 0.03, 2), Vector3(4.5, 0.08, 42), _mat(Color(0.17, 0.16, 0.14), 1.0), false, "BrokenVillageRoad")
	for i in range(28):
		var stone := _box(Vector3(randf_range(-3.0, 3.0), 0.08, randf_range(-18, 22)), Vector3(randf_range(0.12, 0.45), 0.08, randf_range(0.12, 0.5)), _mat(Color(0.22, 0.21, 0.19)), false, "RoadStone")
		stone.rotation.y = randf_range(-0.8, 0.8)

func _box(pos: Vector3, size: Vector3, material: Material, solid := true, label := "Prop") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	mesh.material_override = material
	body.add_child(mesh)
	if solid:
		var collision := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		collision.shape = box
		body.add_child(collision)
	add_child(body)
	return body

func _build_village() -> void:
	var plaster := _mat(Color(0.23, 0.20, 0.17), 0.98)
	var dark_wood := _mat(Color(0.095, 0.065, 0.045), 0.92)
	var roof := _mat(Color(0.075, 0.055, 0.05), 0.96)
	var window_mat := _mat(Color(0.018, 0.025, 0.04), 0.3)
	var house_positions := [Vector3(-11, 0, -8), Vector3(12, 0, -17), Vector3(-14, 0, 14), Vector3(14, 0, 17)]
	for index in range(house_positions.size()):
		var p: Vector3 = house_positions[index]
		_box(p + Vector3(0, 1.55, 0), Vector3(7.0, 3.1, 6.0), plaster, true, "AbandonedHouse")
		_box(p + Vector3(0, 3.35, 0), Vector3(7.7, 0.38, 6.7), roof, true, "CollapsedRoof")
		_box(p + Vector3(0, 1.0, -3.06), Vector3(1.15, 2.0, 0.08), dark_wood, false, "BoardedDoor")
		for side in [-1.0, 1.0]:
			_box(p + Vector3(side * 2.25, 1.95, -3.09), Vector3(0.95, 0.9, 0.07), window_mat, false, "DarkWindow")
			_box(p + Vector3(side * 2.25, 1.95, -3.13), Vector3(0.08, 1.0, 0.1), dark_wood, false, "WindowFrame")
		_box(p + Vector3(0, 0.35, -3.55), Vector3(2.2, 0.22, 1.0), dark_wood, false, "BrokenVeranda")
	for i in range(22):
		var x := randf_range(-34, 34)
		var z := randf_range(-38, 38)
		if absf(x) < 5.5 and absf(z) < 22.0:
			continue
		_tree(Vector3(x, 0, z), randf_range(0.8, 1.35))
	# Broken boundary walls and roadside debris
	for i in range(13):
		var z := -30.0 + i * 4.8
		_box(Vector3(-23, 0.65, z), Vector3(0.5, 1.3, 3.8), _mat(Color(0.16, 0.16, 0.15)), true, "BrokenBoundaryWall")
	for i in range(18):
		var debris := _box(Vector3(randf_range(-19, 19), 0.18, randf_range(-26, 26)), Vector3(randf_range(0.2, 0.7), randf_range(0.2, 0.45), randf_range(0.2, 0.7)), _mat(Color(0.12, 0.11, 0.1)), false, "Rubble")
		debris.rotation = Vector3(randf_range(-0.4, 0.4), randf_range(0, 3.14), randf_range(-0.3, 0.3))

func _tree(pos: Vector3, scale_factor: float) -> void:
	var tree := StaticBody3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_factor
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.32
	trunk_mesh.height = 4.0
	trunk.mesh = trunk_mesh
	trunk.position.y = 2.0
	trunk.material_override = _mat(Color(0.09, 0.065, 0.045), 1.0)
	tree.add_child(trunk)
	var leaves := MeshInstance3D.new()
	var crown := SphereMesh.new()
	crown.radius = 1.7
	crown.height = 3.3
	leaves.mesh = crown
	leaves.position.y = 4.2
	leaves.material_override = _mat(Color(0.025, 0.055, 0.042), 1.0)
	tree.add_child(leaves)
	var collision := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.28
	cylinder.height = 4.0
	collision.shape = cylinder
	collision.position.y = 2.0
	tree.add_child(collision)
	add_child(tree)

func _build_landmarks() -> void:
	# Stone well with a dark water surface
	var stone := _mat(Color(0.24, 0.23, 0.21), 0.96)
	var well := StaticBody3D.new()
	well.position = Vector3(-7.5, 0, -2.0)
	var ring := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 1.35
	cylinder.bottom_radius = 1.55
	cylinder.height = 1.2
	ring.mesh = cylinder
	ring.material_override = stone
	ring.position.y = 0.6
	well.add_child(ring)
	var well_collision := CollisionShape3D.new()
	var well_shape := CylinderShape3D.new()
	well_shape.radius = 1.4
	well_shape.height = 1.2
	well_collision.shape = well_shape
	well_collision.position.y = 0.6
	well.add_child(well_collision)
	add_child(well)
	# Rusted abandoned vehicle
	var vehicle_mat := _mat(Color(0.16, 0.075, 0.055), 0.7, 0.18)
	_box(Vector3(8, 0.85, 4), Vector3(4.6, 1.25, 2.2), vehicle_mat, true, "AbandonedJeep")
	_box(Vector3(8, 1.7, 4), Vector3(2.6, 0.85, 1.9), _mat(Color(0.04, 0.055, 0.065), 0.25), false, "BrokenWindshield")
	for x in [-1.55, 1.55]:
		for z in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.48
			wheel_mesh.bottom_radius = 0.48
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(8 + x, 0.48, 4 + z)
			wheel.material_override = _mat(Color(0.018, 0.018, 0.02), 0.95)
			add_child(wheel)
	# Temple gate as the first chapter objective
	_box(Vector3(0, 2.0, -27), Vector3(8.5, 4.0, 0.65), _mat(Color(0.12, 0.105, 0.09)), true, "TempleGate")
	for x in [-4.1, 4.1]:
		_box(Vector3(x, 3.0, -27), Vector3(0.8, 6.0, 0.9), stone, true, "TemplePillar")
	# Diary clue
	var clue := HorrorInteractable.new()
	clue.name = "FamilyDiary"
	clue.position = Vector3(-2.0, 0.75, -3.0)
	clue.interaction_text = "Read the family diary"
	clue.message = "A torn page reads: 'They are still inside the house. Do not open the cellar after midnight.'\nCLUE FOUND — THE OLD MANSION IS NORTH."
	var clue_mesh := MeshInstance3D.new()
	var book := BoxMesh.new()
	book.size = Vector3(0.38, 0.08, 0.28)
	clue_mesh.mesh = book
	clue_mesh.material_override = _mat(Color(0.22, 0.035, 0.025), 0.8)
	clue.add_child(clue_mesh)
	var clue_shape := CollisionShape3D.new()
	var clue_box := BoxShape3D.new()
	clue_box.size = Vector3(0.55, 0.35, 0.55)
	clue_shape.shape = clue_box
	clue.add_child(clue_shape)
	add_child(clue)

func _build_player() -> void:
	player = HorrorPlayer.new()
	player.position = Vector3(0, 0.2, 14)
	add_child(player)

func _build_watcher() -> void:
	watcher = TheWatcher.new()
	watcher.position = Vector3(1.5, 0.1, -17)
	watcher.player = player
	watcher.patrol_points = [Vector3(1.5, 0, -17), Vector3(7, 0, -12), Vector3(2, 0, -5), Vector3(-5, 0, -12)]
	add_child(watcher)

func _build_message_ui() -> void:
	message_layer = CanvasLayer.new()
	add_child(message_layer)
	message_label = Label.new()
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-380, 58)
	message_label.size = Vector2(760, 92)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 19)
	message_label.add_theme_color_override("font_color", Color(0.91, 0.9, 0.84))
	message_layer.add_child(message_label)

func show_message(text: String) -> void:
	if message_label == null:
		return
	message_token += 1
	var token := message_token
	message_label.text = text
	get_tree().create_timer(5.0).timeout.connect(func():
		if is_instance_valid(message_label) and token == message_token:
			message_label.text = ""
	)

func player_caught() -> void:
	show_message("THE WATCHER CAUGHT YOU.\nTHE VILLAGE HAS CLAIMED ANOTHER SOUL...")
	await get_tree().create_timer(3.2).timeout
	get_tree().reload_current_scene()
