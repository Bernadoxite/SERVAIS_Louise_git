extends AnimatedSprite2D

@onready var fly : AnimatedSprite2D = $Fly
@export var fly_speed := 400
@export var response_time := 2.0
@export var landing_point := Vector2(500,250)
@export var exit_point := Vector2(0,0)
@export var response_timer := 2.0

enum FlyMovement {COMING, LANDED, LEAVING, STAYING}
var fly_movement := FlyMovement.COMING

func _ready() -> void:
	position = exit_point
	
func _process(delta: float) -> void:
	match fly_movement : 
		FlyMovement.COMING : 
			position = position.move_toward(landing_point, fly_speed * delta)
			if position == landing_point : 
				fly_movement = FlyMovement.LANDED
	
		FlyMovement.LANDED: 
			response_timer -= delta
			if Input.is_action_just_pressed("ui_left") :
				print ("Win")
				fly_movement = FlyMovement.LEAVING
				position = position.move_toward(exit_point, fly_speed * delta)
			else :
				if response_timer<= 0:
					print ("Fail")
					fly_movement = FlyMovement.STAYING
					
		FlyMovement.STAYING : 
			pass
				
				
		FlyMovement.LEAVING : 
			position = position.move_toward(exit_point, fly_speed * delta)
			
