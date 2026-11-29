extends Node

const FOLDER = "res://assets/cursors/"
const CURSOR_SCALE = 0.03   # 1.0 = original size, 0.5 = half, 0.25 = quarter



func _ready():
	# set_cursor(file, shape, hotspot)
	# hotspot = the pixel inside the image that counts as the click point
	set_cursor("point.png", Input.CURSOR_ARROW, Vector2(2, 2))
	set_cursor("hover.png", Input.CURSOR_POINTING_HAND, Vector2(8, 2))
	set_cursor("select.png", Input.CURSOR_HELP, Vector2(8, 2))
	set_cursor("use.png", Input.CURSOR_CAN_DROP, Vector2(8, 2))


func set_cursor(file: String, shape: Input.CursorShape, hotspot: Vector2):
	var texture = load(FOLDER + file)
	if texture == null:
		push_warning("Cursors: could not load " + FOLDER + file)
		return

	var image = texture.get_image()
	var new_size = Vector2i(image.get_size() * CURSOR_SCALE)
	image.resize(max(new_size.x, 1), max(new_size.y, 1), Image.INTERPOLATE_LANCZOS)

	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(image), shape, hotspot * CURSOR_SCALE)
