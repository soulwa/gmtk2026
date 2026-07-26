class_name FoodDispenser extends Node2D

@export var min_seconds_for_food_spawn: int = 8
@export var max_seconds_for_food_spawn: int = 14
var time_to_next_food_spawn: int = 1
var food_scene := preload("res://scenes/food.tscn")

func _on_tick_second_interval() -> void:
	time_to_next_food_spawn -= 1
	if time_to_next_food_spawn <= 0:
		
		# TODO: need more "interesting" angles??
		var food: Food = food_scene.instantiate()
		get_parent().add_child(food)
		food.position = position
		food.init_me(Vector2.RIGHT.rotated(randf_range(0, 2 * PI)))
		
		time_to_next_food_spawn = randi_range(min_seconds_for_food_spawn, max_seconds_for_food_spawn)
