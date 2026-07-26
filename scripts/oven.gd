class_name Oven extends Node2D

var current_cook_time: int = -1
var full: bool = false

var player_is_in_front_of_oven: bool = false
var player: Player
var curr_textfade_tween: Tween

func _ready() -> void:
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	$RichTextLabel.visible = false
	
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
		player_is_in_front_of_oven = true
		if player.get_node("FoodHolder").get_child_count() > 0 and not full:
			get_parent().get_node("UseOven").visible = true
			get_parent().get_node("UseOven").text = "OF IN FOOD"
		elif full:
			get_parent().get_node("UseOven").visible = true
			get_parent().get_node("UseOven").text = "OF OUT FOOD"

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		player_is_in_front_of_oven = false
		get_parent().get_node("UseOven").text = ""
		get_parent().get_node("UseOven").visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		if player_is_in_front_of_oven and full and $Timer.time_left <= 0:
			if curr_textfade_tween:
				curr_textfade_tween.kill()
					
			# remove food from oven + score it
			var time_taken := current_cook_time
			if abs(time_taken) < 2:
				Sound.play_goodcook()
				print("Nice work! Food cooked within 1 second of cook time.")
				get_parent().add_just_right_score()
			elif time_taken <= -2:
				Sound.play_overcooked()
				print("Uh oh.. overcooked!")
				get_parent().add_overcooked_score()
			elif time_taken >= 2:
				Sound.play_undercooked()
				print("Hmm... undercooked!")
				get_parent().add_undercooked_score()
			
			current_cook_time = -1
			full = false
			$Sprite2D.region_rect.position.x = 2.0
			
			$RichTextLabel.visible = false
			# TODO (sam): do we want to immediately swap out with our next food? would need to do manually here.
		elif player_is_in_front_of_oven and not full:
			if player.get_node("FoodHolder").get_child_count() > 0:
				if curr_textfade_tween:
					curr_textfade_tween.kill()
				
				# add food from player to oven
				var food_to_cook: Food = player.get_node("FoodHolder").get_children().pop_back()
				food_to_cook.queue_free()
				
				current_cook_time = food_to_cook.get_cook_time()
				full = true
				$Sprite2D.region_rect.position.x = 18.0
				
				$RichTextLabel.visible = true
				$RichTextLabel.modulate = Color.WHITE
				$RichTextLabel.text = str(current_cook_time)
				
				curr_textfade_tween = get_tree().create_tween()
				curr_textfade_tween.tween_property($RichTextLabel, "modulate:a", 0.0, 6.0)
				
				$Timer.start(1.0)

func _on_tick_second_interval() -> void:
	if full:
		current_cook_time -= 1
		$RichTextLabel.text = str(current_cook_time)
