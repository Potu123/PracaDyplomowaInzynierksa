extends Node

var muzykaMenu: AudioStream = load("res://assets/Sounds/Menu.ogg")
var muzykaP1: AudioStream = load("res://assets/Sounds/P1.ogg")
var muzykaP2: AudioStream = load("res://assets/Sounds/P2.ogg")
var muzykaP3: AudioStream = load("res://assets/Sounds/P3.mp3")
var muzykaPorazka: AudioStream = load("res://assets/Sounds/Porazka.ogg")
var muzykaZwyciestwo: AudioStream = load("res://assets/Sounds/Zwycieztwo.mp3")

var BronGracz1: AudioStream = load("res://assets/Sounds/Gracz/Bron1.ogg")
var BronGracz2: AudioStream = load("res://assets/Sounds/Gracz/Bron2.ogg")
var BronGracz3: AudioStream = load("res://assets/Sounds/Gracz/Bron3.ogg")
var BronUlepszenie: AudioStream = load("res://assets/Sounds/Gracz/BronUlepszenie.ogg")
var Nietykalnosc: AudioStream = load("res://assets/Sounds/Gracz/Nietykalnosc.ogg")

var BronWrog1_2: AudioStream = load("res://assets/Sounds/Wróg/BronWrog1,2.ogg")
var BronWrog3: AudioStream = load("res://assets/Sounds/Wróg/BronWrog3.ogg")
var EksplozjaWrog1_2: AudioStream = load("res://assets/Sounds/Wróg/EksplozjaWrog1,2.ogg")
var EksplozjaWrog3: AudioStream = load("res://assets/Sounds/Wróg/EksplozjaWrog3.ogg")

var odtwarzaczMuzyki: AudioStreamPlayer
const rozmiarPuliSFX: int = 16
var pulaSFX: Array[AudioStreamPlayer] = []
var indeksPuliSFX: int = 0

var poprzednieZycieGracza: int = 5


func _ready() -> void:
	odtwarzaczMuzyki = AudioStreamPlayer.new()
	odtwarzaczMuzyki.name = "OdtwarzaczMuzyki"
	if (AudioServer.get_bus_index("Muzyka") != -1):
		odtwarzaczMuzyki.bus = "Muzyka"  
	else:
		odtwarzaczMuzyki.bus = "Master"
	add_child(odtwarzaczMuzyki)
	
	var szynaSFX:String
	if (AudioServer.get_bus_index("Efekty") != -1):
		szynaSFX = "Efekty"
	else:
		szynaSFX = "Master"
		
	for i in range(rozmiarPuliSFX):
		var graczSFX := AudioStreamPlayer.new()
		graczSFX.name = "SFX_" + str(i)
		graczSFX.bus = szynaSFX
		add_child(graczSFX)
		pulaSFX.append(graczSFX)
		

	SzynaZdarzen.poziom_rozpoczety.connect(Obsluz_poziom_rozpoczety)
	SzynaZdarzen.koniec_gry_porazka.connect(Obsluz_koniec_gry_porazka)
	SzynaZdarzen.koniec_gry_zwyciestwo.connect(Obsluz_koniec_gry_zwyciestwo)
	SzynaZdarzen.powrot_do_menu.connect(Obsluz_powrot_do_menu)
	
	SzynaZdarzen.strzal_gracza.connect(Obsluz_strzal_gracza)
	SzynaZdarzen.strzal_wroga.connect(Obsluz_strzal_wroga)
	SzynaZdarzen.przeciwnik_zniszczony.connect(Obsluz_przeciwnik_zniszczony)
	SzynaZdarzen.zmiana_zycia_gracza.connect(Obsluz_zmiana_zycia_gracza)
	SzynaZdarzen.bron_ulepszona.connect(Obsluz_bron_ulepszona)
	

	OdtworzMuzyke(muzykaMenu, true, 9.5)



