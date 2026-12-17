extends SceneTree
## Vergleich ohne Forschung, Relikt oder Wochenbonus. Nur garantiert verfügbare Starter.
const Strategy := preload("res://tools/balance/strategy.gd")


func _initialize() -> void:
	var failures := 0
	for id: String in MapData.ids():
		var map := MapData.new(id)
		var stage := mini(map.act, 3)
		var level := 1 if id == "quellwiese" else int([8, 14, 24, 32, 45][map.act - 1])
		var routes: Array = []
		for i in map.path_count():
			routes.append(snappedf(map.length(i), 0.1))
		var cover: Array = []
		for i in map.slots.size():
			cover.append(map.coverage(i, 3.5))
		print(id, " Wege ", routes, " Abdeckung ", cover)
		for trial in 5:
			var team := {}
			for mid: String in ["moosling", "glutfunk", "troepfling"]:
				team[mid] = {"stage": 1 if trial == 0 else stage, "level": 1 if trial == 0 else level}
			var sim := BattleSim.new(map, team)
			if trial == 4:
				# Wiederkehr nach den ersten Verwandlungen, am Thron mit den Aktgewinnen.
				for mid: String in team:
					team[mid] = {"stage": maxi(stage, 2), "level": maxi(level, 14)}
				if map.act == 5:
					for mid: String in ["frostling", "glimmer"]:
						team[mid] = {"stage": stage, "level": level}
				sim = BattleSim.new(map, team)
			if trial >= 3:
				sim.moonlight = true
				sim.set_rule(CampaignCatalog.stage_info(id)["moonlight"]["rule"])
			var style := Strategy.Style.CASUAL if trial == 2 else Strategy.Style.SENSIBLE
			var result := Strategy.play(sim, style, map.campaign_waves, 1.0 / 60.0)
			var positions := {}
			for slot: int in sim.monsters:
				positions[slot] = sim.monsters[slot].id
			print(id, " ", ["Start", "Gezielt", "Alternativ", "Mondlicht", "Rückkehr"][trial], " W", result.cleared,
					" Leben ", sim.lives, " Zeit ", result.seconds, " Tau ", sim.tau, " ", positions)
			if trial in [1, 2, 4] and sim.waves_cleared < map.campaign_waves:
				print("PRÜFEN ", id, " ", trial)
				failures += 1
	print("Offene Aufstellungen ", failures)
	quit(0 if failures == 0 else 1)
