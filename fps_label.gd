extends Label

func _process(_delta: float) -> void:
	var fps: int = Engine.get_frames_per_second()
	text = "FPS: %d" % fps
	
	if fps >= 60:
		modulate = Color("28e7f2")
	elif fps >= 30:
		modulate = Color("ffb347")
	else:
		modulate = Color("ff5555")
