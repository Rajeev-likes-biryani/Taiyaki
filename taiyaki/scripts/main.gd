extends Node2D
var customer



var customer_scene = preload("res://secnes/customer.tscn")



func _on_customertimer_timeout() -> void:
	customer = customer_scene.instantiate()
	customer.position = $enterance.position
	var stall = $stall
	if $stall2.line.size() < $stall.line.size():
		stall = $stall2
	elif $stall2.line.size() == $stall.line.size():
		stall = [$stall , $stall2].pick_random()
	customer.target = stall.get_node("counter").global_position + Vector2(40 * stall.line.size() * stall.direction , 0)
	add_child(customer)
	stall.line.append(customer)
	customer.stall = stall
	
