class_name EnemyUnit
extends RefCounted
## Ein Gegner auf dem Weg. Darstellung und Oberfläche lesen nur.

var id: String
var hp: float
var max_hp: float
var speed: float
var armor: float
var distance: float = 0.0
var path_index: int = 0
var pos: Vector2
var slow: float = 0.0
var slow_left: float = 0.0
var frost_stacks: int = 0
var amber_left: float = 0.0
var amber_bonus: float = 0.0
var anti_heal_left: float = 0.0
var alive: bool = true
## Welle, zu der der Gegner gehört.
var wave: int = 1
var tau: int = 0
var weak: Array = []
var resist: Array = []
var shield: float = 0.0
var max_shield: float = 0.0
## Anteil von max_shield, der je Sekunde nachwächst, sobald shield_wait abgelaufen ist.
var shield_regen: float = 0.0
var shield_wait: float = 0.0
## Anteil von max_hp je Sekunde.
var regen: float = 0.0
var tenacity: float = 0.0
## Festgehalten ("wurzel") oder betäubt ("betaeubt"), solange stun_left > 0.
var stun_left: float = 0.0
var stun_kind: String = ""
var burn_dps: float = 0.0
var burn_left: float = 0.0
var burn_tick: float = 0.0
var burn_source: MonsterUnit
## Zusätzlicher Schadensanteil, solange mark_left > 0.
var mark: float = 0.0
var mark_left: float = 0.0
## Panzerung zertrümmert, solange break_left > 0.
var break_left: float = 0.0
## Meter, die der Gegner noch zurückgespült wird.
var push_left: float = 0.0
var age := 0.0
var wind_factor := 1.0
var exposed := 0.0
var shell_lost := false
var reinforcement_sent := false
var link: EnemyUnit
var link_used := false
var link_left := 0.0
var last_heading := Vector2.ZERO
var dash_left: float = 0.0
var dash_wait: float = 0.0
var heal_wait: float = 0.0
var rush_left := 0.0
var veil_left := 0.0
var cast_wait := 3.2
var cast_left := 0.0
var cast_target := Vector2.ZERO
## Wächter haben bis zu vier Phasen, normale Gegner bleiben in Phase 0.
var phase: int = 0
var summon_wait: float = 0.0
var breath_wait: float = 0.0
## Zum letzten enemy_damaged: 1 anfällig, -1 widersteht, 0 normal.
var last_effect: int = 0
## Davon vom Schild geschluckt.
var last_absorbed: float = 0.0
## "treffer", "brand" oder "faehigkeit".
var last_kind: String = "treffer"


func is_boss() -> bool:
	return phase > 0


func has_trait(trait_id: String) -> bool:
	return (EnemyCatalog.ALL[id].get("traits", []) as Array).has(trait_id)


## Aktuelles Tempo in m/s mit Verlangsamung, Sprint und Betäubung.
func current_speed() -> float:
	if stun_left > 0.0 or push_left > 0.0:
		return 0.0
	var out := speed * wind_factor
	if rush_left > 0.0:
		out *= 1.9 if id == "nebelhirsch" else 1.38
	if slow_left > 0.0:
		out *= 1.0 - slow
	if dash_left > 0.0:
		out *= float(EnemyCatalog.ALL[id]["dash"]["factor"])
	if phase > 0:
		out *= float(EnemyCatalog.ALL[id]["phases"][phase - 1]["speed"])
	return out
