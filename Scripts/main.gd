extends Node2D

const SWATTER = preload("res://Scenes/swatter.tscn")
const FLY1 = preload("res://Scenes/fly1.tscn")
const FLY2 = preload("res://Scenes/fly2.tscn")
const FLY3 = preload("res://Scenes/fly3.tscn")

@onready var player : AnimatedSprite2D = $Player

@onready var frt : AudioStreamPlayer2D = $Frt
@onready var swat : AudioStreamPlayer2D = $Swat

@onready var game_over_screen: CanvasLayer = $GameOverScreen
@onready var score : Label = $GameOverScreen/VBoxContainer/Score
@onready var retry : Button = $GameOverScreen/VBoxContainer/RETRY

@onready var pause_screen : CanvasLayer = $PauseScreen

@onready var go_screen : CanvasLayer = $GoScreen

@onready var tuto_screen: CanvasLayer = $Tuto
@onready var left : Label = $Tuto/LEFT
@onready var right : Label = $Tuto/RIGHT
@onready var both : Label = $Tuto/BOTH

@export var states : Array[String] = ["fresh", "nosebleed", "redeye", "dying", "verydying"]
var state_index := 0

var combo = false
var combo_hold_timer := 0.0

var level := 1
var game_over := false
var fails_in_a_row := 0
var rounds_won := 0
var rounds_lost := 0

@export var tuto := false
@export var tuto_action := 0
var intro_anim := false

@export var spawn_interval := 2.0 
@export var min_spawn_interval := 0.8
var spawn_time_remaining := 2.0

func _ready() -> void:
	
	player.animation_finished.connect(_on_anim_finished)
	play_action("neutral")
	
	if not tuto : 
		return
		
	intro_anim = true
	spawn_time_remaining = 999.0  
	await get_tree().create_timer(1).timeout
	play_action("left")
	frt.play()
	await get_tree().create_timer(1).timeout
	play_action("right")
	frt.play()
	await get_tree().create_timer(1).timeout
	play_action("neutral")
	intro_anim = false
	spawn_time_remaining = 4.0

func _process(delta: float) -> void:
	
	if game_over : 
		return
		
	spawn_time_remaining -= delta
	if spawn_time_remaining <= 0:
		_spawn_fly()
	
	if player.animation == states[state_index] + "_high" and player.is_playing():
		return
		
	if Input.is_action_pressed("frown_left") and Input.is_action_pressed("frown_right") :
		for child in get_children():
			if child is Fly and child.fly_movement == Fly.FlyMovement.LANDED:
				child.brow_low = true
		if combo == false:
			combo = true
			combo_hold_timer = 0.0
			play_action("low") 
			frt.stop()
		else : 
			combo_hold_timer += delta
		return
			
	if combo :
		if not Input.is_action_pressed("frown_left") and not Input.is_action_pressed("frown_right"): 
			combo = false
			
			for child in get_children():
				if child is Fly :
					child.brow_low = false
					if combo_hold_timer >= child.combo_hold_needed:
						child.attempt(Fly.WinAction.COMBO_RELEASE)
					if child.fly_movement == Fly.FlyMovement.LEAVING : 
						play_action("high")
						#boing.play()
		return
		
	if Input.is_action_just_pressed("frown_left"):
		play_action("left")
		frt.play()
		
		for child in get_children():
				if child is Fly :
					child.brow_up = true
					
	elif Input.is_action_just_pressed("frown_right"):
		play_action("right")
		frt.play()
		
		for child in get_children():
				if child is Fly :
					child.brow_up = true
		
	if Input.is_action_just_released("frown_left"):
		
		for child in get_children():
			if child is Fly:
				child.attempt(Fly.WinAction.LEFT)
				child.brow_up = false
		
	elif Input.is_action_just_released("frown_right"):
		for child in get_children():
			if child is Fly:
				child.attempt(Fly.WinAction.RIGHT)
				child.brow_up = false
		
