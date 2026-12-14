# Anschlüsse: Klang

`main.gd` braucht nichts Neues: `play_hub()`, `bind(sim)` und `ui(name)` genügen, die Knopfklänge und die
Käufe im Lager erkennt der `AudioDirector` selbst.

## Oberfläche: Lautstärkeregler
`GameSettings` (Meta) speichert, der `AudioDirector` setzt um. Beim Start liest er die Einstellungen selbst;
ein Regler muss nur beides tun. `main.gd` legt den Direktor an, `Hub` und `Hud` finden ihn über die Gruppe:

```gdscript
var klang := get_tree().get_first_node_in_group("klang") as AudioDirector
settings.volume_music = wert
settings.save()
klang.wende_einstellungen_an(settings)      # oder klang.set_volume("Musik", wert)
```
Busse: "Master", "Musik", "Effekte", "Umgebung". Einen eigenen Regler für die Umgebung braucht es nicht:
ihr Bus sendet an "Effekte", der Effekteregler nimmt sie also mit.

## Oberfläche: eigene Knopfklänge
Jeder `BaseButton` klickt von selbst, also nicht zusätzlich `ui("klick")` rufen.
```gdscript
knopf.set_meta("klang", "fehler")   # "kauf", "zurueck", "muenzen", "level" ...; "" = stumm
```
Level, Verwandlung, Beschwörung, Truhe und Gebäude klingen automatisch, solange das Lager eine Eigenschaft
`profile` und das Signal `profile_changed` hat. Dafür also kein eigenes `ui(...)` rufen.

## Kampf und Effekte: was von selbst klingt
Nach `bind(sim)` hört der Direktor auf die Kampfsignale aus `kampf.md`: Fähigkeiten (je Linie, ab
Stufe 3 größer), `ability_ready`, Frühstart, Schild, Heilung, Teilung, Sprint, Boss-Phasen, Ruf und
Nebelhauch des Fürsten, geheilte Quelle und Kampagnensieg. Die `FxView` findet er beim Einhängen selbst:
`tau_arrived` klingt (höchstens rund zweimal je Sekunde), und der Einschlag folgt der Flugzeit des
Geschosses. `main.gd` braucht dafür keine Zeile. Stumm bleiben mit Absicht `status_applied`,
`wave_modified` und `priority_changed` (der Knopf dazu klickt ohnehin).

## Plattform: Export
Das Spiel lädt nur `assets/audio/*.res` (und `assets/audio/eigene/`). `tools/audio/` braucht der Export nicht.
