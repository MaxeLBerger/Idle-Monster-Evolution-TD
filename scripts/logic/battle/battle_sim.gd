class_name BattleSim
extends RefCounted
## Deterministische Kampfsimulation ohne Knoten. Darstellung und Klang hören nur auf die Signale.
## Beschreibung aller Signale und Felder: docs/anschluesse/kampf.md

signal monster_placed(monster: MonsterUnit)
signal monster_upgraded(monster: MonsterUnit)
signal monster_removed(monster: MonsterUnit)
signal monster_attacked(monster: MonsterUnit, target: EnemyUnit, victims: Array)
signal enemy_spawned(enemy: EnemyUnit)
signal enemy_damaged(enemy: EnemyUnit, amount: float, source: MonsterUnit)
signal enemy_died(enemy: EnemyUnit)
signal enemy_leaked(enemy: EnemyUnit)
signal wave_started(wave: int)
signal wave_cleared(wave: int, gold: int)
signal battle_lost(wave: int)
signal resources_changed

signal wave_modified(wave: int, modifiers: Array)
signal wave_called_early(wave: int, bonus: int)
signal campaign_cleared(wave: int)
signal priority_changed(monster: MonsterUnit)
signal ability_ready(monster: MonsterUnit)
## targets sind EnemyUnits, bei Segen MonsterUnits.
signal ability_used(monster: MonsterUnit, ability: String, at: Vector2, targets: Array)
## status: "wurzel", "betaeubt", "brand", "markiert", "panzerbruch", "rueckstoss"
signal status_applied(enemy: EnemyUnit, status: String, seconds: float)
signal shield_broken(enemy: EnemyUnit)
signal shield_restored(enemy: EnemyUnit)
signal enemy_healed(enemy: EnemyUnit, amount: float, healer: EnemyUnit)
signal enemy_split(parent: EnemyUnit, children: Array)
signal enemy_dashed(enemy: EnemyUnit, seconds: float)
signal guardian_warning(boss: EnemyUnit)
signal guardian_cast(boss: EnemyUnit, targets: PackedVector2Array)
signal guardian_interrupted(boss: EnemyUnit)
signal boss_phase_changed(boss: EnemyUnit, phase: int)
signal boss_summoned(boss: EnemyUnit, minions: Array)
signal boss_breath(boss: EnemyUnit, monsters: Array, seconds: float)
signal life_restored(amount: int)
signal rubble_cleared(slot: int)
signal hazard_triggered(kind: String)

const START_LIVES := 20
const START_TAU := 240
const MAX_BOOST := 5
const BOOST_DAMAGE := 0.5
const SELL_SHARE := 0.6
const SLOW_SECONDS := 1.6
const MARK_SECONDS := 2.4
const ATTACK_BURN_SECONDS := 2.5
const SUNDER_SHIELD_BONUS := 0.5
const CHAIN_RADIUS := 2.4
const FROST_TRIGGER := 4
const FROST_SHATTER_BONUS := 0.35
const FROST_STUN_SECONDS := 1.5
const AMBER_SECONDS := 3.5
const ANTI_HEAL_SECONDS := 3.5
const RAMP_MAX := 6
const GEYSER_PERIOD := 8.0
## So viele Wellen dürfen durch vorzeitiges Rufen gleichzeitig laufen.
const MAX_OPEN_WAVES := 3
const SHIELD_PAUSE := 3.0
const BURN_STEP := 0.5
const PUSH_SPEED := 7.0
const MEND_COST := 100
const MEND_STEP := 60

var map: MapData
## id -> {"stage": int, "level": int}
var team: Dictionary
var damage_bonus: float = 1.0
## Anteil der Wartezeit von Fähigkeiten (Forschung), 1 = unverändert. Vor dem Aufstellen setzen.
var cooldown_factor: float = 1.0
var monsters: Dictionary = {}
var enemies: Array[EnemyUnit] = []
var lives: int = START_LIVES
var tau: int = START_TAU
var wave: int = 0
var waves_cleared: int = 0
var gold_earned: int = 0
var kills: int = 0
## Besiegte Wächter: zählt nur, was wirklich gefallen ist.
var boss_kills: int = 0
var wave_active: bool = false
var lost: bool = false
## Bestimmt die Besonderheiten der Endloswellen. Vor der ersten Welle setzen.
var modifier_seed: int = 0
## Gestartete, noch nicht besiegte Wellen.
var open_waves: Array[int] = []
## Wie oft die Quelle schon mit Tau gestärkt wurde.
var mends: int = 0
## Kampfregel des Wochenereignisses, siehe set_rule. {} heißt keine.
var rule: Dictionary = {}
## Aktives Quell-Relikt für diesen Kampf, "" wenn keines ausgerüstet ist.
var relic_id: String = ""
## Mondlicht-Prüfung (schwerer Modus).
var moonlight: bool = false
## Noch blockierte Geröll-Bauplätze.
var rubble_slots: Array[int] = []
## Aktuell verstärkter Bauplatz auf der Sternenwarte (-1 sonst).
var star_slot: int = -1
## Mondphase (0 = Silbermond Tempo, 1 = Vollmond Fähigkeiten).
var moon_phase: int = 0
## Alle in diesem Kampf begegneten Gegner-IDs (für die Tal-Chronik).
var seen_enemies: Array[String] = []

## Einträge: [Zeitpunkt, Gegner-ID, Welle, Pfad-Index]
var _queue: Array = []
var _clock: float = 0.0
var _hazard_timer: float = 0.0
var _healed_waves: Array[int] = []
var _campaign_done: bool = false