func OdtworzMuzyke(strumien: AudioStream, czyPetla: bool = true, glosnoscDb: float = 0.0) -> void:
	if(strumien == null):
		return
	if(odtwarzaczMuzyki.stream == strumien && odtwarzaczMuzyki.playing):
		return
		
	if(strumien is AudioStreamOggVorbis):
		strumien.loop = czyPetla
	elif(strumien is AudioStreamMP3):
		strumien.loop = czyPetla
		
	odtwarzaczMuzyki.volume_db = glosnoscDb
	odtwarzaczMuzyki.stream = strumien
	odtwarzaczMuzyki.play()


func OdtworzSFX(strumien: AudioStream, minPitch: float = 1.0, maxPitch: float = 1.0, glosnoscDb: float = 0.0, czasTrwania: float = -1.0) -> void:
	if(strumien == null):
		return
	
	var odtwarzacz := pulaSFX[indeksPuliSFX]
	indeksPuliSFX = (indeksPuliSFX + 1) % rozmiarPuliSFX
	
	if(odtwarzacz.has_meta("aktywny_tween")):
		var staryTween: Tween = odtwarzacz.get_meta("aktywny_tween")
		if(is_instance_valid(staryTween) && staryTween.is_valid()):
			staryTween.kill()
		odtwarzacz.remove_meta("aktywny_tween")
	
	odtwarzacz.stream = strumien
	odtwarzacz.volume_db = glosnoscDb
	
	if(minPitch != maxPitch):
		odtwarzacz.pitch_scale = randf_range(minPitch, maxPitch)
	else:
		odtwarzacz.pitch_scale = minPitch
		
	odtwarzacz.play()
	
	if(czasTrwania > 0.0):
		var czasPrzedFade: float = max(0.05, czasTrwania - 0.2)
		var tween: Tween = create_tween()
		odtwarzacz.set_meta("aktywny_tween", tween)
		tween.tween_interval(czasPrzedFade)
		tween.tween_property(odtwarzacz, "volume_db", -40.0, 0.2)
		tween.tween_callback(odtwarzacz.stop)


func Obsluz_poziom_rozpoczety(nr: int) -> void:
	poprzednieZycieGracza = ZarzadcaGry.maksymalneZycieBazowe
	match nr:
		1:
			OdtworzMuzyke(muzykaP1, true, 9.5)
		2:
			OdtworzMuzyke(muzykaP2, true, 9.5)
		3:
			OdtworzMuzyke(muzykaP3, true, 2.0)

func Obsluz_powrot_do_menu() -> void:
	OdtworzMuzyke(muzykaMenu, true, 9.5)

func Obsluz_koniec_gry_porazka() -> void:
	OdtworzMuzyke(muzykaPorazka, false, 10.5)

func Obsluz_koniec_gry_zwyciestwo() -> void:
	OdtworzMuzyke(muzykaZwyciestwo, false, 2.0)

func Obsluz_strzal_gracza(poziom: int) -> void:
	match poziom:
		1:
			OdtworzSFX(BronGracz1, 0.98, 1.02)
		2:
			OdtworzSFX(BronGracz2, 0.98, 1.02)
		3:
			OdtworzSFX(BronGracz3, 0.98, 1.02)

func Obsluz_strzal_wroga(typ: int) -> void:
	if(typ == 3):
		OdtworzSFX(BronWrog3, 0.98, 1.02, 0.0, 3.0)
	else:
		OdtworzSFX(BronWrog1_2, 0.95, 1.05)

func Obsluz_przeciwnik_zniszczony(_pozycja: Vector2, _punkty: int, typ_wroga: int) -> void:
	if(typ_wroga == 3):
		OdtworzSFX(EksplozjaWrog3, 0.93, 1.07, 8.5)
	else:
		OdtworzSFX(EksplozjaWrog1_2, 0.93, 1.07, 8.5)

func Obsluz_zmiana_zycia_gracza(nowe_zycie: int) -> void:
	if(nowe_zycie < poprzednieZycieGracza):
		#+6.5 dB, 1.2s
		OdtworzSFX(Nietykalnosc, 1.0, 1.0, 6.5, 1.2)
	poprzednieZycieGracza = nowe_zycie

func Obsluz_bron_ulepszona(poziom: int) -> void:
	if(poziom > 1):
		OdtworzSFX(BronUlepszenie)
