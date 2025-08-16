extends TextureRect


func _ready()->void:
	get_parent().visibility_changed.connect(func():
		if !get_parent().visible: queue_free())
