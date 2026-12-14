class_name TalSession
extends RefCounted
## Gedächtnis zwischen Lager und Kampfanzeige: main.gd baut den Hud je Kampf neu und meldet dem Lager
## bei der Heimkehr nur einen Text. Damit das Ergebnis Zahlen zeigen kann, merkt sich der Hud hier
## den Kampf und den Stand beim Aufbruch.

static var profile: Profile
static var sim: BattleSim
static var before: Dictionary = {}


static func begin(p_sim: BattleSim) -> void:
	sim = p_sim
	before = TalInfo.snapshot(profile) if profile != null else {}


## Ergebnis des letzten Kampfs (einmalig), sonst leer.
static func take_result() -> Dictionary:
	if sim == null or profile == null or before.is_empty():
		sim = null
		return {}
	var result := TalInfo.battle_result(before, profile, sim)
	sim = null
	before = {}
	return result
