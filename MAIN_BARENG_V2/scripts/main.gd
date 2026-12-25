extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D
var camera_pivot: Node3D
var hud: CanvasLayer
var status_label: Label
var selected_gender := "Cowok"

func _ready() -> void:
    _make_lighting()
    _build_village()
    _show_start_menu()

func _make_lighting() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.2
    add_child(sun)

func _build_village() -> void:
    _box(Vector3(0, -0.6, 0), Vector3(80, 0.2, 80), Color("#6fae58"))
    # Jalan utama dan jalan kecil
    _box(Vector3(0, -0.47, 0), Vector3(9, 0.08, 70), Color("#a9a39a"))
    _box(Vector3(0, -0.46, 0), Vector3(70, 0.08, 8), Color("#a9a39a"))
    # Rumah-rumah sederhana
    _make_house(Vector3(-13, 0, -10), Color("#f2b36d"))
    _make_house(Vector3(14, 0, -13), Color("#e78c83"))
    _make_house(Vector3(-14, 0, 14), Color("#8eb6df"))
    _make_house(Vector3(15, 0, 14), Color("#e9d77d"))
    # Pohon
    for p in [Vector3(-23,0,-4), Vector3(23,0,4), Vector3(-24,0,22), Vector3(24,0,-22)]:
        _make_tree(p)
    # Papan nama area
    _make_sign(Vector3(0, 0, -27), "KAMPUNG MAIN BARENG")

func _box(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _make_house(pos: Vector3, color: Color) -> void:
    var base := _box(pos + Vector3(0, 1.2, 0), Vector3(6, 2.4, 5), color)
    var roof := _box(pos + Vector3(0, 2.8, 0), Vector3(6.8, 0.5, 5.8), Color("#8b5140"))
    # Pintu depan
    _box(pos + Vector3(0, 0.8, 2.53), Vector3(1.1, 1.6, 0.12), Color("#70452f"))
    # Jendela
    _box(pos + Vector3(-1.8, 1.5, 2.56), Vector3(1.0, 0.8, 0.12), Color("#a9d8e8"))
    _box(pos + Vector3(1.8, 1.5, 2.56), Vector3(1.0, 0.8, 0.12), Color("#a9d8e8"))

func _make_tree(pos: Vector3) -> void:
    _box(pos + Vector3(0, 1.2, 0), Vector3(0.55, 2.4, 0.55), Color("#805333"))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.6
    sphere.height = 3.2
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 3.0, 0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#36884b")
    crown.material_override = mat
    add_child(crown)

func _make_sign(pos: Vector3, label_text: String) -> void:
    var pole := _box(pos + Vector3(0, 1.0, 0), Vector3(0.25, 2, 0.25), Color("#69452d"))
    var board := _box(pos + Vector3(0, 2.0, 0), Vector3(8, 1.2, 0.3), Color("#f4d17a"))

func _show_start_menu() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := Panel.new()
    panel.position = Vector2(20, 20)
    panel.size = Vector2(390, 270)
    hud.add_child(panel)
    var title := Label.new()
    title.text = "MAIN BARENG\nMASA KECIL"
    title.position = Vector2(22, 15)
    title.add_theme_font_size_override("font_size", 30)
    panel.add_child(title)
    var info := Label.new()
    info.text = "Pilih karakter untuk mulai menjelajah kampung!"
    info.position = Vector2(22, 105)
    info.size = Vector2(345, 45)
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    panel.add_child(info)
    var boy := Button.new()
    boy.text = "Mulai sebagai Cowok"
    boy.position = Vector2(22, 165)
    boy.size = Vector2(345, 38)
    boy.pressed.connect(func(): _start_game("Cowok"))
    panel.add_child(boy)
    var girl := Button.new()
    girl.text = "Mulai sebagai Cewek"
    girl.position = Vector2(22, 210)
    girl.size = Vector2(345, 38)
    girl.pressed.connect(func(): _start_game("Cewek"))
    panel.add_child(girl)

func _start_game(gender: String) -> void:
    selected_gender = gender
    if is_instance_valid(hud):
        hud.queue_free()
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.name = "Player"
    player.position = Vector3(0, 1, 3)
    player.set("gender", gender)
    add_child(player)
    _make_hud()

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var title := Label.new()
    title.text = "MAIN BARENG  |  " + selected_gender + "  |  PROTOTIPE"
    title.position = Vector2(20, 15)
    title.add_theme_font_size_override("font_size", 22)
    hud.add_child(title)
    status_label = Label.new()
    status_label.text = "Jelajahi kampung! Geser sisi kanan untuk memutar kamera."
    status_label.position = Vector2(20, 48)
    hud.add_child(status_label)
    var joystick := Control.new()
    joystick.name = "VirtualJoystick"
    joystick.set_script(load("res://scripts/joystick.gd"))
    joystick.anchor_left = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_right = 0.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 24.0
    joystick.offset_top = -184.0
    joystick.offset_right = 184.0
    joystick.offset_bottom = -24.0
    joystick.joystick_changed.connect(func(value: Vector2): player.set_joystick(value))
    hud.add_child(joystick)

    var jump := Button.new()
    jump.text = "LOMPAT"
    jump.anchor_left = 1
    jump.anchor_right = 1
    jump.anchor_top = 1
    jump.anchor_bottom = 1
    jump.offset_left = -150
    jump.offset_right = -25
    jump.offset_top = -95
    jump.offset_bottom = -35
    jump.pressed.connect(func(): player.call("do_jump"))
    hud.add_child(jump)
    var crouch := Button.new()
    crouch.text = "JONGKOK"
    crouch.anchor_left = 1
    crouch.anchor_right = 1
    crouch.anchor_top = 1
    crouch.anchor_bottom = 1
    crouch.offset_left = -285
    crouch.offset_right = -160
    crouch.offset_top = -95
    crouch.offset_bottom = -35
    crouch.pressed.connect(func(): player.call("toggle_crouch"))
    hud.add_child(crouch)
    var hint := Label.new()
    hint.text = "Joystick kiri: bergerak • Geser kanan: kamera • WASD: PC"
    hint.anchor_top = 1
    hint.anchor_bottom = 1
    hint.offset_left = 20
    hint.offset_top = -35
    hint.offset_bottom = -10
    hud.add_child(hint)
