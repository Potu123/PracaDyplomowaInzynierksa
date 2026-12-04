extends CharacterBody2D
class_name Gracz

const predkoscRuchu: float = 450.0
const promienKolizji: float = 41.0

# Granice ekranu (1600x900)
const granicaMinX: float = promienKolizji
const granicaMaksX: float = 1600.0 - promienKolizji
const granicaMinY: float = promienKolizji
const granicaMaksY: float = 900.0 - promienKolizji

const bazowyCzasPrzeladowania: float = 0.25
var licznikCzasuPrzeladowania: float = 0.0

const czasNietykalnosci: float = 1.2 # Sekundy
var czyNietykalny: bool = false
var licznikCzasuNietykalnosci: float = 0.0

@onready var sprite: Sprite2D = $Gracz_sprite
@onready var ksztaltKolizji: CollisionShape2D = $Gracz_shape


func _ready() -> void:
	add_to_group("gracz")
	SzynaZdarzen.gracz_zginal.connect(Obsluz_gracz_zginal)


func _physics_process(delta: float) -> void:
	#przeladowanie broni
	if(licznikCzasuPrzeladowania > 0.0):
		licznikCzasuPrzeladowania -= delta
		
	#nietykalnosc
	if(czyNietykalny):
		licznikCzasuNietykalnosci -= delta
		if(licznikCzasuNietykalnosci <= 0.0):
			czyNietykalny = false
			sprite.modulate.a = 1.0 #pelna widocznosc
		else:
			#miganie
			sprite.modulate.a = 0.4 if(fmod(licznikCzasuNietykalnosci * 10.0, 1.0) > 0.5) else 1.0
		
	ObsluzRuch()
	ObsluzStrzelanie()


func ObsluzRuch() -> void:
	var wektorKierunku: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = wektorKierunku * predkoscRuchu
	move_and_slide()
	
	# Ograniczenie ekranu (1600x900)
	global_position.x = clampf(global_position.x, granicaMinX, granicaMaksX)
	global_position.y = clampf(global_position.y, granicaMinY, granicaMaksY)


func ObsluzStrzelanie() -> void:
	var czyStrzelac := Input.is_action_pressed("ui_accept") || Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) || Input.is_key_pressed(KEY_SPACE)
	
	if(czyStrzelac && licznikCzasuPrzeladowania <= 0.0):
		SzynaZdarzen.strzal_gracza.emit(ZarzadcaGry.poziomBroni)
		WykonajStrzal()
		licznikCzasuPrzeladowania = bazowyCzasPrzeladowania

func WykonajStrzal() -> void:
	var poziomBroni: int = ZarzadcaGry.poziomBroni
	var nosStatku := global_position + Vector2(0, -32)
	match poziomBroni:
		1:
			# Poziom 1
			ZarzadcaPociskow.WystrzelPociskGracza(nosStatku, Vector2.UP, 800.0, 1)

		2:
			# Poziom 2
			var wylotLewy := global_position + Vector2(-16, -26)
			var wylotPrawy := global_position + Vector2(16, -26)
			ZarzadcaPociskow.WystrzelPociskGracza(wylotLewy, Vector2.UP, 850.0, 1)
			ZarzadcaPociskow.WystrzelPociskGracza(wylotPrawy, Vector2.UP, 850.0, 1)
		3:
			# Poziom 3
			var wylotLewy := global_position + Vector2(-16, -26)
			var wylotPrawy := global_position + Vector2(16, -26)
			var katLewy := Vector2.UP.rotated(deg_to_rad(-12.0))
			var katPrawy := Vector2.UP.rotated(deg_to_rad(12.0))
			ZarzadcaPociskow.WystrzelPociskGracza(wylotLewy, Vector2.UP, 900.0, 1)
			ZarzadcaPociskow.WystrzelPociskGracza(wylotPrawy, Vector2.UP, 900.0, 1)
			ZarzadcaPociskow.WystrzelPociskGracza(nosStatku + Vector2(-12, 0), katLewy, 900.0, 1)
			ZarzadcaPociskow.WystrzelPociskGracza(nosStatku + Vector2(12, 0), katPrawy, 900.0, 1)


func OtrzymajObrazenia(punkty: int = 1) -> void:
	#return #dla łatwego sprawdzania 
	if(czyNietykalny || !ZarzadcaGry.graW_toku):
		return
		
	czyNietykalny = true
	licznikCzasuNietykalnosci = czasNietykalnosci
	ZarzadcaGry.OdejmijZycieGracza(punkty)


func Obsluz_gracz_zginal() -> void:
	set_physics_process(false)
	hide()
	ksztaltKolizji.set_deferred("disabled", true)
