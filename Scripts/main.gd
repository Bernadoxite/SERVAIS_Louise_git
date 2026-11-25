extends Node2D

@onready var player : AnimatedSprite2D = $Player

func _ready() -> void:
	pass


func _process(delta: float) -> void:
	
	
		
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		player.play("fresh_low")
	
		
	elif Input.is_action_pressed("ui_right"):
		player.play("fresh_right")
	elif Input.is_action_pressed("ui_left"):
		player.play("fresh_left")
	
	else :
		player.play("fresh_neutral")
	
