extends Control

@export var stall : Node2D
@export var big_grill : Texture2D
var is_open  = false

func _ready() -> void:
	close()
	

func open() -> void:
	visible = true
	is_open = true
	
func close() -> void:
	visible = false
	is_open = false


func _on_buybatter_pressed() -> void:
	if stall.money >= 2000:
		stall.batter += 30
		stall.props_update()
		stall.batter_availability.text = ("Batter: " + str(stall.batter))
		stall.money  -= 2000
		stall.money_label.text = ("Money: " + str(stall.money))


func _on_buygrill_pressed() -> void:
	if stall.money >= 1500 and stall.taiyaki_per_cook == 1 :
		stall.money += -1500
		stall.taiyaki_per_cook = 2
		stall.grill.texture = big_grill
		stall.money_label.text = ("Money: " + str(stall.money))
		

func _on_buypatience_pressed() -> void:
	if stall.money >= 1000 and stall.patience_multiplyer == 1:
		stall.patience_multiplyer = 2
		stall.money += -1000
		stall.money_label.text = ("Money: " + str(stall.money))
