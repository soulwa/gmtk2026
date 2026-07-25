class_name Oven extends Node2D

var current_cook_time: int = -1
var full: bool = false
var player_is_in_front_of_oven: bool = false

func _ready() -> void:
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	$RichTextLabel.text = ""
	
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player_is_in_front_of_oven = true
		if body.get_node("FoodHolder").get_child_count() > 0 and not full:
			# add food from player to oven
			var food_to_cook: Food = body.get_node("FoodHolder").get_children().pop_back()
			food_to_cook.queue_free()
			
			current_cook_time = food_to_cook.get_cook_time()
			full = true
			$Sprite2D.region_rect.position.x = 18.0
			
			$RichTextLabel.modulate = Color.WHITE
			$RichTextLabel.text = str(current_cook_time)
			get_tree().create_tween().tween_property($RichTextLabel, "modulate:a", 0.0, 6.0)

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_is_in_front_of_oven = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		print(name + " " + str(player_is_in_front_of_oven))
		if player_is_in_front_of_oven and full:
			# remove food from oven + score it
			var time_taken := current_cook_time
			if abs(time_taken) < 2:
				print("Nice work! Food cooked within 1 second of cook time.")
				get_parent().add_just_right_score()
			elif time_taken <= -2:
				print("Uh oh.. overcooked!")
				get_parent().add_overcooked_score()
			elif time_taken >= 2:
				print("Hmm... undercooked!")
				get_parent().add_undercooked_score()
			
			current_cook_time = -1
			full = false
			$Sprite2D.region_rect.position.x = 2.0
			
			$RichTextLabel.text = ""
			# TODO (sam): do we want to immediately swap out with our next food? would need to do manually here.

func _on_tick_second_interval() -> void:
	if full:
		current_cook_time -= 1
		$RichTextLabel.text = str(current_cook_time)
