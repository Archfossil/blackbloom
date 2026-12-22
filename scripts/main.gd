extends Node
## Top-level flow: title -> node chart -> node -> node chart -> ... -> extraction or death.

const CONTROLS_TEXT: Array[String] = [
	"Left stick / WASD | Move",
	"Right stick / mouse | Camera. Locked on: set your guard (High, Left, Right, Low)",
	"LT / Tab | Lock on (LT is a hold, Tab toggles). B / F: next target",
	"RB / left click | Light attack from your current guard",
	"RT / right click | Heavy attack. Just before a blow lands, guard matching: parry",
	"X, Y / Q, R | Special attacks. Mage and Ranger: X switches between melee and ranged",
	"A / Space | Dodge. Unlocked with a prompt showing, A interacts instead",
	"Hold B / F | D-Pad / 1-4 orders the party: forward, regroup, retreat, hold. Repeat one to mean it",
	"LB + B / Alt + F | D-Pad / 1-4 picks one hero to order. Down / 3: everyone again",
	"A / E | Interact or parley",
	"Hold A / E | Disarm a spotted trap, open chests, stabilize the fallen, use doors",
	"D-Pad / 1-4 | Abilities. Hold LB / Alt for four more",
	"L3 / Shift | Sprint (loud)",
	"R3 / C | Crouch: hooded lantern, quiet feet",
	"LB + R3 / G | Torch or lantern. A torch is brighter, but takes a hand and can't be hooded",
	"View / V | Swap hero. When you fall you can crawl, or take over someone else",
]

var _world := Node.new()
var _ui := CanvasLayer.new()
var _level: NodeLevel
var _pause_menu: MenuScreen
var _hud: Hud
var _shrine_menu: MenuScreen
var _kneeling: Fighter
var _contract := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	add_child(_ui)
	show_title()


func _process(_delta: float) -> void:
	if _shrine_menu:
		# Trouble gets you off your knees. Esc is both pause and back, so no pausing here.
		if Tension.fighting or not _kneeling.is_up():
			_leave_shrine()
	elif Input.is_action_just_pressed("pause") and _level:
		if _pause_menu:
			resume()
		else:
			pause()
	elif Input.is_action_just_pressed("swap_hero") and _level and _level.ready_to_play and _level.player.enabled and not get_tree().paused:
		_level.swap_hero()


func show_title() -> void:
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create("The Black Bloom", ["Something is flowering under the old road."], [
		["The Harrow Barrow", take_contract.bind("barrow")],
		["The endless dungeon", take_contract.bind("")],
		["Controls", show_controls],
		["Quit", get_tree().quit],
	]))


func take_contract(contract: String) -> void:
	_contract = contract
	choose_hero()


func choose_hero() -> void:
	_clear()
	var choices := Roster.all() + HeroKits.companions()
	var entries: Array = [["Create a character", create_character]]
	for sheet: CharacterSheet in choices:
		entries.append(["%s, %s" % [sheet.name, sheet.job], begin_with.bind(sheet)])
	entries.append(["Random", func() -> void: begin_with(choices.pick_random())])
	entries.append(["Back", show_title])
	var lines: Array[String] = ["Three companions go down with you."]
	if _contract == "barrow":
		lines = ["Steward Venn of Harrow's Ford pays 100 to have the barrow banished.",
			"The dead walk his fields at night. Two farmers went up to look, and never came home.",
			"The town is named for the king who lies there. Three companions go with you."]
	_ui.add_child(MenuScreen.create("Who are you?", lines, entries, show_title))


func create_character() -> void:
	_clear()
	var creator := CreatorScreen.open(choose_hero)
	creator.created.connect(func(sheet: CharacterSheet) -> void:
		Roster.add(sheet)
		begin_with(sheet))
	_ui.add_child(creator)


func begin_with(lead: CharacterSheet, forced_seed := 0) -> void:
	Run.start_party(HeroKits.fill_party(lead), forced_seed, _contract)
	show_map()


func show_controls() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Controls", CONTROLS_TEXT, [["Back", show_title]], show_title))


## Straight in with two ready-made heroes. For tests.
func begin(hero: String, forced_seed := 0, partner := "") -> void:
	Run.start(hero, forced_seed, partner)
	show_map()


