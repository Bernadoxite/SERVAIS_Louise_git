extends CanvasLayer

@onready var restart : Button = $VBoxContainer/RESTART

func _ready() -> void:
	visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("pause"):
		if visible == true :
			visible = false
			get_tree().paused = false
			
		elif visible == false and get_tree().paused == false : 
			visible = true
			get_tree().paused = true
			restart.grab_focus()
			
