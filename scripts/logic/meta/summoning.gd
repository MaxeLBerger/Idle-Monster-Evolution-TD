class_name Summoning
extends RefCounted
## Beschwören mit erspielten Kristallen, offenen Quoten und Garantie (Pity).

const TEN_COST := 450
const PITY_LEGENDARY := 60
const LEGENDARY := 3
const DUPLICATE_SHARDS := 10
const DUPLICATE_ESSENCE := 5
## Faktor für das gewählte Wunschmonster innerhalb seiner eigenen Seltenheitsstufe.
const FOCUS_FACTOR := 2.5
const RARITY_NAMES: Array[String] = ["Gewöhnlich", "Selten", "Episch", "Legendär"]


## Wählt ein Wunschmonster für die Quelle (gleiche ID oder "" hebt die Wahl wieder auf).
static func set_focus(p: Profile, id: String) -> bool:
	if id.is_empty() or id == p.summon_focus:
		p.summon_focus = ""
		return true
	if not MonsterCatalog.ALL.has(id):
		return false
	p.summon_focus = id
	return true


## Gewicht je Monster unter Beachtung von Seltenheitsquote, Beschwörkreis, Wunschruf und Mindestseltenheit.
## Die Gesamtgewichte aus Progression.RARITY_WEIGHT gelten je Seltenheitsstufe, sodass neue Monster
## die Stufenquoten nicht verzerren.
static func weights(p: Profile, min_rarity: int = 0) -> Dictionary:
	var tier_ids: Array = [[], [], [], []]
	for id: String in MonsterCatalog.ALL:
		var rarity := int(MonsterCatalog.ALL[id]["rarity"])
		if rarity >= min_rarity:
			(tier_ids[rarity] as Array).append(id)
	var out: Dictionary = {}
	for rarity in tier_ids.size():
		var ids: Array = tier_ids[rarity]
		if ids.is_empty():
			continue
		var tier_weight := Progression.RARITY_WEIGHT[rarity] * (Buildings.rare_factor(p) if rarity > 0 else 1.0)
		var has_focus := not p.summon_focus.is_empty() and ids.has(p.summon_focus) and ids.size() > 1
		var denom := (float(ids.size() - 1) + FOCUS_FACTOR) if has_focus else float(ids.size())
		for id: String in ids:
			var share := FOCUS_FACTOR if has_focus and id == p.summon_focus else 1.0
			out[id] = tier_weight * share / denom
	if out.is_empty() and min_rarity > 0:
		return weights(p, 0)
	return out


## Chancen je Monster: [{"id", "rarity", "chance"}], Summe 1.
static func odds(p: Profile, min_rarity: int = 0) -> Array:
	var w := weights(p, min_rarity)
	var total := 0.0
	for id: String in w:
		total += float(w[id])
	var out: Array = []
	for id: String in w:
		out.append({"id": id, "rarity": int(MonsterCatalog.ALL[id]["rarity"]), "chance": float(w[id]) / total})
	return out


## Chance je Seltenheit (Index 0-3) für die nächste Beschwörung ohne Garantie.
static func rarity_odds(p: Profile) -> Array[float]:
	var out: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for entry: Dictionary in odds(p):
		out[int(entry["rarity"])] += float(entry["chance"])
	return out


## {"rare_in": n, "legendary_in": m}: spätestens die n-te Beschwörung ist mindestens selten.
static func pity(p: Profile) -> Dictionary:
	return {
		"rare_in": maxi(Progression.PITY - p.summons_since_rare, 1),
		"legendary_in": maxi(PITY_LEGENDARY - p.summons_since_legendary, 1),
	}


## {"id", "new", "shards", "essence", "rarity", "guaranteed": bool, "unlocked": Array}
## oder {} bei zu wenig Kristallen.
static func summon(p: Profile, rng: RandomNumberGenerator) -> Dictionary:
	if p.crystals < Progression.SUMMON_COST:
		return {}
	p.crystals -= Progression.SUMMON_COST
	return _pull(p, rng)


static func can_summon_ten(p: Profile) -> bool:
	return AccountLevel.is_unlocked(p, "zehnfach") and p.crystals >= TEN_COST


## Zehn Ergebnisse auf einmal, leer wenn gesperrt oder zu teuer.
static func summon_ten(p: Profile, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	if not can_summon_ten(p):
		return out
	p.crystals -= TEN_COST
	for i in 10:
		out.append(_pull(p, rng))
	return out


static func _pull(p: Profile, rng: RandomNumberGenerator) -> Dictionary:
	p.summons_since_rare += 1
	p.summons_since_legendary += 1
	var min_rarity := 0
	if p.summons_since_legendary >= PITY_LEGENDARY:
		min_rarity = LEGENDARY
	elif p.summons_since_rare >= Progression.PITY:
		min_rarity = 1
	var picked := _roll(weights(p, min_rarity), rng)
	var rarity := int(MonsterCatalog.ALL[picked]["rarity"])
	if rarity > 0:
		p.summons_since_rare = 0
	if rarity >= LEGENDARY:
		p.summons_since_legendary = 0
	var result := {"id": picked, "new": not p.monsters.has(picked), "shards": 0, "essence": 0,
		"rarity": rarity, "guaranteed": min_rarity > 0}
	if result["new"]:
		p.monsters[picked] = {"level": 1, "stage": 1, "shards": 0}
		if p.team.size() < AccountLevel.team_size(p):
			p.team.append(picked)
	else:
		result["shards"] = DUPLICATE_SHARDS + Buildings.shard_bonus(p)
		result["essence"] = DUPLICATE_ESSENCE
		p.monsters[picked]["shards"] = int(p.monsters[picked]["shards"]) + int(result["shards"])
		p.essence += DUPLICATE_ESSENCE
	p.count("summons")
	TutorialGuide.notify(p, "summon")
	result["unlocked"] = AccountLevel.add_xp(p, AccountLevel.XP_PER_SUMMON)["unlocked"]
	return result


static func _roll(w: Dictionary, rng: RandomNumberGenerator) -> String:
	var total := 0.0
	for id: String in w:
		total += float(w[id])
	var roll := rng.randf() * total
	var picked := ""
	for id: String in w:
		picked = id
		roll -= float(w[id])
		if roll <= 0.0:
			break
	return picked
