class_name CampaignProgress
extends RefCounted
## Regeln für die 5-Akte-Kampagne: Sterne, Freischaltungen, Akt-Truhen, Relikte und Chronik.


static func stars_for(p: Profile, map_id: String) -> int:
	return clampi(int(p.map_stars.get(map_id, 0)), 0, CampaignCatalog.MAX_STARS_PER_MAP)


static func total_stars(p: Profile) -> int:
	var sum := 0
	for id: String in MapData.ids():
		sum += stars_for(p, id)
	return sum


static func act_stars(p: Profile, act_id: int) -> int:
	var act := CampaignCatalog.act_info(act_id)
	var sum := 0
	for id: String in act["maps"]:
		sum += stars_for(p, id)
	return sum


static func idle_star_bonus(p: Profile) -> float:
	return total_stars(p) * CampaignCatalog.IDLE_BONUS_PER_STAR


static func map_best_wave(p: Profile, map_id: String) -> int:
	return maxi(int(p.map_best_wave.get(map_id, 0)), 0)


static func has_moonlight(p: Profile, map_id: String) -> bool:
	return bool(p.map_moonlight.get(map_id, false))


## Eine Karte ist offen, wenn sie die Startkarte ist, die Vorgängerkarte geschafft wurde
## oder der alte Bestwellen-Schwellenwert erreicht ist (Rückwärtskompatibilität).
static func is_unlocked(p: Profile, map_id: String) -> bool:
	if not MapData.MAPS.has(map_id):
		return false
	if map_id == MapData.DEFAULT_ID or stars_for(p, map_id) > 0:
		return true
	var prev := CampaignCatalog.prev_map(map_id)
	if not prev.is_empty() and stars_for(p, prev) > 0:
		return true
	return MapData.is_unlocked(map_id, p.best_wave)


static func highest_unlocked_act(p: Profile) -> int:
	var best := 1
	for id: String in MapData.ids():
		if is_unlocked(p, id):
			best = maxi(best, int(MapData.MAPS[id]["act"]))
	return best


static func recommended_map(p: Profile) -> String:
	var last_open := MapData.DEFAULT_ID
	for id: String in MapData.ids():
		if is_unlocked(p, id):
			last_open = id
			if stars_for(p, id) == 0:
				return id
	return last_open


static func stars_for_lives(lives: int, max_lives: int = BattleSim.START_LIVES) -> int:
	if lives <= 0:
		return 0
	if lives >= max_lives:
		return 3
	if lives >= CampaignCatalog.STAR_TWO_LIVES:
		return 2
	return 1


## Verbucht den Kampagnen-Fortschritt am Ende eines Kampfes.
## Liefert {"stars_earned", "new_stars", "first_clear", "new_monster", "new_relic", "moonlight_clear", "unlocked_maps"}.
static func record_battle(p: Profile, map_id: String, waves_cleared: int, lives: int, moonlight: bool = false, seen: Array = []) -> Dictionary:
	var out: Dictionary = {
		"stars_earned": 0, "new_stars": 0, "first_clear": false,
		"new_monster": "", "new_relic": "", "moonlight_clear": false,
		"unlocked_maps": [], "bonus_gold": 0, "bonus_essence": 0, "bonus_crystals": 0,
	}
	for eid: Variant in seen:
		var s := String(eid)
		if EnemyCatalog.ALL.has(s) and not p.seen_enemies.has(s):
			p.seen_enemies.append(s)
	if not MapData.MAPS.has(map_id):
		return out
	if waves_cleared > map_best_wave(p, map_id):
		p.map_best_wave[map_id] = waves_cleared
	var target_waves := int(MapData.MAPS[map_id]["waves"])
	if waves_cleared < target_waves or lives <= 0:
		return out
	var before_open: Dictionary = {}
	for id: String in MapData.ids():
		before_open[id] = is_unlocked(p, id)
	var prev_stars := stars_for(p, map_id)
	var earned := stars_for_lives(lives)
	out["stars_earned"] = earned
	if earned > prev_stars:
		p.map_stars[map_id] = earned
		out["new_stars"] = earned - prev_stars
	if prev_stars == 0:
		out["first_clear"] = true
		var fc: Dictionary = CampaignCatalog.stage_info(map_id).get("first_clear", {})
		var bg := int(fc.get("gold", 0))
		var be := int(fc.get("essence", 0))
		var bc := int(fc.get("crystals", 0))
		p.gold += bg
		p.essence += be
		p.crystals += bc
		out["bonus_gold"] = bg
		out["bonus_essence"] = be
		out["bonus_crystals"] = bc
		var reward_monster := String(fc.get("monster", ""))
		if not reward_monster.is_empty() and MonsterCatalog.ALL.has(reward_monster):
			out["new_monster"] = grant_monster(p, reward_monster)
	if moonlight and not has_moonlight(p, map_id):
		p.map_moonlight[map_id] = true
		out["moonlight_clear"] = true
		p.crystals += 60
		out["bonus_crystals"] = int(out["bonus_crystals"]) + 60
	for id: String in MapData.ids():
		if not bool(before_open.get(id, false)) and is_unlocked(p, id):
			(out["unlocked_maps"] as Array).append(id)
	return out


