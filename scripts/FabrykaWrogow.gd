## wzorzec projektowey Fabryka (Factory Pattern).
class_name FabrykaWrogow
extends RefCounted


enum TypWroga {
	WrogPodstawowy,  # Wrog 1
	WrogPatrolujacy, # Wrog 2
	WrogPoMuszce  # Wrog 3
}

static var scenaWrogPodstawowy: PackedScene = preload("res://Components/Wrog1.tscn")
static var scenaWrogPatrolujacy: PackedScene = preload("res://Components/Wrog2.tscn")
static var scenaWrogPoMuszce: PackedScene = preload("res://Components/Wrog3.tscn")

static func StworzWroga(typ: TypWroga, pozycjaSpawnu: Vector2, wezelRodzic: Node) -> Node2D:
	var nowaInstancja: Node2D = null
	match typ:
		TypWroga.WrogPodstawowy:
			nowaInstancja = scenaWrogPodstawowy.instantiate() as Node2D
		TypWroga.WrogPatrolujacy:
			nowaInstancja = scenaWrogPatrolujacy.instantiate() as Node2D
		TypWroga.WrogPoMuszce:
			nowaInstancja = scenaWrogPoMuszce.instantiate() as Node2D
			
	nowaInstancja.global_position = pozycjaSpawnu
	wezelRodzic.add_child(nowaInstancja)
			
	return nowaInstancja
