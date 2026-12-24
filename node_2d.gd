extends Node2D

@export var serve_action = "Serve"
@export var cook_action = "p1_cook"
@export var buy_action = "p1_buy"
@export var price_up_action = "p1_price_up"
@export var price_down_action = "p1_price_down"
@export var sabotage_action = "p1_sabotage"
@export var direction = 1 
@export var opponent : Node2D
@onready var taiyaki_condition: Label = $"labels/taiyaki-condition"
@onready var money_label: Label = $"labels/money-label"
@onready var price_label: Label = $"labels/price-label"
@onready var grill: Sprite2D = $"props/grill"
@onready var taiyaki_batter: Sprite2D = $"props/taiyaki-batter"
@onready var taiyaki_plate: Sprite2D = $"props/taiyaki-plate"
@export var filling_change_action = "p1_filling_change"
var grill_filling = 0
var filling = 0
var tip = 0
var price =  300
var customer
var number = 0
var money = 3000
var line = []
var cooked = [0 ,0 ,0]
@onready var ready_label: Label = $"labels/ready-label"
var taiyaki_grill = false
var batter = 5
@onready var batter_availability: Label = $"labels/batter-availability"
var rate = 3.0
@onready var rating: Label = $labels/rating
var game_finished = false
var start_money = 0
var total_money = 0
var taiyaki_per_cook = 1

var taiyaki_sold = 0
var angry_customers = 0
var happy_customers = 0
var total_tips = 0
var vip_customers = 0
var burnt_taiyaki = 0
var patience_multiplyer = 1


func _ready() -> void:
	batter_availability.text = ("Batter: " + str(batter))
	money_label.text = ("Money: " + str(money))
	rating.text = ("rating: " + str(rate))
	price_label.text = ("Price: " + str(price) + (" Yen"))
	$"labels/filling-label".text = "Current filling: plain"
	start_money = money
	props_update()

func _process(delta: float) -> void:
	if game_finished == true:
		return
	if Input.is_action_just_pressed(filling_change_action):
		filling += 1
		if filling  > 2:
			filling = 0
		if filling == 0:
			$"labels/filling-label".text = "current filling: plain"
		elif filling == 1:
			$"labels/filling-label".text = "current filling: red beans"
		else:
			$"labels/filling-label".text = "current filling: custard"
	if Input.is_action_just_pressed(sabotage_action):
		if money >= 500:
			money -= 500
			money_label.text = ("Money: " + str(money))
			opponent.get_sabotaged()
	if Input.is_action_just_pressed(price_up_action):
		price += 50
		price = clamp(price, 100, 1000)
		price_label.text = ("Price: " + str(price) + (" Yen"))
	if Input.is_action_just_pressed(price_down_action):
		price  -= 50
		price = clamp(price, 100 , 1000)
		price_label.text = ("Price: " + str(price) + (" Yen"))
	if Input.is_action_just_pressed(buy_action):
		if money >= 200 :
			batter += 1
			money -= 200
			money_label.text = ("Money: " + str(money))
			batter_availability.text = ("Batter: " + str(batter))
			props_update()
	
	if Input.is_action_just_pressed(cook_action):
		if taiyaki_grill:
			taiyaki_grill = false
			$"bad-taiyaki".stop()
			cooked[grill_filling] += taiyaki_per_cook
			update_ready_label()
			taiyaki_condition.text = ""
			props_update()
		elif not $"cook-timer".is_stopped():
			$"cook-timer".stop()
			taiyaki_condition.text = "Raw, Batter ruined"
			props_update()
		elif $"cook-timer".is_stopped():
			if batter > 0:
				$"cook-timer".start()
				taiyaki_condition.text = "Cooking..."
				grill_filling =filling
				batter -= 1
				batter_availability.text = ("batter: " + str(batter))
				props_update()
	if Input.is_action_just_pressed(serve_action):
		print("button pressed")
		if line.size() == 0:
			return
		if line[0].position != line[0].target:
			return
		if cooked[line[0].filling] == 0:
			return
		cooked[line[0].filling] += -1
		update_ready_label()
		number += 1
		_served()
		props_update()
	
		
	
func _served() -> void:
	if number ==  line[0].taiyaki:
		line[0].served = true
		line[0].target = $"../end".position
		tip = ceil(line[0].get_node("Patience-timer").time_left) * 10
		total_tips += tip
		taiyaki_sold += line[0].taiyaki
		happy_customers += 1
		money += tip
		money += line[0].taiyaki * price
		taiyaki_condition.text = str(tip) + " +tip!"
		rate += 0.2
		line[0].react("happy")
		if line[0].vip == true:
			vip_customers += 1
			happy_customers += 1
			rate += 0.5
			money += line[0].taiyaki * (price )
			tip = ceil(line[0].get_node("Patience-timer").time_left) * 10
			money += tip
			taiyaki_condition.text = str(tip) + " +tip!"
			line[0].react("happy")
		rate = clamp(rate,0.5 ,  5)
		rating.text = ("rating: " + str(rate))
		money_label.text = ("Money: " + str(money) + " Yen")
		number = 0
		line.pop_front()
		update_line()

		
func update_line() -> void:
	for i in line.size():
			line[i].target = $counter.global_position + Vector2(40 *i *direction, 0)


func _on_cooktimer_timeout() -> void:
	if $"bad-taiyaki".is_stopped():
		taiyaki_grill = true
		$"bad-taiyaki".start()
		taiyaki_condition.text = "Take it off!"
		props_update()
	

func _on_badtaiyaki_timeout() -> void:
	burnt_taiyaki += taiyaki_per_cook
	taiyaki_grill = false 
	taiyaki_condition.text = ("burnt!")
	props_update()

func props_update() -> void:
	if batter == 0:
		taiyaki_batter.frame = 0
	elif batter >= 1 && batter < 5:
		taiyaki_batter.frame = 1
	else:
		taiyaki_batter.frame = 2

	var total = cooked[0] + cooked[1] + cooked[2]
	if total == 0:
		taiyaki_plate.frame = 0
	elif total >= 1 && total < 4:
		taiyaki_plate.frame = 1
	elif total >= 5 && total < 7:
		taiyaki_plate.frame = 2
	else:
		taiyaki_plate.frame=3
		
	if taiyaki_condition.text =="Cooking...":
		grill.frame = 1
	elif taiyaki_condition.text == "Take it off!":
		grill.frame = 2
	elif taiyaki_condition.text == "burnt!":
		grill.frame = 3
	else:
		grill.frame = 0
		
func get_sabotaged() -> void:
	$"cook-timer".wait_time = 6
	taiyaki_condition.text = ("Sabotaged!")
	await get_tree().create_timer(10).timeout
	$"cook-timer".wait_time = 3
	
func update_ready_label() -> void:
	ready_label.text = "Plain: " + str(cooked[0]) + "\nRed bean: " + str(cooked[1]) + "\nCustard: " + str(cooked[2])

func end_round() -> void:
	total_money += money - start_money