## Schenkt ein Monster (oder 25 Splitter, falls es schon im Besitz ist). Liefert die ID.
static func grant_monster(p: Profile, monster_id: String) -> String:
	if not MonsterCatalog.ALL.has(monster_id):
		return ""
	if not p.monsters.has(monster_id):
		p.monsters[monster_id] = {"level": 1, "stage": 1, "shards": 0}
		if p.team.size() < AccountLevel.team_size(p):
			p.team.append(monster_id)
	else:
		p.monsters[monster_id]["shards"] = int(p.monsters[monster_id]["shards"]) + 25
	return monster_id


static func grant_relic(p: Profile, relic_id: String) -> bool:
	if not RelicCatalog.ALL.has(relic_id) or p.relics.has(relic_id):
		return false
	p.relics.append(relic_id)
	if p.active_relic.is_empty():
		p.active_relic = relic_id
	return true


static func set_active_relic(p: Profile, relic_id: String) -> bool:
	if relic_id.is_empty():
		p.active_relic = ""
		return true
	if not p.relics.has(relic_id):
		return false
	p.active_relic = relic_id
	return true


static func _chest_key(act_id: int, tier: int) -> String:
	return "%d_%d" % [act_id, tier]


static func is_chest_claimed(p: Profile, act_id: int, tier: int) -> bool:
	return bool(p.act_chests.get(_chest_key(act_id, tier), false))


static func can_claim_chest(p: Profile, act_id: int, tier: int) -> bool:
	var act := CampaignCatalog.act_info(act_id)
	var chests: Array = act["chests"]
	if tier < 0 or tier >= chests.size() or is_chest_claimed(p, act_id, tier):
		return false
	return act_stars(p, act_id) >= int(chests[tier]["stars"])


static func claimable_chest_count(p: Profile) -> int:
	var count := 0
	for act: Dictionary in CampaignCatalog.ACTS:
		var aid := int(act["id"])
		for i in (act["chests"] as Array).size():
			if can_claim_chest(p, aid, i):
				count += 1
	return count


static func claim_chest(p: Profile, act_id: int, tier: int) -> Dictionary:
	if not can_claim_chest(p, act_id, tier):
		return {}
	var chest: Dictionary = (CampaignCatalog.act_info(act_id)["chests"] as Array)[tier]
	p.act_chests[_chest_key(act_id, tier)] = true
	var gold := int(chest.get("gold", 0))
	var essence := int(chest.get("essence", 0))
	var crystals := int(chest.get("crystals", 0))
	var shards_n := int(chest.get("shards", 0))
	p.gold += gold
	p.essence += essence
	p.crystals += crystals
	var shards := Progression.give_shards(p, shards_n) if shards_n > 0 else {}
	var relic := String(chest.get("relic", ""))
	var got_relic := ""
	if not relic.is_empty() and grant_relic(p, relic):
		got_relic = relic
	var monster := String(chest.get("monster", ""))
	var got_monster := ""
	if not monster.is_empty():
		got_monster = grant_monster(p, monster)
	return {
		"gold": gold, "essence": essence, "crystals": crystals, "shards": shards,
		"relic": got_relic, "monster": got_monster,
	}
