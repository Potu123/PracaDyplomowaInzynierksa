extends Node2D

## Singleton
## pylek / pula obiektow vs wezly

const uzyjPodejsciaWezlowego: bool = false

class DanePocisku:
	var pozycja: Vector2 = Vector2.ZERO
	var kierunek: Vector2 = Vector2.UP
	var predkosc: float = 0.0
	var promien: float = 6.0
	var obrazenia: int = 1
	var czasZycia: float = 0.0
	var aktywny: bool = false
	
	# pociski wrog3
	var amplitudaFali: float = 0.0
	var czestotliwoscFali: float = 0.0
	var czasTrwaniaFali: float = 0.0

const maksPociskowGracza: int = 300
const maksPociskowWrogow: int = 3000
const promienKolizjiWroga: float = 41.0

# ekran + margines
const granicaMinX: float = -50.0
const granicaMaksX: float = 1650.0
const granicaMinY: float = -50.0
const granicaMaksY: float = 950.0

# pula multimesh
var pociskiGracza: Array[DanePocisku] = []
var wolneIndeksyGracza: Array[int] = []
var multimeshInstancjaGracz: MultiMeshInstance2D
var multimeshGracz: MultiMesh
var aktywneIndeksyGracza: Array[int] = []

var pociskiWrogow: Array[DanePocisku] = []
var wolneIndeksyWrogow: Array[int] = []
var multimeshInstancjaWrog: MultiMeshInstance2D
var multimeshWrog: MultiMesh
var aktywneIndeksyWrogow: Array[int] = []

# wezly
var wezlyPociskowGracza: Array[Sprite2D] = []
var wezlyPociskowWrogow: Array[Sprite2D] = []
var aktualnyIndeksTeksturyGracza: int = 0

# tekstury
var teksturyPociskowGracza: Array[Texture2D] = []
var teksturaPociskuWroga: Texture2D


func _ready() -> void:
	ZaladujTekstury()
	InicjalizujPuleGracza()
	InicjalizujPuleWrogow()
	SzynaZdarzen.bron_ulepszona.connect(Obsluz_bron_ulepszona)


func ZaladujTekstury() -> void:
	teksturyPociskowGracza.append(load("res://Assets/GrczPocisk1.png"))
	teksturyPociskowGracza.append(load("res://Assets/GraczPocisk2.png"))
	teksturyPociskowGracza.append(load("res://Assets/GeaczPocisk3.png"))
	teksturaPociskuWroga = load("res://Assets/WrogPocisk.png")


func InicjalizujPuleGracza() -> void:
	multimeshInstancjaGracz = MultiMeshInstance2D.new()
	multimeshGracz = MultiMesh.new()
	multimeshGracz.transform_format = MultiMesh.TRANSFORM_2D
	multimeshGracz.use_colors = false
	multimeshGracz.instance_count = maksPociskowGracza
	multimeshGracz.visible_instance_count = 0
	multimeshInstancjaGracz.z_index = 10
	
	var siatka := QuadMesh.new()
	siatka.size = Vector2(20, 36)
	multimeshGracz.mesh = siatka
	
	multimeshInstancjaGracz.multimesh = multimeshGracz
	if(teksturyPociskowGracza.size() > 0):
		multimeshInstancjaGracz.texture = teksturyPociskowGracza[0]
	add_child(multimeshInstancjaGracz)
	
	pociskiGracza.resize(maksPociskowGracza)
	wolneIndeksyGracza.resize(maksPociskowGracza)
	for i in range(maksPociskowGracza):
		pociskiGracza[i] = DanePocisku.new()
		wolneIndeksyGracza[i] = i
		
	if(uzyjPodejsciaWezlowego):
		multimeshInstancjaGracz.visible = false


