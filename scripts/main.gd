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
var current_round = 1
var total_rounds = 3
var winner = "player1"


func _ready() -> void:
	$"round-label".text = "Round " +str(current_round) + "/" + str(total_rounds)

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
	$controlsp2.visible = false
	$controlsp1.visible = false
	if $stall2.money > stall.money :
		winner = "player2 wins"
	elif stall.money > $stall2.money :
		winner = "player1 wins"
	else:
		winner = "draw"
	if current_round < total_rounds :
		$"winner-screen/ColorRect/title".text = "Round " + str(current_round) + " over"
	else:
		$"winner-screen/ColorRect/title".text = winner
		$"winner-screen/ColorRect/next-round".visible = false
	$"winner-screen".visible = true
	$"winner-screen/ColorRect/p-1 result".text = ("player 1 stats: \n" + "Happy customers: " + str(stall.happy_customers) +"\n" + "Angry customers: " + str(stall.angry_customers) +  "\n" + "Taiyaki sold: " + str(stall.taiyaki_sold) + "\n" + "Burnt Taiyaki: " + str(stall.burnt_taiyaki) + "\n" + "vip customers: " + str(stall.vip_customers) + "\n" + "Total tips: " + str(stall.total_tips)  )
	$"winner-screen/ColorRect/p-2 result".text = ("player 2 stats: \n" + "Happy customers: " + str(stall_2.happy_customers) +"\n" + "Angry customers: " + str(stall_2.angry_customers) +  "\n" + "Taiyaki sold: " + str(stall_2.taiyaki_sold) + "\n" + "Burnt Taiyaki: " + str(stall_2.burnt_taiyaki) + "\n" + "vip customers: " + str(stall_2.vip_customers) + "\n" + "Total tips: " + str(stall_2.total_tips))
	if $"CanvasLayer/shop_ui".is_open == false:
		$"CanvasLayer/shop_ui".open()
	else:
		$"CanvasLayer/shop_ui".close()
		
	if $"CanvasLayer/p2_shop_ui2".is_open == false:
		$"CanvasLayer/p2_shop_ui2".open()
	else:
		$"CanvasLayer/p2_shop_ui2".close()
	stall.end_round()
	stall_2.end_round()


func _on_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_nextround_pressed() -> void:
	current_round += 1
	$"round-label".text = "Round " + str(current_round) + "/" + str(total_rounds)
	for c in stall.line:
		c.queue_free()
	stall.line.clear()
	
	for c in stall_2.line:
		c.queue_free()
	stall_2.line.clear()
	
	stall.game_finished = false
	stall.start_money = stall.money 
	stall.number = 0
	
	stall_2.game_finished = false
	stall_2.start_money = stall_2.money 
	stall_2.number = 0
	
	$"game-over2".start()
	$"customer-timer".start()
	$"CanvasLayer/shop_ui".close()
	$"CanvasLayer/p2_shop_ui2".close()
	$"winner-screen".visible = false
	$controlsp1.visible = true
	$controlsp2.visible = true
