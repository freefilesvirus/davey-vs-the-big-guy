extends Node3D
class_name Goliath


@onready var spearHurt:=$goliath/Armature/Skeleton3D/spear_2/spearhurt

@onready var feetHurt:=$feethurt


@onready var collision:=$collision


@onready var anim:=$goliath/AnimationPlayer


var busy:=false


var hops:=[
	preload("res://goliath/hop1.mp3"),
	preload("res://goliath/hop2.mp3"),
	preload("res://goliath/hop3.mp3")
]
var impacts:=[
	preload("res://goliath/impact1.wav"),
	preload("res://goliath/impact2.wav"),
	preload("res://goliath/impact3.wav"),
]
var thrusts:=[
	preload("res://goliath/thrust1.mp3"),
	preload("res://goliath/thrust2.mp3"),
]
var dies:=[
	preload("res://goliath/die1.mp3"),
	preload("res://goliath/die2.mp3"),
	preload("res://goliath/die3.mp3")
]


signal healthChanged
var health:=5832.0:
	set(v):
		v=clamp(v,0,5832)
		if health==v: return
		
		health=v
		healthChanged.emit()
		
		
		if health==0:
			Game.createSound3d(dies.pick_random(),global_position)
			anim.play("die")
			
			Game.end("you won!")


func _ready()->void:
	Game.goliath=self
	
	
	await get_tree().create_timer(1,false).timeout
	behavior()


func behavior()->void:
	if busy: return
	busy=true
	
	
	if position.distance_squared_to(Game.player.position)<60:
		anim.play("stab")
		
		
		get_tree().create_timer(.5,false).timeout.connect(func(): Game.createSound3d(thrusts.pick_random(),global_position))
		get_tree().create_timer(.8,false).timeout.connect(func(): hurtWith(spearHurt,.2))
		
		
		await anim.animation_finished
		if terminate(): return
		
		anim.play("stabreturn")
		
		await anim.animation_finished
		if terminate(): return
	else:
		anim.play("jump")
		
		
		await get_tree().create_timer(1.1,false).timeout
		if terminate(): return
		
		
		Game.createSound3d(hops.pick_random(),global_position)
		
		
		collision.get_child(0).disabled=true
		
		var from:=position
		var to:=Game.player.position if Game.player.is_on_floor() else Vector3()
		to+=(from-to).normalized()*(randf()*4+1)
		
		await TimedLinear.create(self,1.5,func(f):
			position=lerp(from,to,f)
			position.y=sin(f*PI)*4).finished
		
		
		anim.play("land",.2,1.5)
		
		
		Game.createSound3d(impacts.pick_random(),global_position)
		
		
		hurtWith(feetHurt,.4)
		
		collision.get_child(0).disabled=false
		
		await anim.animation_finished
		if terminate(): return
	
	
	anim.play("idle")
	busy=false
	
	await get_tree().create_timer(.5,false).timeout
	if terminate(): return
	behavior()


func terminate()->bool:
	return health==0


func _physics_process(_delta:float)->void:
	var dif:=Game.player.position-position
	if abs(dif.x)+abs(dif.z)<1 or health==0: return
	
	look_at(Game.player.position*Vector3(1,0,1)+Vector3(0,position.y,0),Vector3(0,1,0))
	rotation.y+=PI


func hurtWith(with:Area3D,damage:float,knockback:=true)->void:
	if !(Game.player in with.get_overlapping_bodies() and Game.player.canHit()): return
	
	
	Game.player.health-=damage
	
	
	if !knockback: return
	
	if Game.player.busy=="":
		Game.player.busy="backstep"
		Game.player.backVec=((Game.player.position-position)*Vector3(1,0,1)).normalized()
		
		get_tree().create_timer(damage,false).timeout.connect(func(): Game.player.busy="")
	else: Game.player.velocity+=((Game.player.position-position)*Vector3(1,0,1)).normalized()*damage*100
