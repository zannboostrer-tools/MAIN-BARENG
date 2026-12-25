extends CharacterBody3D

@export var move_speed := 6.0
@export var jump_velocity := 5.5
@export var mouse_sensitivity := 0.004
var gender := "Cowok"
var gravity := 18.0
var yaw := 0.0
var pitch := -0.18
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D
var crouching := false
var touch_start := Vector2.ZERO
var touch_active := false
var joystick_vector := Vector2.ZERO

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
    camera.look_at(global_position + Vector3(0, 1.2, 0))

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * mouse_sensitivity
        pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -0.85, 0.35)
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x > get_viewport().size.x * 0.42:
                touch_start = event.position
                touch_active = true
        else:
            touch_active = false
    elif event is InputEventScreenDrag:
        if event.position.x > get_viewport().size.x * 0.42:
            yaw -= event.relative.x * 0.006
            pitch = clamp(pitch - event.relative.y * 0.004, -0.85, 0.35)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A): input_dir.x -= 1
    if Input.is_key_pressed(KEY_D): input_dir.x += 1
    if Input.is_key_pressed(KEY_W): input_dir.y -= 1
    if Input.is_key_pressed(KEY_S): input_dir.y += 1
    input_dir += joystick_vector
    input_dir = input_dir.limit_length(1.0)
    var forward := Vector3(sin(yaw), 0, cos(yaw))
    var right := Vector3(forward.z, 0, -forward.x)
    var direction := (right * input_dir.x - forward * input_dir.y).normalized()
    var speed := move_speed * (0.55 if crouching else 1.0)
    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        visual.rotation.y = atan2(direction.x, direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0, speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, speed * 5 * delta)
    if Input.is_key_pressed(KEY_SPACE):
        do_jump()
    camera_pivot.rotation = Vector3(pitch, yaw, 0)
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
