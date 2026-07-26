extends TileMapLayer


func _physics_process(delta: float) -> void:
	position.x -= 0.25
	
	if position.x <= -600.0:
		position.x = 0.0
