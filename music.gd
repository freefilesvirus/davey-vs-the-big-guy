extends AudioStreamPlayer


func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	
	
	volume_linear=.1
	
	stream=load("res://music.mp3")
	play()
