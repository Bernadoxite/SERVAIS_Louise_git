extends Node2D

@onready var player : AnimatedSprite2D = $Player
var combo = false
var combo_released_timer := 0.0

@onready var fly: AnimatedSprite2D = $Fly 
var rounds_won := 0
var rounds_lost := 0


func _ready() -> void:
	fly.win.connect(win)
	fly.fail.connect(fail)

func _process(delta: float) -> void:
	
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		combo = true
		player.play("fresh_low")
		
	elif combo == true and (Input.is_action_just_released("ui_right") or Input.is_action_just_released("ui_left")):
		
		if not Input.is_action_pressed("ui_right") and not Input.is_action_pressed("ui_left"):
			player.play("fresh_high")
			combo = false
			
		else:
			player.play("fresh_neutral")
			combo = false
			
	elif player.animation == "fresh_high" and player.is_playing():
		pass
			
	elif Input.is_action_pressed("ui_left"):
			player.play("fresh_left")
			frown()
			
	elif Input.is_action_pressed("ui_right"):
			player.play("fresh_right")
			
	else:
			player.play("fresh_neutral")
		
	
			
			
func frown() -> void : 
	fly.frown()

func win() -> void:
	rounds_won += 1
	print("WINS : ", rounds_won)
	
func fail() -> void:
	rounds_lost += 1
	print("FAILS : ", rounds_lost)
	
