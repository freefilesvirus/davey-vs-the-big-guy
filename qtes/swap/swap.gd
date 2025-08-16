extends QTE


var lit:=false

var top:=false


var ticks:=0


func _ready()->void:
	super()
	
	
	top=randf()<.5
	
	
	var arrow:=$arrow
	
	
	var timer:=$Timer
	timer.wait_time=.2/Game.speed
	
	timer.timeout.connect(func():
		arrow.position.y-=16
		
		
		if ticks>=5: fail.emit()
		
		
		ticks+=1)
	
	
	for v in [fail,succeed]:
		v.connect(func(): timer.stop())


func _physics_process(_delta:float)->void:
	if !lit:
		lit=true
		
		var topLight:=$top
		var bottomLight:=$bottom
		
		(topLight if top else bottomLight).modulate=Color(0,1,0)
		(bottomLight if top else topLight).modulate=Color(1,0,0)
	
	
	if Input.is_action_just_pressed("shoot"): (succeed if ticks==(5 if top else 3) else fail).emit()
