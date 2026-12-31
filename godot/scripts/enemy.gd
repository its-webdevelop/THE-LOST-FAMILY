extends CharacterBody3D

var target: Node3D
var gravity := 18.0
var patrol_origin := Vector3.ZERO
var patrol_phase := 0.0
var alerted := false
var alert_timer := 0.0

func _ready() -> void:
	patrol_origin = global_position
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 2.15
	body_mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.035, 0.025, 0.03)
	mat.roughness = 0.96
	body_mesh.material_override = mat
	body_mesh.position.y = 1.05
	add_child(body_mesh)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.31
	head.mesh = head_mesh
	head.position.y = 2.15
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.9, 0.04, 0.015)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1, 0.015, 0.005)
	head.material_override = eye_mat
	add_child(head)
	var shape := CollisionShape3D.new()
	var collision := CapsuleShape3D.new()
	collision.radius = 0.42
	collision.height = 2.0
	shape.shape = collision
	shape.position.y = 1.0
	add_child(shape)

func _physics_process(delta: float) -> void:
	if target == null:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var distance := global_position.distance_to(target.global_position)
	var to_target := target.global_position - global_position
	to_target.y = 0
	if distance < 13.0 and _can_see_target(to_target):
		alerted = true
		alert_timer = 5.0
	elif alert_timer > 0:
		alert_timer -= delta
	else:
		alerted = false
	var move_dir := Vector3.ZERO
	var speed := 0.0
	if alerted:
		move_dir = to_target.normalized()
		speed = 3.0
	else:
		patrol_phase += delta * 0.45
		var patrol_target := patrol_origin + Vector3(sin(patrol_phase) * 4.0, 0, cos(patrol_phase * 0.7) * 3.0)
		move_dir = (patrol_target - global_position)
		move_dir.y = 0
		move_dir = move_dir.normalized()
		speed = 1.0
	if move_dir.length() > 0.05:
		velocity.x = move_dir.x * speed
		velocity.z = move_dir.z * speed
		look_at(global_position + move_dir, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, 5 * delta)
		velocity.z = move_toward(velocity.z, 0, 5 * delta)
	move_and_slide()

func _can_see_target(to_target: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var origin := global_position + Vector3.UP * 1.6
	var destination := target.global_position + Vector3.UP * 1.4
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [self]
	var hit := space.intersect_ray(query)
	return hit.is_empty() or hit.collider == target
