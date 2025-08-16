extends CharacterBody3D


var damage:=0


var ending:=false


var hurtSounds:=[
	preload("res://goliath/smack1.mp3"),
	preload("res://goliath/smack2.mp3")
]


func _physics_process(_delta:float)->void:
	var lastCol:=get_last_slide_collision()
	if lastCol and !ending:
		if lastCol.get_collider().get_parent() is Goliath:
			Game.goliath.health-=damage
			
			Game.createSound3d(hurtSounds.pick_random(),Game.goliath.global_position)
		
		
		ending=true
		
		TimedLinear.create(self,1,func(f):
			scale=Vector3(1,1,1)*abs(f-1)
			
			if f==1: queue_free())
	
	
	velocity.y-=1
	if ending: velocity*=Vector3(.9,1,.9)
	move_and_slide()
