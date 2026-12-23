class_name Hub
extends CanvasLayer
## Lager zwischen den Kämpfen: Titelbild, Tal mit dem Team, fünf Hauptwege und ihre Fenster.

signal battle_requested
signal profile_changed
signal quit_requested

var profile: Profile
## Karte und Prüfungsmodus für den nächsten Kampf.
var selected_map: String = MapData.DEFAULT_ID
var selected_moonlight: bool = false
var rng := RandomNumberGenerator.new()
## Vor dem ersten Öffnen abschaltbar, etwa für Bildläufe ohne Titelbild.
var show_title: bool = true
var lager: TalLager
var title: TalTitle
var backdrop: TalBackdrop
var guide: TalGuide

var _notice: PanelContainer
var _notice_label: Label
var _known_rank: int = 0
var _guide_tick: float = 0.0
var _root: Control
var _screens: Control
var _fade: ColorRect
var _leaving: bool = false


func _init() -> void:
	layer = 5
	visibility_changed.connect(_on_visibility_changed)


func open(p_profile: Profile, message: String = "") -> void:
	profile = p_profile
	TalSession.profile = profile
	visible = true
	_leaving = false
	_build()
	close_screens()
	backdrop.set_active(true)
	backdrop.set_team(profile)
	lager.refresh(profile, false)
	lager.show_message("")
	_restore_map()
	_known_rank = AccountLevel.level(profile)
	_notice.visible = false
	var result := TalSession.take_result()
	if not result.is_empty():
		var next_unlocked := String(result.get("next_map", ""))
		# Beim ersten Sieg weiter zur nächsten Karte, auch wenn sie schon offen war.
		var first_clear := int(result.get("stars", 0)) > 0 and int(result["new_stars"]) == int(result["stars"])
		if not next_unlocked.is_empty() and (first_clear or not (result.get("new_maps", []) as Array).is_empty()):
			select_map(next_unlocked)
		result["rank"] = AccountLevel.progress(profile)
		show_result(result)
	elif show_title:
		_show_title()
	else:
		lager.show_message(message)
		_focus_battle()
	show_title = false
	_fade_from_dark()
	refresh_guide()


## Öffnet einen der fünf Hauptwege.
func open_way(way: String) -> Control:
	if title != null or _leaving or _screens.get_child_count() > 0:
		return null
	match way:
		"kampf":
			return open_maps()
		"monster":
			return open_monsters("")
		"beschwoeren":
			var summon := TalSummonScreen.new(profile, rng)
			summon.changed.connect(_changed)
			return _push(summon)
		"truhe":
			var chest := TalChestScreen.new(profile)
			chest.changed.connect(_changed)
			return _push(chest)
		"forschung":
			var research := TalResearchScreen.new(profile)
			research.changed.connect(_changed)
			return _push(research)
	return null


func open_monsters(id: String) -> TalMonsterScreen:
	var screen := TalMonsterScreen.new(profile)
	screen.changed.connect(_changed)
	screen.evolved.connect(play_evolution)
	_push(screen)
	if not id.is_empty():
		screen.select(id)
	return screen


func open_quests() -> TalQuestScreen:
	if title != null or _leaving or _screens.get_child_count() > 0:
		return null
	if not AccountLevel.is_unlocked(profile, "aufgaben"):
		lager.show_message(tr("Aufgaben gibt es ab Rang %d.") % AccountLevel.required_level("aufgaben"))
		return null
	var screen := TalQuestScreen.new(profile)
	screen.changed.connect(_changed)
	_push(screen)
	if TutorialGuide.notify(profile, "quests_opened"):
		_changed()
	return screen


