class_name Progression
extends RefCounted
## Level, Verwandlung, Team, Truhe, Beschwörung und Heimkehr. Reine Regeln über einem Profile.

const IDLE_CAP_SECONDS := 8 * 3600
const SUMMON_COST := 50
const PITY := 10
const MAX_LEVEL := 60
const EVOLVE_LEVEL: Array[int] = [10, 30]
const EVOLVE_ESSENCE: Array[int] = [30, 200]
## Essenz für Stufe 2, je nach Zahl der schon verwandelten Monster (danach bleibt der letzte Wert).
const EVOLVE_ESSENCE_LADDER: Array[int] = [30, 60, 120, 200]
const EVOLVE_SHARDS: Array[int] = [10, 100]
const RARITY_WEIGHT: Array[float] = [70.0, 20.0, 8.0, 2.0]
const CRYSTALS_PER_NEW_WAVE := 10
const ESSENCE_PER_BOSS := 3
## So viele geschaffte Wellen bringen einen Splitter fürs Team.
const WAVES_PER_SHARD := 4
## Ab so vielen Leben Schaden gilt ein Gegner als Boss.
const BOSS_LIVES := 10


## Mit Profil zählt der Rabatt der Brutstätte mit.
static func level_cost(level: int, p: Profile = null) -> int:
	var cost := 40.0 * pow(1.2, level - 1)
	if p != null:
		cost *= Buildings.level_cost_factor(p)
	return int(round(cost))


static func can_level_up(p: Profile, id: String) -> bool:
	var m: Dictionary = p.monsters.get(id, {})
	return not m.is_empty() and int(m["level"]) < MAX_LEVEL and p.gold >= level_cost(int(m["level"]), p)


static func level_up(p: Profile, id: String) -> bool:
	if not can_level_up(p, id):
		return false
	var m: Dictionary = p.monsters[id]
	p.gold -= level_cost(int(m["level"]), p)
	m["level"] = int(m["level"]) + 1
	p.count("level_ups")
	TutorialGuide.notify(p, "level_up")
	return true


## Essenzpreis der Verwandlung aus Stufe `stage`. Nicht EVOLVE_ESSENCE direkt anzeigen.
static func evolve_essence(p: Profile, stage: int) -> int:
	if stage != 1:
		return EVOLVE_ESSENCE[stage - 1]
	var evolved := 0
	for id: String in p.monsters:
		if int(p.monsters[id]["stage"]) > 1:
			evolved += 1
	return EVOLVE_ESSENCE_LADDER[mini(evolved, EVOLVE_ESSENCE_LADDER.size() - 1)]


## Was die nächste Verwandlung verlangt: {"level": {"need", "have"}, "essence", "shards", "ok"}.
## {} für unbekannte oder voll entwickelte Monster.
static func evolve_requirements(p: Profile, id: String) -> Dictionary:
	var m: Dictionary = p.monsters.get(id, {})
	if m.is_empty() or int(m["stage"]) >= MonsterCatalog.MAX_STAGE:
		return {}
	var i := int(m["stage"]) - 1
	var essence := evolve_essence(p, int(m["stage"]))
	return {
		"level": {"need": EVOLVE_LEVEL[i], "have": int(m["level"])},
		"essence": {"need": essence, "have": p.essence},
		"shards": {"need": EVOLVE_SHARDS[i], "have": int(m["shards"])},
		"ok": int(m["level"]) >= EVOLVE_LEVEL[i] and p.essence >= essence and int(m["shards"]) >= EVOLVE_SHARDS[i],
	}


## Für die Sammlung und die Kaufentscheidung bei gleich teuren Leveln.
static func level_opens_evolution(p: Profile, id: String) -> bool:
	var req := evolve_requirements(p, id)
	return not req.is_empty() and req.level.have + 1 == req.level.need \
			and req.essence.have >= req.essence.need and req.shards.have >= req.shards.need


static func can_evolve(p: Profile, id: String) -> bool:
	return bool(evolve_requirements(p, id).get("ok", false))


static func evolve(p: Profile, id: String) -> bool:
	if not can_evolve(p, id):
		return false
	var m: Dictionary = p.monsters[id]
	var i := int(m["stage"]) - 1
	p.essence -= evolve_essence(p, int(m["stage"]))
	m["shards"] = int(m["shards"]) - EVOLVE_SHARDS[i]
	m["stage"] = int(m["stage"]) + 1
	p.count("evolutions")
	AccountLevel.add_xp(p, AccountLevel.XP_PER_EVOLVE)
	return true


## Setzt die Aufstellung. Alte Stände dürfen ihre Teamgröße behalten.
static func set_team(p: Profile, ids: Array) -> bool:
	var limit := maxi(AccountLevel.team_size(p), p.team.size())
	if ids.is_empty() or ids.size() > mini(limit, Profile.TEAM_SIZE):
		return false
	var out: Array = []
	for id: Variant in ids:
		if not id is String or not p.monsters.has(id) or out.has(id):
			return false
		out.append(id)
	p.team = out
	return true


