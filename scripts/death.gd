extends Control

const TITLE_SCENE = "res://scenes/Title.tscn"
const FADE_IN_TIME = 1.5
const HOLD_TIME = 3.0      # how long the death screen stays up
const FADE_OUT_TIME = 1.5

@onready var fade = $Fade


func _ready():
	fade.show()
	Sfx.play("game_over")
	fade.modulate.a = 1.0

	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 0.0, FADE_IN_TIME)
	await tween.finished

	await get_tree().create_timer(HOLD_TIME).timeout

	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, FADE_OUT_TIME)
	await tween.finished

	get_tree().change_scene_to_file(TITLE_SCENE)
