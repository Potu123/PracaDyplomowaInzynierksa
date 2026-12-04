class_name ZarzadcaPoziomu
extends Node

## Maszyna Stanow

# stany
enum StanPoziomu {
	Przygotowanie,   # Krotka chwila przed startem poziomu
	WalkaW_Toku,    # Odliczanie czasu, fale wrogow
	PoziomUkonczony,# Czas przetrwany, czyszczenie i awans
	KoniecWygrana,  # Ukonczono wszystkie 3 poziomy
	KoniecPorazka   # Gracz stracil zycia
}

var aktualnyStan: StanPoziomu = StanPoziomu.Przygotowanie
@export var kontenerWrogow: Node2D
var czasPoziomuCalkowity: float = 45.0
var pozostalyCzasPoziomu: float = 45.0

# [{czas: sekunda, typ: TypWroga, pozycja: Vector2}, ...]
var harmonogramFal: Array[Dictionary] = []
var indeksNastepnejFali: int = 0


func _ready() -> void:
	SzynaZdarzen.gracz_zginal.connect(Obsluz_gracz_zginal)
	ZaladujPoziom(ZarzadcaGry.aktualnyPoziom)


func ZaladujPoziom(numerPoziomu: int) -> void:
	ZmienStan(StanPoziomu.Przygotowanie)
	indeksNastepnejFali = 0
	WyczyscPoleBitwy()
	
# wrogowie na poziomach
	match numerPoziomu:
		1:
			# POZIOM 1 (30 sekund)
			czasPoziomuCalkowity = 30.0
			harmonogramFal = [
				# 1x wrog1 na środku
				{"czas": 0.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(800, 250)},
				
				#2x wrog1 po lewo i prawo od pierwszego
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(600, 250)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1000, 250)},
				
				#2x wrog1 znowu po lewo i prawo od poprzednich
				{"czas": 15.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(400, 250)},
				{"czas": 15.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1200, 250)},
			]
		2:
			# POZIOM 2 (30 sekund)
			czasPoziomuCalkowity = 30.0
			harmonogramFal = [
				#1x wrog2 na starcie na srodku
				{"czas": 0.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(800, 225)},
				
				#3x wrog2 zaraz pod pierwszym wrog2
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(800, 310)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(870, 310)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(730, 310)},
				
				# 8x wrog1 (dwa bloczki 2x2) po lewo i po prawo
				# lewy bloczek
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(140, 280)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(250, 280)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(140, 380)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(250, 380)},
				# prawy bloczek 2x2:
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1350, 280)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1460, 280)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1350, 380)},
				{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1460, 380)},
			]
		3:
			# POZIOM 3 (40 sekund)
			czasPoziomuCalkowity = 40.0
			#czasPoziomuCalkowity = 70.0
			harmonogramFal = [
				#1x wrog3, 2x wrog1 po lewo i prawo od koncow ruchu wrog3
				{"czas": 0.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				{"czas": 0.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(310, 320)},
				{"czas": 0.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1290, 320)},
				
				
				#dodatkowi wrogowie do testów
				#{"czas": 5.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.1, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.2, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.3, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.4, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.5, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.6, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.7, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.8, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 5.9, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.1, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.2, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.3, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.4, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.5, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.6, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.7, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.8, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 6.9, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.1, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.2, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.3, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.4, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.5, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.6, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.7, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.8, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 7.9, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.1, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.2, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.3, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.4, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.5, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.6, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.7, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.8, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 8.9, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				#{"czas": 9.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
			#
				
				
				
				#pierwszy wrog3
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				
				# 5x wrog2 pod dolnym koncem toru ruchu wrogow3 (Y=500):
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(600, 500)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(700, 500)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(800, 500)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(900, 500)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPatrolujacy, "poz": Vector2(1000, 500)},
				
				# 8x wrog1 (kwadraty 2x2 po lewo i prawo koncow ruchu wrog3):
				# lewy kwadrat 2x2:
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(110, 270)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(210, 270)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(110, 370)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(210, 370)},
				# Prawy kwadrat 2x2:
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1390, 270)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1490, 270)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1390, 370)},
				{"czas": 10.0, "typ": FabrykaWrogow.TypWroga.WrogPodstawowy, "poz": Vector2(1490, 370)},
				
				#drugi wrog3
				{"czas": 11.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				
				#trzeci wrog3
				{"czas": 12.0, "typ": FabrykaWrogow.TypWroga.WrogPoMuszce, "poz": Vector2(800, 320)},
				
				
			
			]
			
	pozostalyCzasPoziomu = czasPoziomuCalkowity
	SzynaZdarzen.aktualizacja_czasu.emit(pozostalyCzasPoziomu)
	SzynaZdarzen.poziom_rozpoczety.emit(numerPoziomu)
	ZmienStan(StanPoziomu.WalkaW_Toku)


func _process(delta: float) -> void:
	if(aktualnyStan != StanPoziomu.WalkaW_Toku):
		return
	#czas
	pozostalyCzasPoziomu -= delta
	SzynaZdarzen.aktualizacja_czasu.emit(pozostalyCzasPoziomu)
	
	# fale
	var uplynalCzas: float = czasPoziomuCalkowity - pozostalyCzasPoziomu
	while (indeksNastepnejFali < harmonogramFal.size() && uplynalCzas >= harmonogramFal[indeksNastepnejFali]["czas"]):
		var daneFali: Dictionary = harmonogramFal[indeksNastepnejFali]
		FabrykaWrogow.StworzWroga(daneFali["typ"], daneFali["poz"], kontenerWrogow)
		indeksNastepnejFali += 1
		
	if(pozostalyCzasPoziomu <= 0.0):
		ObsluzUkonczeniePoziomu()


func ObsluzUkonczeniePoziomu() -> void:
	ZmienStan(StanPoziomu.PoziomUkonczony)
	SzynaZdarzen.poziom_ukonczony.emit(ZarzadcaGry.aktualnyPoziom)
	
	if(ZarzadcaGry.aktualnyPoziom < 3):
		ZarzadcaGry.RozpocznijKolejnyPoziom()
		ZaladujPoziom(ZarzadcaGry.aktualnyPoziom)
	else:
		ZmienStan(StanPoziomu.KoniecWygrana)
		SzynaZdarzen.koniec_gry_zwyciestwo.emit()


func WyczyscPoleBitwy() -> void:
	ZarzadcaPociskow.WyczyscWszystkiePociski()
	for dziecko in kontenerWrogow.get_children():
		dziecko.queue_free()


func ZmienStan(nowyStan: StanPoziomu) -> void:
	aktualnyStan = nowyStan


func Obsluz_gracz_zginal() -> void:
	ZmienStan(StanPoziomu.KoniecPorazka)
