extends Node

# Room 1
var bucket_acquired = false
var cheese_acquired = false
var matches_acquired = false
var stick_acquired = false
var web_burned = false 
var web_clicks = 0 
var cheese_clicks = 0 
var rat_clicks = 0

# Room 2
var rat_removed = false
var bucket_placed = false
var bucket_filled = false
var bucket_fill_start_time = 0
var safe_opened = false
var wall_code_discovered = false
var uv_light_acquired = false


# Room 3
var padlock_dial_attached = false
var toolbox_opened = false
var crowbar_acquired = false
var sewer_opened = false

# Toilet Room
var toilet_flushed = false
var key_acquired = false 

# Upstairs
var door_clicks = 0 

func reset():
	var fresh = get_script().new()
	for prop in get_script().get_script_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			set(prop.name, fresh.get(prop.name))
	fresh.free()
