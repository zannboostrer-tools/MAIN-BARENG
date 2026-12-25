extends Control

signal joystick_changed(value: Vector2)

@export var base_radius: float = 66.0
@export var knob_radius: float = 29.0

var active: bool = false
var active_index: int = -1
var knob_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, base_radius, Color(0.04, 0.06, 0.08, 0.42))
    draw_arc(center, base_radius, 0.0, TAU, 64, Color(1, 1, 1, 0.65), 3.0)
    draw_circle(center + knob_offset, knob_radius, Color(0.92, 0.96, 1.0, 0.78))
    draw_arc(center + knob_offset, knob_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 2.0)

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position) and not active:
            active = true
            active_index = event.index
            _update_stick(event.position)
        elif not event.pressed and event.index == active_index:
            _release_stick()
    elif event is InputEventScreenDrag and active and event.index == active_index:
        _update_stick(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position):
            active = true
            active_index = -1
            _update_stick(event.position)
        elif not event.pressed and active_index == -1:
            _release_stick()
    elif event is InputEventMouseMotion and active and active_index == -1:
        _update_stick(event.position)

func _update_stick(position: Vector2) -> void:
    var offset := position - size * 0.5
    knob_offset = offset.limit_length(base_radius)
    joystick_changed.emit(knob_offset / base_radius)
    queue_redraw()

func _release_stick() -> void:
    active = false
    active_index = -1
    knob_offset = Vector2.ZERO
    joystick_changed.emit(Vector2.ZERO)
    queue_redraw()