func InicjalizujPuleWrogow() -> void:
	multimeshInstancjaWrog = MultiMeshInstance2D.new()
	multimeshWrog = MultiMesh.new()
	multimeshWrog.transform_format = MultiMesh.TRANSFORM_2D
	multimeshWrog.use_colors = false
	multimeshWrog.instance_count = maksPociskowWrogow
	multimeshWrog.visible_instance_count = 0
	multimeshInstancjaWrog.z_index = 10
	
	var siatka := QuadMesh.new()
	siatka.size = Vector2(24, 24)
	multimeshWrog.mesh = siatka
	
	multimeshInstancjaWrog.multimesh = multimeshWrog
	if(teksturaPociskuWroga != null):
		multimeshInstancjaWrog.texture = teksturaPociskuWroga
	add_child(multimeshInstancjaWrog)
	
	pociskiWrogow.resize(maksPociskowWrogow)
	wolneIndeksyWrogow.resize(maksPociskowWrogow)
	for i in range(maksPociskowWrogow):
		pociskiWrogow[i] = DanePocisku.new()
		wolneIndeksyWrogow[i] = i
		
	if(uzyjPodejsciaWezlowego):
		multimeshInstancjaWrog.visible = false


func _physics_process(delta: float) -> void:
	if(uzyjPodejsciaWezlowego):
		AktualizujWezlyPociskowGracza(delta)
		AktualizujWezlyPociskowWrogow(delta)
	else:
		AktualizujPociskiGracza(delta)
		AktualizujPociskiWrogow(delta)


func AktualizujPociskiGracza(delta: float) -> void:
	var licznikWidocznych: int = 0
	var listaWrogow := get_tree().get_nodes_in_group("wrogowie")
	var i: int = aktywneIndeksyGracza.size() - 1
	
	while(i >= 0):
		var idx: int = aktywneIndeksyGracza[i]
		var pocisk: DanePocisku = pociskiGracza[idx]
		
		pocisk.pozycja += pocisk.kierunek * pocisk.predkosc * delta
		pocisk.czasZycia -= delta
		
		# poza plansza
		if(pocisk.czasZycia <= 0.0 || pocisk.pozycja.x < granicaMinX || pocisk.pozycja.x > granicaMaksX || pocisk.pozycja.y < granicaMinY || pocisk.pozycja.y > granicaMaksY):
			pocisk.aktywny = false
			wolneIndeksyGracza.push_back(idx)
			aktywneIndeksyGracza[i] = aktywneIndeksyGracza[aktywneIndeksyGracza.size() - 1]
			aktywneIndeksyGracza.pop_back()
			i -= 1
			continue
			
		# kolizja
		var czyTrafionoWroga: bool = false
		var dystansKolizjiKwadrat: float = pow(pocisk.promien + promienKolizjiWroga, 2.0)
		for wrog in listaWrogow:
			if(!is_instance_valid(wrog) || wrog.is_queued_for_deletion()):
				continue
			if(pocisk.pozycja.distance_squared_to(wrog.global_position) <= dystansKolizjiKwadrat):
				pocisk.aktywny = false
				wolneIndeksyGracza.push_back(idx)
				aktywneIndeksyGracza[i] = aktywneIndeksyGracza[aktywneIndeksyGracza.size() - 1]
				aktywneIndeksyGracza.pop_back()
				var rozmiarPrzedObrazeniami: int = aktywneIndeksyGracza.size()
				if(wrog.has_method("OtrzymajObrazenia")):
					wrog.OtrzymajObrazenia()
				if(aktywneIndeksyGracza.size() < rozmiarPrzedObrazeniami):
					return
				czyTrafionoWroga = true
				break
				
		if(czyTrafionoWroga):
			i -= 1
			continue

		var kat: float = pocisk.kierunek.angle() + PI / 2.0
		var transformacja := Transform2D(kat, pocisk.pozycja)
		multimeshGracz.set_instance_transform_2d(licznikWidocznych, transformacja)
		licznikWidocznych += 1
		i -= 1
		
	multimeshGracz.visible_instance_count = licznikWidocznych


