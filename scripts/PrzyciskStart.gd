extends Button


signal start_pressed()


func _ready() -> void:
	pressed.connect(func(): start_pressed.emit())


func Obsluz_start_pressed() -> void:
	ZarzadcaGry.RozpocznijNowaGre()
	get_tree().change_scene_to_file("res://Scenes/Poziom1.tscn")
