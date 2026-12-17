# Anschlüsse: Meta (Langzeitschleife)

Alles liegt in `scripts/logic/meta/`, sind reine Regeln über einem `Profile` und kennt keine Knoten.
Die Oberfläche ruft Funktionen auf und speichert danach (`Hub.profile_changed`).

## Grundregeln
- **Zeit:** `now` ist immer `GameClock.now()`. Zurückgestellte Uhren fängt die Logik selbst ab.
- **Gesperrt:** `AccountLevel.is_unlocked(p, id)` prüfen und Gesperrtes mit "ab Rang N" (`required_level`) zeigen. Gebäude und Zehnfach lehnt die Logik selbst ab; Beschwören, Aufgaben und Erfolge sperrt nur die Oberfläche.
- **Belohnungen** (`claim_*`) liefern `{}` wenn nichts abzuholen war, sonst `{"gold", "essence", "crystals", "xp"` (soweit enthalten)`, "levels", "unlocked"}`.
- `unlocked` ist eine Liste von Freischaltungs-IDs; Name dazu: `AccountLevel.unlock_name(id)`. Gut für eine Einblendung.

## Rang
| Aufruf | Ergebnis |
|---|---|
| `AccountLevel.progress(p)` | `{"level", "xp", "need", "ratio", "max"}` für den Balken |
| `AccountLevel.next_unlock(p)` | `{"id", "name", "level"}` oder `{}` |
| `AccountLevel.team_size(p)` | 3 bis 5 |

IDs mit Rang: `beschwoeren` 2, `aufgaben` 2, `erfolge` 3, `team_platz_4` 4, `gebaeude_truhe` 5, `gebaeude_forschung` 6, `zehnfach` 7, `gebaeude_brutstaette` 7, `gebaeude_beschwoerkreis` 8, `team_platz_5` 9. Ränge nie fest eintragen, immer `required_level(id)` nehmen.

## Monster und Team
| Aufruf | Ergebnis |
|---|---|
| `Progression.level_cost(level, p)` | Preis **mit** Rabatt der Brutstätte (`p` mitgeben) |
| `Progression.can_level_up(p, id)` / `level_up(p, id)` | `bool`, Höchstlevel `Progression.MAX_LEVEL` |
| `Progression.evolve_requirements(p, id)` | `{"level": {"need","have"}, "essence": {...}, "shards": {...}, "ok"}`, `{}` wenn voll entwickelt. **Splitter sind neu** und gehören auf die Karte. Die Essenz für Stufe 2 steigt mit jedem schon verwandelten Monster (30, 60, 120, 200), deshalb die Kosten immer von hier nehmen, nie aus `EVOLVE_ESSENCE`. |
| `Progression.can_evolve` / `evolve(p, id)` | `bool` |
| `Progression.set_team(p, ids)` | `bool`, nur eigene, ohne Doppelte, höchstens `team_size` |

## Forschung (Baum)
Drei Zweige (`Research.BRANCHES`), je von oben nach unten (`Research.branch(name)`), unten je ein Knoten ohne Ende.
`Research.info(p, id)` liefert alles für die Anzeige, `Research.buy(p, id) -> bool` forscht eine Stufe,
`Research.link_fill(p, id)` sagt, wie weit die Verbindung von oben gefüllt ist.
Stufen stehen in `Profile.buildings` (id -> Stufe). Die vier früheren Gebäude (`truhe`, `forschung` = Kampfschule,
`brutstaette`, `beschwoerkreis`) behalten Schlüssel, Preise und Wirkung: alte Stände brauchen keine Umwandlung.
Schon Gekauftes bleibt offen, auch wenn die Voraussetzung fehlt.

**Wer selbst einen `BattleSim` baut** (eigene Kampfarten), ruft danach `Research.prepare(p, sim)` auf
(Starttau und Wartezeit der Fähigkeiten); den Schaden liefert weiter `Buildings.damage_factor(p)`.
`Progression.apply_battle` rechnet die Zuschläge auf Gold, Essenz und Splitter selbst.

## Schatztruhe (Offline-Ertrag)
`Progression.idle_reward(p, now)` (nur Vorschau) und `collect_idle(p, now)`:
`{"seconds", "gold", "essence", "shards": {id: n}, "cap_seconds", "capped", "full_in", "clock_warning", "rate": {"gold","essence"}, "lines": [{"label","gold","essence"}]}`.
`lines` ist die Aufschlüsselung und ergibt genau die Summe. Bei `clock_warning` freundlich sagen, dass die Uhr zurücksteht und die Truhe wartet. `rate` gilt je Stunde.

