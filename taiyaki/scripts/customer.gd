extends Node2D
@onready var label: Label = $Label


var stall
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


func _on_patiencetimer_timeout() -> void:
	if served:
		return
	if stall.line[0] == self :
		stall.number = 0	
	stall.line.erase(self)
	stall.update_line()
	served = true
	target = get_parent().get_node("end").global_position
	stall.rate -= 0.5
	stall.rate = clamp(stall.rate,0.5 ,  5)
	stall.rating.text = ("rating: " + str(stall.rate))
