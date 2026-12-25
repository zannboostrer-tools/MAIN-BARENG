extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const PORT := 24560
const MAX_PLAYERS := 20

var player: CharacterBody3D
var hud: CanvasLayer
var hud_root: Control
var menu_layer: CanvasLayer
var status_label: Label
var selected_gender := "Cowok"
var selected_color := Color("#4d9de0")
var active_mode := "Jelajah Kampung"
var remote_players: Dictionary = {}
var network_peer: ENetMultiplayerPeer
var sync_timer := 0.0
var mode_panel: PanelContainer
var network_status := "Offline"

func _ready() -> void:
	_make_lighting()
	_build_world()
	_show_main_menu()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func _process(delta: float) -> void:
	if player and multiplayer.multiplayer_peer != null:
		sync_timer += delta
		if sync_timer >= 0.08:
			sync_timer = 0.0
			rpc("_receive_player_state", multiplayer.get_unique_id(), player.global_position, player.rotation.y, selected_gender, selected_color)

func _make_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid := true) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	holder.position = pos
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	mesh.material_override = _mat(color)
	holder.add_child(mesh)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		holder.add_child(collision)
	parent.add_child(holder)
	return holder

func _build_world() -> void:
	_box(self, Vector3(0, -0.55, 0), Vector3(100, 0.3, 100), Color("#78b85e"))
	_box(self, Vector3(0, -0.37, 0), Vector3(10, 0.08, 94), Color("#b6aa96"), false)
	_box(self, Vector3(0, -0.36, 0), Vector3(94, 0.08, 9), Color("#b6aa96"), false)
	_box(self, Vector3(0, -0.30, -31), Vector3(26, 0.12, 18), Color("#d5c39b"), false)
	_box(self, Vector3(30, -0.30, 18), Vector3(25, 0.12, 22), Color("#5eaa58"), false)
	_box(self, Vector3(-30, -0.30, 18), Vector3(26, 0.12, 22), Color("#9cbd72"), false)
	_make_house(Vector3(-17, 0, -13), Color("#f2b36d"))
	_make_house(Vector3(17, 0, -15), Color("#e78c83"))
	_make_house(Vector3(-18, 0, 15), Color("#8eb6df"))
	_make_house(Vector3(18, 0, 15), Color("#e9d77d"))
	_make_school(Vector3(0, 0, -39))
	_make_park(Vector3(31, 0, 18))
	_make_field(Vector3(-31, 0, 18))
	for p in [Vector3(-27,0,-7), Vector3(27,0,-8), Vector3(-26,0,30), Vector3(26,0,32), Vector3(-40,0,-25), Vector3(41,0,-28), Vector3(0,0,25)]:
		_make_tree(p)
	_make_sign(Vector3(0, 0, -22), "KAMPUNG MAIN BARENG")
	_make_activity_zone(Vector3(-9, 0.05, 1), "PETA PERMAINAN", Color("#e6a23c"))
	_make_activity_zone(Vector3(9, 0.05, 1), "AREA MABAR", Color("#5a9bd5"))

func _make_house(pos: Vector3, color: Color) -> void:
	_box(self, pos + Vector3(0, 1.15, 0), Vector3(6, 2.3, 5), color)
	_box(self, pos + Vector3(0, 2.55, 0), Vector3(7, 0.45, 6), Color("#89533e"))
	_box(self, pos + Vector3(0, 0.8, 2.56), Vector3(1.1, 1.6, 0.12), Color("#70452f"), false)
	_box(self, pos + Vector3(-1.8, 1.45, 2.56), Vector3(1, 0.8, 0.12), Color("#a9d8e8"), false)
	_box(self, pos + Vector3(1.8, 1.45, 2.56), Vector3(1, 0.8, 0.12), Color("#a9d8e8"), false)

