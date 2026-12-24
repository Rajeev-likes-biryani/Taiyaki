extends Node2D
@onready var label: Label = $Label

@export var vipskin : SpriteFrames
var stall
var target = Vector2.ZERO
var speed = 60
var taiyaki = 0
var served = false
var vip = false
var filling = 0
@export var skins: Array[SpriteFrames]

func _ready() -> void:
		taiyaki = randi_range(1 ,5)
		$"taiyaki-emote".visible = false
		filling = randi_range(0, 2)
		$"taiyaki-emote".frame = filling
		label.visible = false
		label.text = (str(taiyaki) + "x")
		$Sprite2D.sprite_frames = skins.pick_random()
		if $Sprite2D.sprite_frames == vipskin:
			vip = true
			$"Patience-timer".wait_time = 5

func _process(delta: float) -> void:
	position = position.move_toward(target, speed*delta)
	if position == target:
		if served == true:
			queue_free()
		if $"Patience-timer".is_stopped():
			$"taiyaki-emote".visible = true
			label.visible = true
			$"Patience-timer".start()
		$Sprite2D.play("idle")
		label.visible = true
		
	else :
		$Sprite2D.play("walking")
		label.visible = false


func _on_patiencetimer_timeout() -> void:
	if served:
		return
	if stall.line.size() > 0 and stall.line[0] == self:
		stall.number = 0
	stall.line.erase(self)
	stall.update_line()
	served = true
	target = get_parent().get_node("end").global_position
	stall.rate -= 0.5
	stall.rate = clamp(stall.rate,0.5 ,  5)
	stall.rating.text = ("rating: " + str(stall.rate))
	react("angry")
	stall.angry_customers += 1
	$"Patience-timer".wait_time = $"Patience-timer".wait_time * stall.patience_multiplyer
	
func react(mood) -> void:
	$reactions.visible = true
	if mood == "happy":
		$reactions.play("happy")
	elif  mood == "angry":
		$reactions.play("angry")
	
	
