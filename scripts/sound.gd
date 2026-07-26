extends Node

var metronome_sound: AudioStreamPlayer

var muted := false

func _ready() -> void:
	metronome_sound = $"54406Korgms2000bMetronomeClick"

func play_metronome() -> void:
	metronome_sound.play()

func play_overcooked() -> void:
	$Overcooked.play()

func play_undercooked() -> void:
	$Undercooked.play()

func play_apple() -> void:
	$GetApple.play()

func play_goodcook() -> void:
	$Cooked.play()
	
func play_jump() -> void:
	$Jump1.play()

func play_footstep() -> void:
	$Footstep.play()

func play_music() -> void:
	$Music.play()

func stop_music() -> void:
	$Music.stop()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mute"):
		muted = !muted
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)
