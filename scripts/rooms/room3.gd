extends Node2D

@onready var background = $Background
@onready var door = $Interactables/Door
@onready var toolbox = $Interactables/Toolbox
@onready var sewer = $Interactables/Sewer

@onready var sewer_glow_closed = $Interactables/Sewer/SewerGlowClosed
@onready var sewer_glow_opened = $Interactables/Sewer/SewerGlowOpened
@onready var padlock_glow = $Interactables/Toolbox/PadLockGlow
@onready var crowbar_glow = $Interactables/Toolbox/CrowbarGlow 

@onready var door_glow = $Interactables/Door/DoorGlow

var bg_start = preload("res://assets/backgrounds/room3/room3_start.png")
var bg_padlock_complete = preload("res://assets/backgrounds/room3/room3_padlock_complete.png")
var bg_toolbox_opened = preload("res://assets/backgrounds/room3/room3_toolbox_opened.png")
var bg_crowbar_collected = preload("res://assets/backgrounds/room3/room3_crowbar_collected.png")
var bg_sewers_opened = preload("res://assets/backgrounds/room3/room3_sewers_opened.png")


func _ready():
	door.input_event.connect(_on_door_clicked)
	toolbox.input_event.connect(_on_toolbox_clicked)
	sewer.input_event.connect(_on_sewer_clicked)

	setup_glow(sewer_glow_closed)
	setup_glow(sewer_glow_opened)
	setup_glow(padlock_glow)
	setup_glow(crowbar_glow) 
	
	setup_glow(door_glow)
	door.mouse_entered.connect(func(): door_glow.show())
	door.mouse_exited.connect(func(): door_glow.hide())

	toolbox.mouse_entered.connect(_on_toolbox_hover_entered)
	toolbox.mouse_exited.connect(_on_toolbox_hover_exited)

	sewer.mouse_entered.connect(_on_sewer_hover_entered)
	sewer.mouse_exited.connect(_on_sewer_hover_exited) 
	
	door_glow.hide()
	update_room()


func _on_door_clicked(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			interact_with_door()


func _on_toolbox_clicked(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			interact_with_toolbox()


func _on_sewer_clicked(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			interact_with_sewer()


func interact_with_door():
	if Inventory.selected_item != "":
		await Dialogue.wrong_item()
		return

	GameManager.door_clicks += 1	

	if GameManager.door_clicks == 1:
		Sfx.play("doorknob", 0)   
		await Dialogue.show_text("It's unlocked...")
		await Dialogue.show_text("It leads upstairs.")
	elif GameManager.door_clicks == 2:
		Sfx.play("doorknob", 0)   
		await Dialogue.show_text("I don't know if it's a good idea to go up there.")
		await Dialogue.show_text("She might catch me...")
	else: 
		Sfx.play("door_creak", 6)      
		await Dialogue.show_text("...Here goes nothing.")
		get_tree().change_scene_to_file("res://scenes/rooms/upstairs.tscn")


func interact_with_toolbox():
	if GameManager.toolbox_opened:
		if not GameManager.crowbar_acquired:
			GameManager.crowbar_acquired = true
			await Dialogue.show_text("A crowbar?")
			Sfx.play("crowbar")   
			Inventory.add_item("crowbar")
			update_room()
		return

	if GameManager.padlock_dial_attached:
		get_tree().current_scene.show_padlock()
		return

	if Inventory.selected_item == "padlock_dial":
		GameManager.padlock_dial_attached = true
		Inventory.remove_item("padlock_dial")
		update_room()
		await Dialogue.show_text("I fixed it!")
		await Dialogue.show_text("But I have no clue what the code is...")
		return

	if Inventory.selected_item != "":
		await Dialogue.wrong_item()
		return

	await Dialogue.show_text("A locked toolbox")
	await Dialogue.show_text("There seems to be a padlock, but it's missing its dial")


func interact_with_sewer():
	if GameManager.sewer_opened:
		await Dialogue.show_text("I hope this works!")
		get_tree().change_scene_to_file("res://scenes/win.tscn")
		return

	if Inventory.selected_item == "crowbar":
		GameManager.sewer_opened = true
		update_room()
		Sfx.play("manhole_cover")  
		await Dialogue.show_text("Yes, it opened!")
		await Dialogue.show_text("I've got to get out of here before she arrives!")
		return

	if Inventory.selected_item != "":
		await Dialogue.wrong_item()
		return

	await Dialogue.show_text("Weird, a basement with a manhole")


func setup_glow(glow):
	GlowFx.build(glow)


func update_hover_glow(glow, hovered, available):
	glow.visible = hovered and available


func _on_toolbox_hover_entered():
	if not GameManager.toolbox_opened:
		padlock_glow.show()
	elif not GameManager.crowbar_acquired:
		crowbar_glow.show()


func _on_toolbox_hover_exited():
	padlock_glow.hide()
	crowbar_glow.hide()


func _on_sewer_hover_entered():
	if GameManager.sewer_opened:
		sewer_glow_opened.show()
	else:
		sewer_glow_closed.show()


func _on_sewer_hover_exited():
	sewer_glow_closed.hide()
	sewer_glow_opened.hide()


func update_room():
	if GameManager.sewer_opened:
		background.texture = bg_sewers_opened

	elif GameManager.crowbar_acquired:
		background.texture = bg_crowbar_collected

	elif GameManager.toolbox_opened:
		Sfx.play("open_safe") 
		background.texture = bg_toolbox_opened

	elif GameManager.padlock_dial_attached:
		background.texture = bg_padlock_complete

	else:
		background.texture = bg_start

	sewer_glow_closed.hide()
	sewer_glow_opened.hide()
	padlock_glow.hide()
	crowbar_glow.hide()
