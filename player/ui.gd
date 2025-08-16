extends Control


@onready var health:=$health/bar

@onready var stamina:=$stamina/bar
@onready var staminaNeg:=$stamina/neg


@onready var bosshealth:=$bosshealth/bar


func _ready()->void:
	get_parent().healthChanged.connect(func(): setBar(health,get_parent().health))
	get_parent().staminaChanged.connect(func(): setBar(stamina,get_parent().stamina,staminaNeg))
	
	while !is_instance_valid(Game.goliath): await get_tree().process_frame
	Game.goliath.healthChanged.connect(func(): setBar(bosshealth,Game.goliath.health/5832.0))


func setBar(bar:ColorRect,val:float,negativeBar:ColorRect=null)->void:
	bar.size.x=bar.get_parent().size.x*max(0,val)
	
	if negativeBar:
		negativeBar.size.x=negativeBar.get_parent().size.x*-min(val,0)
		negativeBar.position.x=negativeBar.get_parent().size.x-negativeBar.size.x