func AktualizujPociskiWrogow(delta: float) -> void:
	var licznikWidocznych: int = 0
	var gracz := get_tree().get_first_node_in_group("gracz") as CharacterBody2D
	var pozycjaGracza: Vector2 = Vector2.ZERO
	var czyGraczDostepny: bool = false
	var promienGraczaKwadrat: float = 0.0
	
	if(gracz != null && gracz.visible):
		pozycjaGracza = gracz.global_position
		czyGraczDostepny = true
		promienGraczaKwadrat = pow(Gracz.promienKolizji + 6.0, 2.0)
		
	var i: int = aktywneIndeksyWrogow.size() - 1
	while(i >= 0):
		var idx: int = aktywneIndeksyWrogow[i]
		var pocisk: DanePocisku = pociskiWrogow[idx]
		
		pocisk.czasZycia -= delta
		pocisk.czasTrwaniaFali += delta
		
		var wektorRuchu: Vector2 = pocisk.kierunek * pocisk.predkosc
		if(pocisk.amplitudaFali != 0.0):
			var wektorBoczny := Vector2(-pocisk.kierunek.y, pocisk.kierunek.x)
			var predkoscBoczna: float = pocisk.amplitudaFali * pocisk.czestotliwoscFali * cos(pocisk.czestotliwoscFali * pocisk.czasTrwaniaFali)
			wektorRuchu += wektorBoczny * predkoscBoczna
			
		pocisk.pozycja += wektorRuchu * delta
		
		# poza plansza
		if(pocisk.czasZycia <= 0.0 || pocisk.pozycja.x < granicaMinX || pocisk.pozycja.x > granicaMaksX || pocisk.pozycja.y < granicaMinY || pocisk.pozycja.y > granicaMaksY):
			pocisk.aktywny = false
			wolneIndeksyWrogow.push_back(idx)
			aktywneIndeksyWrogow[i] = aktywneIndeksyWrogow[aktywneIndeksyWrogow.size() - 1]
			aktywneIndeksyWrogow.pop_back()
			i -= 1
			continue
			
		# kolizja
		if(czyGraczDostepny && pocisk.pozycja.distance_squared_to(pozycjaGracza) <= promienGraczaKwadrat):
			pocisk.aktywny = false
			wolneIndeksyWrogow.push_back(idx)
			aktywneIndeksyWrogow[i] = aktywneIndeksyWrogow[aktywneIndeksyWrogow.size() - 1]
			aktywneIndeksyWrogow.pop_back()
			var rozmiarPrzedObrazeniami: int = aktywneIndeksyWrogow.size()
			gracz.OtrzymajObrazenia(pocisk.obrazenia)
			if(aktywneIndeksyWrogow.size() < rozmiarPrzedObrazeniami):
				return
			i -= 1
			continue
			
		var kat: float = wektorRuchu.angle() + PI / 2.0
		var transformacja := Transform2D(kat, pocisk.pozycja)
		multimeshWrog.set_instance_transform_2d(licznikWidocznych, transformacja)
		licznikWidocznych += 1
		i -= 1
		
	multimeshWrog.visible_instance_count = licznikWidocznych


func AktualizujWezlyPociskowGracza(delta: float) -> void:
	var listaWrogow := get_tree().get_nodes_in_group("wrogowie")
	var indeks: int = wezlyPociskowGracza.size() - 1
	
	while(indeks >= 0):
		# sprawdzenie rozmiaru tablicy
		if(indeks >= wezlyPociskowGracza.size()):
			indeks = wezlyPociskowGracza.size() - 1
			if(indeks < 0):
				break
				
		var pocisk: Sprite2D = wezlyPociskowGracza[indeks]
		if(!is_instance_valid(pocisk)):
			wezlyPociskowGracza.remove_at(indeks)
			indeks -= 1
			continue
			
		var kierunek: Vector2 = pocisk.get_meta("kierunek")
		var predkosc: float = pocisk.get_meta("predkosc")
		var czasZycia: float = pocisk.get_meta("czasZycia") - delta
		pocisk.set_meta("czasZycia", czasZycia)
		
		pocisk.global_position += kierunek * predkosc * delta
		
		# poza plansza
		if(czasZycia <= 0.0 || pocisk.global_position.x < granicaMinX || pocisk.global_position.x > granicaMaksX || pocisk.global_position.y < granicaMinY || pocisk.global_position.y > granicaMaksY):
			pocisk.queue_free()
			wezlyPociskowGracza.remove_at(indeks)
			indeks -= 1
			continue
			
		# kolizja
		var czyTrafiono: bool = false
		var promien: float = pocisk.get_meta("promien")
		var dystansKwadrat: float = pow(promien + promienKolizjiWroga, 2.0)
		for wrog in listaWrogow:
			if(!is_instance_valid(wrog) || wrog.is_queued_for_deletion()):
				continue
			if(pocisk.global_position.distance_squared_to(wrog.global_position) <= dystansKwadrat):
				pocisk.queue_free()
				wezlyPociskowGracza.remove_at(indeks)
				if(wrog.has_method("OtrzymajObrazenia")):
					wrog.OtrzymajObrazenia()
				czyTrafiono = true
				break
				
		if(wezlyPociskowGracza.is_empty()):
			break
			
		indeks -= 1


