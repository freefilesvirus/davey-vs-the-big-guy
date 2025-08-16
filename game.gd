extends CanvasLayer


var player:Player

var goliath:Goliath


var pausemenu

var speed:=1.0

var sensitivity:=.4


var ending:=false


func _ready()->void:
	pausemenu=load("res://pausemenu/pausemenu.tscn").instantiate()
	add_child(pausemenu)


func createSound(stream:AudioStream)->AudioStreamPlayer:
	var audioPlayer:=AudioStreamPlayer.new()
	
	audioPlayer.finished.connect(audioPlayer.queue_free)
	
	audioPlayer.stream=stream
	
	
	add_child(audioPlayer)
	
	audioPlayer.play()
	
	
	return audioPlayer

func createSound3d(stream:AudioStream,at:Vector3)->AudioStreamPlayer3D:
	var audioPlayer:=AudioStreamPlayer3D.new()
	
	audioPlayer.finished.connect(audioPlayer.queue_free)
	
	audioPlayer.stream=stream
	
	
	add_child(audioPlayer)
	audioPlayer.global_position=at
	
	audioPlayer.play()
	
	
	return audioPlayer


func end(message:String)->void:
	if ending: return
	ending=true
	
	
	pausemenu.end.visible=true
	pausemenu.end.text=message
	
	
	await get_tree().create_timer(3).timeout
	if ending and !pausemenu.visible: pausemenu.visible=true
