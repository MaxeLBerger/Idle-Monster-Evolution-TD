extends RefCounted
## Ein Spieler mit echtem Kampf und echten Meta-Regeln: kämpfen, Truhe leeren, Belohnungen abholen,
## beschwören, aufziehen, bauen, verwandeln. Die Uhr ist gerechnet, nicht gemessen.

const Strategy := preload("res://tools/balance/strategy.gd")

const START := 20_800 * 86400 + 9 * 3600
## Gespielt wird mit doppeltem Tempo, dazu kommen Lager und Aufstellen.
const SPEED := 2
const MENU_SECONDS := 45
const WAVE_CAP := 60

var p := Profile.new()
var rng := RandomNumberGenerator.new()
var style: int = Strategy.Style.SENSIBLE
var time: int = START
var active: int = 0
var battles: int = 0
var last_waves: int = 0
var last_gold: int = 0
var last_seconds: int = 0
## Meilenstein -> Spielminute
var firsts: Dictionary = {}
## Wer im letzten Kampf durchgekommen ist: Gegner-ID -> Anzahl
var last_leaks: Dictionary = {}
## Was nach dem letzten Kampf passiert ist, für den Bericht.
var news: PackedStringArray = []


func _init(p_style: int = Strategy.Style.SENSIBLE, seed_value: int = 2026) -> void:
	style = p_style
	rng.seed = seed_value
	p.last_collect = time
	Quests.refresh(p, time)


func minutes() -> int:
	return int(active / 60.0)


func battle() -> void:
	news = []
	var sim := BattleSim.new(MapData.new(), p.battle_team(), Buildings.damage_factor(p))
	sim.modifier_seed = rng.randi()
	Research.prepare(p, sim)
	var leaks: Dictionary = {}
	sim.enemy_leaked.connect(func(e: EnemyUnit) -> void: leaks[e.id] = int(leaks.get(e.id, 0)) + 1)
	var r := Strategy.play(sim, style, WAVE_CAP)
	battles += 1
	last_leaks = leaks
	last_waves = r["cleared"]
	last_gold = r["gold"]
	last_seconds = int(int(r["seconds"]) / float(SPEED)) + MENU_SECONDS
	time += last_seconds
	active += last_seconds
	Progression.apply_battle(p, last_waves, last_gold, {"kills": int(r["kills"]), "now": time})
	Progression.collect_idle(p, time)
	spend()


## Zwischendurch ins Lager: Truhe leeren und ausgeben.
func visit() -> void:
	Progression.collect_idle(p, time)
	spend()


func spend() -> void:
	_claim()
	_summon()
	_arrange()
	_evolve()
	while _buy():
		pass
	_evolve()


func stages(at_least: int) -> int:
	return p.monsters.values().filter(func(m: Dictionary) -> bool: return int(m["stage"]) >= at_least).size()


func team_text() -> String:
	var out: PackedStringArray = []
	for id: String in p.team:
		var m: Dictionary = p.monsters[id]
		out.append("%s %d/%d" % [id.substr(0, 4), m["stage"], m["level"]])
	return " ".join(out)


func _first(key: String, text: String) -> void:
	if not firsts.has(key):
		firsts[key] = minutes()
		news.append(text)


func _claim() -> void:
	for q: Dictionary in Quests.daily(p, time)["quests"]:
		Quests.claim_daily(p, q["id"], time)
	Quests.claim_bonus(p, time)
	for id: String in Quests.ONGOING:
		while not Quests.claim_ongoing(p, id).is_empty():
			pass
	for id: String in Achievements.ALL:
		while not Achievements.claim(p, id).is_empty():
			pass


func _summon() -> void:
	if not AccountLevel.is_unlocked(p, "beschwoeren"):
		return
	var results: Array = []
	while Summoning.can_summon_ten(p):
		results.append_array(Summoning.summon_ten(p, rng))
	# Am Anfang wird sofort beschworen, später auf das Zehnfache gespart.
	while p.crystals >= Progression.SUMMON_COST and (p.stat("summons") < 10 or not AccountLevel.is_unlocked(p, "zehnfach")):
		results.append(Progression.summon(p, rng))
	for result: Dictionary in results:
		_first("summon", "erstes Beschwören")
		if result["new"]:
			_first("monster", "erstes neues Monster")
			news.append("neu: " + str(result["id"]))


## Die stärksten Monster spielen.
func _arrange() -> void:
	var ids: Array = p.monsters.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return _value(a) > _value(b))
	Progression.set_team(p, ids.slice(0, AccountLevel.team_size(p)))


func _value(id: String) -> float:
	var m: Dictionary = p.monsters[id]
	var rarity := int(MonsterCatalog.ALL[id]["rarity"])
	return MonsterCatalog.STAGE_DAMAGE[int(m["stage"]) - 1] * (1.0 + 0.08 * (int(m["level"]) - 1)) * (1.0 + 0.2 * rarity)


func _evolve() -> void:
	for id: String in p.team:
		if Progression.evolve(p, id):
			_first("evolution", "erste Verwandlung")
			news.append("verwandelt: " + id)


## Kauft das günstigste Level oder die günstigste Forschung. Bei gleichem Preis
## geht ein Level, das sofort eine Verwandlung ermöglicht, vor.
func _buy() -> bool:
	var price := 1 << 60
	var monster := ""
	var building := ""
	for id: String in p.team:
		if Progression.can_level_up(p, id):
			var c := Progression.level_cost(int(p.monsters[id]["level"]), p)
			if c < price or (c == price and Progression.level_opens_evolution(p, id) and not Progression.level_opens_evolution(p, monster)):
				price = c
				monster = id
	for id: String in Research.ALL:
		if Research.can_buy(p, id) and int(Research.cost(p, id)["gold"]) < price:
			price = Research.cost(p, id)["gold"]
			building = id
	if building != "":
		_first("building", "erstes Gebäude")
		return Research.buy(p, building)
	if monster == "" or not Progression.level_up(p, monster):
		return false
	_first("level", "erstes Level")
	return true
