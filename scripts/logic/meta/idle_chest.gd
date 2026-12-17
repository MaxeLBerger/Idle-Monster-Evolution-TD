class_name IdleChest
extends RefCounted
## Ertrag der Schatztruhe, während niemand spielt, mit nachvollziehbarer Aufschlüsselung.

const GOLD_BASE := 120.0
const GOLD_PER_WAVE := 30.0
const ESSENCE_BASE := 2.0
const ESSENCE_PER_WAVE := 0.5
const SHARDS_PER_HOUR := 0.5
## Erst ab so langer Sammelzeit zählt das Leeren für Aufgaben.
const COUNT_SECONDS := 600


## Ertrag je Stunde: {"gold", "essence"}.
static func rate(p: Profile) -> Dictionary:
	var f := Buildings.idle_factor(p) * (1.0 + CampaignProgress.idle_star_bonus(p))
	return {
		"gold": (GOLD_BASE + GOLD_PER_WAVE * p.best_wave) * f,
		"essence": (ESSENCE_BASE + ESSENCE_PER_WAVE * p.best_wave) * f,
	}


## Was beim Leeren zum Zeitpunkt `now` herauskäme. Ändert nichts.
## {"seconds", "gold", "essence", "shards": id -> n, "cap_seconds", "capped", "full_in",
##  "clock_warning", "rate": {"gold","essence"}, "lines": [{"label","gold","essence"}]}
static func preview(p: Profile, now: int) -> Dictionary:
	var cap := Buildings.idle_cap_seconds(p)
	var seconds := 0
	if p.last_collect > 0:
		seconds = clampi(GameClock.effective(p, now) - p.last_collect, 0, cap)
	var hours := seconds / 3600.0
	var gold := _total(p, "gold", hours * float(rate(p)["gold"]), seconds)
	var essence := _total(p, "essence", hours * float(rate(p)["essence"]), seconds)
	var shards := _total(p, "shards", hours * SHARDS_PER_HOUR, seconds)
	return {
		"seconds": seconds, "gold": gold, "essence": essence, "shards": Progression.plan_shards(p, shards),
		"cap_seconds": cap, "capped": seconds >= cap, "full_in": cap - seconds,
		"clock_warning": GameClock.is_rolled_back(p, now), "rate": rate(p),
		"lines": _lines(p, hours, gold, essence),
	}


static func collect(p: Profile, now: int) -> Dictionary:
	var at := GameClock.observe(p, now)
	Quests.refresh(p, at)
	var reward := preview(p, at)
	reward["clock_warning"] = now < at - GameClock.WARN_SECONDS
	var seconds: int = reward["seconds"]
	if seconds > 0:
		var hours := seconds / 3600.0
		_keep_rest(p, "gold", hours * float(rate(p)["gold"]))
		_keep_rest(p, "essence", hours * float(rate(p)["essence"]))
		var shard_hours := hours * SHARDS_PER_HOUR
		var count := _total(p, "shards", shard_hours, seconds)
		_keep_rest(p, "shards", shard_hours)
		p.gold += int(reward["gold"])
		p.essence += int(reward["essence"])
		Progression.give_shards(p, count)
		if seconds >= COUNT_SECONDS:
			p.count("chests")
			TutorialGuide.notify(p, "chest_collected")
	p.last_collect = at
	return reward


static func _total(p: Profile, key: String, earned: float, seconds: int) -> int:
	if seconds <= 0:
		return 0
	return int(floor(float(p.idle_carry.get(key, 0.0)) + earned))


static func _keep_rest(p: Profile, key: String, earned: float) -> void:
	var sum := float(p.idle_carry.get(key, 0.0)) + earned
	p.idle_carry[key] = sum - floor(sum)


## Die Zeilen ergeben zusammen genau die Summe; Rundungsreste stehen in der letzten.
static func _lines(p: Profile, hours: float, gold: int, essence: int) -> Array:
	var lines: Array = [
		{"label": Sprache.t("Grundertrag"), "gold": int(hours * GOLD_BASE), "essence": int(hours * ESSENCE_BASE)},
		{"label": Sprache.t("Beste Welle %d") % p.best_wave, "gold": int(hours * GOLD_PER_WAVE * p.best_wave),
			"essence": int(hours * ESSENCE_PER_WAVE * p.best_wave)},
	]
	var truhe := Buildings.level(p, "truhe")
	if truhe > 0:
		var share := Buildings.TRUHE_RATE * truhe
		var rate_now := rate(p)
		var base := float(rate_now["gold"]) / Buildings.idle_factor(p)
		var base_essence := float(rate_now["essence"]) / Buildings.idle_factor(p)
		lines.append({"label": Sprache.t("Schatztruhe Stufe %d (+%d %%)") % [truhe, roundi(share * 100)],
			"gold": int(hours * base * share), "essence": int(hours * base_essence * share)})
	var craft := Research.level(p, "sammelkunst")
	if craft > 0:
		lines.append({"label": Sprache.t("Sammelkunst Stufe %d (+%d %%)") % [craft, roundi(Research.idle_bonus(p) * 100)],
			"gold": 0, "essence": 0})
	var stars := CampaignProgress.total_stars(p)
	if stars > 0:
		lines.append({"label": Sprache.t("Kampagnen-Sterne (%d, +%d %%)") % [stars, roundi(CampaignProgress.idle_star_bonus(p) * 100)],
			"gold": 0, "essence": 0})
	var last: Dictionary = lines[lines.size() - 1]
	for key: String in ["gold", "essence"]:
		var rest := gold if key == "gold" else essence
		for i in lines.size() - 1:
			rest -= int(lines[i][key])
		last[key] = rest
	return lines
