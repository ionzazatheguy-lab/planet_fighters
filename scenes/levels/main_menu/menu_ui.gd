extends CanvasLayer



func _on_quit_pressed() -> void:
	get_tree().quit()




func _on_planet_maker_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/planet_maker/planet_maker.tscn")




func _on_planet_maker_2_pressed() -> void:
	print("scene chnages")
	get_tree().change_scene_to_file("res://scenes/levels/survival/survival.tscn")
