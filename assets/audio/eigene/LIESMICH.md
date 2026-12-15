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

## Kampagnen-Stücke je Akt (optional, fallen sonst auf die Grundstücke zurück)

| Dateiname | Wann | Schleife |
|---|---|---|
| `weltkarte` | Interaktive Kampagnen-Weltkarte | ja |
| `kampf_akt2` | Akt II: Donnernde Klammen | ja |
| `kampf_akt3` | Akt III: Verwunschener Mondhain | ja |
| `kampf_akt4` | Akt IV: Herbsthöhen und Glutöfen | ja |
| `kampf_akt5` | Akt V: Über dem Wolkenmeer | ja |
| `boss_akt1` bis `boss_akt5` | Eigene Boss-Motive je Akt | ja |

**weltkarte**
```text
Instrumental cozy fantasy world map theme, sense of gentle wonder and upcoming adventure across a mountain valley. Warm plucked acoustic lute, flowing celtic harp arpeggios, hopeful wooden flute melody, soft bodhran pulse, light celesta sparkles, warm cello bassline. D major, 3/4 waltz feel, 96 BPM. Inviting, curious, nostalgic, memorable motif. Seamless loop, no intro silence, no ending, no vocals, no synths.
```

**kampf_akt2**
```text
Instrumental lively fantasy tower defense battle music set in a sunlit waterfall gorge. Fast sparkling harp runs like rushing water, crisp acoustic guitar and mandolin rhythm, agile wooden tin whistle melody, energetic frame drums and woodblocks, buoyant pizzicato strings, bright glockenspiel accents. D mixolydian, 4/4, 120 BPM. Fresh, rushing, adventurous, heroic yet playful. Seamless loop, no vocals, no electric instruments.
```

**kampf_akt3**
```text
Instrumental mystical nocturnal fantasy battle music in a glowing moonlit forest. Delicate celesta and glass harp ostinato, plucked harp, sneaking pizzicato cellos, mysterious airy wooden flute and oboe melody, soft brushed hand drums, shimmering triangle and chimes. D dorian, 4/4, 108 BPM. Enchanted, glowing, agile and slightly mischievous, not horror. Seamless loop, no vocals, no synths.
```

**kampf_akt4**
```text
Instrumental resolute autumn fantasy battle music on windy golden mountain ridges. Driving acoustic fiddle and lute ostinato, warm French horns, sturdy marching frame drums with subtle rhythmic metallic anvil taps, rich viola harmonies, soaring wooden flute counter-melody. D minor to F major folk lift, 4/4, 118 BPM. Warm amber energy, determined, handcrafted fantasy. Seamless loop, no vocals, no electric guitar.
```

**kampf_akt5**
```text
Instrumental uplifting celestial fantasy battle music high above a sunlit sea of clouds. Radiant sweeping harp and string ostinato, noble French horns, bright soaring wooden flute melody, crystalline tubular bells, crisp orchestral percussion and timpani, ethereal wind harp shimmer. D major with heroic lydian lifts, 4/4, 122 BPM. Majestic, breathless, triumphant and pure, strictly acoustic. Seamless loop, no vocals, no synths.
```

**boss_akt5**
```text
Instrumental grand final boss music for a cozy heroic fantasy game, defending the ancient spring above the clouds. Epic acoustic orchestration: booming timpani and frame drums, soaring heroic horn theme echoing a four-note motif, fast sweeping strings, cascading harp, shimmering bells, passionate wooden flute lead. D minor building into radiant D major glimmers, 4/4, 126 BPM. Emotional, climactic, unforgettable, strictly acoustic. Seamless loop, no vocals.
```
