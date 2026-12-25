extends CharacterBody3D

@export var move_speed: float = 6.0
@export var jump_velocity: float = 5.5
@export var mouse_sensitivity: float = 0.004

var gender: String = "Cowok"
var gravity: float = 18.0
var yaw: float = 0.0
var pitch: float = -0.18
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D
var crouching: bool = false
var joystick_vector: Vector2 = Vector2.ZERO
var camera_touch_id: int = -1

func _ready() -> void:
    _make_character()
    _make_camera()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _make_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8

    var mesh := MeshInstance3D.new()
    mesh.mesh = capsule

    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#4d9de0") if gender == "Cowok" else Color("#e889b5")
    mesh.material_override = mat
    mesh.position.y = 0.9
    add_child(mesh)
    visual = mesh

    var shape := CollisionShape3D.new()
    var cap_shape := CapsuleShape3D.new()
    cap_shape.radius = 0.42
    cap_shape.height = 1.8
    shape.shape = cap_shape
    shape.position.y = 0.9
    add_child(shape)

func _make_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.45, 0)
    add_child(camera_pivot)

    camera = Camera3D.new()
    camera.position = Vector3(0, 1.0, 5.5)
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_camera(event.relative)
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x > get_viewport().get_visible_rect().size.x * 0.42 and camera_touch_id == -1:
                camera_touch_id = event.index
        elif event.index == camera_touch_id:
            camera_touch_id = -1
    elif event is InputEventScreenDrag and event.index == camera_touch_id:
        _rotate_camera(event.relative * 1.5)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative: Vector2) -> void:
    yaw -= relative.x * mouse_sensitivity * 1.5
    pitch = clamp(pitch - relative.y * mouse_sensitivity, -0.85, 0.35)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A):
        input_dir.x -= 1.0
    if Input.is_key_pressed(KEY_D):
        input_dir.x += 1.0
    if Input.is_key_pressed(KEY_W):
        input_dir.y -= 1.0
    if Input.is_key_pressed(KEY_S):
        input_dir.y += 1.0

    input_dir += joystick_vector
    input_dir = input_dir.limit_length(1.0)

    var forward := Vector3(sin(yaw), 0.0, cos(yaw))
    var right := Vector3(forward.z, 0.0, -forward.x)
    var direction := (right * input_dir.x - forward * input_dir.y).normalized()
    var speed := move_speed * (0.55 if crouching else 1.0)

    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        if is_instance_valid(visual):
            visual.rotation.y = atan2(direction.x, direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, speed * 5.0 * delta)

    camera_pivot.rotation = Vector3(pitch, yaw, 0.0)
    move_and_slide()

func do_jump() -> void:
    if is_on_floor():
        velocity.y = jump_velocity

func toggle_crouch() -> void:
    crouching = not crouching
    if is_instance_valid(visual):
        visual.scale.y = 0.65 if crouching else 1.0

func set_joystick(value: Vector2) -> void:
    joystick_vector = value.limit_length(1.0)
