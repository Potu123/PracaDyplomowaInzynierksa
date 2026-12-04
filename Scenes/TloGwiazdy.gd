extends Node2D

const iloscGwiazd: int = 100
const szerokoscEkranu: float = 1600.0
const wysokoscEkranu: float = 900.0

var pozycjeGwiazd: Array[Vector2] = []
var predkosciGwiazd: Array[float] = []
var promienieGwiazd: Array[float] = []
var koloryGwiazd: Array[Color] = []


func _ready() -> void:
	for i in range(iloscGwiazd):
		var losowyX: float = randf_range(0.0, szerokoscEkranu)
		var losowyY: float = randf_range(0.0, wysokoscEkranu)
		pozycjeGwiazd.append(Vector2(losowyX, losowyY))
		
		var warstwa: int = randi_range(1, 2)
		match warstwa:
			1:
				predkosciGwiazd.append(70.0)
				promienieGwiazd.append(1.2)
				koloryGwiazd.append(Color(0.6, 0.7, 0.9, 0.5))
			2:
				predkosciGwiazd.append(160.0)
				promienieGwiazd.append(2.0)
				koloryGwiazd.append(Color(0.85, 0.9, 1.0, 0.8))


func _process(delta: float) -> void:
	for i in range(iloscGwiazd):
		pozycjeGwiazd[i].y += predkosciGwiazd[i] * delta
		
		if(pozycjeGwiazd[i].y > wysokoscEkranu):
			pozycjeGwiazd[i].y = 0.0
			pozycjeGwiazd[i].x = randf_range(0.0, szerokoscEkranu)
			
	queue_redraw()


func _draw() -> void:
	for i in range(iloscGwiazd):
		draw_circle(pozycjeGwiazd[i], promienieGwiazd[i], koloryGwiazd[i])
