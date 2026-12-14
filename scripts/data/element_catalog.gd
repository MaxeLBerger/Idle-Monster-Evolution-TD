class_name ElementCatalog
extends RefCounted
## Elemente und ihre Wirkung. Welcher Gegner wofür anfällig ist, steht in EnemyCatalog.

const WEAK_FACTOR := 1.5
const RESIST_FACTOR := 0.6

const ALL: Dictionary = {
	"wald": {"name": "Wald", "color": Color("6fae4a")},
	"feuer": {"name": "Feuer", "color": Color("ee7a35")},
	"wasser": {"name": "Wasser", "color": Color("4db6e2")},
	"stein": {"name": "Stein", "color": Color("9a93a8")},
	"sturm": {"name": "Sturm", "color": Color("f2cf3b")},
	"licht": {"name": "Licht", "color": Color("f3a6d0")},
}


## 1 anfällig, -1 widersteht, 0 normal.
static func effect(element: String, weak: Array, resist: Array) -> int:
	if weak.has(element):
		return 1
	return -1 if resist.has(element) else 0


static func factor(p_effect: int) -> float:
	if p_effect > 0:
		return WEAK_FACTOR
	return RESIST_FACTOR if p_effect < 0 else 1.0
