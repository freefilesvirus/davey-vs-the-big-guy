extends Control
class_name FallOffscreen


var vel:=Vector2()
var rotVel:=0.0


static func create(node:Node)->FallOffscreen:
	var fo:=FallOffscreen.new()
	
	
	fo.global_position=node.global_position
	
	fo.vel=(fo.global_position-Vector2(DisplayServer.window_get_size())/2).normalized()
	fo.rotVel=-fo.vel.x/(15+randf()*10)
	
	fo.vel.x*=(randf()+.5)*4
	fo.vel.y=max(0,fo.vel.y)
	
	
	var parent:=node.get_parent()
	node.reparent(fo)
	parent.add_child(fo)
	
	node.position=Vector2(0,0)
	
	
	return fo


func _physics_process(_delta:float)->void:
	vel.x*=.99
	vel.y+=.4
	
	position+=vel
	
	
	rotVel*=.99
	
	rotation+=rotVel
	
	
	if position.y>1080: queue_free()
