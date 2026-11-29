extends Control

const TITLE_SCENE = "res://scenes/Title.tscn"   # change if your title scene has a different path
const TYPE_SPEED = 0.050   # seconds per letter, lower = faster
const FADE_TIME = 1.0      # seconds for the image fades

signal advance

@onready var background = $Background
@onready var fade = $Fade
@onready var textbox = $Textbox
@onready var label = $Textbox/Label

var typing = false
var waiting_for_click = false

# "image" is the picture for that panel, or "" for a plain black screen
var panels = [
	{
		"image": "res://assets/backgrounds/intro/intro1.png",
		"music": "intro_music1",
		"lines": [
			"You are a hopeless romantic.",
			"Unable to find love with every person you've dated.",
			"Every relationship you've tried has ended in failure.",
			"Leaving you with a streak of devastating losses.",
			"Still, you can't bring yourself to give up on finding the one.",
		]
	},
	{
		"image": "res://assets/backgrounds/intro/intro2.png",
		"lines": [
			"After all that bad luck, you're finally able to match with someone!",
			"Someone who seems extremely compatible with you.",
			"For once, it feels like things might actually work out.",
		]
	},
	{
		"image": "res://assets/backgrounds/intro/intro3.png",
		"lines": [ 
			"Every single moment spent with her feels amazing.", 
			"Right off the bat, you both click.", 
			"Laughing at the same jokes, sharing similar interests.",
			"For the first time in a long time...", 
			"You've found someone who matches your vibe!",
			"The more time you spend together, the harder you fall.",
			"You start to believe you've finally found your true love.",
		]
	},
	{
		"image": "res://assets/backgrounds/intro/intro4.png",
		"lines": [
			"However, one night, she invites you over to her house.",
			"To supposedly have 'fun.'",
			"Caught up in the moment, you don't even think twice about saying yes.",
		]
	},
	{
		"image": "res://assets/backgrounds/intro/intro5.png",
		"lines": [
			"You head back to her place with her.",
			"Completely unaware of what you're walking into.",
			"The second you step through the front door...",
			"Everything changes.",
		]
	},
	{
		"image": "res://assets/backgrounds/intro/intro6.png",
		"music": "intro_music2",
		"lines": [
			"Surprisingly, she turns out to be a murderous serial killer.",
			"Whose next victim is right in front of her.",
			"She reveals her true colours.",
			"A maniac who loves breaking the hearts of her victims.",
			"Figuratively and literally.",
			"Before you can even react, she overpowers you.",
			"And drags you down into the dark.",
		]
	},
	{
		"image": "",
		"lines": [
			"She traps you in her horrid basement, reeking of despair.",
			"You can hear her moving around upstairs.",
			"Getting everything ready.",
			"In this state of panic, you believe there has to be a way to escape...",
			"...before she finishes preparing for your demise.",
		]
	}
]


var current_music = ""

func change_music(track: String):
	if current_music != "":
		Sfx.stop(current_music)
	current_music = track
	Sfx.play(track, -4.0)


func _exit_tree():
	Sfx.stop("intro_music1")
	Sfx.stop("intro_music2")

func _ready():
	fade.show()
	fade.modulate.a = 1.0
	textbox.modulate.a = 0.0
	label.text = ""

	await play_intro()
	get_tree().change_scene_to_file(TITLE_SCENE)


func play_intro():
	for panel in panels:
		if panel.has("music"):
			change_music(panel["music"])

		var has_image = panel["image"] != ""

		if has_image:
			background.texture = load(panel["image"])
			await fade_screen(0.0)
		else:
			background.texture = null

		await fade_textbox(1.0)

		for line in panel["lines"]:
			await show_line(line)

		await fade_textbox(0.0)
		label.text = "" 
		await fade_screen(1.0)

	await get_tree().create_timer(0.5).timeout


func show_line(text: String):
	label.text = text
	label.visible_characters = 0
	typing = true

	for i in range(1, text.length() + 1):
		if not typing:
			break  # player clicked to finish the line
		label.visible_characters = i
		await get_tree().create_timer(TYPE_SPEED).timeout

	label.visible_characters = -1
	typing = false
	waiting_for_click = true
	await advance


func fade_screen(target: float):
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", target, FADE_TIME)
	await tween.finished


func fade_textbox(target: float):
	var tween = create_tween()
	tween.tween_property(textbox, "modulate:a", target, 0.4)
	await tween.finished


func _input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(TITLE_SCENE)  # Esc skips the whole intro
		return

	var clicked = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not (clicked or event.is_action_pressed("ui_accept")):
		return

	if typing:
		typing = false  # first click finishes the line
	elif waiting_for_click:
		waiting_for_click = false
		advance.emit()  # second click moves on
