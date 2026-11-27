extends Node2D

@onready var player : AnimatedSprite2D = $Player

var combo = false
var combo_released_timer := 0.0


func _process(delta: float) -> void:
	
	
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		combo = true
		combo_released_timer = 0.0
		player.play("fresh_low")
		
		
	elif Input.is_action_pressed("ui_right"):
		if combo == true :
			combo_released_timer += 1
			if combo_released_timer >6:
				combo = false
		
		elif combo == false : 
			player.play("fresh_right")
			
			
	elif Input.is_action_pressed("ui_left"):
		if combo == true :
			combo_released_timer += 1
			if combo_released_timer >6:
				combo = false
		
		elif combo == false : 
			player.play("fresh_left")
		
	else :
		if combo == true : 
			player.play("fresh_high")
			combo = false
			
		elif player.animation != "fresh_high" or not player.is_playing():
			player.play("fresh_neutral")
		
	
