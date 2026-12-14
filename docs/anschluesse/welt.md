# Anschlüsse der Welt-Session

Die Angebote aus Runde 1 (Quelle an die Leben koppeln, `low_detail` und `calm_motion` aus den Einstellungen)
sind in `scripts/main.gd` angeschlossen. Offen ist nichts, was fremde Dateien braucht.

## Stimmungen je Karte

`ValleyTheme.of(map.id)` (`scripts/view/world/valley_theme.gd`) bestimmt Himmel, Licht, Farben und Bewuchs.

| Karte | Stimmung |
|---|---|
| `quellwiese` | früher Abend, Wiese (Voreinstellung, auch für unbekannte Karten) |
| `wasserfallklamm` | Felswände, drei Wasserfälle, Hängebrücke, helle Gischtluft |
| `mondhain` | Nacht mit Mond und Sternen, leuchtende Weiden, Pilze, Kristalle |

Eine neue Karte braucht nichts davon: sie bekommt die Wiese. Für eine eigene Stimmung einen Eintrag in `ValleyTheme.of` ergänzen.

Liegt die Quelle mitten im Feld (Mondhain), rückt sie näher ans Wegende und wird kleiner
(`ValleyLayout.spring_radius`), damit die Bauplätze frei bleiben.

## Karten ansehen

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/view/world/dev/talschau.ps1 -Out G:\temp\talschau
```

Startet das echte Spiel auf jeder Karte und speichert Bilder; `-Maps mondhain` grenzt ein, `-Views` wählt aus
`frei,kampf,quelle,tor,mitte,weit,mass,sparsam`. Spielstand und Einstellungen des Spielers bleiben unberührt.

## Für die anderen Darstellungen

- Das Spielfeld ist eben (Höhe 0). Das Gras darin ist höchstens rund 0,25 m hoch.
- `ValleyView` bringt Umgebung, Glow und die Richtungslichter mit. Effekte und Figuren brauchen keine eigene `WorldEnvironment`.
- Glow greift ab Helligkeit 0,95, im Mondhain schon ab 0,82: Leuchtendes (`emission` oder unshaded über 1.0) strahlt von selbst.
  Effekte wirken nachts deshalb kräftiger.
- `CameraRig` verbraucht keine Eingaben; Schwenk per Ziehen (ab 12 px), Zoom per Rad, Pinch oder Trackpad.