func show_map() -> void:
	_clear()
	_mouse(false)
	var chart := MapScreen.new()
	chart.travel.connect(travel_to)
	chart.leave.connect(confirm_extract)
	chart.descend.connect(func() -> void:
		Run.descend()
		show_map())
	_ui.add_child(chart)


func confirm_extract() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Leave the dungeon?", [("You go home unpaid, with %d coin and Treasure worth %d. This ends the run." % [Run.coins, Run.finds_value()]) if Run.contract else ("You walk out with %d coin and %d relics. This ends the run." % [Run.coins, Run.relics])] as Array[String], [
		["Walk out with the haul", _on_extract],
		["Back", show_map],
	], show_map))


func travel_to(id: int) -> void:
	Tension.add(Tension.TRAVEL, "The road takes time")
	if Run.map.nodes[id].status == DungeonMap.Status.SECURED:
		Run.current_id = id
		show_map()
		return
	enter_node(id)


func enter_node(id: int) -> void:
	_clear()
	_mouse(true)
	_level = NodeLevel.open(Run.map.nodes[id])
	_level.finished.connect(_on_node_finished.bind(id))
	_level.retreated.connect(_on_retreated.bind(id))
	_level.party_lost.connect(_on_party_lost)
	_level.parley_requested.connect(_on_parley)
	_level.shrine_requested.connect(_on_shrine)
	_level.rout_requested.connect(_on_rout)
	_hud = Hud.new()
	_hud.level = _level
	_hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(_hud)
	_world.add_child(_level)


func pause() -> void:
	get_tree().paused = true
	_mouse(false)
	_pause_menu = MenuScreen.create("Paused", CONTROLS_TEXT, [
		["Resume", resume],
		["Lock-on: %s" % ("toggle" if Controls.lock_is_toggle else "hold"), _toggle_lock_mode],
		["Abandon the run", _abandon],
	], resume, 0.88)
	_ui.add_child(_pause_menu)
	_hud.hide()  # or its text shows through the menu


## Asked for twice, "Retreat!" becomes a rout. It can't be taken back, so ask, with the safe answer first.
func _on_rout(who: Fighter) -> void:
	get_tree().paused = true
	_mouse(false)
	var lines: Array[String] = ["The others drop everything and sprint for the entrance.", "They won't fight, and won't come back for anyone.", "If you fall after they're out, you're left behind."]
	if who:
		lines = ["%s drops everything and sprints for the entrance." % who.display_name, "No fighting, and no coming back.", "Anyone still inside if the rest of you fall is left behind."]
	_pause_menu = MenuScreen.create("Send %s running?" % who.display_name if who else "Every man for himself?", lines, [
		["No, keep together", resume],
		["Run for it", func() -> void:
			resume()
			_level.squad.rout(who)],
	], resume, 0.8)
	_ui.add_child(_pause_menu)
	_hud.hide()


func resume() -> void:
	get_tree().paused = false
	if _pause_menu:
		_pause_menu.queue_free()
		_pause_menu = null
		_hud.visible = _shrine_menu == null
	_mouse(_level != null and _level.player != null and _level.player.enabled)


func _toggle_lock_mode() -> void:
	Controls.lock_is_toggle = not Controls.lock_is_toggle
	resume()
	pause()


func _abandon() -> void:
	resume()
	show_title()


func _on_parley(session: ParleySession) -> void:
	_mouse(false)
	var window := ParleyWindow.new()
	window.session = session
	window.process_mode = Node.PROCESS_MODE_PAUSABLE
	window.closed.connect(func() -> void: _mouse(_level != null))
	_ui.add_child(window)


