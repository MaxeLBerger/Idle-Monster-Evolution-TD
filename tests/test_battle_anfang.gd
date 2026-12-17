extends TestCase
## Die ersten Kämpfe mit echtem Kampf und echter Progression: Jeder bringt einen Sprung, keiner hängt.
## Das Protokoll der ganzen Stunde druckt tools/balance/run.ps1 -Nur stunde.

const Laufbahn := preload("res://tools/balance/laufbahn.gd")
const KampfProbe := preload("res://tools/balance/kampf_probe.gd")


func test_die_ersten_drei_kaempfe_bringen_spruenge() -> void:
	var s := Laufbahn.new()
	var waves: Array[int] = []
	s.battle()
	waves.append(s.last_waves)
	ok(s.last_waves >= WaveCatalog.CAMPAIGN_WAVES, "der erste Kampf schafft den Nebelfürsten: %d" % s.last_waves)
	ok(s.minutes() <= 8, "der erste Kampf ist kurz: %d min" % s.minutes())
	ok(s.firsts.has("level") and s.firsts.has("summon"), "danach Level und Beschwören: %s" % s.firsts)
	for i in 2:
		s.battle()
		waves.append(s.last_waves)
	ok(int(s.firsts.get("evolution", 99)) <= 25, "erste Verwandlung: %s" % s.firsts)
	ok(waves[1] >= waves[0] + 3 and waves[2] >= waves[1] + 3, "jeder Kampf kommt spürbar weiter: %s" % [waves])
	ok(s.minutes() <= 30, "drei Kämpfe in einer halben Stunde: %d min" % s.minutes())


## Die aufrufbare Kampf-Funktion für andere Tests: gleiche Eingabe, gleiches Ergebnis, nah am Spieltakt.
func test_kampf_funktion_ist_verlaesslich() -> void:
	var team := {}
	for id: String in ["moosling", "glutfunk", "troepfling"]:
		team[id] = {"stage": 1, "level": 8}
	var first := KampfProbe.waves(team)
	KampfProbe._cache.clear()
	eq(KampfProbe.waves(team), first, "gleiche Eingabe, gleiche Wellen")
	ok(absi(KampfProbe.waves(team, 1.0, "quellwiese", 0, 1.0 / 60.0) - first) <= 3, "grober Takt trifft den Spieltakt")
