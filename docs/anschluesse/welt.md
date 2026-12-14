# Anschlüsse der Welt-Session

Alles läuft schon ohne Änderung an fremden Dateien. Die folgenden Punkte sind Angebote.

## Quelle an die Leben koppeln (`scripts/main.gd`)

In `start_battle()`, nach `valley.build(map)`:

```gdscript
sim.enemy_leaked.connect(func(_e: EnemyUnit) -> void:
	valley.flash_spring()
	valley.set_spring_strength(float(sim.lives) / BattleSim.START_LIVES))
```

Die Quelle leuchtet beim Durchbruch kurz auf und wird mit jedem verlorenen Leben blasser.

## Einstellungen (Plattform, Oberfläche)

Beides vor `valley.build(map)` setzen, es wirkt ab dem nächsten Kampf.

- `ValleyView.low_detail` (Vorgabe: auf Mobilgeräten `true`): weniger Halme, Bäume und Funken, einfachere Baumkronen, eine Schattenstufe, kein SSAO.
- `ValleyView.calm_motion` (Vorgabe `false`): "Ruhige Bewegung" für Wind, Schwebendes und das Aufblitzen der Quelle.

## Für die anderen Darstellungen

- Das Spielfeld ist eben (Höhe 0). Das Gras darin ist höchstens rund 0,25 m hoch.
- `ValleyView` bringt Umgebung, Glow und zwei Richtungslichter mit. Effekte und Figuren brauchen keine eigene `WorldEnvironment`.
- Glow greift ab Helligkeit 0,95: Leuchtendes (`emission` oder unshaded über 1.0) strahlt von selbst.
- `CameraRig` verbraucht keine Eingaben; Schwenk per Ziehen (ab 12 px), Zoom per Rad, Pinch oder Trackpad.
