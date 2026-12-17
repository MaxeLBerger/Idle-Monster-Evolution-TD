class_name MonsterUnit
extends RefCounted
## Ein gesetztes Monster. Darstellung und Oberfläche lesen nur.

## Wen ein Monster zuerst angreift.
enum Priority { FIRST, LAST, STRONG, WEAK, FAST, VULNERABLE }
const PRIORITY_NAMES: Array[String] = ["Vorderster", "Hinterster", "Stärkster", "Schwächster", "Schnellster", "Anfälligster"]

var id: String
var stage: int = 1
var level: int = 1
var boost: int = 1
var slot: int = 0
var pos: Vector2
var stats: Dictionary
var cooldown: float = 0.0
var spent: int = 0
var priority: Priority = Priority.FIRST
## ID aus AbilityCatalog, "" ohne Fähigkeit (Stufe 1).
var ability: String = ""
## Restliche Abklingzeit in s, 0 heißt bereit.
var ability_left: float = 0.0
## Volle Wartezeit dieser Fähigkeit, mit Kampfregel und Forschung.
var ability_total: float = 0.0
var autocast: bool = true
## Angriffstempo-Bonus (0.4 = 40 %), gilt solange haste_left > 0.
var haste: float = 0.0
var haste_left: float = 0.0
## Benommen durch den Nebelfürsten: kein Angriff.
var daze_left: float = 0.0
var damage_dealt: float = 0.0
var last_target_id: int = 0
var ramp_hits: int = 0
var attack_count: int = 0


func element() -> String:
	return MonsterCatalog.ALL[id]["element"]


## 0 (gerade benutzt) bis 1 (bereit), für Ladeanzeigen.
func ability_charge() -> float:
	if ability.is_empty():
		return 0.0
	var total := ability_total if ability_total > 0.0 else float(AbilityCatalog.ALL[ability]["cooldown"])
	return 1.0 - clampf(ability_left / total, 0.0, 1.0)