func _make_school(pos: Vector3) -> void:
	_box(self, pos + Vector3(0, 1.7, 0), Vector3(17, 3.4, 8), Color("#f0e5ca"))
	_box(self, pos + Vector3(0, 3.65, 0), Vector3(18, 0.5, 9), Color("#c65b4c"))
	_box(self, pos + Vector3(0, 2.7, 4.08), Vector3(5, 1, 0.12), Color("#8bc4dc"), false)
	_make_sign(pos + Vector3(0, 0, 6), "SEKOLAH")

func _make_park(pos: Vector3) -> void:
	_box(self, pos + Vector3(0, 0.08, 0), Vector3(18, 0.15, 15), Color("#83bd65"), false)
	_box(self, pos + Vector3(0, 0.65, 0), Vector3(5, 0.35, 0.5), Color("#9b6744"), false)
	_box(self, pos + Vector3(-2.2, 0.65, 0), Vector3(0.3, 0.8, 0.3), Color("#704c36"), false)
	_box(self, pos + Vector3(2.2, 0.65, 0), Vector3(0.3, 0.8, 0.3), Color("#704c36"), false)

func _make_field(pos: Vector3) -> void:
	_box(self, pos + Vector3(0, 0.08, 0), Vector3(19, 0.15, 15), Color("#83ad52"), false)
	_box(self, pos + Vector3(0, 0.17, 0), Vector3(17, 0.04, 0.12), Color.WHITE, false)
	_box(self, pos + Vector3(0, 0.17, -7), Vector3(0.12, 0.04, 14), Color.WHITE, false)
	_box(self, pos + Vector3(0, 0.17, 7), Vector3(0.12, 0.04, 14), Color.WHITE, false)

func _make_tree(pos: Vector3) -> void:
	_box(self, pos + Vector3(0, 1.2, 0), Vector3(0.55, 2.4, 0.55), Color("#805333"), false)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.55
	sphere.height = 3.1
	crown.mesh = sphere
	crown.position = pos + Vector3(0, 3.0, 0)
	crown.material_override = _mat(Color("#36884b"))
	add_child(crown)

func _make_sign(pos: Vector3, label_text: String) -> void:
	_box(self, pos + Vector3(0, 1, 0), Vector3(0.22, 2, 0.22), Color("#69452d"), false)
	_box(self, pos + Vector3(0, 2, 0), Vector3(8, 1.1, 0.3), Color("#f4d17a"), false)

func _make_activity_zone(pos: Vector3, title: String, color: Color) -> void:
	_box(self, pos, Vector3(5, 0.25, 3), color, false)

func _panel(parent: Control, position: Vector2, size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = position
	panel.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.11, 0.96)
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _label(parent: Control, text_value: String, font_size := 20) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Control, text_value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(0, 44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show_main_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(root)
	var panel := _panel(root, Vector2(30, 24), Vector2(480, 650))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 9)
	scroll.add_child(col)
	_label(col, "MAIN BARENG\nMASA KECIL", 34)
	_label(col, "Dunia permainan tradisional Indonesia", 17)
	_label(col, "PILIH KARAKTER", 17)
	var gender_row := HBoxContainer.new()
	col.add_child(gender_row)
	_button(gender_row, "Cowok", func(): _select_character("Cowok"))
	_button(gender_row, "Cewek", func(): _select_character("Cewek"))
	_label(col, "WARNA BAJU", 16)
	var color_row := HBoxContainer.new()
	col.add_child(color_row)
	for color in [Color("#4d9de0"), Color("#e889b5"), Color("#70bd83"), Color("#e6a23c")]:
		var color_button := Button.new()
		color_button.text = "●"
		color_button.add_theme_color_override("font_color", color)
		color_button.custom_minimum_size = Vector2(72, 42)
		color_button.pressed.connect(func(): selected_color = color)
		color_row.add_child(color_button)
	_label(col, "MODE PERMAINAN", 17)
	for mode in ["Petak Umpet", "Polisi-Polisian", "Lempar Sandal", "Petak Jongkok", "Engklek"]:
		_button(col, mode, func(): _show_mode_info(mode))
	_button(col, "MULAI JELAJAH", func(): _start_game())
	_label(col, "Multiplayer: buat/join menggunakan alamat IP host.", 13)
	var ip := LineEdit.new()
	ip.placeholder_text = "Alamat IP host (contoh: 192.168.1.10)"
	ip.name = "HostIP"
	col.add_child(ip)
	_button(col, "BUAT ROOM (HOST)", func(): _host_game())
	_button(col, "GABUNG ROOM", func(): _join_game(ip.text))
	status_label = _label(col, "Status: Offline", 14)

