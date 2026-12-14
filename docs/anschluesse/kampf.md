# Anschlüsse: Kampf

Alles Alte gilt unverändert. Neu sind nur Signale, Felder und Methoden. Darstellung, Klang und Oberfläche
lesen und hören, geschrieben wird nur über die unten genannten Methoden (aus `main.gd`).

## Was sich im Verhalten geändert hat
- `start_wave()` geht jetzt auch während einer Welle, sobald deren Gegner alle erschienen sind
  (höchstens `MAX_OPEN_WAVES` zugleich). `wave_active` bleibt wahr, bis alle offenen Wellen besiegt sind.
- `wave_cleared` kommt je Welle einzeln, `waves_cleared` ist die höchste lückenlos besiegte Welle.
- `MAX_BOOST` ist 5 statt 3, je Stufe +50 % Schaden. **figuren:** `_on_monster_upgraded` skaliert heute um 15 %
  je Stärkung, bei 5 sind das 160 %. Bitte auf rund 6 % je Stufe senken oder anders zeigen.
- `enemy_damaged` kommt auch für Brandschaden (alle 0,5 s). `enemy.last_kind` unterscheidet
  `"treffer"`, `"brand"`, `"faehigkeit"`; bei `"brand"` bitte nur dezent reagieren.

## Signale (`BattleSim`)
| Signal | Wofür |
|---|---|
| `wave_modified(wave, ids)` | Banner mit Namen aus `ModifierCatalog.ALL[id]["name"]` und `"desc"` |
| `wave_called_early(wave, bonus)` | Tau-Bonus anzeigen, Kampfhorn |
| `campaign_cleared(wave)` | Siegmoment nach Welle 10, danach geht es endlos weiter |
| `priority_changed(monster)` | Anzeige am Monster |
| `ability_ready(monster)` | Leuchten, Glöckchen |
| `ability_used(monster, ability, at, targets)` | Wirkung je `ability` (IDs in `AbilityCatalog`), `at` ist der Mittelpunkt; bei Segen sind `targets` Monster |
| `status_applied(enemy, status, seconds)` | `"wurzel"`, `"betaeubt"`, `"brand"`, `"markiert"`, `"panzerbruch"`, `"rueckstoss"` |
| `shield_broken(enemy)`, `shield_restored(enemy)` | Schleier zerspringt / wächst nach |
| `enemy_healed(enemy, amount, healer)` | Faden von der Weberin zum Geheilten |
| `enemy_split(parent, children)` | Zerplatzen (die Kinder kommen zusätzlich über `enemy_spawned`) |
| `enemy_dashed(enemy, seconds)` | Sprintspur |
| `boss_phase_changed(boss, phase)` | Wechsel zu Phase 2 und 3: Ruf, Beben, neue Schwäche zeigen |
| `boss_summoned(boss, minions)` | Diener erscheinen |
| `boss_breath(boss, monsters, seconds)` | Nebelhauch, Monster sind so lange benommen |
| `life_restored(amount)` | Quelle leuchtet auf |

## Felder zum Anzeigen
- `MonsterUnit`: `priority` (Namen in `PRIORITY_NAMES`), `ability` (leer in Stufe 1), `ability_charge()` 0 bis 1,
  `autocast`, `haste_left`, `daze_left`, `damage_dealt`, `element()`.
- `EnemyUnit`: `shield` / `max_shield`, `stun_left` + `stun_kind`, `slow_left`, `burn_left`, `mark_left`,
  `break_left`, `dash_left`, `phase` (0 kein Boss), `weak`, `resist`, `wave`, `current_speed()`, `is_boss()`,
  `has_trait(id)`, `last_effect` (1 anfällig, -1 widersteht), `last_absorbed` (vom Schild geschluckt).

## Abfragen und Befehle
| Aufruf | Zweck |
|---|---|
| `can_start_wave()`, `can_call_early()`, `early_bonus()` | Wellenknopf |
| `next_wave_preview()`, `preview_wave(n)` | je Art `{"id","count","hp","shield","weak","resist","traits"}` (ohne Diener und Fetzen) |
| `modifiers_for(n)` | Besonderheiten einer Welle |
| `cast_ability(slot)`, `can_cast(slot)`, `set_autocast(slot, an)` | Fähigkeit von Hand (Selbstauslöser ist an) |
| `cycle_priority(slot)`, `set_priority(slot, p)` | Zielwahl |
| `mend()`, `mend_cost()` | Quelle für Tau stärken (0: voll) |
| `attack_damage(monster)` | angezeigter Schaden |

