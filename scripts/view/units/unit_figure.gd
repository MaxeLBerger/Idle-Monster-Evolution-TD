class_name UnitFigure
extends Node3D
## Eine Figur mit den Füßen im Ursprung, Blick nach +Z. Vertrag für Kampf und Lager.


## Angriffsbewegung in Richtung eines Weltpunkts.
func attack(_toward: Vector3) -> void:
	pass


## Kurzes Zucken bei Treffern.
func hurt() -> void:
	pass


## Freude, zum Beispiel nach Wellenende oder Verwandlung.
func celebrate() -> void:
	pass