func AktualizujWezlyPociskowWrogow(delta: float) -> void:
	var gracz := get_tree().get_first_node_in_group("gracz") as CharacterBody2D
	var pozycjaGracza: Vector2 = Vector2.ZERO
	var czyGraczDostepny: bool = false
	var promienGraczaKwadrat: float = 0.0
	
	if(gracz != null && gracz.visible):
		pozycjaGracza = gracz.global_position
		czyGraczDostepny = true
		promienGraczaKwadrat = pow(Gracz.promienKolizji + 6.0, 2.0)
		
	var indeks: int = wezlyPociskowWrogow.size() - 1
	while(indeks >= 0):
		# sprawdzenie rozmiaru tablicy
		if(indeks >= wezlyPociskowWrogow.size()):
			indeks = wezlyPociskowWrogow.size() - 1
			if(indeks < 0):
				break
				
		var pocisk: Sprite2D = wezlyPociskowWrogow[indeks]
		if(!is_instance_valid(pocisk)):
			wezlyPociskowWrogow.remove_at(indeks)
			indeks -= 1
			continue
			
		var kierunek: Vector2 = pocisk.get_meta("kierunek")
		var predkosc: float = pocisk.get_meta("predkosc")
		var czasZycia: float = pocisk.get_meta("czasZycia") - delta
		var amplituda: float = pocisk.get_meta("amplituda")
		var czestotliwosc: float = pocisk.get_meta("czestotliwosc")
		var czasFali: float = pocisk.get_meta("czasFali") + delta
		
		pocisk.set_meta("czasZycia", czasZycia)
		pocisk.set_meta("czasFali", czasFali)
		
		var wektorRuchu: Vector2 = kierunek * predkosc
		if(amplituda != 0.0):
			var wektorBoczny := Vector2(-kierunek.y, kierunek.x)
			var predkoscBoczna: float = amplituda * czestotliwosc * cos(czestotliwosc * czasFali)
			wektorRuchu += wektorBoczny * predkoscBoczna
			
		pocisk.global_position += wektorRuchu * delta
		pocisk.rotation = wektorRuchu.angle() + PI / 2.0
		
		# poza plansza
		if(czasZycia <= 0.0 || pocisk.global_position.x < granicaMinX || pocisk.global_position.x > granicaMaksX || pocisk.global_position.y < granicaMinY || pocisk.global_position.y > granicaMaksY):
			pocisk.queue_free()
			wezlyPociskowWrogow.remove_at(indeks)
			indeks -= 1
			continue
			
		# kolizja
		if(czyGraczDostepny && pocisk.global_position.distance_squared_to(pozycjaGracza) <= promienGraczaKwadrat):
			var obrazenia: int = pocisk.get_meta("obrazenia")
			pocisk.queue_free()
			wezlyPociskowWrogow.remove_at(indeks)
			gracz.OtrzymajObrazenia(obrazenia)
			# przerwanie przy pustej tablicy
			if(wezlyPociskowWrogow.is_empty()):
				break
				
		indeks -= 1


func WystrzelPociskGracza(pozycjaPoczatkowa: Vector2, kierunek: Vector2, predkosc: float = 750.0, obrazenia: int = 1, promien: float = 8.0, maksCzas: float = 4.0) -> void:
	if(uzyjPodejsciaWezlowego):
		# wersja wezlowa
		var pociskWezel := Sprite2D.new()
		if(teksturyPociskowGracza.size() > aktualnyIndeksTeksturyGracza):
			pociskWezel.texture = teksturyPociskowGracza[aktualnyIndeksTeksturyGracza]
		pociskWezel.global_position = pozycjaPoczatkowa
		pociskWezel.rotation = kierunek.angle() + PI / 2.0
		pociskWezel.z_index = 10
		
		pociskWezel.set_meta("kierunek", kierunek.normalized())
		pociskWezel.set_meta("predkosc", predkosc)
		pociskWezel.set_meta("obrazenia", obrazenia)
		pociskWezel.set_meta("promien", promien)
		pociskWezel.set_meta("czasZycia", maksCzas)
		
		add_child(pociskWezel)
		wezlyPociskowGracza.append(pociskWezel)
	else:
		# wersja z pula
		if(wolneIndeksyGracza.is_empty()):
			return
			
		var idx: int = wolneIndeksyGracza.pop_back()
		var pocisk: DanePocisku = pociskiGracza[idx]
		pocisk.pozycja = pozycjaPoczatkowa
		pocisk.kierunek = kierunek.normalized()
		pocisk.predkosc = predkosc
		pocisk.obrazenia = obrazenia
		pocisk.promien = promien
		pocisk.czasZycia = maksCzas
		pocisk.aktywny = true
		aktywneIndeksyGracza.append(idx)