func _init(p_map: MapData, p_team: Dictionary, p_damage_bonus: float = 1.0) -> void:
	map = p_map
	team = p_team
	damage_bonus = p_damage_bonus
	for slot_key: Variant in map.special_slots:
		var s := int(slot_key)
		var info: Dictionary = map.special_slots[slot_key]
		if String(info.get("kind", "")) == "rubble":
			rubble_slots.append(s)


## Rüstet ein Quell-Relikt vor Kampfbeginn aus.
func set_relic(p_id: String) -> bool:
	if wave > 0 or not monsters.is_empty():
		return false
	if not p_id.is_empty() and not RelicCatalog.ALL.has(p_id):
		return false
	relic_id = p_id
	var eff := _relic_effect()
	if eff.has("start_tau"):
		tau += int(eff["start_tau"])
		resources_changed.emit()
	return true


func _relic_effect() -> Dictionary:
	return RelicCatalog.effect(relic_id)


func is_rubble(slot: int) -> bool:
	return rubble_slots.has(slot)


func rubble_cost(slot: int) -> int:
	if not is_rubble(slot):
		return 0
	return int(map.slot_special(slot).get("cost", 85))


func clear_rubble(slot: int) -> bool:
	var cost := rubble_cost(slot)
	if lost or cost <= 0 or tau < cost:
		return false
	tau -= cost
	rubble_slots.erase(slot)
	rubble_cleared.emit(slot)
	resources_changed.emit()
	return true


## Zusätzliche Regel für diesen Kampf, nur vor dem ersten Aufstellen. Schlüssel wie im
## ModifierCatalog: "hp", "speed", "count", "tau" (Faktoren), "armor" (Zuschlag); dazu "cooldown"
## (Faktor auf die Ladezeit der Fähigkeiten), "start_tau" (Zuschlag) und "name" für die Anzeige.
func set_rule(p_rule: Dictionary) -> bool:
	if wave > 0 or not monsters.is_empty():
		return false
	rule = p_rule.duplicate()
	tau = START_TAU + int(rule.get("start_tau", 0))
	resources_changed.emit()
	return true


## Ladezeit einer Fähigkeit mit Kampfregel, Mondphase und Forschung.
func ability_cooldown(ability: String) -> float:
	var moon := 0.8 if map.hazard == "mondphase" and moon_phase == 1 else 1.0
	return float(AbilityCatalog.ALL[ability]["cooldown"]) * float(rule.get("cooldown", 1.0)) * cooldown_factor * moon


# --- Aufstellen ---------------------------------------------------------------

func is_placed(id: String) -> bool:
	return monsters.values().any(func(m: MonsterUnit) -> bool: return m.id == id)


func can_place(id: String, slot: int) -> bool:
	if lost or not team.has(id) or monsters.has(slot) or slot < 0 or slot >= map.slots.size() or is_rubble(slot):
		return false
	return not is_placed(id) and tau >= int(MonsterCatalog.ALL[id]["cost"])


func place(id: String, slot: int) -> MonsterUnit:
	if not can_place(id, slot):
		return null
	var m := MonsterUnit.new()
	m.id = id
	m.stage = int(team[id]["stage"])
	m.level = int(team[id]["level"])
	m.slot = slot
	m.pos = map.slots[slot]
	m.stats = MonsterCatalog.stats(id, m.stage, m.level)
	m.spent = int(m.stats["cost"])
	m.ability = AbilityCatalog.for_monster(id, m.stage)
	if not m.ability.is_empty():
		m.ability_total = ability_cooldown(m.ability)
		m.ability_left = m.ability_total * 0.5
	tau -= m.spent
	monsters[slot] = m
	monster_placed.emit(m)
	resources_changed.emit()
	return m


func upgrade_cost(slot: int) -> int:
	var m: MonsterUnit = monsters.get(slot)
	if m == null or m.boost >= MAX_BOOST:
		return 0
	return int(m.stats["cost"]) * m.boost


func upgrade(slot: int) -> bool:
	var cost := upgrade_cost(slot)
	if cost <= 0 or tau < cost or lost:
		return false
	var m: MonsterUnit = monsters[slot]
	tau -= cost
	m.spent += cost
	m.boost += 1
	monster_upgraded.emit(m)
	resources_changed.emit()
	return true


func sell(slot: int) -> bool:
	var m: MonsterUnit = monsters.get(slot)
	if m == null:
		return false
	monsters.erase(slot)
	tau += int(m.spent * SELL_SHARE)
	monster_removed.emit(m)
	resources_changed.emit()
	return true


func set_priority(slot: int, priority: MonsterUnit.Priority) -> bool:
	var m: MonsterUnit = monsters.get(slot)
	if m == null:
		return false
	m.priority = priority
	priority_changed.emit(m)
	return true


func cycle_priority(slot: int) -> bool:
	var m: MonsterUnit = monsters.get(slot)
	if m == null:
		return false
	return set_priority(slot, ((m.priority + 1) % MonsterUnit.Priority.size()) as MonsterUnit.Priority)


func set_autocast(slot: int, on: bool) -> void:
	var m: MonsterUnit = monsters.get(slot)
	if m != null:
		m.autocast = on


func can_cast(slot: int) -> bool:
	var m: MonsterUnit = monsters.get(slot)
	return m != null and not lost and wave_active and not m.ability.is_empty() \
		and m.ability_left <= 0.0 and m.daze_left <= 0.0


## Fähigkeit von Hand auslösen. false, wenn nicht bereit oder kein lohnendes Ziel da ist.
func cast_ability(slot: int) -> bool:
	return can_cast(slot) and _cast(monsters[slot], false)


