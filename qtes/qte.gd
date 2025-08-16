extends Control
class_name QTE


signal succeed
signal fail


var succeedSound:=preload("res://qtes/succeed.mp3")
var failSound:=preload("res://qtes/fail.mp3")


func _ready()->void:
	for s in [succeed,fail]:
		s.connect(func(): process_mode=Node.PROCESS_MODE_DISABLED)
	
	succeed.connect(func(): Game.createSound(succeedSound))
	fail.connect(func(): Game.createSound(failSound))
