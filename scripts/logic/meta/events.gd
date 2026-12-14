class_name Events
extends RefCounted
## Wochenereignisse rein auf dem Gerät: welches läuft, wie weit der Spieler ist, was abzuholen ist.
## Der Stand liegt in Profile.event: {"week", "id", "progress", "claimed": {Woche: [Stufen]}, "carried": {}}.
## Die Woche beginnt montags zum Tageswechsel (GameClock). Abgeholtes wird je Woche gemerkt:
## auch wer die Uhr zurück und wieder vor stellt, bekommt keine Stufe zweimal.

const UNLOCK := "ereignisse"
## Tag 0 der Zeitrechnung war ein Donnerstag, Tag 4 der erste Montag.
const FIRST_MONDAY := 4


static func week_index(at: int, offset: int = GameClock.utc_offset()) -> int:
	return floori((GameClock.day_index(at, offset) - FIRST_MONDAY) / 7.0)


static func seconds_left(at: int, offset: int = GameClock.utc_offset()) -> int:
	var passed := posmod(GameClock.day_index(at, offset) - FIRST_MONDAY, 7)
	return (6 - passed) * GameClock.DAY + GameClock.seconds_until_next_day(at, offset)


## Wechselt bei Wochenbeginn zum nächsten Ereignis. Erreichte, aber nicht abgeholte Stufen
## des alten werden dabei gutgeschrieben (siehe take_carried).
static func refresh(p: Profile, now: int) -> void:
	var at := GameClock.observe(p, now)
	if not AccountLevel.is_unlocked(p, UNLOCK):
		return
	var week := week_index(at)
	var stored := int(p.event.get("week", -1))
	if stored == week and p.event.get("id") == EventCatalog.id_for_week(week):
		return
	# Nach einer begrenzten Sperre (GameClock.MAX_LOCKOUT) darf die Uhr die Woche nicht zurückholen.
	if stored == week + 1:
		return
	var carried: Dictionary = p.event.get("carried", {})
	_sum(carried, _collect_open(p))
	p.event = {
		"week": week, "id": EventCatalog.id_for_week(week), "progress": 0,
		"claimed": p.event.get("claimed", {}), "carried": carried,
	}


## Was die Anzeige braucht, {} solange Ereignisse gesperrt sind:
## {"id", "name", "story", "rule_text", "color", "count", "progress", "remaining",
##  "tiers": [{"target", "done", "claimed", "reward"}]}
static func current(p: Profile, now: int) -> Dictionary:
	refresh(p, now)
	if not _running(p):
		return {}
	var id := String(p.event["id"])
	var def: Dictionary = EventCatalog.ALL[id]
	var progress := int(p.event["progress"])
	var tiers: Array = []
	var targets: Array = def["targets"]
	for i in targets.size():
		var claimed := _claimed(p).has(i)
		tiers.append({
			"target": int(targets[i]), "done": progress >= int(targets[i]), "claimed": claimed,
			"reward": tier_reward(p, i),
		})
	return {
		"id": id, "name": def["name"], "story": def["story"], "rule_text": def["rule_text"],
		"color": def["color"], "count": def["count"], "progress": progress, "tiers": tiers,
		"remaining": seconds_left(GameClock.effective(p, now)),
	}


## Kampfregel für BattleSim.set_rule, mit "name" und "text" für die Anzeige. {} ohne laufendes Ereignis.
static func battle_rule(p: Profile, now: int) -> Dictionary:
	refresh(p, now)
	if not _running(p):
		return {}
	var def: Dictionary = EventCatalog.ALL[p.event["id"]]
	var rule: Dictionary = (def["rule"] as Dictionary).duplicate()
	rule["name"] = def["name"]
	rule["text"] = def["rule_text"]
	return rule


## Zählt das Ergebnis eines Kampfs fürs laufende Ereignis.
static func record_battle(p: Profile, waves: int, kills: int, now: int) -> void:
	refresh(p, now)
	if not _running(p):
		return
	var amount := waves if EventCatalog.ALL[p.event["id"]]["count"] == "waves" else kills
	p.event["progress"] = int(p.event["progress"]) + maxi(amount, 0)


