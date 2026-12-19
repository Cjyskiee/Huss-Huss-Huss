extends Control

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func play_music():
	audio_stream_player.play()
	

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_option_pressed() -> void:
	pass

func _on_exit_pressed() -> void:
	get_tree().quit()