func _on_shrine(shrine: Shrine, hero: Fighter) -> void:
	_mouse(false)
	_kneeling = hero
	var lines: Array[String] = ["Take one gift for the next node, and the dungeon gains Omen.", "It spends Omen making new ground more dangerous.", ""]
	var entries: Array = []
	for id: String in shrine.offers():
		var boon: Dictionary = Boons.DATA[id]
		lines.append("%s | %s" % [boon.name, boon.text])
		entries.append(["%s (Omen +%d)" % [boon.name, boon.omen], func() -> void:
			shrine.accept(id)
			_leave_shrine()])
	var hunter: String = Run.nemesis.get("shape", "hound")
	var feeding := not Run.nemesis.is_empty()
	if not Run.nemesis_charges().is_empty():
		lines.append("")
		lines.append(("Or feed %s more of the dungeon's Tension. It grows, and the dungeon calms." if feeding else
			"Or pour the dungeon's Tension into one hunter: %s. The dungeon calms, but it will find you, and it can't be killed for good.") % Nemeses.SHAPES[hunter].name)
		lines.append("The ritual takes ten minutes of your light, and 10 coin a point of Charge.")
	for charge in Run.nemesis_charges():
		entries.append(["%s, Charge %d (Tension -%d, %d coin)" % ["Feed it" if feeding else Nemeses.SHAPES[hunter].ritual, charge, roundi(charge * Nemeses.PER_CHARGE), charge * Nemeses.COIN_PER_CHARGE], func() -> void:
			shrine.call_nemesis(hunter, charge)
			_leave_shrine()])
	entries.append(["Leave it", _leave_shrine])
	_shrine_menu = MenuScreen.create("The shrine", lines, entries, _leave_shrine, 0.8)
	_ui.add_child(_shrine_menu)
	_hud.hide()


func _leave_shrine() -> void:
	if _shrine_menu == null:
		return
	_shrine_menu.queue_free()
	_shrine_menu = null
	_hud.show()
	_level.leave_shrine()
	_mouse(true)


func _on_node_finished(secured: bool, id: int) -> void:
	Run.map.nodes[id].status = DungeonMap.Status.SECURED if secured else DungeonMap.Status.BYPASSED
	Run.current_id = id
	if Run.contract:
		_paid.call_deferred()
		return
	show_map.call_deferred()


## Job done. Selling the Treasure and the steward's cut wait for the town.
func _paid() -> void:
	var pay: int = Run.CONTRACTS[Run.contract].pay
	Run.coins += pay
	var lines: Array[String] = ["The miasma sinks into the hill, and the dead lie down.",
		"Steward Venn counts out %d. You have %d coin, and Treasure worth %d." % [pay, Run.coins, Run.finds_value()]]
	if not Run.finds.is_empty():
		lines.append(", ".join(Run.finds.map(func(f: Dictionary) -> String: return f.name)))
	lines.append_array(_the_dead())
	_end("The barrow is banished", lines)


func _the_dead() -> Array[String]:
	var dead := Run.party.filter(func(m: Dictionary) -> bool: return not m.alive).map(func(m: Dictionary) -> String: return m.data.name)
	var lines: Array[String] = []
	if not dead.is_empty():
		lines.append("The church in town will raise %s." % " and ".join(dead))
	return lines


## Back out the way you came: you stay on the node you entered from.
func _on_retreated(secured: bool, id: int) -> void:
	if secured and not Run.contract:  # a contract is only done when its job is
		Run.map.nodes[id].status = DungeonMap.Status.SECURED
	if Run.contract:
		for member in Run.party:  # you're out in the air, and dread stays behind
			member.dread = 0.0
			member.dread_meter = 0.0
	show_map.call_deferred()


func _on_party_lost() -> void:
	_end.call_deferred("The dark keeps you", ["The Bloom has new soil.", ("Lost: %d coin, and Treasure worth %d." % [Run.coins, Run.finds_value()]) if Run.contract else ("Lost: %d coin, %d relics." % [Run.coins, Run.relics]), "What you learned of their tongues stays with you."])


func _on_extract() -> void:
	var lines: Array[String] = ["You walk out with %d coin and %d relics." % [Run.coins, Run.relics], "Haul value: %d. Reached depth %d." % [Run.haul_value(), Run.depth]]
	if Run.contract:
		lines = ["The barrow is still awake, and Steward Venn keeps his money.", "Haul value: %d." % Run.haul_value()]
	lines.append_array(_the_dead())
	_end.call_deferred("Daylight", lines)


func _end(heading: String, lines: Array[String]) -> void:
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create(heading, lines, [["Back to the surface", show_title]], show_title))


func _clear() -> void:
	for child in _ui.get_children():
		_ui.remove_child(child)
		child.queue_free()
	_pause_menu = null
	_shrine_menu = null
	if _level:
		_world.remove_child(_level)
		_level.queue_free()
		_level = null


func _mouse(captured: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
