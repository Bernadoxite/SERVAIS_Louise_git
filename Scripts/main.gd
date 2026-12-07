extends Node2D

@onready var player : AnimatedSprite2D = $Player
@onready var fly: AnimatedSprite2D = $Fly 


var combo = false

@export var states : Array[String] = ["fresh", "nosebleed", "redeye", "dying", "verydying"]
var state_index := 0

var rounds_won := 0
var rounds_lost := 0
var game_over := false

const SWATTER = preload("res://scenes/swatter.tscn")

func _ready() -> void:
	fly.win.connect(win)
	fly.fail.connect(fail)
	player.animation_finished.connect(_on_anim_finished)
	play_action("neutral")
	
	

func _process(delta: float) -> void:
	
	if game_over == true : 
		return
	
	if player.animation == states[state_index] + "_high" and player.is_playing():
		return
		
	if Input.is_action_pressed("frown_left") and Input.is_action_pressed("frown_right") :
		if combo == false:
			combo = true
			play_action("low") 
		return
			
	if combo == true :
		combo = false
		play_action("high")
		fly.attempt(Fly.WinAction.COMBO_RELEASE)
		return
		
	if Input.is_action_just_pressed("frown_left"):
		play_action("left")
		fly.attempt(Fly.WinAction.LEFT)
	elif Input.is_action_just_pressed("frown_right"):
		play_action("right")
		fly.attempt(Fly.WinAction.RIGHT)
	
func _on_anim_finished() -> void:
	if Input.is_action_pressed("frown_left") and Input.is_action_pressed("frown_right"):
		combo = true
		play_action("low")
	elif Input.is_action_pressed("frown_left"):
		play_action("left")
	elif Input.is_action_pressed("frown_right"):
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
	
	var swatter := SWATTER.instantiate()
	add_child(swatter)
	swatter.get_node("AnimationPlayer").play("swat")
	await get_tree().create_timer(1.0).timeout
	swatter.queue_free()
	
	state_index += 1
	
	if state_index >= states.size () : 
		game_over = true
		print("GAME OVER")
		return
		
	

	
	
	
