extends Node

# gracz
signal zmiana_zycia_gracza(aktualne_zycie: int)
signal gracz_zginal()
signal bron_ulepszona(nowy_poziom: int)
signal strzal_gracza(poziom_broni: int)

# rozgrywka
signal przeciwnik_zniszczony(pozycja: Vector2, punkty: int, typ_wroga: int)
signal strzal_wroga(typ_wroga: int)
signal aktualizacja_postepu(zestrzeleni: int, cel_ulepszenia: int)
signal aktualizacja_czasu(pozostaly_czas: float)

# poziom
signal poziom_rozpoczety(numer_poziomu: int)
signal poziom_ukonczony(numer_poziomu: int)
signal koniec_gry_porazka()
signal koniec_gry_zwyciestwo()
signal powrot_do_menu()
