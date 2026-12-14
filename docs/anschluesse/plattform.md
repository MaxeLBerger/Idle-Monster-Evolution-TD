# Anschlüsse der Session "plattform"

Für `scripts/main.gd` ist **nichts nötig**: Leistungslauf, Zurück-Taste und Speichern beim Wegwischen hängen am Autoload `Platform` (`scripts/platform/platform.gd`).

## Oberfläche (`scripts/ui/`)

**1. Ränder für Kerben.** Am PC ist alles null; auf dem Handy den äußersten Container einrücken:

```gdscript
var margins: Vector4 = Platform.safe_margins()  # x links, y oben, z rechts, w unten
```

**2. Hinweis zur Zurück-Taste.** Ohne Hinweis wirkt der erste Druck folgenlos:

```gdscript
Platform.back_pressed.connect(func(confirmed: bool) -> void:
	if not confirmed:
		_show_toast("Noch einmal für Zurück"))  # eigene kurze Einblendung
```

Der erste Druck schickt außerdem `ui_cancel`: offene Fenster dürfen sich damit schließen.

**3. Fingergröße.** 900 Oberflächen-Pixel Höhe sind auf einem Handy im Querformat rund 65 bis 70 mm. Tippziele sollten deshalb mindestens 100 Pixel hoch sein (die Platzhalter haben 64).

## Figuren und Effekte: Kosten je Spielschritt im Ansturm

`tools/bench.ps1` mit den Platzhaltern (14.12.2026, RTX 4070 Ti SUPER, Rechnerlast 59 %): Bildzeiten weit im Rahmen (p95 unter 1 ms, 335 Draw Calls), aber **19 von 20 Spielschritten brauchen bis zu 6,3 ms** (Median 0,06 ms, Grenzwert 4 ms). Die Spitzen entstehen vermutlich beim Anlegen neuer Figuren und Geschosse in den Signal-Behandlern; einzeln nachgemessen ist das nicht. Abhilfe laut `CLAUDE.md`: Meshes und Materialien teilen, Figuren und Geschosse wiederverwenden.

## Integration (`CLAUDE.md`, Abschnitt "Befehle", und `README.md`)

```powershell
# Zusätzlich vor einem Merge: Pakete für Windows und Android bauen und daraus spielen
powershell -NoProfile -ExecutionPolicy Bypass -File tools/test.ps1 -Export

# Leistung messen (Fenster, rund 40 s, nur auf ruhigem Rechner)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/bench.ps1

# Fertige Programme (braucht Export-Vorlagen, für Android siehe docs/android.md)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1
```

## GitHub (nur der Besitzer, hier wurde nichts umgestellt)

`main` ist geschützt und verlangt die Status "CI - Unity Android Build" und "CI - Unity iOS Build". Beide liefert niemand mehr, ein PR auf `main` lässt sich so nicht mergen.

- Settings, Branches, Regel für `main`: die zwei Unity-Status entfernen und **"CI - Godot Tests"** eintragen (wählbar, sobald der Workflow `.github/workflows/ci.yml` einmal gelaufen ist).
- `.github/branch-protection.json` ist nur die alte Vorlage dazu und müsste denselben Namen bekommen.
- Die Regel verlangt außerdem 1 Freigabe und gilt auch für Administratoren; wer allein arbeitet, kann die eigene PR nicht selbst freigeben.
- `dev` verlangt keinen Status.
