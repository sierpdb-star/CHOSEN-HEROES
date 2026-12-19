extends CharacterBody3D
class_name InvaderEnemy

var target: Node3D
var speed := 2.3
var health := 45.0
var gravity := 20.0
var attack_timer := 0.0

func _ready() -> void:
	add_to_group("invaders")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	target = _nearest_hero()
	if is_instance_valid(target):
		var offset := target.global_position - global_position
		offset.y = 0
		if offset.length() > 1.7:
			var dir := offset.normalized()
			velocity.x = dir.x * speed
			velocity.z = dir.z * speed
			look_at(global_position + dir, Vector3.UP)
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()
	attack_timer -= delta
	if attack_timer <= 0 and is_instance_valid(target) and global_position.distance_to(target.global_position) < 2.0:
		attack_timer = 1.1
		if target.has_method("take_damage"):
			target.take_damage(8.0)

func _nearest_hero() -> Node3D:
	var nearest: Node3D
	var nearest_distance := INF
	for node in get_tree().get_nodes_in_group("heroes"):
		if not is_instance_valid(node):
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = node
	return nearest

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		queue_free()
