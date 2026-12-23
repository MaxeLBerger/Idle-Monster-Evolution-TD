class_name TutorialGuide
extends RefCounted
## Führung durch die ersten Minuten. Jeder Schritt wartet auf ein Ereignis; gemerkt werden
## Ereignisse in beliebiger Reihenfolge, damit niemand an einem erledigten Schritt hängt.
## "place" sagt, wo der Schritt spielt, "focus" benennt das Bedienelement zum Hervorheben.

const STEPS: Array[Dictionary] = [
	{"id": "willkommen", "event": "weiter", "place": "lager", "focus": "",
		"text": "Nebel kriecht ins Quelltal. Deine Monster helfen dir, die Quelle zu schützen."},
	{"id": "aufbrechen", "event": "battle_started", "place": "lager", "focus": "knopf_kampf",
		"text": "Brich auf in den Kampf!"},
	{"id": "aufstellen", "event": "monster_placed", "place": "kampf", "focus": "monster_leiste",
		"text": "Wähle ein Monster und tippe auf einen Bauplatz am Weg."},
	{"id": "welle", "event": "wave_started", "place": "kampf", "focus": "knopf_welle",
		"text": "Bereit? Rufe die erste Welle."},
	{"id": "abwehren", "event": "wave_cleared", "place": "kampf", "focus": "",
		"text": "Deine Monster kämpfen allein. Besiegte Nebelwesen geben Tau für neue Helfer."},
	{"id": "kraft", "event": "monster_upgraded", "place": "kampf", "focus": "",
		"text": "Tippe ein Monster im Tal an und stärke es mit Tau."},
	# Die Kampfanzeige zeigt diesen Schritt erst, wenn das Kampagnenziel erreicht ist.
	{"id": "heimkehr", "event": "battle_ended", "place": "kampf", "focus": "knopf_lager",
		"text": "Gut gemacht! Kehre ins Lager zurück und nimm deine Beute mit."},
	{"id": "staerken", "event": "level_up", "place": "lager", "focus": "knopf_level",
		"text": "Mit Gold ziehst du deine Monster auf. Steigere ein Level."},
	{"id": "beschwoeren", "event": "summon", "place": "lager", "focus": "knopf_beschwoeren",
		"text": "Im Beschwörkreis warten neue Gefährten."},
	{"id": "aufgaben", "event": "quests_opened", "place": "lager", "focus": "knopf_aufgaben",
		"text": "Jeden Tag gibt es neue Aufgaben mit Belohnungen."},
]


static func is_active(p: Profile) -> bool:
	return p.tutorial.get("done") != true


## Der Schritt, der jetzt dran ist, je nach Ort ("lager" oder "kampf"); {} wenn keiner.
static func current(p: Profile, place: String = "lager") -> Dictionary:
	if not is_active(p):
		return {}
	var seen := _seen(p)
	for step in STEPS:
		if seen.has(step["event"]) or not _possible(p, step["id"]):
			continue
		if step["place"] == place:
			return step
		# Offene Kampfschritte: aus dem Lager zurück in den Kampf führen.
		if place == "lager":
			return STEPS[1]
	return {}


## Meldet ein Ereignis. true, wenn es neu war (dann Anzeige aktualisieren).
static func notify(p: Profile, event: String) -> bool:
	if not is_active(p) or _seen(p).has(event) or not STEPS.any(func(s: Dictionary) -> bool: return s["event"] == event):
		return false
	_seen(p).append(event)
	# Wer schon aufgebrochen ist, braucht die Begrüßung nicht mehr.
	if event == "battle_started" and not _seen(p).has("weiter"):
		_seen(p).append("weiter")
	if STEPS.all(func(s: Dictionary) -> bool: return _seen(p).has(s["event"])):
		p.tutorial["done"] = true
	return true


static func skip(p: Profile) -> void:
	p.tutorial["done"] = true


## Schritte, die gerade nicht gehen (kein Gold, keine Kristalle), werden übersprungen.
static func _possible(p: Profile, id: String) -> bool:
	match id:
		"staerken":
			return p.team.any(func(m: String) -> bool: return Progression.can_level_up(p, m))
		"beschwoeren":
			return AccountLevel.is_unlocked(p, "beschwoeren") and p.crystals >= Progression.SUMMON_COST
		"aufgaben":
			return AccountLevel.is_unlocked(p, "aufgaben")
	return true


static func _seen(p: Profile) -> Array:
	if not p.tutorial.get("seen") is Array:
		p.tutorial["seen"] = []
	return p.tutorial["seen"]