## Daten
- `ElementCatalog` (Namen, Farben, Faktoren 1,5 und 0,6), `AbilityCatalog`, `ModifierCatalog`.
- `EnemyCatalog`: neue IDs `irrlicht`, `schildwicht`, `pflegerin`, `blase`, `fetzen`; neue Schlüssel `weak`,
  `resist`, `traits` (Namen in `TRAIT_NAMES`), `desc`. Größe und Farbe wie bisher.
- `MonsterCatalog`: `role`, `abilities`. Reichweite Moosling 3,0 (vorher 2,8), Kiesling 2,9 (vorher 2,6).
- `MapData.new(id)`: `quellwiese`, `wasserfallklamm` (ab Welle 10), `mondhain` (ab Welle 20);
  `MapData.ids()`, `MapData.MAPS[id]` (`name`, `desc`, `unlock_wave`), `MapData.is_unlocked(id, best_wave)`.
  **welt:** Wege sind achsparallel, die Quelle gehört an den letzten Wegpunkt (beim Mondhain mitten im Feld).

## Wünsche an die Integration (`scripts/main.gd`)
Ohne diese Zeilen läuft alles wie bisher, nur ohne Kartenwahl, mit immer gleichen Besonderheiten und
ohne Handbedienung.

```gdscript
# start_battle(): Karte aus dem Lager und wechselnde Endlos-Besonderheiten
var map := MapData.new(hub.selected_map)   # Lager: var selected_map: String = MapData.DEFAULT_ID
sim.modifier_seed = randi()                # direkt nach BattleSim.new

# neben den anderen hud-Verbindungen
hud.ability_requested.connect(func(slot: int) -> void: sim.cast_ability(slot))
hud.priority_requested.connect(func(slot: int) -> void: sim.cycle_priority(slot))
hud.autocast_requested.connect(func(slot: int, on: bool) -> void: sim.set_autocast(slot, on))
hud.mend_requested.connect(func() -> void: sim.mend())
```

**oberflaeche:** Die vier `hud`-Signale und `hub.selected_map` sind Vorschläge für eure Seite. Der Wellenknopf
sollte `disabled = not sim.can_start_wave()` nutzen und bei `can_call_early()` "+N Tau" zeigen.

## Balance
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/balance/run.ps1` druckt die Kampftabellen.
`-Nur stunde` protokolliert die erste Stunde, `-Nur woche` sieben Tage, beide mit echtem Kampf und den
echten Regeln aus `scripts/logic/meta/` (`tools/balance/laufbahn.gd`).
Die Zusagen stehen als Tests in `tests/test_battle_balance.gd` und `tests/test_battle_anfang.gd`. Die Strategie
(`tools/balance/strategy.gd`) setzt auf die Plätze mit dem meisten Weg, stärkt laufend und hält beim
Nebelfürsten auf den Stärksten.

### Wellenkurve (`WaveCatalog`)
- Lebensfaktor 1,12 je Welle, ab Welle 20 nur noch 1,10, ab Welle 11 einmalig mal 1,5.
- Gruppen wachsen je Runde um 30 % (vorher um 4 Gegner je Gruppe).

### Stand nach Runde 2
| Erste Stunde (vernünftig gespielt) | Minute |
|---|---|
| Kampf 1 endet bei Welle 10 bis 14, erstes Level, erstes Beschwören | 5 bis 6 |
| Erste Verwandlung | 11 bis 14 |
| Erstes Gebäude | 19 bis 25 |
| Welle 25 bis 28 | 19 bis 24 |
| Welle 36 | 60 |

Woche: Tag 2 Welle 39, Tag 3 Welle 55, Tag 4 bis 7 Stillstand bei 57 bis 58.

## Kampf als Funktion (für Tests anderer Bereiche)

```gdscript
const KampfProbe := preload("res://tools/balance/kampf_probe.gd")
var wellen: int = KampfProbe.waves(team, damage_factor, map_id, seed_value, step)
```

- `team`: `id -> {"stage": int, "level": int}`; `damage_factor` aus `Buildings.damage_factor(profile)`.
- Nur `team` ist Pflicht. Vorgaben: Faktor 1.0, Standardkarte, Seed 0, Takt 1/20 s.
- Deterministisch und je Eingabe zwischengespeichert. Spielweise: vernünftig (`Strategy.Style.SENSIBLE`), Deckel 80 Wellen.
- Laufzeit auf dem Entwicklungs-PC: etwa 0,25 s je Kampf am Anfang, etwa 1 s bei Welle 55.
