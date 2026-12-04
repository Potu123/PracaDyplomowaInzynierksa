extends Control
class_name StatystykiGracza

## HUD 

@onready var etykietaPoziom: Label = $StatPoziom
@onready var etykietaPZ: Label = $"StatPŻ"
@onready var etykietaZabojstwa: Label = $StatZabojstwa
@onready var etykietaCzas: Label = $StatCzas


func _ready() -> void:
	#podlaczenie pod sygnaly
	SzynaZdarzen.poziom_rozpoczety.connect(Obsluz_poziom_rozpoczety)
	SzynaZdarzen.zmiana_zycia_gracza.connect(Obsluz_zmiana_zycia_gracza)
	SzynaZdarzen.aktualizacja_postepu.connect(Obsluz_aktualizacja_postepu)
	SzynaZdarzen.aktualizacja_czasu.connect(Obsluz_aktualizacja_czasu)
	SzynaZdarzen.bron_ulepszona.connect(Obsluz_bron_ulepszona)
	
	InicjalizujPoczatkoweStatystyki()


func InicjalizujPoczatkoweStatystyki() -> void:
	etykietaPoziom.text = str(ZarzadcaGry.aktualnyPoziom)
	etykietaPZ.text = "%d" % [ZarzadcaGry.aktualneZycie]
	etykietaZabojstwa.text = "%d / %d" % [ZarzadcaGry.ZdobytePunkty, ZarzadcaGry.aktualnyProgUlepszeniaBroni]
	etykietaCzas.text = "10:00"

func Obsluz_poziom_rozpoczety(numerPoziomu: int) -> void:
	etykietaPoziom.text = str(numerPoziomu)

func Obsluz_zmiana_zycia_gracza(aktualneZycie: int) -> void:
	etykietaPZ.text = "%d" % [aktualneZycie]

func Obsluz_aktualizacja_czasu(pozostalyCzas: float) -> void:
	var calkowiteSekundy: int = int(max(0.0, pozostalyCzas))
	var minuty: int = calkowiteSekundy / 60
	var sekundy: int = calkowiteSekundy % 60
	etykietaCzas.text = "%02d:%02d" % [minuty, sekundy]

func Obsluz_bron_ulepszona(nowyPoziom: int) -> void:
	pass

func Obsluz_aktualizacja_postepu(zestrzeleni: int, celUlepszenia: int) -> void:
	etykietaZabojstwa.text = "%d / %d" % [zestrzeleni, celUlepszenia]
