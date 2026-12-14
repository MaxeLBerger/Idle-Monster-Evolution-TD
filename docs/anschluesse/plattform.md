# Anschlüsse der Session "plattform"

Für `scripts/main.gd` ist **nichts nötig**: Leistungslauf, Zurück-Taste und Speichern beim Wegwischen hängen am Autoload `Platform` (`scripts/platform/platform.gd`).

## Zurück-Taste

Im Kampf und in Fenstern wirkt sie wie Esc (`ui_cancel`). Ganz außen (Lager ohne offenes Fenster) schließt erst der zweite Druck innerhalb von 2 s das Spiel. `Platform.back_pressed(confirmed)` meldet jeden Druck; `Hub` zeigt damit "Noch einmal für Zurück".

Dafür liest `Platform` die Felder `main.hub.lager.visible` und `main.sim`: beim Umbenennen bitte mitziehen.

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
