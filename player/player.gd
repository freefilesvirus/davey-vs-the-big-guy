extends CharacterBody3D
class_name Player


var bullet:=preload("res://player/bullet.tscn")

var loaded:=false
var damage:=1


@onready var arm:=$arm
@onready var body:=$player


@onready var critcount:=$ui/critcount
var critcountTime:=0.0
var critcountCount:=0


@onready var camera:=$pivot/Camera3D
@onready var cameraPivot:=$pivot
@onready var cameraRayCast:=$pivot/RayCast3D

const cameraBump:=Vector3(0,.1,.4)
var cameraDist:=Vector3(0,1,4):
	set(v):
		cameraDist=v
		
		cameraRayCast.target_position=cameraDist+cameraBump


var running:=false


var busy:=""

var rollVec:=Vector3()

var backVec:=Vector3()


var shooting:=false
var shootingQTEs:=[]
var shootingSequence:=0
var shootingSubSequence:=0


signal healthChanged
var health:=1.0:
	set(v):
		v=clamp(v,0,1)
		if health==v: return
		elif v<health: Game.createSound3d(hurtSounds.pick_random(),global_position)
		
		health=v
		healthChanged.emit()
		
		
		if health==0: kill()

signal staminaChanged
@onready var staminaTimer:=$stamina
var stamina:=1.0:
	set(v):
		v=clamp(v,-1,1)
		if stamina==v: return
		
		if v<stamina: staminaTimer.start()
		
		stamina=v
		staminaChanged.emit()


var sequence:=[
	[[preload("res://qtes/bar/bar.tscn"),Vector2(298,474)]],
	[
		[preload("res://qtes/circle/circle.tscn"),Vector2(688,247)],
		[preload("res://qtes/circle/circle.tscn"),Vector2(688,342)],
		[preload("res://qtes/circle/circle.tscn"),Vector2(688,437),func(qte): qte.reverse=true],
	],
	[
		[preload("res://qtes/swap/swap.tscn"),Vector2(305,520)],
		[preload("res://qtes/swap/swap.tscn"),Vector2(370,520)],
		[preload("res://qtes/swap/swap.tscn"),Vector2(504,520)],
		[preload("res://qtes/swap/swap.tscn"),Vector2(434,520)],
		[preload("res://qtes/circle/circle.tscn"),Vector2(574,532)],
	],
	[],
]


var hurtSounds:=[
	preload("res://goliath/smack1.mp3"),
	preload("res://goliath/smack2.mp3")
]

var winSound:=preload("res://secrt.mp3")
var loseSound:=preload("res://qtes/bigfail.mp3")

var swingSound:=preload("res://player/swing.wav")


func _ready()->void:
	#Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	
	
	cameraRayCast.target_position=cameraDist+cameraBump
	
	
	Game.player=self


func _input(event:InputEvent)->void:
	if event is InputEventMouseMotion:
		cameraPivot.rotation.y-=event.relative.x/100.0*Game.sensitivity
		cameraPivot.rotation.x=clamp(cameraPivot.rotation.x-event.relative.y/100.0*Game.sensitivity,-1.1,1)


func _physics_process(delta:float)->void:
	if critcountCount>0:
		critcount.visible=true
		
		
		var mod:float=min(1,critcountCount/10.0)
		
		critcountTime+=delta*mod
		critcount.scale=Vector2(1,1)*(sin(critcountTime)+2)*max(mod,.3)
		critcount.rotation=sin(critcountTime*2)/4*mod
		critcount.position.x=480-critcount.get_minimum_size().x/2*critcount.scale.x
	
	
	fixCamera()
	
	
	if staminaTimer.is_stopped(): stamina+=.004
	
	
	if health==0: busy="dead"
	
	
	var inVec:=Input.get_vector("left","right","forward","backward")
	var moveVec:=Vector3(inVec.x,0,inVec.y).rotated(Vector3(0,1,0),cameraPivot.rotation.y)
	match busy:
		"":
			if inVec==Vector2():
				body.frame=0
				body.flip_h=false
			else:
				body.frame=6
				body.flip_h=inVec.x<0
			
			
			if Input.is_action_just_pressed("roll") and stamina>0:
				if moveVec!=Vector3():
					stamina-=.3
					
					if abs(inVec.y)>abs(inVec.x): body.frame=3
					else:
						body.frame=4
						body.flip_h=inVec.x>0
					
					busy="rolling"
					rollVec=moveVec
					
					get_tree().create_timer(.4,false).timeout.connect(func(): busy="")
				else:
					stamina-=.1
					
					busy="backstep"
					backVec=Vector3(0,0,1).rotated(Vector3(0,1,0),cameraPivot.rotation.y)
					
					get_tree().create_timer(.2,false).timeout.connect(func(): busy="")
			
			
			if moveVec!=Vector3():
				if Input.is_action_just_pressed("run") and stamina>0: running=true
				elif !Input.is_action_pressed("run") or stamina<=0: running=false
				
				if running: stamina-=.004
			
			if !busy: standardMove(moveVec,8 if running else 4)
			
			
			if Input.is_action_just_pressed("aim") and !loaded and !shooting:
				buildSequenceShooting(0)
				
				
				sequence.remove_at(len(sequence)-1)
				
				var newEnding:=[]
				for s in sequence:
					for ss:Array in s: newEnding.append(ss.duplicate(true))
				
				newEnding.shuffle()
				
				newEnding[0].append(func(_qte): quitShooting(true))
				
				sequence.append(newEnding)
			
			
			if loaded and !shooting and Input.is_action_just_pressed("shoot"): shoot()
		"rolling":
			staminaTimer.start()
			
			velocity.y-=.4
			setVelIgnoreY(rollVec*10)
		"backstep":
			body.frame=2
			
			
			staminaTimer.start()
			
			setVelIgnoreY(backVec*10)
		"shooting":
			body.frame=1
			
			
			standardMove(moveVec,2)
		"dead":
			body.frame=5
			
			
			velocity.y=0
			velocity*=.8
	
	
	arm.frame=1 if loaded else 0
	arm.visible=body.frame==0
	
	
	move_and_slide()