func _spawn_fly() -> void : 
		spawn_time_remaining = spawn_interval
		
		var fly_type := FLY1
		if level == 3 :
			fly_type = FLY3
		if level == 2:
			fly_type = FLY2
			
		var fly := fly_type.instantiate()
		
		if tuto : 
			fly.tuto = true
			fly.tuto_action = tuto_action
			fly.response_time = 999.0
			spawn_time_remaining = 999.0
			
		add_child(fly)
		fly.win.connect(win)
		fly.fail.connect(fail)
		fly.landed.connect(landed)
		fly.leaving.connect(leaving)
		
		if state_index >= 2:
			fly.current_landing_point.y += 40.0
			
func _on_anim_finished() -> void:
	
	if game_over or intro_anim :
		return 
		
	if Input.is_action_pressed("frown_left") and Input.is_action_pressed("frown_right"):
		combo = true
		play_action("low")
		
	else:
		play_action("neutral")
		
func play_action(action : String) -> void :
	player.stop()
	player.play(states[state_index] + "_" + action)

func landed() -> void :
	if not tuto :
		return 
	_show_tuto_hint(tuto_action)
	
func leaving() -> void :
	if not tuto:
		return 
	spawn_time_remaining = 2.0
	_hide_tuto_hint(tuto_action)
	
func _show_tuto_hint(action : int) -> void :
	if action >= 0 :
		tuto_screen.visible = true
		
	if action == 0: 
		await get_tree().create_timer(2).timeout  
		for child in get_children():
			if child is Fly and child.fly_movement == Fly.FlyMovement.LANDED:
				left.visible = true
	if action == 1 :
		await get_tree().create_timer(0.5).timeout 
		for child in get_children():
			if child is Fly and child.fly_movement == Fly.FlyMovement.LANDED:
				right.visible = true 
		
	if action == 2 : 
		await get_tree().create_timer(1).timeout  
		for child in get_children():
			if child is Fly and child.fly_movement == Fly.FlyMovement.LANDED:
				both.visible = true
		
func _hide_tuto_hint(action : int) -> void :
	if action == 1 :
		left.visible = false
	if action == 2 : 
		right.visible = false
		
func win() -> void:
	if tuto : 
		tuto_action += 1
		if tuto_action ==3 : 
			tuto = false
			both.visible = false
			await get_tree().create_timer(1).timeout
			tuto_screen.visible = false
			go_screen.visible = true
			swat.play()
			await get_tree().create_timer(1.2).timeout
			get_tree().change_scene_to_file("res://Scenes/main.tscn")
			
		else : 
			spawn_time_remaining = 1.0 
		return
		
	rounds_won += 1
	fails_in_a_row = 0 
	if rounds_won == 20 and level == 2 :
		level = 3
		spawn_interval = 3
		spawn_time_remaining = 6.0
	elif rounds_won == 6 and level == 1 :
		level = 2
		spawn_interval = 3
		spawn_time_remaining = 6.0
	else :
		spawn_interval = max(spawn_interval * 0.95, min_spawn_interval)

func fail() -> void:
	rounds_lost += 1
	fails_in_a_row += 1
	_swat()
	state_index += 1
	spawn_time_remaining = 3
	if fails_in_a_row >= 2:
		spawn_time_remaining = spawn_time_remaining + 1.0
	
	if state_index >= states.size () : 
		_game_over()
		return
		
func _swat() -> void: 
	var swatter := SWATTER.instantiate()
	add_child(swatter)
	swatter.get_node("AnimationPlayer").play("swat")
	for child in get_children():
			if child is Fly:
				child.queue_free()
	await get_tree().create_timer(0.1).timeout
	if not swat.playing:
		swat.play()
	await get_tree().create_timer(0.5).timeout
	swatter.queue_free()
	
func _game_over() -> void:
		game_over = true
		await get_tree().create_timer(0.5).timeout
		
		if rounds_won == 1 :
			score.text = "%d FLY" %rounds_won
		else:
			score.text = "%d FLIES" %rounds_won
			
		game_over_screen.visible = true
		get_tree().paused = true
		retry.grab_focus()
		
		if not swat.playing:
			swat.play()


func _on_retry_main_pressed() -> void:
	pause_screen.visible = false
	game_over_screen.visible = false
	go_screen.visible = true
	swat.play()
	await get_tree().create_timer(1.2).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
	
func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/intro.tscn")