func _select_character(gender: String) -> void:
	selected_gender = gender

func _show_mode_info(mode: String) -> void:
	active_mode = mode
	var dialog := AcceptDialog.new()
	dialog.title = mode
	dialog.dialog_text = _mode_description(mode)
	menu_layer.add_child(dialog)
	dialog.popup_centered(Vector2i(420, 240))
	dialog.confirmed.connect(func(): dialog.queue_free())

func _mode_description(mode: String) -> String:
	match mode:
		"Petak Umpet": return "Satu pemain berjaga dan menghitung, pemain lain bersembunyi di sekitar kampung."
		"Polisi-Polisian": return "Bagi pemain menjadi polisi dan pelarian. Polisi berusaha menangkap semua pelarian."
		"Lempar Sandal": return "Susun sandal, jatuhkan target, lalu bangun kembali sambil menghindari penjaga."
		"Petak Jongkok": return "Kejar-kejaran seru. Pemain bisa jongkok untuk menghindari sentuhan pengejar."
		"Engklek": return "Lompati kotak engklek satu per satu tanpa menginjak garis."
	return "Jelajahi dunia MAIN BARENG bersama teman-teman."

func _start_game() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 1, 3)
	player.set("gender", selected_gender)
	player.set("shirt_color", selected_color)
	add_child(player)
	_make_hud()

func _make_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)
	hud_root = root
	var title := _label(root, "MAIN BARENG  •  " + selected_gender + "  •  " + network_status, 18)
	title.position = Vector2(18, 14)
	status_label = _label(root, "Jelajahi kampung dan dekati area permainan.", 15)
	status_label.position = Vector2(18, 44)
	var joystick := Control.new()
	joystick.name = "VirtualJoystick"
	joystick.set_script(load("res://scripts/joystick.gd"))
	joystick.anchor_left = 0
	joystick.anchor_top = 1
	joystick.anchor_right = 0
	joystick.anchor_bottom = 1
	joystick.offset_left = 24
	joystick.offset_top = -190
	joystick.offset_right = 184
	joystick.offset_bottom = -24
	joystick.joystick_changed.connect(func(value: Vector2): if is_instance_valid(player): player.set_joystick(value))
	root.add_child(joystick)
	var actions := VBoxContainer.new()
	actions.anchor_left = 1
	actions.anchor_right = 1
	actions.anchor_top = 1
	actions.anchor_bottom = 1
	actions.offset_left = -170
	actions.offset_right = -20
	actions.offset_top = -210
	actions.offset_bottom = -20
	root.add_child(actions)
	_button(actions, "LOMPAT", func(): if is_instance_valid(player): player.do_jump())
	_button(actions, "JONGKOK", func(): if is_instance_valid(player): player.toggle_crouch())
	_button(actions, "INTERAKSI", func(): _interact())
	_button(actions, "PERMAINAN", func(): _toggle_modes())
	_button(actions, "KEMBALI", func(): _return_to_menu())
	var hint := _label(root, "Joystick kiri • Geser kanan untuk kamera • WASD untuk PC", 13)
	hint.anchor_top = 1
	hint.anchor_bottom = 1
	hint.offset_left = 200
	hint.offset_top = -35
	hint.offset_bottom = -10

