extends Control
class_name VirtualControls

signal move_changed(direction: Vector2)
signal jump_pressed
signal attack_pressed
signal dodge_pressed
signal defend_changed(active: bool)

var joystick_center := Vector2.ZERO
var joystick_pointer := -1
var joystick_radius := 75.0
var joystick_vector := Vector2.ZERO
var buttons := {}
var screen_size := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_size = get_viewport().get_visible_rect().size
	queue_redraw()

func _draw() -> void:
	var center := Vector2(125, screen_size.y - 135)
	draw_circle(center, joystick_radius, Color(0.05, 0.08, 0.12, 0.42))
	draw_arc(center, joystick_radius, 0, TAU, 48, Color(0.75, 0.82, 0.9, 0.65), 3)
	draw_circle(center + joystick_vector * joystick_radius, 29, Color(0.75, 0.82, 0.9, 0.75))
	_draw_button(Vector2(screen_size.x - 105, screen_size.y - 125), "ATQ", Color(0.8,0.18,0.12,0.8))
	_draw_button(Vector2(screen_size.x - 205, screen_size.y - 75), "PULO", Color(0.15,0.55,0.85,0.8))
	_draw_button(Vector2(screen_size.x - 215, screen_size.y - 190), "ESQ", Color(0.35,0.55,0.2,0.8))
	_draw_button(Vector2(screen_size.x - 105, screen_size.y - 245), "DEF", Color(0.3,0.35,0.55,0.8))

func _draw_button(pos: Vector2, label: String, color: Color) -> void:
	draw_circle(pos, 39, color)
	draw_arc(pos, 39, 0, TAU, 36, Color.WHITE, 2)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-20, 5), label, HORIZONTAL_ALIGNMENT_CENTER, 42, 13, Color.WHITE)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var p: Vector2 = event.position
			if p.x < screen_size.x * 0.45 and p.y > screen_size.y * 0.45 and joystick_pointer == -1:
				joystick_pointer = event.index
				joystick_center = Vector2(125, screen_size.y - 135)
				_update_joystick(p)
			else:
				_handle_button(p, true)
		else:
			if event.index == joystick_pointer:
				joystick_pointer = -1
				joystick_vector = Vector2.ZERO
				move_changed.emit(Vector2.ZERO)
				queue_redraw()
			else:
				_handle_button(event.position, false)
	elif event is InputEventScreenDrag and event.index == joystick_pointer:
		_update_joystick(event.position)

func _update_joystick(p: Vector2) -> void:
	var delta := p - joystick_center
	joystick_vector = delta.limit_length(joystick_radius) / joystick_radius
	move_changed.emit(joystick_vector)
	queue_redraw()

func _handle_button(p: Vector2, pressed: bool) -> void:
	var defs = [
		[Vector2(screen_size.x - 105, screen_size.y - 125), "attack"],
		[Vector2(screen_size.x - 205, screen_size.y - 75), "jump"],
		[Vector2(screen_size.x - 215, screen_size.y - 190), "dodge"],
		[Vector2(screen_size.x - 105, screen_size.y - 245), "defend"]
	]
	for item in defs:
		if p.distance_to(item[0]) <= 45:
			match item[1]:
				"attack":
					if pressed: attack_pressed.emit()
				"jump":
					if pressed: jump_pressed.emit()
				"dodge":
					if pressed: dodge_pressed.emit()
				"defend":
					defend_changed.emit(pressed)
			return
