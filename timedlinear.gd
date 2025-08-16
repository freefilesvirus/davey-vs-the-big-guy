extends Node
class_name TimedLinear


var duration:=1.0
var time:=0.0

signal tick(fraction:float)
signal finished


func _ready()->void: tick.emit(0)


func _physics_process(delta:float)->void:
	time=min(duration,time+delta)
	tick.emit(time/duration)
	
	
	if time>=duration:
		finished.emit()
		
		
		queue_free()


static func create(parent:Node,dur:float,callable:Callable)->TimedLinear:
	var tl:=TimedLinear.new()
	
	tl.duration=dur
	tl.tick.connect(callable)
	
	
	parent.add_child(tl)
	
	
	return tl
