extends Control

var title_label: Label
var subtitle_label: Label
var button_panel: VBoxContainer
var footer_label: Label


func _ready() -> void:
	_build_menu()
	_layout_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED and is_node_ready():
		_layout_menu()


func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.055, 0.105)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	title_label = Label.new()
	title_label.text = "AURA SEAS II"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.size = Vector2(1280, 90)
	title_label.add_theme_font_size_override("font_size", 64)
	title_label.add_theme_color_override("font_color", Color(0.42, 0.88, 0.94))
	add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.text = "THE AURA AWAKENS"
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.size = Vector2(1280, 38)
	subtitle_label.add_theme_font_size_override("font_size", 20)
	subtitle_label.add_theme_color_override("font_color", Color(0.92, 0.73, 0.39))
	add_child(subtitle_label)

	button_panel = VBoxContainer.new()
	button_panel.size = Vector2(380, 250)
	button_panel.add_theme_constant_override("separation", 20)
	add_child(button_panel)

	var start_button := Button.new()
	start_button.text = "BEGIN VOYAGE"
	start_button.custom_minimum_size = Vector2(380, 68)
	start_button.add_theme_font_size_override("font_size", 25)
	start_button.pressed.connect(_start_game)
	button_panel.add_child(start_button)

	var controls := Label.new()
	controls.text = "A / D  Move     Z  Jump     X  Attack\nC  Vision     V  Shield     B  Silencing"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.custom_minimum_size = Vector2(380, 75)
	controls.add_theme_font_size_override("font_size", 17)
	controls.add_theme_color_override("font_color", Color(0.76, 0.82, 0.88))
	button_panel.add_child(controls)

	footer_label = Label.new()
	footer_label.text = "Complete three AURA training stages before setting sail."
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.size = Vector2(1280, 35)
	footer_label.add_theme_font_size_override("font_size", 16)
	footer_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.8))
	add_child(footer_label)


func _layout_menu() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var content_width: float = minf(1280.0, viewport_size.x)
	var left: float = (viewport_size.x - content_width) / 2.0
	title_label.position = Vector2(left, viewport_size.y * 0.12)
	title_label.size.x = content_width
	subtitle_label.position = Vector2(left, viewport_size.y * 0.26)
	subtitle_label.size.x = content_width
	button_panel.position = Vector2(
		(viewport_size.x - button_panel.size.x) / 2.0, viewport_size.y * 0.47 - 34.0
	)
	footer_label.position = Vector2(left, viewport_size.y * 0.88)
	footer_label.size.x = content_width


func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
