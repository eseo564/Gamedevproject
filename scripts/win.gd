extends Node2D

@onready var background = $Background
const TITLE_SCENE = "res://scenes/Title.tscn"

var frames = [
	preload("res://assets/backgrounds/win/cityescape.png"),
	preload("res://assets/backgrounds/win/cityescape2.png"),
	preload("res://assets/backgrounds/win/cityescape3.png"),
	preload("res://assets/backgrounds/win/cityescape4.png")
]


func _ready():
	for frame in frames:
		background.texture = frame
		await get_tree().create_timer(1.5).timeout

	await get_tree().create_timer(1.5).timeout   # hold on the last frame
	await fade_out_and_leave(TITLE_SCENE)


func fade_out_and_leave(next_scene: String):
	var layer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	var cover = ColorRect.new()
	cover.color = Color(0, 0, 0, 0)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(cover, "color:a", 1.0, 1.5)
	await tween.finished

	get_tree().change_scene_to_file(next_scene)
