class_name Player extends CharacterBody2D

var last_tick_left: int
var last_tick_right: int
var last_tick_up: int
var last_tick_down: int

# move state stuff
var facedir: int = 1
var took_step_this_frame := false

@export var ground_acceleration: float = 12.0
@export var ground_deceleration: float = 10.0
@export var max_x_speed: float = 100.0
@export var max_fall_speed: float = 150.0
@export var jump_power: float = 200.0
@export var gravity: float = 350.0

var speed_allowed_over_max: float = 0.0
@export var actual_max_x_speed: float = 150.0

# sprite stuff
var descending_threshold: float = 20.0
const IDLE_ANIM := "idle"
const WALK_ANIM := "walk"
const JUMP_ANIM := "jump"
const DESCENDING_ANIM := "descending"
const HOLDING_ANIM_SUFFIX := "_holding"

# food stuff
var in_front_of_full_oven: bool = false

func _on_sprite_frame_changed() -> void:
	if $AnimatedSprite2D.animation == "walk" or $AnimatedSprite2D.animation == "walk_holding":
		took_step_this_frame = false

func _ready() -> void:
	$AnimatedSprite2D.frame_changed.connect(_on_sprite_frame_changed)
	
func _process(delta: float) -> void:
	pass

func test(dx: float, dy: float, mask: int = 0) -> bool:
	var temp_collision_mask := collision_mask
	if mask != 0:
		collision_mask = mask
	var col := move_and_collide(Vector2(dx, dy), true, 0.01)
	collision_mask = temp_collision_mask
	
	if col:
		return true
	return false

func on_ground() -> bool:
	return test(0, 1)

func collect_food(food: Food):
	Sound.play_apple()
	var food_position_to_place = Vector2.ZERO
	if $FoodHolder.get_child_count() > 0:
		var top_food_in_stack := $FoodHolder.get_children()[-1]
		food_position_to_place = top_food_in_stack.position + Vector2.UP * 8
	food.call_deferred("reparent", $FoodHolder)
	food.set_deferred("position", food_position_to_place)

# TODO (sam): need to decide if its worth keeping speed buildup? Things seem to get a bit too hectic for that
func _physics_process(delta: float) -> void:
	var time = Time.get_ticks_msec()
	
	var input_move_left = Input.is_action_pressed("left")
	var input_move_right = Input.is_action_pressed("right")
	var input_move_up = Input.is_action_pressed("up")
	var input_move_down = Input.is_action_pressed("down")
	var input_initial_move_left = Input.is_action_just_pressed("left")
	var input_initial_move_right = Input.is_action_just_pressed("right")
	var input_initial_move_up = Input.is_action_just_pressed("up")
	var input_initial_move_down = Input.is_action_just_pressed("down")
	
	var input_jump_pressed = Input.is_action_just_pressed("jump")
	var input_jump_held = Input.is_action_pressed("jump")
	
	# resolve x move presses
	last_tick_left = time if input_initial_move_left else last_tick_left
	last_tick_right = time if input_initial_move_right else last_tick_right
	var x_input_priority = 0
	if input_move_left and input_move_right:
		x_input_priority = -1 if last_tick_left > last_tick_right else 1
	elif input_move_left:
		x_input_priority = -1
	elif input_move_right:
		x_input_priority = 1
		
	# resolve y move presses
	last_tick_up = time if input_initial_move_up else last_tick_up
	last_tick_down = time if input_initial_move_down else last_tick_down
	var y_input_priority = 0
	if input_move_up and input_move_down:
		x_input_priority = -1 if last_tick_up > last_tick_down else 1
	elif input_move_up:
		y_input_priority = -1
	elif input_move_down:
		y_input_priority = 1
	
	facedir = facedir if x_input_priority == 0 else x_input_priority
	
	if x_input_priority != 0:
		velocity.x += ground_acceleration * x_input_priority
		
		var actual_max_speed = max_x_speed + speed_allowed_over_max
		velocity.x = clamp(velocity.x, -actual_max_speed, actual_max_speed)
	else:
		velocity.x = move_toward(velocity.x, 0, ground_deceleration)
	
	if input_jump_pressed and on_ground():
		Sound.play_jump()
		velocity.y = -(jump_power + (max(0, abs(velocity.x) - max_x_speed)))
	
	# first frame of jump doesn't get gravity?
	# TODO: need to adjust jump power to be ~equivalent to max fall speed upwards.
	velocity.y += gravity * delta
	velocity.y = clamp(velocity.y, -max_fall_speed, max_fall_speed)
	
	if not on_ground() and abs(velocity.x) >= max_x_speed:
		speed_allowed_over_max += 0.1
	elif on_ground() and abs(velocity.x) >= max_x_speed:
		speed_allowed_over_max += 0.02
	
	var xcol := move_and_collide(Vector2.RIGHT * velocity.x * delta, false, 0.08, false)
	if xcol:
		velocity.x = 0
		speed_allowed_over_max = 0.0
	
	var ycol := move_and_collide(Vector2.DOWN * velocity.y * delta, false, 0.08, false)
	if ycol:
		velocity.y = 0
	
	
	#region animation
	$AnimatedSprite2D.flip_h = (facedir < 0)
	$FoodHolder.position.x = abs($FoodHolder.position.x) * (-1.0 if facedir < 0 else 1.0)
	
	var grounded := on_ground()
	var animation := ""
	if not grounded:
		if velocity.y < descending_threshold:
			animation = JUMP_ANIM
		else:
			animation = DESCENDING_ANIM
	elif grounded:
		if velocity.x == 0:
			animation = IDLE_ANIM
		else:
			animation = WALK_ANIM
	
	if $FoodHolder.get_child_count() > 0:
		animation += HOLDING_ANIM_SUFFIX
	
	$AnimatedSprite2D.play(animation)
	
	if $AnimatedSprite2D.animation == "walk" or $AnimatedSprite2D.animation == "walk_holding":
		if $AnimatedSprite2D.frame in [0] and not took_step_this_frame:
			Sound.play_footstep()
			took_step_this_frame = true
	#endregion