func open_maps() -> TalMapScreen:
	if title != null or _leaving or _screens.get_child_count() > 0:
		return null
	var screen := TalMapScreen.new(profile, selected_map)
	screen.chosen.connect(select_map)
	screen.changed.connect(_changed)
	screen.team_requested.connect(func() -> void: _open_team_from_map(screen))
	screen.battle_started.connect(func(id: String, is_moonlight: bool) -> void:
		select_map(id)
		selected_moonlight = is_moonlight
		start_battle())
	if is_inside_tree():
		get_tree().call_group("klang", "play_map")
	_push(screen)
	refresh_guide()
	return screen


func _open_team_from_map(map_screen: TalMapScreen) -> TalMonsterScreen:
	map_screen.visible = false
	var monsters := TalMonsterScreen.new(profile)
	monsters.changed.connect(_changed)
	monsters.evolved.connect(play_evolution)
	monsters.closed.connect(func() -> void:
		if is_instance_valid(map_screen):
			map_screen.visible = true
			map_screen.refresh())
	_screens.add_child(monsters)
	return monsters


func open_event() -> TalEventScreen:
	if title != null or _leaving or _screens.get_child_count() > 0:
		return null
	if Events.current(profile, GameClock.now()).is_empty():
		return null
	var screen := TalEventScreen.new(profile)
	screen.changed.connect(_changed)
	_push(screen)
	# Wochenwechsel und Gutschrift sichern.
	_changed()
	return screen


## Karte für den nächsten Kampf; gesperrte werden abgelehnt.
func select_map(id: String) -> bool:
	if not CampaignProgress.is_unlocked(profile, id):
		return false
	selected_map = id
	selected_moonlight = false
	TalSettings.set_value("karte", id)
	lager.show_map(id)
	return true


func open_settings() -> TalSettingsScreen:
	var screen := TalSettingsScreen.new()
	screen.quit_pressed.connect(func() -> void: quit_requested.emit())
	_push(screen)
	return screen


func play_evolution(id: String, from_stage: int, to_stage: int) -> TalEvolution:
	var scene := TalEvolution.new(id, from_stage, to_stage, int(profile.monsters[id]["level"]))
	_screens.add_child(scene)
	return scene


func show_result(result: Dictionary) -> TalResultScreen:
	var screen := TalResultScreen.new(result)
	screen.again_pressed.connect(start_battle)
	screen.campaign_pressed.connect(func() -> void: open_maps.call_deferred())
	screen.next_map_pressed.connect(func(next_id: String) -> void:
		if select_map(next_id):
			start_battle())
	_push(screen)
	return screen


## Das oberste offene Fenster, sonst null.
func current_screen() -> Control:
	var count := _screens.get_child_count() if _screens != null else 0
	return _screens.get_child(count - 1) as Control if count > 0 else null


func close_screens() -> void:
	if _screens != null:
		TalUi.clear(_screens)


## Blendet ab und meldet den Aufbruch.
func start_battle() -> void:
	if _leaving:
		return
	_leaving = true
	guide.show_step({})
	if not is_inside_tree():
		battle_requested.emit()
		return
	_fade.visible = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.28)
	tween.tween_callback(func() -> void: battle_requested.emit())


