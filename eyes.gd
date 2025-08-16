extends Sprite3D


func _ready()->void:
	var timer:=Timer.new()
	add_child(timer)
	
	timer.timeout.connect(func():
		if randf()<.2: timer.wait_time=.04
		else: timer.wait_time=3+randf()*2
		
		frame=1
		await get_tree().create_timer(.2,false).timeout
		frame=0)
	
	timer.start()
