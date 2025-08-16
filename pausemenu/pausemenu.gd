extends Control


@onready var end:=$end


func _ready()->void:
	visibility_changed.connect(func():
		get_tree().paused=visible
		
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
		
		if !visible and Game.ending:
			Game.ending=false
			
			end.visible=false
			
			
			get_tree().reload_current_scene())
	visibility_changed.emit()
	
	
	$start.pressed.connect(func(): visible=!visible)
	
	
	var music:=$music
	music.pressed.connect(func():
		if music.button_pressed: Music.play()
		else: Music.stop())
	
	var volume:=$volume
	volume.value_changed.connect(func(_v): AudioServer.set_bus_volume_linear(0,volume.value))
	
	var speed:=$speed
	speed.drag_ended.connect(func(_v): Game.speed=speed.value)
	
	var sensitivity:=$sensitivity
	sensitivity.drag_ended.connect(func(_v): Game.sensitivity=sensitivity.value)


func _input(_event:InputEvent)->void:
	if Input.is_action_just_released("pause"): visible=!visible