func _build() -> void:
	if _root != null:
		return
	TalSettings.apply_audio()
	TalSettings.apply_window()
	_root = Control.new()
	_root.theme = TalTheme.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_root)
	add_child(_root)
	backdrop = TalBackdrop.new()
	_root.add_child(backdrop)
	lager = TalLager.new(backdrop)
	lager.way_chosen.connect(open_way)
	lager.monster_chosen.connect(func(id: String) -> void:
		if _screens.get_child_count() == 0:
			open_monsters(id))
	lager.settings_pressed.connect(func() -> void: open_settings())
	lager.quests_pressed.connect(func() -> void: open_quests())
	lager.map_pressed.connect(func() -> void: open_maps())
	lager.event_pressed.connect(func() -> void: open_event())
	lager.quit_pressed.connect(func() -> void: quit_requested.emit())
	_root.add_child(lager)
	_screens = Control.new()
	_screens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TalUi.full(_screens)
	_screens.child_exiting_tree.connect(func(_child: Node) -> void: _on_screen_closed.call_deferred())
	_root.add_child(_screens)
	_build_overlays()
	_fade = ColorRect.new()
	_fade.color = Color(0.06, 0.035, 0.02, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.visible = false
	TalUi.full(_fade)
	_root.add_child(_fade)
	_listen_for_back()


## Die Zurück-Taste (Autoload "Platform", falls vorhanden) braucht beim ersten Druck eine Antwort.
func _listen_for_back() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var platform := tree.root.get_node_or_null(NodePath("Platform")) if tree != null else null
	if platform != null and platform.has_signal("back_pressed"):
		platform.connect("back_pressed", _on_back_pressed)


func _on_back_pressed(confirmed: bool) -> void:
	if not confirmed and visible and lager.visible:
		lager.show_message("Noch einmal für Zurück")


func _push(screen: Control) -> Control:
	# Hinter einem Fenster braucht das Lager weder Knöpfe noch Schilder.
	lager.visible = false
	_screens.add_child(screen)
	return screen


func _on_screen_closed() -> void:
	# Beim Aufbruch in den Kampf darf kein verdeckter Knopf den Tastaturfokus bekommen.
	if not visible or _screens.get_child_count() > 0:
		return
	if title != null:
		TalUi.focus(title.play_button)
		return
	lager.visible = true
	backdrop.set_team(profile)
	lager.refresh(profile, true)
	if is_inside_tree():
		get_tree().call_group("klang", "play_hub")
	_focus_battle()


func _show_title() -> void:
	title = TalTitle.new()
	lager.visible = false
	title.play_pressed.connect(func() -> void:
		title = null
		lager.visible = true
		lager.refresh(profile, false)
		TalUi.appear(lager)
		_focus_battle())
	title.settings_pressed.connect(func() -> void:
		var screen := TalSettingsScreen.new()
		screen.quit_pressed.connect(func() -> void: quit_requested.emit())
		_screens.add_child(screen))
	title.quit_pressed.connect(func() -> void: quit_requested.emit())
	_root.add_child(title)
	# Fenster (Einstellungen) liegen über dem Titelbild.
	_root.move_child(title, _screens.get_index())


func _focus_battle() -> void:
	if lager != null and lager.visible:
		TalUi.focus(lager.buttons["kampf"])


func _changed() -> void:
	profile_changed.emit()
	_announce_rank()
	refresh_guide()


## Über allen Fenstern: Meldung beim Rangaufstieg und die Führung.
func _build_overlays() -> void:
	var top := TalUi.vbox(0)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 112
	_root.add_child(top)
	_notice = TalUi.panel("Pergament")
	_notice.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice.visible = false
	_notice_label = TalUi.label("", "Tinte", TalTheme.SCHRIFT_KNOPF)
	_notice.add_child(_notice_label)
	top.add_child(_notice)
	guide = TalGuide.new()
	guide.confirmed.connect(func() -> void:
		TutorialGuide.notify(profile, "weiter")
		_changed())
	guide.skipped.connect(func() -> void:
		TutorialGuide.skip(profile)
		_changed())
	_root.add_child(guide)


func _announce_rank() -> void:
	var rank := AccountLevel.level(profile)
	if rank <= _known_rank:
		return
	var news := TalInfo.unlocked_between(_known_rank, rank)
	_known_rank = rank
	_notice_label.text = tr("Rang %d erreicht!") % rank + ("" if news.is_empty() else " " + tr("Neu: %s") % ", ".join(news))
	_notice.visible = true
	_notice.modulate.a = 1.0
	lager.refresh(profile, true)
	if not is_inside_tree():
		return
	TalUi.appear(_notice)
	var tween := _notice.create_tween()
	tween.tween_interval(4.0)
	tween.tween_property(_notice, "modulate:a", 0.0, 0.6)
	tween.tween_callback(_notice.hide)


## Unter der oberen Leiste (und unter Meldungen, solange welche stehen).
func _guide_strip() -> Rect2:
	if not is_inside_tree():
		return Rect2()
	var origin := guide.global_position
	var bar := lager.top_bar.get_global_rect()
	var below := bar.end.y
	for panel: Control in [lager.toast_panel(), _notice]:
		if panel.is_visible_in_tree():
			below = maxf(below, panel.get_global_rect().end.y)
	return TalGuide.strip(guide.size, bar.position.x - origin.x, bar.end.x - origin.x, below - origin.y + 10.0)


## In Fenstern: neben dem Titel.
func _header_strip(screen: TalScreen) -> Rect2:
	if not is_inside_tree():
		return Rect2()
	var origin := guide.global_position
	var heading := screen.heading.get_global_rect()
	return TalGuide.strip(guide.size, heading.end.x - origin.x, screen.header_limit.get_global_rect().position.x - origin.x, screen.header.get_global_rect().position.y - origin.y)


## Der fällige Schritt der Führung, passend zum offenen Fenster.
func refresh_guide() -> void:
	if guide == null or profile == null:
		return
	var screen := current_screen()
	if not visible or title != null or _leaving:
		guide.show_step({})
		return
	var step := TutorialGuide.current(profile, "lager")
	var focus := String(step.get("focus", ""))
	var target: Control = null
	if screen == null:
		match focus:
			"knopf_kampf":
				target = lager.buttons["kampf"]
			"knopf_level":
				target = lager.buttons["monster"]
			"knopf_beschwoeren":
				target = lager.buttons["beschwoeren"]
			"knopf_aufgaben":
				target = lager.quest_button
	elif screen is TalMapScreen and focus == "knopf_kampf":
		target = (screen as TalMapScreen).fight_button
	elif screen is TalMonsterScreen and focus == "knopf_level":
		target = (screen as TalMonsterScreen).level_button
	elif screen is TalSummonScreen and focus == "knopf_beschwoeren" and (screen as TalSummonScreen).last_result.is_empty():
		target = (screen as TalSummonScreen).summon_button
	else:
		step = {}
	if screen == null:
		guide.dock = _guide_strip()
	elif screen is TalMapScreen:
		guide.dock = TalGuide.strip(guide.size, 360.0, 1085.0, 610.0)
	elif screen is TalScreen and (screen as TalScreen).header_limit != null:
		guide.dock = _header_strip(screen as TalScreen)
	else:
		guide.dock = Rect2()
	var fresh := guide.step_id != String(step.get("id", ""))
	guide.show_step(step, target)
	if fresh and guide.next_button.visible:
		TalUi.focus(guide.next_button)


## Die zuletzt gewählte Karte, sofern sie in diesem Stand offen ist.
func _restore_map() -> void:
	var wanted := String(TalSettings.get_value("karte"))
	selected_map = wanted if CampaignProgress.is_unlocked(profile, wanted) else MapData.DEFAULT_ID
	selected_moonlight = false
	lager.show_map(selected_map)


func _process(delta: float) -> void:
	_guide_tick -= delta
	if _guide_tick <= 0.0:
		_guide_tick = 0.2
		refresh_guide()


func _fade_from_dark() -> void:
	if not is_inside_tree():
		return
	_fade.visible = true
	_fade.color.a = 1.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, 0.45)
	tween.tween_callback(_fade.hide)


## Die Meldung zum Rang ist fertig zusammengesetzt und würde in der alten Sprache stehen bleiben.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _notice != null:
		_notice.visible = false


func _on_visibility_changed() -> void:
	if visible or _root == null:
		return
	close_screens()
	if title != null:
		title.queue_free()
		title = null
	lager.visible = true
	# Im Kampf soll das verdeckte Tal nicht weiter rendern.
	backdrop.set_active(false)
