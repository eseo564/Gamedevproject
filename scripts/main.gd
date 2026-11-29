extends Node

var rooms = [
	preload("res://scenes/rooms/room1.tscn"),
	preload("res://scenes/rooms/room2.tscn"),
	preload("res://scenes/rooms/room3.tscn"),
	preload("res://scenes/rooms/toiletroom.tscn")

]

var current_room_index = 0
var padlock_digits = [0, 0, 0, 0]
var hovering_interactable = false

func _ready():
	$CanvasLayer/LeftArrow.pressed.connect(_on_left_arrow_pressed)
	$CanvasLayer/RightArrow.pressed.connect(_on_right_arrow_pressed) 
	
	setup_arrow_glow($CanvasLayer/LeftArrow)
	setup_arrow_glow($CanvasLayer/RightArrow)

	$CanvasLayer/LeftArrow.mouse_default_cursor_shape = Control.CURSOR_ARROW
	$CanvasLayer/RightArrow.mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	$CanvasLayer/PadlockUI/Digit1.pressed.connect(_on_digit_pressed.bind(0))
	$CanvasLayer/PadlockUI/Digit2.pressed.connect(_on_digit_pressed.bind(1))
	$CanvasLayer/PadlockUI/Digit3.pressed.connect(_on_digit_pressed.bind(2))
	$CanvasLayer/PadlockUI/Digit4.pressed.connect(_on_digit_pressed.bind(3))
	$CanvasLayer/PadlockUI/EnterButton.pressed.connect(_on_padlock_enter)
	$CanvasLayer/PadlockUI/CloseButton.pressed.connect(hide_padlock)

	$CanvasLayer/PadlockUI.hide() 
	
	Inventory.selection_changed.connect(update_cursor)
	
	load_room()


func load_room():
	$CanvasLayer/PadlockUI.hide()

	# Remove current room
	for room in $CurrentRoom.get_children():
		room.queue_free()

	# Load new room
	var new_room = rooms[current_room_index].instantiate()
	$CurrentRoom.add_child(new_room)

	# Set up pointing cursor for this room
	setup_hover_cursors(new_room)


func setup_hover_cursors(room):
	var interactables = room.get_node("Interactables")

	for interactable in interactables.get_children():
		if interactable is Area2D:
			interactable.mouse_entered.connect(_on_interactable_hover)
			interactable.mouse_exited.connect(_on_interactable_exit)


func _on_interactable_hover():
	hovering_interactable = true
	update_cursor()
	Sfx.play("tick", -6.0)


func _on_interactable_exit():
	hovering_interactable = false
	update_cursor()


func update_cursor():
	if not hovering_interactable:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	elif Inventory.selected_item != "":
		Input.set_default_cursor_shape(Input.CURSOR_CAN_DROP)   # use.png
	else:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)   # hover.png


func _on_right_arrow_pressed():
	Sfx.play("switch_room",-4)  
	current_room_index += 1

	if current_room_index >= rooms.size():
		current_room_index = 0

	load_room()


func _on_left_arrow_pressed():
	Sfx.play("switch_room",-4)  
	current_room_index -= 1

	if current_room_index < 0:
		current_room_index = rooms.size() - 1

	load_room()
	
func show_padlock():
	padlock_digits = [0, 0, 0, 0]
	update_padlock_display()
	$CanvasLayer/PadlockUI.show()


func hide_padlock():
	$CanvasLayer/PadlockUI.hide()


func _on_digit_pressed(index):
	padlock_digits[index] += 1

	if padlock_digits[index] > 9:
		padlock_digits[index] = 0

	update_padlock_display()


func update_padlock_display():
	$CanvasLayer/PadlockUI/Digit1.text = str(padlock_digits[0])
	$CanvasLayer/PadlockUI/Digit2.text = str(padlock_digits[1])
	$CanvasLayer/PadlockUI/Digit3.text = str(padlock_digits[2])
	$CanvasLayer/PadlockUI/Digit4.text = str(padlock_digits[3])


func _on_padlock_enter():
	if padlock_digits == [1, 9, 8, 3]:
		GameManager.toolbox_opened = true
		Sfx.play("open_safe") 
		hide_padlock()
		load_room()
	else:
		await Dialogue.show_text("Well that didn't work.")
	
	
func setup_arrow_glow(arrow: TextureButton):
	var mat = arrow.material as ShaderMaterial
	mat.set_shader_parameter("glow_color", Color(1, 1, 1, 1))
	mat.set_shader_parameter("glow_strength", 0.0)

	arrow.mouse_entered.connect(func(): _fade_arrow_glow(arrow, 0.75))
	arrow.mouse_exited.connect(func(): _fade_arrow_glow(arrow, 0.0))


func _fade_arrow_glow(arrow: TextureButton, target: float):
	var mat = arrow.material as ShaderMaterial

	if arrow.has_meta("glow_tween"):
		var old = arrow.get_meta("glow_tween")
		if old and old.is_valid():
			old.kill()

	var tween = arrow.create_tween()
	arrow.set_meta("glow_tween", tween)
	tween.tween_method(
		func(v): mat.set_shader_parameter("glow_strength", v),
		mat.get_shader_parameter("glow_strength"),
		target,
		0.10
	)
