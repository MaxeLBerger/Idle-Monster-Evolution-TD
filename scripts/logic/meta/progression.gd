class_name Progression
extends RefCounted
## Level, Evolution, Truhe und Beschwörung. Reine Regeln über einem Profile.

const IDLE_CAP_SECONDS := 8 * 3600
const SUMMON_COST := 50
const PITY := 10
const EVOLVE_LEVEL: Array[int] = [10, 25]
const EVOLVE_ESSENCE: Array[int] = [20, 80]
const RARITY_WEIGHT: Array[float] = [70.0, 20.0, 8.0, 2.0]


static func level_cost(level: int) -> int:
	return int(round(40.0 * pow(1.18, level - 1)))


static func level_up(p: Profile, id: String) -> bool:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty() or p.gold < level_cost(int(m["level"])):
		return false
	p.gold -= level_cost(int(m["level"]))
	m["level"] = int(m["level"]) + 1
	return true


static func can_evolve(p: Profile, id: String) -> bool:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty() or int(m["stage"]) >= MonsterCatalog.MAX_STAGE:
		return false
	var i := int(m["stage"]) - 1
	return int(m["level"]) >= EVOLVE_LEVEL[i] and p.essence >= EVOLVE_ESSENCE[i]


static func evolve(p: Profile, id: String) -> bool:
	if not can_evolve(p, id):
		return false
	var m: Dictionary = p.monsters[id]
	p.essence -= EVOLVE_ESSENCE[int(m["stage"]) - 1]
	m["stage"] = int(m["stage"]) + 1
	return true


static func idle_reward(p: Profile, now: int) -> Dictionary:
	if p.last_collect <= 0:
		return {"seconds": 0, "gold": 0, "essence": 0}
	var seconds := clampi(now - p.last_collect, 0, IDLE_CAP_SECONDS)
	var hours := seconds / 3600.0
	return {"seconds": seconds, "gold": int(hours * (120 + p.best_wave * 30)), "essence": int(hours * (2 + p.best_wave * 0.5))}


static func collect_idle(p: Profile, now: int) -> Dictionary:
	var reward := idle_reward(p, now)
	p.gold += int(reward["gold"])
	p.essence += int(reward["essence"])
	p.last_collect = now
	return reward


## Liefert {"id", "new", "shards"} oder {} bei zu wenig Kristallen.
static func summon(p: Profile, rng: RandomNumberGenerator) -> Dictionary:
	if p.crystals < SUMMON_COST:
		return {}
	p.crystals -= SUMMON_COST
	p.summons_since_rare += 1
	var min_rarity := 1 if p.summons_since_rare >= PITY else 0
	var total := 0.0
	for id: String in MonsterCatalog.ALL:
		total += _weight(id, min_rarity)
	var roll := rng.randf() * total
	var picked := ""
	for id: String in MonsterCatalog.ALL:
		if _weight(id, min_rarity) <= 0.0:
			continue
		picked = id
		roll -= _weight(id, min_rarity)
		if roll <= 0.0:
			break
	if int(MonsterCatalog.ALL[picked]["rarity"]) > 0:
		p.summons_since_rare = 0
	if p.monsters.has(picked):
		p.monsters[picked]["shards"] = int(p.monsters[picked]["shards"]) + 10
		p.essence += 5
		return {"id": picked, "new": false, "shards": 10}
	p.monsters[picked] = {"level": 1, "stage": 1, "shards": 0}
	if p.team.size() < Profile.TEAM_SIZE:
		p.team.append(picked)
	return {"id": picked, "new": true, "shards": 0}


static func _weight(id: String, min_rarity: int) -> float:
	var rarity := int(MonsterCatalog.ALL[id]["rarity"])
	return RARITY_WEIGHT[rarity] if rarity >= min_rarity else 0.0


static func apply_battle(p: Profile, waves_cleared: int, gold: int) -> Dictionary:
	var essence := waves_cleared
	var crystals := maxi(waves_cleared - p.best_wave, 0) * 10
	p.gold += gold
	p.essence += essence
	p.crystals += crystals
	p.best_wave = maxi(p.best_wave, waves_cleared)
	return {"gold": gold, "essence": essence, "crystals": crystals}
