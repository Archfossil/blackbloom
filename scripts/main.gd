extends Node
## Top-level flow: title -> node chart -> node -> node chart -> ... -> extraction or death.

const CONTROLS_TEXT: Array[String] = [
	"Left stick / WASD | Move",
	"Right stick / mouse | Camera. Locked on: set your guard (High, Left, Right, Low)",
	"LT / Tab | Lock on (LT is a hold, Tab toggles)",
	"RB / left click | Light attack from your current guard",
	"RT / right click | Heavy attack. Just before a blow lands, guard matching: parry",
	"X, Y / Q, R | Special attacks. Mage and Ranger: X switches between melee and ranged",
	"B / Space | Dodge. During your own heavy wind-up: feint. In menus, B / Esc goes back",
	"A / E | Swap target in a fight. Otherwise interact, parley, or signal your partner",
	"Hold A / E | Disarm a spotted trap, open chests, raise the fallen, use doors",
	"D-Pad / 1-4 | Abilities. Hold LB / Alt for four more",
	"L3 / Shift | Sprint (loud)",
	"R3 / C | Crouch: hooded lantern, quiet feet",
	"View / V | Swap hero",
]

var _world := Node.new()
var _ui := CanvasLayer.new()
var _level: NodeLevel
var _pause_menu: MenuScreen


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	add_child(_ui)
	show_title()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and _level:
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
		["Descend", choose_hero],
		["Controls", show_controls],
		["Quit", get_tree().quit],
	]))


func choose_hero() -> void:
	_clear()
	_show_roster("Who are you?", Characters.DATA.keys(), choose_partner, show_title)


func choose_partner(lead: String) -> void:
	_clear()
	var others: Array = Characters.DATA.keys().filter(func(id: String) -> bool: return id != lead)
	_show_roster("Who goes with the %s?" % Characters.DATA[lead].name, others, func(partner: String) -> void: begin(lead, 0, partner), choose_hero)


func _show_roster(heading: String, ids: Array, pick: Callable, back: Callable) -> void:
	var lines: Array[String] = []
	var entries: Array = []
	for id: String in ids:
		lines.append("%s | %s" % [Characters.DATA[id].name, Characters.DATA[id].blurb])
		entries.append([Characters.DATA[id].name, pick.bind(id)])
	entries.append(["Random", func() -> void: pick.call(ids.pick_random())])
	entries.append(["Back", back])
	_ui.add_child(MenuScreen.create(heading, lines, entries, back))


func show_controls() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Controls", CONTROLS_TEXT, [["Back", show_title]], show_title))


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
	_ui.add_child(MenuScreen.create("Leave the dungeon?", ["You walk out with %d coin and %d relics. This ends the run." % [Run.coins, Run.relics]], [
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
	_level = NodeLevel.new()
	_level.setup(Run.map.nodes[id])
	_level.finished.connect(_on_node_finished.bind(id))
	_level.retreated.connect(_on_retreated.bind(id))
	_level.party_lost.connect(_on_party_lost)
	_level.parley_requested.connect(_on_parley)
	var hud := Hud.new()
	hud.level = _level
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(hud)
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


func resume() -> void:
	get_tree().paused = false
	if _pause_menu:
		_pause_menu.queue_free()
		_pause_menu = null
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


func _on_node_finished(secured: bool, id: int) -> void:
	Run.map.nodes[id].status = DungeonMap.Status.SECURED if secured else DungeonMap.Status.BYPASSED
	Run.current_id = id
	show_map.call_deferred()


## Back out the way you came: you stay on the node you entered from.
func _on_retreated(secured: bool, id: int) -> void:
	if secured:
		Run.map.nodes[id].status = DungeonMap.Status.SECURED
	show_map.call_deferred()


func _on_party_lost() -> void:
	_end.call_deferred("The dark keeps you", ["The Bloom has new soil.", "Lost: %d coin, %d relics." % [Run.coins, Run.relics], "What you learned of their tongues stays with you."])


func _on_extract() -> void:
	_end.call_deferred("Daylight", ["You walk out with %d coin and %d relics." % [Run.coins, Run.relics], "Haul value: %d. Reached depth %d." % [Run.haul_value(), Run.depth]])


func _end(heading: String, lines: Array[String]) -> void:
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create(heading, lines, [["Back to the surface", show_title]], show_title))


func _clear() -> void:
	for child in _ui.get_children():
		_ui.remove_child(child)
		child.queue_free()
	_pause_menu = null
	if _level:
		_world.remove_child(_level)
		_level.queue_free()
		_level = null


func _mouse(captured: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
