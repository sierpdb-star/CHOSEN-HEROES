extends Node3D

const CompanionScript = preload("res://scripts/ai_companion.gd")

var hero: HeroPlayer
var companions: Array[AICompanion] = []
var hud: CanvasLayer
var controls: VirtualControls
var health_label: Label
var enemies_left := 0
var arena_size := 34.0
var result_panel: CenterContainer
var game_finished := false

func _ready() -> void:
	_build_world()
	_build_hero()
	_build_companions()
	_build_camera()
	_build_enemies()
	_build_hud()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.58, 0.72)
	environment.ambient_light_energy = 0.65
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -30, 0)
	sun.light_energy = 1.25
	add_child(sun)
	var ground := StaticBody3D.new()
	ground.name = "Arena"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(arena_size, arena_size)
	mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.22, 0.18)
	mat.roughness = 1.0
	mesh.material_override = mat
	ground.add_child(mesh)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(arena_size, 0.5, arena_size)
	shape.shape = box
	shape.position.y = -0.25
	ground.add_child(shape)
	add_child(ground)
	for i in range(12):
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = randf_range(0.35, 1.0)
		rock_mesh.height = rock_mesh.radius * 1.5
		rock.mesh = rock_mesh
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color(0.19, 0.22, 0.2)
		rock.material_override = rock_mat
		rock.position = Vector3(randf_range(-15,15), 0.2, randf_range(-15,15))
		add_child(rock)

	# Lagoa luminosa que representa o Aquífero Guarani.
	var water := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 4.2
	water_mesh.bottom_radius = 4.2
	water_mesh.height = 0.08
	water.mesh = water_mesh
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.025, 0.28, 0.42, 0.88)
	water_mat.metallic = 0.35
	water_mat.roughness = 0.16
	water_mat.emission_enabled = true
	water_mat.emission = Color(0.0, 0.12, 0.22)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = water_mat
	water.position = Vector3(0, 0.045, -10)
	add_child(water)

	# Ruínas antigas ao redor da nascente.
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.27, 0.31, 0.29)
	stone_mat.roughness = 0.92
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var pillar := MeshInstance3D.new()
		var pillar_mesh := BoxMesh.new()
		pillar_mesh.size = Vector3(0.7, randf_range(1.8, 3.0), 0.7)
		pillar.mesh = pillar_mesh
		pillar.material_override = stone_mat
		pillar.position = Vector3(cos(angle) * 6.2, pillar_mesh.size.y * 0.5, -10 + sin(angle) * 6.2)
		pillar.rotation.y = -angle
		add_child(pillar)

func _build_hero() -> void:
	hero = HeroPlayer.new()
	hero.name = "ChosenWarrior"
	hero.add_to_group("heroes")
	hero.position = Vector3(0, 1, 5)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	hero.add_child(collision)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.8
	body.mesh = body_mesh
	var armor := StandardMaterial3D.new()
	armor.albedo_color = Color(0.78, 0.72, 0.55)
	armor.metallic = 0.55
	armor.roughness = 0.28
	body.material_override = armor
	hero.add_child(body)
	var sword := MeshInstance3D.new()
	var blade := BoxMesh.new()
	blade.size = Vector3(0.09, 0.9, 0.12)
	sword.mesh = blade
	var sword_mat := StandardMaterial3D.new()
	sword_mat.albedo_color = Color(0.85, 0.9, 1.0)
	sword_mat.emission_enabled = true
	sword_mat.emission = Color(0.45,0.65,1.0)
	sword.material_override = sword_mat
	sword.position = Vector3(0.48, 0.15, -0.15)
	sword.rotation_degrees.z = -18
	hero.add_child(sword)
	var area := Area3D.new()
	area.name = "AttackArea"
	area.monitoring = false
	var area_shape := CollisionShape3D.new()
	var hit_box := BoxShape3D.new()
	hit_box.size = Vector3(2.0, 1.6, 2.0)
	area_shape.shape = hit_box
	area_shape.position = Vector3(0, 0.3, -1.0)
	area.add_child(area_shape)
	hero.add_child(area)
	area.body_entered.connect(_on_attack_hit)
	add_child(hero)


