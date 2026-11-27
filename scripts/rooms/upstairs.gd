extends Control

const GIRL_SMILE = "res://assets/GF/girl_smile.png"      # slight smile
const GIRL_GRIN = "res://assets/GF/girl_grin.png"        # wide smile with teeth
const GIRL_CLOSED = "res://assets/GF/girl_closed.png"    # wide smile, eyes closed
const GIRL_CRAZY = "res://assets/GF/girl_crazy.png"      # crazy face

const BLOOD_COLORS = [Color(0.4, 0, 0), Color(0.55, 0.02, 0.02), Color(0.72, 0.05, 0.05)]

@onready var girl = $Girl

var girl_final_pos = Vector2.ZERO
var blood: Control
var red_flash: ColorRect
var fade: ColorRect


func _ready():
	girl_final_pos = girl.position
	girl.hide()

	blood = Control.new()
	blood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(blood)
	blood.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	red_flash = make_overlay(Color(0.6, 0, 0, 0))
	fade = make_overlay(Color(0, 0, 0, 1))

	await fade_to(0.0, 1.0)
	await play_scene()


# ---------------- the scene ----------------

func play_scene():
	await Dialogue.show_text("Okay, gotta find a way out-")

	slide_girl_in()  # she slides in during the pause
	await Dialogue.show_text("...")

	await say("Oh? There you are, sweetheart.", GIRL_SMILE)
	await say("I turned my back for one minute, and you slipped right out of the basement.", GIRL_SMILE)
	await say("Clever. I do love a clever one.", GIRL_GRIN)
	await say("But you didn't really think you were leaving, did you?", GIRL_GRIN)
	await Dialogue.show_text("Please... I won't tell anyone.")
	await say("Everyone says they'll stay forever. I just like to make it true.", GIRL_CLOSED)
	await say("Don't be scared. It only hurts for a little while.", GIRL_CLOSED)
	await say("Now hold still, darling. Let me break your heart.", GIRL_CRAZY)

	await kill_sequence()


func say(text: String, texture_path: String):
	girl.texture = load(texture_path)
	await Dialogue.show_text(text)


func slide_girl_in():
	var screen = get_viewport_rect().size
	var width = girl.texture.get_width() * girl.scale.x
	girl.position = Vector2(screen.x + width, girl_final_pos.y)
	girl.show()

	var tween = create_tween()
	tween.tween_property(girl, "position", girl_final_pos, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished


func kill_sequence():
	var punch = create_tween()
	punch.tween_property(girl, "scale", girl.scale * 1.12, 0.08)

	flash_red()
	shake(0.8, 18.0)

	for i in range(6):
		spawn_splat(random_point(0.3, 0.7), randf_range(30.0, 60.0))
		await get_tree().create_timer(0.08).timeout

	await get_tree().create_timer(0.5).timeout
	shake(0.6, 12.0)

	for i in range(16):
		spawn_splat(random_point(0.0, 1.0), randf_range(25.0, 85.0))
		await get_tree().create_timer(0.06).timeout

	await get_tree().create_timer(2.0).timeout
	await fade_to(1.0, 1.5)
	# TODO: game over screen goes here


# ---------------- effects ----------------

func shake(duration: float, strength: float):
	pivot_offset = size / 2.0
	scale = Vector2(1.04, 1.04)  # slight zoom so the edges never show

	var tween = create_tween()
	var steps = int(duration / 0.04)
	for i in range(steps):
		var falloff = 1.0 - float(i) / float(steps)
		var offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * falloff
		tween.tween_property(self, "position", offset, 0.04)
	tween.tween_property(self, "position", Vector2.ZERO, 0.04)
	await tween.finished
	scale = Vector2.ONE


func flash_red():
	var tween = create_tween()
	tween.tween_property(red_flash, "color:a", 0.55, 0.05)
	tween.tween_property(red_flash, "color:a", 0.2, 0.7)


func spawn_splat(center: Vector2, radius: float):
	var color = BLOOD_COLORS.pick_random()

	var splat = Node2D.new()
	splat.position = center
	splat.scale = Vector2(0.1, 0.1)
	blood.add_child(splat)

	splat.add_child(make_blob(Vector2.ZERO, radius, color))
	for i in range(randi_range(6, 11)):
		var angle = randf() * TAU
		var dist = radius * randf_range(1.3, 2.6)
		var drop_size = radius * randf_range(0.12, 0.35)
		splat.add_child(make_blob(Vector2.from_angle(angle) * dist, drop_size, color))

	var tween = create_tween()
	tween.tween_property(splat, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if radius > 40.0 and randf() < 0.6:
		make_drip(center, color)


func make_blob(pos: Vector2, radius: float, color: Color) -> Polygon2D:
	var points = PackedVector2Array()
	var count = 14
	for i in range(count):
		var angle = TAU * float(i) / float(count)
		points.append(Vector2.from_angle(angle) * radius * randf_range(0.7, 1.15))

	var blob = Polygon2D.new()
	blob.polygon = points
	blob.color = color
	blob.position = pos
	return blob


func make_drip(from: Vector2, color: Color):
	var drip = Line2D.new()
	drip.width = randf_range(6.0, 12.0)
	drip.default_color = color
	drip.begin_cap_mode = Line2D.LINE_CAP_ROUND
	drip.end_cap_mode = Line2D.LINE_CAP_ROUND
	drip.position = from + Vector2(randf_range(-20.0, 20.0), 0)
	drip.add_point(Vector2.ZERO)
	drip.add_point(Vector2.ZERO)
	blood.add_child(drip)

	var length = randf_range(80.0, 260.0)
	var tween = create_tween()
	tween.tween_method(
		func(v): drip.set_point_position(1, Vector2(0, v)),
		0.0, length, randf_range(1.5, 3.0)
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


# ---------------- helpers ----------------

func random_point(low: float, high: float) -> Vector2:
	var screen = get_viewport_rect().size
	return Vector2(randf_range(low, high) * screen.x, randf_range(low, high) * screen.y)


func make_overlay(color: Color) -> ColorRect:
	var rect = ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return rect


func fade_to(alpha: float, time: float):
	var tween = create_tween()
	tween.tween_property(fade, "color:a", alpha, time)
	await tween.finished
