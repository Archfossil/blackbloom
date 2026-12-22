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
	"LB + View / I | Open your backpack. Everything you carry has to fit",
]

var _world := Node.new()
var _ui := CanvasLayer.new()
var _level: NodeLevel
var _pause_menu: MenuScreen
var _case: CaseScreen
## The frame the backpack closed on: its Esc mustn't also pause.
var _case_shut := -1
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
	if _case or Engine.get_process_frames() == _case_shut:
		return
	if _shrine_menu:
		# Trouble gets you off your knees. Esc is both pause and back, so no pausing here.
		if Tension.fighting or not _kneeling.is_up():
			_leave_shrine()
	elif Input.is_action_just_pressed("pause") and _level:
		if _pause_menu:
			resume()
		else:
			pause()
	elif (Input.is_action_just_pressed("open_case") or (Input.is_action_just_pressed("swap_hero") and Input.is_action_pressed("modifier"))) \
			and _level and _level.ready_to_play and _level.player.enabled and not get_tree().paused:
		open_case()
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


## in_town: false skips the town (tests): outfitted, on the client's opening term, straight to the road.
func begin_with(lead: CharacterSheet, forced_seed := 0, in_town := true) -> void:
	if in_town and Run.has_town(_contract):
		Run.start_party(HeroKits.fill_party(lead), forced_seed, _contract, true)
		_start_in_town()
		return
	Run.start_party(HeroKits.fill_party(lead), forced_seed, _contract)
	if JourneyCards.DECKS.has(_contract):
		Run.journey = Journey.out_to(_contract, Run.seed_value)
		show_caravan()
		return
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
	_ui.add_child(MenuScreen.create("Leave the dungeon?", [("You go home unpaid, with %d coin and Treasure worth %d. This ends the run." if Run.contract else "You walk out with %d coin and Treasure worth %d. This ends the run.") % [Run.coins, Run.finds_value()]] as Array[String], [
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
	_level.stranded.connect(_on_stranded)
	_hud = Hud.new()
	_hud.level = _level
	_hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(_hud)
	_world.add_child(_level)


func pause() -> void:
	get_tree().paused = true
	_mouse(false)
	_paused_with(MenuScreen.create("Paused", CONTROLS_TEXT, [
		["Resume", resume],
		["Backpack", func() -> void:
			resume()
			open_case()],
		["Lock-on: %s" % ("toggle" if Controls.lock_is_toggle else "hold"), _toggle_lock_mode],
		["Abandon the run", _abandon],
	], resume, 0.88))


func _paused_with(menu: MenuScreen) -> void:
	if _pause_menu:
		_pause_menu.queue_free()
	_pause_menu = menu
	_ui.add_child(_pause_menu)
	_hud.hide()  # or its text shows through the menu


## Your backpack, over the paused dungeon.
func open_case() -> void:
	get_tree().paused = true
	_mouse(false)
	_case = CaseScreen.create(_level, _level.heroes.find(_level.player.fighter))
	_case.closed.connect(_close_case)
	_ui.add_child(_case)
	_hud.hide()


func _close_case() -> void:
	_case.queue_free()
	_case = null
	_case_shut = Engine.get_process_frames()
	for i in _level.heroes.size():
		_level.dress(i)
	get_tree().paused = false
	_hud.show()
	_mouse(_level.player != null and _level.player.enabled)


## You're out, and friends are still inside on their feet. Nobody is coming back for them: one of them
## can try a daring escape, played by you. Leave them, and they're lost, with no body to raise.
func _on_stranded(standing: Array) -> void:
	get_tree().paused = true
	_mouse(false)
	var names := " and ".join(standing.map(func(h: Fighter) -> String: return h.display_name))
	var lines: Array[String] = ["%s %s still inside, on their feet." % [names, "is" if standing.size() == 1 else "are"],
		"Play a daring escape: get out through either door. Anyone left in here is lost for good: there's no body for the healer to raise.",
		"The fallen and the dead in there go with them."]
	var entries: Array = []
	for hero: Fighter in standing:
		entries.append(["%s makes a daring escape" % hero.display_name, func() -> void:
			resume()
			_level.take_over(hero)])
	entries.append(["Leave them to the dark", func() -> void:
		resume()
		_level.abandon_inside()])
	_pause_menu = MenuScreen.create("Lost", lines, entries, entries[0][1], 0.8)
	_ui.add_child(_pause_menu)
	_hud.hide()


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
		if Run.from_town and Run.job == "taken":
			Run.job = "banished"
		_go_home.call_deferred(_paid if Run.job == "taken" else enter_town)
		return
	show_map.call_deferred()


## Job done: the pay, the steward's cut, then selling the rest.
func _paid() -> void:
	var pay: int = Run.CONTRACTS[Run.contract].pay
	Run.coins += pay
	var lines: Array[String] = ["The miasma sinks into the hill, and the dead lie down.", "Steward Venn counts out %d." % pay]
	if Run.cut_owed() > 0:
		_show_cut(lines, [])
	else:
		_show_sale("The barrow is banished", lines)


## The client takes his share of the job's Treasure at Base Price. You choose which pieces go.
func _show_cut(before: Array[String], chosen: Array) -> void:
	_clear()
	_mouse(false)
	var owed := Run.cut_owed()
	var all := Run.finds
	var given := 0
	for i: int in chosen:
		given += Treasure.base_price(all[i].quality)
	var lines: Array[String] = before.duplicate()
	lines.append("He takes half the barrow's Treasure, at Base Price: at least %d. You choose which pieces go." % owed)
	lines.append("Buyers in Harrow's Ford: %s, and the market." % " and ".join(Run.buyers.map(Factions.display_name)))
	var entries: Array = []
	for i in all.size():
		var find: Dictionary = all[i]
		var offer := Factions.best_offer(find, Run.buyers)
		entries.append(["%s%s (%s %s, %d; sells for %d)" % ["[his] " if i in chosen else "", find.name, find.quality, find.type,
			Treasure.base_price(find.quality), offer[1]], func() -> void:
				var next := chosen.duplicate()
				if i in next:
					next.erase(i)
				else:
					next.append(i)
				_show_cut(before, next)])
	if given >= owed:
		entries.push_front(["Hand them over (%d of %d)" % [given, owed], func() -> void:
			for i: int in chosen:
				Run.remove_find(all[i])
			var after := before.duplicate()
			after.append("Steward Venn takes Treasure worth %d." % given)
			_show_sale("The barrow is banished", after)])
	_ui.add_child(MenuScreen.create("The steward's cut", lines, entries))


## You choose who buys each piece: a Faction that wants its type pays double, one that doesn't half,
## and some won't touch it. The market pays Base Price for anything.
func _show_sale(heading: String, before: Array[String], choice := [], focus := 0) -> void:
	if Run.finds.is_empty():
		var lines: Array[String] = before.duplicate()
		lines.append_array(_the_dead())
		_end(heading, lines)
		return
	_clear()
	_mouse(false)
	if choice.is_empty():
		choice = Run.finds.map(func(f: Dictionary) -> String: return Factions.best_offer(f, Run.buyers)[0])
	var total := 0
	var entries: Array = []
	var all := Run.finds
	for i in all.size():
		var find: Dictionary = all[i]
		var price := Factions.price(choice[i], find)
		total += price
		var offers := Factions.offers(find, Run.buyers)
		entries.append(["%s (%s %s): %d from %s%s" % [find.name, find.quality, find.type, price, Factions.display_name(choice[i]),
			"" if offers.size() > 1 else ", nobody else will take it"], func() -> void:
				var next := choice.duplicate()
				var at := offers.find(choice[i])
				next[i] = offers[(at + 1) % offers.size()]
				_show_sale(heading, before, next, i + 1)])
	entries.push_front(["Sell it all for %d" % total, func() -> void:
		var lines: Array[String] = before.duplicate()
		var sold := Run.sell_to(choice)
		lines.append("Sold for %d. You have %d coin." % [sold, Run.coins])
		lines.append_array(_the_dead())
		_end(heading, lines)])
	var lines: Array[String] = before.duplicate()
	lines.append("Buyers in town: %s, and the market. Choose a piece to change who buys it." % " and ".join(Run.buyers.map(Factions.display_name)))
	var menu := MenuScreen.create("Selling the Treasure", lines, entries)
	menu.focus = focus
	_ui.add_child(menu)


func _the_dead() -> Array[String]:
	var dead := Run.party.filter(func(m: Dictionary) -> bool: return not m.alive and not m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	var lost := Run.party.filter(func(m: Dictionary) -> bool: return m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	var lines: Array[String] = []
	if not dead.is_empty():
		lines.append("A healer in town could raise %s." % " and ".join(dead))
	if not lost.is_empty():
		lines.append("%s never came out of the dark." % " and ".join(lost))
	return lines


## Back out the way you came: you stay on the node you entered from.
func _on_retreated(secured: bool, id: int) -> void:
	if secured and not Run.contract:  # a contract is only done when its job is
		Run.map.nodes[id].status = DungeonMap.Status.SECURED
	if Run.contract:
		Run.to_wagon()
		for member in Run.party:  # you're out in the air, and dread stays behind
			member.dread = 0.0
			member.dread_meter = 0.0
	show_map.call_deferred()


func _on_party_lost() -> void:
	_end.call_deferred("The dark keeps you", ["The Bloom has new soil.", "Lost: %d coin, and Treasure worth %d." % [Run.coins, Run.finds_value()], "What you learned of their tongues stays with you."])


func _on_extract() -> void:
	var lines: Array[String] = ["You walk out of depth %d." % Run.depth]
	if Run.contract:
		lines = ["The barrow is still awake, and Steward Venn keeps his money."]
		if Run.from_town and Run.job == "taken":
			Run.job = "unfinished"
			_go_home.call_deferred(enter_town)
			return
		_go_home.call_deferred(_show_sale.bind("Home", lines))
		return
	_show_sale.call_deferred("Daylight", lines)



# --- The road ---

const POSTS := {"guide": "Guide: +1 Mobility, and you can't get lost", "warden": "Warden: the camp is harder to find",
	"wainwright": "Wainwright: +1 Armor, and mends the wagon each night"}
const CAMP_WORK: Array[String] = ["Keep watch", "Forage", "Scout ahead", "Repair"]

## What happens when the road home ends: the pay, or the sale.
var _home_then: Callable
## Camp work chosen at the fire, by party index.
var _work := {}
var _axle_checked := false
## What the night brought: Journey.camp()'s answer.
var _night := {}


## The steward's wagon, before setting out: who takes which post.
func show_caravan() -> void:
	_clear()
	_mouse(false)
	var j := Run.journey
	var lines: Array[String] = ["Steward Venn lends you a wagon, two horses and %d crew, loaded with %d Camp Supplies." % [j.crew, j.supplies],
		"Armor %d   Mobility %d   Profile %d (the fewest pips the road can bring it to)" % [j.armor, j.mobility, j.low],
		"The barrow is a day and a half upriver: %d cards of road. Each card is eight hours; the second since camp costs Exhaustion." % j.deck.size(),
		"Each of you can take one post on the wagon. Choose a post to change who holds it."]
	var entries: Array = [["Set out", _next_leg]]
	for post: String in POSTS:
		var holder: String = Run.party[j.posts[post]].data.name if j.posts.has(post) else "nobody"
		entries.append(["%s: %s" % [POSTS[post], holder], func() -> void:
			_cycle_post(post)
			show_caravan()])
	_ui.add_child(MenuScreen.create("The steward's wagon", lines, entries))


## Nobody, then each hero who holds no other post.
func _cycle_post(post: String) -> void:
	var j := Run.journey
	var from: int = j.posts.get(post, -1)
	j.posts.erase(post)
	for i in range(from + 1, Run.party.size()):
		if Run.party[i].alive and not i in j.posts.values():
			j.posts[post] = i
			return


## Between legs: the road so far, and what's next.
func _next_leg() -> void:
	var j := Run.journey
	if j.arrived():
		_arrive()
		return
	_clear()
	_mouse(false)
	var lines: Array[String] = ["%s. Profile %d of %d. %d Camp Supplies. %d card%s to go." % [Journey.TIME_NAME[j.time], j.profile, j.die,
		j.supplies, j.deck.size(), "" if j.deck.size() == 1 else "s"]]
	for i in j.known:
		var card: Dictionary = JourneyCards.DATA[j.deck[i]]
		lines.append("%s: %s (%s, Rank %d)" % ["Next" if i == 0 else "Then", card.name, card.suit, card.rank])
	if j.legs > 0:
		lines.append("Another leg before camp costs everyone %d Exhaustion." % j.next_cost())
	var entries: Array = [["Take the road", func() -> void: _show_card(j.draw())]]
	if j.legs > 0:
		entries.append(["Make camp", func() -> void: _enter_road("camp")])
	_ui.add_child(MenuScreen.create("The way home" if j.home else "The River Road", lines, entries))


## The card turned over: what's on the road ahead.
func _show_card(id: String) -> void:
	_clear()
	var card: Dictionary = JourneyCards.DATA[id]
	var lines: Array[String] = ["%s   Rank %d   DC %d   %s" % [card.suit, card.rank, JourneyCards.dc(id), Journey.TIME_NAME[Run.journey.now]],
		card.text, card.how]
	if Run.journey.helped:
		lines.append("The tinkers share the road with you: tests on this card have advantage.")
	_ui.add_child(MenuScreen.create(card.name, lines, [["Go on", _enter_road.bind(id)]]))


func _enter_road(id: String) -> void:
	_clear()
	_mouse(true)
	Run.journey.done.clear()
	if id == "camp":
		Run.journey.now = Run.journey.time  # camp is made at the hour you stop
		Run.journey.now_day = Run.day()
	_axle_checked = false
	var level := JourneyLevel.open_leg(id)
	level.finished.connect(func(_secured: bool) -> void: _next_leg.call_deferred())
	level.party_lost.connect(_on_party_lost)
	level.landmark_requested.connect(_on_landmark)
	level.rout_requested.connect(_on_rout)
	_play(level)
	if Run.journey.home and Run.journey.cleared.has(id):
		Run.journey.done.append("crossed")


## An open-air level and its HUD.
func _play(level: JourneyLevel) -> void:
	_level = level
	_hud = Hud.new()
	_hud.level = level
	_hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(_hud)
	_world.add_child(level)


## A choice over the paused road. Every choice closes it first. on_leave: what backing out does
## instead of just closing it, for a choice that can't be put off.
func _ask(heading: String, lines: Array[String], entries: Array, on_leave := Callable()) -> void:
	get_tree().paused = true
	_mouse(false)
	_hud.hide()
	var wrapped: Array = []
	for entry: Array in entries:
		var act: Callable = entry[1]
		wrapped.append([entry[0], func() -> void:
			_answered()
			act.call()])
	var leave := func() -> void:
		_answered()
		if on_leave.is_valid():
			on_leave.call_deferred()
	if _pause_menu:
		_pause_menu.queue_free()  # never two choices on screen at once
	_pause_menu = MenuScreen.create(heading, lines, wrapped, leave, 0.8)
	_ui.add_child(_pause_menu)


func _answered() -> void:
	resume()


func _tell(heading: String, lines: Array[String]) -> void:
	_ask(heading, lines, [["Go on", func() -> void: pass]])


func _on_landmark(what: String, _hero: Fighter) -> void:
	match what:
		"read":
			_waystone()
		"talk":
			_travellers()
		"ruts":
			_ruts()
		"camp":
			_camp()
		"raided":
			_after_the_night()


func _waystone() -> void:
	var j := Run.journey
	if j.done.has("read"):
		_tell("The waystone", ["You've read what the stone has to say."] as Array[String])
		return
	var lines: Array[String] = ["Every caravan that passes leaves a mark. Read them with INT (Knowledge), DC %d," % JourneyCards.dc("waystone"),
		"and you see the next two cards of the road and can put them back in either order. One of you can try."]
	var entries: Array = []
	for i in _level.heroes.size():
		if _level.can_carry(_level.heroes[i]):
			entries.append(["%s reads them (%s)" % [Run.party[i].data.name, Journey.bonus_text(Run.party[i].data, "INT (Knowledge)")], _read_stone.bind(i)])
	entries.append(["Leave it", func() -> void: pass])
	_ask("The waystone", lines, entries)


func _read_stone(who: int) -> void:
	var j := Run.journey
	j.done.append("read")
	var result := j.hero_test(who, "INT (Knowledge)", JourneyCards.dc("waystone"))
	var name: String = Run.party[who].data.name
	if not result[0] or j.deck.is_empty():
		_tell("The waystone", ["%s can't make sense of the marks (%d)." % [name, result[1]]] as Array[String])
		return
	j.known = mini(2, j.deck.size())
	_order_ahead("%s reads the marks (%d)." % [name, result[1]])


func _order_ahead(first: String) -> void:
	var j := Run.journey
	var lines: Array[String] = [first]
	for i in j.known:
		var card: Dictionary = JourneyCards.DATA[j.deck[i]]
		lines.append("%s: %s (%s, Rank %d). %s" % ["Next" if i == 0 else "Then", card.name, card.suit, card.rank, card.text])
	var entries: Array = [["Keep this order", func() -> void: pass]]
	if j.known >= 2:
		entries.append(["Swap them", func() -> void:
			var top: String = j.deck[0]
			j.deck[0] = j.deck[1]
			j.deck[1] = top
			_order_ahead.call_deferred("Swapped.")])
	_ask("The road ahead", lines, entries)


func _travellers() -> void:
	var j := Run.journey
	if j.done.has("talked"):
		_tell("The tinkers", ["They've said what they have to say."] as Array[String])
		return
	j.done.append("talked")
	var total := j.disposition(6)
	var mood := Journey.disposition_name(total)
	var lines: Array[String] = []
	var entries: Array = []
	match mood:
		"friendly":
			j.share_road = true
			lines = ["They're glad of the company (%d, friendly). They'll share the road: the next card's tests have advantage." % total,
				"They have lamp oil and torches to sell, at 5 coin each. You have %d coin." % Run.coins]
			for kind: Run.Light in [Run.Light.TORCH, Run.Light.LANTERN]:
				entries.append(["Buy a %s (5 coin)" % ("torch" if kind == Run.Light.TORCH else "flask of oil"), _buy_light.bind(kind)])
		"wary":
			lines = ["They keep a hand near the cart and their eyes on yours (%d, wary). They wish you a safe road, and mean go away." % total]
		_:
			j.raise(1)
			lines = ["They're too interested in your wagon (%d, %s). Word of you will travel ahead: Profile +1." % [total, mood]]
	entries.append(["Go on", func() -> void: pass])
	_ask("The tinkers", lines, entries)


func _buy_light(kind: Run.Light) -> void:
	if Run.coins < 5:
		_tell("The tinkers", ["You can't pay."] as Array[String])
		return
	if not Run.find_light(kind, _level.heroes.find(_level.player.fighter)):
		_tell("The tinkers", ["There's no room for it in your pack."] as Array[String])
		return
	Run.coins -= 5
	_travellers_trade.call_deferred()


func _travellers_trade() -> void:
	var entries: Array = []
	for kind: Run.Light in [Run.Light.TORCH, Run.Light.LANTERN]:
		entries.append(["Buy a %s (5 coin)" % ("torch" if kind == Run.Light.TORCH else "flask of oil"), _buy_light.bind(kind)])
	entries.append(["That's all", func() -> void: pass])
	_ask("The tinkers", ["Bought. You have %d coin." % Run.coins] as Array[String], entries)


func _ruts() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The ruts", ["The wagon is past them." if not j.cleared.has("rutted_road") or not j.home else "You know the way through now."] as Array[String])
		return
	var dc := JourneyCards.dc("rutted_road")
	var adv := _axle_checked or j.level_of("wainwright") > 0 or j.helped
	var lines: Array[String] = ["Go slow: walk the horses through one wheel at a time. You lose eight hours, and it counts as a leg for Exhaustion.",
		"Push on: the wagon's Mobility test, d20 + %d against %d%s. If it fails an axle snaps: Armor -1, and the eight hours are lost anyway." % [
			j.mobility + j.level_of("guide"), dc, ", with advantage" if adv else ""]]
	var entries: Array = [["Go slow", _go_slow], ["Push on", _push_on.bind(adv)]]
	if not adv:
		lines.append("A Wainwright, or a hero who checks the axle first (INT Crafting), gives the test advantage.")
		for i in _level.heroes.size():
			if _level.can_carry(_level.heroes[i]) and not j.done.has("axle"):
				entries.append(["%s checks the axle (%s)" % [Run.party[i].data.name, Journey.bonus_text(Run.party[i].data, "INT (Crafting)")], _check_axle.bind(i)])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The ruts", lines, entries)


func _go_slow() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var cost := j.stuck()
	(_level as JourneyLevel).tire(cost)
	_tell("The ruts", ["Eight slow hours, one wheel at a time. It's %s when you're through.%s" % [Journey.TIME_NAME[j.time].to_lower(),
		" Everyone takes %d Exhaustion." % cost if cost > 0 else ""]] as Array[String])


func _push_on(adv: bool) -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("rutted_road"), adv)
	if result[0]:
		j.cleared.append("rutted_road")
		_tell("The ruts", ["The wagon lurches through (%d)." % result[1]] as Array[String])
		return
	j.armor -= 1
	var cost := j.stuck()
	(_level as JourneyLevel).tire(cost)
	_tell("The ruts", ["An axle snaps (%d). Armor %d. Eight hours mending it.%s" % [result[1], j.armor,
		" Everyone takes %d Exhaustion." % cost if cost > 0 else ""]] as Array[String])


func _check_axle(who: int) -> void:
	var j := Run.journey
	j.done.append("axle")
	var result := j.hero_test(who, "INT (Crafting)", JourneyCards.dc("rutted_road"))
	_axle_checked = result[0]
	_tell("The axle", ["%s %s (%d)." % [Run.party[who].data.name, "packs and wedges it: push on with advantage" if result[0] else "can't do much with it", result[1]]] as Array[String])


## At the fire: who does what while the others sleep.
func _camp() -> void:
	var j := Run.journey
	if j.done.has("camped"):
		_tell("The camp", ["You've rested. Take the road on when you're ready."] as Array[String])
		return
	var mouths := j.crew + Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()
	var lines: Array[String] = ["Everyone eats %d Camp Supplies: %d for the %d of you. You have %d. The horses graze." % [Journey.SUPPLIES_EACH, mouths * Journey.SUPPLIES_EACH, mouths, j.supplies],
		"The Profile drops by 1 as you lie low. Then a roll of the Profile Die: under %d and something finds the camp." % (j.profile - 1 - j.level_of("warden")),
		"Each of you does one thing before sleeping. Choose a hero to change their task."]
	var entries: Array = [["Sleep", _sleep]]
	for i in _level.heroes.size():
		if _level.heroes[i].state == Fighter.State.DEAD:
			continue
		var task: String = _work.get(i, CAMP_WORK[0])
		_work[i] = task
		entries.append(["%s: %s" % [Run.party[i].data.name, task], func() -> void:
			_work[i] = CAMP_WORK[(CAMP_WORK.find(task) + 1) % CAMP_WORK.size()]
			_camp.call_deferred()])
	_ask("Abeyance", lines, entries)


func _sleep() -> void:
	var j := Run.journey
	j.done.append("camped")
	var night := j.camp()
	_night = night
	if night.found:
		var watched := _work.values().has("Keep watch")
		(_level as JourneyLevel).raid(watched)
		_tell("In the night", ["Something finds the camp in the %s hour (the Profile Die rolled %d)." % [_ordinal(night.hour), night.roll],
			"%s" % ("The watch sees them coming." if watched else "Nobody was watching. They're at the fire before you're awake.")] as Array[String])
		return
	_after_the_night()


func _ordinal(n: int) -> String:
	return str(n) + ("st" if n == 1 else "nd" if n == 2 else "rd" if n == 3 else "th")


## The camp work, then the rest.
func _after_the_night() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	var lines: Array[String] = []
	for i: int in _work:
		if i >= _level.heroes.size() or _level.heroes[i].state == Fighter.State.DEAD:
			continue
		var name: String = Run.party[i].data.name
		match _work[i]:
			"Forage":
				var r := j.hero_test(i, "INT (Survival)", 0)
				var found := int(r[1]) / 10 * 10
				j.supplies += found
				lines.append("%s forages %d Camp Supplies (%d)." % [name, found, r[1]])
			"Scout ahead":
				var r := j.hero_test(i, "INT (Survival)", 15)
				if r[0] and j.known < j.deck.size():
					j.known += 1
					lines.append("%s scouts ahead (%d) and sees what's coming." % [name, r[1]])
				else:
					lines.append("%s scouts ahead (%d) and learns nothing." % [name, r[1]])
			"Repair":
				if j.armor >= 5:
					lines.append("%s checks the wagon. It's sound." % name)
				else:
					var r := j.hero_test(i, "INT (Crafting)", 15)
					if r[0]:
						j.armor += 1
					lines.append("%s %s (%d)." % [name, "mends the wagon: Armor +1" if r[0] else "can't mend the wagon", r[1]])
	if _night.get("hungry", false):
		lines.append("There wasn't enough to eat. Nobody is rested.")
	else:
		level.rest_party()
		lines.append("Everyone sleeps: wounds and Exhaustion are gone.")
	j.rest()
	lines.append("Dawn. Profile %d. %d Camp Supplies left." % [j.profile, j.supplies])
	_tell("Morning", lines)


## The end of the deck: the barrow, or home.
func _arrive() -> void:
	var j := Run.journey
	if j.home:
		Run.journey = null
		_home_then.call()
		return
	Tension.reset(Journey.tension_for(j.profile))
	show_map()


## Back down the same road, from the barrow's door.
func _go_home(then: Callable) -> void:
	if Run.journey == null:
		then.call()
		return
	Run.journey.way_home(Tension.value)
	_home_then = then
	_next_leg()


# --- Town ---

const TORCH_BUNDLE := 5
const SHOP := {"torches": 10, "lantern": 10, "oil": 10, "supplies": 10, "crew": 10}

## The town's hidden rolls: a Journey for its dice and hero tests, nothing more.
var _dice := Journey.new()
## The terms on the steward's table, and how many more you've talked him into choosing.
var _offer: Array[String] = []
var _picks := 0
var _haggled := false
var _haggle_note := ""
var _asked_around := false


func _start_in_town() -> void:
	_dice = Journey.new()
	_dice.rng.seed = hash([Run.seed_value, "town"])
	_offer.assign(["supplies"])  # the client's opening term
	_picks = 0
	_haggled = false
	_haggle_note = ""
	_asked_around = false
	enter_town()


func enter_town() -> void:
	_clear()
	_mouse(true)
	var level := TownLevel.open_town(Run.CONTRACTS[Run.contract].town)
	level.landmark_requested.connect(_on_town_place)
	level.party_lost.connect(_on_party_lost)
	level.rout_requested.connect(_on_rout)
	_play(level)


func _on_town_place(what: String, _hero: Fighter) -> void:
	match what:
		"steward":
			_steward()
		"outfitter":
			_outfitter()
		"healer":
			_healer()
		"market":
			_trade(Factions.MARKET)
		"tavern":
			_tavern()
		"leave":
			_leave_town()
		_:
			if what.begins_with("hall:"):
				_trade(what.trim_prefix("hall:"))


func _client() -> String:
	return Run.CONTRACTS[Run.contract].client_name


func _steward() -> void:
	match Run.job:
		"":
			_negotiate()
		"taken":
			_tell(_client(), ["\"The barrow's north, up the river road. Come back when it's quiet.\"", _deadline_line(),
				"Your terms: %s." % ", ".join(Run.terms.map(func(t: String) -> String: return Run.TERMS[t].get_slice(":", 0)))] as Array[String])
		"banished":
			if Run.late():
				_too_late("\"Quiet now, is it? It's %s. You were paid to be done by the end of day %d.\" There's no pay." % [Calendar.long_date(Run.day()), Run.deadline])
				return
			var pay := Run.pay_owed()
			Run.coins += pay
			var lines: Array[String] = ["The miasma has sunk into the hill, and the dead lie down.", "%s counts out %d%s." % [_client(), pay,
				", the rest of it after the Advance" if "advance" in Run.terms else ""]]
			if Run.cut_owed() > 0:
				_town_cut(lines, [])
				return
			Run.job = "done"
			_tell("The barrow is banished", lines)
		"unfinished":
			if Run.late():
				_too_late("\"Still awake, then, and the time's up.\" He doesn't look at you. There's no pay.")
				return
			Run.job = "taken"
			_tell(_client(), ["\"Still awake, then.\" He looks at the calendar on the wall.", _deadline_line(),
				"The wagon's yours again when you're ready."] as Array[String])
		_:
			var entries: Array = []
			if Run.job == "done" and "first_refusal" in Run.terms and not Run.finds.is_empty():
				entries.append(["Sell to him (First Refusal)", _trade.bind(Run.CLIENT)])
			entries.append(["Go on", func() -> void: pass])
			_ask(_client(), ["\"That's all I have for you.\""] as Array[String], entries)


func _deadline_line() -> String:
	var left := Run.days_left()
	return "It's %s. The job must be done by the end of day %d: %d day%s left." % [Calendar.long_date(Run.day()), Run.deadline, left, "" if left == 1 else "s"]


## The deadline has passed: no pay, no cut, and the Advance goes back.
func _too_late(first: String) -> void:
	var back := Run.fail_job()
	var lines: Array[String] = [first]
	if back > 0:
		lines.append("He wants the Advance back. You hand over %d." % back)
	_tell(_client(), lines)


## The steward's offer. One of you can try to talk him into more: CHA (Oration).
func _negotiate() -> void:
	var dc := Run.terms_dc()
	var pay: int = Run.CONTRACTS[Run.contract].pay
	var lines: Array[String] = ["%s pays %d to have the barrow banished within %d days, by the end of day %d. Unless you have Salvage, he takes half of any Treasure you bring back, at Base Price." % [
		_client(), pay, Run.deadline_days(_offer), Run.day() + Run.deadline_days(_offer) - 1],
		"On the table: %s." % "; ".join(_offer.map(func(t: String) -> String: return Run.TERMS[t]))]
	if _haggle_note:
		lines.push_front(_haggle_note)
	var entries: Array = []
	var left: Array = Run.TERMS.keys().filter(func(t: String) -> bool: return not t in _offer)
	if _picks > 0 and not left.is_empty():
		lines.append("Choose %d more term%s." % [_picks, "" if _picks == 1 else "s"])
		for term: String in left:
			entries.append([Run.TERMS[term], func() -> void:
				_offer.append(term)
				_picks -= 1
				_negotiate.call_deferred()])
	else:
		entries.append(["Take the job", _take_job])
		if not _haggled:
			lines.append("One of you can haggle: CHA (Oration) against DC %d. Every 5 over wins another term; failing by 5 ends the talk." % dc)
			for i in Run.party.size():
				if Run.party[i].alive:
					entries.append(["%s haggles (%s)" % [Run.party[i].data.name, Journey.bonus_text(Run.party[i].data, "CHA (Oration)")], _haggle.bind(i)])
	entries.append(["Not yet", func() -> void: pass])
	_ask(_client(), lines, entries)


func _haggle(who: int) -> void:
	_haggled = true
	var dc := Run.terms_dc()
	var roll := _dice.hero_test(who, "CHA (Oration)", dc)
	var won := Run.terms_won(roll[1], dc)
	var name: String = Run.party[who].data.name
	_picks = maxi(won, 0)
	if won > 0:
		_haggle_note = "%s talks him round (%d): %d more term%s." % [name, roll[1], won, "" if won == 1 else "s"]
	elif won == 0:
		_haggle_note = "%s gets nowhere (%d), but he's still listening." % [name, roll[1]]
	else:
		_haggle_note = "%s only annoys him (%d). He offers nothing more." % [name, roll[1]]
	_negotiate.call_deferred()


func _take_job() -> void:
	Run.take_job(_offer)
	var lines: Array[String] = ["You shake on it. \"The barrow's north, up the river road.\""]
	if "advance" in Run.terms:
		lines.append("He counts out %d now. If the time runs out, he'll want it back." % Run.advance())
	lines.append(_deadline_line())
	lines.append("Light and supplies are at the outfitter's. The tavern will have talk, and hands for the wagon.")
	_tell(_client(), lines)


## He takes his share of the job's Treasure at Base Price. You choose which pieces; no leaving until it's settled.
func _town_cut(before: Array[String], chosen: Array) -> void:
	var owed := Run.cut_owed()
	var all := Run.finds
	var given := 0
	for i: int in chosen:
		given += Treasure.base_price(all[i].quality)
	var lines: Array[String] = before.duplicate()
	lines.append("He takes half the barrow's Treasure, at Base Price: at least %d. You choose which pieces go." % owed)
	var entries: Array = []
	if given >= owed:
		entries.append(["Hand them over (%d of %d)" % [given, owed], func() -> void:
			for i: int in chosen:
				Run.remove_find(all[i])
			Run.job = "done"
			_tell.call_deferred(_client(), ["He takes Treasure worth %d. The rest is yours to sell." % given] as Array[String])])
	for i in all.size():
		var find: Dictionary = all[i]
		entries.append(["%s%s (%s %s, %d; best offer %d)" % ["[his] " if i in chosen else "", find.name, find.quality, find.type,
			Treasure.base_price(find.quality), Run.best_offer(find)[1]], func() -> void:
				var next := chosen.duplicate()
				if i in next:
					next.erase(i)
				else:
					next.append(i)
				_town_cut.call_deferred(before, next)])
	_ask("The steward's cut", lines, entries, _town_cut.bind(before, chosen))


## A counter to sell at: the market, a Faction's hall, or the client under First Refusal. One piece at a time.
func _trade(buyer: String, note := "") -> void:
	var where := Run.buyer_name(buyer).capitalize() if buyer == Factions.MARKET else Run.buyer_name(buyer)
	if Run.job in ["banished", "unfinished"]:
		_tell(where, ["Report to %s first: he has a claim on what came out of the barrow." % _client()] as Array[String])
		return
	var lines: Array[String] = []
	if note:
		lines.append(note)
	if buyer == Factions.MARKET:
		lines.append("The stall pays Base Price for anything.")
	elif buyer == Run.CLIENT:
		lines.append("He pays the Favoured Price for anything %s will take." % Factions.display_name(Run.CONTRACTS[Run.contract].client))
	else:
		var f: Dictionary = Factions.DATA[buyer]
		lines.append("They pay double for %s and half for %s, and won't touch %s." % [f.favours, f.reduced, f.rejects])
	lines.append("You have %d coin." % Run.coins)
	var entries: Array = []
	for find: Dictionary in Run.finds:
		var price := Run.price(buyer, find)
		if price < 0:
			entries.append(["%s (%s %s): they won't take it" % [find.name, find.quality, find.type], _trade.bind(buyer, "").call_deferred])
			continue
		entries.append(["Sell %s (%s %s) for %d" % [find.name, find.quality, find.type, price], func() -> void:
			Run.remove_find(find)
			Run.coins += price
			Sfx.play("coin")
			_trade.call_deferred(buyer, "Sold: %s, for %d." % [find.name, price])])
	if Run.finds.is_empty():
		lines.append("You have nothing to sell.")
	entries.append(["That's all", func() -> void: pass])
	_ask(where, lines, entries)


func _outfitter(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append_array(["Torches burn bright and take a hand. A lantern is poor light, but lasts and leaves your hands free.",
		"Spare torches %d (room for %d more). Spare oil %d (room for %d more). Lanterns %d of %d. You have %d coin." % [Run.spare(Run.Light.TORCH),
			Run.light_room(Run.Light.TORCH), Run.spare(Run.Light.LANTERN), Run.light_room(Run.Light.LANTERN), _lanterns(), _living(), Run.coins]])
	var entries: Array = [
		["Bundle of %d torches (%d coin)" % [TORCH_BUNDLE, SHOP.torches], _buy.bind("torches")],
		["Lantern (%d coin)" % SHOP.lantern, _buy.bind("lantern")],
		["2 flasks of oil (%d coin)" % SHOP.oil, _buy.bind("oil")],
	]
	if Run.journey == null and Run.job in ["", "taken"]:
		lines.append("Camp Supplies bought: %d, on top of the steward's." % Run.extra_supplies)
		entries.append(["50 Camp Supplies for the wagon (%d coin)" % SHOP.supplies, _buy.bind("supplies")])
	entries.append(["That's all", func() -> void: pass])
	_ask("The outfitter", lines, entries)


func _lanterns() -> int:
	return Run.party.filter(func(m: Dictionary) -> bool: return m.alive and m.case.lantern).size()


func _living() -> int:
	return Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()


func _buy(what: String) -> void:
	var cost: int = SHOP[what]
	if Run.coins < cost:
		_outfitter.call_deferred("You can't pay for that.")
		return
	var said := ""
	match what:
		"torches":
			if Run.light_room(Run.Light.TORCH) < TORCH_BUNDLE:
				_outfitter.call_deferred("There's no room for %d more torches in your packs." % TORCH_BUNDLE)
				return
			for i in TORCH_BUNDLE:
				_spread({"kind": "torch"})
			said = "Bought %d torches." % TORCH_BUNDLE
		"oil":
			if Run.light_room(Run.Light.LANTERN) < 2:
				_outfitter.call_deferred("Oil goes in a lantern, and yours have no room for two more flasks." if _lanterns() else "Oil goes in a lantern. Buy one first.")
				return
			_spread({"kind": "oil"})
			_spread({"kind": "oil"})
			said = "Bought 2 flasks of oil."
		"lantern":
			var who := _spread({"kind": "lantern"})
			if who < 0:
				_outfitter.call_deferred("Everyone has a lantern.")
				return
			said = "%s hangs a lantern under their pack." % Run.party[who].data.name
		"supplies":
			Run.extra_supplies += 50
			said = "50 Camp Supplies, loaded on the wagon."
	Run.coins -= cost
	Run.light_up()
	Sfx.play("coin")
	_outfitter.call_deferred(said)


## Into the lead's pack first, then the others'. Who took it, or -1.
func _spread(item: Dictionary) -> int:
	var order: Array = [Run.lead]
	order.append_array(range(Run.party.size()).filter(func(i: int) -> bool: return i != Run.lead))
	for i: int in order:
		if Run.party[i].alive and Run.give(item, i):
			return i
	return -1


func _tavern(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var unheard := Rumours.unheard(Run.contract, Run.rumours)
	lines.append("Tavern Row is full of talk about the barrow. A round buys a rumour; so does a good story, CHA (Oration) against DC %d." % Rumours.DC)
	var entries: Array = []
	if not unheard.is_empty():
		entries.append(["Buy a round (%d coin)" % Rumours.ROUND, func() -> void:
			if Run.coins < Rumours.ROUND:
				_tavern.call_deferred("You can't pay for a round.")
				return
			Run.coins -= Rumours.ROUND
			_tavern.call_deferred(_hear(1))])
		if not _asked_around:
			for i in Run.party.size():
				if Run.party[i].alive:
					entries.append(["%s gets them talking (%s)" % [Run.party[i].data.name, Journey.bonus_text(Run.party[i].data, "CHA (Oration)")], _ask_around.bind(i)])
	else:
		lines.append("You've heard everything they have to say.")
	if Run.journey == null and Run.job in ["", "taken"]:
		lines.append("The wagon has %d crew. Hands for hire: %d coin each. More people make the caravan louder on the road." % [3 + Run.extra_crew, SHOP.crew])
		entries.append(["Hire a hand for the wagon (%d coin)" % SHOP.crew, func() -> void:
			if Run.coins < SHOP.crew:
				_tavern.call_deferred("You can't pay a hand.")
				return
			Run.coins -= SHOP.crew
			Run.extra_crew += 1
			_tavern.call_deferred("A hand signs on.")])
	for heard: int in Run.rumours:
		lines.append("Heard: \"%s\"" % Rumours.DATA[Run.contract][heard].text)
	entries.append(["Leave", func() -> void: pass])
	_ask("The tavern", lines, entries)


func _ask_around(who: int) -> void:
	_asked_around = true
	var roll := _dice.hero_test(who, "CHA (Oration)", Rumours.DC)
	var name: String = Run.party[who].data.name
	if not roll[0]:
		_tavern.call_deferred("%s's story falls flat (%d)." % [name, roll[1]])
		return
	_tavern.call_deferred("%s has the room laughing (%d). %s" % [name, roll[1], _hear(1 + (roll[1] - Rumours.DC) / 5)])


## count rumours, picked by a hidden d6 among the ones not heard yet.
func _hear(count: int) -> String:
	var got := 0
	for i in count:
		var unheard := Rumours.unheard(Run.contract, Run.rumours)
		if unheard.is_empty():
			break
		Run.rumours.append(unheard[_dice.rng.randi_range(0, unheard.size() - 1)])
		got += 1
	return "You hear %d rumour%s." % [got, "" if got == 1 else "s"]


## The dead lie in the healer's back room. Each death makes the next raising dearer, and leaves a mark.
func _healer(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var entries: Array = []
	var dead := 0
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if member.alive:
			continue
		if member.lost:
			lines.append("%s was lost in the dark. There's nothing here to raise." % member.data.name)
			continue
		dead += 1
		var cost := Run.raise_cost(i)
		if cost < 0:
			lines.append("%s is past raising: the grave has had them too often." % member.data.name)
			continue
		var left: int = Run.RAISE_LIMIT - 1 - member.deaths
		entries.append(["Raise %s (%d coin; back with %d Exhaustion; %s)" % [member.data.name, cost, member.deaths,
			"the last time" if left == 0 else "%d more raising%s after this" % [left, "" if left == 1 else "s"]], _raise.bind(i)])
	if dead == 0:
		lines.append("\"Nobody for me today. Good.\"")
	else:
		lines.append("Every time a hero dies, raising them costs %d more and brings them back with a point more Exhaustion. At %d, they stay dead. You have %d coin." % [Run.RAISE_STEP, Run.RAISE_LIMIT, Run.coins])
	entries.append(["Leave", func() -> void: pass])
	_ask("The healer", lines, entries)


func _raise(who: int) -> void:
	if not Run.raise_dead(who):
		_healer.call_deferred("You can't pay for that.")
		return
	enter_town.call_deferred()  # back on their feet, out in the square
	Events.say.call_deferred("%s breathes again" % Run.party[who].data.name, Color("9fc08a"))


## The road north: out to the job, or home and done.
func _leave_town() -> void:
	match Run.job:
		"":
			_tell("The road north", ["Nobody's paying you to go up there yet. See %s at the inn." % _client()] as Array[String])
		"taken":
			var lines: Array[String] = ["The wagon is ready to go north, up the river road to the barrow.", _deadline_line()]
			if Run.light == Run.Light.DARK:
				lines.append("You have no light. The barrow is dark, and so is the road at night.")
			_ask("Set out?", lines, [["Set out", _set_out], ["Give up the job and leave town", _give_up], ["Not yet", func() -> void: pass]])
		"banished", "unfinished":
			_tell("The road north", ["Report to %s at the inn first." % _client()] as Array[String])
		_:
			var lines: Array[String] = ["That's the end of the run for now. You leave with %d coin." % Run.coins]
			if not Run.finds.is_empty():
				lines.append("Treasure unsold: worth %d at Base Price." % Run.finds_value())
			_ask("Leave Harrow's Ford?", lines, [["Leave", _leave_for_good], ["Not yet", func() -> void: pass]])


## Walking away: the deadline will pass with the barrow awake, and the steward wants his Advance.
func _give_up() -> void:
	var back := Run.fail_job()
	_leave_for_good("You hand back %d of the Advance on the way out." % back if back > 0 else "")


func _set_out() -> void:
	Run.journey = Journey.out_to(Run.contract, Run.seed_value)
	show_caravan.call_deferred()


func _leave_for_good(note := "") -> void:
	var lines: Array[String] = ["%s %s." % [Run.CONTRACTS[Run.contract].name, "is banished" if Run.job == "done" else "is still awake"]]
	if note:
		lines.append(note)
	lines.append("You leave Harrow's Ford on %s, with %d coin." % [Calendar.long_date(Run.day()), Run.coins])
	var dead := Run.party.filter(func(m: Dictionary) -> bool: return not m.alive and not m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	if not dead.is_empty():
		lines.append("%s stay%s behind, in the healer's back room." % [" and ".join(dead), "s" if dead.size() == 1 else ""])
	var lost := Run.party.filter(func(m: Dictionary) -> bool: return m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	if not lost.is_empty():
		lines.append("%s never came out of the dark." % " and ".join(lost))
	_end.call_deferred("The road goes on", lines)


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
