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
	}
	p.team = ["flammling", "kristalling", "perling", "leuchtling", "pilzling"]
	p.save(SAVE_PATH)
	return p
