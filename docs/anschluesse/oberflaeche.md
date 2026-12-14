# Anschlüsse der Session "oberflaeche"

Alles liegt in `scripts/ui/`, `assets/ui/` und `tests/test_ui_*.gd`. Die Verträge von `Hud` und `Hub` (Signale und Methoden) gelten wie im Bauplan, In `scripts/main.gd` fehlt nur die eine Zeile unter Punkt 2.

## Wünsche an die Integration (fremde Dateien)

**1. Einzahl in Erfolgstexten**, `scripts/logic/meta/achievements.gd`. Bei Ziel 1 steht im Fenster "Schaffe 1 Verwandlungen" und "Baue Gebäude um 1 Stufen aus". Vorschlag, ohne die Regeln anzufassen:

```gdscript
"e_wandel": {"name": "Aufzucht", "text": "Verwandlungen schaffen: %d", ...
"e_bau": {"name": "Baumeister", "text": "Gebäudestufen ausbauen: %d", ...
```

**2. Aufstellen mit der Tastatur**, `scripts/main.gd`, in `_connect_hud()` (etwa nach `hud.leave_requested.connect(end_battle)`):

```gdscript
hud.slot_picked.connect(tap)
```

Mit gewähltem Monster peilen die Pfeiltasten einen freien Bauplatz an, Enter oder Leertaste stellt auf. Ohne Wahl springen die Pfeile von Monster zu Monster.

## Was die Oberfläche von den Regeln benutzt

- Kampf: `can_cast`, `ability_charge`, `PRIORITY_NAMES`, `mend_cost`, `can_call_early`, `early_bonus`, `preview_wave`, `modifiers_for`, `attack_damage`; Signale `ability_requested`, `priority_requested`, `autocast_requested`, `mend_requested` gehen an `main.gd`.
- Meta: `AccountLevel` (Rang, nächste Freischaltung), `Summoning.summon_ten`, `Quests`, `Achievements`, `IdleChest` (`lines`, `shards`), `MapData.MAPS` (Kartenwahl über `Hub.selected_map`).
- Führung: Die Oberfläche meldet `weiter` und `quests_opened` an `TutorialGuide`; die übrigen Ereignisse kommen aus `main.gd` und `scripts/logic/meta/`.

## Einstellungen lesen (für `welt`, Effekte, Klang)

Lautstärken, "ruhige Bewegung" und die Grafikstufe stehen in `user://einstellungen.json` (`GameSettings`). Die Oberfläche liest und schreibt dort mit, es gibt also nur eine Wahrheit. `auto_wellen`, `vollbild` und die gemerkte Karte (`karte`) bleiben in `user://einstellungen.cfg`. Aus der Oberfläche heraus genügt `TalSettings.calm()`.

`TalBackdrop` setzt `ValleyView.calm_motion`, `ValleyView.low_detail` und `UnitFigure.calm_motion` vor dem Aufbau des Lagers, wie `main.gd` es vor einem Kampf tut.

## Plattform

- Kerbenränder: `TalSafeArea` rechnet sie selbst aus der sicheren Fläche, `Platform.safe_margins()` wird nicht zusätzlich gebraucht.
- Zurück-Taste: Fenster schließen über `ui_cancel`. Im Lager zeigt `Hub` beim ersten Druck "Noch einmal für Zurück".
- Tippziele: mindestens 88 Oberflächen-Einheiten, Hauptknöpfe deutlich größer. Die empfohlenen 100 passen in der Kampfanzeige nicht neben Karten und Platzfenster.

## Führung

Auf Kampffeld und Lager liegt die Sprechblase flach im freien Streifen oben (`TalGuide.strip`), nur der Rahmen zeigt aufs Ziel; in Fenstern rückt sie neben das Ziel. Der Bildlauf (`ui_shots.gd`, Bilder 33-43) meldet einen Fehler, wenn die Blase Weg, Bauplatz, Monster, Schild oder eine Leiste verdeckt.

## Tasten

Lager: 1-5 Hauptwege, A Aufgaben, K Karten. Kampf: 1-5 Monster, Leertaste Welle, F Tempo, P Pause, U Stärken, R Zurückrufen, Q Fähigkeit, E Selbstauslöser, T Zielwahl, H Quelle stärken, Pfeile Bauplatz oder Monster, Esc abbrechen.

## Prüfen

```powershell
# Bilder aller Bildschirme (43 Stück) in einen Ordner
godot --path . --script res://scripts/ui/dev/ui_shots.gd -- --out <Ordner>
```

Den Lauf nur über `tools/godot.ps1` starten (gemeinsamer Mutex).
