extends Node

const TOTAL_TIME = 300           # Change
const ITEM_TIME_PENALTY = 10.0     # seconds removed each time an item is collected (0 turns it off)
const ARRIVAL_SCENE = "res://scenes/rooms/arrival.tscn"

var time_left = TOTAL_TIME
var running = true
var last_count = 0


func _ready():
	last_count = Inventory.items.size()
	Inventory.inventory_changed.connect(_on_inventory_changed)


func _process(delta):
	if not running:
		return

	time_left -= delta

	if time_left <= 0.0 and not Dialogue.is_busy():
		running = false
		trigger_arrival()


func _on_inventory_changed():
	var count = Inventory.items.size()
	if count > last_count:
		time_left -= ITEM_TIME_PENALTY
	last_count = count


func trigger_arrival():
	var main = get_tree().current_scene
	if main.has_method("hide_padlock"):
		main.hide_padlock()

	var bar = main.get_node_or_null("CanvasLayer/InventoryBar")   # <-- new
	if bar:                                                       # <-- new
		bar.reparent(main)                                        # <-- new

	var arrival = load(ARRIVAL_SCENE).instantiate()
	main.add_child(arrival)
