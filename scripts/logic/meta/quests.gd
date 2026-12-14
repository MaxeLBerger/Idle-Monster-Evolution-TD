class_name Quests
extends RefCounted
## Tagesaufgaben (drei je Tag plus Bonus) und fortlaufende Aufgaben mit steigenden Zielen.
## Fortschritt kommt aus Profile.stats; Tagesaufgaben merken sich den Stand bei Tagesbeginn.

const DAILY_COUNT := 3
const DAILY_CRYSTALS := 30
const DAILY_XP := 40
const BONUS_CRYSTALS := 40

const DAILY_POOL: Dictionary = {
	"d_wellen": {"text": "Wehre %d Wellen ab", "stat": "waves", "target": 20},
	"d_kaempfe": {"text": "Bestehe %d Kämpfe", "stat": "battles", "target": 2},
	"d_staerken": {"text": "Ziehe Monster %d Level höher", "stat": "level_ups", "target": 5},
	"d_nebel": {"text": "Vertreibe %d Nebelwesen", "stat": "kills", "target": 150},
	"d_truhe": {"text": "Leere die Schatztruhe", "stat": "chests", "target": 1},
	"d_rufen": {"text": "Beschwöre ein Monster", "stat": "summons", "target": 1, "unlock": "beschwoeren"},
	"d_boss": {"text": "Besiege einen Nebelfürsten", "stat": "bosses", "target": 1, "min_wave": 10},
}

const ONGOING: Dictionary = {
	"o_wellen": {"text": "Wehre insgesamt %d Wellen ab", "stat": "waves", "step": 30, "crystals": 20},
	"o_nebel": {"text": "Vertreibe insgesamt %d Nebelwesen", "stat": "kills", "step": 600, "crystals": 20},
	"o_staerken": {"text": "Steigere Level insgesamt %d Mal", "stat": "level_ups", "step": 25, "crystals": 20},
	"o_rufen": {"text": "Beschwöre insgesamt %d Mal", "stat": "summons", "step": 10, "crystals": 30},
	"o_wandel": {"text": "Verwandle insgesamt %d Mal", "stat": "evolutions", "step": 2, "crystals": 40},
}


## Würfelt bei Tagesbeginn neue Aufgaben. Zurückgestellte Uhren bringen keinen neuen Tag.
static func refresh(p: Profile, now: int) -> void:
	var at := GameClock.observe(p, now)
	var today := GameClock.day_index(at)
	var stored := int(p.daily.get("day", -1))
	if stored == today:
		return
	@warning_ignore("integer_division")
	var lockout_days := GameClock.MAX_LOCKOUT / GameClock.DAY
	if stored > today and stored - today <= lockout_days + 1:
		return
	var eligible: Array[String] = []
	for id: String in DAILY_POOL:
		var def: Dictionary = DAILY_POOL[id]
		if AccountLevel.is_unlocked(p, def.get("unlock", "")) and p.best_wave >= int(def.get("min_wave", 0)):
			eligible.append(id)
	# Am Tag festgemachter Zufall: Neustarten würfelt nicht neu.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("quelltal-%d" % today)
	var ids: Array = []
	while ids.size() < DAILY_COUNT and not eligible.is_empty():
		ids.append(eligible.pop_at(rng.randi_range(0, eligible.size() - 1)))
	var base: Dictionary = {}
	for id: String in ids:
		base[id] = p.stat(DAILY_POOL[id]["stat"])
	p.daily = {"day": today, "ids": ids, "base": base, "claimed": [], "bonus": false}


