class_name WaveCatalog
extends RefCounted
## Wellen 1-10 sind gesetzt, danach endlos mit wachsenden Gruppen (Besonderheiten: ModifierCatalog).

const HP_GROWTH := 1.12
const CAMPAIGN_WAVES := 10

## Gruppe: [Gegner-ID, Anzahl, Abstand in s, Start in s]
const CAMPAIGN: Array = [
	[["nebling", 7, 1.0, 0.0]],
	[["nebling", 10, 0.8, 0.0]],
	[["nebling", 6, 0.8, 0.0], ["huscher", 5, 0.6, 5.0]],
	[["motte", 18, 0.3, 0.0]],
	[["nebling", 8, 0.7, 0.0], ["klotz", 2, 3.0, 4.0]],
	[["huscher", 8, 0.5, 0.0], ["irrlicht", 6, 0.9, 3.0]],
	[["panzer", 5, 1.4, 0.0], ["motte", 12, 0.3, 4.0]],
	[["schildwicht", 5, 1.2, 0.0], ["pflegerin", 2, 3.0, 2.5]],
	[["blase", 3, 2.2, 0.0], ["panzer", 2, 2.0, 4.0], ["nebling", 6, 0.6, 9.0]],
	[["nebling", 8, 0.7, 0.0], ["nebelfuerst", 1, 1.0, 8.0]],
]


static func groups(wave: int) -> Array:
	var n := maxi(wave, 1)
	var base: Array = CAMPAIGN[(n - 1) % CAMPAIGN.size()]
	var rounds := int((n - 1) / float(CAMPAIGN.size()))
	var out: Array = []
	for g: Array in base:
		var count: int = g[1] if g[0] == "nebelfuerst" else int(g[1]) + rounds * 4
		out.append([g[0], count, g[2], g[3]])
	return out


static func hp_factor(wave: int) -> float:
	return pow(HP_GROWTH, maxi(wave, 1) - 1)
