# Store-Material

Material für einen Eintrag bei Google Play. Nichts davon ist hochgeladen oder registriert.

| Datei | Inhalt |
|---|---|
| `beschreibung-de.md`, `beschreibung-en.md` | Name, Kurz- und lange Beschreibung, Alternativtexte |
| `stichwoerter.md` | Stichwörter, Kategorie, Fakten zur Alterseinstufung |
| `datenschutz.md` | Prüfung am Code, Formular "Datensicherheit", Datenschutzerklärung |
| `bilder/` | Aufnahmen aus dem Spiel |

## Bilder neu aufnehmen

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/store/bilder.ps1
```

Einzelne Bilder mit `-Nur 01_kampf,04_lager`, anderer Zielordner mit `-Out`. Das Skript (`tools/store/bilder.gd`) spielt mit eigenem Spielstand (`user://store_spielstand.json`); der echte bleibt unberührt. Nach Änderungen an Oberfläche, Forschung, Events oder Sprache neu aufnehmen und ansehen.

| Bilder | Größe | Vorgabe von Google Play (Stand 14.12.2026) |
|---|---|---|
| `bilder/telefon/` (8) | 1920x1080 | Telefon: 2 bis 8 Bilder, 320 bis 3840 px; für Empfehlungen bei Spielen mindestens drei in 16:9 ab 1920x1080 |
| `bilder/tablet10/` (8) | 2560x1440 | Tablet 10 Zoll: 16:9, 1080 bis 7680 px, mindestens 4 |
| `bilder/telefon/` | 1920x1080 | Tablet 7 Zoll: dieselben Bilder wie fürs Telefon |
| `bilder/vorstellung_1024x500.jpg` | 1024x500 | Vorstellungsgrafik, Pflicht, ohne Alphakanal |
| `bilder/symbol_512.png` | 512x512 | App-Symbol, 32-Bit-PNG, höchstens 1024 KB; Ecken rundet Google Play selbst |

Höchstens 8 MB je Bild, JPEG ohne Alphakanal. Die Hilfeseite nennt für Tablet-Bilder zwei verschiedene Größenbereiche; 2560x1440 liegt in beiden. Quelle: https://support.google.com/googleplay/android-developer/answer/9866151

## App-Symbol

Gewählt am 14.12.2026: der Kopf des Glutfunk vor dem Tal (Issue #127). Alle Größen unter `assets/icon/` und das Store-Symbol entstehen aus der echten Figur:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/store/symbol.ps1
```

Eingetragen in `project.godot` (Fenster) und `export_presets.cfg` (Windows-Programm, Android samt adaptiv und einfarbig).

## Vor einer Veröffentlichung offen (beim Besitzer)

- Entwicklerkonto bei Google Play.
- Datenschutzerklärung ausfüllen und unter einer öffentlichen Adresse bereitstellen.
- Eigener Release-Schlüssel und ein AAB (Gradle-Build): Play nimmt für neue Apps keine APK an, `tools/export.ps1` baut bisher nur APK.
- Start auf einem echten Handy (`docs/android.md`).
- Kurzes Video (optional; Google zeigt Spiele ohne Video an manchen Stellen nicht).
- Alterseinstufung und Zielgruppe in der Console beantworten.
