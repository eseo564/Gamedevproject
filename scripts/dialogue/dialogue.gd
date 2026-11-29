extends CanvasLayer

signal finished

@onready var box = $TextureRect
@onready var label = $TextureRect/Label

const REVEAL_SPEED = 0.03  # seconds per letter, lower = faster

var waiting_for_click = false
var revealing = false
var current_font = ""
var current_size = 0


func _ready():
	box.hide()


func show_text(text: String, font_path: String = "", font_size: int = 0):
	current_font = font_path
	current_size = font_size
	waiting_for_click = false
	label.text = ""
	box.show()
	await get_tree().process_frame  # skips the click that opened the box
	await _type_text(text)
	waiting_for_click = true
	await finished


func _wrap(text: String) -> String:
	var out = text
	if current_font != "":
		out = "[font=" + current_font + "]" + out + "[/font]"
	if current_size > 0:
		out = "[font_size=" + str(current_size) + "]" + out + "[/font_size]"
	return "[center]" + out + "[/center]"


func _type_text(text: String):
	revealing = true

	for i in range(1, text.length() + 1):
		if not revealing:
			break  # player clicked to skip
		label.text = _wrap(text.substr(0, i))
		await get_tree().create_timer(REVEAL_SPEED).timeout

	label.text = _wrap(text)
	revealing = false

func is_busy() -> bool:
	return box.visible

func _input(event):
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if revealing:
		get_viewport().set_input_as_handled()
		revealing = false  # first click finishes the typing
	elif waiting_for_click:
		get_viewport().set_input_as_handled()
		waiting_for_click = false
		box.hide()
		finished.emit()


func wrong_item():
	await show_text("I don't think I can use this here")
