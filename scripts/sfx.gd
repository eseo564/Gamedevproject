extends Node

const SOUNDS = {
	"manhole_cover": preload("res://assets/SFX/manhole_cover.mp3"),
	"stick": preload("res://assets/SFX/stick.mp3"),
	"crowbar": preload("res://assets/SFX/crowbar.mp3"),
	"bear_trap": preload("res://assets/SFX/bear_trap.mp3"),
	"match_light_up": preload("res://assets/SFX/match_light_up.mp3"),
	"water_drip": preload("res://assets/SFX/water_drip.mp3"),
	"heart_beat": preload("res://assets/SFX/heart_beat.mp3"),
	"door_creak": preload("res://assets/SFX/door_creak.mp3"),
	"open_safe": preload("res://assets/SFX/open_safe.mp3"),
	"pick_up_key": preload("res://assets/SFX/pick_up_key.mp3"),
	"switch_room": preload("res://assets/SFX/switch_room.mp3"),
	"doorknob": preload("res://assets/SFX/doorknob.mp3"),
	"doorshut": preload("res://assets/SFX/shut_door.mp3"), 
	"blood_splat": preload("res://assets/SFX/blood_splat.mp3"),
	"game_over": preload("res://assets/SFX/game_over.mp3"), 
	"main": preload("res://assets/SFX/main.mp3"), 
	"tick": preload("res://assets/SFX/hover.mp3"), 
	"manhole_close": preload("res://assets/SFX/manhole_close.mp3"),
	"victory": preload("res://assets/SFX/victory.mp3"),
	"intro_music1": preload("res://assets/SFX/intro_music1.mp3"),
	"intro_music2": preload("res://assets/SFX/intro_music2.mp3"),
}

var players = {}


func play(sound_name: String, volume_db: float = 0.0, pitch_variation: float = 0.0):
	if not SOUNDS.has(sound_name):
		push_warning("Sfx: unknown sound " + sound_name)
		return

	var player = AudioStreamPlayer.new()
	player.stream = SOUNDS[sound_name]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
	players[sound_name] = player


func stop(sound_name: String):
	if players.has(sound_name):
		var player = players[sound_name]
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
		players.erase(sound_name)
