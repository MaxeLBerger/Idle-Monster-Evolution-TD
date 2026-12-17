extends RefCounted
## Vorführ-Spielstand für `--schau`: eigener Stand (`user://schau_spielstand.json`),
## rührt den echten Spielstand nie an und schaltet alle neuen Monster zum Ausprobieren frei.

const SAVE_PATH := "user://schau_spielstand.json"


static func prepare_profile() -> Profile:
	var p := Profile.new()
	p.gold = 95000
	p.essence = 2800
	p.crystals = 4500
	p.best_wave = 26
	p.last_collect = GameClock.now() - 2 * 3600
	var rank := 1
	for id: String in AccountLevel.UNLOCKS:
		rank = maxi(rank, AccountLevel.required_level(id))
	p.account_xp = AccountLevel.total_xp_for(rank) + 200
	p.tutorial = {"seen": [], "done": true}
	# Drei neue Linien schon majestätisch (Stufe 3), drei neue direkt bereit zum Live-Verwandeln!
	p.monsters = {
		"flammling": {"level": 35, "stage": 3, "shards": 80},
		"kristalling": {"level": 34, "stage": 3, "shards": 80},
		"perling": {"level": 33, "stage": 3, "shards": 80},
		"leuchtling": {"level": 32, "stage": 2, "shards": 140},
		"pilzling": {"level": 31, "stage": 2, "shards": 140},
		"wolkling": {"level": 18, "stage": 1, "shards": 140},
		"moosling": {"level": 24, "stage": 2, "shards": 60},
		"glutfunk": {"level": 24, "stage": 2, "shards": 60},
		"troepfling": {"level": 22, "stage": 2, "shards": 60},
		"kiesling": {"level": 26, "stage": 2, "shards": 60},
		"zirpel": {"level": 28, "stage": 2, "shards": 60},
		"pusteling": {"level": 32, "stage": 3, "shards": 60},
		"rankling": {"level": 32, "stage": 3, "shards": 80},
		"frostling": {"level": 28, "stage": 2, "shards": 120},
		"glimmer": {"level": 32, "stage": 3, "shards": 80},
		"bernling": {"level": 26, "stage": 2, "shards": 120},
		"falkling": {"level": 34, "stage": 3, "shards": 80},
		"zunderling": {"level": 35, "stage": 3, "shards": 80},
		"klettling": {"level": 32, "stage": 3, "shards": 80},
		"russling": {"level": 32, "stage": 3, "shards": 80},
		"wogling": {"level": 32, "stage": 3, "shards": 80},
		"schuerfling": {"level": 32, "stage": 3, "shards": 80},
		"segling": {"level": 32, "stage": 3, "shards": 80},
		"taktling": {"level": 32, "stage": 3, "shards": 80},
	}
	p.best_wave = 52
	for id: String in MapData.ids():
		p.map_stars[id] = 3 if id != "urquelle" else 2
		p.map_best_wave[id] = int(MapData.MAPS[id]["waves"])
	p.relics = RelicCatalog.ids().duplicate()
	p.active_relic = "muehlenstein"
	p.seen_enemies = EnemyCatalog.ALL.keys().duplicate()
	p.team = ["zunderling", "falkling", "glimmer", "rankling", "frostling"]
	p.save(SAVE_PATH)
	return p
