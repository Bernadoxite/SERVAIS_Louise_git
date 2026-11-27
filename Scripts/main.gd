extends Node2D

@onready var player : AnimatedSprite2D = $Player
var combo = false
var combo_released_timer := 0.0

@onready var fly : AnimatedSprite2D = $Fly
@export var fly_speed := 400.0
@export var response_timer := 2.0

@export var left_eyebrow := Vector2(200,0)
@export var fly_exit_point := Vector2(0,0)

enum FlyMovement {COMING, LANDED, LEAVING, STAYING}
var fly_movement := FlyMovement.COMING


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
		
	match fly_movement : 
		FlyMovement.COMING : 
			fly.position = fly.position.move_toward(left_eyebrow, fly_speed * delta)
			if fly.position == left_eyebrow : 
				fly_movement = FlyMovement.LANDED
	
		FlyMovement.LANDED: 
			response_timer -= delta
			if Input.is_action_just_pressed("ui_left") and 	not Input.is_action_pressed("ui_right"):
				print ("Win")
				fly_movement = FlyMovement.LEAVING
				fly.position = fly.position.move_toward(fly_exit_point, fly_speed * delta)
			else :
				if response_timer<= 0:
					print ("Fail")
					fly_movement = FlyMovement.STAYING
					
		FlyMovement.STAYING : 
			pass
				
				
		FlyMovement.LEAVING : 
			fly.position = fly.position.move_toward(fly_exit_point, fly_speed * delta)
			
