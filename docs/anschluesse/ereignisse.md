# Wochenereignisse

Laufen rein auf dem Gerät, kein Server. Ab Rang 4 (`AccountLevel.UNLOCKS["ereignisse"]`).

## Teile
| Datei | Inhalt |
|---|---|
| `scripts/data/event_catalog.gd` | vier Ereignisse (Texte, Kampfregel, Ziele) und die Belohnungen je Stufe |
| `scripts/logic/meta/events.gd` | Wochenwechsel, Fortschritt, Abholen; Stand in `Profile.event` |
| `BattleSim.set_rule(rule)` | Kampfregel, nur vor dem ersten Aufstellen |
| `scripts/ui/screens/tal_event_screen.gd` | Fenster; Banner in `TalLager.event_button` |

## Aufrufe
- `Events.current(p, now)`: alles für die Anzeige, `{}` solange gesperrt.
- `Events.battle_rule(p, now)`: in `main.gd` an `sim.set_rule` übergeben.
- `Events.record_battle(p, waves, kills, now)`: ruft `Progression.apply_battle` selbst auf.
- `Events.claim(p, stufe, now)`: Belohnung oder `{}`; `Events.take_carried(p)`: Gutschrift vom Wochenwechsel.

## Regeln
- Woche ab Montag 4 Uhr Ortszeit; das Ereignis ist `Wochennummer % Anzahl`.
- Erreichte, nicht abgeholte Stufen werden beim Wechsel gutgeschrieben.
- Abgeholtes wird je Woche gemerkt: Uhr zurück und wieder vor zahlt nichts doppelt.
- Ein vorgestellte Uhr bringt früher neue Ereignisse (ohne Server nicht zu verhindern, das Ziel muss trotzdem erspielt werden).
- `Profile.VERSION` bleibt: neues Feld `event` mit Vorgabe `{}`.

## Neues Ereignis
Eintrag in `EventCatalog.ALL` ergänzen. Erlaubte Regelschlüssel: `hp`, `speed`, `count`, `tau` (Faktoren),
`armor` (Zuschlag), `cooldown` (Faktor), `start_tau` (Zuschlag). Danach mit dem Kampf-Läufer
(`tools/balance/kampf_probe.gd`) prüfen, dass die erreichbare Welle nah am Normalfall bleibt.
Die Reihenfolge verschiebt sich dadurch: in der laufenden Woche beginnt dann ein anderes Ereignis.
