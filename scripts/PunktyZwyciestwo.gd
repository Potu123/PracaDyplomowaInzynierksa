extends Label


func _ready() -> void:
	text = "Zdobyte punkty: %d / %d" % [ZarzadcaGry.ZdobytePunkty, ZarzadcaGry.maksymalnaIloscPunktow]



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
