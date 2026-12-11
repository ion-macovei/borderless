## MainMenu — Entry-point screen. Background art + game title + Play / Quit.
extends Control

const WORLD_MAP_PATH := "res://scenes/kingdom/world_map.tscn"


func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file(WORLD_MAP_PATH)


func _on_quit_pressed() -> void:
	get_tree().quit()
