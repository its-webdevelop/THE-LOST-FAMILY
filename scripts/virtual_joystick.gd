extends Control
class_name VirtualJoystick

signal changed(value: Vector2)

var finger_id := -1
var value := Vector2.ZERO
var knob_position := Vector2.ZERO
var radius := 68.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(176, 176)
	set_process_input(false)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger_id == -1:
			finger_id = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == finger_id:
			finger_id = -1
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == finger_id:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			finger_id = -2
			_update_stick(event.position)
		else:
			finger_id = -1
			_reset_stick()
		accept_event()
	elif event is InputEventMouseMotion and finger_id == -2:
		_update_stick(event.position)
		accept_event()

func _update_stick(screen_position: Vector2) -> void:
	var center := global_position + size * 0.5
	var delta := screen_position - center
	var max_radius := minf(size.x, size.y) * 0.39
	value = (delta / max_radius).limit_length(1.0)
	knob_position = value * max_radius
	changed.emit(value)
	queue_redraw()

func _reset_stick() -> void:
	value = Vector2.ZERO
	knob_position = Vector2.ZERO
	changed.emit(value)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var outer := minf(size.x, size.y) * 0.42
	draw_circle(center, outer, Color(0.025, 0.035, 0.055, 0.35))
	draw_arc(center, outer, 0.0, TAU, 48, Color(0.72, 0.78, 0.9, 0.5), 2.0, true)
	draw_circle(center + knob_position, outer * 0.38, Color(0.72, 0.78, 0.88, 0.5))
	draw_arc(center + knob_position, outer * 0.38, 0.0, TAU, 36, Color(0.92, 0.94, 1.0, 0.65), 2.0, true)