func kill()->void:
	if shooting: quitShooting(false,true)
	busy="dead"
	
	health=0
	
	
	Game.end("you died!")


func shoot()->CharacterBody3D:
	loaded=false
	
	
	Game.createSound3d(swingSound,global_position)
	
	
	busy="shooting"
	get_tree().create_timer(.4,false).timeout.connect(func(): busy="")
	
	
	var angle:float=cameraPivot.rotation.y
	var dir:=position.direction_to(Game.goliath.position).rotated(Vector3(0,1,0),-cameraPivot.rotation.y).x
	if abs(dir)<.3:
		angle=cameraPivot.rotation.y-dir
		
		
	var b:CharacterBody3D=bullet.instantiate()
	
	b.damage=damage
	
	b.add_collision_exception_with(self)
	
	b.velocity=Vector3(0,20,-50).rotated(Vector3(0,1,0),angle)
	
	get_parent().add_child(b)
	b.global_position=global_position+Vector3(0,1.5,0)
	
	return b


func ascendShooting()->void:
	critcountCount+=1
	critcount.text="x%d CRITS"%critcountCount
	
	for k in range(max(1,floor(critcountCount/3.0)**2)): critcount.text+="!"
	
	
	shootingSubSequence+=1
	
	if len(sequence[shootingSequence])<=shootingSubSequence:
		if len(sequence)>shootingSequence+1:
			shootingSequence+=1
			shootingSubSequence=0
			
			buildSequenceShooting(shootingSequence)
		else:
			Game.createSound(winSound).volume_linear=.4
			
			
			quitShooting()
	else:
		await get_tree().process_frame
		
		if len(shootingQTEs)<1:
			quitShooting()
			
			return
		shootingQTEs[-len(sequence[shootingSequence])+shootingSubSequence].process_mode=Node.PROCESS_MODE_INHERIT

func buildSequenceShooting(at:int)->void:
	shooting=true
	
	
	var k:=0
	for v in sequence[at]:
		var qte:QTE=v[0].instantiate()
		
		qte.position=v[1]
		
		for i in range(2,len(v)): v[i].call(qte)
		
		if k>0: qte.process_mode=Node.PROCESS_MODE_DISABLED
		
		
		qte.succeed.connect(ascendShooting)
		if shootingSequence<len(sequence)-1: qte.fail.connect(quitShooting)
		else: qte.fail.connect(func(): quitShooting(false,true))
		
		
		add_child(qte)
		shootingQTEs.append(qte)
		
		
		k+=1

func quitShooting(justRemove:=false,fall:=false)->void:
	for qte in shootingQTEs:
		if is_instance_valid(qte):
			if fall:
				FallOffscreen.create(qte)
				
				Game.createSound(loseSound).volume_linear=.1
			else: qte.queue_free()
			
			qte.succeed.disconnect(ascendShooting)
	shootingQTEs=[]
	
	
	if justRemove: return
	
	damage=critcountCount**3
	loaded=true
	
	
	shootingSequence=0
	shootingSubSequence=0
	
	
	critcount.visible=false
	critcountCount=0
	critcountTime=0.0
	
	
	await get_tree().create_timer(.2,false).timeout
	shooting=false


func standardMove(moveVec:Vector3,speed:=4)->void:
	if moveVec!=Vector3(): setVelIgnoreY(moveVec*speed)
	else: setVelIgnoreY(velocity*.8)
	
	velocity.y-=.4


func setVelIgnoreY(vec:Vector3)->void:
	velocity.x=vec.x
	velocity.z=vec.z


func fixCamera()->void:
	cameraRayCast.force_raycast_update()
	
	if cameraRayCast.is_colliding():
		camera.global_position=cameraRayCast.get_collision_point()-cameraPivot.to_global(cameraBump)+cameraPivot.global_position
	else: camera.global_position=cameraRayCast.to_global(cameraDist)


func canHit()->bool:
	return busy!="rolling"
