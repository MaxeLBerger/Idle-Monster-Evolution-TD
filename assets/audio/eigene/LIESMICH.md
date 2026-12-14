Eigene Musik (zum Beispiel aus einem KI-Werkzeug) einfach hier ablegen. Das Spiel nimmt sie dann statt
der eingebauten Stücke. Erlaubt sind `.ogg`, `.mp3` und `.wav`.

| Dateiname | Wann | Schleife |
|---|---|---|
| `lager` | Lager zwischen den Kämpfen | ja |
| `kampf` | Kampf (ein Stück, ohne wachsende Schichten) | ja |
| `kampf_1` bis `kampf_4` | Kampf in Schichten: Grund, Puls, Melodie, Sturm. Alle vier gleich lang | ja |
| `boss` | Nebelfürst | ja |
| `welle` | Welle geschafft (1-3 s) | nein |
| `sieg` | Boss besiegt oder Heimkehr (etwa 5 s) | nein |
| `niederlage` | Quelle verloren (etwa 5 s) | nein |
| `boss_ruf` | Nebelfürst erscheint (etwa 3 s) | nein |
| `kampagne` | Sieg nach Welle 10 (etwa 8 s) | nein |

Vor der Nutzung die Lizenz prüfen: Bei manchen Diensten dürfen Stücke aus dem Gratis-Tarif nicht
kommerziell verwendet werden.

## Eingebaut (Stand 2026-12-14)
Geschnitten aus den gelieferten MP3-Stücken (die Originale liegen nicht im Repo), als `.ogg`, im Pegel an die eingebauten
Stücke angeglichen. Die Schleifen sind an der Nahtstelle überblendet. `welle` und `boss_ruf` bleiben
die eingebauten Klänge.

| Datei | Quelle | Ausschnitt (Sekunden der Quelle) |
|---|---|---|
| `lager.ogg` | Lanterns_in_the_Valley | Schleife 17,1 bis 153,1 |
| `kampf.ogg` | Gatekeeper_s_Stride | Schleife 5,1 bis 109,3 |
| `boss.ogg` | The_Sovereign_in_the_Mist | Schleife 9,8 bis 149,4 |
| `sieg.ogg` | Banner_Unfurled, erstes Stück | 0,8 bis 7,4 |
| `kampagne.ogg` | Banner_Unfurled, zweites Stück | 13,3 bis 31,0 |
| `niederlage.ogg` | The_Last_Bell_Rings_Alone, letzte Phrase mit Schlussglocke | 44,7 bis 56,5 |

Zurück zum eingebauten Stück: die Datei samt `.import` löschen.

## Vorlagen für KI-Musikwerkzeuge (Stil "instrumental")

**lager**
```text
Instrumental cozy fantasy village theme, warm early evening in an enchanted mountain valley. Fingerpicked lute and harp, soft wooden flute melody, light marimba, small bells, gentle string pad. D major, 6/8, slow and lilting, around 60 BPM. Peaceful, hopeful, memorable simple melody. Seamless loop, no intro fade, no ending, no drums, no vocals.
```

**kampf**
```text
Instrumental playful tower defense battle music, adventurous but friendly, not dark. Driving plucked lute ostinato, bouncy upright bass, hand drums, wood blocks, lively wooden flute melody, short string accents, bright bells. D dorian, 4/4, 112 BPM. Steady energy, seamless loop, no intro, no ending, no vocals, no electric guitar, no synths.
```

**boss**
```text
Instrumental boss battle music for a gentle fantasy game, the Lord of Mist approaches. Low horns play a short recurring four note motif, deep frame drums, tolling bells, tense string ostinato, airy high flute. D phrygian, 4/4, 112 BPM. Mysterious and weighty, not horror. Seamless loop, no vocals.
```

**sieg**
```text
Very short instrumental victory jingle, 5 seconds, bright harp run, wooden flute fanfare, bells, one soft drum hit, D major, warm and joyful, clear ending, no vocals.
```

**niederlage**
```text
Very short instrumental game over sting, somber and heavy, the valley has fallen to the mist. A slow descending solo wooden flute line over a deep cello drone, low horns, one muffled frame drum hit, one distant tolling bell. D minor, very slow, around 50 BPM. Sorrowful and defeated, ending on a low unresolved minor chord that fades into silence.
```
Falls das Werkzeug ein Feld zum Ausschließen hat:
```text
happy, uplifting, hopeful, major key, fanfare, bright bells, harp arpeggios, upbeat drums, vocals
```

**kampagne**
```text
Short instrumental triumph fanfare for winning a whole campaign, 8 seconds, warm horns, running harp, bright bells, wooden flute melody, two soft drum hits, D major, proud and joyful, clear ending, no vocals.
```
