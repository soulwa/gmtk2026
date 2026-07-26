class_name Results extends Node2D

var win_text := "Great work! Everyone got to eat, and they thought it was delicious!"
var lose_undercooked_text := "Seems like your meal was undercooked... a number of guests went home with food poisoning."
var lose_overcooked_text := "Overheard: \"How can we eat this? It's all char!\""
var lose_not_enough_text := "You were doing good work... but it's not enough to feed everyone!"
var lose_badly_text := "Well... you've got some work to do!"
var lose_balanced_text := "If we take the average of your cooking it's just right! But you've gotta be more accurate!"


func init_me(target: int, good: int, undercooked: int, overcooked: int, time: int) -> void:
	if good >= target:
		$RichTextLabel.text = win_text
	else:
		if (good + undercooked + overcooked) < target:
			if good > (undercooked + overcooked) * 2.5:
				$RichTextLabel.text = lose_not_enough_text
			else:
				$RichTextLabel.text = lose_badly_text
		elif undercooked > overcooked:
			$RichTextLabel.text = lose_undercooked_text
		elif overcooked > undercooked:
			$RichTextLabel.text = lose_overcooked_text
		else:
			$RichTextLabel.text = lose_balanced_text
	$BonusInfo.text = "Cooked well: %d/%d foods" % [good, target]

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("action"):
		get_tree().change_scene_to_file("res://scenes/level_default.tscn")
