extends CharacterBody3D
class_name TheWatcher

enum State { PATROL, INVESTIGATE, CHASE, SEARCH }
@export var patrol_speed := 1.35
@export var chase_speed := 3.7
@export var sight_distance := 15.0
@export var sight_angle := 68.0
var state: State = State.PATROL
var player: Node3D
var patrol_points: Array[Vector3] = []
var patrol_index := 0
var search_timer := 0.0
var lost_sight_timer := 0.0
var attack_cooldown := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var body_mesh: MeshInstance3D
var eye_light: OmniLight3D

func _ready() -> void:
	name = "TheWatcher"
	var shape := CapsuleShape3D.new()
	shape.radius = 0.43
	shape.height = 2.0
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 1.0
	add_child(collider)
	body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.95
	body_mesh.mesh = mesh
	body_mesh.position.y = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.028, 0.035)
	material.roughness = 0.94
	material.metallic = 0.04
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	body_mesh.material_override = material
	add_child(body_mesh)
	var eyes := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.075
	eye_mesh.height = 0.15
	eyes.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.8, 0.025, 0.012)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.025, 0.008)
	eye_mat.emission_energy_multiplier = 2.5
	eyes.material_override = eye_mat
	eyes.position = Vector3(0, 1.55, -0.34)
	add_child(eyes)
	eye_light = OmniLight3D.new()
	eye_light.light_color = Color(1.0, 0.025, 0.008)
	eye_light.light_energy = 0.45
	eye_light.omni_range = 2.2
	eye_light.position = Vector3(0, 1.5, -0.4)
	add_child(eye_light)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if attack_cooldown > 0.0:
		attack_cooldown -= delta
	if player == null or not is_instance_valid(player):
		move_and_slide()
		return
	var can_see := _can_see_player()
	if can_see:
		state = State.CHASE
		lost_sight_timer = 0.0
		search_timer = 0.0
	elif state == State.CHASE:
		lost_sight_timer += delta
		if lost_sight_timer > 3.0:
			state = State.SEARCH
			search_timer = 5.0
	match state:
		State.PATROL:
			_patrol(delta)
		State.INVESTIGATE:
			_move_toward(player.global_position, patrol_speed * 1.25, delta)
		State.CHASE:
			_move_toward(player.global_position, chase_speed, delta)
		State.SEARCH:
			search_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 4.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 4.0 * delta)
			if search_timer <= 0.0:
				state = State.PATROL
	move_and_slide()
	if global_position.distance_to(player.global_position) < 1.25 and attack_cooldown <= 0.0:
		attack_cooldown = 1.15
		if player.has_method("take_damage"):
			player.take_damage(25)

func _can_see_player() -> bool:
	var offset: Vector3 = player.global_position + Vector3.UP * 1.1 - global_position - Vector3.UP * 1.35
	var distance := offset.length()
	var effective_range := sight_distance
	if player.get("is_crouching") == true:
		effective_range *= 0.55
	if distance > effective_range:
		return false
	var forward := -global_transform.basis.z
	if rad_to_deg(acos(clampf(forward.normalized().dot(offset.normalized()), -1.0, 1.0))) > sight_angle:
		return false
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.45, player.global_position + Vector3.UP * 1.1)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider == player

func _patrol(delta: float) -> void:
	if patrol_points.is_empty():
		velocity.x = move_toward(velocity.x, 0.0, 2.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 2.0 * delta)
		return
	var point := patrol_points[patrol_index]
	if global_position.distance_to(point) < 1.1:
		patrol_index = (patrol_index + 1) % patrol_points.size()
		point = patrol_points[patrol_index]
	_move_toward(point, patrol_speed, delta)

func _move_toward(point: Vector3, speed: float, delta: float) -> void:
	var flat := point - global_position
	flat.y = 0.0
	if flat.length() > 0.15:
		var direction := flat.normalized()
		velocity.x = move_toward(velocity.x, direction.x * speed, 5.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, 5.0 * delta)
		look_at(global_position + Vector3(direction.x, 0, direction.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 4.0 * delta)
