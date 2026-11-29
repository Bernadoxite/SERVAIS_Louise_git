extends AnimatedSprite2D

signal win
signal fail

enum WinAction {LEFT, RIGHT, COMBO_RELEASE}

@onready var fly : AnimatedSprite2D = $Fly

@export var fly_speed := 400
@export var response_time := 2.0
@export var restart_time := 1.5
@export var exit_point := Vector2(0,0)
@export var landing_points : Array[Vector2] = [Vector2(500,250), Vector2(600,250), Vector2(550,250)]


var  response_time_remaining :=2.0
var restart_time_remaining :=1.5

enum FlyMovement {COMING, LANDED, LEAVING, STAYING}
var fly_movement := FlyMovement.COMING

var current_landing_point := Vector2.ZERO
var win_action : WinAction = WinAction.LEFT

func _ready() -> void:
	position = exit_point
	response_time_remaining = response_time
	restart_time_remaining = restart_time
	
func _process(delta: float) -> void:
	match fly_movement : 
		FlyMovement.COMING : 
			position = position.move_toward(current_landing_point, fly_speed * delta)
			if position == current_landing_point : 
				fly_movement = FlyMovement.LANDED
	
		FlyMovement.LANDED: 
			response_time_remaining -= delta
			if response_time_remaining <= 0:
					print ("Fail")
					fail.emit()
					fly_movement = FlyMovement.STAYING
							
		FlyMovement.STAYING : 
			restart_time_remaining -=delta
			if restart_time_remaining <= 0:
				restart()
				
		FlyMovement.LEAVING : 
			position = position.move_toward(exit_point, fly_speed * delta)
			restart_time_remaining -=delta
			if restart_time_remaining <= 0:
				restart()
			
			
			
func new_round() -> void:
	win_action = WinAction.values().pick_random()
	current_landing_point = landing_points[win_action]
	
func frown() -> void :
	if fly_movement == FlyMovement.LANDED :
		print ("Win")
		win.emit()
		fly_movement = FlyMovement.LEAVING
		restart_time_remaining = restart_time 
	else : 
		pass

func restart() -> void:
	new_round()
	position = exit_point
	fly_movement = FlyMovement.COMING
	response_time_remaining = response_time
	restart_time_remaining = restart_time
	
