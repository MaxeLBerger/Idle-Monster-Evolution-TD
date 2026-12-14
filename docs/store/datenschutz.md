# Datenschutz

Google Play verlangt auch von Apps, die nichts erheben, das Formular "Datensicherheit" und einen Link auf eine Datenschutzerklärung. Daten, die das Gerät nicht verlassen, gelten dort nicht als erhoben.

## Geprüft am Stand des Spiels (14.12.2026)

- Im Code unter `scripts/` und in `main.tscn` kommt kein Netzwerkzugriff vor: kein `HTTPRequest`, `HTTPClient`, Socket, WebSocket oder Mehrspieler, kein `OS.shell_open`, kein Starten fremder Programme.
- Keine Erweiterungen, Plugins oder Fremdbibliotheken im Projekt (keine `.gdextension`, kein `addons/`).
- Die gebaute Debug-APK (`aapt2 dump permissions`) fordert **keine einzige Berechtigung** an, auch nicht `INTERNET`. Android-Sicherung ist aus (`allowBackup=false`).
- Gelesen werden nur Uhrzeit und Zeitzone (Ertrag der Truhe, Tageswechsel) und die Bildschirmmaße.

Bei jeder neuen Funktion mit Netz, Werbung, Käufen, Absturzberichten oder Plugins müssen diese Seite, die Erklärung und das Formular neu geprüft werden. Vor einer Veröffentlichung dieselbe `aapt2`-Prüfung am Release-Paket wiederholen.

## Antworten für das Formular "Datensicherheit"

| Frage | Antwort |
|---|---|
| Erhebt oder teilt die App Nutzerdaten der abgefragten Arten? | Nein |

Bei "Nein" entfallen die Folgefragen (Verschlüsselung bei der Übertragung, Löschanfragen). Weitere Angaben in der Console: keine Werbung, keine Werbe-ID, kein Konto.

## Erklärung zum Veröffentlichen

Vor dem Veröffentlichen die Angaben in eckigen Klammern ausfüllen und die Erklärung unter einer öffentlich erreichbaren Adresse bereitstellen.

### Deutsch

```text
Datenschutzerklärung für das Spiel Quelltal

Verantwortlich: [Name und Anschrift]
Kontakt: [E-Mail-Adresse]

Quelltal erhebt, speichert und übermittelt keine personenbezogenen Daten an uns oder an Dritte. Das Spiel baut keine Verbindung zum Internet auf. Es enthält keine Werbung, keine Käufe, keine Analyse- oder Absturzdienste und verlangt kein Konto.

Daten auf deinem Gerät
Das Spiel legt auf deinem Gerät Dateien an, die es zum Spielen braucht: den Spielstand samt Sicherungskopie, deine Einstellungen sowie technische Dateien wie ein Fehlerprotokoll und Zwischenspeicher der Grafik. Diese Dateien bleiben auf deinem Gerät. Uhrzeit und Zeitzone des Geräts werden nur verwendet, um den Ertrag der Schatztruhe und den Wechsel der Tagesaufgaben zu berechnen.

Löschen
Unter Android entfernst du alle Daten, indem du die App deinstallierst oder in den Systemeinstellungen ihren Speicher leerst. Unter Windows liegen sie im Ordner %APPDATA%\Godot\app_userdata\Quelltal, den du löschen kannst.

Berechtigungen
Die Android-App fordert keine Berechtigungen an.

Der Store, über den du das Spiel beziehst, verarbeitet Daten nach seinen eigenen Bedingungen. Darauf haben wir keinen Einfluss.

Stand: [Datum]
```

### English

```text
Privacy policy for the game Quelltal

Controller: [name and address]
Contact: [email address]

Quelltal does not collect, store or transmit any personal data to us or to third parties. The game does not connect to the internet. It contains no advertising, no purchases, no analytics or crash reporting services and requires no account.

Data on your device
The game creates the files it needs to run on your device: your save and a backup copy, your settings, and technical files such as an error log and graphics caches. These files stay on your device. The device's time and time zone are used only to calculate the treasure chest rewards and the daily quest reset.

Deleting your data
On Android, uninstall the app or clear its storage in the system settings. On Windows the files are in %APPDATA%\Godot\app_userdata\Quelltal, which you can delete.

Permissions
The Android app requests no permissions.

The store you get the game from processes data under its own terms, which we do not control.

Last updated: [date]
```