## Tau-Preis für einen Lebenspunkt der Quelle, 0 wenn sie voll ist.
func mend_cost() -> int:
	return 0 if lives >= START_LIVES or lost else MEND_COST + MEND_STEP * mends


func mend() -> bool:
	var cost := mend_cost()
	if cost <= 0 or tau < cost:
		return false
	tau -= cost
	mends += 1
	restore_life(1)
	return true


# --- Wellen -------------------------------------------------------------------

## Auch während einer Welle erlaubt, sobald deren Gegner alle erschienen sind.
func can_start_wave() -> bool:
	if lost:
		return false
	return not wave_active or (_queue.is_empty() and open_waves.size() < MAX_OPEN_WAVES)


func can_call_early() -> bool:
	return wave_active and can_start_wave()


## Tau, das der vorgezogene Start der nächsten Welle jetzt brächte.
func early_bonus() -> int:
	if not can_call_early():
		return 0
	var base := 10 + wave * 2 + mini(enemies.size(), 20) * 2
	return int(round(base * float(_relic_effect().get("early_tau", 1.0))))


func start_wave() -> bool:
	if not can_start_wave():
		return false
	var early := wave_active
	var bonus := early_bonus()
	if not early:
		_clock = 0.0
		_queue.clear()
	wave += 1
	wave_active = true
	open_waves.append(wave)
	if map.hazard == "sternenrune" and map.slots.size() > 0:
		star_slot = (wave - 1) % map.slots.size()
		hazard_triggered.emit("sternenrune")
	if map.hazard == "mondphase":
		@warning_ignore("integer_division")
		moon_phase = ((wave - 1) / 3) % 2
		for m: MonsterUnit in monsters.values():
			if m.ability.is_empty():
				continue
			var fraction := m.ability_left / m.ability_total
			m.ability_total = ability_cooldown(m.ability)
			m.ability_left = m.ability_total * fraction
	var mods := modifiers_for(wave)
	for g: Array in _groups(wave):
		var path_idx := int(g[4]) if g.size() > 4 else 0
		for i in int(g[1]):
			_queue.append([_clock + float(g[3]) + i * float(g[2]), String(g[0]), wave, path_idx])
	_queue.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	wave_started.emit(wave)
	if not mods.is_empty():
		wave_modified.emit(wave, mods)
	if early:
		tau += bonus
		wave_called_early.emit(wave, bonus)
		resources_changed.emit()
	return true


func modifiers_for(wave_nr: int) -> Array[String]:
	if wave_nr <= map.campaign_waves:
		return []
	return ModifierCatalog.for_wave(wave_nr, modifier_seed)


## Vorschau: je Gegnerart {"id", "count", "hp", "shield", "weak", "resist", "traits"}.
func preview_wave(wave_nr: int) -> Array:
	var mods := modifiers_for(wave_nr)
	var hp_scale := CampaignCatalog.map_hp_scale(map.id)
	var hp_fac := WaveCatalog.hp_factor(wave_nr, map.campaign_waves)
	var out: Array = []
	for g: Array in _groups(wave_nr):
		var def: Dictionary = EnemyCatalog.ALL[g[0]]
		var hp := float(def["hp"]) * hp_fac * hp_scale * _factor(mods, "hp")
		out.append({
			"id": g[0], "path": int(g[4]) if g.size() > 4 else 0, "count": int(g[1]), "hp": hp,
			"shield": float(def.get("shield", 0.0)) * hp_fac * hp_scale + hp * _total(mods, "shield"),
			"weak": def.get("weak", []), "resist": def.get("resist", []), "traits": def.get("traits", []),
		})
	return out


func next_wave_preview() -> Array:
	return preview_wave(wave + 1)


func tick(dt: float) -> void:
	if lost or not wave_active:
		return
	_clock += dt
	while not _queue.is_empty() and float(_queue[0][0]) <= _clock:
		var entry: Array = _queue.pop_front()
		var path_idx := int(entry[3]) if entry.size() > 3 else 0
		_spawn(String(entry[1]), int(entry[2]), 0.0, path_idx)
	_tick_hazards(dt)
	_move_enemies(dt)
	if lost:
		return
	_act_monsters(dt)
	_check_waves()


# --- Wirkungen (auch von AbilityEffects benutzt) ------------------------------

## Tatsächliche Reichweite eines gesetzten Monsters mit Bauplatz, Wind und Relikt.
func monster_range(m: MonsterUnit) -> float:
	var reach := float(m.stats["range"])
	var special := map.slot_special(m.slot)
	if not special.is_empty() and _slot_matches(special, m):
		reach *= 1.0 + float(special.get("range_bonus", 0.0))
	if map.hazard == "wind" and m.element() == "sturm":
		reach *= 1.2
	reach *= float(_relic_effect().get("range_bonus", 1.0))
	return reach


## Angriffsschaden mit Stärken, Forschung, Bauplatz-Rune und Aura, noch ohne Element und Panzer.
func attack_damage(m: MonsterUnit) -> float:
	var slot_bonus := 1.0
	var special := map.slot_special(m.slot)
	if not special.is_empty() and _slot_matches(special, m):
		slot_bonus += float(special.get("damage_bonus", 0.0))
	if star_slot == m.slot:
		slot_bonus += 0.35
	return float(m.stats["damage"]) * (1.0 + BOOST_DAMAGE * (m.boost - 1)) * damage_bonus * _aura_bonus(m) * slot_bonus


func _slot_matches(special: Dictionary, m: MonsterUnit) -> bool:
	var elems: Array = special.get("elements", [])
	return elems.is_empty() or elems.has(m.element())


