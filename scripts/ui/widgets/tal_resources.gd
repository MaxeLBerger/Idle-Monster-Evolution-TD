class_name TalResources
extends HBoxContainer
## Die drei Vorräte des Lagers: Gold, Essenz, Kristalle.

var gold: TalCounter
var essence: TalCounter
var crystals: TalCounter


func _init() -> void:
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold = TalCounter.new("gold", "Gold: für Levelaufstiege")
	essence = TalCounter.new("essence", "Essenz: für Verwandlungen")
	crystals = TalCounter.new("crystal", "Kristalle: für Beschwörungen")
	for c: TalCounter in [gold, essence, crystals]:
		add_child(c)


func refresh(p: Profile, animate: bool = true) -> void:
	gold.set_value(p.gold, animate)
	essence.set_value(p.essence, animate)
	crystals.set_value(p.crystals, animate)
