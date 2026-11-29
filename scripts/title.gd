extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for button in find_children("*", "BaseButton", true, false):
		button.mouse_default_cursor_shape = Control.CURSOR_ARROW 
		button.mouse_entered.connect(func(): Sfx.play("switch_room", -4.0))

	Sfx.play("main")


func _exit_tree() -> void:
	Sfx.stop("main")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	GameManager.reset()
	Inventory.reset()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