func WystrzelPociskWroga(pozycjaPoczatkowa: Vector2, kierunek: Vector2, predkosc: float = 350.0, obrazenia: int = 1, promien: float = 6.0, maksCzas: float = 6.0, amplituda: float = 0.0, czestotliwosc: float = 0.0) -> void:
	if(uzyjPodejsciaWezlowego):
		# wersja wezlowa
		var pociskWezel := Sprite2D.new()
		pociskWezel.texture = teksturaPociskuWroga
		pociskWezel.global_position = pozycjaPoczatkowa
		pociskWezel.rotation = kierunek.angle() + PI / 2.0
		pociskWezel.z_index = 10
		
		pociskWezel.set_meta("kierunek", kierunek.normalized())
		pociskWezel.set_meta("predkosc", predkosc)
		pociskWezel.set_meta("obrazenia", obrazenia)
		pociskWezel.set_meta("promien", promien)
		pociskWezel.set_meta("czasZycia", maksCzas)
		pociskWezel.set_meta("amplituda", amplituda)
		pociskWezel.set_meta("czestotliwosc", czestotliwosc)
		pociskWezel.set_meta("czasFali", 0.0)
		
		add_child(pociskWezel)
		wezlyPociskowWrogow.append(pociskWezel)
	else:
		# wersja z pula
		if(wolneIndeksyWrogow.is_empty()):
			return
			
		var idx: int = wolneIndeksyWrogow.pop_back()
		var p: DanePocisku = pociskiWrogow[idx]
		p.pozycja = pozycjaPoczatkowa
		p.kierunek = kierunek.normalized()
		p.predkosc = predkosc
		p.obrazenia = obrazenia
		p.promien = promien
		p.czasZycia = maksCzas
		p.amplitudaFali = amplituda
		p.czestotliwoscFali = czestotliwosc
		p.czasTrwaniaFali = 0.0
		p.aktywny = true
		aktywneIndeksyWrogow.append(idx)


func Obsluz_bron_ulepszona(nowyPoziom: int) -> void:
	aktualnyIndeksTeksturyGracza = clamp(nowyPoziom - 1, 0, teksturyPociskowGracza.size() - 1)
	if(!uzyjPodejsciaWezlowego):
		if(aktualnyIndeksTeksturyGracza >= 0 && aktualnyIndeksTeksturyGracza < teksturyPociskowGracza.size()):
			multimeshInstancjaGracz.texture = teksturyPociskowGracza[aktualnyIndeksTeksturyGracza]


func WyczyscWszystkiePociski() -> void:
	if(uzyjPodejsciaWezlowego):
		for p in wezlyPociskowGracza:
			if(is_instance_valid(p)):
				p.queue_free()
		wezlyPociskowGracza.clear()
		
		for p in wezlyPociskowWrogow:
			if(is_instance_valid(p)):
				p.queue_free()
		wezlyPociskowWrogow.clear()
	else:
		for i in range(maksPociskowGracza):
			if(pociskiGracza[i].aktywny):
				pociskiGracza[i].aktywny = false
				wolneIndeksyGracza.push_back(i)
		multimeshGracz.visible_instance_count = 0
		aktywneIndeksyGracza.clear()
		aktywneIndeksyWrogow.clear()
		
		for i in range(maksPociskowWrogow):
			if(pociskiWrogow[i].aktywny):
				pociskiWrogow[i].aktywny = false
				wolneIndeksyWrogow.push_back(i)
		multimeshWrog.visible_instance_count = 0
