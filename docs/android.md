# Quelltal auf Android

Ziel: `export/Quelltal.apk` bauen und auf einem Handy im Querformat spielen.
Preset "Android" in `export_presets.cfg`: nur arm64, ohne Gradle, Paketname `com.maxelberger.idlemonsterevolutiontd` (der alte aus dem Unity-Projekt; nach der ersten Veröffentlichung nicht mehr änderbar).

## Stand auf diesem Rechner (14.12.2026)

| Baustein | Stand |
|---|---|
| Godot 4.7.2 (GodotSteam-Editor) | da |
| JDK 17.0.2 (`C:\Users\maxih\Java\jdk-17.0.2`, in Godot eingetragen) | da |
| Debug-Schlüssel (`%APPDATA%\Godot\keystores\debug.keystore`, in Godot eingetragen) | da |
| Export-Vorlagen 4.7.2 für Windows und Android (offizielle, ohne Steam) | installiert |
| Android SDK in `C:\Android\Sdk`: Command-line Tools 24.0, platform-tools 37.0.3, build-tools 35.0.1, Plattform android-35 | installiert, in Godot eingetragen |
| Debug-APK | gebaut und am PC geprüft (Signatur v2/v3, nur arm64, 16-KB-Ausrichtung) |
| Start auf einem Handy | **noch nicht erprobt** |
| Release-Schlüssel | **fehlt** (erst für eine Veröffentlichung nötig) |

CMake und NDK, die die Godot-Anleitung zusätzlich nennt, sind für diesen Export ohne Gradle nicht nötig. Die alte Godot-Einstellung liegt als `editor_settings-4.7.tres.vor-android` neben der neuen.

Jederzeit neu prüfen:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1 -Check
```

Der Export-Rauchtest (`tools/test.ps1 -Export`) braucht nichts davon: er baut die Pakete für Windows und Android und startet das Spiel daraus am PC. Er beweist nicht, dass die APK auf einem Handy läuft.

## Auf einem anderen Rechner

Export-Vorlagen: `Godot_v4.7.2-stable_export_templates.tpz` (rund 1,3 GB) von github.com/godotengine/godot-builds, im Editor unter "Export-Vorlagen verwalten, Aus Datei installieren". Android: "Command line tools only" (rund 150 MB) von developer.android.com/studio nach `<SDK>\cmdline-tools\latest` entpacken, dann:

```powershell
C:\Android\Sdk\cmdline-tools\latest\bin\android.exe --no-metrics --sdk=C:\Android\Sdk sdk install platform-tools
```

```powershell
C:\Android\Sdk\cmdline-tools\latest\bin\android.exe --no-metrics --sdk=C:\Android\Sdk sdk install build-tools/35.0.1
```

```powershell
C:\Android\Sdk\cmdline-tools\latest\bin\android.exe --no-metrics --sdk=C:\Android\Sdk sdk install platforms/android-35
```

Die Pakete stehen unter den Bedingungen des Android SDK (https://developer.android.com/studio/terms); das Werkzeug zeigt sie an, fragt aber nicht nach. `--no-metrics` schaltet die Nutzungsdaten an Google ab. Zum Schluss in Godot unter "Editor, Editor-Einstellungen, Export, Android" den "Android SDK Path" eintragen.

## Bauen und aufs Handy bringen

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1 -Platform android
```

Auf dem Handy die Entwickleroptionen einschalten (siebenmal auf "Build-Nummer" tippen), dort "USB-Debugging" erlauben, anschließen und die Nachfrage am Handy bestätigen.

```powershell
C:\Android\Sdk\platform-tools\adb.exe install -r export\Quelltal.apk
```

Ausgaben und Fehler des laufenden Spiels:

```powershell
C:\Android\Sdk\platform-tools\adb.exe logcat -s godot
```

## Debug-APK aus der CI

Der Job "CI - Android Debug-APK" in `.github/workflows/ci.yml` baut bei Pull Requests und Pushes auf `main` und `dev` eine Debug-APK und legt sie sieben Tage als Artefakt `quelltal-android-debug` ab. Er braucht keine Geheimnisse.

- **Der Workflow ist noch nie auf GitHub gelaufen.** Lokal nachgestellt ist nur der Godot-Teil (leeres Profil, nur `android_debug.apk` als Vorlage, minimale Editor-Einstellungen, frisch erzeugter Schlüssel); Downloads, Zwischenspeicher und Linux-Pfade sind unerprobt.
- Der Debug-Schlüssel entsteht in jedem Lauf neu. Android ersetzt damit keine schon installierte App: vorher deinstallieren, dabei geht der Spielstand auf dem Handy verloren.

## Leistung auf dem Handy messen

Ziel: mindestens 30 FPS auf Mittelklasse-Geräten, auch mit 80 Gegnern. Dafür in `export_presets.cfg` beim Android-Preset vorübergehend `command_line/extra_args="-- --bench"` setzen, Debug-APK bauen, starten. Die Zeilen `BENCH` und `SUMMARY suite=bench` stehen in `adb logcat -s godot`. Danach die Zeile wieder entfernen.

## Was das Spiel auf dem Handy anders macht

- Mobile-Renderer, ASTC-Texturen, MSAA 2x, höchstens 60 Bilder je Sekunde.
- 3D wird auf höchstens 900 Zeilen gerechnet, die Oberfläche bleibt in voller Auflösung.
- Zurück-Taste: im Kampf und in Fenstern wie Esc (Pause, schließen). Ganz außen im Lager schließt erst der zweite Druck innerhalb von 2 s das Spiel.
- Wird die App weggewischt, speichert sie vorher den Spielstand.
- Querformat in beide Richtungen.

## Release (später)

`tools/export.ps1 -Release` braucht einen eigenen Schlüssel. Den erzeugt und verwahrt der Besitzer selbst (`keytool -genkeypair ...`), er gehört nie ins Repository. Godot liest ihn aus den Umgebungsvariablen `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` und `_PASSWORD`. Für den Play Store wäre zusätzlich ein AAB nötig (Gradle-Build); das ist nicht Teil dieses Stands.