func _toggle_modes() -> void:
	if is_instance_valid(mode_panel):
		mode_panel.queue_free()
		mode_panel = null
		return
	mode_panel = _panel(hud_root, Vector2(220, 100), Vector2(330, 400))
	var col := VBoxContainer.new()
	mode_panel.add_child(col)
	_label(col, "PILIH PERMAINAN", 22)
	for mode in ["Petak Umpet", "Polisi-Polisian", "Lempar Sandal", "Petak Jongkok", "Engklek"]:
		_button(col, mode, func(): active_mode = mode; status_label.text = mode + " dipilih. " + _mode_description(mode))
	_button(col, "TUTUP", func(): mode_panel.queue_free(); mode_panel = null)

func _interact() -> void:
	if not is_instance_valid(player):
		return
	var nearest := ""
	var nearest_distance := 999.0
	for item in [{"name":"Papan permainan", "pos":Vector3(-9,0,1)}, {"name":"Area mabar", "pos":Vector3(9,0,1)}, {"name":"Sekolah", "pos":Vector3(0,0,-39)}]:
		var distance: float = player.global_position.distance_to(item.pos)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = item.name
	if nearest_distance < 9.0:
		status_label.text = "Kamu berinteraksi dengan " + nearest + ". Mode aktif: " + active_mode
	else:
		status_label.text = "Belum ada objek di dekatmu. Dekati papan permainan atau area mabar."

func _return_to_menu() -> void:
	if is_instance_valid(hud): hud.queue_free()
	if is_instance_valid(player): player.queue_free()
	player = null
	_show_main_menu()

func _host_game() -> void:
	network_peer = ENetMultiplayerPeer.new()
	var result := network_peer.create_server(PORT, MAX_PLAYERS)
	if result != OK:
		_set_network_status("Gagal membuat room: " + error_string(result))
		return
	multiplayer.multiplayer_peer = network_peer
	_set_network_status("Room aktif • Port " + str(PORT) + " • bagikan IP host ke teman")

func _join_game(address: String) -> void:
	if address.strip_edges().is_empty():
		_set_network_status("Masukkan IP host terlebih dahulu.")
		return
	network_peer = ENetMultiplayerPeer.new()
	var result := network_peer.create_client(address.strip_edges(), PORT)
	if result != OK:
		_set_network_status("Gagal menghubungkan: " + error_string(result))
		return
	multiplayer.multiplayer_peer = network_peer
	_set_network_status("Menghubungkan ke " + address + "...")

func _set_network_status(message: String) -> void:
	network_status = message
	if is_instance_valid(status_label): status_label.text = "Status: " + message

func _on_peer_connected(id: int) -> void:
	_set_network_status("Pemain terhubung: " + str(id))

func _on_peer_disconnected(id: int) -> void:
	if remote_players.has(id):
		remote_players[id].queue_free()
		remote_players.erase(id)
	_set_network_status("Pemain keluar: " + str(id))

func _on_server_disconnected() -> void:
	_set_network_status("Koneksi ke host terputus.")

@rpc("any_peer", "unreliable")
func _receive_player_state(peer_id: int, pos: Vector3, body_yaw: float, gender: String, shirt: Color) -> void:
	if peer_id == multiplayer.get_unique_id(): return
	if not remote_players.has(peer_id):
		var avatar := Node3D.new()
		avatar.name = "Remote_" + str(peer_id)
		var mesh := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.42
		capsule.height = 1.8
		mesh.mesh = capsule
		var material := StandardMaterial3D.new()
		material.albedo_color = shirt
		mesh.material_override = material
		mesh.position.y = 0.9
		avatar.add_child(mesh)
		add_child(avatar)
		remote_players[peer_id] = avatar
	var remote: Node3D = remote_players[peer_id]
	remote.global_position = pos
	remote.rotation.y = body_yaw
