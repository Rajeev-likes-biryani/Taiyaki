extends Node2D
@onready var label: Label = $Label



var target = Vector2.ZERO
var speed = 60
var taiyaki = 0
var served = false

func _ready() -> void:
		taiyaki = randi_range(1 ,5)
		label.text = (str(taiyaki) + " taiyaki please")

func _process(delta: float) -> void:
	position = position.move_toward(target, speed*delta)
	if position == target:
		$Sprite2D.play("default")
		label.visible = true
	else :
		$Sprite2D.play("walking")
		label.visible = false
	if served == true: 
		await get_tree().create_timer(5.0).timeout
		queue_free()
