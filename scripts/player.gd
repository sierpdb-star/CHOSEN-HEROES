extends CharacterBody3D
class_name HeroPlayer

@export var move_speed := 6.5
@export var jump_velocity := 7.0
var gravity := 20.0
var move_input := Vector2.ZERO
var attack_cooldown := 0.0
var health := 100.0
var attacking := false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var direction := Vector3(move_input.x, 0, move_input.y)
	if direction.length() < 0.01:
		direction = Vector3(
			Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
			0,
			Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
		)
	direction = direction.normalized()
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if Input.is_action_just_pressed("attack"):
		do_attack()

func do_attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.55
	attacking = true
	var hit_area := get_node_or_null("AttackArea")
	if hit_area:
		hit_area.monitoring = true
	await get_tree().create_timer(0.18).timeout
	if is_instance_valid(hit_area):
		hit_area.monitoring = false
	attacking = false

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		get_tree().paused = true