## Beschwören
| Aufruf | Ergebnis |
|---|---|
| `Summoning.odds(p)` | `[{"id","rarity","chance"}]`, Summe 1, inklusive Beschwörkreis |
| `Summoning.rarity_odds(p)` | 4 Werte, Namen in `Summoning.RARITY_NAMES` |
| `Summoning.pity(p)` | `{"rare_in", "legendary_in"}`: "spätestens in N Beschwörungen" |
| `Progression.summon(p, rng)` | `{"id","new","shards","essence","rarity","guaranteed","unlocked"}` oder `{}`; 50 Kristalle |
| `Summoning.summon_ten(p, rng)` | zehn solche Einträge oder `[]`; 450 Kristalle, ab `zehnfach` |

Die Quoten müssen vor dem Beschwören erreichbar sein (Knopf "Chancen" mit Pity-Stand).

## Aufgaben und Erfolge
| Aufruf | Ergebnis |
|---|---|
| `Quests.daily(p, now)` | `{"quests": [{"id","text","progress","target","done","claimed","reward"}], "bonus": {"done","claimed","reward"}, "resets_in"}`. Beim Öffnen des Lagers aufrufen (würfelt bei Tagesbeginn). |
| `Quests.claim_daily(p, id, now)` / `claim_bonus(p, now)` | Belohnung |
| `Quests.ongoing(p)` / `claim_ongoing(p, id)` | `[{"id","text","progress","target","done","tier","reward"}]` |
| `Quests.claimable_count(p, now)` | Zahl fürs Abzeichen |
| `Achievements.list(p)` | `[{"id","name","text","value","target","tier","tiers","done","complete","reward"}]` |
| `Achievements.claim(p, id)` / `claimable_count(p)` | |

## Führung
`TutorialGuide.current(p, "lager"|"kampf")` liefert `{"id","event","place","focus","text"}` oder `{}`.
`focus`: `knopf_kampf`, `monster_leiste`, `knopf_welle`, `knopf_lager`, `knopf_level`, `knopf_beschwoeren`, `knopf_aufgaben`.
Von selbst gemeldet werden `wave_cleared`, `battle_ended`, `level_up`, `summon`, `chest_collected`.
Die Oberfläche meldet `TutorialGuide.notify(p, "weiter")` (Begrüßung bestätigt) und `"quests_opened"`, außerdem `skip(p)` für "Überspringen". Die Kampfereignisse stehen unten.

## Einstellungen
`var settings := GameSettings.load_from()`; Felder `volume_master`, `volume_music`, `volume_sfx` (0 bis 1), `calm_motion`, `quality` (`GameSettings.QUALITIES`). Nach Änderung `settings.save()`.
`settings.effective_quality(OS.has_feature("mobile"))` löst "auto" auf, `GameSettings.to_db(wert)` gibt Dezibel.

## Wünsche an die Integration (`scripts/main.gd`)
Das Spiel läuft auch ohne diese Zeilen; Forschung wirkt schon, weil `main.gd` denselben Faktor rechnet.

```gdscript
# start_battle(): eine Quelle für den Kampfbonus, Führung mitschreiben
sim = BattleSim.new(map, profile.battle_team(), Buildings.damage_factor(profile))
TutorialGuide.notify(profile, "battle_started")
sim.monster_placed.connect(func(_m: MonsterUnit) -> void: TutorialGuide.notify(profile, "monster_placed"))
sim.wave_started.connect(func(_w: int) -> void: TutorialGuide.notify(profile, "wave_started"))
sim.wave_cleared.connect(func(_w: int, _g: int) -> void: TutorialGuide.notify(profile, "wave_cleared"))

# end_battle(): echte Zahl der besiegten Nebelwesen
var reward := Progression.apply_battle(profile, sim.waves_cleared, sim.gold_earned, {"kills": sim.kills})
# reward enthält zusätzlich "shards", "xp", "levels", "unlocked", "new_best" für die Heimkehr-Anzeige.

# Speichern, wenn die App in den Hintergrund geht oder geschlossen wird (Android).
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if profile != null:
			save_profile()
```

Autotest und Bildläufe lesen die echten `user://einstellungen.json`, sobald jemand `GameSettings` nutzt. Wer dort feste Einstellungen braucht, gibt `load_from` und `save` einen eigenen Pfad.

## Spielstand
Version 2. Stände der Version 1 werden beim Laden gehoben (Rang aus der besten Welle, keine Führung, Team bleibt). Vor jedem Speichern bleibt der letzte gute Stand als `.bak`; eine kaputte Datei wird als `.defekt` aufgehoben. Zum Löschen `SaveStore.delete(pfad)` statt nur die Hauptdatei zu entfernen.
Neue Felder: in `Profile` mit Vorgabewert, in `to_dict` und `from_dict` eintragen; nur bei geänderter Bedeutung `VERSION` erhöhen und in `SaveMigration` einen Schritt ergänzen.
