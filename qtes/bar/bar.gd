extends QTE


@onready var arrow:=$arrow


var dir:=1


func _ready()->void:
	super()
	
	
	custom_minimum_size=$TextureRect.get_minimum_size()
	
	
	if randf()>.5:
		dir=-1
		
		
		arrow.position.x=347


func _physics_process(_delta:float)->void:
	arrow.position.x+=dir*4*Game.speed
	
	
	if abs(173-arrow.position.x)>173:
		arrow.position.x=clamp(arrow.position.x,0,347)
		
		fail.emit()
	
	
	if Input.is_action_just_pressed("shoot"): (succeed if arrow.position.x==clamp(arrow.position.x,149,193) else fail).emit()
