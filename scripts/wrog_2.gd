extends CharacterBody2D

# statystyki
var punktyZycia: int = 4
var puntyZaWroga : int = 3
var czyZniszczony: bool = false

# strzelanie
const stalyCzasOstrzalu: float = 1.0
const minLosowyCzas: float = 0.0
const maksLosowyCzas: float = 1.0
var licznikCzasuDoStrzalu: float = 0.0
const odstepOdGracza: float = 100.0

#ruch
const predkoscPatrolu: float = 250.0
const zasiegW_prawoLewo: float = 400.0
var granicaLewaX: float = 0.0
var granicaPrawaX: float = 0.0
var kierunekRuchuX: float = -1.0

func _ready() -> void:
	add_to_group("wrogowie")
	WyznaczNowyCzasStrzalu()
	
	# zasieg ruchu
	var pozycjaStartowaX: float = global_position.x
	granicaLewaX = pozycjaStartowaX - zasiegW_prawoLewo
	granicaPrawaX = pozycjaStartowaX + zasiegW_prawoLewo
	
	
func _physics_process(delta: float) -> void:
	ObsluzRuchPatrolowy(delta)
	licznikCzasuDoStrzalu -= delta
	if(licznikCzasuDoStrzalu <= 0.0):
		StrzelW_Gracza()
		WyznaczNowyCzasStrzalu()

		

func ObsluzRuchPatrolowy(delta: float) -> void:
	global_position.x += kierunekRuchuX * predkoscPatrolu * delta
	
	# lewa granica
	if(kierunekRuchuX < 0.0 && global_position.x <= granicaLewaX):
		global_position.x = granicaLewaX
		kierunekRuchuX = 1.0 # w prawo
		
	# prawa granica
	elif(kierunekRuchuX > 0.0 && global_position.x >= granicaPrawaX):
		global_position.x = granicaPrawaX
		kierunekRuchuX = -1.0 # w lewo

func WyznaczNowyCzasStrzalu() -> void:
	var losowyCzas: float = randf_range(minLosowyCzas, maksLosowyCzas)
	licznikCzasuDoStrzalu = stalyCzasOstrzalu + losowyCzas
	
func StrzelW_Gracza() -> void:
	#znalezienie gracza
	var gracz := get_tree().get_first_node_in_group("gracz")
	if(gracz == null):
		return # Gracz nie zyje lub nie ma go na scenie
		
	var pozycjaGracza: Vector2 = gracz.global_position
	var kierunekBazowy: Vector2 = (pozycjaGracza - global_position).normalized()
	var wektorBoczny: Vector2 = Vector2(-kierunekBazowy.y, kierunekBazowy.x)
	
	var celLewy: Vector2 = pozycjaGracza - (wektorBoczny * odstepOdGracza)
	var celPrawy: Vector2 = pozycjaGracza + (wektorBoczny * odstepOdGracza)
	
	var kierunekLewy: Vector2 = (celLewy - global_position).normalized()
	var kierunekPrawy: Vector2 = (celPrawy - global_position).normalized()
	
	SzynaZdarzen.strzal_wroga.emit(2)
	ZarzadcaPociskow.WystrzelPociskWroga(global_position + (kierunekLewy * 20.0), kierunekLewy, 350.0, 1)
	ZarzadcaPociskow.WystrzelPociskWroga(global_position + (kierunekPrawy * 20.0), kierunekPrawy, 350.0, 1)

func OtrzymajObrazenia() -> void:
	if(czyZniszczony):
		return
	punktyZycia -= 1
	if(punktyZycia <= 0):
		czyZniszczony = true
		ZniszczWroga()
		
func ZniszczWroga() -> void:
	remove_from_group("wrogowie")
	SzynaZdarzen.przeciwnik_zniszczony.emit(global_position, puntyZaWroga, 2)
	queue_free()