func enemies_within(at: Vector2, radius: float) -> Array:
	return enemies.filter(func(e: EnemyUnit) -> bool: return e.pos.distance_to(at) <= radius)


func monsters_within(at: Vector2, radius: float) -> Array:
	return monsters.values().filter(func(m: MonsterUnit) -> bool: return m.pos.distance_to(at) <= radius)


func pick_target(m: MonsterUnit) -> EnemyUnit:
	var best: EnemyUnit = null
	var best_score := 0.0
	var reach := monster_range(m)
	for e in enemies:
		if e.pos.distance_to(m.pos) > reach:
			continue
		var score := _score(m, e)
		if best == null or score > best_score:
			best = e
			best_score = score
	return best


func damage_enemy(e: EnemyUnit, amount: float, source: MonsterUnit, kind: String = "treffer") -> void:
	if not e.alive:
		return
	var sunder := float(source.stats.get("sunder", 0.0)) if kind == "treffer" else 0.0
	if sunder > 0.0:
		break_armor(e, sunder)
	var eff_amount := amount
	if source.id == "klettling" and (e.slow_left > 0.0 or e.stun_left > 0.0):
		eff_amount *= 1.6
	if e.exposed > 0.0:
		eff_amount *= 1.45
	if e.link != null and e.link.alive and e.link.shield > 0 and e.link_left > 0:
		eff_amount *= 0.48
	# Sonnenstrahl-Anstieg (Zunderling): Folgetreffer auf dasselbe Ziel werden immer stärker.
	if kind == "treffer" and float(source.stats.get("ramp", 0.0)) > 0.0:
		var eid := e.get_instance_id()
		if source.last_target_id == eid:
			source.ramp_hits = mini(source.ramp_hits + 1, RAMP_MAX)
		else:
			source.last_target_id = eid
			source.ramp_hits = 0
		eff_amount *= 1.0 + float(source.stats["ramp"]) * source.ramp_hits
	# Sporenschleier (Sporenflüsterer): reduziert Schaden, solange nicht markiert/enttarnt.
	var cloak := 0.25 if e.veil_left > 0.0 else float(EnemyCatalog.ALL[e.id].get("cloak", 0.0))
	if cloak > 0.0 and not _revealed(e, source) and e.mark_left <= 0.0 and e.anti_heal_left <= 0.0 and source.element() != "licht" \
			and not bool(_relic_effect().get("reveal_spores", false)):
		eff_amount *= 1.0 - cloak
	# Gischt-Zone in der Wasserfallklamm: Sturm und Wasser treffen härter.
	if map.hazard == "gischt" and absf(e.pos.x + 6.0) <= 4.5 and source.element() in ["sturm", "wasser"]:
		eff_amount *= 1.15
	e.last_effect = ElementCatalog.effect(source.element(), e.weak, e.resist)
	e.last_kind = kind
	var rest := eff_amount * ElementCatalog.factor(e.last_effect)
	if e.mark_left > 0.0:
		rest *= 1.0 + e.mark
	var absorbed := 0.0
	if e.shield > 0.0:
		var shield_mult := (1.0 + SUNDER_SHIELD_BONUS if sunder > 0.0 else 1.0) * float(_relic_effect().get("shield_damage", 1.0))
		if source.id == "schuerfling" and kind == "treffer":
			shield_mult *= 2.0
		var shield_hit := rest * shield_mult
		absorbed = minf(e.shield, shield_hit)
		e.shield -= absorbed
		rest = maxf(rest - absorbed / shield_mult, 0.0)
		if e.shield <= 0.0:
			shield_broken.emit(e)
	e.shield_wait = SHIELD_PAUSE
	var dealt := 0.0
	if rest > 0.0:
		var armor := 0.0 if kind == "brand" or e.exposed > 0.0 or e.break_left > 0.0 else e.armor
		dealt = maxf(rest - armor, rest * 0.15)
	# Tiefenfrost-Bruchschaden (Frostling): bei 4 Stapeln friert der Gegner ein und bricht mit +35 %.
	var shatter := false
	if kind == "treffer" and int(source.stats.get("frost", 0)) > 0:
		e.frost_stacks += int(source.stats["frost"])
		if e.frost_stacks >= FROST_TRIGGER:
			e.frost_stacks = 0
			shatter = true
			dealt *= 1.0 + FROST_SHATTER_BONUS
	# Kein Treffer überspringt eine Phase des Nebelfürsten.
	var limit := _phase_limit(e)
	dealt = minf(dealt, e.hp - limit)
	e.hp -= dealt
	e.last_absorbed = absorbed
	source.damage_dealt += dealt + absorbed
	if kind == "treffer" and e.alive:
		if shatter:
			stun_enemy(e, FROST_STUN_SECONDS, "betaeubt")
		var slow := float(source.stats.get("slow", 0.0))
		if slow > 0.0:
			slow_enemy(e, slow, SLOW_SECONDS)
		var mark_bonus := float(source.stats.get("mark", 0.0))
		if mark_bonus > 0.0:
			mark_enemy(e, mark_bonus + 0.05 * (source.stage - 1), MARK_SECONDS)
		var burn_share := float(source.stats.get("burn", 0.0))
		var special := map.slot_special(source.slot)
		if String(special.get("kind", "")) == "forge":
			burn_share = maxf(burn_share, float(special.get("burn_bonus", 0.2)))
		if burn_share > 0.0:
			burn_enemy(e, attack_damage(source) * burn_share, ATTACK_BURN_SECONDS, source)
		var amber := float(source.stats.get("amber", 0.0))
		if String(special.get("kind", "")) == "amber":
			amber = maxf(amber, float(special.get("tau_bonus", 0.2)))
		if amber > 0.0:
			e.amber_left = maxf(e.amber_left, AMBER_SECONDS)
			e.amber_bonus = maxf(e.amber_bonus, amber)
		if bool(source.stats.get("anti_heal", false)):
			e.anti_heal_left = maxf(e.anti_heal_left, ANTI_HEAL_SECONDS)
	enemy_damaged.emit(e, dealt + absorbed, source)
	if e.hp <= 0.0:
		_kill(e)
	elif limit > 0.0 and e.hp <= limit + 0.001:
		_enter_phase(e, e.phase + 1)