func _build_companions() -> void:
	var names := ["ÁGUIA", "TIGRE", "ARIRANHA", "FORMIGA"]
	var colors := [
		Color(0.82, 0.86, 0.92),
		Color(0.82, 0.62, 0.12),
		Color(0.42, 0.22, 0.72),
		Color(0.20, 0.62, 0.28)
	]
	var offsets := [
		Vector3(-2.4, 0.0, 1.8),
		Vector3(2.4, 0.0, 1.8),
		Vector3(-3.2, 0.0, 4.0),
		Vector3(3.2, 0.0, 4.0)
	]
	for i in range(4):
		var ally := CompanionScript.new() as AICompanion
		ally.name = names[i] + "_COMPANHEIRO_IA"
		ally.leader = hero
		ally.follow_offset = offsets[i]
		ally.armor_color = colors[i]
		ally.position = hero.position + offsets[i]
		var collision := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.38
		capsule.height = 1.75
		collision.shape = capsule
		ally.add_child(collision)
		var body := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.38
		body_mesh.height = 1.75
		body.mesh = body_mesh
		var armor := StandardMaterial3D.new()
		armor.albedo_color = colors[i]
		armor.metallic = 0.62
		armor.roughness = 0.3
		body.material_override = armor
		ally.add_child(body)
		var shoulder := MeshInstance3D.new()
		var shoulder_mesh := BoxMesh.new()
		shoulder_mesh.size = Vector3(0.88, 0.34, 0.48)
		shoulder.mesh = shoulder_mesh
		shoulder.material_override = armor
		shoulder.position.y = 0.42
		ally.add_child(shoulder)
		add_child(ally)
		companions.append(ally)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "FollowCamera"
	camera.current = true
	camera.position = Vector3(0, 5.5, 9)
	camera.rotation_degrees = Vector3(-25, 0, 0)
	hero.add_child(camera)

func _build_enemies() -> void:
	var armor_colors: Array[Color] = [
		Color(0.48, 0.12, 0.08),
		Color(0.72, 0.38, 0.08),
		Color(0.22, 0.28, 0.34),
		Color(0.30, 0.16, 0.38),
		Color(0.48, 0.12, 0.08)
	]
	var armor_names := ["FORMIGA", "VESPA", "ESCORPIÃO", "ARANHA", "FORMIGA"]
	for i in range(5):
		var enemy := InvaderEnemy.new()
		enemy.name = armor_names[i] + "_INVASOR_%d" % (i + 1)
		var angle := TAU * float(i) / 5.0
		enemy.position = Vector3(cos(angle) * 9.0, 1, sin(angle) * 9.0 - 2)
		enemy.target = hero
		enemy.speed = 2.0 + float(i % 3) * 0.25
		enemy.health = 45.0 + float(i % 2) * 10.0

		var collision := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.48
		capsule.height = 1.8
		collision.shape = capsule
		enemy.add_child(collision)

		var armor_mat := StandardMaterial3D.new()
		armor_mat.albedo_color = armor_colors[i]
		armor_mat.metallic = 0.72
		armor_mat.roughness = 0.24
		var dark_mat := StandardMaterial3D.new()
		dark_mat.albedo_color = armor_colors[i].darkened(0.48)
		dark_mat.metallic = 0.65
		var glow_mat := StandardMaterial3D.new()
		glow_mat.albedo_color = Color(1.0, 0.35, 0.08)
		glow_mat.emission_enabled = true
		glow_mat.emission = Color(0.8, 0.12, 0.025)

		var body := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.43
		body_mesh.height = 1.75
		body.mesh = body_mesh
		body.material_override = dark_mat
		enemy.add_child(body)

		_add_armor_box(enemy, Vector3(0, 0.25, 0), Vector3(0.92, 0.72, 0.42), armor_mat)
		_add_armor_box(enemy, Vector3(-0.53, 0.48, 0), Vector3(0.34, 0.30, 0.48), armor_mat)
		_add_armor_box(enemy, Vector3(0.53, 0.48, 0), Vector3(0.34, 0.30, 0.48), armor_mat)
		_add_armor_sphere(enemy, Vector3(0, 1.02, 0), Vector3(0.39, 0.39, 0.39), armor_mat)
		_add_armor_box(enemy, Vector3(0, 1.04, -0.32), Vector3(0.48, 0.12, 0.12), glow_mat)

		match i % 4:
			0:
				_add_armor_box(enemy, Vector3(-0.18, 1.36, 0), Vector3(0.10, 0.42, 0.10), armor_mat)
				_add_armor_box(enemy, Vector3(0.18, 1.36, 0), Vector3(0.10, 0.42, 0.10), armor_mat)
				_add_armor_sphere(enemy, Vector3(0, -0.45, -0.18), Vector3(0.42, 0.22, 0.38), armor_mat)
			1:
				_add_armor_box(enemy, Vector3(-0.72, 0.38, 0.05), Vector3(0.48, 0.10, 0.52), armor_mat)
				_add_armor_box(enemy, Vector3(0.72, 0.38, 0.05), Vector3(0.48, 0.10, 0.52), armor_mat)
				_add_armor_sphere(enemy, Vector3(0, -0.55, 0.28), Vector3(0.22, 0.22, 0.48), glow_mat)
			2:
				for segment in range(3):
					_add_armor_sphere(enemy, Vector3(0, -0.35 - float(segment) * 0.24, 0.42 + float(segment) * 0.24), Vector3(0.20, 0.20, 0.22), armor_mat)
				_add_armor_box(enemy, Vector3(0, -0.82, 1.02), Vector3(0.12, 0.12, 0.48), glow_mat)
			3:
				for side in [-1.0, 1.0]:
					for leg in range(2):
						_add_armor_box(enemy, Vector3(side * (0.62 + float(leg) * 0.12), -0.12 - float(leg) * 0.24, -0.05 + float(leg) * 0.32), Vector3(0.12, 0.58, 0.12), armor_mat)

		add_child(enemy)
		enemy.tree_exited.connect(_enemy_removed)
	enemies_left = 5

