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


func begin_with(lead: CharacterSheet, forced_seed := 0) -> void:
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
		_go_home.call_deferred(_paid)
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
	var entries: Array = [["Set out at dawn", _next_leg]]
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
	_axle_checked = false
	var level := JourneyLevel.open_leg(id)
	_level = level
	level.finished.connect(func(_secured: bool) -> void: _next_leg.call_deferred())
	level.party_lost.connect(_on_party_lost)
	level.landmark_requested.connect(_on_landmark)
	level.rout_requested.connect(_on_rout)
	_hud = Hud.new()
	_hud.level = level
	_hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(_hud)
	_world.add_child(level)
	if Run.journey.home and Run.journey.cleared.has(id):
		Run.journey.done.append("crossed")


## A choice over the paused road. Every choice closes it first.
func _ask(heading: String, lines: Array[String], entries: Array) -> void:
	get_tree().paused = true
	_mouse(false)
	_hud.hide()
	var wrapped: Array = []
	for entry: Array in entries:
		var act: Callable = entry[1]
		wrapped.append([entry[0], func() -> void:
			_answered()
			act.call()])
	var leave := func() -> void: _answered()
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
