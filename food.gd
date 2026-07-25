class_name Food extends CharacterBody2D

@export var min_speed: int = 120
@export var max_speed: int = 150

@export var min_cook_time: int = 10
@export var max_cook_time: int = 14

enum Mode {
	MOVING,
	HELD
}
var mode := Mode.MOVING

func _ready() -> void:
	$Area2D.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body is Player:
		$CollisionShape2D.set_deferred("disabled", true)
		$Area2D/CollisionShape2D.set_deferred("disabled", true)
		mode = Mode.HELD
		
		body.collect_food(self)

func get_cook_time() -> int:
	return randi_range(min_cook_time, max_cook_time)

func init_me(starting_dir: Vector2) -> void:
	var speed = randf_range(min_speed, max_speed)
	velocity = starting_dir.normalized() * speed

func _physics_process(delta: float) -> void:
	if mode == Mode.MOVING:
		var xcol := move_and_collide(Vector2.RIGHT * velocity.x * delta, false, 0.08)
		if xcol:
			velocity = velocity.bounce(xcol.get_normal())
		
		var ycol := move_and_collide(Vector2.DOWN * velocity.y * delta, false, 0.08)
		if ycol:
			velocity = velocity.bounce(ycol.get_normal())
