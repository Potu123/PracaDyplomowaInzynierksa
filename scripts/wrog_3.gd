extends CharacterBody2D
class_name Wrog3

# statystyki
var punktyZycia: int = 10
var puntyZaWroga : int = 5
var czyZniszczony: bool = false


# ruch
const predkoscObiegu: float = 0.125

var pozycjaStartowa: Vector2 = Vector2.ZERO
@onready var sciezkaRuchu: Path2D = $Path2D
@onready var torRuchu: PathFollow2D = $Path2D/PathFollow2D

#strzelanie
const czasTrwaniaSalwy: float = 3.0
const bazowyCzasPrzerwySalwy: float = 5.0
const maksLosowyCzasPrzerwy: float = 2.0
var czyTrwaSalwa: bool = true
var licznikFazySalwy: float = czasTrwaniaSalwy
const czasMiedzyStrzalamiWSalwie: float = 0.1
var licznikStrzaluWSalwie: float = 0.0
const predkoscPocisk1: float = 300.0
const predkoscPociskiFalowe: float = 300.0


func _ready() -> void:
	pozycjaStartowa = global_position
	licznikStrzaluWSalwie = 0.0
	licznikFazySalwy = 3.0
	czyTrwaSalwa = false
	add_to_group("wrogowie")
	ObsluzRuchMuszki(0.0)

func _physics_process(delta: float) -> void:
	ObsluzRuchMuszki(delta)
	ObsluzOstrzal(delta)


func ObsluzRuchMuszki(delta: float) -> void:
	torRuchu.progress_ratio = fmod(torRuchu.progress_ratio + predkoscObiegu * delta, 1.0)
	global_position = pozycjaStartowa + sciezkaRuchu.position + torRuchu.position


func ObsluzOstrzal(delta: float) -> void:
	licznikFazySalwy -= delta
	
	if(czyTrwaSalwa):
		licznikStrzaluWSalwie -= delta
		if(licznikStrzaluWSalwie <= 0.0):
			WystrzelPociskProsty()
			WystrzelPociskiFalowe()
			licznikStrzaluWSalwie = czasMiedzyStrzalamiWSalwie
			
		if(licznikFazySalwy <= 0.0):
			czyTrwaSalwa = false
			var losowaPrzerwa := randf_range(0.0, maksLosowyCzasPrzerwy)
			licznikFazySalwy = bazowyCzasPrzerwySalwy + losowaPrzerwa
			
	else:
		if(licznikFazySalwy <= 0.0):
			czyTrwaSalwa = true
			licznikFazySalwy = czasTrwaniaSalwy
			licznikStrzaluWSalwie = 0.0
			SzynaZdarzen.strzal_wroga.emit(3) 


func PobierzKierunekDoGracza() -> Vector2:
	var gracz := get_tree().get_first_node_in_group("gracz") as Node2D
	if(gracz != null):
		return (gracz.global_position - global_position).normalized()
	return Vector2.DOWN 


func WystrzelPociskProsty() -> void:
	var kierunek := PobierzKierunekDoGracza()
	var punktWylotu := global_position + (kierunek * 25.0)
	ZarzadcaPociskow.WystrzelPociskWroga(punktWylotu, kierunek, predkoscPocisk1, 1, 6.0, 6.0, 0.0, 0.0)


func WystrzelPociskiFalowe() -> void:
	var kierunek := PobierzKierunekDoGracza()
	var punktWylotu := global_position + (kierunek * 25.0)
	ZarzadcaPociskow.WystrzelPociskWroga(punktWylotu, kierunek, predkoscPociskiFalowe, 1, 6.0, 4.0, 80.0, 7.0)
	ZarzadcaPociskow.WystrzelPociskWroga(punktWylotu, kierunek, predkoscPociskiFalowe, 1, 6.0, 4.0, -80.0, 7.0)


func OtrzymajObrazenia() -> void:
	if(czyZniszczony):
		return
	punktyZycia -= 1
	if(punktyZycia <= 0):
		czyZniszczony = true
		ZniszczWroga()
		
func ZniszczWroga() -> void:
	remove_from_group("wrogowie")
	SzynaZdarzen.przeciwnik_zniszczony.emit(global_position, puntyZaWroga, 3)
	queue_free()
