# Quelltal auf Android

Ziel: `export/Quelltal.apk` bauen und auf einem Handy im Querformat spielen.
Preset "Android" in `export_presets.cfg`: nur arm64, ohne Gradle, Paketname `com.maxelberger.idlemonsterevolutiontd` (der alte aus dem Unity-Projekt; nach der ersten Veröffentlichung nicht mehr änderbar).

## Stand auf diesem Rechner (geprüft am 14.12.2026)

| Baustein | Stand |
|---|---|
| Godot 4.7.2 (GodotSteam-Editor) | da |
| JDK 17.0.2 (`C:\Users\maxih\Java\jdk-17.0.2`, in Godot eingetragen) | da |
| Debug-Schlüssel (`%APPDATA%\Godot\keystores\debug.keystore`, in Godot eingetragen) | da |
| Export-Vorlagen 4.7.2 | **fehlen** (Ordner `%APPDATA%\Godot\export_templates` ist leer) |
| Android SDK (platform-tools, build-tools, Plattform) | **fehlt**, Pfad in Godot ist leer |
| Release-Schlüssel | **fehlt** (erst für eine Veröffentlichung nötig) |

Jederzeit neu prüfen:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1 -Check
```

Ohne all das läuft schon der Export-Rauchtest (`tools/test.ps1 -Export`): er baut die Pakete für Windows und Android und startet das Spiel daraus am PC. Er beweist nicht, dass die APK auf einem Handy läuft.

## Was geladen werden muss

| Datei | Quelle | Größe |
|---|---|---|
| `Godot_v4.7.2-stable_export_templates.tpz` | github.com/godotengine/godot-builds, Release `4.7.2-stable` | 1.281.349.702 Byte (rund 1,3 GB; enthält auch die Windows-Vorlagen) |
| `commandlinetools-win-17093898_latest.zip` | dl.google.com/android/repository/ (Seite developer.android.com/studio, "Command line tools only") | 148.405.829 Byte (rund 150 MB), SHA-1 `967ec3b35648fec8bb5720e2745b04073767a1ce` |
| platform-tools, build-tools 35.0.1, platforms android-35 | lädt danach `sdkmanager` von dl.google.com | zusammen rund 130 MB (nicht sicher geprüft) |

Die Godot-Anleitung nennt zusätzlich `cmake;3.10.2.4988404` und `ndk;28.1.13356709` (zusammen mehrere GB). Für den Export ohne Gradle sollten sie nicht nötig sein; die Anleitung sagt das aber nicht ausdrücklich. Erst ohne probieren.

Die Vorlagen sind die offiziellen von Godot (ohne Steam). Ob der GodotSteam-Editor sie annimmt, ist noch nicht erprobt.

## Einrichten

1. Export-Vorlagen: im Godot-Editor unter "Editor, Export-Vorlagen verwalten, Aus Datei installieren" die `.tpz` wählen.
2. Android SDK: die Command-line Tools so entpacken, dass `C:\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat` entsteht. Dann:

```powershell
C:\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat --sdk_root=C:\Android\Sdk "platform-tools" "build-tools;35.0.1" "platforms;android-35"
```

`sdkmanager` fragt dabei die Lizenzen ab; die muss man selbst annehmen.

3. In Godot unter "Editor, Editor-Einstellungen, Export, Android" bei "Android SDK Path" `C:\Android\Sdk` eintragen.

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

## Leistung auf dem Handy messen

Ziel: mindestens 30 FPS auf Mittelklasse-Geräten, auch mit 80 Gegnern. Dafür in `export_presets.cfg` beim Android-Preset vorübergehend `command_line/extra_args="-- --bench"` setzen, Debug-APK bauen, starten. Die Zeilen `BENCH` und `SUMMARY suite=bench` stehen in `adb logcat -s godot`. Danach die Zeile wieder entfernen.

## Was das Spiel auf dem Handy anders macht

- Mobile-Renderer, ASTC-Texturen, MSAA 2x, höchstens 60 Bilder je Sekunde.
- 3D wird auf höchstens 900 Zeilen gerechnet, die Oberfläche bleibt in voller Auflösung.
- Zurück-Taste: erst beim zweiten Druck innerhalb von 2 s endet der Kampf bzw. schließt das Spiel.
- Wird die App weggewischt, speichert sie vorher den Spielstand.
- Querformat in beide Richtungen.

## Release (später)

`tools/export.ps1 -Release` braucht einen eigenen Schlüssel. Den erzeugt und verwahrt der Besitzer selbst (`keytool -genkeypair ...`), er gehört nie ins Repository. Godot liest ihn aus den Umgebungsvariablen `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` und `_PASSWORD`. Für den Play Store wäre zusätzlich ein AAB nötig (Gradle-Build); das ist nicht Teil dieses Stands.