func _add_armor_box(parent: Node3D, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var piece := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dimensions
	piece.mesh = shape
	piece.material_override = material
	piece.position = pos
	parent.add_child(piece)

func _add_armor_sphere(parent: Node3D, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var piece := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	piece.mesh = shape
	piece.scale = dimensions
	piece.material_override = material
	piece.position = pos
	parent.add_child(piece)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var title := Label.new()
	title.text = "CHOSEN HEROES  |  FASE 1: A INVASÃO"
	title.position = Vector2(24, 18)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	hud.add_child(title)
	health_label = Label.new()
	health_label.position = Vector2(24, 58)
	health_label.add_theme_font_size_override("font_size", 20)
	hud.add_child(health_label)
	var objective := Label.new()
	objective.text = "Derrote os invasores e proteja o Aquífero Guarani"
	objective.position = Vector2(24, 88)
	objective.add_theme_font_size_override("font_size", 16)
	hud.add_child(objective)
	controls = VirtualControls.new()
	hud.add_child(controls)
	controls.move_changed.connect(func(v): hero.move_input = v)
	controls.jump_pressed.connect(func(): hero.velocity.y = hero.jump_velocity)
	controls.attack_pressed.connect(hero.do_attack)
	controls.dodge_pressed.connect(_dodge)
	controls.defend_changed.connect(func(active): hero.move_speed = 3.0 if active else 6.5)

func _process(_delta: float) -> void:
	if is_instance_valid(hero) and is_instance_valid(health_label):
		health_label.text = "VIDA: %d   |   INVASORES: %d" % [int(hero.health), enemies_left]
	if not game_finished and is_instance_valid(hero):
		if hero.health <= 0.0:
			_show_result(false)
		elif enemies_left <= 0:
			_show_result(true)

func _show_result(victory: bool) -> void:
	if game_finished:
		return
	game_finished = true
	result_panel = CenterContainer.new()
	result_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(result_panel)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 190)
	result_panel.add_child(panel)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 18)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "VITÓRIA!" if victory else "GUERREIRO DERROTADO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
	layout.add_child(title)
	var message := Label.new()
	message.text = "O Aquífero Guarani está protegido!" if victory else "Reúna forças e tente novamente."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(message)
	var retry := Button.new()
	retry.text = "JOGAR NOVAMENTE"
	retry.custom_minimum_size = Vector2(220, 52)
	retry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	layout.add_child(retry)

func _on_attack_hit(body: Node3D) -> void:
	if body is InvaderEnemy:
		body.take_damage(25.0)

func _enemy_removed() -> void:
	enemies_left = maxi(0, enemies_left - 1)

func _dodge() -> void:
	if hero:
		var dir := Vector3(hero.move_input.x, 0, hero.move_input.y)
		if dir.length() < 0.1:
			dir = -hero.global_transform.basis.z
		hero.velocity.x = dir.normalized().x * 13.0
		hero.velocity.z = dir.normalized().z * 13.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().quit()