## Wie n Splitter reihum auf das Team fallen würden: id -> Anzahl.
static func plan_shards(p: Profile, n: int) -> Dictionary:
	var out: Dictionary = {}
	if p.team.is_empty():
		return out
	for i in n:
		var id: String = p.team[(p.stat("shard_turn") + i) % p.team.size()]
		out[id] = int(out.get(id, 0)) + 1
	return out


static func give_shards(p: Profile, n: int) -> Dictionary:
	var plan := plan_shards(p, n)
	for id: String in plan:
		p.monsters[id]["shards"] = int(p.monsters[id]["shards"]) + int(plan[id])
	if not plan.is_empty():
		p.count("shard_turn", n)
	return plan


static func idle_reward(p: Profile, now: int) -> Dictionary:
	return IdleChest.preview(p, now)


static func collect_idle(p: Profile, now: int) -> Dictionary:
	return IdleChest.collect(p, now)


## Liefert das Ergebnis von Summoning.summon oder {} bei zu wenig Kristallen.
static func summon(p: Profile, rng: RandomNumberGenerator) -> Dictionary:
	return Summoning.summon(p, rng)


## Heimkehr aus dem Kampf. `extra` darf "kills", "bosses" und "now" enthalten;
## fehlen Zähler, werden sie aus den geschafften Wellen abgeleitet.
static func apply_battle(p: Profile, waves_cleared: int, gold: int, extra: Dictionary = {}) -> Dictionary:
	var at := GameClock.observe(p, int(extra.get("now", GameClock.now())))
	Quests.refresh(p, at)
	Events.refresh(p, at)
	var waves := maxi(waves_cleared, 0)
	var enemies := _wave_enemies(waves)
	var kills := maxi(int(extra.get("kills", enemies["kills"])), 0)
	var bosses := maxi(int(extra.get("bosses", enemies["bosses"])), 0)
	var new_waves := maxi(waves - p.best_wave, 0)
	var essence := Research.battle_essence(p, waves + bosses * ESSENCE_PER_BOSS)
	var earned := Research.battle_gold(p, gold)
	var crystals := new_waves * CRYSTALS_PER_NEW_WAVE
	p.gold += earned
	p.essence += essence
	p.crystals += crystals
	p.best_wave = maxi(p.best_wave, waves)
	@warning_ignore("integer_division")
	var found := waves / WAVES_PER_SHARD
	# Splitterkunde zählt nur, wenn der Kampf überhaupt Splitter gebracht hat.
	var shards := give_shards(p, found + Research.battle_shards(p) if found > 0 else 0)
	if waves > 0:
		p.count("battles")
		p.count("waves", waves)
		# Der Kampf ist vorbei: offene Kampfschritte sollen das Lager nicht aufhalten.
		TutorialGuide.notify(p, "wave_cleared")
		TutorialGuide.notify(p, "monster_upgraded")
		TutorialGuide.notify(p, "battle_ended")
	p.count("kills", kills)
	p.count("bosses", bosses)
	Events.record_battle(p, waves, kills, at)
	var campaign: Dictionary = {}
	var map_id := String(extra.get("map_id", ""))
	if not map_id.is_empty():
		var lives := int(extra.get("lives", BattleSim.START_LIVES))
		var moonlight := bool(extra.get("moonlight", false))
		var seen: Array = extra.get("seen_enemies", [])
		campaign = CampaignProgress.record_battle(p, map_id, waves, lives, moonlight, seen)
	var rank := AccountLevel.add_xp(p, waves * AccountLevel.XP_PER_WAVE + new_waves * AccountLevel.XP_PER_NEW_BEST)
	return {
		"gold": earned + int(campaign.get("bonus_gold", 0)),
		"essence": essence + int(campaign.get("bonus_essence", 0)),
		"crystals": crystals + int(rank["crystals"]) + int(campaign.get("bonus_crystals", 0)),
		"shards": shards, "kills": kills, "bosses": bosses, "new_best": new_waves > 0,
		"xp": rank["xp"], "level": rank["level"], "levels": rank["levels"], "unlocked": rank["unlocked"],
		"campaign": campaign,
	}


static func _wave_enemies(waves: int) -> Dictionary:
	var kills := 0
	var bosses := 0
	for wave in range(1, waves + 1):
		for g: Array in WaveCatalog.groups(wave):
			kills += int(g[1])
			if int((EnemyCatalog.ALL.get(g[0], {}) as Dictionary).get("lives", 1)) >= BOSS_LIVES:
				bosses += int(g[1])
	return {"kills": kills, "bosses": bosses}
