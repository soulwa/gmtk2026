extends RichTextLabel

func _process(delta: float) -> void:
	if get_parent().ended and Input.is_action_just_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
