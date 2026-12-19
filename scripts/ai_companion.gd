extends CharacterBody3D
class_name AICompanion

var leader: Node3D
var follow_offset := Vector3.ZERO
var armor_color := Color(0.3, 0.5, 0.9)
var move_speed := 5.8
var health := 100.0
var gravity := 20.0
var attack_cooldown := 0.0
var attack_range := 2.1
var attack_damage := 12.0

func _ready() -> void:
	add_to_group("heroes")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if not is_instance_valid(leader):
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		move_and_slide()
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var enemy := _find_nearest_enemy()
	if is_instance_valid(enemy):
		var to_enemy := enemy.global_position - global_position
		to_enemy.y = 0.0
		if to_enemy.length() <= attack_range:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.0)
			look_at(global_position + to_enemy.normalized(), Vector3.UP)
			if attack_cooldown <= 0.0 and enemy.has_method("take_damage"):
				attack_cooldown = 1.0
				enemy.take_damage(attack_damage)
		else:
			var direction := to_enemy.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			look_at(global_position + direction, Vector3.UP)
	else:
		var destination := leader.global_position + follow_offset
		var offset := destination - global_position
		offset.y = 0.0
		if offset.length() > 2.2:
			var direction := offset.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			look_at(global_position + direction, Vector3.UP)
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 2.0)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 2.0)
	move_and_slide()

func _find_nearest_enemy() -> Node3D:
	var nearest: Node3D
	var nearest_distance := 8.0
	for node in get_tree().get_nodes_in_group("invaders"):
		if not is_instance_valid(node):
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = node
	return nearest

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
