extends SceneTree
## Protokoll der ersten Stunde (und optional mehr). Aufruf: tools/balance/run.ps1 -Nur stunde

const Laufbahn := preload("res://tools/balance/laufbahn.gd")
const Strategy := preload("res://tools/balance/strategy.gd")


func _init() -> void:
	if OS.get_cmdline_user_args().has("--nur=woche"):
		week()
		quit(0)
		return
	report(Strategy.Style.SENSIBLE, "vernünftig", 2026)
	report(Strategy.Style.CASUAL, "gelegentlich", 2026)
	report(Strategy.Style.SENSIBLE, "vernünftig, anderes Würfelglück", 7)
	quit(0)


func report(style: int, label: String, seed_value: int) -> void:
	# Die Tabelle hat eine Zeile je Kampf.
	print("\n== Erste Stunde, Spielweise %s" % label)
	print("Kampf  Min  Dauer  Welle  Gold  Rang  Team (Stufe/Level)  Ereignisse | durchgekommen")
	var s := Laufbahn.new(style, seed_value)
	while s.minutes() < 60:
		s.battle()
		print("%5d %4d %5d %6d %5d %5d  %s  %s | %s" % [s.battles, s.minutes(), s.last_seconds, s.last_waves, s.last_gold,
			AccountLevel.level(s.p), s.team_text(), ", ".join(s.news), s.last_leaks])
	print("Meilensteine (Minute): %s, Monster %d, Gold %d, Essenz %d, Kristalle %d, Forschung %s" % [
		s.firsts, s.p.monsters.size(), s.p.gold, s.p.essence, s.p.crystals, s.p.buildings])


## Erste Stunde am Stück, danach sechs Tage lang drei Besuche mit je zwei Kämpfen.
func week() -> void:
	var s := Laufbahn.new()
	while s.minutes() < 60:
		s.battle()
	_line("1 Stunde", s)
	for day in range(1, 7):
		s.time = Laufbahn.START + day * 86400
		for visit in 3:
			s.visit()
			s.battle()
			s.battle()
			s.time += 5 * 3600
		_line("Tag %d" % (day + 1), s)


func _line(label: String, s: Laufbahn) -> void:
	print("BALANCE %-8s Kämpfe %2d, Spielzeit %3d min, beste Welle %2d, letzter Kampf %2d min, Rang %2d, Monster %d, Stufe 2+ %d, Stufe 3 %d, Forschung %d, Essenz %d, Gold %d | %s" % [
		label, s.battles, s.minutes(), s.p.best_wave, int(s.last_seconds / 60.0), AccountLevel.level(s.p), s.p.monsters.size(),
		s.stages(2), s.stages(3), Research.total_levels(s.p), s.p.essence, s.p.gold, s.team_text()])
