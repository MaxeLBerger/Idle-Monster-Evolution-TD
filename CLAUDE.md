# CLAUDE.md: Quelltal (Idle Monster Evolution TD)

Godot 4.7, GDScript. Monster aufziehen und entwickeln, das Tal vor den Nebelwesen schützen: Tower Defense mit Idle-Ertrag und Sammeln. PC (Maus) und Android (Touch), Querformat.

## Entschieden (2026-12-14, vom Nutzer)
- Neuaufbau in Godot; der Unity-Stand und die alte Teamplanung liegen unverändert in `archiv/`.
- Optik "3D-Tal": warmes Low-Poly-Diorama, weiches Licht, schräge Kamera. Verbindlich: `docs/design/kunstbibel.md`.
- Umfang: erst das Spiel. Kein Echtgeld-Shop, keine Werbung, kein Battle Pass, kein Server.
- Messlatte ist die Qualität von Klosterbräu (`G:/Repositories/Klosterbraeu`, nur lesen). Figuren, Namen, Welt und Klänge sind eigene.

## Befehle
```powershell
# Pflicht vor jedem Commit: Import, Unit-Tests, Autotest (headless)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/test.ps1

# Bilder aus dem Spiel (Fenster auf dem 2. Bildschirm, ohne Fokus)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/shot.ps1 -Out <Ordner>

# Leistung messen (rund 40 s, nur auf ruhigem Rechner)
powershell -NoProfile -ExecutionPolicy Bypass -File tools/bench.ps1

# Fertige Programme bauen (Windows, Android); Voraussetzungen in docs/android.md
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1 [-Check]

# Balance mit dem Spielstrategie-Läufer nachrechnen
powershell -NoProfile -ExecutionPolicy Bypass -File tools/balance/run.ps1
```
Alle Godot-Läufe aller Sessions teilen sich einen Mutex (`tools/godot.ps1`). Godot nie daran vorbei starten; der Rechner ist zugleich der Arbeitsrechner des Nutzers.

## Regeln
- Spieltexte, Kommentare, Doku und Commits sind deutsch, mit Umlauten. Nie das Zeichen U+2014 oder U+2013.
- Statische Typen überall (`->`, `:=`). Tabs, LF. `.uid`- und `.import`-Dateien mit committen.
- `scripts/logic/` und `scripts/data/` kennen keine Knoten, keine Oberfläche, keine Autoloads.
- Keine heruntergeladenen Assets ohne Ja des Nutzers. Modelle per Code oder Blender (4.5, `C:/Program Files/Blender Foundation/Blender 4.5`), Skripte dazu in `tools/blender/`.
- Leistungsziel: 60 FPS auf PC, auch mit 80 Gegnern; auf Mittelklasse-Android mindestens 30. Meshes und Materialien teilen, Partikel begrenzen, Geschosse wiederverwenden.

## Zuständigkeiten und Schnittstellen
Siehe `docs/design/bauplan.md`. Jede Session ändert nur ihre Ordner.
