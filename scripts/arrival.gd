extends UpstairsScene

var shake_origin = Vector2.ZERO


func _init():
	start_from_black = false   # she appears over the room, no fade from black


func play_scene():
	var main = get_tree().current_scene
	if main is Node2D:
		shake_origin = main.position

	block_input()

	Sfx.play("door_creak", 16)
	await get_tree().create_timer(2.0).timeout
	await Dialogue.show_text("That sound...")
	await Dialogue.show_text("The door... She's here!")

	slide_girl_in()
	Sfx.play("heart_beat", -4)

	await say("Well what do you think you're doing sweetheart?", GIRL_SMILE)
	await say("Trying to escape?", GIRL_SMILE)
	await say("You're so adorable~", GIRL_GRIN)
	await Dialogue.show_text("Please... I was so close!")
	await Dialogue.show_text("Just let me go!")
	await say("Oh, darling, you were never going to leave.", GIRL_CLOSED)
	await say("Nobody ever does.", GIRL_CLOSED)
	await say("Now come here.", GIRL_CRAZY)
	await say("Let me show you my love~", GIRL_CRAZY)

	await kill_sequence()


func block_input():
	var layer = CanvasLayer.new()
	layer.layer = 40
	add_child(layer)

	var blocker = Control.new()
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(blocker)
	blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func shake(duration: float, strength: float):
	var main = get_tree().current_scene
	if not (main is Node2D):
		return

	var tween = create_tween()
	var steps = int(duration / 0.04)
	for i in range(steps):
		var falloff = 1.0 - float(i) / float(steps)
		var offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * falloff
		tween.tween_property(main, "position", shake_origin + offset, 0.04)
	tween.tween_property(main, "position", shake_origin, 0.04)
	await tween.finished
