class_name Level extends Node2D

var started: bool = false
var elapsed: float = 0.0
@export var seconds_for_level: int = 10
var seconds_remaining: int = 0

var undercooked_score: int = 0
var overcooked_score: int = 0
var cooked_score: int = 0
@export var target_score: int = 20
@export var hide_global_timer: bool = false

var ended: bool = false

var results_scene := preload("res://scenes/results.tscn")

signal tick_second_interval

func _ready() -> void:
	for obj in get_children():
		if obj is FoodDispenser:
			tick_second_interval.connect(obj._on_tick_second_interval)
		if obj is Oven:
			tick_second_interval.connect(obj._on_tick_second_interval)
	
	seconds_remaining = seconds_for_level
		
	$TargetScore.text = "target: " + str(target_score)
	$JustRightScore.text = "just right: 0"
	$UndercookedScore.text = "undercooked: 0"
	$OvercookedScore.text = "overcooked: 0"
	
	$OverallTimer.text = str(seconds_for_level)

func game_end() -> void:
	ended = true
	var results: Results = results_scene.instantiate()
	results.init_me(
		target_score, cooked_score, undercooked_score, overcooked_score, seconds_for_level - seconds_remaining
	)
	get_tree().change_scene_to_node(results)


func is_movement_input_just_pressed() -> bool:
	return Input.is_action_just_pressed("left") \
		or Input.is_action_just_pressed("right") \
		or Input.is_action_just_pressed("up") \
		or Input.is_action_just_pressed("down") \
		or Input.is_action_just_pressed("jump")

func _physics_process(delta: float) -> void:
	if not started and is_movement_input_just_pressed():
		started = true
		seconds_remaining = seconds_for_level
		$PressAny.visible = false
	if not started:
		return
	
	var nearest_second := ceilf(elapsed)
	elapsed += delta
	if elapsed > nearest_second:
		seconds_remaining -= 1
		$OverallTimer.text = str(seconds_remaining)
		Sound.play_metronome()
		tick_second_interval.emit()
		
		if seconds_remaining == 0:
			game_end()
	
	if ended:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
	

func add_just_right_score() -> void:
	cooked_score += 1
	$JustRightScore.text = "just right: " + str(cooked_score)

func add_undercooked_score() -> void:
	undercooked_score += 1
	$UndercookedScore.text = "undercooked: " + str(undercooked_score)
	
func add_overcooked_score() -> void:
	overcooked_score += 1
	$OvercookedScore.text = "overcooked: " + str(overcooked_score)
