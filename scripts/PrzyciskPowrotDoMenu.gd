extends Button


func _ready() -> void:
	pressed.connect(func(): SzynaZdarzen.powrot_do_menu.emit())
