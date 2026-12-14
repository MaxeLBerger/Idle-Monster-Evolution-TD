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
Busse: "Master", "Musik", "Effekte", "Umgebung". Einen eigenen Regler für die Umgebung gibt es in
`GameSettings` nicht, sie folgt `volume_sfx`.

## Oberfläche: eigene Knopfklänge
Jeder `BaseButton` klickt von selbst, also nicht zusätzlich `ui("klick")` rufen.
```gdscript
knopf.set_meta("klang", "fehler")   # "kauf", "zurueck", "muenzen", "level" ...; "" = stumm
```
Level, Verwandlung, Beschwörung, Truhe und Gebäude klingen automatisch, solange das Lager eine Eigenschaft
`profile` und das Signal `profile_changed` hat. Dafür also kein eigenes `ui(...)` rufen.

## Plattform: Export
Das Spiel lädt nur `assets/audio/*.res` (und `assets/audio/eigene/`). `tools/audio/` braucht der Export nicht.
