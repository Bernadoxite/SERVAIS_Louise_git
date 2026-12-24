extends AnimatedSprite2D

class_name Fly

signal win
signal fail
signal landed
signal leaving

enum WinAction {LEFT, RIGHT, COMBO_RELEASE}

@onready var bzz : AudioStreamPlayer2D = $Bzz
@onready var boing : AudioStreamPlayer2D = $Boing

@export var fly_speed := 400
@export var response_time := 1.5
@export var exit_time := 1.5
@export var entry_points : Array[Vector2] = [Vector2(200,-30), Vector2(950,-30), Vector2(575,-30)]
@export var landing_points : Array[Vector2] = [Vector2(500,275), Vector2(650,275), Vector2(575,280)]

@export var presses_needed := 1
@export var combo_hold_needed := 0.5


var  response_time_remaining :=2.0
var exit_time_remaining :=2.0

enum FlyMovement {COMING, LANDED, LEAVING, STAYING}
var fly_movement := FlyMovement.COMING

var current_exit_point := Vector2.ZERO
var current_landing_point := Vector2.ZERO
var win_action : WinAction = WinAction.LEFT

var brow_low := false
var brow_up := false

@export var tuto := false
@export var tuto_action := 0

func _ready() -> void:
	
	if tuto == true : 
		win_action = tuto_action
	else : 
		win_action = WinAction.values().pick_random()
		
	current_exit_point = entry_points.pick_random() 
	current_landing_point = landing_points[win_action] 
	position = current_exit_point
	response_time_remaining = response_time
	exit_time_remaining = exit_time
	
func _process(delta: float) -> void:
	
	match fly_movement : 
		
		FlyMovement.COMING : 
			play("flying")
			if not bzz.playing:
				bzz.play()
			
			position = position.move_toward(current_landing_point, fly_speed * delta)
			if position == current_landing_point : 
				fly_movement = FlyMovement.LANDED
				landed.emit()
	
		FlyMovement.LANDED: 
			play("landed")
			if bzz.playing:
				bzz.stop()
			
			if brow_low == true : 
				position.y = current_landing_point.y + 20
			elif brow_up == true :
				position.y = current_landing_point.y - 15
				brow_up = false
			else : 
				position = position.move_toward(current_landing_point, fly_speed * delta)
			response_time_remaining -= delta
			
			if response_time_remaining <= 0:
					print ("Fail")
					fail.emit()
					fly_movement = FlyMovement.STAYING
							
		FlyMovement.STAYING : 
			play("landed")
			exit_time_remaining -=delta
			
			if exit_time_remaining <= 0:
				queue_free()
				
		FlyMovement.LEAVING : 
			play("flying")
			
			position = position.move_toward(current_exit_point, fly_speed * delta)
			exit_time_remaining -=delta
			
			
			if exit_time_remaining <= 0:
				queue_free()
			
	
func attempt(action : WinAction) -> void :
	
	if fly_movement == FlyMovement.LANDED :
		
		if action == win_action :
			
			if action == WinAction.COMBO_RELEASE :
				presses_needed = 1
			presses_needed -= 1  
		
			if presses_needed <= 0 :     
				print ("Win")
				win.emit()
				fly_movement = FlyMovement.LEAVING
				exit_time_remaining = exit_time
				leaving.emit()
				
				if action == WinAction.COMBO_RELEASE :
					if not boing.playing:
						boing.play()
					current_exit_point = entry_points[2]
					fly_speed = fly_speed * 3.0 
					
				
			await get_tree().create_timer(1).timeout
			presses_needed +=1
			
		else :
			response_time_remaining -= 0.3