## {"quests": [{"id","text","progress","target","done","claimed","reward"}],
##  "bonus": {"done","claimed","reward"}, "resets_in": Sekunden}
static func daily(p: Profile, now: int) -> Dictionary:
	refresh(p, now)
	var list: Array = []
	var finished := 0
	for id: String in _daily_ids(p):
		var def: Dictionary = DAILY_POOL[id]
		var target: int = def["target"]
		var progress := clampi(p.stat(def["stat"]) - int((p.daily.get("base", {}) as Dictionary).get(id, 0)), 0, target)
		var claimed := _claimed(p).has(id)
		if progress >= target or claimed:
			finished += 1
		var text := Sprache.t(def["text"])
		list.append({
			"id": id, "text": text % target if text.contains("%d") else text,
			"progress": target if claimed else progress, "target": target,
			"done": progress >= target, "claimed": claimed, "reward": _daily_reward(p),
		})
	return {
		"quests": list,
		"bonus": {"done": not list.is_empty() and finished == list.size(), "claimed": p.daily.get("bonus") == true,
			"reward": {"crystals": BONUS_CRYSTALS}},
		"resets_in": GameClock.seconds_until_next_day(GameClock.effective(p, now)),
	}


## Liefert die Belohnung oder {}, wenn nichts abzuholen ist.
static func claim_daily(p: Profile, id: String, now: int) -> Dictionary:
	for q: Dictionary in daily(p, now)["quests"]:
		if q["id"] == id and q["done"] and not q["claimed"]:
			_claimed(p).append(id)
			return grant(p, q["reward"])
	return {}


static func claim_bonus(p: Profile, now: int) -> Dictionary:
	var bonus: Dictionary = daily(p, now)["bonus"]
	if not bonus["done"] or bonus["claimed"]:
		return {}
	p.daily["bonus"] = true
	return grant(p, bonus["reward"])


## [{"id","text","progress","target","done","tier","reward"}]
static func ongoing(p: Profile) -> Array:
	var out: Array = []
	for id: String in ONGOING:
		var def: Dictionary = ONGOING[id]
		var tier := int(p.quest_tiers.get(id, 0))
		var target := int(def["step"]) * (tier + 1)
		var have := p.stat(def["stat"])
		out.append({
			"id": id, "text": Sprache.t(def["text"]) % target, "progress": mini(have, target), "target": target,
			"done": have >= target, "tier": tier,
			"reward": {"crystals": def["crystals"], "gold": 150 * (tier + 1), "xp": 20},
		})
	return out


static func claim_ongoing(p: Profile, id: String) -> Dictionary:
	for q: Dictionary in ongoing(p):
		if q["id"] == id and q["done"]:
			p.quest_tiers[id] = int(q["tier"]) + 1
			return grant(p, q["reward"])
	return {}


## Wie viele Belohnungen warten (für ein Abzeichen am Knopf).
static func claimable_count(p: Profile, now: int) -> int:
	var today := daily(p, now)
	var n := 1 if today["bonus"]["done"] and not today["bonus"]["claimed"] else 0
	for q: Dictionary in today["quests"]:
		if q["done"] and not q["claimed"]:
			n += 1
	for q: Dictionary in ongoing(p):
		if q["done"]:
			n += 1
	return n


## Schreibt eine Belohnung gut und ergänzt, was dabei freigeschaltet wurde.
static func grant(p: Profile, reward: Dictionary) -> Dictionary:
	p.gold += int(reward.get("gold", 0))
	p.essence += int(reward.get("essence", 0))
	p.crystals += int(reward.get("crystals", 0))
	var out := reward.duplicate()
	var rank := AccountLevel.add_xp(p, int(reward.get("xp", 0)))
	out["levels"] = rank["levels"]
	out["unlocked"] = rank["unlocked"]
	return out


static func _daily_reward(p: Profile) -> Dictionary:
	return {"crystals": DAILY_CRYSTALS, "gold": 100 + 25 * p.best_wave, "xp": DAILY_XP}


static func _daily_ids(p: Profile) -> Array:
	var ids: Variant = p.daily.get("ids")
	return (ids as Array).filter(func(id: Variant) -> bool: return DAILY_POOL.has(id)) if ids is Array else []


static func _claimed(p: Profile) -> Array:
	if not p.daily.get("claimed") is Array:
		p.daily["claimed"] = []
	return p.daily["claimed"]
