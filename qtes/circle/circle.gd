extends QTE


var reverse:=false

@onready var dir:=1 if reverse else -1


@onready var pivot:=$circle if reverse else $arrow


func _ready()->void:
	super()
	
	
	custom_minimum_size=$circle/TextureRect.get_minimum_size()
	
	
	pivot.rotation+=randf()-.5


func _physics_process(_delta:float)->void:
	pivot.rotation+=.1*dir*Game.speed
	if abs(pivot.rotation)>5.3:
		pivot.rotation=5.3*dir
		
		fail.emit()
	
	
	if Input.is_action_just_pressed("shoot"): (succeed if abs(pivot.rotation)>4.7 else fail).emit()
