extends Node2D
var customer



var customer_scene = preload("res://secnes/customer.tscn")
var score1 = 0
var score2 = 0
var line_penalty = 0.5
var price_penalty = 0.005
var total_score = 0
@onready var game_over: Label = $"game-over"
var stall_chances = 0
var roll =  0
var winner = "player1"


func _process(delta: float) -> void:
	pass
	game_over.text = str(ceil($"game-over2".time_left))
@onready var stall: Node2D = $stall
@onready var stall_2: Node2D = $stall2


func _on_customertimer_timeout() -> void:
	customer = customer_scene.instantiate()
	customer.position = $enterance.position
	score1 = $stall.rate - (line_penalty * $stall.line.size()) - (price_penalty * $stall.price)
	score2 =  $stall2.rate - (line_penalty  * $stall2.line.size()) - (price_penalty * $stall2.price)
	total_score = score1 - score2
	stall_chances = 0.5 + (total_score * 0.1)
	stall_chances = clamp(stall_chances , 0.1 , 0.9)
	roll = randf()
	
	var stall = $stall2
	if stall_chances > roll:
		stall = $stall
	customer.target = stall.get_node("counter").global_position + Vector2(40 * stall.line.size() * stall.direction , 0)
	add_child(customer)
	stall.line.append(customer)
	customer.stall = stall
	


func _on_gameover_2_timeout() -> void:
	$"customer-timer".stop()
	stall.game_finished = true
	stall_2.game_finished =  true
	if $stall2.money > stall.money :
		winner = "player2 wins"
	elif stall.money > $stall2.money :
		winner = "player1 wins"
	else:
		winner = "draw"
	$"winner-screen".visible = true
	$"winner-screen/ColorRect/result".text = ("player1: " + str(stall.money) + " ,player2" +str($stall2.money) + " ,winner = " + str(winner))
	


func _on_button_pressed() -> void:
	get_tree().reload_current_scene()
