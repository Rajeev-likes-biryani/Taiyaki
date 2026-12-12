extends Node2D
@onready var money_label: Label = $"money-label"
var customer
var number = 0
var money = 0
var line = []


var customer_scene = preload("res://secnes/customer.tscn")

func _on_button_pressed() -> void:
	if line.size() == 0:
		return
	if line[0].position != line[0].target:
		return
	number += 1
	print("+1")
	_served()
	
	
func _served() -> void:
	if number ==  line[0].taiyaki:
		line[0].served = true
		line[0].target = $end.position
		money += line[0].taiyaki * 300
		money_label.text = ("Money: " + str(money) + " Yen")
		number = 0
		line.pop_front()
		for i in line.size():
			line[i].target= $counter.position + Vector2(40 * i,0)


func _on_customertimer_timeout() -> void:
	customer = customer_scene.instantiate()
	customer.position = $enterance.position
	customer.target = $counter.position +Vector2(40 * line.size(), 0)
	add_child(customer)
	line.append(customer)
	print(line.size())
