class_name MainMenuOptions extends Control

var cursor := 0

var menu_text := [
	"press e or enter",
]
var menu_labels = []
var menu_funcs = [
	start_game,
]

var waiting_for_submenu: bool = false

func _ready() -> void:
	menu_labels = [
		$Start
	]
	menu_labels[cursor].text = "> %s <" % menu_text[cursor]
	Sound.play_music()

func _process(delta: float) -> void:
	if waiting_for_submenu:
		return
	
	if Input.is_action_just_pressed("down"):
		menu_labels[cursor].text = menu_text[cursor]
		cursor = posmod(cursor + 1, get_child_count())
	if Input.is_action_just_pressed("up"):
		menu_labels[cursor].text = menu_text[cursor]
		cursor = posmod(cursor - 1, get_child_count())
	
	menu_labels[cursor].text = "> %s <" % menu_text[cursor]
	
	if Input.is_action_just_pressed("action"):
		menu_funcs[cursor].call()

func _on_menu_close() -> void:
	waiting_for_submenu = false

func start_game() -> void:
	# TODO: add screen wipe transition
	Sound.stop_music()
	get_tree().change_scene_to_file("res://scenes/level_default.tscn")
