extends Node


const maksymalneZycieBazowe: int = 5
const progiUlepszeniaBroni: Array[int] = [5, 25] # Ilosc zestrzelen do osiagniecia poziomu 2 i 3
var aktualnyPoziom: int = 1
var aktualneZycie: int = maksymalneZycieBazowe
var maksymalneZycie: int = maksymalneZycieBazowe

var ZdobytePunkty: int = 0
var poziomBroni: int = 1
var aktualnyProgUlepszeniaBroni: int = 5
const maksymalnaIloscPunktow: int = 70
var graW_toku: bool = false

func _ready() -> void:
	SzynaZdarzen.przeciwnik_zniszczony.connect(Obsluz_przeciwnik_zniszczony)
	SzynaZdarzen.koniec_gry_porazka.connect(Obsluz_koniec_gry_porazka)
	SzynaZdarzen.koniec_gry_zwyciestwo.connect(Obsluz_koniec_gry_zwyciestwo)
	SzynaZdarzen.powrot_do_menu.connect(Obsluz_powrot_do_menu)


func RozpocznijNowaGre() -> void:
	aktualnyPoziom = 1
	ZdobytePunkty = 0
	poziomBroni = 1
	aktualnyProgUlepszeniaBroni = progiUlepszeniaBroni[0]
	maksymalneZycie = maksymalneZycieBazowe
	aktualneZycie = maksymalneZycie
	graW_toku = true
	
	SzynaZdarzen.bron_ulepszona.emit(poziomBroni)
	SzynaZdarzen.poziom_rozpoczety.emit(aktualnyPoziom)
	SzynaZdarzen.zmiana_zycia_gracza.emit(aktualneZycie)
	SzynaZdarzen.aktualizacja_postepu.emit(ZdobytePunkty, aktualnyProgUlepszeniaBroni)

func RozpocznijKolejnyPoziom() -> void:
	aktualnyPoziom += 1
	aktualneZycie = maksymalneZycie
	SzynaZdarzen.zmiana_zycia_gracza.emit(aktualneZycie)
	SzynaZdarzen.poziom_rozpoczety.emit(aktualnyPoziom)


func OdejmijZycieGracza(wartosc: int = 1) -> void:
	if(!graW_toku):
		return
		
	aktualneZycie = max(0, aktualneZycie - wartosc)
	SzynaZdarzen.zmiana_zycia_gracza.emit(aktualneZycie)
	
	if(aktualneZycie <= 0):
		graW_toku = false
		SzynaZdarzen.gracz_zginal.emit()
		SzynaZdarzen.koniec_gry_porazka.emit()


func Obsluz_przeciwnik_zniszczony(_pozycja: Vector2, punkty: int, _typ_wroga: int = 1) -> void:
	if(!graW_toku):
		return
		
	ZdobytePunkty += punkty
	
	if(poziomBroni == 1 && ZdobytePunkty >= progiUlepszeniaBroni[0]):
		poziomBroni = 2
		aktualnyProgUlepszeniaBroni = progiUlepszeniaBroni[1]
		SzynaZdarzen.bron_ulepszona.emit(poziomBroni)
	elif(poziomBroni == 2 && ZdobytePunkty >= progiUlepszeniaBroni[1]):
		poziomBroni = 3
		aktualnyProgUlepszeniaBroni = progiUlepszeniaBroni[1]
		SzynaZdarzen.bron_ulepszona.emit(poziomBroni)
		
	SzynaZdarzen.aktualizacja_postepu.emit(ZdobytePunkty, aktualnyProgUlepszeniaBroni)

func Obsluz_koniec_gry_porazka() -> void:
	ZarzadcaPociskow.WyczyscWszystkiePociski()
	get_tree().change_scene_to_file.call_deferred("res://Scenes/ekran_porazka.tscn")


func Obsluz_koniec_gry_zwyciestwo() -> void:
	ZarzadcaPociskow.WyczyscWszystkiePociski()
	get_tree().change_scene_to_file.call_deferred("res://Scenes/ekran_zwyciestwo.tscn")


func Obsluz_powrot_do_menu() -> void:
	ZarzadcaPociskow.WyczyscWszystkiePociski()
	get_tree().change_scene_to_file.call_deferred("res://Scenes/ekran_start.tscn")
