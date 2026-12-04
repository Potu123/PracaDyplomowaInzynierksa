extends CharacterBody2D

# statystyki
var punktyZycia: int = 2
var puntyZaWroga : int = 1
var czyZniszczony: bool = false

# strzelanie
const stalyCzasOstrzalu: float = 2.0
const minLosowyCzas: float = 0.0
const maksLosowyCzas: float = 1.0
var licznikCzasuDoStrzalu: float = 0.0

func _ready() -> void:
	add_to_group("wrogowie")
	WyznaczNowyCzasStrzalu()
func _physics_process(delta: float) -> void:
	licznikCzasuDoStrzalu -= delta
	if(licznikCzasuDoStrzalu <= 0.0):
		StrzelW_Gracza()
		WyznaczNowyCzasStrzalu()
		
func WyznaczNowyCzasStrzalu() -> void:
	var losowyCzas: float = randf_range(minLosowyCzas, maksLosowyCzas)
	licznikCzasuDoStrzalu = stalyCzasOstrzalu + losowyCzas
	
func StrzelW_Gracza() -> void:
	#znalezienie gracza
	var gracz := get_tree().get_first_node_in_group("gracz")
	if(gracz == null):
		return # Gracz nie zyje lub nie ma go na scenie
		
	#wektor kierunku
	var pozycjaGracza: Vector2 = gracz.global_position
	var kierunek: Vector2 = (pozycjaGracza - global_position).normalized()
	
	# strzal
	var punktWylotu := global_position + (kierunek * 20.0)
	SzynaZdarzen.strzal_wroga.emit(1)
	ZarzadcaPociskow.WystrzelPociskWroga(punktWylotu, kierunek, 350.0, 1)

func OtrzymajObrazenia() -> void:
	if(czyZniszczony):
		return
	punktyZycia -= 1
	if(punktyZycia <= 0):
		czyZniszczony = true
		ZniszczWroga()
		
func ZniszczWroga() -> void:
	remove_from_group("wrogowie")
	SzynaZdarzen.przeciwnik_zniszczony.emit(global_position, puntyZaWroga, 1)
	queue_free()
