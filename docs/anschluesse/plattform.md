# Anschlüsse der Session "plattform"

Für `scripts/main.gd` ist **nichts nötig**: Leistungslauf, Zurück-Taste und Speichern beim Wegwischen hängen am Autoload `Platform` (`scripts/platform/platform.gd`).

## Zurück-Taste

Im Kampf und in Fenstern wirkt sie wie Esc (`ui_cancel`). Ganz außen (Lager ohne offenes Fenster) schließt erst der zweite Druck innerhalb von 2 s das Spiel. `Platform.back_pressed(confirmed)` meldet jeden Druck; `Hub` zeigt damit "Noch einmal für Zurück".

Dafür liest `Platform` die Felder `main.hub.lager.visible` und `main.sim`: beim Umbenennen bitte mitziehen.

## Messwerte (Stand nach der Zusammenführung, 14.12.2026)

`tools/bench.ps1` auf RTX 4070 Ti SUPER, 1600x900, Ansturm mit 85 Gegnern und vollem Team:

| Stufe | Bildzeit p95 | Spielschritt p95 | Draw Calls (Median / Spitze) | Grenze 1500 |
| --- | --- | --- | --- | --- |
| PC (forward_plus) | 5,3 ms | 0,9 ms | 1243 / 1448 | eingehalten |
| Handy-Stufe (`-Mobil`) | 5,6 ms | 0,8 ms | 1214 / 2126 | gerissen |

Ein Mittelklasse-Handy ist um ein Vielfaches langsamer; das ersetzt keine Messung am Gerät (`docs/android.md`).

## Für die Session "figuren": Draw-Call-Spitze in der Handy-Stufe

Rund 3 s nach Messbeginn sterben viele Gegner zugleich. Für etwa 0,3 s sind dann in `scripts/view/units/` 951 statt 461 `MeshInstance3D` sichtbar, die Draw Calls steigen von rund 1200 auf 2126. Ursache: `FigurePoof.setup` (`figure_poof.gd`) legt je Gegner 8 bis 18 einzelne Meshes an (dazu die noch schrumpfende Figur), und der Mobil-Renderer fasst gleiche Meshes nicht zusammen.

Vorschlag: je Verpuffen zwei `MultiMeshInstance3D` (Funken, Wölkchen) oder ein gemeinsamer Vorrat mit fester Obergrenze. Fertig ist es, wenn `tools/bench.ps1 -Mobil` grün ist.

## Zur Einordnung (kein Auftrag)

Von den rund 1200 Draw Calls im Ansturm entfallen etwa 500 bis 700 auf die Figuren, 500 auf das Tal, 300 auf die Kampfanzeige und unter 100 auf die Effekte. Je Spielschritt braucht die Simulation im Mittel 0,26 ms; die Signal-Behandler von Figuren, Kampfanzeige, Effekten und Klang liegen zusammen unter 0,2 ms.

## Integration (`CLAUDE.md`, Abschnitt "Befehle", und `README.md`)

```powershell
# Zusätzlich vor einem Merge: Pakete für Windows und Android bauen und daraus spielen
powershell -NoProfile -ExecutionPolicy Bypass -File tools/test.ps1 -Export

# Leistung messen (Fenster, rund 40 s, nur auf ruhigem Rechner); -Mobil: Grafikstufe des Handys
powershell -NoProfile -ExecutionPolicy Bypass -File tools/bench.ps1

# Fertige Programme (für Android siehe docs/android.md)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1
```

## GitHub (nur der Besitzer, hier wurde nichts umgestellt)

`main` ist geschützt und verlangt die Status "CI - Unity Android Build" und "CI - Unity iOS Build". Beide liefert niemand mehr, ein PR auf `main` lässt sich so nicht mergen.

- Settings, Branches, Regel für `main`: die zwei Unity-Status entfernen und **"CI - Godot Tests"** eintragen (wählbar, sobald der Workflow `.github/workflows/ci.yml` einmal gelaufen ist).
- `.github/branch-protection.json` ist nur die alte Vorlage dazu und müsste denselben Namen bekommen.
- Die Regel verlangt außerdem 1 Freigabe und gilt auch für Administratoren; wer allein arbeitet, kann den eigenen PR nicht selbst freigeben.
- `dev` verlangt keinen Status.
