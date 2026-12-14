# Anschlüsse der Session "oberflaeche"

Alles liegt in `scripts/ui/`, `assets/ui/` und `tests/test_ui_*.gd`. Die Verträge von `Hud` und `Hub` (Signale und Methoden) sind unverändert, `scripts/main.gd` läuft ohne Änderung.

## Wünsche an die Integration (fremde Dateien)

**1. `scripts/main.gd`, Abwählen einer Monsterkarte.** `Hud` meldet `monster_picked("")`, wenn die Wahl aufgehoben wird (Rechtsklick, Esc, "Abbrechen"). Die Bauplätze sollen dann nicht weiter leuchten:

```gdscript
# im Handler von hud.monster_picked
valley.highlight_slots(-1, sim.monsters.keys(), not id.is_empty())
```

**2. Aufstellen mit der Tastatur (wahlweise).** Karten, Welle, Tempo, Pause, Stärken und Zurückrufen gehen mit Tasten, das Wählen des Bauplatzes nicht, weil der Vertrag dafür kein Signal hat. Wunsch: `signal slot_picked(slot: int)` in `Hud`, in `main.gd` mit `tap` verbunden. Noch nicht gebaut.

**3. `scripts/dev/screenshots.gd`, Titelbild.** Beim ersten Öffnen zeigt `Hub` das Titelbild, das Bild "lager" ist also jetzt der Titel. Vor dem Lagerbild:

```gdscript
if main.hub.title != null:
	main.hub.title.play_button.pressed.emit()
```

**4. Ton.** Die Regler steuern die Busse `Master`, `Musik` und `Effekte`. Fehlt ein Bus, wird der Wert nur gespeichert. Die Klang-Session sollte genau diese Namen anlegen.

## Einstellungen lesen (für `welt`, Effekte, Klang)

Sobald `scripts/logic/meta/game_settings.gd` da ist, stehen Lautstärken und "ruhige Bewegung" in `user://einstellungen.json` (`GameSettings`). Die Oberfläche liest und schreibt dort mit, es gibt also nur eine Wahrheit. `auto_wellen` und `vollbild` bleiben in `user://einstellungen.cfg`. Aus der Oberfläche heraus genügt `TalSettings.calm()`.

`GameSettings.quality` hat noch keinen Regler; er gehört in `scripts/ui/screens/tal_settings_screen.gd`, sobald `welt` Qualitätsstufen auswertet.

## Meta-Regeln: was schon angeschlossen ist

`scripts/ui/tal_meta.gd` fragt die Regeln zur Laufzeit ab und fällt ohne sie auf den alten Stand zurück. Gegen Commit `0031894` geprüft: Levelkosten mit Rabatt und Höchstlevel, Splitter bei der Verwandlung, Teamgrenze nach Rang, Quoten und beide Garantien, Truhe (Rate, Höchstzeit, Splitter, Uhr zurückgestellt), Gebäudekarten, Sperre "ab Rang N" für Beschwören und Gebäude, gemeinsame Einstellungen.

Die Brücke kann nach dem Zusammenführen durch direkte Klassennamen ersetzt werden, sie muss aber nicht.

## Noch ohne Anzeige (vorhanden in den Meta-Regeln)

- Rang mit Balken und "nächste Freischaltung" (`AccountLevel.progress`, `next_unlock`), Einblendung bei `unlocked`
- Zehnfach beschwören (`Summoning.summon_ten`)
- Tagesaufgaben, laufende Aufgaben und Erfolge (`Quests`, `Achievements`); sie brauchen ein Fenster, am besten als sechster kleiner Knopf oben, nicht als Hauptweg
- Führung für neue Spieler (`TutorialGuide`): ohne Anzeige passiert bei neuen Ständen nichts
- Aufschlüsselung der Truhe (`lines`)
- Zurückgemeldete Splitter und Erfahrung aus `apply_battle` (das Ergebnisbild zeigt heute Gold, Essenz, Kristalle, Wellen)

## Plattform

- Kerbenränder: `TalSafeArea` rechnet sie selbst aus der sicheren Fläche, `Platform.safe_margins()` wird nicht zusätzlich gebraucht.
- Zurück-Taste: Fenster schließen über `ui_cancel`. Im Lager zeigt `Hub` beim ersten Druck "Noch einmal für Zurück".
- Tippziele: mindestens 88 Oberflächen-Einheiten (vorher 64), Hauptknöpfe deutlich größer. Die empfohlenen 100 passen in der Kampfanzeige nicht neben Karten und Platzfenster.

## Prüfen

```powershell
# Bilder aller Bildschirme (24 Stück) in einen Ordner
godot --path . --script res://scripts/ui/dev/ui_shots.gd -- --out <Ordner>
```

Den Lauf nur über `tools/godot.ps1` starten (gemeinsamer Mutex).
