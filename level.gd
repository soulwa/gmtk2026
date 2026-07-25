class_name Level extends Node2D

var started: bool = false
var elapsed: float = 0.0
const seconds_for_level: int = 150
var seconds_remaining: int = 0

var undercooked_score: int = 0
var overcooked_score: int = 0
var cooked_score: int = 0
var target_score: int = 20

signal tick_second_interval

func _ready() -> void:
	for obj in get_children():
		if obj is FoodDispenser:
			tick_second_interval.connect(obj._on_tick_second_interval)
		if obj is Oven:
			tick_second_interval.connect(obj._on_tick_second_interval)
	
	seconds_remaining = seconds_for_level
	
	$WinText.text = ""
	
	$TargetScore.text = "target: " + str(target_score)
	$JustRightScore.text = "just right: 0"
	$UndercookedScore.text = "undercooked: 0"
	$OvercookedScore.text = "overcooked: 0"
	
	$OverallTimer.text = str(seconds_for_level)

func game_end() -> void:
	if cooked_score >= target_score:
		$WinText.text = "YOU WIN!"
	else:
		$WinText.text = "you lose..."
	$WinText.text += "\ntime taken: %ds" % [seconds_for_level - seconds_remaining]
	$WinText.text += "\ngood foods: %d" % [cooked_score]

func _physics_process(delta: float) -> void:
	if not started and Input.is_anything_pressed():
		started = true
		seconds_remaining = seconds_for_level
	if not started:
		return
	
	var nearest_second := ceilf(elapsed)
	elapsed += delta
	if elapsed > nearest_second:
		seconds_remaining -= 1
		$OverallTimer.text = str(seconds_remaining)
		tick_second_interval.emit()
		
		if seconds_remaining == 0 or cooked_score >= target_score:
			get_tree().paused = true
			game_end()

func add_just_right_score() -> void:
	cooked_score += 1
	$JustRightScore.text = "just right: " + str(cooked_score)

func add_undercooked_score() -> void:
	undercooked_score += 1
	$UndercookedScore.text = "undercooked: " + str(undercooked_score)
	
func add_overcooked_score() -> void:
	overcooked_score += 1
	$OvercookedScore.text = "overcooked: " + str(overcooked_score)
