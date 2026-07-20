extends Node2D

var show_race_history_button: Button = null
var wind_tunnel_button: Button = null

func _ready():
	$CanvasLayer/VBoxContainer/RaceButton.pressed.connect(_on_race_pressed)
	$CanvasLayer/VBoxContainer/GarageButton.pressed.connect(_on_garage_pressed)
	$CanvasLayer/VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

	setup_race_history_button()
	setup_wind_tunnel_button()

func setup_race_history_button():
	var vbox = $CanvasLayer/VBoxContainer

	show_race_history_button = vbox.get_node_or_null("ShowRaceHistoryButton")

	if show_race_history_button == null:
		show_race_history_button = Button.new()
		show_race_history_button.name = "ShowRaceHistoryButton"
		show_race_history_button.text = "Show Race History"

		var quit_button = vbox.get_node_or_null("QuitButton")

		if quit_button != null:
			var quit_index = quit_button.get_index()
			vbox.add_child(show_race_history_button)
			vbox.move_child(show_race_history_button, quit_index)
		else:
			vbox.add_child(show_race_history_button)

	show_race_history_button.custom_minimum_size = Vector2(220, 42)
	show_race_history_button.add_theme_font_size_override("font_size", 18)

	if not show_race_history_button.pressed.is_connected(_on_show_race_history_pressed):
		show_race_history_button.pressed.connect(_on_show_race_history_pressed)


func _on_race_pressed():
	get_tree().change_scene_to_file("res://scenes/race/race_track.tscn")


func _on_garage_pressed():
	get_tree().change_scene_to_file("res://scenes/garage/garage.tscn")

func _on_show_race_history_pressed():
	get_tree().change_scene_to_file("res://scenes/race/race_history.tscn")


func _on_quit_pressed():
	get_tree().quit()
	
	
func setup_wind_tunnel_button():
	var menu_root = get_node_or_null("VBoxContainer")

	if menu_root == null:
		menu_root = get_node_or_null("CanvasLayer/VBoxContainer")

	if menu_root == null:
		menu_root = get_node_or_null("MenuVBox")

	if menu_root == null:
		menu_root = find_first_vbox(self)

	if menu_root == null:
		return

	wind_tunnel_button = menu_root.get_node_or_null("WindTunnelButton")

	if wind_tunnel_button == null:
		wind_tunnel_button = Button.new()
		wind_tunnel_button.name = "WindTunnelButton"
		wind_tunnel_button.text = "Wind Tunnel"
		menu_root.add_child(wind_tunnel_button)

	wind_tunnel_button.custom_minimum_size = Vector2(260, 48)
	wind_tunnel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wind_tunnel_button.mouse_filter = Control.MOUSE_FILTER_STOP

	if not wind_tunnel_button.pressed.is_connected(_on_wind_tunnel_pressed):
		wind_tunnel_button.pressed.connect(_on_wind_tunnel_pressed)


func find_first_vbox(node: Node) -> VBoxContainer:
	if node is VBoxContainer:
		return node

	for child in node.get_children():
		var found = find_first_vbox(child)
		if found != null:
			return found

	return null


func _on_wind_tunnel_pressed():
	if GameState.has_method("set_wind_tunnel_return_scene"):
		GameState.set_wind_tunnel_return_scene("res://scenes/main_menu.tscn")

	var possible_paths = [
		"res://scenes/wind_tunnel/wind_tunnel_scene.tscn",
		"res://scenes/wind_tunnel/WindTunnelScene.tscn",
		"res://scenes/wind_tunnel.tscn",
		"res://wind_tunnel_scene.tscn"
	]

	for path in possible_paths:
		if ResourceLoader.exists(path):
			get_tree().change_scene_to_file(path)
			return
