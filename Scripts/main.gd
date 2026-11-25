extends Node2D

@onready var player : AnimatedSprite2D = $Player
@onready var combo = false

func _ready() -> void:
	pass


func _process(delta: float) -> void:
	
	
		
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		player.play("fresh_low")
		combo = true
		
		
	elif  combo==true  and not Input.is_action_pressed("ui_left") and not Input.is_action_pressed("ui_right"):
		player.play("fresh_high")
		combo = false
		
		
	
		
	elif Input.is_action_pressed("ui_right"):
		player.play("fresh_right")
	elif Input.is_action_pressed("ui_left"):
		player.play("fresh_left")
	
	else :
		if player.animation != "fresh_high" or not player.is_playing():
			player.play("fresh_neutral")
	