func slow_enemy(e: EnemyUnit, amount: float, seconds: float) -> void:
	var strength := amount * (1.0 - e.tenacity)
	var dur := seconds * float(_relic_effect().get("slow_duration", 1.0))
	if strength >= e.slow or e.slow_left <= 0.0:
		e.slow = strength
		e.slow_left = dur


func stun_enemy(e: EnemyUnit, seconds: float, kind: String = "betaeubt") -> void:
	if not e.alive:
		return
	var time := seconds * (1.0 - e.tenacity)
	if time > e.stun_left:
		e.stun_left = time
		e.stun_kind = kind
		status_applied.emit(e, kind, time)
		if kind == "betaeubt" and e.cast_left > 0.0:
			e.cast_left = 0.0
			e.cast_wait = 5.0
			guardian_interrupted.emit(e)


func burn_enemy(e: EnemyUnit, dps: float, seconds: float, source: MonsterUnit) -> void:
	if not e.alive:
		return
	if e.burn_left <= 0.0:
		e.burn_tick = BURN_STEP
	e.burn_dps = maxf(dps, e.burn_dps if e.burn_left > 0.0 else 0.0)
	e.burn_left = maxf(e.burn_left, seconds)
	e.burn_source = source
	status_applied.emit(e, "brand", seconds)


func mark_enemy(e: EnemyUnit, bonus: float, seconds: float) -> void:
	e.mark = maxf(bonus, e.mark if e.mark_left > 0.0 else 0.0)
	e.mark_left = maxf(e.mark_left, seconds)
	status_applied.emit(e, "markiert", seconds)


func break_armor(e: EnemyUnit, seconds: float) -> void:
	e.break_left = maxf(e.break_left, seconds)
	status_applied.emit(e, "panzerbruch", seconds)


func strip_shield(e: EnemyUnit) -> void:
	if e.shield > 0.0:
		e.shield = 0.0
		e.shield_wait = SHIELD_PAUSE
		shield_broken.emit(e)


func push_enemy(e: EnemyUnit, meters: float) -> void:
	var push := minf(meters * (1.0 - e.tenacity), e.distance)
	if push > e.push_left:
		e.push_left = push
		status_applied.emit(e, "rueckstoss", push / PUSH_SPEED)


func restore_life(amount: int) -> void:
	var gain := mini(amount, START_LIVES - lives)
	if gain <= 0:
		return
	lives += gain
	life_restored.emit(gain)
	resources_changed.emit()


## Höchstens ein Lebenspunkt je Welle durch Fähigkeiten.
func restore_life_once_per_wave(amount: int) -> void:
	if lives < START_LIVES and not _healed_waves.has(wave):
		_healed_waves.append(wave)
		restore_life(amount)


# --- Intern -------------------------------------------------------------------

## Besonderheiten der Welle und Kampfregel zusammen.
func _factor(mods: Array, key: String) -> float:
	return ModifierCatalog.factor(mods, key) * float(rule.get(key, 1.0))


func _total(mods: Array, key: String) -> float:
	return ModifierCatalog.total(mods, key) + float(rule.get(key, 0.0))


func _groups(wave_nr: int) -> Array:
	var extra := _factor(modifiers_for(wave_nr), "count")
	var out := CampaignCatalog.wave_groups(map.id, wave_nr)
	for g: Array in out:
		if not EnemyCatalog.is_boss_id(String(g[0])):
			g[1] = int(round(int(g[1]) * extra))
			g[2] = float(g[2]) / extra
	# Im Endlosspiel kommen die Gruppen reihum durch alle offenen Tore.
	if wave_nr > map.campaign_waves and map.path_count() > 1:
		for i in out.size():
			if out[i].size() == 4:
				out[i].append((wave_nr + i) % active_paths(wave_nr))
	return out


func _spawn(id: String, wave_nr: int, distance: float = 0.0, path_idx: int = 0) -> EnemyUnit:
	var def: Dictionary = EnemyCatalog.ALL[id]
	var mods := modifiers_for(wave_nr)
	var hp_scale := CampaignCatalog.map_hp_scale(map.id)
	var hp_fac := WaveCatalog.hp_factor(wave_nr, map.campaign_waves)
	var e := EnemyUnit.new()
	e.id = id
	e.wave = wave_nr
	e.path_index = clampi(path_idx, 0, map.path_count() - 1)
	e.max_hp = float(def["hp"]) * hp_fac * hp_scale * _factor(mods, "hp")
	e.hp = e.max_hp
	e.speed = float(def["speed"]) * _factor(mods, "speed")
	e.armor = float(def["armor"]) + _total(mods, "armor")
	e.tau = int(round(int(def["tau"]) * _factor(mods, "tau")))
	e.weak = def.get("weak", [])
	e.resist = def.get("resist", [])
	e.tenacity = float(def.get("tenacity", 0.0))
	e.max_shield = float(def.get("shield", 0.0)) * hp_fac * hp_scale + e.max_hp * _total(mods, "shield")
	e.shield = e.max_shield
	e.shield_regen = float(def.get("shield_regen", 0.0))
	e.regen = _total(mods, "regen")
	if def.has("dash"):
		e.dash_wait = float(def["dash"]["every"]) * 0.5
	if def.has("heal"):
		e.heal_wait = float(def["heal"]["every"])
	e.distance = distance
	e.pos = map.position_at(distance, e.path_index)
	if def.has("phases"):
		_apply_phase(e, 1)
	if not seen_enemies.has(id):
		seen_enemies.append(id)
	enemies.append(e)
	enemy_spawned.emit(e)
	return e


