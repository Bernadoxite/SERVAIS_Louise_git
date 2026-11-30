extends Node2D

@onready var player : AnimatedSprite2D = $Player
@onready var fly: AnimatedSprite2D = $Fly 

var combo = false
#var combo_released_timer := 0.0
#@export var combo_release_frames := 10

#var frown_ready := false
#var frown_direction := 0
#var frown_pressed_timer := 0.0
#@export var frown_confirm_frames := 12

@export var states : Array[String] = ["fresh", "nosebleed", "redeye", "dying", "verydying"]
var state_index := 0

var rounds_won := 0
var rounds_lost := 0


func _ready() -> void:
	fly.win.connect(win)
	fly.fail.connect(fail)
	player.animation_finished.connect(_on_anim_finished)
	play_action("neutral")
	

func _process(delta: float) -> void:
	
	if player.animation == states[state_index] + "_high" and player.is_playing():
		return
		
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right") :
		if combo == false:
			combo = true
			play_action("low") 
		if combo ==true :
			return
			
	if combo == true :
		combo = false
		play_action("high")
		fly.attempt(Fly.WinAction.COMBO_RELEASE)
		return
		
	if Input.is_action_just_pressed("ui_left"):
		play_action("left")
		fly.attempt(Fly.WinAction.LEFT)
	elif Input.is_action_just_pressed("ui_right"):
		play_action("right")
		fly.attempt(Fly.WinAction.RIGHT)
		
	#if Input.is_action_just_pressed("ui_left") and not (Input.is_action_pressed("ui_right")):
		#frown_ready = true
		#frown_direction = 0
		#frown_pressed_timer = 0
		#
	#if Input.is_action_just_pressed("ui_right") and not (Input.is_action_pressed("ui_left")):
		#frown_ready = true
		#frown_direction = 1
		#frown_pressed_timer = 0
		#
	#if combo == true:
		#frown_ready = false
		#
	#if frown_ready == true and Input.is_action_pressed("ui_left") and not Input.is_action_pressed("ui_right"):
		#frown_direction = 0
		#frown_pressed_timer += 1
	#elif frown_ready == true and Input.is_action_pressed("ui_right") and not Input.is_action_pressed("ui_left"):
		#frown_direction = 1
		#frown_pressed_timer += 1
	#else:
		#frown_pressed_timer = 0
	#
	#if frown_pressed_timer == frown_confirm_frames:
		#frown()
	#
	#if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		#combo = true
		#combo_released_timer = 0
		#play_action("low")
		#
	#elif player.animation == states[state_index] + "_high" and player.is_playing():
		#pass
		#
	#elif combo == true:
		#combo_released_timer += 1
		#if Input.is_action_just_released("ui_left") or Input.is_action_just_released("ui_right"):
			#if Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right"):
				#combo_released_timer = 0
				#play_action("neutral") 
						#
			#else:
				#combo = false
				#play_action("high") 
				#fly.attempt(2)
				#
		#elif combo_released_timer > combo_release_frames:
			#combo = false 
			#if Input.is_action_pressed("ui_left"):
				#play_action("left")
			#elif Input.is_action_pressed("ui_right"):
				#play_action("right")
			#else:
				#play_action("high")
			#
	#elif Input.is_action_pressed("ui_left"):
		#if Input.is_action_just_pressed("ui_left"):
			#play_action("left")
			#
#
	#elif Input.is_action_pressed("ui_right"):
		#if Input.is_action_just_pressed("ui_right"):
			#play_action("right")
#
	#else:
		#play_action("neutral")
		
		
#func frown() -> void : 
	#fly.attempt(frown_direction)
	
func _on_anim_finished() -> void:
	if Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_right"):
		combo = true
		play_action("low")
	elif Input.is_action_pressed("ui_left"):
		play_action("left")
	elif Input.is_action_pressed("ui_right"):
		play_action("right")
	else:
		play_action("neutral")
		
func play_action(action : String) -> void :
	player.play(states[state_index] + "_" + action)

func win() -> void:
	rounds_won += 1
	print("WINS : ", rounds_won)
	
func fail() -> void:
	rounds_lost += 1
	print("FAILS : ", rounds_lost)
	state_index += 1
	if state_index >= states.size () : 
		print("GAME OVER")
	