static func tier_reward(p: Profile, tier: int) -> Dictionary:
	var def: Dictionary = EventCatalog.REWARDS[tier]
	var out: Dictionary = {}
	for key: String in ["gold", "essence", "crystals", "xp"]:
		if def.has(key):
			out[key] = int(def[key])
	out["gold"] = int(out.get("gold", 0)) + int(def.get("gold_per_wave", 0)) * p.best_wave
	return out


## Holt die Belohnung einer Stufe (0 bis 2). {} wenn das Ziel fehlt oder schon abgeholt ist.
static func claim(p: Profile, tier: int, now: int) -> Dictionary:
	var event := current(p, now)
	if event.is_empty() or tier < 0 or tier >= (event["tiers"] as Array).size():
		return {}
	var step: Dictionary = event["tiers"][tier]
	if not step["done"] or step["claimed"]:
		return {}
	_claimed(p).append(tier)
	return Quests.grant(p, step["reward"])


## Wie viele Stufen warten (für die Marke am Banner).
static func claimable_count(p: Profile, now: int) -> int:
	var n := 0
	for step: Dictionary in current(p, now).get("tiers", []):
		if step["done"] and not step["claimed"]:
			n += 1
	return n


## Was beim Wochenwechsel gutgeschrieben wurde, genau einmal. {} wenn nichts war.
static func take_carried(p: Profile) -> Dictionary:
	var carried: Dictionary = p.event.get("carried", {})
	if not carried.is_empty():
		p.event["carried"] = {}
	return carried


## Macht aus einem geladenen Wert einen sauberen Stand; Unbrauchbares wird {}.
static func sanitize(raw: Variant) -> Dictionary:
	if not raw is Dictionary:
		return {}
	var data: Dictionary = raw
	var week: Variant = data.get("week")
	if not (week is int or week is float) or not data.get("id") is String:
		return {}
	var claimed: Dictionary = {}
	if data.get("claimed") is Dictionary:
		for key: Variant in data["claimed"]:
			if not data["claimed"][key] is Array:
				continue
			var tiers: Array = []
			for tier: Variant in data["claimed"][key]:
				if (tier is int or tier is float) and not tiers.has(int(tier)):
					tiers.append(int(tier))
			claimed[str(key)] = tiers
	var progress: Variant = data.get("progress")
	var carried: Dictionary = {}
	if data.get("carried") is Dictionary:
		for key: Variant in data["carried"]:
			if data["carried"][key] is int or data["carried"][key] is float:
				carried[str(key)] = int(data["carried"][key])
	return {
		"week": int(week), "id": data["id"],
		"progress": maxi(int(progress), 0) if progress is int or progress is float else 0,
		"claimed": claimed, "carried": carried,
	}


static func _running(p: Profile) -> bool:
	return AccountLevel.is_unlocked(p, UNLOCK) and EventCatalog.ALL.has(p.event.get("id"))


## Die abgeholten Stufen der Woche im Stand.
static func _claimed(p: Profile) -> Array:
	var all: Dictionary = p.event["claimed"]
	var week := str(int(p.event["week"]))
	if not all.has(week):
		all[week] = []
	return all[week]


## Schreibt alle erreichten, offenen Stufen gut und liefert die Summe.
static func _collect_open(p: Profile) -> Dictionary:
	var total: Dictionary = {}
	if not EventCatalog.ALL.has(p.event.get("id")):
		return total
	var targets: Array = EventCatalog.ALL[p.event["id"]]["targets"]
	for i in targets.size():
		if int(p.event["progress"]) >= int(targets[i]) and not _claimed(p).has(i):
			var reward := tier_reward(p, i)
			_claimed(p).append(i)
			Quests.grant(p, reward)
			_sum(total, reward)
	return total


static func _sum(into: Dictionary, reward: Dictionary) -> void:
	for key: String in reward:
		into[key] = int(into.get(key, 0)) + int(reward[key])