func _revealed(e: EnemyUnit, source: MonsterUnit) -> bool:
	if source.pos.distance_to(e.pos) <= 2.75:
		return true
	if map.hazard == "sporen":
		for light: Vector2 in MapData.SPORE_LIGHTS:
			if light.distance_to(e.pos) <= 2.4:
				return true
	return false


func active_paths(wave_number: int) -> int:
	if map.id != "urquelle":
		return map.path_count()
	return 3 if wave_number >= 11 else (2 if wave_number >= 5 else 1)


func reinforcement_path(e: EnemyUnit) -> int:
	return (e.path_index + 1) % active_paths(e.wave)


func hazard_time() -> float:
	return _hazard_timer


func _tick_hazards(dt: float) -> void:
	if map.hazard == "wind":
		_hazard_timer = fmod(_hazard_timer + dt, 7.0)
		return
	if map.hazard != "geysir":
		return
	_hazard_timer += dt
	if _hazard_timer < GEYSER_PERIOD:
		return
	_hazard_timer -= GEYSER_PERIOD
	var hit_any := false
	for e: EnemyUnit in enemies:
		if e.alive and e.pos.distance_to(MapData.STEAM_CENTER) <= MapData.STEAM_RADIUS:
			if e.id == "gischtkoloss":
				e.exposed = 2.5
			slow_enemy(e, 0.4, 2.5)
			hit_any = true
	if hit_any:
		hazard_triggered.emit("geysir")


func _move_enemies(dt: float) -> void:
	for e: EnemyUnit in enemies.duplicate():
		if not e.alive:
			continue
		_update_status(e, dt)
		if not e.alive:
			continue
		_update_traits(e, dt)
		if e.push_left > 0.0:
			var step := minf(e.push_left, PUSH_SPEED * dt)
			e.push_left -= step
			e.distance = maxf(e.distance - step, 0.0)
		else:
			e.distance += e.current_speed() * dt
		var end := map.length(e.path_index)
		e.pos = map.position_at(e.distance, e.path_index)
		if e.distance >= end:
			_leak(e)
			if lost:
				return


func _leak(e: EnemyUnit) -> void:
	e.alive = false
	enemies.erase(e)
	lives = maxi(lives - int(EnemyCatalog.ALL[e.id]["lives"]), 0)
	enemy_leaked.emit(e)
	resources_changed.emit()
	if lives == 0:
		lost = true
		wave_active = false
		battle_lost.emit(wave)


func _update_status(e: EnemyUnit, dt: float) -> void:
	e.slow_left = maxf(e.slow_left - dt, 0.0)
	e.stun_left = maxf(e.stun_left - dt, 0.0)
	e.mark_left = maxf(e.mark_left - dt, 0.0)
	e.break_left = maxf(e.break_left - dt, 0.0)
	e.amber_left = maxf(e.amber_left - dt, 0.0)
	e.anti_heal_left = maxf(e.anti_heal_left - dt, 0.0)
	if e.burn_left > 0.0:
		e.burn_left -= dt
		e.burn_tick -= dt
		if e.burn_tick <= 0.0:
			e.burn_tick += BURN_STEP
			damage_enemy(e, e.burn_dps * BURN_STEP, e.burn_source, "brand")
			if not e.alive:
				return
	var heal_mult := 0.25 if e.anti_heal_left > 0.0 else 1.0
	if e.regen > 0.0:
		e.hp = minf(e.hp + e.max_hp * e.regen * heal_mult * dt, e.max_hp)
	if e.shield_regen > 0.0 and e.shield < e.max_shield:
		e.shield_wait = maxf(e.shield_wait - dt, 0.0)
		if e.shield_wait <= 0.0:
			var was_gone := e.shield <= 0.0
			e.shield = minf(e.shield + e.max_shield * e.shield_regen * heal_mult * dt, e.max_shield)
			if was_gone:
				shield_restored.emit(e)


func _tick_family(e: EnemyUnit, dt: float) -> void:
	e.age += dt
	e.veil_left = maxf(0.0, e.veil_left - dt)
	e.rush_left = maxf(0.0, e.rush_left - dt)
	e.exposed = maxf(e.exposed - dt, 0.0)
	if map.hazard == "wind":
		e.wind_factor = 1.35 if _hazard_timer >= 5.0 else 1.0
	if e.link != null:
		e.link_left -= dt
		if e.link_left <= 0 or not e.link.alive or e.link.shield <= 0 or (not e.is_boss() and e.pos.distance_to(e.link.pos) > 5.2):
			e.link = null
	match e.id:
		"basaltkneifer":
			var heading := (map.position_at(e.distance + 0.3, e.path_index) - e.pos).normalized()
			if e.last_heading == Vector2.ZERO:
				e.last_heading = heading
			elif heading.dot(e.last_heading) < 0.72:
				e.exposed = 2.6
				e.last_heading = heading
		"harzschnecke":
			if not e.shell_lost and e.distance > map.length(e.path_index) * 0.75:
				e.shell_lost = true
				e.armor = 0.0
				e.exposed = 3.0
		"kohlenpanzer":
			if fmod(e.age, 6.0) > 4.0:
				e.exposed = 0.10
		"finsterniskern":
			if not e.reinforcement_sent and e.age >= 6.0:
				e.reinforcement_sent = true
				var child := _spawn("wolkenrochen", e.wave, 0.0, reinforcement_path(e))
				child.tau = 1
				hazard_triggered.emit("finsternis")
		"spiegelschwan":
			if not e.link_used and e.shield > 0:
				for ally: EnemyUnit in enemies:
					if ally.id in ["sporenfluesterer", "laternenraeuber"] and ally.link == null and ally.pos.distance_to(e.pos) < 4.0:
						e.link_used = true
						ally.link = e
						ally.link_left = 5.0
						break


