class_name AudioDirector
extends Node
## Musik und Klänge. Platzhalter, gehört der Klang-Session.

var sim: BattleSim


## Ohne laufenden Kampf (Hub).
func play_hub() -> void:
	sim = null


func bind(p_sim: BattleSim) -> void:
	sim = p_sim


## Kurzer Oberflächenklang, zum Beispiel "klick", "kauf", "fehler".
func ui(_name: String) -> void:
	pass
