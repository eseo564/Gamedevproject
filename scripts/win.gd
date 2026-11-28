extends Node2D

@onready var background = $Background
const TITLE_SCENE = "res://scenes/Title.tscn"

const HOLD_LAST = 4.0   # how long the final image stays up before fading out

var frames = [
	{"image": preload("res://assets/backgrounds/win/cityescape.png"), "sound": "", "time": 1.5},
	{"image": preload("res://assets/backgrounds/win/cityescape2.png"), "sound": "manhole_cover", "time": 1.5},
	{"image": preload("res://assets/backgrounds/win/cityescape3.png"), "sound": "manhole_close", "time": 1.5},
	{"image": preload("res://assets/backgrounds/win/cityescape4.png"), "sound": "victory", "time": 0.0},
]


func _ready():
	for frame in frames:
		background.texture = frame["image"]
		if frame["sound"] != "":
			Sfx.play(frame["sound"])
		if frame["time"] > 0.0:
			await get_tree().create_timer(frame["time"]).timeout

	await get_tree().create_timer(HOLD_LAST).timeout   # victory sound plays during this hold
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