func _update_traits(e: EnemyUnit, dt: float) -> void:
	_tick_family(e, dt)
	var def: Dictionary = EnemyCatalog.ALL[e.id]
	if e.dash_left > 0.0:
		e.dash_left = maxf(e.dash_left - dt, 0.0)
	if e.stun_left > 0.0:
		return
	if def.has("dash"):
		e.dash_wait -= dt
		if e.dash_wait <= 0.0:
			e.dash_wait = float(def["dash"]["every"])
			e.dash_left = float(def["dash"]["seconds"])
			enemy_dashed.emit(e, e.dash_left)
	if def.has("heal"):
		e.heal_wait -= dt
		if e.heal_wait <= 0.0:
			e.heal_wait = float(def["heal"]["every"])
			_heal_around(e, def["heal"])
	if e.phase > 0:
		_boss_actions(e, def["phases"][e.phase - 1], dt)


func _heal_around(healer: EnemyUnit, rule: Dictionary) -> void:
	var amount := float(rule["amount"]) * WaveCatalog.hp_factor(healer.wave)
	for e: EnemyUnit in enemies_within(healer.pos, float(rule["radius"])):
		if e == healer or e.hp >= e.max_hp or e.anti_heal_left > 0.0:
			continue
		var gain := minf(amount, e.max_hp - e.hp)
		e.hp += gain
		enemy_healed.emit(e, gain, healer)


func _boss_actions(boss: EnemyUnit, rule: Dictionary, dt: float) -> void:
	GuardianArts.tick(self, boss, dt)
	boss.summon_wait -= dt
	if boss.summon_wait <= 0.0:
		var summon: Dictionary = rule["summon"]
		boss.summon_wait = float(summon["every"])
		var minions: Array = []
		for i in int(summon["count"]):
			var arm := boss.path_index
			var distance := maxf(boss.distance - 0.5 * i, 0.0)
			if boss.id == "nebelfuerst_erwacht":
				arm = boss_arm(boss)
				distance = 0.0
			var minion := _spawn(String(summon["id"]), boss.wave, distance, arm)
			minion.tau = 1
			minions.append(minion)
		boss_summoned.emit(boss, minions)
	if rule.has("breath"):
		boss.breath_wait -= dt
		if boss.breath_wait <= 0.0:
			var breath: Dictionary = rule["breath"]
			boss.breath_wait = float(breath["every"])
			var dazed := monsters_within(boss.pos, float(breath["radius"]))
			for m: MonsterUnit in dazed:
				m.daze_left = maxf(m.daze_left, float(breath["seconds"]))
			if not dazed.is_empty():
				boss_breath.emit(boss, dazed, float(breath["seconds"]))


func _phase_limit(e: EnemyUnit) -> float:
	if e.phase <= 0:
		return 0.0
	var phases: Array = EnemyCatalog.ALL[e.id]["phases"]
	return e.max_hp * float(phases[e.phase]["at"]) if e.phase < phases.size() else 0.0


func _enter_phase(boss: EnemyUnit, phase: int) -> void:
	_apply_phase(boss, phase)
	boss_phase_changed.emit(boss, phase)


func boss_arm(boss: EnemyUnit) -> int:
	return (boss.phase - 1) % active_paths(boss.wave)


func _apply_phase(boss: EnemyUnit, phase: int) -> void:
	var rule: Dictionary = EnemyCatalog.ALL[boss.id]["phases"][phase - 1]
	boss.phase = phase
	if boss.id == "schleierkoenigin" and map.id == "spiegelteich":
		var shore := (phase - 1) % 2
		var distance := boss.distance / map.length(boss.path_index) * map.length(shore)
		var swan := _spawn("spiegelschwan", boss.wave, distance, shore)
		swan.link_used = true
		swan.tau = 1
		boss.link = swan
		boss.link_left = 6.0
	if boss.id == "aschefuerst":
		boss.armor = 0.0 if phase == 2 else float(EnemyCatalog.ALL[boss.id].armor)
	if boss.id == "nebelfuerst_erwacht" and phase == 4:
		boss.shield = 0.0
		boss.max_shield = 0.0
		boss.exposed = 4.0
	boss.weak = rule["weak"]
	boss.resist = rule["resist"]
	boss.summon_wait = float(rule["summon"]["every"]) * 0.5
	if rule.has("breath"):
		boss.breath_wait = float(rule["breath"]["every"]) * 0.4
	if rule.has("shield") and not (boss.id == "nebelfuerst_erwacht" and phase == 4):
		boss.max_shield = boss.max_hp * float(rule["shield"])
		boss.shield = boss.max_shield


func _kill(e: EnemyUnit) -> void:
	e.alive = false
	enemies.erase(e)
	kills += 1
	if EnemyCatalog.is_boss_id(e.id):
		boss_kills += 1
	var gain := e.tau
	if e.amber_left > 0.0 and e.amber_bonus > 0.0:
		gain = int(round(gain * (1.0 + e.amber_bonus)))
	tau += gain
	enemy_died.emit(e)
	resources_changed.emit()
	var def: Dictionary = EnemyCatalog.ALL[e.id]
	if def.has("split"):
		var children: Array = []
		for i in int(def["split"]["count"]):
			children.append(_spawn(String(def["split"]["into"]), e.wave, maxf(e.distance - 0.45 * i, 0.0), e.path_index))
		enemy_split.emit(e, children)


func _aura_bonus(target: MonsterUnit) -> float:
	var best := 0.0
	for m: MonsterUnit in monsters.values():
		var aura := float(m.stats["aura"]) * m.stage
		if m != target and aura > best and m.pos.distance_to(target.pos) <= float(m.stats["range"]):
			best = aura
	return 1.0 + best


func _act_monsters(dt: float) -> void:
	for m: MonsterUnit in monsters.values():
		m.haste_left = maxf(m.haste_left - dt, 0.0)
		if m.daze_left > 0.0:
			m.daze_left = maxf(m.daze_left - dt, 0.0)
			continue
		if not m.ability.is_empty():
			if m.ability_left > 0.0:
				m.ability_left = maxf(m.ability_left - dt, 0.0)
				if m.ability_left <= 0.0:
					ability_ready.emit(m)
			if m.ability_left <= 0.0 and m.autocast:
				_cast(m, true)
		var rate := 1.0 + m.haste if m.haste_left > 0.0 else 1.0
		if map.hazard == "mondphase" and moon_phase == 0:
			rate += 0.15
		if star_slot == m.slot:
			rate += 0.2
		m.cooldown = maxf(m.cooldown - dt * rate, 0.0)
		if m.cooldown > 0.0:
			continue
		var target := pick_target(m)
		if target == null:
			continue
		m.cooldown = float(m.stats["interval"])
		m.attack_count += 1
		var victims: Array = _victims(m, target)
		monster_attacked.emit(m, target, victims)
		var damage := attack_damage(m)
		for e: EnemyUnit in victims:
			damage_enemy(e, damage, m)
		if m.id == "wogling" and m.attack_count % 4 == 0 and target.alive:
			push_enemy(target, 0.75 + 0.25 * m.stage)
		if m.id == "taktling" and m.attack_count % 3 == 0:
			HeroTactics.chime(self, m)


func _cast(m: MonsterUnit, auto: bool) -> bool:
	if not AbilityEffects.cast(self, m, auto):
		return false
	m.ability_left = m.ability_total
	return true


func _score(m: MonsterUnit, e: EnemyUnit) -> float:
	# Der Weg als Nachkommaanteil entscheidet Gleichstände zugunsten des Vordersten.
	var front := e.distance - map.length(e.path_index)
	var ahead := front * 0.0001
	match m.priority:
		MonsterUnit.Priority.LAST:
			return -front
		MonsterUnit.Priority.STRONG:
			return e.hp + e.shield + ahead
		MonsterUnit.Priority.WEAK:
			return -(e.hp + e.shield) + ahead
		MonsterUnit.Priority.FAST:
			return e.current_speed() + ahead
		MonsterUnit.Priority.VULNERABLE:
			return ElementCatalog.effect(m.element(), e.weak, e.resist) * 10000.0 + front
		_:
			return front


func _victims(m: MonsterUnit, target: EnemyUnit) -> Array:
	if m.id == "segling":
		return HeroTactics.lane(self, m, target, 0.49 + m.stage * 0.085)
	var out: Array = [target]
	var volley := int(m.stats.get("volley", 0))
	if volley > 0:
		var reach := monster_range(m)
		var candidates: Array = []
		for e in enemies:
			if e != target and e.pos.distance_to(m.pos) <= reach:
				candidates.append(e)
		candidates.sort_custom(func(a: EnemyUnit, b: EnemyUnit) -> bool: return _score(m, a) > _score(m, b))
		for i in mini(volley + m.stage - 2, candidates.size()):
			out.append(candidates[i])
	var splash := float(m.stats["splash"])
	if m.id == "russling" and m.attack_count % 3 == 0:
		splash = 1.1 + m.stage * 0.23
	if splash > 0.0:
		for e in enemies:
			if not out.has(e) and e.pos.distance_to(target.pos) <= splash:
				out.append(e)
	var chain := int(m.stats["chain"])
	if chain > 0:
		var last := target
		for i in chain - 1 + m.stage:
			var next: EnemyUnit = null
			for e in enemies:
				if not out.has(e) and e.pos.distance_to(last.pos) <= CHAIN_RADIUS:
					next = e
					break
			if next == null:
				break
			out.append(next)
			last = next
	return out


func _check_waves() -> void:
	for w: int in open_waves.duplicate():
		if _queue.any(func(entry: Array) -> bool: return entry[2] == w) \
				or enemies.any(func(e: EnemyUnit) -> bool: return e.wave == w):
			continue
		open_waves.erase(w)
		_clear_wave(w)


func _clear_wave(cleared: int) -> void:
	wave_active = not open_waves.is_empty()
	waves_cleared = wave if open_waves.is_empty() else int(open_waves.min()) - 1
	var gold := 20 + cleared * 8
	gold_earned += gold
	tau += 30 + cleared * 4
	var heal_step := int(_relic_effect().get("heal_every_waves", 0))
	if heal_step > 0 and cleared > 0 and cleared % heal_step == 0:
		restore_life(1)
	wave_cleared.emit(cleared, gold)
	resources_changed.emit()
	if not _campaign_done and waves_cleared >= map.campaign_waves:
		_campaign_done = true
		campaign_cleared.emit(waves_cleared)
