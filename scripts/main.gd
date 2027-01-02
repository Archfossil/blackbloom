extends Node
## Top-level flow: title -> node chart -> node -> node chart -> ... -> extraction or death.

const CONTROLS_TEXT: Array[String] = [
	"Left stick / WASD | Move",
	"Right stick / mouse | Camera. Locked on: set your guard (High, Left, Right, Low)",
	"LT / Tab | Lock on (LT is a hold, Tab toggles). B / F: next target, or unlocked at the wagon, its orders",
	"RB / left click | Light attack from your current guard",
	"RT / right click | Heavy attack. Just before a blow lands, guard matching: parry",
	"X, Y / Q, R | Special attacks. Bow and crossbow: X switches between melee and ranged. Casters: Y is a cantrip, LB + Y / Alt + R loads the next",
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
	"LB + Menu / M | On the road: the road chart. Take the road on, make camp, side paths",
]

## The game in a page, from the title screen.
const HOW_TO_PLAY: Array[String] = [
	"A contract sends you somewhere the Black Bloom has taken root: a barrow, a cellar, a mine. You come back with the job done, or not at all.",
	"In town | See the client at the inn and agree terms. Buy light, food and gear at the outfitter. Hire Soldiers and Followers at the tavern. A Term (five days) lets each hero work, rest, train or more. Then take the wagon out.",
	"On the road | The road is dealt like cards: each place has its weather, travellers and trouble. Camp at night, keep the wagon fed, and don't get lost. At the wagon, tap F (B on a controller) for its orders: who guides it, wait or roll. M (LB+Menu) opens the road chart anywhere: take the road on, make camp, side paths.",
	"Failed checks | When a check fails and Luck could save it, you're asked whether to spend it. Then you may call on Omen dice: they can save it too, but every one goes to the dungeon, to use against you. Turn the questions off in the pause menu.",
	"In the dungeon | Light is everything: no light, no warning of traps, and Dread creeps in. Every fight, noise and wasted hour raises Tension, and with it what comes for you. Rest where it's safe, and your crew holds that ground behind you.",
	"Falling | A fallen hero can crawl, be carried, or be raised by the healer in town. Left behind, or still dead when the run ends, they're gone for good.",
	"Coming home | Report to the client and get paid, sell what you found, and train. Your heroes, their Influence and Standing, your Estate and your Line carry on to the next run. Coin doesn't.",
	"Saving | Each party has a save of its own. The trip is saved at every rest and at the end of every Term: Load Game picks it up there. Delete Saves is in Load Game.",
	"Controls are on their own page. Every menu: up and down to choose, Enter or A to take it, Esc or B to go back.",
]
## Said the first time this machine's players come to a town.
const FIRST_TOWN: Array[String] = [
	"Your first town: the client waits at the inn. Walk up to a door and hold E (or A) to go in.",
	"Before you set out: light (a lantern and oil, or torches) from the outfitter. The dungeon is dark.",
	"Spend a Term at the inn to rest, work or train between jobs. Your Line is there too.",
]
const SEEN_TOWN := "user://seen_town"
## Said the first time this machine's players take to the road.
const FIRST_ROAD := "On the road: M (LB+Menu) opens the road chart, to take the road on or make camp from anywhere. At the wagon, tap F (or B) for its orders."
const SEEN_ROAD := "user://seen_road"

var _world := Node.new()
var _ui := CanvasLayer.new()
var _level: NodeLevel
var _pause_menu: MenuScreen
var _case: CaseScreen
## The frame the backpack closed on: its Esc mustn't also pause.
var _case_shut := -1
var _hud: Hud
## Changing who plays, mid-run.
var _seating: PlayersScreen
var _shrine_menu: MenuScreen
var _kneeling: Fighter
var _contract := ""
var _to_board := false  ## open the board on arrival (take_contract's board, for the town screenshots)
## Heroes the players have chosen so far, in seat order.
var _chosen: Array[CharacterSheet] = []
## How many heroes go down: the players' own, and companions to make up the rest. 1 is solo.
var _party_size := HeroKits.PARTY_SIZE
## Host: which online player is choosing their hero, counting the guests' seats, or -1.
var _asking := -1
## Host: a run is on, so the screens between places are shown to guests.
var _in_run := false
## Guest: the host's screen we're watching, to go back to after a "leave?".
var _watched: Control
var _watched_view := {}
var _watched_note: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	Tension.tier_changed.connect(_reclaim)
	add_child(_ui)
	Net.enter_requested.connect(_net_enter)
	Net.wait_requested.connect(_net_wait)
	Net.left_game.connect(_net_left)
	Net.joined_game.connect(func() -> void: _net_wait("Connected. You'll join the host in the next place they go."))
	Net.guests_changed.connect(_on_guests_changed)
	Net.parley_opened.connect(_on_parley)
	Net.case_opened.connect(_remote_case)
	Net.hero_asked.connect(_guest_choose)
	Net.hero_chosen.connect(_on_hero_chosen)
	Net.screen_shared.connect(_watch_screen)
	Net.screen_focus.connect(_watch_focus)
	Net.screen_unshared.connect(_unwatch)
	if get_parent() == get_tree().root:
		Journey.chooser = _choose_dice  # the real game asks about Luck and Omen; tests decide for themselves
	_ui.child_entered_tree.connect(func(node: Node) -> void:
		if _in_run and _asking < 0 and node is Control:
			Net.share_screen(node)
		# A check was just made: its dice roll out over whatever it led to.
		if node is MenuScreen and not Journey.pending.is_empty():
			DiceTray.show_pending.call_deferred(_ui))
	show_title()


func _process(_delta: float) -> void:
	if is_instance_valid(_watched) and _watched is MapScreen and _watched.is_inside_tree() and Input.is_action_just_pressed("ui_cancel"):
		_ask_to_leave()
		return
	if _case or _seating or Engine.get_process_frames() == _case_shut:
		return
	if _shrine_menu:
		# Trouble gets you off your knees. Esc is both pause and back, so no pausing here.
		if Tension.fighting or not _kneeling.is_up():
			_leave_shrine()
	elif Input.is_action_just_pressed("pause") and _level:
		if _pause_menu == null and Controls.using_pad and Input.is_action_pressed("modifier") and _level is JourneyLevel:
			return  # LB+Menu: the road chart, which the player's controller asks for
		if _pause_menu:
			resume()
		else:
			pause()
	# Swapping heroes and opening backpacks belong to each player's controller: see case_requested.


func show_title() -> void:
	_in_run = false
	_in_lobby = false
	_clear()
	Sfx.ambience("")
	_mouse(false)
	Saves.migrate()  # the one save from before slots becomes the first slot
	var lines: Array[String] = ["Something is flowering under the old road."]
	if Net.is_host():
		lines.append("Hosting online, port %d: %d guest machine%s, %d player%s." % [Net.PORT, Net.guests.size(), "" if Net.guests.size() == 1 else "s",
			Controls.remote_seats().size(), "" if Controls.remote_seats().size() == 1 else "s"])
	var saved := Saves.slots().size()
	_ui.add_child(MenuScreen.create("The Black Bloom", lines, [
		["New Party", _ask_way.bind(false), "A new party, with its own heroes, household and Estate, kept in a save of its own."],
		["Load Game", _ask_way.bind(true), ("%d saved part%s. Pick up a trip where you last rested, or set out again with heroes you've made." % [saved, "y" if saved == 1 else "ies"])
			if saved > 0 else "Nothing saved yet. A party's trip is saved at every rest and at the end of every Term."],
		["Settings", show_settings, "Controls, graphics and sound."],
		["How to play", func() -> void:
			_clear()
			_ui.add_child(MenuScreen.create("How to play", HOW_TO_PLAY, [["Back", show_title]], show_title))],
		["How it works", show_how_it_works, "The rules in plain words, a topic at a time."],
		["Quit", get_tree().quit],
	]))


func show_settings() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Settings", [] as Array[String], [
		["Controls", show_controls],
		["Graphics: %s" % Graphics.label(), _choose_graphics.bind(show_settings), "How the world is lit and graded.\n\n" + Graphics.TEXT[Graphics.current()]],
		["Sound", _choose_sound.bind(show_settings, 0), SOUND_TEXT],
		["Back", show_title],
	], show_title))


# --- New Party and Load Game: offline or online, the party table, the starting area ---

var _loading := false          ## Load Game's way through, not New Party's
var _in_lobby := false         ## the host's page while guests join
var _fresh_slot := ""          ## a New Party's slot, until the party sets out: gone again if it backs out empty
## The party table: one place a hero, {kind: "player", "guest" or "ai", sheet: CharacterSheet or null, ready: a ready-made companion}.
var _places: Array[Dictionary] = []
var _seated: Array[int] = []      ## the devices seated when the party table opened the players screen; empty for one player
## Companions chosen on the party table, after the players' own heroes. begin_with() takes them.
var _ai_picks: Array[CharacterSheet] = []


## Offline or online, for a New Party or a Load Game.
func _ask_way(loading: bool) -> void:
	_loading = loading
	_in_lobby = false
	_clear()
	var lines: Array[String] = ["Offline plays on this machine: alone, or sharing the screen with up to three more.",
		"Online, one machine hosts and friends on others join it."]
	_ui.add_child(MenuScreen.create("Load Game" if loading else "New Party", lines, [
		["Offline", _offline],
		["Online", show_online],
		["Back", _back_to_title],
	], _back_to_title))


func _back_to_title() -> void:
	_drop_fresh_slot()
	show_title()


## Offline: who plays at this screen, then on.
func _offline() -> void:
	if Net.is_host():
		Net.leave()
	_clear()
	var screen := PlayersScreen.new()
	screen.done.connect(_after_players)
	screen.cancelled.connect(_ask_way.bind(_loading))
	_ui.add_child(screen)


func _after_players() -> void:
	if _loading:
		_load_list()
	else:
		_new_party()


func show_online() -> void:
	_in_lobby = false
	_clear()
	var lines: Array[String] = [
		"The host runs the game. Everyone else joins with the host's address, on port %d: the host forwards that port on their router." % Net.PORT,
		"Each machine can bring up to four players, sharing its screen. Everyone plays every place: dungeons, the road and the towns. The host's menus show on every screen, and each player packs their own backpack and chooses their own hero.",
	]
	var entries: Array = []
	if Net.is_host():
		entries.append(["Back to the lobby", _lobby])
	else:
		entries.append(["Host a game", _host_game, "Your machine runs the game. Friends join you, then you choose the party and where it starts."])
		entries.append(["Join a game", _join_for_party, "Join a friend's game. Your heroes are kept on this machine: %s." % (
			"choose which saved party's heroes you bring" if _loading else "the ones you make go in a new save")])
	entries.append(["Back", _ask_way.bind(_loading)])
	_ui.add_child(MenuScreen.create("Load Game: online" if _loading else "New Party: online", lines, entries, _ask_way.bind(_loading)))


func _host_game() -> void:
	var err := Net.host()
	if err != OK:
		_clear()
		_ui.add_child(MenuScreen.create("Online", ["Couldn't host on port %d. Is another game already using it?" % Net.PORT] as Array[String],
			[["Back", show_online]], show_online))
		return
	_lobby()


## The host waits for guests here; they can join until the party sets out.
func _lobby() -> void:
	_clear()
	_in_lobby = true
	var lines: Array[String] = ["Hosting: %d guest machine%s, %d player%s." % [Net.guests.size(), "" if Net.guests.size() == 1 else "s",
		Controls.remote_seats().size(), "" if Controls.remote_seats().size() == 1 else "s"]]
	var here := Net.local_addresses()
	lines.append("On your home network, guests join at %s. Over the internet they need your public address (your router shows it), and port %d forwarded to this machine." % [
		" or ".join(here) if not here.is_empty() else "this machine's address", Net.PORT])
	lines.append("Build %d: every guest needs the same one." % Net.build())
	var entries: Array = [
		["Players at this screen: %d" % Controls.local_seats().size(), func() -> void:
			_in_lobby = false
			_clear()
			var screen := PlayersScreen.new()
			screen.done.connect(_lobby)
			screen.cancelled.connect(_lobby)
			_ui.add_child(screen)],
		["Continue", func() -> void:
			_in_lobby = false
			_after_players(), "On to %s. Guests who join later can still take a place until the party sets out." % ("your saves" if _loading else "the party")],
		["Stop hosting", func() -> void:
			Net.leave()
			show_online()],
	]
	_ui.add_child(MenuScreen.create("Hosting", lines, entries, func() -> void:
		Net.leave()
		show_online()))


func _join_for_party() -> void:
	if _loading:
		_load_list(true)
		return
	_fresh_slot = Saves.new_slot("A party online")
	show_join()


# --- The saves ---

## Load Game's list: every saved party, the latest first, and Delete Saves.
func _load_list(then_join := false) -> void:
	_clear()
	var entries: Array = []
	for m: Dictionary in Saves.slots():
		entries.append([String(m.name), _open_slot.bind(String(m.id), then_join), _slot_text(m)])
	var lines: Array[String] = ["Which party?" if not entries.is_empty() else "Nothing saved yet. A party's trip is saved at every rest and at the end of every Term."]
	if not entries.is_empty():
		entries.append(["Delete Saves", _delete_saves.bind(then_join), "Remove a saved party for good: its heroes, household, Estate and any trip in progress."])
	entries.append(["Back", _ask_way.bind(true)])
	_ui.add_child(MenuScreen.create("Load Game", lines, entries, _ask_way.bind(true)))


func _slot_text(m: Dictionary) -> String:
	var heroes: Array = m.get("heroes", [])
	var who := ", ".join(heroes.map(func(h: Array) -> String: return "%s (level %d %s)" % [h[0], int(h[2]), h[1]])) if not heroes.is_empty() else "No heroes yet"
	var when := Time.get_datetime_string_from_unix_time(int(m.get("played", 0)), true).left(16)
	return "[color=#d8b65a]%s[/color]\n%s\n%s\nLast played %s." % [m.name, who, ("On a trip: " + String(m.where)) if m.get("trip", false) else String(m.get("where", "Between trips")), when]


func _open_slot(id: String, then_join := false) -> void:
	Saves.use(id)
	_fresh_slot = ""
	if then_join:
		show_join()
	elif Saves.has_run():
		_continue_trip()
	else:
		_new_places()
		_party_table()


func _delete_saves(then_join := false) -> void:
	_clear()
	var entries: Array = []
	for m: Dictionary in Saves.slots():
		entries.append([String(m.name), _confirm_delete_save.bind(m, then_join), _slot_text(m)])
	entries.append(["Back", _load_list.bind(then_join)])
	_ui.add_child(MenuScreen.create("Delete Saves", ["Which party goes? A deleted save is gone for good."] as Array[String], entries, _load_list.bind(then_join)))


func _confirm_delete_save(m: Dictionary, then_join: bool) -> void:
	_clear()
	var back := _delete_saves.bind(then_join)
	_ui.add_child(MenuScreen.create("Delete %s?" % m.name, [_slot_text(m).get_slice("\n", 1), "Its heroes, household, Estate and any trip in progress go. This can't be undone."] as Array[String], [
		["Keep it", back],
		["Delete it for good", func() -> void:
			Saves.delete_slot(String(m.id))
			if Saves.slots().is_empty():
				_load_list(then_join)
			else:
				_delete_saves(then_join)],
	], back))


## A New Party: a slot of its own, kept only if the party sets out (or someone is made for it).
func _new_party() -> void:
	_drop_fresh_slot()
	_fresh_slot = Saves.new_slot("A new party")
	_new_places()
	_party_table()


func _drop_fresh_slot() -> void:
	if _fresh_slot and Saves.slot == _fresh_slot and Roster.all().is_empty() and not Saves.has_run():
		Saves.delete_slot(_fresh_slot)
	_fresh_slot = ""


# --- The party table ---

func _new_places() -> void:
	_places.clear()
	_ai_picks.clear()
	for i in mini(Controls.local_seats().size(), HeroKits.PARTY_SIZE):
		_places.append({"kind": "player", "sheet": null, "ready": false})
	for i in mini(Controls.remote_seats().size(), HeroKits.PARTY_SIZE - _places.size()):
		_places.append({"kind": "guest", "sheet": null, "ready": false})
	while _places.size() < HeroKits.PARTY_SIZE:
		_places.append({"kind": "ai", "sheet": null, "ready": false})


func _place_name(sheet: CharacterSheet) -> String:
	return "%s, level %d %s" % [sheet.name, sheet.level, sheet.job]


func _taken() -> Array:
	return _places.filter(func(p: Dictionary) -> bool: return p.sheet != null).map(func(p: Dictionary) -> String: return (p.sheet as CharacterSheet).name)


func _party_table(note := "") -> void:
	_clear()
	Controls.hand_menus_to(Controls.seats[0].device)
	var lines: Array[String] = ["Up to four go down. Each player makes or picks their own hero; the other places are companions, played by the AI. An empty place goes unfilled."]
	if note:
		lines.append(note)
	var entries: Array = []
	for i in _places.size():
		var p: Dictionary = _places[i]
		match String(p.kind):
			"player":
				entries.append(["Player %d: %s" % [i + 1, _place_name(p.sheet) if p.sheet else "choose a hero"], _choose_place.bind(i),
					"Player %d's own hero: made in the creator, one you've made before, an heir, or a ready-made one. Chosen on their own controller." % (i + 1)])
			"guest":
				entries.append(["Player %d (online): chooses on their own screen" % (i + 1), Callable()])
			_:
				entries.append(["Companion: %s" % (_place_name(p.sheet) if p.sheet else "empty place"), _choose_companion.bind(i),
					"A companion, played by the AI. Pick one of ours, one of your own heroes, or make one."])
	if _places.any(func(p: Dictionary) -> bool: return p.kind == "ai" and p.sheet == null):
		entries.append(["Fill with our companions", _fill_places, "Every empty place gets one of our companions, the callings the party lacks first, at the party's level."])
	entries.append(["Players at this screen: %d" % Controls.local_seats().size(), _table_players, "Add a player, or take one out. Everyone still playing keeps the hero they've chosen."])
	entries.append(["Set out", _party_sets_out, "Choose where the party starts."])
	entries.append(["Back", func() -> void:
		_drop_fresh_slot()
		_ask_way(_loading)])
	_ui.add_child(MenuScreen.create("Load Game: the party" if _loading else "New Party", lines, entries, func() -> void:
		_drop_fresh_slot()
		_ask_way(_loading)))


## Who plays at this screen, changed from the party table.
func _table_players() -> void:
	_clear()
	var screen := PlayersScreen.new()
	screen.done.connect(func() -> void: _reseat_places(screen.devices))
	screen.cancelled.connect(_party_table)
	_ui.add_child(screen)
	_seated = screen.devices.duplicate()


## The table again for the players there are now. Each keeps their hero, by their device, and the companions stay.
func _reseat_places(now: Array[int]) -> void:
	var mine := _places.filter(func(p: Dictionary) -> bool: return p.kind == "player")
	var guests := _places.filter(func(p: Dictionary) -> bool: return p.kind == "guest")
	var ais := _places.filter(func(p: Dictionary) -> bool: return p.kind == "ai" and p.sheet != null)
	_new_places()
	for i in _places.size():
		match String(_places[i].kind):
			"player":
				var was := _seated.find(now[i]) if i < now.size() else -1
				if _seated.is_empty() and i == 0:
					was = 0  # alone until now, on any device
				if was >= 0 and was < mine.size():
					_places[i] = mine[was]
			"guest":
				if not guests.is_empty():
					_places[i] = guests.pop_front()
			_:
				if not ais.is_empty():
					_places[i] = ais.pop_front()
	_party_table()


## A player's own place: chosen on their own controller.
func _choose_place(i: int) -> void:
	_clear()
	var seats := Controls.local_seats()
	Controls.hand_menus_to(seats[mini(i, seats.size() - 1)].device)
	var taken := _taken()
	var back := _party_table.bind("")
	var put := func(sheet: CharacterSheet, ready := false) -> void:
		_places[i].sheet = sheet
		_places[i].ready = ready
		_party_table()
	var entries: Array = [["Create a character", func() -> void:
		_clear()
		var creator := CreatorScreen.open(_choose_place.bind(i))
		creator.created.connect(func(sheet: CharacterSheet) -> void:
			Roster.add(sheet)
			put.call(sheet))
		_ui.add_child(creator)]]
	for heir: Dictionary in Legacy.heirs():
		entries.append(["Take up %s's place: %s, level %d" % [heir.from, heir.name, heir.level], _raise_heir.bind(heir, func(sheet: CharacterSheet) -> void: put.call(sheet)),
			"%s's Scion, of %s. Made in the creator, with the Experience for level %d and the first training to it free, half %s's Influence in each town, and their share of the Holdings." % [
				heir.from, heir.line, heir.level, heir.from]])
	for sheet: CharacterSheet in Roster.all():
		if not sheet.name in taken:
			entries.append([_place_name(sheet), put.bind(sheet)])
	for sheet: CharacterSheet in HeroKits.companions():
		if not sheet.name in taken:
			entries.append(["%s, %s (ready-made)" % [sheet.name, sheet.job], put.bind(sheet, true)])
	_offer_delete(entries, _choose_place.bind(i), taken)
	entries.append(["Back", back])
	var lines: Array[String] = []
	if Controls.sharing():
		lines.append("%s chooses." % PlayersScreen.device_name(seats[mini(i, seats.size() - 1)].device))
	_ui.add_child(MenuScreen.create("Player %d: who are you?" % (i + 1), lines, entries, back))


## A companion's place: one of ours, one of your own heroes, one made now, or nobody.
func _choose_companion(i: int) -> void:
	_clear()
	var taken := _taken()
	var back := _party_table.bind("")
	var put := func(sheet: CharacterSheet, ready := false) -> void:
		_places[i].sheet = sheet
		_places[i].ready = ready
		_party_table()
	var entries: Array = []
	for sheet: CharacterSheet in HeroKits.companions():
		if not sheet.name in taken:
			entries.append(["%s, %s" % [sheet.name, sheet.job], put.bind(sheet, true), "One of our companions. They keep pace with the party's level."])
	for sheet: CharacterSheet in Roster.all():
		if not sheet.name in taken:
			entries.append([_place_name(sheet) + " (yours)", put.bind(sheet), "One of your own heroes, played by the AI this trip."])
	entries.append(["Create a companion", func() -> void:
		_clear()
		var creator := CreatorScreen.open(_choose_companion.bind(i))
		creator.created.connect(func(sheet: CharacterSheet) -> void:
			Roster.add(sheet)  # kept with this party's heroes, for later trips
			put.call(sheet))
		_ui.add_child(creator), "Make them in the creator. They're kept with this party's heroes."])
	entries.append(["Leave the place empty", put.bind(null)])
	entries.append(["Back", back])
	_ui.add_child(MenuScreen.create("A companion", [] as Array[String], entries, back))


## Every empty companion's place filled, the callings the party lacks first.
func _fill_places() -> void:
	var have: Array[CharacterSheet] = []
	for p in _places:
		if p.sheet:
			have.append(p.sheet)
	var empty := _places.filter(func(p: Dictionary) -> bool: return p.kind == "ai" and p.sheet == null)
	var guests := _places.filter(func(p: Dictionary) -> bool: return p.kind == "guest").size()
	var filled := HeroKits.fill_party_with(have, mini(have.size() + empty.size(), HeroKits.PARTY_SIZE - guests))
	for k in mini(empty.size(), filled.size() - have.size()):
		empty[k].sheet = filled[have.size() + k]
		empty[k].ready = true
	_party_table()


func _party_sets_out() -> void:
	if _places.any(func(p: Dictionary) -> bool: return p.kind == "player" and p.sheet == null):
		_party_table("Every player needs a hero first.")
		return
	_starting_area()


## Where the party starts: a town, with its own job at the inn and the board in the square.
func _starting_area() -> void:
	_clear()
	var entries: Array = []
	for key: String in Run.CONTRACTS:
		if Run.has_town(key):
			var c: Dictionary = Run.CONTRACTS[key]
			var region := String(Board.REGION_NAME[Board.REGION.get(key, "crypt")])
			entries.append([String(c.town), _start_at.bind(key), "[color=#d8b65a]%s[/color]\n%s.\n\nThe local job: %s. Every town also has a contract board, made fresh each run." % [
				c.town, region.left(1).to_upper() + region.substr(1), c.name]])
	entries.append(["The endless dungeon (practice)", _start_at.bind(""), "Straight down, no town and no road: deeper and deeper until you leave. Nothing is saved."])
	entries.append(["Back", _party_table.bind("")])
	_ui.add_child(MenuScreen.create("Where do you start?", [] as Array[String], entries, _party_table.bind("")))


func _start_at(key: String) -> void:
	_contract = key
	_to_board = false
	_chosen.clear()
	_ai_picks.clear()
	var levels := 0
	var players := 0
	for p in _places:
		if p.kind == "player":
			_chosen.append(p.sheet)
			levels += (p.sheet as CharacterSheet).level
			players += 1
	for p in _places:
		if p.kind == "ai" and p.sheet:
			var sheet: CharacterSheet = p.sheet
			if p.ready:
				sheet.at_level(levels / maxi(players, 1))  # our companions keep pace
			_ai_picks.append(sheet)
	_party_size = players + _places.filter(func(p: Dictionary) -> bool: return p.kind == "guest").size() + _ai_picks.size()
	if _fresh_slot:
		Saves.rename("%s's party" % _chosen[0].name)
		_fresh_slot = ""
	Controls.hand_menus_to(Controls.seats[0].device)
	_ask_guests(0)


## Load Game, with a trip saved: back where the party last rested.
func _continue_trip() -> void:
	var where := Saves.load_run()
	_in_run = true
	_contract = Run.contract
	_party_size = Run.party.size()
	_ai_picks.clear()
	match where:
		"town":
			_dice = Journey.new()
			_dice.rng.seed = hash([Run.seed_value, "town", Run.contract, Run.watch])
			enter_town()
		"estate":
			enter_estate("Back at the Estate")
		"road":
			_next_leg()
		_:
			show_map()


## The trip saved where it stands (the host's, and only in a town's run: the endless dungeon isn't saved).
func _autosave(where: String) -> void:
	_save_due = ""
	if Net.is_guest() or Run.contract.is_empty():
		return
	Saves.save_run(where)
	Saves.note(_party_list(), _where_words(where))


## Who's in the party, for the Load Game list: [[name, calling, level]].
func _party_list() -> Array:
	return Run.party.map(func(m: Dictionary) -> Array:
		var sheet: Dictionary = m.data.get("sheet", {})
		return [String(m.data.name), String(sheet.get("job", "")), int(sheet.get("level", 1))])


## A rest inside a level is saved once the party steps away from the fire, when the level hands its heroes back.
var _save_due := ""


func _where_words(where: String) -> String:
	match where:
		"town":
			return "in %s" % _job("town")
		"estate":
			return "at the Estate"
		"road":
			return "on the road to %s" % (_road_end(Run.journey) if Run.journey and Run.journey.to else _job("place"))
	return "in %s, depth %d" % [_job("place"), Run.depth]


func show_join() -> void:
	_clear()
	var screen := JoinScreen.new()
	screen.back.connect(show_online)
	screen.joining.connect(func(address: String, port: int) -> void:
		if Net.join(address, port) != OK:
			_net_left("Couldn't start connecting to %s." % address)
		else:
			_net_wait("Connecting to %s..." % address))
	_ui.add_child(screen)


## A guest between dungeons.
func _net_wait(text: String) -> void:
	if not Net.is_guest():
		return
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create("Online", [text] as Array[String], [["Leave the game", _leave_online]], _leave_online))


## A guest: the host is choosing, between places. The same screen here, to watch.
func _watch_screen(view: Dictionary) -> void:
	if not Net.is_guest():
		return
	if _level and _level.mirror:
		_watch_over(view)
		return
	_clear()
	_mouse(false)
	_watched_view = view
	if view.kind == "map":
		Run.load_net_snapshot(view.run)
		Run.map = DungeonMap.new()
		Run.map.nodes.assign(view.nodes)
		Run.map.depth = view.depth
		Run.current_id = view.current
		Tension.value = view.tension
		var chart := MapScreen.new()
		chart.watching = true
		_watched = chart
	else:
		var lines: Array[String] = []
		lines.assign(view.lines)
		var menu := MenuScreen.create(view.heading, lines, _watched_entries(view), _ask_to_leave, view.dim)
		menu.focus = maxi(view.focus, 0)
		_watched = menu
	_ui.add_child(_watched)
	_ui.add_child(_watching_note())


## In a level with the host: their menu goes over it, to watch, until they shut it.
func _watch_over(view: Dictionary) -> void:
	_unwatch()
	if view.kind != "menu":
		return
	var lines: Array[String] = []
	lines.assign(view.lines)
	var menu := MenuScreen.create(view.heading, lines, _watched_entries(view), Callable(), view.dim)
	menu.focus = maxi(view.focus, 0)
	_watched = menu
	_watched_note = _watching_note("The host chooses.")
	_ui.add_child(menu)
	_ui.add_child(_watched_note)
	_mouse(false)


## The host's entries, to watch: the same buttons, headings and details, pressing nothing.
func _watched_entries(view: Dictionary) -> Array:
	var out: Array = []
	var details: Array = view.get("details", [])
	var headings: Array = view.get("headings", [])
	for i in view.labels.size():
		out.append([view.labels[i], Callable() if i in headings else func() -> void: pass, details[i] if i < details.size() else ""])
	return out


func _unwatch() -> void:
	for node: Node in [_watched, _watched_note]:
		if is_instance_valid(node):
			node.queue_free()
	_watched = null
	_watched_note = null
	if _level and _level.mirror and _case == null:
		_mouse(true)


func _watching_note(text := "The host chooses.   [Esc / B] Leave the game") -> Control:
	var note := Label.new()
	note.text = text
	note.add_theme_font_override("font", Ui.font())
	note.add_theme_font_size_override("font_size", 18)
	note.add_theme_color_override("font_color", Color(Ui.BONE, 0.6))
	note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	note.position -= Vector2(40, 40)
	note.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return note


func _watch_focus(index: int) -> void:
	if not is_instance_valid(_watched):
		return
	if _watched is MenuScreen:
		(_watched as MenuScreen).show_focus(index)
	elif _watched is MapScreen:
		(_watched as MapScreen).show_selected(index)


func _ask_to_leave() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Leave the game?", [] as Array[String],
		[["Stay", _watch_screen.bind(_watched_view)], ["Leave the game", _leave_online]], _watch_screen.bind(_watched_view)))


func _net_left(reason: String) -> void:
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create("Online", [reason] as Array[String], [["Back", show_title]], show_title))


func _leave_online() -> void:
	Net.leave()
	show_title()


## A guest: the host has gone into a dungeon. Build the same one, and mirror it.
func _net_enter(message: Dictionary) -> void:
	_clear()
	Run.load_net_snapshot(message.run)
	Run.journey = Journey.from_net(message.journey) if not message.get("journey", {}).is_empty() else null
	Tension.value = message.tension
	_level = NodeLevel.open(message.info) if message.get("place", "node") == "node" else JourneyLevel.open_mirror(message)
	_level.mirror = true
	_level.phase = message.phase
	_add_hud(_level)
	_world.add_child(_level)
	_mouse(true)


## The host: a guest came or went. Mid-dungeon, they take a hero or hand theirs back.
func _on_guests_changed() -> void:
	if _asking >= 0:
		_ask_guests(_asking)  # whoever is in that place now
		return
	if _in_lobby:
		_lobby()  # the count of guests, as it is now
		return
	if _level and _level.ready_to_play and not _level.mirror:
		_level.reseat()
		_fit_split()


func take_contract(contract: String, board := false) -> void:
	_contract = contract
	_to_board = board
	choose_hero()


## The title's board: which town to start in.
func _board_towns() -> void:
	_clear()
	var entries: Array = []
	for key: String in Run.CONTRACTS:
		if Run.has_town(key):
			entries.append(["%s (%s)" % [Run.CONTRACTS[key].town, Board.REGION_NAME[Board.REGION.get(key, "crypt")]], take_contract.bind(key, true)])
	entries.append(["Back", show_title])
	_ui.add_child(MenuScreen.create("Work from the board", ["Every town has a contract board by its inn. The jobs on it are made fresh each run, from Easy to Extreme by how deep they go."] as Array[String], entries, show_title))


## Who takes a seat, and on what. Two or more share the screen.
func show_players() -> void:
	_clear()
	var screen := PlayersScreen.new()
	screen.done.connect(show_title)
	screen.cancelled.connect(show_title)
	_ui.add_child(screen)


func choose_hero() -> void:
	_chosen.clear()
	_choose_for()


## Each player picks their own hero, on their own controller. Companions fill the rest of the party.
func _choose_for() -> void:
	_clear()
	var i := _chosen.size()
	Controls.hand_menus_to(Controls.local_seats()[i].device)
	var taken := _chosen.map(func(s: CharacterSheet) -> String: return s.name)
	var choices := (Roster.all() + HeroKits.companions()).filter(func(s: CharacterSheet) -> bool: return not s.name in taken)
	var entries: Array = [["Create a character", create_character]]
	for heir: Dictionary in Legacy.heirs():
		entries.append(["Take up %s's place: %s, level %d" % [heir.from, heir.name, heir.level], _raise_heir.bind(heir),
			"%s's Scion, of %s. Made in the creator, with the Experience for level %d and the first training to it free, half %s's Influence in each town, and their share of the Holdings." % [
				heir.from, heir.line, heir.level, heir.from]])
	for sheet: CharacterSheet in choices:
		entries.append(["%s, %s" % [sheet.name, sheet.job], _picked.bind(sheet)])
	entries.append(["Random", func() -> void: _picked(choices.pick_random())])
	_offer_delete(entries, _choose_for, taken)
	if i == 0:
		var least := maxi(Controls.local_seats().size() + Controls.remote_seats().size(), 1)
		_party_size = clampi(_party_size, least, HeroKits.PARTY_SIZE)
		entries.append(["Party: %s" % _party_words(), func() -> void:
			_party_size = least if _party_size >= HeroKits.PARTY_SIZE else _party_size + 1
			_choose_for.call_deferred(),
			"How many heroes go down. Companions make up the numbers. Alone, the dungeon sends one less against you, and nobody comes to pick you up."])
	entries.append(["Back", _unpick])
	var lines := _intro()
	if Controls.sharing():
		lines.push_front("")
		lines.push_front("%s chooses." % PlayersScreen.device_name(Controls.local_seats()[i].device))
	_ui.add_child(MenuScreen.create("Player %d: who are you?" % (i + 1) if Controls.sharing() else "Who are you?", lines, entries, _unpick))


func _party_words() -> String:
	return "alone" if _party_size == 1 else "%d heroes" % _party_size


func _intro() -> Array[String]:
	var lines: Array[String] = [["You go down alone.", "One companion goes down with you.", "Two companions go down with you.", "Three companions go down with you."][_party_size - 1]]
	if Run.CONTRACTS.has(_contract):
		lines.assign(Run.CONTRACTS[_contract].intro)
	return lines


func _picked(sheet: CharacterSheet) -> void:
	_chosen.append(sheet)
	if _chosen.size() < Controls.local_seats().size():
		_choose_for()
		return
	Controls.hand_menus_to(Controls.seats[0].device)
	_ask_guests(0)


## Online: each guest's player chooses on their own screen, one at a time, while the party has room.
## Seats take heroes in order, so someone who leaves it to the companions still holds their place.
func _ask_guests(next: int) -> void:
	var remote := Controls.remote_seats()
	if next >= remote.size() or _chosen.size() >= maxi(_party_size, Controls.local_seats().size()):
		_asking = -1
		begin_with(_chosen[0])
		return
	_asking = next
	_clear()
	_mouse(false)
	Net.ask_hero(remote[next], _chosen.map(func(s: CharacterSheet) -> String: return s.name), _intro())
	var number := Controls.local_seats().size() + next + 1
	var lines: Array[String] = ["Player %d is choosing their hero on their own screen." % number]
	_ui.add_child(MenuScreen.create("Player %d chooses" % number, lines,
		[["Go on without their choice", _companion_for.bind(next)]], func() -> void: pass))


func _companion_for(asked: int) -> void:
	if _asking != asked:
		return
	_chosen.append(HeroKits.fill_party_with(_chosen, _chosen.size() + 1)[_chosen.size()])
	_ask_guests(asked + 1)


func _on_hero_chosen(peer: int, slot: int, sheet: Dictionary) -> void:
	var remote := Controls.remote_seats()
	if _asking < 0 or _asking >= remote.size() or remote[_asking].peer != peer or remote[_asking].slot != slot:
		return
	if sheet.is_empty():
		_companion_for(_asking)
		return
	_chosen.append(CharacterSheet.from_dict(sheet))
	_ask_guests(_asking + 1)


## A guest: the host asks who one of our players is. Their own heroes, or one of their own making.
func _guest_choose(slot: int, taken: Array, intro: Array) -> void:
	_clear()
	_mouse(false)
	var mine := Controls.local_seats()
	var seat := mine[mini(slot, mine.size() - 1)]
	Controls.hand_menus_to(seat.device)
	var send := func(sheet: CharacterSheet) -> void:
		Controls.hand_menus_to(Controls.seats[0].device)
		Net.send_hero(slot, sheet.to_dict() if sheet else {})
		_net_wait("Chosen. Waiting for the others.")
	var choices := (Roster.all() + HeroKits.companions()).filter(func(s: CharacterSheet) -> bool: return not s.name in taken)
	var entries: Array = [["Create a character", func() -> void:
		_clear()
		var creator := CreatorScreen.open(_guest_choose.bind(slot, taken, intro))
		creator.created.connect(func(sheet: CharacterSheet) -> void:
			Roster.add(sheet)
			send.call(sheet))
		_ui.add_child(creator)]]
	for sheet: CharacterSheet in choices:
		entries.append(["%s, %s" % [sheet.name, sheet.job], send.bind(sheet)])
	entries.append(["Random", func() -> void: send.call(choices.pick_random())])
	entries.append(["Leave it to a companion", send.bind(null)])
	_offer_delete(entries, _guest_choose.bind(slot, taken, intro), taken)
	var lines: Array[String] = []
	lines.assign(intro)
	if mine.size() > 1:
		lines.push_front("")
		lines.push_front("%s chooses." % PlayersScreen.device_name(seat.device))
	_ui.add_child(MenuScreen.create("Who are you?", lines, entries, func() -> void: pass))


## Back: the last player chooses again, or with nobody chosen, the title.
func _unpick() -> void:
	if _chosen.is_empty():
		Controls.hand_menus_to(Controls.seats[0].device)
		show_title()
		return
	_chosen.pop_back()
	_choose_for()


## Delete a character: an entry in the hero picker, while there's anyone on the roster to delete.
## back: the picker again. taken: names chosen already, which stay.
func _offer_delete(entries: Array, back: Callable, taken: Array) -> void:
	if _deletable(taken).is_empty():
		return
	entries.append(["Delete a character", _delete_menu.bind(back, taken),
		"Take someone you've made off your list for good. Companions can't be deleted."])


func _deletable(taken: Array) -> Array[CharacterSheet]:
	var out: Array[CharacterSheet] = []
	out.assign(Roster.all().filter(func(s: CharacterSheet) -> bool: return not s.name in taken))
	return out


func _delete_menu(back: Callable, taken: Array) -> void:
	var heroes := _deletable(taken)
	if heroes.is_empty():
		back.call()
		return
	_clear()
	var entries: Array = []
	for sheet in heroes:
		entries.append(["%s, level %d %s %s" % [sheet.name, sheet.level, sheet.heritage, sheet.job], _confirm_delete.bind(sheet, back, taken)])
	entries.append(["Back", back])
	_ui.add_child(MenuScreen.create("Delete a character", ["Who goes? A deleted character is gone for good."] as Array[String], entries, back))


func _confirm_delete(sheet: CharacterSheet, back: Callable, taken: Array) -> void:
	_clear()
	var again := _delete_menu.bind(back, taken)
	var entries: Array = [["Keep %s" % sheet.name, again], ["Delete %s for good" % sheet.name, func() -> void:
		Roster.remove(sheet.id)
		_delete_menu(back, taken)]]
	_ui.add_child(MenuScreen.create("Delete %s?" % sheet.name, ["Level %d %s %s. This can't be undone." % [sheet.level, sheet.heritage, sheet.job]] as Array[String], entries, again))


## A Scion takes up a fallen or retired hero's place: made in the creator, named already.
func _raise_heir(heir: Dictionary, done := Callable()) -> void:
	_clear()
	var creator := CreatorScreen.open(_choose_for if not done.is_valid() else _party_table.bind(""))
	creator.heading = "%s, heir to %s" % [heir.name, heir.from]
	creator.sheet.name = String(heir.name)
	creator.created.connect(func(sheet: CharacterSheet) -> void:
		Legacy.raise_heir(sheet, heir)
		Roster.add(sheet)
		if done.is_valid():
			done.call(sheet)
		else:
			_picked(sheet))
	_ui.add_child(creator)


func create_character() -> void:
	_clear()
	var creator := CreatorScreen.open(_choose_for)
	creator.created.connect(func(sheet: CharacterSheet) -> void:
		Roster.add(sheet)
		_picked(sheet))
	_ui.add_child(creator)


## in_town: false skips the town (tests): outfitted, on the client's opening term, straight to the road.
func begin_with(lead: CharacterSheet, forced_seed := 0, in_town := true) -> void:
	_in_run = true
	var chosen: Array[CharacterSheet] = [lead]
	if _chosen.size() > 1 and _chosen[0] == lead:
		chosen = _chosen.duplicate()
	_chosen.clear()
	chosen.append_array(_ai_picks)  # the party table's companions, after the players' own heroes
	_ai_picks.clear()
	if in_town and Run.has_town(_contract):
		Run.start_party(HeroKits.fill_party_with(chosen, _party_size), forced_seed, _contract, true)
		_start_in_town()
		return
	Run.start_party(HeroKits.fill_party_with(chosen, _party_size), forced_seed, _contract)
	if JourneyCards.BIOME.has(_contract) and _contract != "between":
		Run.journey = Journey.out_to(_contract, Run.seed_value)
		show_caravan()
		return
	show_map()


## How it works: a topic a button, its text beside the list. The topic for where you are comes first.
func _how_menu(back: Callable, dim := 1.0) -> MenuScreen:
	var entries: Array = []
	for id in HowItWorks.order(_level):
		entries.append([HowItWorks.TOPICS[id], func() -> void: pass, HowItWorks.text(id)])  # highlighting it is enough
	entries.append(["Back", back])
	return MenuScreen.create("How it works", [HowItWorks.INTRO] as Array[String], entries, back, dim)


func how_it_works(back: Callable) -> void:
	_paused_with(_how_menu(back, 0.88))


func show_how_it_works() -> void:
	_clear()
	_ui.add_child(_how_menu(show_title))


func show_controls() -> void:
	_clear()
	_ui.add_child(MenuScreen.create("Controls", CONTROLS_TEXT, [["Back", show_title]], show_title))


## Straight in with two ready-made heroes. For tests.
func begin(hero: String, forced_seed := 0, partner := "") -> void:
	Run.start(hero, forced_seed, partner)
	show_map()


func show_map() -> void:
	_clear()
	if _save_due:
		_autosave("dungeon")
	Sfx.ambience("")
	_mouse(false)
	var chart := MapScreen.new()
	chart.travel.connect(travel_to)
	chart.rest.connect(_map_rest)
	chart.marching.connect(_marching.bind(show_map))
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
	if Run.approach == Run.Approach.BREACH and Run.contract.is_empty() and not Run.map.nodes[id].has("assault"):
		Run.crew.moved("breach")
	_level = NodeLevel.open(Run.map.nodes[id])
	_level.finished.connect(_on_node_finished.bind(id))
	_level.retreated.connect(_on_retreated.bind(id))
	_level.party_lost.connect(_on_party_lost)
	_level.parley_requested.connect(_on_parley)
	_level.shrine_requested.connect(_on_shrine)
	_level.camped.connect(func() -> void:
		_sent_out = 0
		_rites.clear()
		_on_camped())
	_level.rout_requested.connect(_on_rout)
	_level.stranded.connect(_on_stranded)
	_add_hud(_level)
	_world.add_child(_level)


func pause() -> void:
	get_tree().paused = true
	_mouse(false)
	_paused_with(MenuScreen.create("Paused", CONTROLS_TEXT, [
		["Resume", resume],
		["Backpack", func() -> void:
			resume()
			open_case(_level.player)],
	] + ([["The road chart", show_road_chart.bind(_reopen.bind(pause))]] if _level is JourneyLevel and not _level is TownLevel and Run.journey else []) + [
		["Lock-on: %s" % ("toggle" if Controls.lock_is_toggle else "hold"), _toggle_lock_mode],
		["Graphics: %s" % Graphics.label(), _choose_graphics.bind(pause), "How the world is lit and graded.\n\n" + Graphics.TEXT[Graphics.current()]],
		["Sound", _choose_sound.bind(pause, 0), SOUND_TEXT],
		["Players: %d" % Controls.local_seats().size(), _change_players],
	] + _flashback_entries() + [
		["The Party", _party_sheet.bind(_reopen.bind(pause)), "Everyone's sheet: attributes, skills, moves, and what your Followers can do."],
		["How it works", how_it_works.bind(_reopen.bind(pause)), "The rules in plain words, a topic at a time: fighting, checks and dice, Tension, resting, the road and the towns."],
		["Marching order: %s first" % Run.party[Run.march()[0]].data.name, _marching.bind(pause), MARCHING_TEXT],
		[_luck_omen_label(), _choose_omen.bind(0), OMEN_TEXT],
		["Leave the game" if Net.is_guest() else "Abandon the run", _abandon],
	], resume, 0.88))


## Heroes with room left for a Flashback. A guest's packs are the host's to change.
func _flashback_entries() -> Array:
	var out: Array = []
	if Net.is_guest():
		return out
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if member.alive and not member.get("lost", false) and member.data.has("sheet") and member.case != null and Flashback.kept(member.case) > 0:
			out.append(["Flashback: %s (%d)" % [member.data.name, Flashback.kept(member.case)], _flashback.bind(i, _reopen.bind(pause)),
				"\"I packed one of those.\" %s left room for it in town. Out of a fight, fill it with a Simple piece of their own gear, a treat or spare light, at full price." % member.data.name])
	return out


func _flashback(i: int, back: Callable, note := "") -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var entries: Array = []
	if Tension.fighting:
		lines.append("Not in the middle of a fight.")
	else:
		lines.append("What did %s pack for just this? You have %d coin." % [sheet.name, Run.coins])
		for goods in Flashback.goods(sheet):
			entries.append(["%s (%d coin)" % [goods.name, goods.price], _flash_back_to.bind(i, goods, back), Items.describe(goods.item)])
	entries.append(["Back", back])
	_paused_with(MenuScreen.create("Flashback: %s" % sheet.name, lines, entries, back, 0.88))


func _flash_back_to(i: int, goods: Dictionary, back: Callable) -> void:
	if Run.coins < int(goods.price):
		_flashback.call_deferred(i, back, "You can't have paid for that.")
		return
	var problem := Flashback.pack_it(Run.party[i].case, goods.item)
	if not problem.is_empty():
		_flashback.call_deferred(i, back, problem)
		return
	Run.coins -= int(goods.price)
	Sfx.play("coin")
	if goods.item.kind in ["torch", "oil"]:
		Run.light_up()
	if _level and i < _level.heroes.size():
		_level.dress(i)
	Events.say("%s had it all along: %s." % [Run.party[i].data.name, goods.name], Color("d8b65a"))
	back.call_deferred()


## In town: leave room for a Flashback, or have it back.
func _keep_room(i: int, leave: bool) -> void:
	var pack: Backpack = Run.party[i].case
	if leave:
		_outfitter.call_deferred("%s leaves room in their pack for something they'll think of." % Run.party[i].data.name if pack.stow(Flashback.room())
			else "There's no room in %s's pack to leave any." % Run.party[i].data.name)
		return
	for item: Dictionary in pack.items():
		if item.kind == "flashback":
			pack.remove(item)
			break
	_outfitter.call_deferred("%s takes the room back." % Run.party[i].data.name)


const OMEN_TEXT := "When a check fails, you choose: spend Luck if it could save it, then call on Omen dice. Omen is a d6 each, up to 3, rolled only while they could still save it. Every die rolled goes to the dungeon, to spend against you. A 1 on any of them is a Reckoning: the check fails, the dungeon takes 3 more, and its next spend isn't held to 3. Turn the questions off here if you'd rather not be asked."


func _luck_omen_label() -> String:
	if Run.ask_luck and Run.ask_omen:
		return "Luck and Omen: ask me"
	return "Luck: %s, Omen: %s" % ["ask me" if Run.ask_luck else "spent for me", "ask me" if Run.ask_omen else "never"]


func _choose_omen(focus := 0) -> void:
	var entries: Array = [
		[("● " if Run.ask_luck else "○ ") + "Ask me before spending Luck", func() -> void:
			Run.ask_luck = not Run.ask_luck
			_choose_omen(0), "On: you choose whether Luck saves a failed check. Off: it's spent for you whenever it could."],
		[("● " if Run.ask_omen else "○ ") + "Ask me about Omen dice", func() -> void:
			Run.ask_omen = not Run.ask_omen
			_choose_omen(1), "On: you choose how many Omen dice to roll on a failed check, or none. Off: never call on Omen."],
		["Back", _reopen.bind(pause)]]
	var menu := MenuScreen.create("Luck and Omen", [OMEN_TEXT] as Array[String], entries, _reopen.bind(pause), 0.88)
	_paused_with(menu)
	menu.show_focus(focus)


const MARCHING_TEXT := "Who walks first. Out of a fight, you walk whoever is first in line, and your own hero follows in their place. The moment a fight starts, or you reach for a weapon or a move, you're your own hero again."


## Set the marching order. back: the screen to go back to (the pause menu, or the chart).
func _marching(back: Callable, note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var order := Run.march()
	for n in order.size():
		var member: Dictionary = Run.party[order[n]]
		lines.append("%d. %s, %s%s%s" % [n + 1, member.data.name, member.data.get("job", member.id), " (you)" if order[n] == Run.lead else "",
			"" if member.alive else " - dead"])
	lines.append(MARCHING_TEXT)
	var entries: Array = []
	for i in order:
		if not Run.party[i].alive:
			continue
		var name: String = Run.party[i].data.name
		if order[0] != i:
			entries.append(["%s walks first" % name, func() -> void:
				Run.march_first(i)
				_marched()
				_marching.call_deferred(back, "%s takes the front." % name)])
		if order[-1] != i:
			entries.append(["%s walks last" % name, func() -> void:
				Run.march_last(i)
				_marched()
				_marching.call_deferred(back, "%s brings up the rear." % name)])
	if not Run.marching.is_empty():
		entries.append(["You walk first, as ever", func() -> void:
			Run.marching.clear()
			_marched()
			_marching.call_deferred(back, "You lead again.")])
	entries.append(["Back", func() -> void: back.call_deferred()])
	if _level:
		_ask("Marching order", lines, entries, back)
	else:
		_clear()
		_ui.add_child(MenuScreen.create("Marching order", lines, entries, back))


## The order changed: whoever was walking in front gives way to the new one.
func _marched() -> void:
	if _level and _level.player:
		_level.player.stop_leading()
		_level._update_leaders()


func _paused_with(menu: MenuScreen) -> void:
	if _pause_menu:
		_pause_menu.queue_free()
	_pause_menu = menu
	_ui.add_child(_pause_menu)
	_hud.hide()  # or its text shows through the menu


## Your backpack, over the paused dungeon. Sharing a screen, whoever asked has it.
func open_case(who: PlayerController = null) -> void:
	if who == null:
		who = _level.player
	if who.watching:
		return
	if who.seat.is_remote():
		Net.open_case(who)  # on their own screen, and the game goes on
		return
	get_tree().paused = true
	_mouse(false)
	_case = CaseScreen.create(_level, _level.heroes.find(who.fighter), who.seat)
	_case.closed.connect(_close_case)
	_ui.add_child(_case)
	_hud.hide()


## A guest: the host lent us the packs. Nothing pauses: the host's game goes on.
func _remote_case(slot: int, me: int, ground: Backpack) -> void:
	if _level == null or _case or me >= _level.heroes.size():
		Net.case_shut(slot, ground.items())
		return
	var mine := Controls.local_seats()
	_mouse(false)
	_case = CaseScreen.create(_level, me, mine[mini(slot, mine.size() - 1)])
	_case.remote = true
	_case.ground = ground
	_case.closed.connect(func() -> void:
		Net.case_shut(slot, _case.dropped)
		_case.queue_free()
		_case = null
		_case_shut = Engine.get_process_frames()
		_hud.show()
		_mouse(true))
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
	if who == null and _level is JourneyLevel and not _level is LostLevel and not _level is TownLevel and (_level as JourneyLevel).can_break():
		_ask_break_rank()
		return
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


## Join or leave mid-run. Newcomers take a hero nobody holds; those who leave hand theirs to the AI.
func _change_players() -> void:
	if _pause_menu:
		_pause_menu.queue_free()
		_pause_menu = null
	_seating = PlayersScreen.new()
	_ui.add_child(_seating)
	_seating.done.connect(func() -> void:
		_seating.queue_free()
		_seating = null
		_case_shut = Engine.get_process_frames()  # its Start mustn't also unpause
		_level.reseat()
		_fit_split()
		pause())
	_seating.cancelled.connect(func() -> void:
		_seating.queue_free()
		_seating = null
		_case_shut = Engine.get_process_frames()
		pause())


## A pane for each player, or none for one.
func _fit_split() -> void:
	var split: SplitScreen = null
	for child in _ui.get_children():
		if child is SplitScreen and not child.is_queued_for_deletion():
			split = child
	if Controls.sharing() and split:
		split.rebuild()
	elif Controls.sharing():
		split = SplitScreen.new()
		split.level = _level
		split.hud = _hud
		split.process_mode = Node.PROCESS_MODE_ALWAYS
		_ui.add_child(split)
		_ui.move_child(split, _hud.get_index())
	elif split:
		split.dissolve()


const SOUND_TEXT := "How loud each kind of sound is: blows and steps, cries, the air of each place, and the menus."
const SOUND_CHANNELS := {
	"Effects": "Blows, blocks, footsteps, shots and spells.",
	"Voices": "Denizens crying out, and a Nemesis finding you.",
	"Ambience": "Each place's air, and the dungeon's drone, which grows with Tension.",
	"Interface": "Menus, coin and learning something.",
}


## Each channel steps down a fifth at a press, from full to silent and round again. Kept for next time.
func _choose_sound(back: Callable, focus: int) -> void:
	var entries: Array = []
	var i := 0
	for bus: String in SOUND_CHANNELS:
		var at := i
		entries.append([Sfx.label(bus), func() -> void:
			Sfx.next_volume(bus)
			if bus != "Ambience":  # its loops would never stop; the place you're in already plays it
				Sfx.play({"Effects": "hit_slash", "Voices": "goblin_spot", "Interface": "tick"}[bus], null, -8.0, false)
			_choose_sound(back, at), SOUND_CHANNELS[bus]])
		i += 1
	entries.append(["Back", _reopen.bind(back)])
	var menu := MenuScreen.create("Sound", ["Press to turn one down a step. Below silent it comes back at full."] as Array[String], entries, _reopen.bind(back), 0.88)
	if get_tree().paused:
		_paused_with(menu)
	else:
		_clear()
		_ui.add_child(menu)
	menu.show_focus(focus)


## Pick a look; it applies at once to the level you're in, and is kept for next time.
func _choose_graphics(back: Callable) -> void:
	var entries: Array = []
	for i in Graphics.NAMES.size():
		entries.append([("● " if i == Graphics.current() else "○ ") + Graphics.NAMES[i], func() -> void:
			Graphics.choose(i)
			if _level:
				_level.restyle()
			_reopen(back), Graphics.TEXT[i]])
	entries.append(["Back", _reopen.bind(back)])
	var menu := MenuScreen.create("Graphics", ["Fog, light and grade. Changes show at once."] as Array[String], entries, _reopen.bind(back), 0.88)
	if get_tree().paused:
		_paused_with(menu)
	else:
		_clear()
		_ui.add_child(menu)
	menu.show_focus(Graphics.current())


func _reopen(back: Callable) -> void:
	if get_tree().paused:
		resume()
	back.call()


## Tension climbed: the Bloom creeps back into the ground you cleared.
func _reclaim(tier: int, previous: int) -> void:
	if tier <= previous or Run.map == null or Run.contract or Net.is_guest():
		return
	var changed := Run.map.reclaim(tier, Run.current_id)
	if changed > 0:
		Events.say("The Bloom creeps back into %d cleared place%s." % [changed, "" if changed == 1 else "s"], Tension.TIER_COLOR[tier])


func _toggle_lock_mode() -> void:
	Controls.lock_is_toggle = not Controls.lock_is_toggle
	resume()
	pause()


func _abandon() -> void:
	resume()
	if Net.is_guest():
		Net.leave()
	show_title()


func _on_parley(session: ParleySession) -> void:
	_mouse(false)
	var window := ParleyWindow.new()
	window.session = session
	if session.seat.is_remote() and _level:
		for i in _level.players.size():
			if _level.players[i].seat == session.seat:
				window.watching = "Player %d" % (i + 1)
	window.process_mode = Node.PROCESS_MODE_PAUSABLE
	window.closed.connect(func() -> void: _mouse(_level != null))
	_ui.add_child(window)


func _on_shrine(shrine: Shrine, hero: Fighter) -> void:
	_mouse(false)
	_kneeling = hero
	var lines: Array[String] = []
	if not shrine.ritual_only:
		lines.assign(["Take one gift for the next node, and the dungeon gains Omen.", "It spends Omen making new ground more dangerous.", ""])
	var entries: Array = []
	for id: String in shrine.offers():
		var boon: Dictionary = Boons.DATA[id]
		lines.append("%s | %s" % [boon.name, boon.text])
		entries.append(["%s (Omen +%d)" % [boon.name, boon.omen], func() -> void:
			shrine.accept(id)
			_leave_shrine()])
	var feeding := not Run.nemesis.is_empty()
	var shapes: Array[String] = []
	if feeding:
		shapes.append(str(Run.nemesis.shape))
	else:
		shapes.append(shrine.shape)
		for id in Nemeses.known_shapes():
			if not id in shapes:
				shapes.append(id)  # a ritual someone knows: the shrine is only the place
	var who := _level.heroes.find(hero)
	if not Run.nemesis_charges().is_empty():
		lines.append("")
		if feeding:
			lines.append("Or feed %s more of the dungeon's Tension. It grows, and the dungeon calms." % Nemeses.SHAPES[shapes[0]].name)
		elif shapes.size() == 1:
			lines.append("Or pour the dungeon's Tension into one hunter: %s. %s The dungeon calms, but it will find you, and it can't be killed for good." % [Nemeses.SHAPES[shapes[0]].name, Nemeses.SHAPES[shapes[0]].text])
		else:
			lines.append("Or pour the dungeon's Tension into one hunter. The shrine offers one ritual, and the others are ones you know: choose its shape. The dungeon calms, but it will find you, and it can't be killed for good.")
			for id in shapes:
				lines.append("%s | %s" % [Nemeses.SHAPES[id].name, Nemeses.SHAPES[id].text])
		lines.append("The ritual takes ten minutes of your light, and 10 coin a point of Charge.")
	for id in shapes:
		for charge in Run.nemesis_charges():
			entries.append(["%s, Charge %d (Tension -%d, %d coin)" % ["Feed it" if feeding else Nemeses.SHAPES[id].ritual, charge, roundi(charge * Nemeses.PER_CHARGE), charge * Nemeses.COIN_PER_CHARGE], func() -> void:
				shrine.call_nemesis(id, charge, who)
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
	if secured:
		DungeonMap.secure(Run.map.nodes[id])
		if str(Run.map.nodes[id].race) in ["undead", "orc", "workings", "crypt", "wildwood"] or Run.map.nodes[id].kind in CONTRACT_ENDS:
			Run.crew.moved("banished")  # undead and Bloomspawn put down
	else:
		Run.map.nodes[id].status = DungeonMap.Status.BYPASSED
	Run.current_id = id
	if _rest_after_fight:
		_rest_after_fight = false
		if secured:
			_rest_at_checkpoint.call_deferred(["The patrol is dead. The Soldiers that are left close up the Checkpoint again."] as Array[String])
			return
	# A contract's own place ends the job. Its other places (the Deep Workings' galleries) go back to the chart.
	if Run.contract and str(Run.map.nodes[id].kind) in CONTRACT_ENDS:
		if Run.job_kind() != "banish":
			Run.job_progress.heart = true  # not what the client asked for, but the town will hear of it
			if Run.from_town and Run.job == "taken":
				Run.job = "banished" if Run.job_ready() else "unfinished"
			_go_home.call_deferred(enter_town)
			return
		if Run.from_town and Run.job == "taken":
			Run.job = "banished"
		_go_home.call_deferred(_paid if Run.job == "taken" else enter_town)
		return
	show_map.call_deferred()


const CONTRACT_ENDS: Array[String] = ["barrow", "cellar", "breach", "heart"]


## Job done: the pay, the steward's cut, then selling the rest.
func _paid() -> void:
	var pay: int = Run.job_info().pay
	Run.coins += pay
	Run.crew.moved("job_done")
	Run.crew.moved("payday")
	var lines: Array[String] = [_job("done_line"), "%s counts out %d." % [_client(), pay]]
	if Run.cut_owed() > 0:
		_show_cut(lines, [])
	else:
		_show_sale(_job("done"), lines)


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
	lines.append(_cut_line(owed))
	lines.append("Buyers in %s: %s, and the market." % [_job("town"), " and ".join(Run.buyers.map(Factions.display_name))])
	var entries: Array = []
	for i in all.size():
		var find: Dictionary = all[i]
		var offer := Factions.best_offer(find, Run.buyers, Run.standings())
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
			after.append("%s takes Treasure worth %d." % [_client(), given])
			_show_sale(_job("done"), after)])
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
		choice = Run.finds.map(func(f: Dictionary) -> String: return Factions.best_offer(f, Run.buyers, Run.standings())[0])
	var total := 0
	var entries: Array = []
	var all := Run.finds
	for i in all.size():
		var find: Dictionary = all[i]
		var price := Run.price(choice[i], find)
		total += price
		var offers := Factions.offers(find, Run.buyers, Run.standings())
		entries.append(["%s (%s %s): %d from %s%s" % [find.name, find.quality, find.type, price, Factions.display_name(choice[i]),
			"" if offers.size() > 1 else ", nobody else will take it"], _choose_buyer.bind(heading, before, choice, i),
			"[color=#d8b65a]%s[/color]  (%s %s)\n%s\n\nPress to choose who buys it." % [find.name, find.quality, find.type, "\n".join(offers.map(func(o: String) -> String:
				return "  %s: %d%s" % [Factions.display_name(o), Run.price(o, find), "  (chosen)" if o == choice[i] else ""]))]])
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


## Who buys one piece: everyone who'll take it, with what they pay and why.
func _choose_buyer(heading: String, before: Array[String], choice: Array, i: int) -> void:
	var find: Dictionary = Run.finds[i]
	var entries: Array = []
	for o: String in Factions.offers(find, Run.buyers, Run.standings()):
		var why := "The market pays Base Price for anything."
		if Factions.DATA.has(o):
			var f: Dictionary = Factions.DATA[o]
			why = "Pays double for %s and half for %s; won't touch %s." % [f.favours, f.reduced, f.rejects]
		entries.append(["%s: %d%s" % [Factions.display_name(o), Run.price(o, find), "  (chosen)" if o == choice[i] else ""], func() -> void:
			var next := choice.duplicate()
			next[i] = o
			_show_sale.call_deferred(heading, before, next, i + 1), "[color=#d8b65a]%s[/color]\n%s" % [Factions.display_name(o), why]])
	_clear()
	_ui.add_child(MenuScreen.create("Who buys the %s?" % find.name, ["%s, %s %s." % [find.name, find.quality, find.type]] as Array[String], entries,
		func() -> void: _show_sale.call_deferred(heading, before, choice, i + 1)))


func _the_dead() -> Array[String]:
	var dead := Run.party.filter(func(m: Dictionary) -> bool: return not m.alive and not m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	var lost := Run.party.filter(func(m: Dictionary) -> bool: return m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	var lines: Array[String] = []
	if not dead.is_empty():
		lines.append("%s %s dead, and gone for good." % [" and ".join(dead), "is" if dead.size() == 1 else "are"])
	if not lost.is_empty():
		lines.append("%s never came out of the dark." % " and ".join(lost))
	return lines


## Back out the way you came: you stay on the node you entered from.
func _on_retreated(secured: bool, id: int) -> void:
	_rest_after_fight = false
	if not secured:
		Run.crew.moved("retreat")
	if secured and not Run.contract:  # a contract is only done when its job is
		DungeonMap.secure(Run.map.nodes[id])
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
		lines = ["%s %s, and %s keeps %s money." % [_cap(_job("place")), _job("still"), _client(), _job("his")]]
		if Run.from_town and Run.job == "taken" and Run.job_ready():
			Run.job = "banished"  # a Hunt, Retrieve or Survey: done once you're out with it
			_go_home.call_deferred(enter_town)
			return
		if Run.from_town and Run.job == "taken":
			Run.job = "unfinished"
			_go_home.call_deferred(enter_town)
			return
		_go_home.call_deferred(_show_sale.bind("Home", lines))
		return
	_show_sale.call_deferred("Daylight", lines)



# --- The road ---

## Each post works at its holder's level: a Ranger counts two higher as Guide, Quartermaster or Warden.
const POSTS := {"guide": "Guide: their level on Mobility, and you can't get lost", "warden": "Warden: the camp is harder to find, by their level",
	"wainwright": "Wainwright: mends the wagon each night",
	"quartermaster": "Quartermaster: everyone eats half, and they forage a d6 for each level",
	"herbalist": "Herbalist: with a Herbalist's Table on the wagon, each night they roll a d4 for each level: health for whoever is worst hurt, and each 8 left over a Minor Healing Potion. They break fevers too",
	"outrider": "Outrider: a hero on their own horse. Before each day's travel, they learn the suits and ranks of the next three cards, not which is which, and can set one of them aside"}
const CAMP_WORK: Array[String] = ["Keep watch", "Forage", "Scout ahead", "Repair", "Tend", "Cultivate"]
const TEND_CURES := 20            ## Tend: INT (Medicine) that ends a disease or poison instead of healing
const HERBALIST_POTION := 8       ## the Herbalist's points left over that make a Minor Healing Potion
const CAMP_WORK_TEXT := {
	"Keep watch": "If something finds the camp in the night, the watch sees it coming and you're on your feet. With nobody watching, it's at the fire before you wake.",
	"Forage": "INT (Survival): Camp Supplies, the roll rounded down to tens (snares add more). A Quartermaster forages a d6 x 10 for each of their levels instead.",
	"Scout ahead": "INT (Survival) against 15: see the next card of road before you draw it.",
	"Repair": "INT (Crafting) against 15: the wagon's Armor up by 1, to 5 at most.",
	"Tend": "INT (Medicine): a hero with a disease is cured on 20 or more; otherwise whoever is worst hurt after the night gets half the roll in health (x8). A full night heals everyone anyway. Advantage with a Healer's Satchel.",
	"Cultivate": "With Herbalist's Tools: tend a bed of herbs by the fire, and a Batch of herbs is ready by morning. A Batch stands in for any material a potion wants, up to Good.",
	"Call Back the Fallen": "The ritual, all night: 500 coin, 5 Hit Dice from the party and INT (Medicine) against 15. On a success the dead hero is back with 1 health and 3 Exhaustion.",
}

## What happens when the road home ends: the pay, or the sale.
var _home_then: Callable
## Camp work chosen at the fire, by party index.
var _work := {}
var _axle_checked := false
## Resting in the Grove instead of an ordinary camp.
var _grove_rest := false
## Resting at a Market Town: nothing finds you among the houses, but people talk.
var _market_rest := false
var _hermitage_rest := false   ## the Mountain Hermitage: the monks feed you, and the road goes quiet
## Skeletons up out of the Battlefield, for the fight.
var _risen := 0
var _welcome := -1                ## who casts Hearth's Welcome at tonight's camp, or -1
## Someone spotted the webs in time to go round.
var _webs_seen := false
## Taking the road on from the end of a card: the next card follows the leg straight away.
var _go_on := false
## Who finds the way to the next card when it's dark enough to get Lost (party index), or -1: the best.
var _finder := -1
## A wrong path on the tangled trails: the leg ends in a Lost area.
var _lose_way := false
## How a Lost area ended: "road", "lost" (deeper in), "camp", or "" (still lost, somehow).
var _lost_next := ""
## Break Rank: the level is over because the Caravan broke. Who the players were driving (party indices),
## who was left lying when the caught fight ended, and where and against what it broke.
var _broke := false
var _break_group: Array[int] = []
var _break_down: Array = []
var _break_card := ""
var _break_dc := 0
## What the night brought: Journey.camp()'s answer.
var _night := {}
## Tonight's Tend rolls, to heal after the rest: [tender, roll, patient or -1 for the worst hurt].
var _tending: Array = []


## The steward's wagon, before setting out: who takes which post.
func show_caravan() -> void:
	_clear()
	_mouse(false)
	var j := Run.journey
	var lines: Array[String] = ["%s lends you a wagon, two horses and %d crew, loaded with %d Camp Supplies." % [_client(), j.crew, j.supplies] if not j.to
		else "A carter's wagon, two horses and %d crew, loaded with the %d Camp Supplies you bought.%s" % [j.crew, j.supplies, "" if j.supplies > 0 else " Nobody will eat at camp."],
		"Armor %d   Mobility %d   Profile %d (the fewest pips the road can bring it to)" % [j.armor, j.mobility, j.low],
		"%s: %d cards of road. Each card is eight hours; the second since camp costs Exhaustion." % [_job("trip") if not j.to else "%s is down the road" % _road_end(j), j.deck.size()],
		"Each of you can take one post on the wagon. Choose a post to see who could hold it."]
	var entries: Array = [["Set out", _next_leg, "[color=#d8b65a]Set out[/color]\nOn to the first card of road, with the posts as they are:\n%s" % "\n".join(
		POSTS.keys().map(func(post: String) -> String: return "  %s: %s" % [_post_name(post), _post_holder(post)]))]]
	entries.append(["Posts on the wagon", Callable()])
	for post: String in POSTS:
		if post == "herbalist" and not "herb_table" in Caravan.fitted(Run.journey.kit):
			continue  # no beds on the wagon to tend
		entries.append(["%s:  %s" % [_post_name(post), _post_holder(post)], _choose_post.bind(post), _post_text(post)])
	_ui.add_child(MenuScreen.create("The wagon", lines, entries))


func _post_name(post: String) -> String:
	return POSTS[post].get_slice(":", 0)


func _post_holder(post: String) -> String:
	var j := Run.journey
	return "%s (works at level %d)" % [Run.party[j.posts[post]].data.name, j.level_of(post)] if j.posts.has(post) else "nobody"


## What a post does, who holds it, and what each hero would bring to it.
func _post_text(post: String) -> String:
	var what: String = POSTS[post].get_slice(": ", 1)
	var out := "[color=#d8b65a]%s[/color]\n%s.\nEach post works at its holder's level: a Ranger counts two higher as Guide, Quartermaster or Warden, a Scout two higher as Guide." % [
		_post_name(post), what.left(1).to_upper() + what.substr(1)]
	out += "\n\nHeld by: %s." % _post_holder(post)
	return out


## The level a hero would hold a post at.
func _post_level(post: String, i: int) -> int:
	var data: Dictionary = Run.party[i].data
	return int(data.get("level", 1)) + (Journey.EXPLORER if data.get("job", "") == "Ranger" and post in Journey.EXPLORER_POSTS else 0) \
		+ (Journey.EXPLORER if post == "guide" and RoguePaths.scout(data) else 0)


## Who takes a post: each hero, what they'd bring, and what they hold now.
func _choose_post(post: String) -> void:
	var j := Run.journey
	var lines: Array[String] = [POSTS[post] + ".", "Choose who holds it. Someone already on another post moves here."]
	var entries: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		var data: Dictionary = Run.party[i].data
		if post == "outrider" and data.get("sheet", {}).get("mount", {}).is_empty():
			continue  # the Outrider rides their own horse
		var now := ""
		for other: String in j.posts:
			if j.posts[other] == i:
				now = other
		var label := "%s, %s %d: works at level %d" % [data.name, data.get("job", ""), int(data.get("level", 1)), _post_level(post, i)]
		if now == post:
			label += "  (holds it)"
		elif now:
			label += "  (now %s)" % _post_name(now)
		entries.append([label, func() -> void:
			if now and now != post:
				j.posts.erase(now)
			j.posts[post] = i
			show_caravan.call_deferred(), "[color=#d8b65a]%s as %s[/color]\n%s, level %d. As %s they work at level %d.%s" % [data.name, _post_name(post),
				data.get("job", ""), int(data.get("level", 1)), _post_name(post), _post_level(post, i),
				"\nThey leave the %s post empty." % _post_name(now) if now and now != post else ""]])
	entries.append(["Nobody", func() -> void:
		j.posts.erase(post)
		show_caravan.call_deferred()])
	_clear()
	_ui.add_child(MenuScreen.create("Who is %s?" % _post_name(post), lines, entries, show_caravan))


## Between legs: the road chart, the road so far, and what's next.
func _next_leg() -> void:
	if _save_due:
		_autosave("road")
	var j := Run.journey
	if j.lost > 0:
		_deeper(["You break camp no wiser than you made it. The trees all look the same in the morning."] as Array[String])
		return
	if j.signal_nights > 0:
		_signal_morning()
		return
	if j.arrived():
		_arrive()
		return
	_clear()
	_mouse(false)
	var lines := _road_lines(j)
	var entries: Array = _road_on_entries("Take the road", _take_road)
	_outrider_news(lines, entries, _next_leg)
	var reader := _land_reader()
	if reader >= 0:
		entries.append(["%s reads the land (Primeval Awareness, once a day)" % Run.party[reader].data.name, func() -> void:
			j.land_read_on = Run.day()
			j.land_read = j.deck[0]
			_next_leg()])
	if j.legs > 0:
		entries.append(["Make camp", func() -> void: _enter_road("camp")])
	if j.can_take_side_path():
		entries.append(["Take a side path", _side_path])
	_ui.add_child(RoadChart.make(_road_heading(j), lines, entries, j))


func _road_heading(j: Journey) -> String:
	return "The way home" if j.home else "The road to %s" % _road_end(j) if j.to else _job("road")


## What the chart's side says: the hour, the Profile, supplies, the cards known ahead, the next leg's cost.
func _road_lines(j: Journey) -> Array[String]:
	var lines: Array[String] = ["%s. Profile %d of %d. %d Camp Supplies. %d card%s to go." % [Journey.TIME_NAME[j.time], j.profile, j.die,
		j.supplies, j.deck.size(), "" if j.deck.size() == 1 else "s"]]
	for i in mini(j.known, j.deck.size()):
		var card: Dictionary = JourneyCards.DATA[j.deck[i]]
		lines.append("%s: %s (%s, Rank %d)" % ["Next" if i == 0 else "Then", card.name, card.suit, card.rank])
	if j.known == 0 and not j.deck.is_empty() and j.land_read == j.deck[0] and j.land_read_on == Run.day():
		lines.append("Next: a %s card. The land says so." % JourneyCards.DATA[j.deck[0]].suit)
	if j.known == 0 and not j.deck.is_empty() and j.augury == j.deck[0]:
		lines.append("Next: %s. The moon said so%s." % [Rituals.omen_of(j.augury), ": %s" % JourneyCards.DATA[j.augury].name if j.augury_named else ""])
	if j.legs > 0:
		lines.append("Another leg before camp costs everyone %d Exhaustion." % j.next_cost())
	if j.lost > 0:
		lines.append("Lost off the road%s. Read the signs at the edges and find a way out." % ("" if j.lost == 1 else ", %d areas in" % j.lost))
	elif j.lost_dc() > 0 and not j.deck.is_empty():
		lines.append("It's %s: someone has to find the way to the next card, INT (Survival) against DC %d, or you're Lost. A Guide or knowing north keeps you on the road." % [
			Journey.TIME_NAME[j.time].to_lower(), j.lost_dc()])
	if j.wrecked:
		lines.append("No wagon: it was overrun and left. %d crew walk with you." % j.crew)
	else:
		lines.append("The wagon%s: Armor %d, Hold %d, Mobility %d, %d crew%s." % [" (lent)" if j.lent else "", j.armor, j.wagon_hold(), j.mobility, j.crew,
			". Torn up: it limps at half pace until a camp mends it" if j.limping else ""])
	for group: Dictionary in j.missing:
		var names := _names(group.who)
		lines.append("%s: %s." % ["Making their own way to %s" % j.goal if group.home else "Still out in the trees", names])
	return lines


## At the far end of a card, the wagon and everyone with it: the road chart, to camp here or take the road on.
func _end_of_card() -> void:
	var level := _level as JourneyLevel
	if level == null or not is_instance_valid(level):
		return
	_road_chart_here("%s: the end of this stretch. Camp here, or take the road on." % level.banner())


## The road chart over the paused road, from anywhere on it (M, LB+Menu, the wagon, the far end): every
## choice of the road in one place. Taking the road on rushes to the card's end and on, wagon and all,
## unless the card's trouble is still in the way. back: what closing it does.
func _road_chart_here(first := "", back := Callable()) -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if j == null or level == null or not is_instance_valid(level) or level._done:
		return
	if not back.is_valid():
		back = resume
	get_tree().paused = true
	_mouse(false)
	var again := _road_chart_here.bind(first, back)
	var lines := _road_lines(j)
	if first:
		lines.push_front(first)
	var entries: Array = []
	var rush := "Rush on to the end of this stretch, wagon and all, and on to the next card."
	if level.card == "camp":
		if j.done.has("camped"):
			for e: Array in _road_on_entries("Break camp: take the road on", _rush_on):
				entries.append(e if MenuScreen.is_heading(e) else [e[0], e[1], "Pack up and on to the next card." + ("\n\n" + str(e[2]) if e.size() > 2 else "")])
		else:
			entries.append(["Make camp", _camp_now, "Sit down at the fire: the night's food, work and watch."])
	elif j.arrived():
		entries.append(["Go on to %s" % j.goal, _rush_on.bind(-1), "The road's end: on to %s." % j.goal])
	else:
		for e: Array in _road_on_entries("Take the road on", _rush_on):
			entries.append(e if MenuScreen.is_heading(e) else [e[0], e[1], rush + ("\n\n" + str(e[2]) if e.size() > 2 else "")])
		entries.append(["Make camp here", _camp_now, "Pull off the road into the clearing past this stretch's end, and make camp there."])
	var why := level.why_not_on()
	if why and not (level.card == "camp" and not j.done.has("camped")):
		lines.insert(1 if first else 0, "Not yet: %s" % why)
	if level.card != "camp" and not j.arrived():
		if level.fork_at >= 0 and level.side_road_open():
			_fingerpost_entries(j, lines, entries)
		elif j.can_take_side_path():
			entries.append(["Take a side path", _side_path.bind(true)])
	var reader := _land_reader()
	if reader >= 0:
		entries.append(["%s reads the land (Primeval Awareness, once a day)" % Run.party[reader].data.name, func() -> void:
			j.land_read_on = Run.day()
			j.land_read = j.deck[0]
			again.call_deferred()])
	if level.card == "camp" and j.done.has("camped"):
		_outrider_news(lines, entries, again)
	entries.append(["Back to the road", back])
	_paused_with(RoadChart.make(_road_heading(j), lines, entries, j, level, back, 0.92))


## The road chart key, from a player on the road.
func _chart_wanted(who: PlayerController) -> void:
	if get_tree().paused or _case or _pause_menu or _shrine_menu or Run.journey == null or who.seat.is_remote():
		return
	var level := _level as JourneyLevel
	if level == null or level is TownLevel:
		return
	if level is LostLevel or Net.is_guest() or not (level.card == "camp" or JourneyCards.DATA.has(level.card)):
		show_road_chart(resume)  # to look at
		return
	_road_chart_here()


## Take the road on from the chart: rush to the card's end and on. Refused, with the reason, while the
## card's trouble (a deadfall, an ambush) is still in the way, or a fight is on.
func _rush_on(finder := -1) -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if j == null or level == null or not is_instance_valid(level):
		return
	var why := level.why_not_on()
	if why:
		_refused(level, why)
		return
	if level.card == "camp" and (j.lost > 0 or j.signal_nights > 0):
		resume()
		level.travel_on()  # the morning's own business first
		return
	_note_card(level)
	_onward(finder)


func _refused(level: JourneyLevel, why: String) -> void:
	resume()
	level.met_on_the_way()
	why = level.why_not_on() if level.why_not_on() else why  # run into, it's known for what it is
	Events.say("Not yet: %s" % why, Color("e0913a"))


## Make camp from the chart: at the fire now, everyone round it. On a card, past its end, once its trouble is dealt with.
func _camp_now() -> void:
	var level := _level as JourneyLevel
	if level.card != "camp":
		var why := level.why_not_on()
		if why:
			_refused(level, why)
			return
		_note_card(level)
		_camp_here()
	else:
		resume()
	level.gather_at_fire()
	_camp()


## On from the end of a card: the leg is done, and the next card is turned over (or the road's end reached).
func _onward(finder := -1) -> void:
	resume()
	_go_on = true
	_finder = finder
	(_level as JourneyLevel).travel_on()


## Camp at the end of this card, in the same place: the wagon pulls into the clearing past the road's end.
func _camp_here() -> void:
	resume()
	var level := _level as JourneyLevel
	_new_area("camp")
	level.make_camp_here()
	if not Run.journey.log.is_empty():
		Run.journey.log[-1] += " Camped."
	Events.say("The wagon pulls off the road into a clearing for the night.", Color("d9cfc0"))


## What became of a card, for the chart and the trip's log: once a card.
func _note_card(level: JourneyLevel) -> void:
	var j := Run.journey
	if j == null or level.card == "camp" or level.has_meta("noted") or not JourneyCards.DATA.has(level.card):
		return
	level.set_meta("noted", true)
	var id := level.card
	var word := "fought off" if j.done.has("fought") else "settled" if j.settled.has(id) else "crossed" if j.done.has("crossed") else "passed"
	j.notes[id] = word
	j.uncover(id)  # through it: whatever it was, you know now
	j.log.append("Day %d, %s: %s, %s. %d Camp Supplies." % [Run.day(), Journey.TIME_NAME[j.now], JourneyCards.DATA[id].name, word, j.supplies])


# --- The Caravan's orders: a tap of B at the wagon ---

func _caravan_orders(who: PlayerController) -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if j == null or level == null or level.wagon == null:
		return
	get_tree().paused = true
	_mouse(false)
	var me := who.fighter
	var lines: Array[String] = ["The wagon %s.%s" % ["waits where it is" if j.held else "rolls at a walk while someone walks with it",
		" Torn up: half pace until a camp mends it." if j.limping else ""],
		"To hurry, take the road on from the road chart (%s): you rush to this stretch's end." % Controls.label("road_chart")]
	if j.guide >= 0 and j.guide < Run.party.size():
		lines.append("%s guides it: they walk beside it and keep it rolling, and fight whatever comes at it." % Run.party[j.guide].data.name)
	var riding := level.riders()
	if not riding.is_empty():
		lines.append("Riding on the back: %s." % ", ".join(riding.map(func(f: Fighter) -> String: return f.display_name)))
	var entries: Array = []
	entries.append(["Keep moving: choose who guides us", _choose_guide.bind(who),
		"The wagon rolls on. A companion who guides it walks beside it, keeps it rolling and defends it, so the rest of you can go and look at things off the road."])
	if j.held:
		entries.append(["Roll on", func() -> void:
			j.held = false
			resume()])
	else:
		entries.append(["Hold the wagon here", func() -> void:
			j.held = true
			resume(), "It waits where it is until you tell it to roll on, even with everyone round it."])
	if level.side_road_open():
		if level.on_side_road:
			entries.append(["Keep to the road", func() -> void:
				if level.take_side_road(false):
					Events.say("The wagon keeps to the road", Color("d9cfc0"))
				resume(), "Back onto the road, if it hasn't gone past the fork yet."])
		else:
			entries.append(["Take the side road", func() -> void:
				if level.take_side_road(true):
					Events.say("The wagon turns off at the fork", Color("d9cfc0"))
				resume(), "At the fork ahead, the wagon turns down the side road to a fingerpost. There you choose a side path round the next card (it's set aside for good), or turn back. Nothing is decided until the fingerpost."])
	if is_instance_valid(me.aboard):
		entries.append(["Climb down", func() -> void:
			level.climb_down(me)
			resume()])
	else:
		entries.append(["Climb aboard", func() -> void:
			level.climb_aboard(me)
			resume(), "Ride on the back. You count as walking with it, but you can't fight from up there: you jump down when anything hostile comes near, or when you move off."])
	var others := level.heroes.filter(func(h: Fighter) -> bool: return h != me and h.is_up() and not level.players.any(func(p: PlayerController) -> bool: return p.fighter == h))
	if not others.is_empty():
		if others.any(func(h: Fighter) -> bool: return not is_instance_valid(h.aboard)):
			entries.append(["Everyone aboard", func() -> void:
				for h: Fighter in others:
					if j.guide < 0 or level.heroes.find(h) != j.guide:
						level.climb_aboard(h)
				resume()])
		if others.any(func(h: Fighter) -> bool: return is_instance_valid(h.aboard)):
			entries.append(["Everyone down", func() -> void:
				for h: Fighter in others:
					level.climb_down(h)
				resume()])
	entries.append(["The road chart", func() -> void: show_road_chart(_caravan_orders.bind(who))])
	entries.append(["Back", resume])
	_paused_with(MenuScreen.create("The Caravan", lines, entries, resume, 0.85))


## Keep Moving: who walks with the wagon. Only a companion the AI holds can; a player guides by walking.
func _choose_guide(who: PlayerController) -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	var lines: Array[String] = ["Who guides us? They walk beside the wagon, keep it rolling and fight whatever comes at it, until you choose someone else."]
	var entries: Array = []
	for i in level.heroes.size():
		var hero: Fighter = level.heroes[i]
		if not hero.is_up() or level.players.any(func(p: PlayerController) -> bool: return p.fighter == hero):
			continue
		entries.append(["%s%s" % [hero.display_name, "  (guides it now)" if j.guide == i else ""], func() -> void:
			j.guide = i
			j.held = false
			level.climb_down(hero)
			Events.say("%s walks with the wagon" % hero.display_name, Color("d9cfc0"))
			resume()])
	entries.append(["Nobody: it rolls with whoever walks with it", func() -> void:
		j.guide = -1
		j.held = false
		resume()])
	entries.append(["Back", _caravan_orders.bind(who)])
	_paused_with(MenuScreen.create("Who guides us?", lines, entries, _caravan_orders.bind(who), 0.85))


# --- Things off the road ---

func _on_find(index: int, hero: Fighter) -> void:
	var level := _level as JourneyLevel
	var find: Dictionary = level.finds[index]
	var kind: String = find.kind
	var data: Dictionary = RoadFinds.DATA[kind]
	var who := level.heroes.find(hero)
	var lines: Array[String] = [data.text]
	var entries: Array = []
	match kind:
		"herbs":
			entries.append(["Gather what's worth taking", _gather_herbs.bind(index, hero, who)])
		"traveller":
			entries.append(["Search the pack", _search_traveller.bind(index, hero)])
		"shrine":
			entries.append(["Kneel and drink from the spring", _kneel_shrine.bind(index)])
		"den":
			entries.append(["Look into the den", func() -> void:
				level.take_find(index)
				level.wake_den(index, hero)
				Events.say("Something comes out of the dark under the roots", Color("c2452d"))])
		"hermit":
			var j := Run.journey
			if Run.coins >= RoadFinds.HERMIT_PRICE:
				entries.append(["Buy %d Camp Supplies for %d coin" % [RoadFinds.HERMIT_SUPPLIES, RoadFinds.HERMIT_PRICE], func() -> void:
					Run.coins -= RoadFinds.HERMIT_PRICE
					j.supplies += RoadFinds.HERMIT_SUPPLIES
					level.take_find(index)
					_tell(data.name, ["The hermit counts the coin twice and hands over a sack."] as Array[String])])
			if level is LostLevel:
				entries.append(["Ask the way out", func() -> void:
					level.take_find(index)
					var best: Dictionary = (level as LostLevel).ways[(level as LostLevel).show_best_way()]
					_tell(data.name, ["\"Out of here? Past %s, and keep the sun on your left.\" They're sure of it: %s." % [
						RoadFinds.SIGN_NAME[best.sign], LostLevel.odds_text(best)]] as Array[String])])
			elif not j.deck.is_empty() and j.known == 0:
				entries.append(["Ask what's down the road", func() -> void:
					j.known = 1
					level.take_find(index)
					var next: Dictionary = JourneyCards.DATA[j.deck[0]]
					_tell(data.name, ["\"Down the road? %s.\" Next: %s (%s, Rank %d)." % [next.text, next.name, next.suit, next.rank]] as Array[String])])
		"vantage":
			entries.append(["Climb it", _climb_vantage.bind(index, hero, who)])
		"camp":
			entries.append(["Search the camp", _search_camp.bind(index, hero, who)])
		"ruin":
			entries.append(["Search the stones", _search_ruin.bind(index, hero, who)])
		"prowlers", "bandits":
			var pack: Pack = find.get("pack")
			if pack and not pack.active_members().is_empty():
				if pack.state == Pack.State.PACIFIED:
					lines = ["They let you pass. Their camp is still theirs, and they're watching you look at it."] as Array[String]
					entries.append(["Rob them anyway", func() -> void: pack.turn_hostile(hero)])
				else:
					lines = ["Not with them still here." if kind == "bandits" else "Not with the beasts still at their kill."] as Array[String]
			else:
				entries.append(["Search it" if kind == "bandits" else "Search what was on the cart", _search_encounter.bind(index, hero)])
		"wayfarers":
			if (level as JourneyLevel).hour() == Journey.Hour.NIGHT or not find.has("folk"):
				lines = ["The banner's there, and bundles under it, but no one answers. They've bedded down somewhere out of sight, and won't open up to strangers in the dark."] as Array[String]
			else:
				lines = ["%s, resting off the road under a banner. They watch you come." % find.wayfarers] as Array[String]
				entries.append(["Hail them", _hail_wayfarers.bind(index, hero, who)])
		"mound":
			entries.append(["Search the mound (%s)" % Run.journey.odds(who, "PER (Awareness)", RoadFinds.MOUND_DC) if who >= 0 and who < Run.party.size() else "Search the mound",
				_search_mound.bind(index, hero, who), Run.journey.odds_detail(who, "PER (Awareness)", RoadFinds.MOUND_DC)])
	entries.append(["Leave it", func() -> void: pass])
	_ask(data.name, lines, entries)


## Prowlers' kill or the bandits' camp, once they're dead or gone: coin and something worth having.
func _search_encounter(index: int, hero: Fighter) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	var kind: String = level.finds[index].kind
	level.take_find(index)
	var span: Vector2i = RoadFinds.CARCASS_COIN if kind == "prowlers" else RoadFinds.BANDIT_COIN
	var coin := j.rng.randi_range(span.x, span.y)
	Run.coins += coin
	var piece := _find_treasure(level, hero, level.find_spot(index))
	_tell(RoadFinds.DATA[kind].name, ["%s, and %d coin: %s." % ["In the spilled load" if kind == "prowlers" else "Under the bedrolls", coin, piece]] as Array[String])


## Wayfarers: their mood is the die plus your Profile. Friendly, they talk and trade; wary, they don't; worse, they
## were never wayfarers.
func _hail_wayfarers(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	var find: Dictionary = level.finds[index]
	var them: String = find.wayfarers
	level.take_find(index)
	var total := j.disposition(6)
	var mood := Journey.disposition_name(total)
	var lines: Array[String] = []
	var entries: Array = []
	match mood:
		"friendly":
			lines.append("\"Well met.\" They're glad of a friendly face (%d, friendly)." % total)
			if level is LostLevel:
				var lost := level as LostLevel
				var k := j.rng.randi_range(0, lost.ways.size() - 1)
				var result := await j.hero_test(maxi(who, 0), SURVIVAL, 0)
				lost.read_way(k, maxi(who, 0), int(result[1]) + RoadFinds.WAYFARER_READ, j.rng)
				lines.append("They came in past %s, and tell %s how it went (%d, +%d): %s." % [RoadFinds.SIGN_NAME[lost.ways[k].sign],
					hero.display_name, result[1], RoadFinds.WAYFARER_READ, LostLevel.odds_text(lost.ways[k])])
			elif not j.deck.is_empty() and j.known == 0:
				j.known = 1
				var next: Dictionary = JourneyCards.DATA[j.deck[0]]
				lines.append("\"Where you're going? We came that way. %s.\" Next: %s (%s, Rank %d)." % [next.text, next.name, next.suit, next.rank])
			if Run.coins >= RoadFinds.WAYFARER_PRICE:
				entries.append(["Buy %d Camp Supplies for %d coin" % [RoadFinds.WAYFARER_SUPPLIES, RoadFinds.WAYFARER_PRICE], func() -> void:
					Run.coins -= RoadFinds.WAYFARER_PRICE
					j.supplies += RoadFinds.WAYFARER_SUPPLIES
					_tell(them, ["They're glad to lighten their bundles."] as Array[String])])
		"wary":
			lines.append("They keep their hands near their sticks and say nothing worth hearing (%d, wary)." % total)
		_:
			lines.append("Too many questions about your wagon, and a whistle (%d, %s): they were watching the road for bandits." % [total, mood])
			level.scouts_attack(index, hero)
	entries.append(["Go on", func() -> void: pass])
	_ask(them, lines, entries)


## A grave mound: the old dead were buried with things. Dig at night and they get up.
func _search_mound(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	level.take_find(index)
	var result := await j.hero_test(maxi(who, 0), "PER (Awareness)", RoadFinds.MOUND_DC)
	var lines: Array[String] = []
	if result[0]:
		var coin := j.rng.randi_range(RoadFinds.MOUND_COIN.x, RoadFinds.MOUND_COIN.y)
		Run.coins += coin
		var found := Treasure.roll(j.rng, RoadFinds.TREASURE_TENSION, "Heirlooms")
		level.stow({"kind": "treasure", "name": found[0], "type": found[1], "quality": found[2]}, hero, level.find_spot(index))
		lines.append("%s finds where the grave was cut (%d): %d coin, and %s (%s)." % [hero.display_name, result[1], coin, found[0], found[2]])
	else:
		lines.append("%s digs, and finds earth and roots (%d)." % [hero.display_name, result[1]])
	if level.hour() == Journey.Hour.NIGHT:
		var count := j.rng.randi_range(RoadFinds.MOUND_DEAD.x, RoadFinds.MOUND_DEAD.y)
		level.mound_rises(index, hero, count)
		lines.append("The mound shifts. Bones come up through the turf: %d of them, and they've been waiting." % count)
	_tell("Grave mound", lines)


func _find_treasure(level: JourneyLevel, hero: Fighter, at: Vector3) -> String:
	var found := Treasure.roll(Run.journey.rng, RoadFinds.TREASURE_TENSION)
	level.stow({"kind": "treasure", "name": found[0], "type": found[1], "quality": found[2]}, hero, at)
	return "%s (%s)" % [found[0], found[2]]


func _gather_herbs(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	level.take_find(index)
	var result := await j.hero_test(who, "INT (Survival)", RoadFinds.HERB_DC)
	var count := 2 if result[0] else 1
	var names: Array[String] = []
	for k in count:
		var affinity := RoadFinds.HERB_AFFINITIES[j.rng.randi_range(0, RoadFinds.HERB_AFFINITIES.size() - 1)]
		var item := Alchemy.material(affinity, "Low" if result[0] else "Junk")
		level.stow(item, hero, level.find_spot(index))
		names.append(item.name)
	_tell("Herb patch", ["%s %s (%d): %s." % [hero.display_name, "knows what to pick" if result[0] else "takes what looks useful", result[1], ", ".join(names)]] as Array[String])


# --- Lost ---

const SURVIVAL := "INT (Survival)"
const VANTAGE_READ := 5            ## climbing a vantage rock when Lost reads every way out, with this much more


## The way on: one entry, or when it's dark enough to get Lost, a heading and one for each hero who could find the way, the best first.
func _road_on_entries(label: String, act: Callable) -> Array:
	var j := Run.journey
	var dc := j.lost_dc()
	if dc == 0 or j.deck.is_empty():
		return [[label, act.bind(-1)]]
	var out: Array = [[label, Callable()]]  # a heading over who finds the way, so each name shows in full
	for i in _finders():
		var adv: bool = Journey.explorer(i) or j.contract in Run.estate.get("maps", [])
		out.append(["%s finds the way (%s)" % [Run.party[i].data.name, j.odds(i, SURVIVAL, dc, adv)], act.bind(i),
			j.odds_detail(i, SURVIVAL, dc, adv, false, 0, "a Ranger or Scout at home in the wild" if Journey.explorer(i) else "the Cartographer's map")])
	return out


## Who could find the way, the best first.
func _finders() -> Array:
	var who: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and not Run.journey.is_missing(i):
			who.append(i)
	who.sort_custom(func(a: int, b: int) -> bool:
		return Run.journey.roll_bonus(Run.party[a].data, SURVIVAL) > Run.journey.roll_bonus(Run.party[b].data, SURVIVAL))
	return who


## On to the next card, finding the way first if it's dark enough to lose it.
func _take_road(finder := -1) -> void:
	if _save_due:
		_autosave("road")
	var j := Run.journey
	var dc := j.lost_dc()
	if dc > 0 and not j.deck.is_empty():
		if finder < 0 or finder >= Run.party.size() or not Run.party[finder].alive:
			finder = _finders()[0] if not _finders().is_empty() else 0
		var name: String = Run.party[finder].data.name
		var result := await j.hero_test(finder, SURVIVAL, dc, Journey.explorer(finder) or j.contract in Run.estate.get("maps", []))  # the Cartographer's map
		if not result[0] and j.fire_flares():
			Events.say("%s loses the way (%d), and the Signal Flares go up: nobody gets Lost for %d cards, but the whole country saw them" % [
				name, result[1], Caravan.FLARES_CARDS], Color("e0913a"))
		elif not result[0]:
			_get_lost(["%s leads the way in the %s and loses it (%d against %d). By the time anyone says so, the road is nowhere." % [
				name, Journey.TIME_NAME[j.time].to_lower(), result[1], dc]] as Array[String])
			return
		Events.say("%s finds the way in the %s (%d)" % [name, Journey.TIME_NAME[j.time].to_lower(), result[1]], Color("9fc08a"))
	_show_card(j.draw())


## Off the road: the whole Caravan, wagon and all, into a Lost area.
func _get_lost(lines: Array[String]) -> void:
	Run.journey.log.append("Day %d, %s: Lost off the road." % [Run.day(), Journey.TIME_NAME[Run.journey.time]])
	_deeper(lines)


## Into a Lost area (another one, if you're already lost): eight hours among the trees.
func _deeper(lines: Array[String]) -> void:
	var j := Run.journey
	j.wander()
	_clear()
	_mouse(false)
	lines.append("You're Lost: eight hours among the trees%s. It's %s. Each way out has a sign at its edge: read the signs (%s), then pick one." % [
		"" if j.streak() <= 1 else "%s, and every way out a little likelier (+%d%%)" % ["" if j.lost <= 1 else ", %d areas in" % j.lost, roundi(Journey.LOST_STREAK * (j.streak() - 1) * 100.0)],
		Journey.TIME_NAME[j.now].to_lower(), SURVIVAL])
	if j.legs > 1:
		lines.append("Everyone takes %d Exhaustion." % (j.legs - 1))
	_ui.add_child(MenuScreen.create("Lost", lines, [["Go on", _enter_lost]]))


## The look of the country you're lost in: the next card's, or the last one's.
func _lost_look() -> String:
	var j := Run.journey
	if not j.deck.is_empty():
		return Wilds.look(j.deck[0])
	return Wilds.look(j.behind[-1]) if not j.behind.is_empty() else "field"


func _enter_lost() -> void:
	_clear()
	_mouse(true)
	_new_area("lost")
	var j := Run.journey
	var found: Array = []
	for k: int in j.search():
		found.append_array(j.missing[k].who)
	var level := LostLevel.open_lost(_lost_look(), found, j.broke_at != "" or j.wrecked)
	_lost_next = ""
	level.finished.connect(func(_secured: bool) -> void:
		var next := _lost_next
		_lost_next = ""
		if next == "road":
			_back_on_road.call_deferred()
		elif next == "camp":
			_enter_road.call_deferred("camp")
		else:
			_deeper.call_deferred(["This way only goes deeper into the trees. Nothing looks like the road."] as Array[String]))
	level.way_requested.connect(_on_way)
	level.chart_requested.connect(func() -> void: show_road_chart(resume))
	level.find_requested.connect(_on_find)
	level.party_lost.connect(_on_party_lost)
	level.landmark_requested.connect(func(what: String, hero: Fighter) -> void:
		if what == "lost_camp":
			_lost_camp()
		else:
			_on_landmark(what, hero))
	level.rout_requested.connect(_on_rout)
	_play(level)


## At a way out of a Lost area: read its signs, or take it.
func _on_way(index: int, _hero: Fighter) -> void:
	var level := _level as LostLevel
	if level == null:
		return
	var way: Dictionary = level.ways[index]
	var name: String = RoadFinds.SIGN_NAME[way.sign]
	var lines: Array[String] = [RoadFinds.SIGN_TEXT[way.sign]]
	if way.read.is_empty():
		lines.append("Nobody has read the signs here yet. Reading them takes a moment: %s, the higher the roll, the narrower the guess." % SURVIVAL)
	else:
		lines.append("Its chance of reaching the road: %s." % LostLevel.odds_text(way))
	var entries: Array = []
	for i in mini(level.heroes.size(), Run.party.size()):
		if Run.party[i].alive and level.heroes[i].is_up() and not i in way.read:
			entries.append(["%s reads the signs (%s)" % [Run.party[i].data.name, Journey.range_text(Run.party[i].data, SURVIVAL)], _read_way.bind(index, i),
				Journey.range_detail(Run.party[i].data, SURVIVAL)])
	entries.append(["Take this way, past %s" % name, _take_way.bind(index)])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The way past %s" % name, lines, entries)


func _read_way(index: int, who: int) -> void:
	var level := _level as LostLevel
	var j := Run.journey
	var result := await j.hero_test(who, SURVIVAL, 0, Journey.explorer(who))
	level.read_way(index, who, int(result[1]), j.rng)
	_on_way.call_deferred(index, null)


## Off through the gap: the road, or deeper in. The way's true chance decides.
func _take_way(index: int) -> void:
	var level := _level as LostLevel
	var j := Run.journey
	_lost_next = "road" if j.rng.randf() < float(level.ways[index].odds) else "lost"
	level.leave()


## Out of the trees and onto the road, at the start of the next card.
func _back_on_road() -> void:
	var j := Run.journey
	var areas := j.lost
	j.found_way()
	j.log.append("Day %d, %s: back on the road after %d Lost area%s." % [Run.day(), Journey.TIME_NAME[j.time], areas, "" if areas == 1 else "s"])
	_clear()
	_mouse(false)
	if j.broke_at != "":
		_return_to_wagon()
		return
	var lines: Array[String] = ["Through the gap, down a bank, and there are ruts under your feet: the road. Nobody knows what's along it now."]
	_ui.add_child(MenuScreen.create("The road", lines, [["Go on", func() -> void:
		if j.arrived():
			_arrive()
		else:
			_show_card(j.draw())]]))


## Camp where you're lost: the night's camp as ever, and in the morning you're still lost.
func _lost_camp() -> void:
	_ask("Make camp", ["Make camp here, lost? The night is the same as on the road. You'll still be lost in the morning."] as Array[String],
		[["Make camp", func() -> void:
			_lost_next = "camp"
			(_level as JourneyLevel).leave()], ["Not yet", func() -> void: pass]])


# --- Break Rank ---
## Retreat twice in a fight on the road, or the wagon's one order in a fight: everyone scatters. See Journey.

func _names(who: Array) -> String:
	var names: Array = who.map(func(i: int) -> String: return str(Run.party[i].data.name))
	if names.size() <= 1:
		return "".join(names)
	return "%s and %s" % [", ".join(names.slice(0, -1)), names[-1]]


func _ask_break_rank() -> void:
	get_tree().paused = true
	_mouse(false)
	var level := _level as JourneyLevel
	var lines: Array[String] = ["Give up the Caravan to save yourselves: the wagon, its cargo and everything you've found are left to whatever is at it, and everyone scatters into the trees, each their own way.",
		"It's a last resort. You may come back to a wagon worth saving, or to a wreck.",
		"Each of you runs: %s against DC %d, with advantage on a horse or the wagon. Whoever fails is caught, and has to fight their way to the edge of the trees." % [
			Journey.BREAK_SKILL, level.break_dc()],
		"You players keep together. The others end up Lost in ones and twos, to be found in the trees or to find their own way. Everyone takes %d Exhaustion." % int(Journey.BREAK_STRAIN)]
	_paused_with(MenuScreen.create("Break Rank?", lines, [
		["No, hold together", resume],
		["Break Rank", func() -> void:
			resume()
			_break_rank()],
	], resume, 0.8))
	_hud.hide()


## Everyone runs. The rolls, then the caught fight (JourneyLevel.break_rank), then _scatter once it's over.
func _break_rank() -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	_break_dc = level.break_dc()
	_break_card = level.card
	_break_group.clear()
	for p in level.players:
		var at := level.heroes.find(p.fighter)
		if at >= 0 and not at in _break_group:
			_break_group.append(at)
	var away: Array[int] = []
	var held: Array[int] = []
	for i in mini(level.heroes.size(), Run.party.size()):
		var hero: Fighter = level.heroes[i]
		if not Run.party[i].alive or hero.state == Fighter.State.DEAD or hero.escaped:
			continue
		if not hero.is_up():
			held.append(i)  # lying where they fell: caught
			continue
		var result := await j.hero_test(i, Journey.BREAK_SKILL, _break_dc, Mounts.riding(hero) or is_instance_valid(hero.aboard))
		hero.exhaustion = minf(hero.exhaustion + Journey.BREAK_STRAIN, Fighter.MAX_STRAIN)
		if result[0]:
			away.append(i)
		else:
			held.append(i)
			Events.say("%s is caught (%d)" % [hero.display_name, result[1]], Color("c2452d"))
	Events.say("The Caravan breaks! Run for the trees!", Color("c2452d"))
	j.log.append("Day %d, %s: the Caravan broke on the %s." % [Run.day(), Journey.TIME_NAME[j.now], level.banner()])
	level.break_rank(away, held)


## The caught fight is over and the level left: who is where, the wagon's fate rolled, and the players' group Lost.
func _scatter() -> void:
	var j := Run.journey
	var group: Array = _break_group.filter(func(i: int) -> bool: return Run.party[i].alive)
	var companions: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and not i in group and not j.is_missing(i):
			companions.append(i)
	if group.is_empty() and not companions.is_empty():
		group.append(companions.pop_front())  # the players' heroes are dead: someone's still walking
	var lines: Array[String] = ["You run until the shouting is far behind you, and keep running."]
	for i: int in _break_down:
		Run.party[i].hp = 1.0  # left for dead, or carried off: barely alive
	var carried := _break_down.filter(func(i: int) -> bool: return i in group)
	if not carried.is_empty():
		lines.append("%s went down, and the others dragged them along. They come round at the last of their strength." % _names(carried))
	var left := _break_down.filter(func(i: int) -> bool: return i in companions)
	if not left.is_empty():
		lines.append("%s went down where they were caught, and were left for dead." % _names(left))
	j.scatter(companions)
	for g: Dictionary in j.missing:
		if not g.home and int(g.since) == 0:
			lines.append("%s %s somewhere in the trees." % [_names(g.who), "is" if (g.who as Array).size() == 1 else "are"])
	j.roll_fate(_break_dc)
	j.broke_at = _break_card
	j.breaks.append(j.behind.size())
	Run.lead = group[0]
	lines.append("Nobody knows what became of the wagon.")
	_deeper(lines)


## Out of the trees where the Caravan broke: the wagon's fate, and whoever's still missing makes their own way.
func _return_to_wagon() -> void:
	var j := Run.journey
	var id := j.broke_at
	j.broke_at = ""
	var lines: Array[String] = ["Through the gap, down a bank, and there are ruts under your feet: the road, and the place where the Caravan broke. Whatever was at it has gone."]
	var home := j.send_home()
	if not home.is_empty():
		lines.append("%s %s still out there. They'll make their own way to %s." % [_names(home), "is" if home.size() == 1 else "are", j.goal])
	var fate := j.fate
	j.fate = ""
	if fate == "salvage":
		j.supplies /= 2
		j.limping = true
		lines.append("The wagon is where you left it, still on its wheels. Half the sacks are torn open (%d Camp Supplies left), and it limps at half pace until a camp mends it." % j.supplies)
		var kept: Array[Dictionary] = []
		for piece: Dictionary in Run.wagon:
			if j.rng.randf() >= Journey.SALVAGE_LOSS:
				kept.append(piece)
		if kept.size() < Run.wagon.size():
			lines.append("Of the Treasure that rode in it, %d of %d pieces are gone." % [Run.wagon.size() - kept.size(), Run.wagon.size()])
		Run.wagon = kept
		j.log.append("Day %d: back at the wagon. Half the supplies gone." % Run.day())
		_ui.add_child(MenuScreen.create("The wagon", lines, [["Go on", _back_to_card.bind(id)]]))
		return
	j.wrecked = true
	j.wreck_card = id
	j.limping = false
	var lost_own := j.own
	if j.own:  # your own wagon, wrecked and left: the Holdings in it are gone
		Run.own_wagon = {}
		j.own = false
		j.kit = {}
	j.crew = maxi(j.crew - 1, 0)
	j.mobility -= 1
	var hands := Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size() - home.size()
	j.supplies = mini(j.supplies, Journey.CARRY_EACH * maxi(hands, 1))
	if not lost_own:
		Run.wagon_damage = maxi(Run.wagon_damage, Run.LOST_CART / Run.REPAIR_PER)  # a lost cart, charged at settling
	lines.append("The wagon is on its side, the cargo scattered and trampled, a crewman and a horse dead. You gather what you can carry: %d Camp Supplies." % j.supplies)
	if lost_own:
		lines.append("It was your own wagon, and everything fitted to it. It's firewood now.")
	if not Run.wagon.is_empty():
		lines.append("The Treasure that rode in it is gone, all %d pieces. Only what's in your own packs is left." % Run.wagon.size())
		Run.wagon.clear()
	j.log.append("Day %d: back at the wagon. It was overrun." % Run.day())
	_overrun(id, lines)


## The wagon is lost: walk on, go back for another, or light a fire and wait for someone to come.
func _overrun(id: String, lines: Array[String]) -> void:
	var j := Run.journey
	var entries: Array = [["Walk on without a wagon", func() -> void:
		j.log.append("Day %d: walked on without a wagon." % Run.day())
		_back_to_card(id)]]
	if not j.home and j.to == "" and Run.has_town(j.contract):
		var cost := j.hire_cost()
		lines.append("Back in %s, another wagon is %d coin. You have %d." % [j.start, cost, Run.coins])
		if Run.coins >= cost:
			entries.append(["Back to %s for another wagon (%d coin)" % [j.start, cost], _hire_wagon.bind(cost)])
	lines.append("Or light a signal fire by the wreck and hold out a night at a time: something comes each night. Each morning someone may answer (a third the first, two thirds the second, the third for certain) and lend you a wagon, paid for when you settle (%d coin)." % Journey.RESCUE_FEE)
	entries.append(["Light a signal fire and wait", func() -> void:
		j.signal_nights = 1
		j.wreck_card = "camp"
		j.log.append("Day %d: lit a signal fire by the wreck." % Run.day())
		_enter_road("camp")])
	_ui.add_child(MenuScreen.create("Overrun", lines, entries))


## Back to the card where it broke: what was there is done with.
func _back_to_card(id: String) -> void:
	_enter_road(id)
	Run.journey.done.append_array(["fought", "raided", "crossed"] + (["camped"] if id == "camp" else []))


## Walk back to the town you set out from and hire another wagon. The job waits for you.
func _hire_wagon(cost: int) -> void:
	var j := Run.journey
	Run.coins -= cost
	var days := maxi(j.behind.size() / 2, 1)
	for k in days * Run.WATCHES_A_DAY:
		Run.pass_watch()
	var lines: Array[String] = ["You walk back to %s: %d day%s on foot. A carter hires you another wagon for %d coin; it's ready when you set out again." % [j.start, days, "" if days == 1 else "s", cost],
		"The client's wagon is lost: it comes out of the pay when you settle."]
	if not j.missing.is_empty():
		var all: Array = []
		for group: Dictionary in j.missing:
			all.append_array(group.who)
		lines.append("%s found their own way back, and %s waiting for you." % [_names(all), "is" if all.size() == 1 else "are"])
	Run.journey = null
	_clear()
	_start_in_town()
	_tell("Back in %s" % _job("town"), lines)


## A morning by the signal fire: someone came, or another day of smoke and another night.
func _signal_morning() -> void:
	var j := Run.journey
	_clear()
	_mouse(false)
	if j.answered():
		j.rescued()
		j.wreck_card = ""
		j.log.append("Day %d: a wagon answered the signal fire." % Run.day())
		_ui.add_child(MenuScreen.create("Someone saw the smoke", ["Around noon there's a shout from the road: a carter and two outriders who saw the smoke.",
			"They lend you a wagon, sound and loaded (%d Camp Supplies now), to be paid for when you settle: %d coin." % [j.supplies, Journey.RESCUE_FEE]] as Array[String],
			[["Go on", _next_leg]]))
		return
	j.signal_nights += 1
	Run.pass_watch()  # a day of keeping the fire smoking
	j.time = Run.hour()
	var odds := roundi(Journey.RESCUE_ODDS[clampi(j.signal_nights - 1, 0, Journey.RESCUE_ODDS.size() - 1)] * 100.0)
	_ui.add_child(MenuScreen.create("Nobody comes", ["You keep the fire smoking all day. Nobody comes.",
		"Another night by the fire, and something will come for it again. Tomorrow morning: a %d%% chance someone answers." % odds] as Array[String], [
		["Another night by the fire", func() -> void: _enter_road("camp")],
		["Give up and walk on without a wagon", func() -> void:
			j.signal_nights = 0
			j.wreck_card = ""
			_next_leg()],
	]))


func _search_traveller(index: int, hero: Fighter) -> void:
	var level := _level as JourneyLevel
	level.take_find(index)
	var coin := Run.journey.rng.randi_range(RoadFinds.TRAVELLER_COIN.x, RoadFinds.TRAVELLER_COIN.y)
	Run.coins += coin
	var piece := _find_treasure(level, hero, level.find_spot(index))
	_tell("Dead traveller", ["In the pack: %d coin and %s. Someone, somewhere, is still waiting for them." % [coin, piece]] as Array[String])


func _kneel_shrine(index: int) -> void:
	var level := _level as JourneyLevel
	level.take_find(index)
	for h in level.heroes:
		if h.is_up():
			h.heal(h.max_hp * RoadFinds.SHRINE_HEAL)
			h.dread_meter = 0.0
	_tell("Wayside shrine", ["The water is cold and clean. Everyone heals a little, and the dread lifts."] as Array[String])


func _climb_vantage(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	level.take_find(index)
	var result := await j.hero_test(who, "STR (Athletics)", RoadFinds.CLIMB_DC)
	if not result[0]:
		hero.take_damage(hero.max_hp * RoadFinds.HURT)
		_tell("Vantage rock", ["%s slips halfway up and comes down hard (%d)." % [hero.display_name, result[1]]] as Array[String])
		return
	if level is LostLevel:  # high ground: every way out is read, and read well
		for k in (level as LostLevel).ways.size():
			(level as LostLevel).read_way(k, who, int(result[1]) + VANTAGE_READ, j.rng)
		_tell("Vantage rock", ["From the top, %s sees over the trees, and where each way out goes (%d, +%d to read them all)." % [
			hero.display_name, result[1], VANTAGE_READ]] as Array[String])
		return
	if j.deck.is_empty():
		_tell("Vantage rock", ["From the top, %s sees %s, not far now (%d)." % [hero.display_name, j.goal, result[1]]] as Array[String])
		return
	j.land_read = j.deck[0]
	j.land_read_on = Run.day()
	_tell("Vantage rock", ["From the top, %s sees the road ahead (%d): the next card is a %s." % [hero.display_name, result[1], JourneyCards.DATA[j.deck[0]].suit]] as Array[String])


func _search_camp(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	level.take_find(index)
	var lines: Array[String] = []
	if j.rng.randf() < RoadFinds.SNARE_CHANCE:
		var result := await j.hero_test(who, "PER (Awareness)", RoadFinds.SNARE_DC)
		if result[0]:
			lines.append("%s spots a snare in the leaves and springs it with a stick (%d)." % [hero.display_name, result[1]])
		else:
			hero.take_damage(hero.max_hp * RoadFinds.HURT)
			lines.append("A snare bites into %s's leg (%d)." % [hero.display_name, result[1]])
	var food := j.rng.randi_range(RoadFinds.CAMP_SUPPLIES.x, RoadFinds.CAMP_SUPPLIES.y)
	j.supplies += food
	lines.append("In the sacks: %d Camp Supplies, still good." % food)
	_tell("Abandoned camp", lines)


func _search_ruin(index: int, hero: Fighter, who: int) -> void:
	var level := _level as JourneyLevel
	var j := Run.journey
	level.take_find(index)
	var result := await j.hero_test(who, "PER (Awareness)", RoadFinds.RUIN_DC)
	var lines: Array[String] = []
	var pieces: Array[String] = [_find_treasure(level, hero, level.find_spot(index))]
	if result[0]:
		lines.append("%s finds the trap before it finds them (%d), and the cache under it." % [hero.display_name, result[1]])
		pieces.append(_find_treasure(level, hero, level.find_spot(index)))
	else:
		hero.take_damage(hero.max_hp * RoadFinds.HURT)
		lines.append("A stone drops as %s reaches in (%d). They get the cache out anyway." % [hero.display_name, result[1]])
	lines.append("Inside: %s." % ", ".join(pieces))
	_tell("Ruin cache", lines)


## The chart, to look at: from the pause menu or the wagon. back: what closing it does.
func show_road_chart(back: Callable) -> void:
	var j := Run.journey
	if j == null:
		back.call()
		return
	var level := _level as JourneyLevel if _level is JourneyLevel and not _level is TownLevel else null
	if level and not level is LostLevel and not Net.is_guest() and (level.card == "camp" or JourneyCards.DATA.has(level.card)):
		_road_chart_here("", back)
		return
	get_tree().paused = true
	_mouse(false)
	_paused_with(RoadChart.make(_road_heading(j), _road_lines(j), [["Back", back]], j, level, back, 0.92))


func _road_end(j: Journey) -> String:
	return str(Run.CONTRACTS[j.to].town)


## The Outrider, if they'd ride ahead now: the first leg of a day, still on their horse. Else -1.
func _outrider() -> int:
	var j := Run.journey
	var who := int(j.posts.get("outrider", -1))
	if who < 0 or j.legs > 0 or j.deck.is_empty() or j.outrider_day == Run.day() or not Run.party[who].alive \
			or Run.party[who].data.get("sheet", {}).get("mount", {}).is_empty():
		return -1
	return who


## Today's ride ahead: the next cards, shuffled, until one is set aside; and what the Outrider said.
var _ahead: Array = []
var _ahead_lines: Array[String] = []


## Before the day's travel: the next three cards' suits and ranks, in no order, and one to set aside.
func _ride_ahead() -> void:
	var j := Run.journey
	j.outrider_day = Run.day()
	var ahead: Array = range(mini(3, j.deck.size()))
	for k in range(ahead.size() - 1, 0, -1):  # shuffled: which is which stays hidden
		var swap := j.rng.randi_range(0, k)
		var held: int = ahead[k]
		ahead[k] = ahead[swap]
		ahead[swap] = held
	var name: String = Run.party[int(j.posts.outrider)].data.name
	_ahead_lines = ["%s rides ahead before the day's travel. Somewhere in the next %d cards:" % [name, ahead.size()]]
	if not j.is_uncovered(j.deck[0]):
		var look := _dice.hero_test_now(int(j.posts.outrider), SCOUT_SKILL, JourneyCards.dc(j.deck[0]) + 5)
		if look[0]:
			j.uncover(j.deck[0])
			_ahead_lines.append("And a long look at what's next (%d): the %s." % [look[1], JourneyCards.DATA[j.deck[0]].name])
	_ahead = []
	for at: int in ahead:
		var card: Dictionary = JourneyCards.DATA[j.deck[at]]
		_ahead_lines.append("  a %s card, Rank %d" % [card.suit, card.rank])
		_ahead.append(j.deck[at])


## The Outrider's word on the chart, once they've ridden ahead today: lines, and a card to set aside.
## again: the chart to come back to.
func _outrider_news(lines: Array[String], entries: Array, again: Callable) -> void:
	var j := Run.journey
	if _outrider() >= 0:
		_ride_ahead()
	if j.outrider_day != Run.day() or _ahead.is_empty() or not j.posts.has("outrider"):
		return
	lines.append_array(_ahead_lines)
	var name: String = Run.party[int(j.posts.outrider)].data.name
	for id: String in _ahead:
		if not id in j.deck:
			continue
		var card: Dictionary = JourneyCards.DATA[id]
		entries.append(["%s sets aside the %s, Rank %d" % [name, card.suit, card.rank], func() -> void:
			j.deck.erase(id)
			j.known = 0
			_ahead = []
			Events.say("%s finds a way round it: the %s card is set aside." % [name, card.suit], Mounts.COLOR)
			again.call_deferred(), "%s found a way round one card ahead: it's gone from the road for good." % name])


## A Ranger of level 3 who could read the land now, or -1: once a day, with the next card unknown.
func _land_reader() -> int:
	var j := Run.journey
	if j.deck.is_empty() or j.known > 0 or j.land_read_on == Run.day():
		return -1
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.get("job", "") == "Ranger" and int(Run.party[i].data.get("level", 1)) >= 3:
			return i
	return -1


## Off the road: the next card is set aside, and you choose which way through the trees.
## at_end: chosen at the end of a card, over the paused road, and back to that choice after.
func _side_path(at_end := false) -> void:
	var j := Run.journey
	var back: Callable = _road_chart_here.bind("", Callable()) if at_end else _next_leg
	if not at_end:
		_clear()
	if j.side_offer.is_empty():
		j.offer_side_path()
	var lines: Array[String] = ["Leave the road and the next card is set aside for good. Choose one of these paths; another card follows it, face down.",
		"It's two legs of road where there was one."]
	var entries: Array = []
	for id: String in j.side_offer:
		var card: Dictionary = JourneyCards.DATA[id]
		lines.append("%s (%s, Rank %d): %s" % [card.name, card.suit, card.rank, card.text])
		entries.append([card.name, func() -> void:
			j.take_side_path(id)
			back.call_deferred()])
	entries.append(["Stay on the road", func() -> void: back.call_deferred()])
	var menu := MenuScreen.create("A side path", lines, entries, func() -> void: back.call_deferred())
	if at_end:
		_paused_with(menu)
	else:
		_ui.add_child(menu)


## At the side road's fingerpost with the wagon: a side path round the next card, the old road home, or back.
func _at_fingerpost() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if level == null or not is_instance_valid(level):
		return
	get_tree().paused = true
	_mouse(false)
	var lines: Array[String] = []
	var entries: Array = []
	_fingerpost_entries(j, lines, entries)
	entries.append(["Not yet: back to the road", resume])
	_paused_with(RoadChart.make("The fingerpost", lines, entries, j, level, resume, 0.92))


## The side road's ways: a side path round the next card, and the old road home. From the chart they're
## rushed to, like the road on.
func _fingerpost_entries(j: Journey, lines: Array[String], entries: Array) -> void:
	var level := _level as JourneyLevel
	var go := func(finder: int, then: Callable) -> void:  # bound: the action, then the finder ahead of it
		var why := level.why_not_on()
		if why and not (level.on_side_road and level.wagon.at_end()):
			_refused(level, why)
			return
		then.call()
		_onward(finder)
	if j.can_take_side_path():
		if j.side_offer.is_empty():
			j.offer_side_path()
		lines.append("A side path round the next card sets that card aside for good, and another follows the one you choose, face down: two legs where there was one.")
		for id: String in j.side_offer:
			var card: Dictionary = JourneyCards.DATA[id]
			lines.append("%s: %s, Rank %d." % [card.name, card.suit, card.rank])
			entries.append(["Side path by the %s" % card.name, go.bind(-1, func() -> void:
				j.take_side_path(id)
				j.uncover(id)  # chosen by name: it's known
				j.log.append("Day %d: took the side road: %s." % [Run.day(), card.name])),
				"Round the next card by the %s (%s, Rank %d). The best of you finds the way if it's dark." % [card.name, card.suit, card.rank]])
	var old := j.old_road()
	if old >= 0:
		var skipped: Dictionary = JourneyCards.DATA[j.detours[old].skipped]
		lines.append("The old road, round which you came on the way out: %s, %s, Rank %d. One leg instead of two." % [skipped.name, skipped.suit, skipped.rank])
		entries.append(["The old road by the %s" % skipped.name, go.bind(-1, func() -> void:
			j.take_old_road(old)
			j.log.append("Day %d: took the old road home: %s." % [Run.day(), skipped.name])),
			"The way you came round on the way out: one leg instead of two."])


## A mounted Outrider rides ahead onto a card not yet known: PER (Awareness) against its DC uncovers it.
## The line to show, or "" with no Outrider riding.
const SCOUT_SKILL := "PER (Awareness)"


func _scout_ahead(id: String) -> String:
	var j := Run.journey
	var who := int(j.posts.get("outrider", -1))
	if id == "camp" or j.is_uncovered(id) or who < 0 or not Run.party[who].alive or Run.party[who].data.get("sheet", {}).get("mount", {}).is_empty():
		return ""
	var name: String = Run.party[who].data.name
	var roll := _dice.hero_test_now(who, SCOUT_SKILL, JourneyCards.dc(id))
	if not roll[0]:
		return "%s rides ahead, but can't make out what waits on this stretch (%d)." % [name, roll[1]]
	j.uncover(id)
	return "%s rides ahead and comes back with word (%d): %s." % [name, roll[1], JourneyCards.DATA[id].name]


## The card turned over: straight onto it, and what's known of it said over the road (its name and the hour
## are the level's banner).
func _show_card(id: String) -> void:
	var card: Dictionary = JourneyCards.DATA[id]
	var j := Run.journey
	var news: Array[String] = []
	var scout := _scout_ahead(id)
	if scout:
		news.append(scout)
	if not j.is_uncovered(id):
		news.append(String(JourneyCards.COVER_TEXT.get(String(card.biome), "")))
	else:
		news.append("%s (%s, Rank %d, DC %d). %s" % [card.name, card.suit, card.rank, JourneyCards.dc(id), card.how])
		if j.helped:
			news.append("The tinkers share the road with you: tests on this card have advantage.")
		if j.passed_free(id):
			news.append("You dealt with this on the way out. It won't trouble you now.")
	_enter_road(id)
	for line in news:
		if line:
			Events.say.call_deferred(line, Color("d9cfc0"))


func _enter_road(id: String) -> void:
	_clear()
	_mouse(true)
	_new_area(id)
	if id == "camp" and not Run.journey.log.is_empty():
		Run.journey.log[-1] += " Camped."
	var level := JourneyLevel.open_leg(id)
	level.broke_away.connect(func(down: Array) -> void:
		_break_down = down
		_broke = true
		level.leave.call_deferred())
	level.finished.connect(func(_secured: bool) -> void:
		if _broke:
			_broke = false
			_go_on = false
			_scatter.call_deferred()
			return
		if _lose_way:
			_lose_way = false
			_go_on = false
			_get_lost.call_deferred(["Deer paths, and more deer paths. The trails are still ahead of you somewhere."] as Array[String])
			return
		_note_card(level)
		var j := Run.journey
		if _go_on and j and not j.arrived():
			_go_on = false
			_take_road.call_deferred(_finder)
		else:
			_go_on = false
			_next_leg.call_deferred())
	level.road_end.connect(func() -> void: _end_of_card.call_deferred())
	level.side_road_requested.connect(func() -> void: _at_fingerpost.call_deferred())
	level.chart_requested.connect(func() -> void: show_road_chart(resume))
	level.orders_requested.connect(func(who: PlayerController) -> void: _caravan_orders(who))
	level.find_requested.connect(_on_find)
	level.party_lost.connect(_on_party_lost)
	level.landmark_requested.connect(_on_landmark)
	level.rout_requested.connect(_on_rout)
	_play(level)
	if Run.journey.passed_free(id):
		Run.journey.done.append("crossed")


## A fresh area on the road, or a camp made: what was done there, and the one-a-place choices, start over.
func _new_area(id: String) -> void:
	Run.journey.done.clear()
	if id == "camp":
		Run.journey.now = Run.journey.time  # camp is made at the hour you stop
		Run.journey.now_day = Run.day()
	_axle_checked = false
	_grove_rest = false
	_market_rest = false
	_hermitage_rest = false
	_risen = 0
	_welcome = -1
	_rites.clear()
	_calling_back = -1
	_webs_seen = false


## An open-air level and its HUD.
func _play(level: JourneyLevel) -> void:
	_level = level
	Run.at_estate = level is EstateLevel
	_add_hud(level)
	_world.add_child(level)
	if not level is TownLevel and not level is LostLevel and not FileAccess.file_exists(SEEN_ROAD) and not Net.is_guest():
		Events.say.call_deferred(FIRST_ROAD, Color("e8dcc0"))
		var seen := FileAccess.open(SEEN_ROAD, FileAccess.WRITE)
		if seen:
			seen.store_string("1")


## The HUD, and sharing a screen, a pane for each player under it. Backpacks open from here too.
func _add_hud(level: NodeLevel) -> void:
	Net.begin_level(level)
	level.case_requested.connect(func(who: PlayerController) -> void:
		if _case == null and Engine.get_process_frames() != _case_shut and not get_tree().paused:
			open_case(who))
	level.chart_wanted.connect(_chart_wanted)
	if Controls.sharing():
		var split := SplitScreen.new()
		split.level = level
		split.process_mode = Node.PROCESS_MODE_ALWAYS
		_ui.add_child(split)
	_hud = Hud.new()
	_hud.level = level
	_hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ui.add_child(_hud)
	for child in _ui.get_children():
		if child is SplitScreen:
			child.hud = _hud


## A choice over the paused road. Every choice closes it first. on_leave: what backing out does
## instead of just closing it, for a choice that can't be put off.
func _ask(heading: String, lines: Array[String], entries: Array, on_leave := Callable()) -> void:
	get_tree().paused = true
	_mouse(false)
	_hud.hide()
	var wrapped: Array = []
	for entry: Array in entries:
		if MenuScreen.is_heading(entry):
			wrapped.append([entry[0], Callable()])
			continue
		var act: Callable = entry[1]
		wrapped.append([entry[0], func() -> void:
			_answered()
			act.call(), entry[2] if entry.size() > 2 else ""])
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


signal dice_chosen(picked: int)


## A failed check's question (Journey.chooser): spend Luck, call on Omen, or let it fail. Asked of the
## player whose hero rolled, on their own controller; a guest's hero, or a companion's, the host answers.
## Whatever was on screen waits underneath, and the game holds still. -> the choice's index.
func _choose_dice(who: int, heading: String, lines: Array[String], choices: Array) -> int:
	var was_paused := get_tree().paused
	get_tree().paused = true
	var hud_was := _hud != null and _hud.visible
	if _hud:
		_hud.hide()  # or its text shows through the question
	var below: Array[MenuScreen] = []
	for child in _ui.get_children():
		if child is MenuScreen and child.visible and not child.is_queued_for_deletion():
			below.append(child)
			child.visible = false
			child.process_mode = Node.PROCESS_MODE_DISABLED
	var seats := Controls.seats
	var theirs := who >= 0 and who < seats.size() and not seats[who].is_remote() and Controls.sharing()
	if theirs:
		Controls.hand_menus_to(seats[who].device)
		heading += " (player %d)" % (who + 1)
	var entries: Array = []
	for k in choices.size():
		entries.append([choices[k][0], func() -> void: dice_chosen.emit(k), choices[k][1]])
	var keep := choices.size() - 1  # backing out lets it be
	var menu := MenuScreen.create(heading, lines, entries, func() -> void: dice_chosen.emit(keep), 0.8)
	_ui.add_child(menu)
	var picked: int = await dice_chosen
	menu.queue_free()
	if theirs:
		Controls.hand_menus_to(seats[0].device)
	for screen in below:
		if is_instance_valid(screen):
			screen.process_mode = Node.PROCESS_MODE_ALWAYS
			screen.visible = true
			screen.show_focus(screen.focus)
			if _in_run and _asking < 0:
				Net.share_screen(screen)
	if _hud and hud_was and below.is_empty():
		_hud.show()
	get_tree().paused = was_paused
	return picked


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
		"shrine":
			_shrine_card()
		"deadfall":
			_deadfall()
		"woodcutters":
			_woodcutters()
		"wolves":
			_wolves()
		"spiders":
			_spiders()
		"collectors":
			_collectors()
		"trails":
			_trails()
		"grove":
			_grove_rest = true
			_leyline()
			_camp()
		"fought":
			_after_fight()
		"farmsteads":
			_farmsteads()
		"ford":
			_ford()
		"battlefield":
			_battlefield()
		"market":
			_market()
		"market_rest":
			_market_rest = true
			_camp()
		"ambush":
			_ambush()
		"seep":
			_seep()
		"storm":
			_gatestorm()
		"bridge":
			_toll_bridge()
		"pride":
			_pride()
		"herd":
			_herd()
		"griffon":
			_griffon()
		"patrol":
			_patrol()
		"thing":
			_thing()
		"unicorn":
			_unicorn()
		"scree":
			_scree()
		"ledge":
			_ledge()
		"hail":
			_razorhail()
		"ogre":
			_ogre()
		"giant":
			_giants_toll()
		"wyvern":
			_wyvern()
		"hermitage":
			_hermitage_rest = true
			_camp()
		"aerie":
			_aerie()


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
			var memory := Heritage.trait_in(Run.party[i].data, "Old World Memory")
			entries.append(["%s reads them (%s)" % [Run.party[i].data.name, Run.journey.odds(i, "INT (Knowledge)", JourneyCards.dc("waystone"), memory)], _read_stone.bind(i),
				Run.journey.odds_detail(i, "INT (Knowledge)", JourneyCards.dc("waystone"), memory, false, 0, "Old World Memory")])
	entries.append(["Leave it", func() -> void: pass])
	_ask("The waystone", lines, entries)


func _read_stone(who: int) -> void:
	var j := Run.journey
	j.done.append("read")
	var result := await j.hero_test(who, "INT (Knowledge)", JourneyCards.dc("waystone"), Heritage.trait_in(Run.party[who].data, "Old World Memory"))
	var name: String = Run.party[who].data.name
	if not result[0] or j.deck.is_empty():
		_tell("The waystone", ["%s can't make sense of the marks (%d)." % [name, result[1]]] as Array[String])
		return
	j.known = mini(2, j.deck.size())
	_order_ahead("%s reads the marks (%d)." % [name, result[1]])


func _order_ahead(first: String) -> void:
	var j := Run.journey
	var lines: Array[String] = [first]
	for i in mini(j.known, j.deck.size()):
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
				entries.append(["%s checks the axle (%s)" % [Run.party[i].data.name, j.odds(i, "INT (Crafting)", JourneyCards.dc("rutted_road"))], _check_axle.bind(i),
					j.odds_detail(i, "INT (Crafting)", JourneyCards.dc("rutted_road"))])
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
	var result := await j.hero_test(who, "INT (Crafting)", JourneyCards.dc("rutted_road"))
	_axle_checked = result[0]
	_tell("The axle", ["%s %s (%d)." % [Run.party[who].data.name, "packs and wedges it: push on with advantage" if result[0] else "can't do much with it", result[1]]] as Array[String])


## At the fire: who does what while the others sleep.
func _camp() -> void:
	var j := Run.journey
	if j.done.has("camped"):
		_tell("The camp", ["You've rested. Take the road on when you're ready."] as Array[String])
		return
	var mouths := j.mouths()
	var lines: Array[String] = ["Everyone eats %d Camp Supplies: %d for the %d of you. You have %d. The horses graze." % [j.eats(), mouths * j.eats(), mouths, j.supplies],
		"The Profile drops by 1 as you lie low. Then a roll of the Profile Die: under %d and something finds the camp." % (j.profile - 1 - j.level_of("warden")),
		"Each of you does one thing before sleeping. Choose a hero to change their task."]
	if _grove_rest:
		lines[1] = "The grove keeps you: the Profile drops by 3, past the Caravan's floor, and nothing finds you here."
	elif _market_rest:
		lines[1] = "Nothing finds you among the houses, but people talk about the caravan at the inn: the Profile rises by 1."
	elif _hermitage_rest:
		lines[0] = "The monks feed you all from their own stores: no Camp Supplies eaten. You have %d." % j.supplies
		lines[1] = "Their gate is shut at dusk: nothing finds you, and the road forgets you. The Profile drops by %d, past the Caravan's floor." % JourneyCards.HERMITAGE_QUIET
	if _keeper() >= 0:
		lines.append("%s keeps the hearth: the Profile drops 1 more, past the Caravan's floor." % Run.party[_keeper()].data.name)
	if _welcome >= 0:
		lines.append("%s casts Hearth's Welcome: everyone eats 5, nothing that finds you gets in, and the Profile drops 1 more." % Run.party[_welcome].data.name)
	var entries: Array = [["Sleep", _sleep, "[color=#d8b65a]Sleep[/color]\nEat, do the night's work, and rest till morning. Tonight:\n%s" % "\n".join(_tonight())]]
	entries.append(["Before sleeping", Callable()])
	for i in _level.heroes.size():
		if _level.heroes[i].state == Fighter.State.DEAD or _level.heroes[i].escaped:
			continue
		# A Hearth Cleric takes a second task: on the tabletop, the Tend work as well as their own.
		for key: int in ([i, i + KEEPER_TASK] if i == _keeper() else [i]):
			var task: String = _work.get(key, CAMP_WORK[0])
			_work[key] = task
			entries.append(["%s%s:  %s" % [Run.party[i].data.name, " (second task)" if key >= KEEPER_TASK else "", task], _choose_work.bind(key),
				"[color=#d8b65a]%s: %s[/color]\n%s\n\nPress to choose another task." % [Run.party[i].data.name, task, CAMP_WORK_TEXT[task]]])
	entries[0][2] = "[color=#d8b65a]Sleep[/color]\nEat, do the night's work, and rest till morning. Tonight:\n%s" % "\n".join(_tonight())
	entries.append(["At the fire", Callable()])
	for i in _level.heroes.size():
		if _level.heroes[i].state == Fighter.State.DEAD or _level.heroes[i].escaped:
			continue
		if i in _preparers():
			entries.append(["Prepare spells: %s" % Run.party[i].data.name, _caster_spells.bind(i, "", _camp)])
		var sheet: Dictionary = Run.party[i].data.get("sheet", {})
		if "hearths_welcome" in sheet.get("spells", []) and _welcome < 0 and not _grove_rest:
			entries.append(["%s casts Hearth's Welcome" % Run.party[i].data.name, func() -> void:
				_welcome = i
				_camp.call_deferred()])
	entries.append_array(_forge_entry(_camp))
	entries.append_array(_ranger_entries(_camp))
	entries.append_array(_heritage_entries(_camp))
	entries.append_array(_ritual_entries(_camp))
	entries.append(["Buttons", _buttons_who.bind(_camp)])
	if _any_talents():
		entries.append(["Talents", _talents_who.bind(_camp)])
	_ask("Abeyance", lines, entries)


## Who does what tonight, a line each.
func _tonight() -> Array[String]:
	var out: Array[String] = []
	for key: int in _work:
		var i := key % KEEPER_TASK
		if i < Run.party.size():
			out.append("  %s: %s" % [Run.party[i].data.name, _work[key]])
	return out


## One hero's task for the night: each, with what it does.
func _choose_work(key: int) -> void:
	var i := key % KEEPER_TASK
	var name: String = Run.party[i].data.name
	var entries: Array = []
	for task: String in CAMP_WORK:
		var bonus := ""
		if task == "Cultivate" and not Alchemy.has_tools(Run.party[i].case, Alchemy.HERB_TOOLS):
			continue
		var rolls := {"Forage": "INT (Survival)", "Scout ahead": "INT (Survival)", "Repair": "INT (Crafting)", "Tend": "INT (Medicine)"}.get(task, "") as String
		if rolls:
			bonus = " (%s)" % Journey.range_text(Run.party[i].data, rolls)
		var dice_note := "\n\n" + Journey.range_detail(Run.party[i].data, rolls) if rolls else ""
		if task == "Tend":
			dice_note = "\nTonight: %s." % _tend_plan(i) + dice_note
		entries.append(["%s%s%s" % [task, bonus, "  (now)" if _work.get(key, "") == task else ""], func() -> void:
			if _work.get(key, "") == CALL_BACK_TASK:
				_calling_back = -1  # the ritual is off
				_rites.erase("call_back_the_fallen")
			_work[key] = task
			_camp.call_deferred(), "[color=#d8b65a]%s[/color]\n%s%s" % [task, CAMP_WORK_TEXT[task], dice_note]])
	_ask("What does %s do tonight?" % name, ["One task before sleeping."] as Array[String], entries, _camp)


## A Forge Cleric's Blessing of the Forge: one hero's weapon or armour, until the next camp. The
## entry cycles through them; with no Forge Cleric left alive, any blessing fades.
func _forge_entry(then: Callable) -> Array:
	var smith := -1
	for i in Run.party.size():
		var sheet: Dictionary = Run.party[i].data.get("sheet", {})
		if Run.party[i].alive and sheet.get("job", "") == "Cleric" and sheet.get("calling", "") == "Forge":
			smith = i
			break
	var options: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.has("sheet"):
			options.append([i, "weapon"])
			options.append([i, "armour"])
	var at := -1
	for k in options.size():
		if Run.party[options[k][0]].data.sheet.get("forge", "") == options[k][1]:
			at = k
	if smith < 0:
		if at >= 0:
			_bless(-1, "")
		return []
	if at < 0:
		at = options.find([smith, "weapon"])
		_bless(smith, "weapon")
	var label := "Blessing of the Forge (%s): %s's %s" % [Run.party[smith].data.name, Run.party[options[at][0]].data.name, options[at][1]]
	return [[label, func() -> void:
		var entries: Array = []
		for option: Array in options:
			var whose: String = Run.party[option[0]].data.name
			entries.append(["%s's %s%s" % [whose, option[1], "  (now)" if option == options[at] else ""], func() -> void:
				_bless(option[0], option[1])
				then.call_deferred(), "[color=#d8b65a]%s's %s[/color]\n%s, until the next camp." % [whose, option[1],
					"Their weapon hits 8 harder" if option[1] == "weapon" else "Their armour gives 1 more Defense"]])
		_ask("Blessing of the Forge", ["%s blesses one hero's weapon or armour until the next camp." % Run.party[smith].data.name] as Array[String], entries, then),
		"[color=#d8b65a]Blessing of the Forge[/color]\n%s blesses one hero's weapon (8 more a blow) or armour (+1 Defense) until the next camp. Now: %s's %s." % [
			Run.party[smith].data.name, Run.party[options[at][0]].data.name, options[at][1]]]]


## Bless this hero's weapon or armour, and nobody else's. who -1: nobody's.
func _bless(who: int, what: String) -> void:
	for i in Run.party.size():
		if not Run.party[i].data.has("sheet"):
			continue
		var was: String = Run.party[i].data.sheet.get("forge", "")
		Run.party[i].data.sheet["forge"] = what if i == who else ""
		if was != Run.party[i].data.sheet.forge and _level and i < _level.heroes.size():
			_level.dress(i)


const KEEPER_TASK := 100           ## _work keys from here on are a Keeper of the Hearth's second task


## The Hearth Cleric keeping this camp, or -1.
func _keeper() -> int:
	for i in mini(_level.heroes.size(), Run.party.size()):
		if _level.heroes[i].state != Fighter.State.DEAD and _level.heroes[i].feature("keeper") > 0.0:
			return i
	return -1


func _sleep() -> void:
	var j := Run.journey
	j.done.append("camped")
	Run.earn(Run.EXP_DAY, "road:%d" % Run.day())
	var talked := j.profile
	var food := j.supplies
	var night := j.camp(_grove_rest, _keeper() >= 0, _welcome >= 0, _rites.has("moonlit_vigil") or _rites.has("grove_sanctuary") or _market_rest or _hermitage_rest)
	if _market_rest:
		j.profile = talked
		j.raise(1)
	if _hermitage_rest:
		j.supplies = food
		night.hungry = false
		j.profile = maxi(talked - JourneyCards.HERMITAGE_QUIET, 1)
	if j.signal_nights > 0 and not _market_rest:
		night.found = true  # a signal fire draws more than rescuers
	_night = night
	if night.found:
		var watched := _work.values().has("Keep watch") or _rites.has("alarm_ward")
		_night["broken"] = not watched  # nobody watching: the raid breaks the rest (a Partial Rest)
		(_level as JourneyLevel).raid(watched)
		_tell("In the night", ["Something finds the camp in the %s hour (the Profile Die rolled %d)." % [_ordinal(night.hour), night.roll],
			"%s" % ("The watch sees them coming." if watched else "Nobody was watching. They're at the fire before you're awake.")] as Array[String])
		return
	_after_the_night()


## Who Tend will see to: a hero with a disease, else whoever is worst hurt come morning.
func _tend_plan(tender: int) -> String:
	var sick := _sick_hero(tender)
	if sick >= 0:
		return "for %s's %s" % [Run.party[sick].data.name, Disease.name_of(_level.heroes[sick].disease)]
	return "for whoever is worst hurt"


## A living hero with a disease, the tender last (they can tend themselves), or -1.
func _sick_hero(tender: int) -> int:
	var found := -1
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		if hero.state != Fighter.State.DEAD and not hero.disease.is_empty() and not Disease.is_curse(hero.disease) and (found < 0 or found == tender):
			found = i
	return found


## Tend, in the night: the roll, and a cure on 20 or more. The health waits for the morning (_tend_after).
func _tend(i: int, j: Journey) -> String:
	var satchel: bool = Run.party[i].case != null and (Run.party[i].case as Backpack).worn_names().has("Healer's Satchel") \
		or Run.party[i].case != null and (Run.party[i].case as Backpack).items().any(func(it: Dictionary) -> bool: return String(it.get("name", "")) == "Healer's Satchel")
	var r := await j.hero_test(i, "INT (Medicine)", 0, satchel)
	var roll := int(r[1])
	var sick := _sick_hero(i)
	if sick >= 0 and roll >= TEND_CURES:
		var patient: Fighter = _level.heroes[sick]
		var what := Disease.name_of(patient.disease)
		Disease.cure(patient)
		patient.effects.erase("poison")
		Run.party[sick]["disease"] = ""
		return "%s tends %s through the night (%d): the %s breaks." % [Run.party[i].data.name, Run.party[sick].data.name, roll, what]
	_tending.append([i, roll, sick])
	return ""


## The Herbalist's level: the hero on the post, else a Hedge Druid Follower tends the beds. 0 without a
## working Herbalist's Table.
func _herbalist_level(j: Journey) -> int:
	if not j.has("herb_table"):
		return 0
	if j.level_of("herbalist") > 0:
		return j.level_of("herbalist")
	var best := 0
	for f: Dictionary in Run.crew.followers:
		if String(f.get("template", "")) == "hedge_druid":
			best = maxi(best, maxi(int(f.get("level", 0)), 1))
	return best


## The morning's Herbalist: a d4 a level, health on whoever is worst hurt (Followers at your side too),
## then each 8 left a Minor Healing Potion. Fevers break.
func _herbalist(j: Journey) -> Array[String]:
	var out: Array[String] = []
	var level := _herbalist_level(j)
	if level <= 0:
		return out
	var who: String = Run.party[j.posts.herbalist].data.name if j.level_of("herbalist") > 0 else "The Hedge Druid"
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		if hero.state != Fighter.State.DEAD and Disease.DATA.has(hero.disease) and not Disease.is_curse(hero.disease):
			var what := Disease.name_of(hero.disease)
			Disease.cure(hero)
			Run.party[i]["disease"] = ""
			out.append("%s brews a tisane for %s: the %s breaks." % [who, Run.party[i].data.name, what])
	var pool := 0
	for d in level:
		pool += j.rng.randi_range(1, 4)
	var rolled := pool
	var healed := 0
	while pool > 0:
		var worst: Fighter = null
		for hero: Fighter in _level.heroes:
			if hero.state != Fighter.State.DEAD and hero.max_hp - hero.hp >= HeroKits.HP_SCALE * 0.5 \
					and (worst == null or hero.hp / hero.max_hp < worst.hp / worst.max_hp):
				worst = hero
		if worst == null:
			break
		var points := mini(pool, ceili((worst.max_hp - worst.hp) / HeroKits.HP_SCALE))
		if worst.state == Fighter.State.DOWNED:
			worst.revive(0.0)
		worst.heal(points * HeroKits.HP_SCALE)
		pool -= points
		healed += points
	var potions := 0
	while pool >= HERBALIST_POTION:
		pool -= HERBALIST_POTION
		potions += Alchemy.add_doses(Run.party, "minor_healing", 1)
	var parts: Array[String] = []
	if healed > 0:
		parts.append("%d health shared among the hurt" % roundi(healed * HeroKits.HP_SCALE))
	if potions > 0:
		parts.append("%s of Minor Healing from what's left" % ("a dose" if potions == 1 else "%d doses" % potions))
	out.append("%s works the Herbalist's Table (%d on %dd4): %s." % [who, rolled, level, ", and ".join(parts) if parts else "nothing much needed, and not enough left for a potion"])
	return out


## The morning: each Tend roll that didn't cure gives half itself in health (x HP_SCALE).
func _tend_after() -> Array[String]:
	var out: Array[String] = []
	for t: Array in _tending:
		var tender: String = Run.party[t[0]].data.name
		var who := int(t[2])
		if who < 0:
			for k in mini(_level.heroes.size(), Run.party.size()):
				var h: Fighter = _level.heroes[k]
				if h.state != Fighter.State.DEAD and h.max_hp - h.hp > 0.5 and (who < 0 or h.max_hp - h.hp > _level.heroes[who].max_hp - _level.heroes[who].hp):
					who = k
		if who < 0 or _level.heroes[who].max_hp - _level.heroes[who].hp < 0.5:
			out.append("%s tends the camp (%d); nobody needs it." % [tender, t[1]])
			continue
		var patient: Fighter = _level.heroes[who]
		var amount := minf(int(t[1]) / 2 * HeroKits.HP_SCALE, patient.max_hp - patient.hp)
		if patient.state == Fighter.State.DOWNED:
			patient.revive(0.0)
		patient.heal(amount)
		out.append("%s tends %s (%d): %d health back." % [tender, Run.party[who].data.name, t[1], roundi(amount)])
	_tending = []
	return out


func _ordinal(n: int) -> String:
	return str(n) + ("st" if n == 1 else "nd" if n == 2 else "rd" if n == 3 else "th")


## The camp work, then the rest.
func _after_the_night() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	var lines: Array[String] = []
	if j.has("waffles"):
		lines.append("Waffles for breakfast, off the iron. Everyone likes waffles.")
	_tending = []
	for key: int in _work:
		var i := key % KEEPER_TASK
		if i >= _level.heroes.size() or _level.heroes[i].state == Fighter.State.DEAD or _level.heroes[i].escaped or key >= KEEPER_TASK and i != _keeper():
			continue
		var name: String = Run.party[i].data.name
		match _work[key]:
			"Forage":
				if j.posts.get("quartermaster", -1) == i:
					var found := 0
					for d in j.level_of("quartermaster"):
						found += j.rng.randi_range(1, 6) * 10
					j.supplies += found
					lines.append("%s knows where to look, and forages %d Camp Supplies." % [name, found])
					continue
				var r := await j.hero_test(i, "INT (Survival)", 0, Journey.explorer(i))
				var found := int(r[1]) / 10 * 10
				var snared := int(r[1]) / 5 * 5 if Journey.has_snares(i) else 0
				j.supplies += found + snared
				lines.append("%s forages %d Camp Supplies (%d)%s." % [name, found + snared, r[1], ", %d of it from the snares" % snared if snared else ""])
			"Scout ahead":
				var r := await j.hero_test(i, "INT (Survival)", 15, Journey.explorer(i) or RoguePaths.scouts_ahead(Run.party[i].data))
				if r[0] and j.known < j.deck.size():
					j.known += 1
					lines.append("%s scouts ahead (%d) and sees what's coming." % [name, r[1]])
				else:
					lines.append("%s scouts ahead (%d) and learns nothing." % [name, r[1]])
			"Tend":
				var line := await _tend(i, j)
				if line:
					lines.append(line)
			"Cultivate":
				if not Alchemy.has_tools(Run.party[i].case, Alchemy.HERB_TOOLS):
					lines.append("%s has no Herbalist's Tools to tend herbs with." % name)
				elif Run.give(Alchemy.batch(), i) or _spread(Alchemy.batch()) >= 0:
					lines.append("%s tends a bed of herbs by the fire: a Batch of herbs by morning." % name)
				else:
					lines.append("%s tends a bed of herbs, but there's no room in any pack for the Batch." % name)
			"Repair":
				if j.armor >= j.max_armor:
					lines.append("%s checks the wagon. It's sound." % name)
				else:
					var r := await j.hero_test(i, "INT (Crafting)", 15)
					if r[0]:
						j.armor += 1
					lines.append("%s %s (%d)." % [name, "mends the wagon: Armor +1" if r[0] else "can't mend the wagon", r[1]])
	for i in _level.heroes.size():
		if _level.heroes[i].state == Fighter.State.DEAD or _level.heroes[i].escaped or Run.party[i].data.get("job", "") != "Ranger":
			continue
		var found := Beasts.forage(Run.party[i].data, j.rng)
		if not found.is_empty() and Run.give(Items.gear(found), i):
			lines.append("%s finds %s for the beasts (INT (Survival))." % [Run.party[i].data.name, found.to_lower()])
	if _night.get("hungry", false):
		lines.append("There wasn't enough to eat. Nobody is rested.")
		var scavengers := level.rest_party(func(i: int) -> bool: return Heritage.trait_in(Run.party[i].data, "Carrion Stomach"))
		if scavengers > 0:
			lines.append("Except a Ferix: carrion will do, and they sleep well.")
		if _rites.has("moonlit_vigil"):
			for hero in level.heroes:
				hero.spent["hit_dice"] = maxi(int(hero.spent.get("hit_dice", 0)) - 1, 0)  # the moon's circle: 1 Hit Die back
			lines.append("The Moonlit Vigil gives everyone a Hit Die back.")
		level.short_rest()  # Hit Dice and the like; the Ferix rested already, with nothing left to spend
		lines.append("A short rest all the same: Hit Dice for the wounds.")
	elif _night.get("broken", false):
		var back := j.refund(_night)
		var hour := _ordinal(int(_night.hour))
		if int(_night.hour) <= Journey.BROKEN_EARLY:
			level.short_rest()
			lines.append("The raid broke the night in the %s hour. %d Camp Supplies saved; only a short rest." % [hour, back])
		else:
			level.partial_rest()
			lines.append("The raid broke the night in the %s hour. %d Camp Supplies saved. Wounds half mended, half the Hit Dice and mana back; no Exhaustion comes off." % [hour, back])
	else:
		var changed := _changes(j)
		level.rest_party(func(i: int) -> bool: return not i in changed)
		if changed.is_empty():
			lines.append("Everyone sleeps: wounds and Exhaustion are gone.")
		else:
			j.raise(1)
			lines.append("Everyone else sleeps. %s %s in the night, and is out in the trees till dawn: no rest, and something heard. Profile +1." % [
				" and ".join(changed.map(func(i: int) -> String: return Run.party[i].data.name)), "changes" if changed.size() == 1 else "change"])
	for key: int in _work:
		if _work[key] == CALL_BACK_TASK and key < KEEPER_TASK:
			lines.append(await _call_back(key, j))
			break
	lines.append_array(_tend_after())  # Tend's health, on whoever the night left worst off
	lines.append_array(_herbalist(j))  # the wagon's Herbalist: health, then potions
	lines.append_array(Rituals.study(Run.party))  # a Ritualist's book, mastered
	lines.append_array(Ammo.fletch_party(Run.party))  # arrows whittled by the fire
	j.rest()
	_save_due = "road"  # written once the party is back on the road chart
	lines.append("Dawn. Profile %d. %d Camp Supplies left." % [j.profile, j.supplies])
	var entries: Array = [["Break camp: take the road on", _break_camp, "On to the next card%s." % (", with the Outrider's word first" if _outrider() >= 0 else "")],
		["Stay at the fire for now", func() -> void: pass, "Back to the camp. Take the road on from the road chart (%s) when you're ready." % Controls.label("road_chart")],
		["Stay another 8 hours (%d Camp Supplies, Profile -1)" % j.needed(j.eats()), _linger]]
	if _hermitage_rest and _any_talents():
		lines.append("The monks will sit with anyone who wants to study: each of you can retrain a Talent, even one who swapped last night.")
		entries.insert(1, ["Study with the monks", _study_with_monks])
	_ask("Morning", lines, entries)


## Break camp in the morning: straight on to the next card, or to the chart when there's news to weigh first.
func _break_camp() -> void:
	if _outrider() >= 0 or _land_reader() >= 0 or Run.journey.lost_dc() > 0:
		_road_chart_here.call_deferred()
	else:
		_rush_on.call_deferred(-1)


## The Hermitage's morning: a Talent retrained with the monks, on top of the rest's own swap.
func _study_with_monks() -> void:
	for member in Run.party:
		member.erase("swapped_at")
	_talents_who(func() -> void: pass)


## Who the curse takes tonight: each cursed hero, on a 1 of Disease.CHANGE_DIE.
func _changes(j: Journey) -> Array:
	var out: Array = []
	for i in mini(_level.heroes.size(), Run.party.size()):
		if _level.heroes[i].state != Fighter.State.DEAD and Disease.is_curse(String(Run.party[i].get("disease", _level.heroes[i].disease))) \
				and j.rng.randi_range(1, Disease.CHANGE_DIE) == 1:
			out.append(i)
	return out


## Lingering in camp: 8 more hours, the supplies again, the Profile down 1. After a night that wasn't a proper
## rest it gives the one the party missed; otherwise it only shakes off whatever follows. Once a night.
func _linger() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	var missed: bool = _night.get("broken", false) or _night.get("hungry", false)
	var fed := j.linger()
	var lines: Array[String] = ["You stay put. Eight hours pass; the trail behind you goes cold (Profile %d)." % j.profile]
	if not fed:
		lines.append("There wasn't enough to eat. Nobody is better for it.")
	elif missed:
		level.rest_party()
		lines.append("This time everyone sleeps: wounds and Exhaustion are gone.")
	else:
		lines.append("You rested last night already: only one proper rest a day.")
	j.rest()
	lines.append("%d Camp Supplies left." % j.supplies)
	_tell("Lingering", lines)


# --- The Wolfswood ---

## Eight hours lost on the spot: a leg for the clock and for Exhaustion.
## failed: the wagon is stuck because a test failed, which Reinforced Axles shrug off.
func _stuck(heading: String, first: String, failed := false) -> void:
	var j := Run.journey
	if failed and j.has("axles"):
		_tell(heading, ["%s The Reinforced Axles take it, and you're on your way without losing the hours." % first] as Array[String])
		return
	var cost := j.stuck()
	(_level as JourneyLevel).tire(cost)
	_tell(heading, ["%s It's %s when you're through.%s" % [first, Journey.TIME_NAME[j.time].to_lower(),
		" Everyone takes %d Exhaustion." % cost if cost > 0 else ""]] as Array[String])


## Who could try a card's check, each with their odds at its DC (dis: at disadvantage).
func _heroes_who_can(skill: String, verb: String, act: Callable, dc: int, dis := false) -> Array:
	var entries: Array = []
	for i in _level.heroes.size():
		if _level.can_carry(_level.heroes[i]) and i < Run.party.size():
			entries.append(["%s %s (%s)" % [Run.party[i].data.name, verb, Run.journey.odds(i, skill, dc, false, dis)], act.bind(i),
				Run.journey.odds_detail(i, skill, dc, false, dis, 0, "", "the dark" if dis and skill == "INT (Survival)" else "")])
	return entries


func _shrine_card() -> void:
	var j := Run.journey
	var lines: Array[String] = []
	var entries: Array = []
	if not j.done.has("offered"):
		lines.append("Leave an offering, any piece of Treasure, and everyone is healed a quarter of their wounds and sheds a point of Exhaustion.")
		for find: Dictionary in Run.finds:
			entries.append(["Offer %s (%s %s, worth %d)" % [find.name, find.quality, find.type, Treasure.base_price(find.quality)], _offer_at_shrine.bind(find)])
	if not j.done.has("prayed") and not j.deck.is_empty():
		lines.append("One of you can pray: ATT (Divinity) against DC %d. If the god hears, the shrine shows you the next card." % JourneyCards.dc("crossroads_shrine"))
		entries.append_array(_heroes_who_can("ATT (Divinity)", "prays", _pray_at_shrine, JourneyCards.dc("crossroads_shrine")))
	if entries.is_empty():
		_tell("The shrine", ["The shrine has given what it gives."] as Array[String])
		return
	entries.append(["Leave it", func() -> void: pass])
	_ask("The shrine", lines, entries)


func _offer_at_shrine(find: Dictionary) -> void:
	Run.journey.done.append("offered")
	Run.remove_find(find)
	for hero in _level.heroes:
		if hero.is_up():
			hero.heal(hero.max_hp * 0.25)
			hero.exhaustion = maxf(hero.exhaustion - 1.0, hero.lasting())
	_tell("The shrine", ["You leave %s on the stone. The ache goes out of you." % find.name] as Array[String])


func _pray_at_shrine(who: int) -> void:
	var j := Run.journey
	j.done.append("prayed")
	var result := await j.hero_test(who, "ATT (Divinity)", JourneyCards.dc("crossroads_shrine"))
	var name: String = Run.party[who].data.name
	if not result[0] or j.deck.is_empty():
		_tell("The shrine", ["%s prays (%d). Nobody answers." % [name, result[1]]] as Array[String])
		return
	j.known = maxi(j.known, 1)
	var next: Dictionary = JourneyCards.DATA[j.deck[0]]
	_tell("The shrine", ["%s prays (%d), and knows the god's name. Behind closed eyes, the road ahead: %s (%s, Rank %d)." % [
		name, result[1], next.name, next.suit, next.rank]] as Array[String])


func _deadfall() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The deadfall", ["The way is clear." if not j.passed_free("deadfall") else "You cut through here on the way out."] as Array[String])
		return
	var dc := JourneyCards.dc("deadfall")
	var lines: Array[String] = ["Clear the road: the crew saw through, and you're Stuck for eight hours. Unless one of you takes the wagon's axe and passes STR (Athletics) against DC %d: then it's cleared in time." % dc,
		"Drive round: the wagon's Mobility test, d20 + %d against %d. If it fails, the wagon takes Damage 1 (Armor -1) and you're Stuck anyway." % [j.mobility + j.level_of("guide"), dc]]
	var entries: Array = [["The crew saws through", func() -> void:
		j.done.append("crossed")
		j.cleared.append("deadfall")
		_stuck("The deadfall", "Eight hours of sawing.")]]
	if not j.done.has("axe"):
		entries.append_array(_heroes_who_can("STR (Athletics)", "takes the axe", _chop, JourneyCards.dc("deadfall")))
	entries.append(["Drive round", _drive_round])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The deadfall", lines, entries)


func _chop(who: int) -> void:
	var j := Run.journey
	j.done.append("axe")
	var result := await j.hero_test(who, "STR (Athletics)", JourneyCards.dc("deadfall"))
	var name: String = Run.party[who].data.name
	j.done.append("crossed")
	j.cleared.append("deadfall")
	if result[0]:
		_tell("The deadfall", ["%s hacks a gap through in no time (%d). The road is clear." % [name, result[1]]] as Array[String])
		return
	_stuck("The deadfall", "%s tires before the trunk does (%d). The crew finish it with the saw." % [name, result[1]])


func _drive_round() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("deadfall"))
	if result[0]:
		j.cleared.append("deadfall")
		_tell("The deadfall", ["The wagon jolts round through the trees and back onto the road (%d)." % result[1]] as Array[String])
		return
	j.armor -= 1
	_stuck("The deadfall", "The wagon jams between two trunks (%d). Armor %d. Eight hours getting it out." % [result[1], j.armor], true)


func _woodcutters() -> void:
	var j := Run.journey
	if j.done.has("talked"):
		_woodcutters_trade("They've said what they have to say.")
		return
	j.done.append("talked")
	var total := j.disposition(4)
	var mood := Journey.disposition_name(total)
	match mood:
		"friendly":
			j.done.append("friendly")
			var said := "They wave you over to the fire (%d, friendly)." % total
			if not j.deck.is_empty():
				j.known = maxi(j.known, 1)
				var next: Dictionary = JourneyCards.DATA[j.deck[0]]
				said += " They know what's ahead: %s (%s, Rank %d)." % [next.name, next.suit, next.rank]
			_woodcutters_trade(said)
		"wary":
			_tell("The woodcutters", ["They don't stop chopping (%d, wary). Strangers in the woods are trouble." % total] as Array[String])
		_:
			j.raise(1)
			_tell("The woodcutters", ["They watch you pass and say nothing to you (%d, %s). They'll say plenty to others: Profile +1." % [total, mood]] as Array[String])


func _woodcutters_trade(first: String) -> void:
	var j := Run.journey
	if not j.done.has("friendly"):
		_tell("The woodcutters", [first] as Array[String])
		return
	_ask("The woodcutters", [first, "They'll sell 50 Camp Supplies for 20 coin. You have %d coin and %d Camp Supplies." % [Run.coins, j.supplies]] as Array[String], [
		["Buy 50 Camp Supplies (20 coin)", func() -> void:
			if Run.coins < 20:
				_woodcutters_trade.call_deferred("You can't pay.")
				return
			Run.coins -= 20
			j.supplies += 50
			Sfx.play("coin")
			_woodcutters_trade.call_deferred("Loaded on the wagon.")],
		["That's all", func() -> void: pass]])


## The Wolf Pack: fight, defend, run, or feed them. Killing or feeding settles them for the trip.
func _wolves() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The wolves", ["The pack lets you be. They watch the wagon go by from the trees." if j.settled.has("wolf_pack") else "The howls fall behind you."] as Array[String])
		return
	var n := j.wolves()
	var dc := JourneyCards.dc("wolf_pack")
	var lines: Array[String] = ["%d wolves%s, in the trees on both sides of the road." % [n, ", bold in the dark" if n > 3 else ""],
		"Fight: they come at you on the road. Kill them or scatter them, and they leave you be for the rest of the trip.",
		"Defend: circle the wagon, d20 + Armor %d against %d. If it fails they drag off one of the crew and a horse: Mobility -1 for the rest of the trip." % [j.armor, dc],
		"Run: the wagon's Mobility test, d20 + %d against %d. You're through, but loud: Profile +1. If it fails, they're on you at the wagon." % [j.mobility + j.level_of("guide"), dc],
		"Feed them: throw them %d Camp Supplies, %d a wolf. They take it and let you pass, and leave you be for the rest of the trip. You have %d." % [n * Journey.FEED_EACH, Journey.FEED_EACH, j.supplies],
		"Defend or run, and they're still out here on the way home."]
	var entries: Array = [["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_wolves]]
	if j.supplies >= n * Journey.FEED_EACH:
		entries.append(["Feed them (%d Camp Supplies)" % (n * Journey.FEED_EACH), _feed_wolves])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The wolves", lines, entries)


## The Collectors: fight them, or let them take what's owed. They can't be outrun, and paying in
## full sends them off.
func _collectors() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The collectors", ["The riders are gone." if Run.debt_total() == 0 or j.settled.has("collectors") else "The riders are behind you, for now."] as Array[String])
		return
	var owed := Run.debt_total()
	var dc := JourneyCards.dc("collectors")
	var lines: Array[String] = ["%d riders, a captain at their head. \"%d, and we're gone.\"" % [Run.collectors().size(), owed],
		"Fight: drive them off. The debt still stands.",
		"Defend: circle the wagon, d20 + Armor %d against %d. If it fails they take coin, then Treasure from the wagon, until what you owe is covered; what they take pays it." % [j.armor, dc],
		"You can't outrun them: they know your road. You have %d coin." % Run.coins]
	var entries: Array = [["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_collectors]]
	if Run.coins >= owed:
		entries.append(["Pay them in full (%d coin)" % owed, _pay_collectors])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The collectors", lines, entries)


func _defend_collectors() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.defend_test(JourneyCards.dc("collectors"))
	if result[0]:
		_tell("The collectors", ["You hold them off the wagon (%d). They ride on ahead. They'll be back." % result[1]] as Array[String])
		return
	var took: Array = Run.collected()
	var what: Array[String] = []
	if int(took[0]) > 0:
		what.append("%d coin" % took[0])
	what.append_array(took[1])
	var left := Run.debt_total()
	_tell("The collectors", ["They get past you (%d) and take %s. %s" % [result[1], " and ".join(what) if not what.is_empty() else "nothing: there's nothing to take",
		"You owe nothing now." if left == 0 else "You still owe %d." % left]] as Array[String])


func _pay_collectors() -> void:
	var j := Run.journey
	for key: String in Run.debts():
		Run.coins -= Run.debt(key)
		Run.pay_debt(key, Run.debt(key))
	j.done.append("crossed")
	j.settled.append("collectors")
	Sfx.play("coin")
	_tell("The collectors", ["The captain counts it twice, and they ride off. You owe nothing now."] as Array[String])


func _threat_ids() -> Array[String]:
	var ids: Array[String] = []
	var card := (_level as JourneyLevel).card
	if card == "webbed_hollow":
		ids.assign(["giant_spider", "giant_spider"])
	elif card == "bandit_ambush":
		for i in JourneyCards.BANDITS:
			ids.append("bandit")
	elif card == "battlefield":
		for i in maxi(_risen, 1):
			ids.append("skeleton")
	elif card == "lion_pride":
		for i in JourneyCards.LIONS:
			ids.append("lion")
	elif card == "centaur_herd":
		for i in JourneyCards.CENTAURS:
			ids.append("centaur")
	elif card == "griffon_hunt":
		ids.append("griffon")
	elif card == "house_patrol":
		ids.assign(JourneyCards.PATROL)
	elif card == "thing_in_the_wolfswood":
		ids.assign(JourneyCards.THING)
	elif card == "collectors":
		ids.assign(Run.collectors())
	elif card == "ogre_raiders":
		ids.append("troll" if Run.journey.done.has("troll") else "ogre")
	elif card == "giants_toll":
		ids.append("giant")
	elif card == "wyvern_ledge":
		ids.append("wyvern")
	else:
		for i in Run.journey.wolves():
			ids.append("wolf")
	return ids


func _fight_threat(at_wagon: bool) -> void:
	Run.journey.done.append("crossed")
	if (_level as JourneyLevel).card == "house_patrol":
		Run.grudges[_house()] = int(Run.grudges.get(_house(), 0)) + 1
		Events.say("You drew on House %s's soldiers. They will remember." % _house(), Color("c2452d"))
	(_level as JourneyLevel).set_on(_threat_ids(), at_wagon)


## Beaten: killed or scattered. They leave you be for the rest of the trip.
func _after_fight() -> void:
	var card := (_level as JourneyLevel).card
	Run.journey.settled.append(card)
	_tell(JourneyCards.DATA[card].name, ["The %s are dead or fled. They won't trouble this road again while you're on it." % Enemies.PEOPLE[(_level as JourneyLevel).threat.race]] as Array[String])


func _defend_wagon() -> void:
	var j := Run.journey
	var card := (_level as JourneyLevel).card
	j.done.append("crossed")
	var result := j.defend_test(JourneyCards.dc(card))
	if result[0]:
		_tell(JourneyCards.DATA[card].name, ["You hold them off the wagon (%d). They melt back into the trees." % result[1]] as Array[String])
		return
	j.crew = maxi(j.crew - 1, 0)
	if card == "lion_pride":
		j.mobility -= 1
		var food := mini(JourneyCards.PRIDE_LOSS, j.supplies)
		j.supplies -= food
		_tell("The lions", ["They get past you (%d). A horse goes down, one of the crew with it, and they tear into %d Camp Supplies. %d crew left, Mobility %d." % [
			result[1], food, j.crew, j.mobility]] as Array[String])
		return
	if card == "griffon_hunt":
		j.crew += 1  # it takes a horse, not a hand
		j.mobility -= 1
		_tell("The griffon", ["It drops out of the sky past your shields (%d) and carries off a horse. Mobility %d for the rest of the trip." % [result[1], j.mobility]] as Array[String])
		return
	if card == "thing_in_the_wolfswood":
		j.crew = maxi(j.crew - (JourneyCards.THING_CREW - 1), 0)
		var up: Array = []
		for i in mini(_level.heroes.size(), Run.party.size()):
			if _level.heroes[i].is_up():
				up.append(i)
		var bit := await _bitten(int(up[j.rng.randi_range(0, up.size() - 1)])) if not up.is_empty() else ""
		_tell("The silence", ["It comes through the circle (%d). Two of the crew are dragged into the dark. %s %d crew left." % [result[1], bit, j.crew]] as Array[String])
		return
	if card == "ogre_raiders":
		j.crew += 1  # it wants the food, not the hands
		var food := mini(JourneyCards.OGRE_BRIBE, j.supplies)
		j.supplies -= food
		var what := "troll" if j.done.has("troll") else "ogre"
		_tell("The %s" % what, ["It shoulders through your shields (%d), rips the cover off the wagon and makes off with %d Camp Supplies. %d left." % [result[1], food, j.supplies]] as Array[String])
		return
	if card == "giants_toll":
		j.crew += 1
		j.armor -= JourneyCards.GIANT_DAMAGE
		_tell("The giant", ["Rocks the size of barrels come down on the wagon (%d). It holds together, just: Armor %d." % [result[1], j.armor]] as Array[String])
		return
	if card == "wyvern_ledge":
		_tell("The wyvern", ["It drops off the cliff past your shields (%d), and one of the crew goes up with it. %d crew left." % [result[1], j.crew]] as Array[String])
		return
	if card == "bandit_ambush":
		_tell("The bandits", ["They get past you to the wagon (%d). One of the crew is cut down, and they take %s. %d crew left." % [result[1], _lose_cargo(2), j.crew]] as Array[String])
		return
	if card == "wolf_pack":
		j.mobility -= 1
		_tell("The wolves", ["They get past you (%d). They drag off one of the crew and a horse. %d crew left, Mobility %d." % [result[1], j.crew, j.mobility]] as Array[String])
		return
	_tell(JourneyCards.DATA[card].name, ["Silk drops out of the canopy (%d). One of the crew is cocooned and hauled up into the dark. %d crew left." % [result[1], j.crew]] as Array[String])


func _run_wolves() -> void:
	var j := Run.journey
	var result := j.mobility_test(JourneyCards.dc("wolf_pack"))
	if result[0]:
		j.done.append("crossed")
		j.raise(1)
		_tell("The wolves", ["The horses bolt, and the wagon outruns them (%d). Everything in the woods heard you: Profile +1." % result[1]] as Array[String])
		return
	_fight_threat(true)
	Events.say("The wagon can't outrun them (%d). They're on you." % result[1], Color("c2452d"))


func _feed_wolves() -> void:
	var j := Run.journey
	var food := j.wolves() * Journey.FEED_EACH
	j.supplies -= food
	j.done.append("crossed")
	j.settled.append("wolf_pack")
	_tell("The wolves", ["You throw them %d Camp Supplies. They take it and slink off. They'll leave you be. %d left." % [food, j.supplies]] as Array[String])


# --- The Grasslands and the Road Cards ---

## Cargo off the wagon: Treasure riding in it first, then Camp Supplies, 10 for each piece short. Says what went.
func _lose_cargo(count: int) -> String:
	var j := Run.journey
	var gone: Array[String] = []
	var short := 0
	for k in count:
		if Run.wagon.is_empty():
			short += 1
			continue
		var piece: Dictionary = Run.wagon.pop_at(j.rng.randi_range(0, Run.wagon.size() - 1))
		gone.append(String(piece.get("name", "a piece of Treasure")))
	if short > 0:
		var food := mini(short * 10, j.supplies)
		j.supplies -= food
		gone.append("%d Camp Supplies" % food)
	return " and ".join(gone)


## A piece of Treasure of a kind, stowed on whoever found it.
func _card_treasure(who: int, kind: String) -> String:
	var hero: Fighter = _level.heroes[who]
	var found := Treasure.roll(Run.journey.rng, RoadFinds.TREASURE_TENSION, kind)
	_level.stow({"kind": "treasure", "name": found[0], "type": found[1], "quality": found[2]}, hero, hero.global_position)
	return "%s (%s)" % [found[0], found[2]]


## The Grove's Leyline: a caster of Primordial spells has all their mana back.
func _leyline() -> void:
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		var spells: Array = Run.party[i].data.get("sheet", {}).get("spells", [])
		if hero.mana_dice > 0 and hero.mana_tapped > 0 and spells.any(func(id: String) -> bool:
				return Spells.known(id) and String(Spells.DIVINE[id].get("source", "")) == "Primordial"):
			hero.mana_tapped = 0
			Events.say("%s draws on the Leyline: all their mana is back" % hero.display_name, Color("9fc08a"))


func _farmsteads() -> void:
	var j := Run.journey
	if j.done.has("searched"):
		_tell("The farmsteads", ["You've been through the ashes."] as Array[String])
		return
	var lines: Array[String] = ["Pass by, and nothing happens.",
		"Or search the ruins: PER (Awareness) against DC %d finds %d Camp Supplies and an Heirloom. Someone sees you picking through the ashes either way: Profile +1." % [
			JourneyCards.dc("burned_farmsteads"), JourneyCards.FARM_SUPPLIES]]
	var entries: Array = _heroes_who_can("PER (Awareness)", "searches the ruins", _search_farms, JourneyCards.dc("burned_farmsteads"))
	entries.append(["Pass by", func() -> void: pass])
	_ask("The farmsteads", lines, entries)


func _search_farms(who: int) -> void:
	var j := Run.journey
	j.done.append("searched")
	var result := await j.hero_test(who, "PER (Awareness)", JourneyCards.dc("burned_farmsteads"))
	j.raise(1)
	var name: String = Run.party[who].data.name
	if not result[0]:
		_tell("The farmsteads", ["%s turns over ash and finds ash (%d). Someone on the far ridge watched you do it: Profile +1." % [name, result[1]]] as Array[String])
		return
	j.supplies += JourneyCards.FARM_SUPPLIES
	_tell("The farmsteads", ["%s finds a root cellar the fire missed (%d): %d Camp Supplies, and %s. Someone on the far ridge watched you take it: Profile +1." % [
		name, result[1], JourneyCards.FARM_SUPPLIES, _card_treasure(who, "Heirlooms")]] as Array[String])


func _ford() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The ford", ["You're across."] as Array[String])
		return
	var dc := JourneyCards.dc("swollen_ford")
	var lines: Array[String] = ["Wait for it to drop: you're Stuck for eight hours.",
		"Ford it: the wagon's Mobility test, d20 + %d against %d. If it fails, the wagon takes Damage 1 (Armor -1), the water takes two pieces of its load, and you're Stuck on the wrong bank anyway." % [j.mobility + j.level_of("guide"), dc]]
	_ask("The ford", lines, [["Wait for it to drop", func() -> void:
		j.done.append("crossed")
		j.cleared.append("swollen_ford")
		_stuck("The ford", "Eight hours watching the water.")], ["Ford it", _ford_it], ["Not yet", func() -> void: pass]])


func _ford_it() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("swollen_ford"))
	if result[0]:
		j.cleared.append("swollen_ford")
		_tell("The ford", ["The horses find their feet, and the wagon comes out dripping on the far bank (%d)." % result[1]] as Array[String])
		return
	j.armor -= 1
	_stuck("The ford", "The current takes the wagon sideways (%d). Armor %d, and the river has %s. Eight hours to get it out." % [result[1], j.armor, _lose_cargo(2)], true)


func _battlefield() -> void:
	var j := Run.journey
	if j.done.has("searched"):
		_tell("The battlefield", ["You've taken what the dead will give."] as Array[String])
		return
	var lines: Array[String] = ["Search it: PER (Awareness) against DC %d finds Heirlooms and Coins, and on 20 or more a Memento Mori." % JourneyCards.dc("battlefield")]
	if j.now == Journey.Hour.NIGHT:
		lines.append("It's night. Whatever lies here won't let you take from it without a fight.")
	var entries: Array = _heroes_who_can("PER (Awareness)", "searches", _search_battlefield, JourneyCards.dc("battlefield"))
	entries.append(["Leave the dead be", func() -> void: pass])
	_ask("The battlefield", lines, entries)


func _search_battlefield(who: int) -> void:
	var j := Run.journey
	j.done.append("searched")
	var result := await j.hero_test(who, "PER (Awareness)", JourneyCards.dc("battlefield"))
	var name: String = Run.party[who].data.name
	var lines: Array[String] = []
	if result[0]:
		var found: Array[String] = [_card_treasure(who, "Heirlooms"), _card_treasure(who, "Coins")]
		if int(result[1]) >= JourneyCards.MEMENTO_ON:
			found.append(_card_treasure(who, "Memento Mori"))
		lines.append("%s finds what the looters missed (%d): %s." % [name, result[1], ", ".join(found)])
	else:
		lines.append("%s finds rust and bones (%d)." % [name, result[1]])
	if j.now == Journey.Hour.NIGHT:
		_risen = j.rng.randi_range(JourneyCards.BATTLE_DEAD.x, JourneyCards.BATTLE_DEAD.y)
		lines.append("Bones stand up out of the grass: %d of them, to defend their dead." % _risen)
		(_level as JourneyLevel).set_on(_threat_ids(), false)
	_tell("The battlefield", lines)


## Market Town: buy, sell, hire, or rest the night.
func _market(first := "") -> void:
	var j := Run.journey
	var lines: Array[String] = []
	if first != "":
		lines.append(first)
	lines.append("Camp Supplies, %d for %d coin; torches and lamp oil, %d each; a hand for the wagon, %d. They'll buy Treasure at market prices." % [
		JourneyCards.MARKET_SUPPLIES, JourneyCards.MARKET_SUPPLIES_PRICE, JourneyCards.MARKET_LIGHT_PRICE, JourneyCards.MARKET_CREW_PRICE])
	lines.append("You have %d coin, %d Camp Supplies and %d crew. You can rest here tonight at the fire." % [Run.coins, j.supplies, j.crew])
	var entries: Array = [["Buy %d Camp Supplies (%d coin)" % [JourneyCards.MARKET_SUPPLIES, JourneyCards.MARKET_SUPPLIES_PRICE], func() -> void:
		if not _pay(JourneyCards.MARKET_SUPPLIES_PRICE):
			_market.call_deferred("You can't pay.")
			return
		j.supplies += JourneyCards.MARKET_SUPPLIES
		_market.call_deferred("Loaded on the wagon.")]]
	for kind: Run.Light in [Run.Light.TORCH, Run.Light.LANTERN]:
		entries.append(["Buy a %s (%d coin)" % ["torch" if kind == Run.Light.TORCH else "flask of oil", JourneyCards.MARKET_LIGHT_PRICE], func() -> void:
			if Run.coins < JourneyCards.MARKET_LIGHT_PRICE:
				_market.call_deferred("You can't pay.")
				return
			if not Run.find_light(kind, _level.heroes.find(_level.player.fighter)):
				_market.call_deferred("There's no room for it in your pack.")
				return
			_pay(JourneyCards.MARKET_LIGHT_PRICE)
			_market.call_deferred("Bought.")])
	entries.append(["Hire a hand (%d coin)" % JourneyCards.MARKET_CREW_PRICE, func() -> void:
		if not _pay(JourneyCards.MARKET_CREW_PRICE):
			_market.call_deferred("You can't pay.")
			return
		j.crew += 1
		_market.call_deferred("A hand signs on with the wagon.")])
	for find: Dictionary in Run.finds:
		var price := Factions.price(Factions.MARKET, find)
		entries.append(["Sell %s (%d coin)" % [find.name, price], func() -> void:
			Run.remove_find(find)
			Run.coins += price
			Sfx.play("coin")
			_market.call_deferred("Sold %s for %d." % [find.name, price])])
	entries.append(["That's all", func() -> void: pass])
	_ask("The market", lines, entries)


func _pay(coin: int) -> bool:
	if Run.coins < coin:
		return false
	Run.coins -= coin
	Sfx.play("coin")
	return true


## Bandit Ambush: they roll their mood first. Wary, they'll take a toll; friendly, they want richer prey.
func _ambush() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The bandits", ["The bandits are gone." if j.settled.has("bandit_ambush") else "The tree is behind you."] as Array[String])
		return
	var lines: Array[String] = []
	if not j.done.has("hailed"):
		j.done.append("hailed")
		var total := j.disposition(6)
		var mood := Journey.disposition_name(total)
		if mood == "friendly":
			j.done.append("crossed")
			j.cleared.append("bandit_ambush")
			_tell("The bandits", ["They look the wagon over and drag the tree aside (%d, friendly). \"Not worth the trouble. Go on.\"" % total] as Array[String])
			return
		if mood == "wary":
			j.done.append("toll")
		lines.append("Their captain sizes you up (%d, %s)." % [total, mood])
	var dc := JourneyCards.dc("bandit_ambush")
	lines.append("%d bandits, across the road behind the tree." % JourneyCards.BANDITS)
	var entries: Array = []
	if j.done.has("toll"):
		lines.append("\"Pay, and pass.\" %d coin, or %d Camp Supplies. You have %d coin and %d Camp Supplies." % [JourneyCards.BANDIT_TOLL, JourneyCards.BANDIT_TOLL_SUPPLIES, Run.coins, j.supplies])
		if Run.coins >= JourneyCards.BANDIT_TOLL:
			entries.append(["Pay %d coin" % JourneyCards.BANDIT_TOLL, _ambush_toll.bind(true)])
		if j.supplies >= JourneyCards.BANDIT_TOLL_SUPPLIES:
			entries.append(["Pay %d Camp Supplies" % JourneyCards.BANDIT_TOLL_SUPPLIES, _ambush_toll.bind(false)])
	lines.append("Fight: they come at you on the road. Beat them and the road is yours for the trip.")
	lines.append("Defend: circle the wagon, d20 + Armor %d against %d. If it fails, one of the crew is cut down and they take two pieces of the load." % [j.armor, dc])
	lines.append("Run: the wagon's Mobility test, d20 + %d against %d, round the tree and away: Profile +1. If it fails, they're on you at the wagon." % [j.mobility + j.level_of("guide"), dc])
	entries.append_array([["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The bandits")]])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The bandits", lines, entries)


func _ambush_toll(coin: bool) -> void:
	var j := Run.journey
	if coin:
		_pay(JourneyCards.BANDIT_TOLL)
	else:
		j.supplies -= JourneyCards.BANDIT_TOLL_SUPPLIES
	j.done.append("crossed")
	j.cleared.append("bandit_ambush")
	_tell("The bandits", ["They take it and drag the tree aside. \"Pleasure.\""] as Array[String])


## Run past a Threat: through and loud, or caught at the wagon.
func _run_threat(heading: String) -> void:
	var j := Run.journey
	var result := j.mobility_test(JourneyCards.dc((_level as JourneyLevel).card))
	if result[0]:
		j.done.append("crossed")
		j.raise(1)
		_tell(heading, ["The horses bolt, and the wagon gets clear (%d). Everyone for miles heard you: Profile +1." % result[1]] as Array[String])
		return
	_fight_threat(true)
	Events.say("The wagon can't get clear (%d). They're on you." % result[1], Color("c2452d"))


func _seep() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The seep", ["The grey ground is behind you." if not j.settled.has("bloom_seep") else "Only a scar in the grass now."] as Array[String])
		return
	var dc := JourneyCards.dc("bloom_seep")
	var lines: Array[String] = ["Go round: a wide berth across open country. You're Stuck for eight hours, and it's noticed: Profile +1.",
		"Rush through: everyone holds their breath, and the wagon's Mobility test, d20 + %d against %d. If it fails, each of you makes a CON save against %d or is Blighted (health held back till you camp), and the Caravan loses one of the crew." % [j.mobility + j.level_of("guide"), dc, dc],
		"Banish it: one of you works at it for eight hours, WIS (Arcana) against %d. Done, the way is clean and the Profile drops by 2. If it fails, the hours are gone and the seep is still there." % dc]
	var entries: Array = [["Go round", func() -> void:
		j.done.append("crossed")
		j.raise(1)
		_stuck("The seep", "Eight hours the long way round. Someone saw the caravan go: Profile +1.")], ["Rush through", _rush_seep]]
	entries.append_array(_heroes_who_can("WIS (Arcana)", "banishes it", _banish_seep, JourneyCards.dc("bloom_seep")))
	entries.append(["Not yet", func() -> void: pass])
	_ask("The seep", lines, entries)


func _rush_seep() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var dc := JourneyCards.dc("bloom_seep")
	var result := j.mobility_test(dc)
	if result[0]:
		_tell("The seep", ["The horses take it at a gallop, and nobody breathes until it's behind you (%d)." % result[1]] as Array[String])
		return
	var lines: Array[String] = ["The wagon bogs in the grey (%d), and everyone breathes it." % result[1]]
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		if not hero.is_up() or hero.escaped:
			continue
		var save := await j.hero_test(i, "CON", dc)
		if save[0]:
			lines.append("%s coughs it out (%d)." % [hero.display_name, save[1]])
		else:
			hero.drain(float(hero.data.hp) * JourneyCards.BLIGHT * Heritage.blight(hero))
			lines.append("%s is Blighted (%d): their health is held back until you camp." % [hero.display_name, save[1]])
	j.crew = maxi(j.crew - 1, 0)
	lines.append("One of the crew doesn't get up. %d crew left." % j.crew)
	_tell("The seep", lines)


func _banish_seep(who: int) -> void:
	var j := Run.journey
	var result := await j.hero_test(who, "WIS (Arcana)", JourneyCards.dc("bloom_seep"))
	var name: String = Run.party[who].data.name
	if result[0]:
		j.done.append("crossed")
		j.settled.append("bloom_seep")
		j.profile = maxi(j.profile - 2, 1)
		_stuck("The seep", "%s works at the wound in the ground until it closes (%d). The grass is only grass again: Profile -2." % [name, result[1]])
		return
	_stuck("The seep", "%s works at it for hours, and it doesn't close (%d). The seep is still there." % [name, result[1]])


func _gatestorm() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The storm", ["The sky is only sky again."] as Array[String])
		return
	var dc := JourneyCards.dc("gatestorm")
	var lines: Array[String] = ["Take shelter: wait it out under the wagon. You're Stuck for eight hours, but nobody is hurt.",
		"Race it: the wagon's Mobility test, d20 + %d against %d. If it fails, each of you takes 2d%d Shock and the Caravan takes Damage 2 (Armor -2)." % [j.mobility + j.level_of("guide"), dc, JourneyCards.STORM_DIE],
		"Chase it: drive into it on purpose. As racing it, but whatever happens, a d6: on %d or more the storm leaves something behind." % JourneyCards.STORM_FIND]
	_ask("The storm", lines, [["Take shelter", func() -> void:
		j.done.append("crossed")
		_stuck("The storm", "Eight hours under the wagon while the sky screams.")], ["Race it", _race_storm.bind(false)], ["Chase it", _race_storm.bind(true)],
		["Not yet", func() -> void: pass]])


func _race_storm(chase: bool) -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("gatestorm"))
	var lines: Array[String] = []
	if result[0]:
		lines.append("The wagon %s the edge of it, and out the other side (%d)." % ["plunges through" if chase else "outruns", result[1]])
	else:
		j.armor -= 2
		lines.append("It catches you (%d). Lightning the wrong colour. Armor %d." % [result[1], j.armor])
		for i in mini(_level.heroes.size(), Run.party.size()):
			var hero: Fighter = _level.heroes[i]
			if not hero.is_up() or hero.escaped:
				continue
			var shock := j.roll_dice("Shock: %s" % hero.display_name, JourneyCards.STORM_DIE, 2)
			hero.take_damage(minf(float(shock), hero.hp - 1.0), null, "Shock")  # it burns, it doesn't kill
			lines.append("%s takes %d Shock." % [hero.display_name, shock])
	if chase:
		var left := j.roll_dice("What the storm leaves", 6)
		if left >= JourneyCards.STORM_FIND:
			var who := _level.heroes.find(_level.player.fighter)
			lines.append("Where it passed, something lies smoking in the grass (%d): %s." % [left, _card_treasure(maxi(who, 0), "")])
		else:
			lines.append("It leaves nothing behind but the smell (%d)." % left)
	_tell("The storm", lines)


func _toll_bridge() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The bridge", ["The man in the chair nods you on."] as Array[String])
		return
	var dc := JourneyCards.dc("toll_bridge")
	var lines: Array[String] = ["\"%d coin for the wagon.\" You have %d." % [JourneyCards.TOLL, Run.coins],
		"Or ford the river below: the wagon's Mobility test, d20 + %d against %d. If it fails, you're Stuck and the water takes %d Camp Supplies." % [j.mobility + j.level_of("guide"), dc, JourneyCards.TOLL_LOSS]]
	var entries: Array = []
	if Run.coins >= JourneyCards.TOLL:
		entries.append(["Pay the toll (%d coin)" % JourneyCards.TOLL, func() -> void:
			_pay(JourneyCards.TOLL)
			j.done.append("crossed")
			j.cleared.append("toll_bridge")
			_tell("The bridge", ["He bites the coin and moves his chair."] as Array[String])])
	entries.append(["Ford the river", _ford_below])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The bridge", lines, entries)


func _ford_below() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("toll_bridge"))
	if result[0]:
		_tell("The bridge", ["The wagon splashes across below him (%d). He shouts something after you." % result[1]] as Array[String])
		return
	var food := mini(JourneyCards.TOLL_LOSS, j.supplies)
	j.supplies -= food
	_stuck("The bridge", "The wagon sticks midstream (%d), and the water gets into the sacks: %d Camp Supplies gone. He watches from his chair the whole time." % [result[1], food], true)


# --- Batch 2: the cards with new monsters ---

func _pride() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The lions", ["The pride is behind you." if not j.settled.has("lion_pride") else "The long grass is only grass now."] as Array[String])
		return
	var dc := JourneyCards.dc("lion_pride")
	var lines: Array[String] = ["%d lions lying up in the long grass beside the road." % JourneyCards.LIONS,
		"Fight: they come out of the grass at you. A lion with another beside it on the same hero strikes harder, and they pounce.",
		"Defend: circle the wagon, d20 + Armor %d against %d. If it fails they drag down a horse (Mobility -1) and tear into %d Camp Supplies." % [j.armor, dc, JourneyCards.PRIDE_LOSS],
		"Run: the wagon's Mobility test, d20 + %d against %d: Profile +1. If it fails, they're on you at the wagon." % [j.mobility + j.level_of("guide"), dc]]
	var entries: Array = []
	if j.now == Journey.Hour.DAY and not j.done.has("stalked"):
		lines.append("It's day, and the pride is asleep. One of you can lead the wagon past without waking them: DEX (Stealth) against %d." % dc)
		entries.append_array(_heroes_who_can("DEX (Stealth)", "leads the wagon past", _slip_past_pride, JourneyCards.dc("lion_pride")))
	entries.append_array([["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The lions")],
		["Not yet", func() -> void: pass]])
	_ask("The lions", lines, entries)


func _slip_past_pride(who: int) -> void:
	var j := Run.journey
	j.done.append("stalked")
	var result := await j.hero_test(who, "DEX (Stealth)", JourneyCards.dc("lion_pride"))
	var name: String = Run.party[who].data.name
	if result[0]:
		j.done.append("crossed")
		j.cleared.append("lion_pride")
		_tell("The lions", ["%s walks the horses past at a crawl (%d). An ear twitches in the grass, and nothing more." % [name, result[1]]] as Array[String])
		return
	_fight_threat(false)
	Events.say("A wheel squeals (%d). The grass parts." % result[1], Color("c2452d"))


func _herd() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The herd", ["The herd lets you be."] as Array[String])
		return
	if j.done.has("driven"):
		_herd_drives_you_off()
		return
	var lines: Array[String] = ["%d centaurs on the road ahead, lances up. This is their grazing land, and they want a toll: %d Camp Supplies. You have %d." % [
		JourneyCards.CENTAURS, JourneyCards.CENTAUR_TOLL, j.supplies], "Or talk to them, and see what mood they're in."]
	var entries: Array = []
	if j.supplies >= JourneyCards.CENTAUR_TOLL:
		entries.append(["Pay the toll (%d Camp Supplies)" % JourneyCards.CENTAUR_TOLL, func() -> void:
			j.supplies -= JourneyCards.CENTAUR_TOLL
			j.done.append("crossed")
			j.cleared.append("centaur_herd")
			_tell("The herd", ["They take the sacks without a word and part to let the wagon through."] as Array[String])])
	entries.append(["Talk to them", _talk_to_herd])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The herd", lines, entries)


func _talk_to_herd() -> void:
	var j := Run.journey
	var total := j.disposition(6)
	var mood := Journey.disposition_name(total)
	if mood in ["friendly", "wary"]:
		j.done.append("crossed")
		j.cleared.append("centaur_herd")
		_tell("The herd", ["Their leader hears you out (%d, %s), and waves the wagon on. \"Keep to the road.\"" % [total, mood]] as Array[String])
		return
	j.done.append("driven")
	_herd_drives_you_off("They don't like the look of you (%d, %s). Lances come down." % [total, mood])


func _herd_drives_you_off(first := "") -> void:
	var j := Run.journey
	var lines: Array[String] = []
	if first != "":
		lines.append(first)
	lines.append("Fight them, or give up the toll anyway and let them drive you off the road: %s" % (
		"your Guide keeps you from getting lost, and you're only Stuck." if j.level_of("guide") > 0 else "you'll be Lost."))
	_ask("The herd", lines, [["Fight", _fight_threat.bind(false)], ["Be driven off", func() -> void:
		j.supplies = maxi(j.supplies - JourneyCards.CENTAUR_TOLL, 0)
		j.done.append("crossed")
		if j.level_of("guide") > 0:
			_stuck("The herd", "They herd you off the road and keep the toll. Your Guide brings you back to it.")
			return
		j.lose_way()
		_lose_way = true
		_ask("The herd", ["They run the wagon off the road and into the open country, and keep the toll."] as Array[String],
			[["Go on", func() -> void: (_level as JourneyLevel).leave()]])], ["Not yet", func() -> void: pass]])


func _griffon() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The griffon", ["The sky is empty." if j.settled.has("griffon_hunt") else "The shadow is behind you."] as Array[String])
		return
	var dc := JourneyCards.dc("griffon_hunt")
	_ask("The griffon", ["A griffon circles high over the wagon, and it wants the horses.",
		"Fight: it stays out of reach, then dives. Hit it while it's down. Hurt it badly in one landing and a wing breaks.",
		"Defend: d20 + Armor %d against %d. If it fails, it carries off a horse: Mobility -1 for the rest of the trip." % [j.armor, dc],
		"Run: the wagon's Mobility test, d20 + %d against %d: Profile +1. If it fails, it's on you at the wagon." % [j.mobility + j.level_of("guide"), dc]] as Array[String],
		[["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The griffon")], ["Not yet", func() -> void: pass]])


## The House that holds this road.
func _house() -> String:
	return String(JourneyCards.HOUSE.get(Run.journey.contract, "Oakenhart"))


func _patrol() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The patrol", ["The patrol is behind you." if not j.settled.has("house_patrol") else "House %s will remember this road." % _house()] as Array[String])
		return
	if not j.done.has("hailed"):
		j.done.append("hailed")
		var total := j.disposition(8)
		var mood := Journey.disposition_name(total)
		j.done.append("patrol_" + mood)
		if mood == "friendly":
			j.done.append("crossed")
			j.cleared.append("house_patrol")
			_tell("The patrol", ["Riders in House %s's colours. Their sergeant looks you over (%d, friendly) and waves you through." % [_house(), total]] as Array[String])
			return
	var lines: Array[String] = []
	var entries: Array = []
	if j.done.has("patrol_wary"):
		lines.append("House %s's sergeant wants to know your business. A toll of %d coin, or they look in the wagon. You have %d coin." % [_house(), JourneyCards.PATROL_TOLL, Run.coins])
		if Run.coins >= JourneyCards.PATROL_TOLL:
			entries.append(["Pay the toll (%d coin)" % JourneyCards.PATROL_TOLL, func() -> void:
				_pay(JourneyCards.PATROL_TOLL)
				j.done.append("crossed")
				j.cleared.append("house_patrol")
				_tell("The patrol", ["The sergeant writes something down and lifts the barrier."] as Array[String])])
		entries.append(["Let them search the wagon", func() -> void:
			j.done.append("crossed")
			j.cleared.append("house_patrol")
			_tell("The patrol", ["They go through every sack and find nothing they can object to. The barrier lifts."] as Array[String])])
	else:
		lines.append("House %s's sergeant has a name, and it's one of yours: they mean to take someone in. A fine of %d coin makes the name go away. You have %d." % [
			_house(), JourneyCards.PATROL_FINE, Run.coins])
		if Run.coins >= JourneyCards.PATROL_FINE:
			entries.append(["Pay the fine (%d coin)" % JourneyCards.PATROL_FINE, func() -> void:
				_pay(JourneyCards.PATROL_FINE)
				j.done.append("crossed")
				j.cleared.append("house_patrol")
				_tell("The patrol", ["The name is crossed out. \"Move along.\""] as Array[String])])
	lines.append("Or fight: four soldiers and two hounds. House %s will remember it." % _house())
	entries.append(["Fight", _fight_threat.bind(false)])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The patrol", lines, entries)


func _thing() -> void:
	var j := Run.journey
	if j.now == Journey.Hour.DAY:
		_tell("The silence", ["Something watched you from the trees. It's daylight; it let you pass."] as Array[String])
		return
	if j.done.has("crossed"):
		_tell("The silence", ["The birds sing again." if j.settled.has("thing_in_the_wolfswood") else "Whatever it was, it's behind you, for now."] as Array[String])
		return
	var dc := JourneyCards.dc("thing_in_the_wolfswood")
	_ask("The silence", ["A shape in the trees that walks like a man and isn't one, and two wolves with it.",
		"Fight: ordinary blades hardly bite it; silvered or magic ones do. Its bite carries a curse.",
		"Defend: d20 + Armor %d against %d. If it fails, two of the crew are taken, and it bites one of you on the way." % [j.armor, dc],
		"Run: the wagon's Mobility test, d20 + %d against %d: Profile +1. If it fails, it's on you at the wagon." % [j.mobility + j.level_of("guide"), dc]] as Array[String],
		[["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The silence")], ["Not yet", func() -> void: pass]])


## The werewolf's bite, off the field: a CON save against the curse.
func _bitten(who: int) -> String:
	var j := Run.journey
	var name: String = Run.party[who].data.name
	if Disease.immune(Run.party[who].data):
		return "It bites %s, but a Paladin's health turns the curse." % name
	var save := await j.hero_test(who, Disease.SKILL, int(Disease.DATA.lycanthropy.dc), Disease.hardy(Run.party[who].data))
	if save[0]:
		return "It bites %s, and the bite is only a bite (%d)." % [name, save[1]]
	Run.party[who]["disease"] = "lycanthropy"
	if who < _level.heroes.size():
		_level.heroes[who].disease = "lycanthropy"
	return "It bites %s (%d). The wound closes too fast. They have Lycanthropy." % [name, save[1]]


## A unicorn's mood: its d4 and the Profile (on the road, the Profile stands for Tension).
func _unicorn() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if j.done.has("unicorn") or level.unicorn == null:
		_tell("The spring", ["Only the spring, and white stones."] as Array[String])
		return
	var total := j.disposition(4)
	var mood := Journey.disposition_name(total)
	if mood != "friendly":
		level.unicorn_leaves("shy")
		_tell("The spring", ["It watches you come (%d, %s), then turns and is gone into the trees." % [total, mood]] as Array[String])
		return
	var who := _unicorn_chooses()
	if who < 0:
		level.unicorn_leaves("shy")
		_tell("The spring", ["It comes as far as the stones (%d, friendly), and no further: the Bloom is on everything you carry. It goes." % total] as Array[String])
		return
	var hero: Fighter = level.heroes[who]
	var cured := String(Run.party[who].get("disease", ""))
	hero.win_back()
	hero.heal(hero.max_hp)
	Disease.lift(hero)
	Run.party[who]["disease"] = ""
	level.unicorn_leaves("gave")
	_tell("The spring", ["It comes to the water (%d, friendly), and lays its horn against %s. Every wound closes%s." % [
		total, hero.display_name, ", and the %s is gone" % Disease.name_of(cured) if cured != "" else ""]] as Array[String])


## Whom the unicorn goes to: a curse first, then a disease, then the worst hurt. Never anyone carrying Bloom-touched spoils.
func _unicorn_chooses() -> int:
	var best := -1
	var best_need := -1.0
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		if hero.state == Fighter.State.DEAD or hero.escaped or _bloom_touched(i):
			continue
		var ill := String(Run.party[i].get("disease", hero.disease))
		var need := (2.0 if Disease.is_curse(ill) else 1.0 if ill != "" else 0.0) + 1.0 - hero.hp / maxf(hero.max_hp, 1.0)
		if need > best_need:
			best_need = need
			best = i
	return best


func _bloom_touched(i: int) -> bool:
	var case: Variant = Run.party[i].get("case")
	if case == null:
		return false
	return (case as Backpack).items().any(func(it: Dictionary) -> bool:
		return String(it.get("kind", "")) == "material" and String(it.get("affinity", "")) in JourneyCards.BLOOM_AFFINITIES)


func _spiders() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The webs", ["The spiders are gone." if j.settled.has("webbed_hollow") else "The webs are behind you."] as Array[String])
		return
	var dc := JourneyCards.dc("webbed_hollow")
	var lines: Array[String] = ["Two giant spiders wait in the canopy.",
		"Fight: they drop on you on the path.",
		"Defend: d20 + Armor %d against %d. If it fails, one of the crew is cocooned and dragged up into the trees." % [j.armor, dc]]
	var entries: Array = [["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon]]
	if _webs_seen:
		lines.append("You've seen where the webs are: you can take the wagon round, and be Stuck for eight hours instead.")
		entries.append(["Go round", func() -> void:
			j.done.append("crossed")
			_stuck("The webs", "Eight slow hours round the hollow.")])
	elif not j.done.has("looked"):
		lines.append("One of you can look for the webs before you walk into them: PER (Awareness) against DC %d. Spot them, and you can go round." % dc)
		entries.append_array(_heroes_who_can("PER (Awareness)", "looks for webs", _look_for_webs, JourneyCards.dc("webbed_hollow")))
	entries.append(["Not yet", func() -> void: pass])
	_ask("The webs", lines, entries)


func _look_for_webs(who: int) -> void:
	var j := Run.journey
	j.done.append("looked")
	var result := await j.hero_test(who, "PER (Awareness)", JourneyCards.dc("webbed_hollow"))
	_webs_seen = result[0]
	_tell("The webs", ["%s %s (%d)." % [Run.party[who].data.name, "spots the silk lines strung across the path: you can go round" if result[0] else "sees nothing but leaves", result[1]]] as Array[String])


func _trails() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The trails", ["You know the way now." if j.passed_free("tangled_trails") else "The road is ahead of you."] as Array[String])
		return
	var dc := JourneyCards.dc("tangled_trails")
	var night := j.now == Journey.Hour.NIGHT
	var lines: Array[String] = ["Blaze a trail: mark the trees as you go. You're Stuck for eight hours, but you can't get lost.",
		"Pick a path: INT (Survival) against DC %d%s. If it fails, you're Lost off the road, and these trails are still ahead of you somewhere%s." % [
			dc, ", with disadvantage in the dark" if night else "", ". Your Guide keeps you from getting lost: you're only Stuck" if j.level_of("guide") > 0 else ". You know north from the sky: you're only Stuck" if j.knows_north() else ""]]
	var entries: Array = [["Blaze a trail", func() -> void:
		j.done.append("crossed")
		j.cleared.append("tangled_trails")
		_stuck("The trails", "Eight hours of marking trees.")]]
	entries.append_array(_heroes_who_can("INT (Survival)", "picks a path", _pick_path, JourneyCards.dc("tangled_trails"),
		night and not Heritage.party_has("Star Navigator")))
	entries.append(["Not yet", func() -> void: pass])
	_ask("The trails", lines, entries)


func _pick_path(who: int) -> void:
	var j := Run.journey
	j.done.append("crossed")
	var stars := j.now == Journey.Hour.NIGHT and Heritage.party_has("Star Navigator")  # a clear night: they know the way
	var result := await j.hero_test(who, "INT (Survival)", JourneyCards.dc("tangled_trails"), false, j.now == Journey.Hour.NIGHT and not stars)
	var name: String = Run.party[who].data.name
	if result[0]:
		j.cleared.append("tangled_trails")
		_tell("The trails", ["%s finds the way through (%d)." % [name, result[1]]] as Array[String])
		return
	if j.level_of("guide") > 0:
		_stuck("The trails", "%s picks wrong (%d), but your Guide brings you back to the road." % [name, result[1]])
		return
	if stars:
		_stuck("The trails", "%s picks wrong (%d), but the stars bring you back to the road." % [name, result[1]])
		return
	if j.knows_north():
		_stuck("The trails", "%s picks wrong (%d), but you know which way north is, and find the road again." % [name, result[1]])
		return
	j.lose_way()
	_lose_way = true
	_ask("The trails", ["%s picks wrong (%d). The deer paths close in behind you." % [name, result[1]]] as Array[String],
		[["Go on", func() -> void: (_level as JourneyLevel).leave()]])


## Into a town at the end of a road: the wagon comes back as it is (Journey.return_wagon), and under a
## Pennant of Renown everyone's name arrives ahead of them.
func _off_the_road(j: Journey) -> void:
	j.return_wagon()
	if j.has("pennant"):
		for i in Run.party.size():
			if Run.party[i].alive and not Run.party[i].lost and Run.party[i].data.has("sheet"):
				var fame := j.rng.randi_range(1, Caravan.PENNANT_DIE)
				Run.set_limelight(i, Run.limelight_of(i) + fame)
				Events.say.call_deferred("The Pennant of Renown goes before %s: Limelight +%d" % [Run.party[i].data.name, fame], Color("d8b65a"))


## The end of the deck: the barrow, or home.
func _arrive() -> void:
	var j := Run.journey
	if not j.missing.is_empty():  # those Break Rank scattered find their own way to the road's end
		var all: Array = []
		for group: Dictionary in j.missing:
			all.append_array(group.who)
		Events.say.call_deferred("%s found their own way to %s" % [_names(all), j.goal], Color("9fc08a"))
		j.missing.clear()
	if j.home:
		_off_the_road(j)
		Run.journey = null
		_home_then.call()
		return
	if j.to:
		_off_the_road(j)
		Run.journey = null
		Run.travel_to(j.to)
		_start_in_town()
		return
	Tension.reset(maxf(Journey.tension_for(j.profile), Run.serenity_left()))  # the Profile Die, or what's still awake
	var dread := Run.answer_call()
	if dread > 0.0:
		Events.say.call_deferred("You stayed too long in town. The Bloom has been calling: Dread %d each" % int(dread), Lexicon.COLOR.watch)
	if not Run.board_job.is_empty() and not Run.nemesis.is_empty():
		Events.say.call_deferred("Something with a name hunts %s: %s" % [_job("place"), Nemeses.SHAPES[Run.nemesis.shape].name], Lexicon.COLOR.nemesis)
	show_map()


## Back down the same road, from the barrow's door.
func _go_home(then: Callable) -> void:
	Run.come_home(Tension.value)
	if Run.journey == null:
		then.call()
		return
	Run.journey.way_home(Tension.value)
	_home_then = then
	_next_leg()


# --- The Goathorns: the Mountain cards ---

## Each hero up and on the road: their party indexes.
func _heroes_on_road() -> Array[int]:
	var out: Array[int] = []
	for i in mini(_level.heroes.size(), Run.party.size()):
		var hero: Fighter = _level.heroes[i]
		if hero.is_up() and not hero.escaped:
			out.append(i)
	return out


## Harm off the field: it hurts, it doesn't kill.
func _road_harm(i: int, amount: int, type: String) -> void:
	var hero: Fighter = _level.heroes[i]
	hero.take_damage(minf(float(amount), hero.hp - 1.0), null, type)


func _scree() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The scree", ["The slope is behind you, still ticking."] as Array[String])
		return
	var dc := JourneyCards.dc("loose_scree")
	_ask("The scree", ["A whole slope of loose rock hangs over the road, shifting in the sun.",
		"Creep under it: one at a time, in silence. You're Stuck for eight hours.",
		"Rush past: the wagon's Mobility test, d20 + %d against %d. If it fails the slope comes down: each of you makes a DEX (Agility) save against DC %d or takes %dd%d Crush, and the Caravan takes Damage 2 (Armor -2) and loses one of the crew." % [
			j.mobility + j.level_of("guide"), dc, JourneyCards.SCREE_DC, JourneyCards.SCREE_DICE, JourneyCards.SCREE_DIE]] as Array[String],
		[["Creep under it", func() -> void:
			j.done.append("crossed")
			j.cleared.append("loose_scree")
			_stuck("The scree", "Eight hours of tiptoeing, one wagon wheel at a time.")], ["Rush past", _rush_scree], ["Not yet", func() -> void: pass]])


func _rush_scree() -> void:
	var j := Run.journey
	j.done.append("crossed")
	var result := j.mobility_test(JourneyCards.dc("loose_scree"))
	if result[0]:
		j.cleared.append("loose_scree")
		_tell("The scree", ["The horses go flat out under the slope, and a few stones bounce off the tailboard (%d). Through." % result[1]] as Array[String])
		return
	j.armor -= 2
	j.crew = maxi(j.crew - 1, 0)
	var lines: Array[String] = ["A rumble, then the hillside comes down (%d). Armor %d, and one of the crew is gone under it: %d left." % [result[1], j.armor, j.crew]]
	for i in _heroes_on_road():
		var save := await j.hero_test(i, "DEX (Agility)", JourneyCards.SCREE_DC)
		if save[0]:
			lines.append("%s throws themself clear (%d)." % [Run.party[i].data.name, save[1]])
			continue
		var crush := j.roll_dice("Crush: %s" % Run.party[i].data.name, JourneyCards.SCREE_DIE, JourneyCards.SCREE_DICE)
		_road_harm(i, crush, "Crush")
		lines.append("%s is caught (%d) and takes %d Crush." % [Run.party[i].data.name, save[1], crush])
	_tell("The scree", lines)


func _ledge() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The pass", ["The ledge is behind you."] as Array[String])
		return
	var dc := JourneyCards.dc("narrow_pass")
	_ask("The pass", ["The road shrinks to a shelf hardly wider than the wagon, with a long drop beside it.",
		"Go the long way round: you're Stuck for eight hours.",
		"Take the ledge: the wagon's Mobility test, d20 + %d against %d%s. If it fails, %d pieces of the load and a horse go over the edge (Mobility -1), and you go round anyway." % [
			j.mobility + j.level_of("guide"), dc, ", with advantage: you have Climbing Gear" if j.climbing else " (Climbing Gear would give advantage)", JourneyCards.LEDGE_CARGO]] as Array[String],
		[["The long way round", func() -> void:
			j.done.append("crossed")
			j.cleared.append("narrow_pass")
			_stuck("The pass", "Eight hours down one valley and up the next.")], ["Take the ledge", _take_ledge], ["Not yet", func() -> void: pass]])


func _take_ledge() -> void:
	var j := Run.journey
	j.done.append("crossed")
	j.cleared.append("narrow_pass")
	var result := j.mobility_test(JourneyCards.dc("narrow_pass"), j.climbing)
	if result[0]:
		_tell("The pass", ["Roped together, a wheel's width from nothing, you inch the wagon along the ledge (%d). Nobody looks down." % result[1]] as Array[String])
		return
	j.mobility -= 1
	_stuck("The pass", "A wheel goes over (%d). You save the wagon, but not the horse, nor %s. Mobility %d. You go the long way after all." % [result[1], _lose_cargo(JourneyCards.LEDGE_CARGO), j.mobility], true)


func _razorhail() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The hail", ["The cloud has moved on. Ice melts on the road."] as Array[String])
		return
	var dc := JourneyCards.dc("razorhail")
	_ask("The hail", ["Bruise-coloured cloud sits over the pass, and what falls out of it cuts.",
		"Wait for it to move on: you're Stuck for eight hours.",
		"Cross: the wagon's Mobility test, d20 + %d against %d. If it fails, each of you takes %dd%d Slash and bleeds, and the Caravan takes Damage 1 (Armor -1)." % [
			j.mobility + j.level_of("guide"), dc, JourneyCards.HAIL_DICE, JourneyCards.HAIL_DIE]] as Array[String],
		[["Wait it out", func() -> void:
			j.done.append("crossed")
			j.cleared.append("razorhail")
			_stuck("The hail", "Eight hours under the wagon, listening to it shred the canvas.")], ["Cross", _cross_hail], ["Not yet", func() -> void: pass]])


func _cross_hail() -> void:
	var j := Run.journey
	j.done.append("crossed")
	j.cleared.append("razorhail")
	var result := j.mobility_test(JourneyCards.dc("razorhail"))
	if result[0]:
		_tell("The hail", ["The horses run with their heads down, and you're under the edge of the cloud and out (%d)." % result[1]] as Array[String])
		return
	j.armor -= 1
	var lines: Array[String] = ["It catches you in the open (%d). Armor %d." % [result[1], j.armor]]
	for i in _heroes_on_road():
		var cut := j.roll_dice("Slash: %s" % Run.party[i].data.name, JourneyCards.HAIL_DIE, JourneyCards.HAIL_DICE)
		_road_harm(i, cut, "Slash")
		_level.heroes[i].add_effect("bleed", JourneyCards.HAIL_BLEED)
		lines.append("%s takes %d Slash, and bleeds." % [Run.party[i].data.name, cut])
	_tell("The hail", lines)


func _ogre() -> void:
	var j := Run.journey
	var what := "troll" if j.done.has("troll") else "ogre"
	if j.done.has("crossed"):
		_tell("The %s" % what, ["The %s won't eat any more goats." % what if j.settled.has("ogre_raiders") else "Its fire is behind you."] as Array[String])
		return
	var lines: Array[String] = []
	if not j.done.has("hailed"):
		j.done.append("hailed")
		if j.profile >= JourneyCards.TROLL_AT:
			j.done.append("troll")  # the road is loud: something worse came to see
			what = "troll"
		var total := j.disposition(6)
		var mood := Journey.disposition_name(total)
		if mood == "friendly":
			j.done.append("crossed")
			j.cleared.append("ogre_raiders")
			_tell("The %s" % what, ["It's full of goat, and only watches the wagon go by (%d, friendly)." % total] as Array[String])
			return
		if mood == "wary":
			j.done.append("bribe")
		lines.append("It looks up from its fire (%d, %s)." % [total, mood])
	var dc := JourneyCards.dc("ogre_raiders")
	lines.append("A%s %s, squatting by the road, and goat bones all round it.%s" % ["" if what == "troll" else "n", what,
		" Your caravan is loud on the road: it's a troll that came to look." if what == "troll" else ""])
	var entries: Array = []
	if j.done.has("bribe"):
		lines.append("It sniffs at the wagon. %d Camp Supplies and it would go back to its fire. You have %d." % [JourneyCards.OGRE_BRIBE, j.supplies])
		if j.supplies >= JourneyCards.OGRE_BRIBE:
			entries.append(["Throw it %d Camp Supplies" % JourneyCards.OGRE_BRIBE, func() -> void:
				j.supplies -= JourneyCards.OGRE_BRIBE
				j.done.append("crossed")
				j.cleared.append("ogre_raiders")
				_tell("The %s" % what, ["It catches the sacks, tears one open with its teeth and lumbers off with the rest."] as Array[String])])
	lines.append("Fight: it clubs anyone close and hurls rocks at anyone who isn't.")
	lines.append("Defend: d20 + Armor %d against %d. If it fails, it makes off with %d Camp Supplies." % [j.armor, dc, JourneyCards.OGRE_BRIBE])
	lines.append("Run: the wagon's Mobility test, d20 + %d against %d: Profile +1. If it fails, it's on you at the wagon." % [j.mobility + j.level_of("guide"), dc])
	entries.append_array([["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The %s" % what)],
		["Not yet", func() -> void: pass]])
	_ask("The %s" % what, lines, entries)


## A Luxury among the Treasure: on the wagon, or in someone's pack. [where, the piece], or [].
func _a_luxury() -> Array:
	for piece: Dictionary in Run.wagon:
		if String(piece.get("type", "")) == "Luxuries":
			return [null, piece]
	for hero: Fighter in _level.heroes:
		if hero.pack == null:
			continue
		for piece: Dictionary in hero.pack.treasure():
			if String(piece.get("type", "")) == "Luxuries":
				return [hero, piece]
	return []


func _giants_toll() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The giant", ["The giant is dead." if j.settled.has("giants_toll") else "The giant waves you on from its boulder."] as Array[String])
		return
	if j.done.has("angered"):
		_giant_throws()
		return
	var lines: Array[String] = ["A giant sits on the boulder across the pass. It owns this road, it says, and a toll is a toll: %d coin, or a Luxury. You have %d coin." % [
		JourneyCards.GIANT_TOLL, Run.coins], "Or talk it round, and see what mood it's in. Angry, it throws rocks."]
	var entries: Array = []
	if Run.coins >= JourneyCards.GIANT_TOLL:
		entries.append(["Pay %d coin" % JourneyCards.GIANT_TOLL, func() -> void:
			_pay(JourneyCards.GIANT_TOLL)
			j.done.append("crossed")
			j.cleared.append("giants_toll")
			_tell("The giant", ["It bites a coin, nods, and shifts its boulder a yard so the wagon fits past."] as Array[String])])
	var luxury := _a_luxury()
	if not luxury.is_empty():
		entries.append(["Give it %s" % String(luxury[1].get("name", "a Luxury")), _giant_luxury.bind(luxury)])
	entries.append(["Talk to it", _talk_to_giant])
	entries.append(["Not yet", func() -> void: pass])
	_ask("The giant", lines, entries)


func _giant_luxury(luxury: Array) -> void:
	var j := Run.journey
	if luxury[0] == null:
		Run.wagon.erase(luxury[1])
	else:
		(luxury[0] as Fighter).pack.remove(luxury[1])
	j.done.append("crossed")
	j.cleared.append("giants_toll")
	_tell("The giant", ["It turns %s over in fingers like logs, delighted, and lets you by." % String(luxury[1].get("name", "the gift"))] as Array[String])


func _talk_to_giant() -> void:
	var j := Run.journey
	var total := j.disposition(JourneyCards.GIANT_DIE)
	var mood := Journey.disposition_name(total)
	if mood != "hostile":
		j.done.append("crossed")
		j.cleared.append("giants_toll")
		_tell("The giant", ["It likes the sound of you (%d, %s), or it's bored. \"Go on, then. Small things.\"" % [total, mood]] as Array[String])
		return
	j.done.append("angered")
	_giant_throws("It doesn't like the sound of you at all (%d, hostile). It reaches for a rock." % total)


func _giant_throws(first := "") -> void:
	var j := Run.journey
	var dc := JourneyCards.dc("giants_toll")
	var lines: Array[String] = []
	if first != "":
		lines.append(first)
	lines.append("Fight: it hurls rocks at anyone far off and swings its club at anyone close.")
	lines.append("Defend: d20 + Armor %d against %d. If it fails, the wagon takes Damage %d (Armor -%d)." % [j.armor, dc, JourneyCards.GIANT_DAMAGE, JourneyCards.GIANT_DAMAGE])
	_ask("The giant", lines, [["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Not yet", func() -> void: pass]])


func _wyvern() -> void:
	var j := Run.journey
	if j.done.has("crossed"):
		_tell("The wyvern", ["The nest is empty." if j.settled.has("wyvern_ledge") else "The cliff is behind you."] as Array[String])
		return
	var dc := JourneyCards.dc("wyvern_ledge")
	var lines: Array[String] = ["A wyvern's nest on the ledge above, and the bones of its meals on the rocks below."]
	var entries: Array = []
	if j.now == Journey.Hour.TWILIGHT and not j.done.has("stalked"):
		lines.append("It's out hunting at this hour. One of you can lead the wagon past quietly: DEX (Stealth) against DC %d. Fail, and it's back." % dc)
		entries.append_array(_heroes_who_can("DEX (Stealth)", "leads the wagon past", _slip_past_wyvern, JourneyCards.dc("wyvern_ledge")))
	lines.append("Fight: it circles out of reach and dives with its sting. Hit it while it's down; hurt it badly in one landing and a wing breaks.")
	lines.append("Defend: d20 + Armor %d against %d. If it fails, it carries off one of the crew." % [j.armor, dc])
	lines.append("Run: the wagon's Mobility test, d20 + %d against %d: Profile +1. If it fails, it's on you at the wagon." % [j.mobility + j.level_of("guide"), dc])
	entries.append_array([["Fight", _fight_threat.bind(false)], ["Defend the wagon", _defend_wagon], ["Run for it", _run_threat.bind("The wyvern")],
		["Not yet", func() -> void: pass]])
	_ask("The wyvern", lines, entries)


func _slip_past_wyvern(who: int) -> void:
	var j := Run.journey
	j.done.append("stalked")
	var result := await j.hero_test(who, "DEX (Stealth)", JourneyCards.dc("wyvern_ledge"))
	var name: String = Run.party[who].data.name
	if result[0]:
		j.done.append("crossed")
		j.cleared.append("wyvern_ledge")
		_tell("The wyvern", ["%s walks the horses under the empty nest with a hand on each nose (%d). Far off, something screams at the sky." % [name, result[1]]] as Array[String])
		return
	_fight_threat(false)
	Events.say("A stone clatters down the cliff (%d). Wings, coming back." % result[1], Color("c2452d"))


func _aerie() -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	if j.done.has("aerie") or level.pegasus == null:
		_tell("The aerie", ["The herd has gone higher, out of reach."] as Array[String])
		return
	var entries: Array = _heroes_who_can("WIS (Ancient Customs)", "climbs up to them", _win_pegasus, JourneyCards.dc("pegasus_aerie"), true)
	entries.append(["Leave them be", func() -> void: pass])
	_ask("The aerie", ["A wild herd of pegasi nests on the crag. One of you can climb up and try to win one over: WIS (Ancient Customs), at disadvantage, against DC %d." % JourneyCards.dc("pegasus_aerie"),
		"It takes eight hours whatever happens (Stuck). Won over, it's that hero's mount from now on, in place of any horse. Fail, and it kicks: %dd%d Crush." % [JourneyCards.KICK_DICE, JourneyCards.KICK_DIE]] as Array[String], entries)


func _win_pegasus(who: int) -> void:
	var j := Run.journey
	var level := _level as JourneyLevel
	j.done.append("aerie")
	var result := await j.hero_test(who, "WIS (Ancient Customs)", JourneyCards.dc("pegasus_aerie"), false, true)
	var name: String = Run.party[who].data.name
	if not result[0]:
		var kick := j.roll_dice("Kick: %s" % name, JourneyCards.KICK_DIE, JourneyCards.KICK_DICE)
		_road_harm(who, kick, "Crush")
		level.pegasus_leaves()
		_stuck("The aerie", "%s gets close (%d), too close: a hind hoof, %d Crush, and the whole herd lifts off the crag at once." % [name, result[1], kick])
		return
	var sheet: Dictionary = Run.party[who].data.get("sheet", {})
	var old := String(sheet.get("mount", {}).get("name", ""))
	var winged := Mounts.name_for(name + str(Run.day()), [old], true)
	sheet["mount"] = {"kind": "pegasus", "name": winged}
	Run.party[who].erase("horse_hp")
	level.pegasus_leaves()
	_stuck("The aerie", "%s sits on the crag all day, still as stone (%d). At dusk one of them, a mare %s names %s, folds her wings and lets herself be touched. She's %s's to ride from the next stretch of road%s." % [
		name, result[1], name, winged, name, ", and %s is let go" % old if old != "" else ""])


# --- Town ---

const TORCH_BUNDLE := 5
const SHOP := {"torches": 10, "lantern": 10, "oil": 10, "supplies": 10, "crew": 10, "scour": 5, "climbing": JourneyCards.CLIMBING_GEAR, "silvering": 30}

## The town's hidden rolls: a Journey for its dice and hero tests, nothing more.
var _dice := Journey.new()
## The terms on the steward's table, and how many more you've talked him into choosing.
var _offer: Array[String] = []
var _picks := 0
var _haggled := false
var _favoured := false   ## a favour called in for one more term
var _haggle_note := ""
var _asked_around := false


func _start_in_town() -> void:
	if not Run.contract in Run.visited:
		Run.visited.append(Run.contract)  # a circle Leyline Passage can find again
	_dice = Journey.new()
	_dice.rng.seed = hash([Run.seed_value, "town"]) if Run.settled.is_empty() else hash([Run.seed_value, "town", Run.contract])
	_offer.assign(["supplies"])  # the client's opening term
	_picks = 0
	_haggled = false
	_favoured = false
	_haggle_note = ""
	_asked_around = false
	_den_streak = 0
	_den_caught = 0
	_den_shut_day = -1
	_audiences.clear()
	Run.backed.clear()
	if Run.trusted_client():
		_picks = 1  # a Trusted Faction's contracts open with two terms
	for word: Array in Run.word_travels():
		Events.say.call_deferred("Word of the Voidkissed got here first: %s is an Associate of %s" % [word[0], Factions.display_name(word[1])], Color("d8b65a"))
	if not FileAccess.file_exists(SEEN_TOWN) and not Net.is_guest():
		for hint in FIRST_TOWN:
			Events.say.call_deferred(hint, Color("e8dcc0"))
		var seen := FileAccess.open(SEEN_TOWN, FileAccess.WRITE)
		if seen:
			seen.store_string("1")
	enter_town()
	if _to_board:
		_to_board = false
		_board.call_deferred()


func enter_town() -> void:
	_board_tidy()
	_clear()
	_mouse(true)
	var level := TownLevel.open_town(Run.CONTRACTS[Run.contract].town)
	level.landmark_requested.connect(_on_town_place)
	level.party_lost.connect(_on_party_lost)
	level.rout_requested.connect(_on_rout)
	_play(level)
	for line: String in Run.collect_commissions():
		Events.say.call_deferred(line, Color("d8b65a"))
	for line: String in Run.crew.arrive_in_town():
		Events.say.call_deferred(line, Color("e0913a"))
	for line: String in Run.sworn_welcome() + Run.legacy_news():
		Events.say.call_deferred(line, Color("d8b65a"))
	if Run.limelight_due > 0:
		_homecoming.call_deferred()
	if Run.banned():
		Events.say.call_deferred("Doors shut as you come near. %s won't deal with you, ever again." % _job("town"), Lexicon.COLOR.watch)
	elif Run.wanted() > 0:
		Events.say.call_deferred("The watch knows your faces: you're wanted here, for %d coin." % Run.wanted(), Lexicon.COLOR.watch)


## Back with proof: the town talks about you. Each hero's Limelight, rolled in the tray.
func _homecoming() -> void:
	var base := Run.limelight_due
	Run.limelight_due = 0
	Run.crew.moved("limelight")
	var lines: Array[String] = ["Word of %s gets round %s before you've unloaded the wagon." % [_job("place"), _job("town")]]
	for i in Run.party.size():
		if Run.party[i].alive and not Run.party[i].lost and Run.party[i].data.has("sheet"):
			var fame := _dice.limelight_roll(i, base)
			Run.set_limelight(i, Run.limelight_of(i) + fame)
			lines.append("%s: Limelight %d." % [Run.party[i].data.name, Run.limelight_of(i)])
	lines.append("When you leave town, every 2 Limelight becomes 1 Influence here, and the rest fades by %d." % Towns.drain(_job("town")))
	_tell("Home", lines)


## The party's name in town, for the counters that care.
func _standing_line() -> String:
	var at := _job("town")
	var inf := Run.influence()
	var who := Run.best_known()
	var line := "Your name in %s: Influence %d of %d (%s)" % [at, inf, Towns.limit(at), Towns.standing_name(inf)]
	if inf != 0 and who >= 0:
		line += ", %s's" % Run.party[who].data.name
	if inf != 0:
		line += ". Prices here are %d%% %s" % [absi(roundi(Towns.PRICE_STEP * inf * 100)), "lower" if inf > 0 else "higher"]
	return line + "."


# --- Dice, theft and the law ---

## Bones in the back room: the streak the house has seen, how often you've been caught this run,
## and the day they barred the door.
var _den_streak := 0
var _den_caught := 0
var _den_shut_day := -1


## Banned for good, wanted with the fine unpaid, or the watch in the street: no counter will deal.
func _counters_open() -> bool:
	var level := _level as TownLevel
	if Run.banned():
		_tell(_job("town"), ["Doors shut as you come near. Nobody in %s will deal with you, ever again." % _job("town")] as Array[String])
		return false
	if level and level.watch_out():
		Events.say("Not with the watch in the street", Lexicon.COLOR.watch)
		return false
	if Run.wanted() > 0:
		_the_watch("The keeper takes one look at you and whistles for the watch. You're wanted in %s." % _job("town"), Run.wanted())
		return false
	return true


func _den(note := "") -> void:
	if _den_shut_day == Run.day():
		_tell("The back room", ["The door's barred to you tonight."] as Array[String])
		return
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Bones: you and the house each roll two dice. Higher wins; the house takes ties. You have %d coin." % Run.coins)
	if _den_streak > 0:
		lines.append("You've won %d in a row. The house is watching your hands." % _den_streak)
	var cheat := _dice.best_for(Towns.CHEAT_SKILL)
	var dc := Towns.CHEAT_DC + Towns.CHEAT_WATCHED * _den_streak
	var entries: Array = []
	for stake: int in Towns.stakes(_job("town")):
		if Run.coins >= stake:
			entries.append(["Bet %d" % stake, _bones.bind(stake, false)])
			entries.append(["   Bet %d, and %s helps a die along (%s vs %d)" % [stake, Run.party[cheat].data.name, Towns.CHEAT_SKILL, dc], _bones.bind(stake, true)])
	if entries.is_empty():
		lines.append("You can't cover the smallest stake.")
	var thief := _thief()
	if thief >= 0 and not Run.finds.is_empty():
		entries.append(["%s talks to the fence: Treasure at Base Price, and no questions" % Run.party[thief].data.name, _fence.bind("")])
	entries.append(["Leave", func() -> void: pass])
	_ask("The back room", lines, entries)


## A living Thief in the party, or -1.
func _thief() -> int:
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.get("sheet", {}).get("calling", "") == "Thief":
			return i
	return -1


## The Thief's Fence: Base Price for any Treasure, whoever has a claim on it.
func _fence(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("A woman at the corner table weighs each piece in her palm. Base Price, and she never asks where it came from. You have %d coin." % Run.coins)
	var entries: Array = []
	for find: Dictionary in Run.finds:
		var price := Treasure.base_price(find.quality)
		entries.append(["Sell %s (%s %s) for %d" % [find.name, find.quality, find.type, price], func() -> void:
			Run.remove_find(find)
			Run.coins += price
			Sfx.play("coin")
			_fence.call_deferred("Sold: %s, for %d." % [find.name, price])])
	if Run.finds.is_empty():
		lines.append("You have no Treasure left to sell.")
	entries.append(["Back", _den.bind("")])
	_ask("The fence", lines, entries, _den.bind(""))


func _bones(stake: int, cheat: bool) -> void:
	var loaded := false
	if cheat:
		var who := _dice.best_for(Towns.CHEAT_SKILL)
		var roll := await _dice.hero_test(who, Towns.CHEAT_SKILL, Towns.CHEAT_DC + Towns.CHEAT_WATCHED * _den_streak, Heritage.trait_in(Run.party[who].data, "Light Fingers"))
		if not roll[0]:
			Run.coins -= stake
			_den_streak = 0
			_den_caught += 1
			var name: String = Run.party[who].data.name
			if _den_caught >= 2:
				_crime("%s is caught turning a die again, and this time they send for the watch." % name, stake)
				return
			Run.shame(Towns.THROWN_OUT)
			_den_shut_day = Run.day()
			_tell("Thrown out", ["%s is caught turning a die. They keep your stake and throw you into the alley." % name,
				"Word gets round: each of you loses %d Influence here. Get caught again and they'll call the watch." % Towns.THROWN_OUT] as Array[String])
			return
		loaded = true
	var game := _dice.bones(loaded)
	if game.won:
		Run.coins += stake
		_den_streak += 1
	else:
		Run.coins -= stake
		_den_streak = 0
	Sfx.play("coin")
	_den.call_deferred("You roll %d to the house's %d: %s %d." % [game.you, game.house, "you win" if game.won else "you lose", stake])


## A try at taking something. take: does it, and says what happened. back: the screen to go back to,
## given a note. Caught, it's a crime worth `worth`.
func _steal(what: String, worth: int, take: Callable, back: Callable) -> void:
	var who := _dice.best_for(Towns.THEFT_SKILL)
	var roll := await _dice.hero_test(who, Towns.THEFT_SKILL, Towns.theft_dc(_job("town")))
	if roll[0]:
		back.call_deferred(take.call())
		return
	_crime("%s is caught taking %s." % [Run.party[who].data.name, what], worth)


func _steal_line() -> String:
	return "%s, %s vs %d" % [Run.party[_dice.best_for(Towns.THEFT_SKILL)].data.name, Towns.THEFT_SKILL, Towns.theft_dc(_job("town"))]


func _steal_arms(who: int) -> void:
	var sheet := CharacterSheet.from_dict(Run.party[who].data.sheet)
	var entries: Array = []
	for piece: Dictionary in Catalog.for_sale([sheet.job], Catalog.SOLD_UP_TO if _advanced_here() else 1):
		var name: String = piece.name
		var worth := int(piece.entry.price)
		entries.append(["Pocket the %s (worth %d)" % [name, worth], _steal.bind("the " + name, worth, func() -> String:
			if not Run.give(Items.gear(name), who):
				return "%s gets it under a coat, but there's no room in the pack. It goes back on the shelf." % Run.party[who].data.name
			return "The %s goes into %s's pack, unpaid for." % [name, Run.party[who].data.name],
			func(n: String) -> void: _arms(who, n))])
	entries.append(["Back", _arms.bind(who, "")])
	_ask("While the keeper's busy", ["Pick something and hope nobody's looking (%s)." % _steal_line()] as Array[String], entries)


## Caught. The watch comes; until it's settled, you're wanted here.
func _crime(line: String, worth: int) -> void:
	var fine := Towns.fine(_job("town"), worth)
	Run.set_wanted(maxi(fine, Run.wanted()))
	_the_watch(line, Run.wanted())


## The watch, at the counter or wherever they caught you: pay, serve, call in a favour, or fight.
func _the_watch(line: String, fine: int) -> void:
	var lines: Array[String] = [line, "The watch wants %d coin. You have %d.%s" % [fine, Run.coins,
		" This is a town that can be squared: the fine is half what it would be elsewhere." if Towns.shady(_job("town")) else ""]]
	var entries: Array = []
	if Run.coins >= fine:
		entries.append(["Pay the fine (%d coin)" % fine, func() -> void:
			Run.coins -= fine
			Run.set_wanted(0)
			Sfx.play("coin")
			_tell.call_deferred("The watch", ["You pay. The sergeant writes it down and lets you go."] as Array[String])])
	entries.append(["A night in the cells (a day lost, %d Influence each)" % Towns.CELLS_INFLUENCE, func() -> void:
		_cells("You spend the night in the cells. They let you out at dawn, a day later.")])
	if Run.influence() >= Towns.CLEARED_BY:
		entries.append(["Call in a favour: it goes away (%d Influence)" % Towns.CLEARED_BY, func() -> void:
			Run.spend_influence(Towns.CLEARED_BY)
			Run.set_wanted(0)
			_tell.call_deferred("The watch", ["A word in the right ear, and the sergeant remembers he has somewhere else to be."] as Array[String])])
	entries.append(["Resist (%d Influence each, and you're wanted until it's paid)" % Towns.RESISTED, func() -> void:
		Run.shame(Towns.RESISTED)
		var level := _level as TownLevel
		if level:
			level.call_the_watch()])
	_ask("The watch", lines, entries, _the_watch.bind(line, fine))


func _cells(line: String) -> void:
	Run.watch += Run.WATCHES_A_DAY
	Run.town_days(1)
	Run.shame(Towns.CELLS_INFLUENCE)
	Run.set_wanted(0)
	_tell.call_deferred("The cells", [line, "Each of you loses %d Influence here." % Towns.CELLS_INFLUENCE] as Array[String])


## Beaten down by the watch: the fine comes out of your purse, and a night in the cells besides.
func _jailed() -> void:
	var fine := Run.wanted()
	var taken := mini(fine, Run.coins)
	Run.coins -= taken
	for member in Run.party:
		if member.alive and not member.lost:
			member.hp = maxf(float(member.hp), float(member.data.hp) * 0.5)
	enter_town()
	_cells("You wake in the cells, bruised. The watch took %d coin for the fine%s." % [taken, "" if taken >= fine else ", all you had"])


## A watchman killed. Nobody here will deal with you again.
func _blood_on_the_street() -> void:
	if Run.banned():
		return
	Run.ban()
	Events.say("A watchman is dead. %s will never deal with you again." % _job("town"), Color("c2452d"))


func _cost(base: int) -> int:
	return Towns.price(base, Run.influence())


func _on_town_place(what: String, _hero: Fighter) -> void:
	match what:
		"jailed":
			_jailed()
			return
		"killed_watch":
			_blood_on_the_street()
			return
		"estate_haunt", "estate_ruin":
			_estate_delve(what)
			return
		"estate_raid_won", "estate_raid_lost":
			var said := Run.raid_over(what == "estate_raid_won")
			if what == "estate_raid_lost":
				enter_estate.call_deferred()  # the heroes come to, bruised, on their own land
			_tell.call_deferred("The Raid", [said] as Array[String])
			return
		"bout_won", "bout_lost":
			if _at_home():
				_duel_over(_hero, what == "bout_won")
			else:
				_bout_over(_hero, what == "bout_won")
			return
	if _bouts_on():
		Events.say("The bouts aren't over yet", Color("d8b65a"))
		return
	if what != "leave" and not what.begins_with("estate") and not _at_home() and not _counters_open():
		return
	match what:
		"estate":
			_estate_gate()
		"estate_hall":
			_estate_hall()
		"estate_terms":
			_terms()
		"estate_leave":
			enter_town()
		"estate_vault":
			_vault()
		"estate_granary":
			_granary()
		"estate_herbs":
			_herbs()
		"estate_lab":
			_lab()
		"estate_table":
			_enchanting_table()
		"den":
			_den()
		"steward":
			_board_tidy()
			if not Run.board_job.is_empty():
				_tell(Run.CONTRACTS[Run.contract].client_name, ["\"You've work from the board, I hear. Come and see me when that's done.\"",
					"That job is %s's: report to %s at the board." % [Run.job_info().client_name, Run.job_info().him]] as Array[String])
			else:
				_steward()
		"board":
			_board()
		"outfitter":
			_outfitter()
		"healer":
			_healer()
		"market":
			_trade(Factions.MARKET)
		"tavern":
			_tavern()
		"workshops":
			_workshops()
		"moneychanger":
			_moneychanger()
		"wagons":
			_wagon_yard()
		"wainwright":
			_wainwright()
		"train":
			_train()
		"terms":
			_terms()
		"library":
			_library()
		"noble":
			_noble()
		"arena":
			_arena()
		"undercity":
			_undercity()
		"leave":
			_leave_town()
		_:
			if what.begins_with("hall:"):
				if Run.influence() <= Towns.SHUNNED:
					_tell(Factions.display_name(what.trim_prefix("hall:")), ["The door stays shut. Your name in %s is mud." % _job("town")] as Array[String])
					return
				_trade(what.trim_prefix("hall:"))


func _client() -> String:
	return Run.job_info().client_name


## The contract's own words for something: see Run.CONTRACTS.
func _job(key: String) -> String:
	return Run.job_info()[key]


func _cap(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


func _cut_line(owed: int) -> String:
	return "%s takes half the Treasure from %s, at Base Price: at least %d. You choose which pieces go." % [_cap(_job("he")), _job("place"), owed]


func _steward() -> void:
	if Run.debt(Run.contract) > 0:
		_debt_talk()
		return
	match Run.job:
		"":
			_negotiate()
		"taken":
			var entries: Array = []
			_town_backs(entries, _steward)
			entries.append(["Go on", func() -> void: pass])
			_ask(_client(), ["\"%s is %s. Come back when it's done.\"" % [_cap(_job("place")), _job("way")], _deadline_line(),
				"Your terms: %s." % ", ".join(Run.terms.map(func(t: String) -> String: return Run.TERMS[t].get_slice(":", 0))), _standing_line()] as Array[String], entries)
		"banished":
			if Run.late():
				_too_late("\"Quiet now, is it? It's %s. You were paid to be done by the end of day %d.\" There's no pay." % [Calendar.long_date(Run.day()), Run.deadline])
				return
			var pay := Run.pay_owed()
			var lent := Run.rescue_owed  # a wagon lent on the road, after a signal fire
			var repair := mini(mini(Run.REPAIR_PER * Run.wagon_damage, Run.LOST_CART) + lent, pay)
			Run.wagon_damage = 0
			Run.rescue_owed = 0
			pay -= repair
			Run.coins += pay
			var lines: Array[String] = [_job("done_line"), "%s counts out %d%s." % [_client(), pay,
				", the rest of it after the Advance" if "advance" in Run.terms else ""]]
			if Run.wagon_rolls() and repair == 0:
				lines.append("Your own wagon stays with you.")
			else:
				lines.append("The wagon goes back to %s.%s" % [_client(), " Mending it comes out of the pay: %d." % repair if repair > 0 else ""])
			lines.append_array(_client_standing(2 if "standing" in Run.terms else 1))
			lines.append_array(Run.board_rewards())
			lines.append_array(_miners_brought_up())
			if lent > 0:
				lines.append("So does what the carter who answered your signal fire is owed: %d of that." % lent)
			lines.append_array(_contract_legacy())
			if Run.cut_owed() > 0:
				_town_cut(lines, [])
				return
			Run.job = "done"
			_tell(_job("done"), lines)
		"unfinished":
			if Run.late():
				_too_late("\"Not done, then, and the time's up.\" %s doesn't look at you. There's no pay." % _cap(_job("he")))
				return
			Run.job = "taken"
			var lines: Array[String] = ["\"Not done, then.\" %s looks at the calendar on the wall." % _cap(_job("he")), _deadline_line(),
				"The wagon's yours again when you're ready."]
			lines.append_array(_miners_brought_up())
			_tell(_client(), lines)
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
	Run.shame(Towns.FAILED_JOB)
	var lines: Array[String] = [first, "Word gets round that you let %s down. Each of you loses %d Influence here." % [_client(), Towns.FAILED_JOB]]
	lines.append_array(_client_standing(-1))
	if back > 0:
		lines.append("%s wants the Advance back. You hand over %d." % [_cap(_job("he")), back])
	_debt_lines(lines)
	_tell(_client(), lines)


## What an unpaid Advance means.
func _debt_lines(lines: Array[String]) -> void:
	var owed := Run.debt(Run.contract)
	if owed > 0:
		lines.append("You can't pay all of the Advance: you owe %d more. Until it's paid, your name in %s is worth nothing%s, and collectors will find you on the road." % [
			owed, _job("town"), ", %s won't deal with you anywhere" % Run.buyer_name(Run.job_info().client) if Run.job_info().client else ""])


## A debt to this client: pay it, all or some.
func _debt_talk(note := "") -> void:
	var owed := Run.debt(Run.contract)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("\"You owe me %d.\" %s won't talk about anything else. You have %d coin." % [owed, _client(), Run.coins])
	var entries: Array = []
	if Run.coins >= owed:
		entries.append(["Pay it all (%d coin)" % owed, _pay_debt.bind(owed)])
	elif Run.coins > 0:
		entries.append(["Pay what you can (%d coin)" % Run.coins, _pay_debt.bind(Run.coins)])
	entries.append(["Not now", func() -> void: pass])
	_ask(_client(), lines, entries)


func _pay_debt(amount: int) -> void:
	Run.coins -= amount
	var left := Run.pay_debt(Run.contract, amount)
	Sfx.play("coin")
	if left > 0:
		_debt_talk.call_deferred("%s writes it down. %d still owed." % [_cap(_job("he")), left])
		return
	_tell(_client(), ["\"That's us square.\" The debt is paid, and the collectors are called off."] as Array[String])


## The steward's offer. One of you can try to talk him into more: CHA (Oration).
func _negotiate() -> void:
	var dc := Run.terms_dc()
	var pay: int = Run.job_info().pay
	var lines: Array[String] = ["%s pays %d to %s within %d days, by the end of day %d." % [
		_client(), pay, _job("job_text"), Run.deadline_days(_offer), Run.day() + Run.deadline_days(_offer) - 1],
		"Unless you have Salvage, %s takes half of any Treasure you bring back, at Base Price." % _job("he"),
		"On the table: %s." % "; ".join(_offer.map(func(t: String) -> String: return Run.TERMS[t])), _standing_line()]
	if _haggle_note:
		lines.push_front(_haggle_note)
	var entries: Array = []
	var left: Array = Run.terms_open().filter(func(t: String) -> bool: return not t in _offer)
	if _picks > 0 and not left.is_empty():
		lines.append("Choose %d more term%s." % [_picks, "" if _picks == 1 else "s"])
		for term: String in left:
			entries.append([Run.TERMS[term], func() -> void:
				_offer.append(term)
				_picks -= 1
				_negotiate.call_deferred()])
	else:
		entries.append(["Take the job", _take_job])
		_town_backs(entries, _negotiate)
		if not _favoured and not left.is_empty() and Run.influence() >= Towns.EXTRA_TERM:
			entries.append(["Call in a favour: one more term in your favour (%d Influence)" % Towns.EXTRA_TERM, func() -> void:
				if Run.spend_influence(Towns.EXTRA_TERM):
					_favoured = true
					_picks += 1
				_negotiate.call_deferred()])
		if not _haggled:
			lines.append("One of you can haggle: CHA (Oration) against DC %d. Every 5 over wins another term; failing by 5 ends the talk." % dc)
			for i in Run.party.size():
				if Run.party[i].alive:
					entries.append(["%s haggles (%s)" % [Run.party[i].data.name, _dice.odds(i, "CHA (Oration)", dc, _negotiator(i))], _haggle.bind(i),
						_dice.odds_detail(i, "CHA (Oration)", dc, _negotiator(i), false, 0, "a born negotiator")])
	entries.append(["Not yet", _not_yet])
	_ask(_client(), lines, entries)


## Walking away from the talk: a board job not shaken on goes back up, and the town's own job is as it was.
func _not_yet() -> void:
	if not Run.board_job.is_empty() and Run.job == "":
		Run.drop_board()
		_fresh_offer(["supplies"])


## A new talk: the client's opening term, and none chosen yet.
func _fresh_offer(opening: Array) -> void:
	_offer.assign(opening)
	_picks = 1 if Run.trusted_client() else 0
	_haggled = false
	_favoured = false
	_haggle_note = ""


# --- The contract board ---

## The board in the square: Banish jobs posted by the town's Factions, the town and its Great House.
## Rank dice by the party's level; one job at a time, and the town's own waits while it's in hand.
func _board() -> void:
	_board_tidy()
	if not Run.board_job.is_empty():
		_steward()  # the board's client is the one to report to
		return
	var lines: Array[String] = ["Notices pinned three deep. Most are old; these are fresh."]
	var shut := Run.board_shut()
	if shut:
		lines.append(shut)
	var entries: Array = []
	var up: Array = Run.board_here()
	for i in up.size():
		var job: Dictionary = up[i]
		var beyond := Board.beyond(job, Run.party_level())
		lines.append("%s: %s %s" % [Board.difficulty(int(job.die)), job.intro[0], job.intro[1]])
		if shut == "":
			entries.append([Board.label(job) + (" (beyond you)" if beyond else ""), _take_board.bind(i), "%s%s. %s. %s %d days to do it. The client opens with %s." % [
				"Beyond you: %s work wants heroes of level %d. " % [Board.difficulty(int(job.die)).to_lower(), Board.level_for(int(job.die))] if beyond else "",
				_cap(String(job.job_text)), Board.tension_line(int(job.die)), job.intro[2], job.days, Run.TERMS[job.opening].get_slice(":", 0)]])
	if shut == "":
		lines.append("New work goes up with every job done, and each Term in town. The harder the job, the deeper it goes and the better it pays.")
		lines.append(Board.TENSION_TEXT)
	entries.append(["Go on", func() -> void: pass])
	_ask("The contract board", lines, entries)


## A board job paid or failed comes down; one talked over but never shaken on goes back up.
func _board_tidy() -> void:
	if Run.board_job.is_empty():
		return
	if Run.job == "":
		Run.drop_board()
		_fresh_offer(["supplies"])
	elif Run.settle_board():
		_fresh_offer(["supplies"])


func _take_board(index: int) -> void:
	Run.take_board(index)
	_fresh_offer([Run.board_job.opening])
	_negotiate.call_deferred()


## Diplomat and Polished Finish: advantage when they haggle.
func _negotiator(who: int) -> bool:
	return Heritage.trait_in(Run.party[who].data, "Diplomat") or Heritage.trait_in(Run.party[who].data, "Polished Finish")


func _haggle(who: int) -> void:
	_haggled = true
	var dc := Run.terms_dc()
	var roll := await _dice.hero_test(who, "CHA (Oration)", dc, _negotiator(who))
	var won := Run.terms_won(roll[1], dc)
	var name: String = Run.party[who].data.name
	_picks = maxi(won, 0)
	if won > 0:
		_haggle_note = "%s talks %s round (%d): %d more term%s." % [name, _job("him"), roll[1], won, "" if won == 1 else "s"]
	elif won == 0:
		_haggle_note = "%s gets nowhere (%d), but %s's still listening." % [name, roll[1], _job("he")]
	else:
		_haggle_note = "%s only annoys %s (%d). %s offers nothing more." % [name, _job("him"), roll[1], _cap(_job("he"))]
	_negotiate.call_deferred()


func _take_job() -> void:
	Run.take_job(_offer)
	var lines: Array[String] = ["You shake on it. \"%s is %s.\"" % [_cap(_job("place")), _job("way")]]
	if "advance" in Run.terms:
		lines.append("%s counts out %d now. If the time runs out, %s'll want it back." % [_cap(_job("he")), Run.advance(), _job("he")])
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
	lines.append(_cut_line(owed))
	var entries: Array = []
	if given >= owed:
		entries.append(["Hand them over (%d of %d)" % [given, owed], func() -> void:
			for i: int in chosen:
				Run.remove_find(all[i])
			Run.job = "done"
			_tell.call_deferred(_client(), ["%s takes Treasure worth %d. The rest is yours to sell." % [_cap(_job("he")), given]] as Array[String])])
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
	if Run.blacklisted(buyer):
		_tell(Run.buyer_name(buyer), ["Nobody at the hall will look at you. You owe %s, and word of it has got here first." % Run.buyer_name(buyer)] as Array[String])
		return
	var claimed := Run.job in ["banished", "unfinished"]
	var claim := "Report to %s first: %s has a claim on what came out of %s." % [_client(), _job("he"), _job("place")]
	if claimed and buyer != Factions.MARKET:
		_tell(where, [claim] as Array[String])
		return
	var lines: Array[String] = []
	if note:
		lines.append(note)
	if buyer == Factions.MARKET and claimed:
		lines.append(claim + " Your own gear is yours to sell.")
		var short: Array = [["Sell gear", _sell_gear.bind("")], ["Buy treats for beasts", _treats.bind("")]]
		short.append(["The stable behind the market", _stable.bind("")])
		short.append(["That's all", func() -> void: pass])
		_ask(where, lines, short)
		return
	if buyer == Factions.MARKET:
		lines.append("The stall pays Base Price for anything, and buys gear back.")
		lines.append(_standing_line())
	elif buyer == Factions.FENCE:
		lines.append("The fence pays the Reduced Price for anything, even what every hall in town refuses.")
	elif buyer == Run.CLIENT:
		var client: String = Run.job_info().client
		lines.append("%s pays the Favoured Price for anything%s." % [_cap(_job("he")), " %s will take" % Factions.display_name(client) if client else ""])
	else:
		var f: Dictionary = Factions.DATA[buyer]
		lines.append("They pay double for %s and half for %s, and won't touch %s." % [f.favours, f.reduced, f.rejects])
		lines.append_array(_hall_standing(buyer))
	lines.append("You have %d coin." % Run.coins)
	var entries: Array = []
	if Factions.DATA.has(buyer):
		_hall_favours(buyer, entries)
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
		lines.append("You have no Treasure to sell.")
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind != "material":
				continue
			var price := Treasure.base_price(item.quality)  # useful to everyone: Base Price at any counter
			entries.append(["Sell %s (%s Affinity Material) from %s's pack for %d" % [item.name, item.affinity, Run.party[i].data.name, price], func() -> void:
				Run.remove_find(item)
				Run.coins += price
				Sfx.play("coin")
				_trade.call_deferred(buyer, "Sold: %s, for %d." % [item.name, price])])
	if buyer == Factions.MARKET:
		entries.append(["Sell gear", _sell_gear.bind("")])
		entries.append(["Buy treats for beasts", _treats.bind("")])
		entries.append(["The stable behind the market", _stable.bind("")])
		var purse := _dice.rng.randi_range(2, 6) * 5
		entries.append(["Lift a purse from the stall's till (%s)" % _steal_line(), _steal.bind("a purse from the till", purse, func() -> String:
			Run.coins += purse
			return "%d coin from the till, and nobody the wiser." % purse,
			func(n: String) -> void: _trade(Factions.MARKET, n))])
	entries.append(["That's all", func() -> void: pass])
	_ask(where, lines, entries)


# --- Faction Standing ---

## A Term at home with a debt unpaid. From the second, the client's backers repossess a Holding's worth
## toward it: an unspent Holding, then the wagon's upgrades, then the wagon (Run.repossess).
func _debt_term() -> Array[String]:
	var lines: Array[String] = []
	if Run.debt_total() <= 0:
		Run.debt_terms = 0
		return lines
	Run.debt_terms += 1
	if Run.debt_terms < 2:
		lines.append("Your debt is still unpaid. Another Term like this and they'll come for your Holdings.")
		return lines
	var taken := Run.repossess()
	if taken:
		lines.append("Your creditors' men come with a writ: they take %s, %d toward what you owe." % [taken, Caravan.HOLDING])
	return lines


## Miners the party dug out of the Deep Workings: the client pays for each, and her Faction remembers.
func _miners_brought_up() -> Array[String]:
	var lines: Array[String] = []
	if Run.rescued <= 0:
		return lines
	var pay := Run.rescued * Run.RESCUE_PAY
	Run.coins += pay
	lines.append("\"%s.\" %s pays %d for the miners you brought up." % ["One of the night shift, alive" if Run.rescued == 1 else "%d of the night shift, alive" % Run.rescued,
		_client(), pay])
	lines.append_array(_client_standing(1))
	Run.rescued = 0
	return lines


## The client's Faction, after its job: Standing up for a job done, down for one failed. Lines saying so.
func _client_standing(amount: int) -> Array[String]:
	var lines: Array[String] = []
	var faction: String = Run.job_info().client
	for change: Array in Run.client_standing(amount):
		lines.append("%s is %s of %s now." % [change[0], ("an " if Factions.rank(change[1])[0] in "AEIOU" else "a ") + Factions.rank(change[1]), Factions.display_name(faction)])
	lines.append_array(Run.legacy_news())
	return lines

## Who the hall knows, and what the best of you gets from it.
func _hall_standing(faction: String) -> Array[String]:
	var known: Array[String] = []
	for i in _life_heroes():
		known.append("%s %s" % [Run.party[i].data.name, Factions.rank(Run.standing_of(i, faction))])
	var best := Run.faction_standing(faction)
	var lines: Array[String] = ["Standing: %s." % ", ".join(known)]
	lines.append("Dealing with you, they go by the best of you: %s. %s" % [Factions.rank(best), Factions.GIVES[best]])
	if best < Factions.TOP:
		lines.append("Standing rises with Promotions in its Faction Work (a Term) and with its contracts done; it falls with its contracts failed.")
	return lines


## What the hall's master will do for you: an audience, or an Officer's backing.
func _hall_favours(faction: String, entries: Array) -> void:
	var name := Factions.display_name(faction)
	if Run.faction_standing(faction) >= Factions.OFFICER and not faction in Run.backed:
		entries.append(["%s backs you, as an Officer's due: %d Soldiers and %d Camp Supplies for the road" % [name, Towns.BACKING_SOLDIERS, Towns.BACKING_SUPPLIES],
			func() -> void:
				Run.backed.append(faction)
				_trade.call_deferred(faction, _backing(name))])
	if not faction in _audiences and Run.influence() >= Towns.AUDIENCE:
		entries.append(["Ask for an audience with the hall's master (%d Influence): a Promotion roll, %+d" % [Towns.AUDIENCE, Factions.AUDIENCE_BONUS],
			_audience.bind(faction), "Choose who goes in. The master hears them out as if after a Term of its work, and a good word helps."])


## Factions whose master has heard you this visit.
var _audiences: Array[String] = []


func _audience(faction: String) -> void:
	var entries: Array = []
	for i in _life_heroes():
		var standing := Run.standing_of(i, faction)
		if standing >= Factions.TOP:
			continue
		var dc := Factions.promotion_dc(int(Run.party[i].data.sheet.get("promotions", {}).get(faction, 0)))
		entries.append(["%s (%s; 1d4%+d against %d)" % [Run.party[i].data.name, Factions.rank(standing), _audience_bonus(i, faction), dc], func() -> void:
			if not Run.spend_influence(Towns.AUDIENCE):
				_trade.call_deferred(faction, "Nobody here is owed that much.")
				return
			_audiences.append(faction)
			_trade.call_deferred(faction, "%s's master sees %s. %s" % [Factions.display_name(faction), Run.party[i].data.name,
				_promotion(i, faction, _audience_bonus(i, faction))])])
	entries.append(["Back", _trade.bind(faction, "")])
	_ask("An audience", ["Who goes in to see the master of %s?" % Factions.display_name(faction)] as Array[String], entries)


func _audience_bonus(i: int, faction: String) -> int:
	return Factions.AUDIENCE_BONUS + int(_shares_colour(i, faction))


## The town backs you, for 5 Influence: whoever speaks for it here sends Soldiers and supplies. then: the menu to go back to.
func _town_backs(entries: Array, then: Callable) -> void:
	if Run.influence() < Towns.BACKING:
		return
	entries.append(["Call in a favour: %s backs you (%d Influence): %d Soldiers and %d Camp Supplies" % [_job("town"), Towns.BACKING,
		Towns.BACKING_SOLDIERS, Towns.BACKING_SUPPLIES], func() -> void:
			if not Run.spend_influence(Towns.BACKING):
				return
			var line := _backing(_job("town"))
			Events.say.call_deferred(line, Color("d8b65a"))
			then.call_deferred()])


## Backed, by the town or a Faction: Soldiers and supplies for the road. A line saying so.
func _backing(by: String) -> String:
	Run.crew.soldiers += Towns.BACKING_SOLDIERS
	if Run.journey:
		Run.journey.supplies += Towns.BACKING_SUPPLIES
	else:
		Run.extra_supplies += Towns.BACKING_SUPPLIES
	return "%s backs you: %d Soldiers join the wagon, and %d Camp Supplies are loaded on it." % [_cap(by), Towns.BACKING_SOLDIERS, Towns.BACKING_SUPPLIES]


# --- Beasts ---

## Treats from the stall, one at a time, into a Ranger's pack if there's room, else anyone's.
func _treats(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Treats for beasts. A Ranger can kneel and offer one to a pack that hasn't come to blows (%s); anyone can throw one to keep beasts busy a few seconds. You have %d coin." % [Beasts.SKILL, Run.coins])
	var entries: Array = []
	for treat: String in Beasts.TREAT_TEXT:
		entries.append(["%s, for %s (%d coin)" % [treat, Beasts.TREAT_TEXT[treat], _cost(Beasts.TREAT_PRICE)], _buy_treat.bind(treat)])
	entries.append(["Back", _trade.bind(Factions.MARKET, "")])
	_ask("Treats", lines, entries)


func _buy_treat(treat: String) -> void:
	var cost := _cost(Beasts.TREAT_PRICE)
	if Run.coins < cost:
		_treats.call_deferred("You can't pay for that.")
		return
	var order: Array[int] = []
	for i in Run.party.size():
		if Run.party[i].alive and not Run.party[i].lost:
			if Run.party[i].data.get("job", "") == "Ranger":
				order.push_front(i)
			else:
				order.append(i)
	for i in order:
		if Run.give(Items.gear(treat), i):
			Run.coins -= cost
			Sfx.play("coin")
			_treats.call_deferred("Bought: %s, in %s's pack." % [treat, Run.party[i].data.name])
			return
	_treats.call_deferred("There's no room in anyone's pack.")


## Masters of Hounds in the party, by place.
func _masters() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		if Run.party[i].alive and not Run.party[i].lost and Beasts.is_master(Run.party[i].data):
			out.append(i)
	return out


## The beasts each Master of Hounds has bonded wait here. One walks with them; any can be swapped in.
func _stable(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var entries: Array = []
	for i in _masters():
		var sheet := _sheet_of(i)
		var walking := "%s the %s walks with them" % [sheet.beast.name, _beast_kind(sheet.beast)] if not sheet.beast.is_empty() else "nothing walks with them"
		lines.append("%s: %s. At the stable: %s." % [sheet.name, walking, ", ".join(sheet.kennel.map(func(b: Dictionary) -> String:
			return "%s the %s" % [b.name, _beast_kind(b)])) if not sheet.kennel.is_empty() else "none"])
		for k in sheet.kennel.size():
			var kept: Dictionary = sheet.kennel[k]
			entries.append(["%s takes %s the %s" % [sheet.name, kept.name, _beast_kind(kept)], _swap_beast.bind(i, k)])
	lines.append("Horses for the road, saddled. No horse will go into the Bloom: they wait with the wagon at a dungeon, and here in town. Each eats %d Camp Supplies a camp, unless it can graze (forest, grassland, jungle). You have %d coin." % [Mounts.EATS, Run.coins])
	for i in Run.party.size():
		if not Run.party[i].alive or Run.party[i].lost or not Run.party[i].data.has("sheet"):
			continue
		var rider := _sheet_of(i)
		if not rider.mount.is_empty():
			lines.append("%s rides %s, a %s." % [rider.name, rider.mount.name, Mounts.KINDS[rider.mount.kind].name.to_lower()])
		for kind: String in Mounts.for_sale():
			if rider.mount.get("kind", "") == kind:
				continue
			var price := "1 Holding" if Mounts.KINDS[kind].get("holding", false) else "%d coin" % _cost(Mounts.price(kind))
			entries.append(["A %s for %s (%s)%s" % [Mounts.KINDS[kind].name.to_lower(), rider.name, price, ", instead of %s" % rider.mount.name if not rider.mount.is_empty() else ""],
				_buy_horse.bind(i, kind), "[color=#d8b65a]%s[/color]\n%s" % [Mounts.KINDS[kind].name, Mounts.KINDS[kind].text]])
	entries.append(["Back", _trade.bind(Factions.MARKET, "")])
	_ask("The stable", lines, entries)


## A horse for one hero: the one they had, if any, is sold back for nothing.
func _buy_horse(i: int, kind: String) -> void:
	if Mounts.KINDS[kind].get("holding", false):  # a Warhorse is a Holding's worth of animal
		if not Run.spend_holdings(1):
			_stable.call_deferred("A warhorse is a Holding, and you have none unspent. The moneychanger sells them.")
			return
	else:
		var price := _cost(Mounts.price(kind))
		if Run.coins < price:
			_stable.call_deferred("You can't pay for that.")
			return
		Run.coins -= price
	var kept: Dictionary = Run.party[i].data.sheet
	var name := Mounts.name_for(String(kept.name) + kind + str(Run.day()), [String(kept.get("mount", {}).get("name", ""))])
	kept["mount"] = {"kind": kind, "name": name}
	Run.party[i].erase("horse_hp")
	Sfx.play("coin")
	_stable.call_deferred("%s buys %s, a %s." % [kept.name, name, Mounts.KINDS[kind].name.to_lower()])


func _beast_kind(bond: Dictionary) -> String:
	return String(Enemies.data(String(bond.get("kind", "hound"))).name).to_lower()


func _swap_beast(i: int, k: int) -> void:
	var sheet := _sheet_of(i)
	var taken: Dictionary = sheet.kennel[k]
	sheet.kennel.remove_at(k)
	if not sheet.beast.is_empty():
		sheet.kennel.append(sheet.beast)
	sheet.beast = taken
	_keep_beasts(i, sheet)
	Run.party[i].erase("beast_hp")  # rested at the stable
	_stable.call_deferred("%s the %s walks with %s now." % [taken.name, _beast_kind(taken), sheet.name])


## The beasts on a changed sheet, into the hero's own: nothing else about them changes.
func _keep_beasts(i: int, sheet: CharacterSheet) -> void:
	var kept: Dictionary = Run.party[i].data.sheet
	kept.beast = sheet.beast
	kept.kennel = sheet.kennel


## A Term passes: a Master of Hounds whose beast died raises a new hound.
func _raise_hounds() -> Array[String]:
	var out: Array[String] = []
	for i in _masters():
		var sheet := _sheet_of(i)
		if not sheet.beast.is_empty():
			continue
		var taken: Array = sheet.kennel.map(func(b: Dictionary) -> String: return String(b.name))
		sheet.beast = {"kind": "hound", "name": Beasts.name_for(sheet.name + str(Run.day()), taken)}
		_keep_beasts(i, sheet)
		Run.party[i].erase("beast_hp")
		out.append("%s raises a new hound: %s." % [sheet.name, sheet.beast.name])
	return out


## [item, haggled total, day]: one haggle a piece a day.
var _haggles: Array = []


## What no stall will buy: brewed things, which might be anything by the time they're found. Syringes,
## troches and oils will join them.
const UNSOLD: Array[String] = ["potion", "batch"]
const UNSOLD_SAID := "\"Nobody in their right mind will buy those. Adventurers find all kinds of tonics in all kinds of ancient dungeons. You can never tell if they're cursed, rotten, or what. You're better off dumping your unwanted potions into a cauldron, making a brew of it.\""


## Gear from the packs (not what's worn: take it off first). The stall starts at a quarter of its
## price; a haggle, rolled in the tray, can bring that to three quarters.
func _sell_gear(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var inf := Run.influence()
	lines.append("The stall starts at %d%% of what a piece costs new. Haggle, and a good tongue gets up to three quarters. Worn gear has to come off first. You have %d coin." % [
		roundi(Catalog.resale_share(0, inf) * 100), Run.coins])
	lines.append(_standing_line())
	var entries: Array = []
	var unsold := false
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind == "ritual_book":
				entries.append(["Sell %s from %s's pack for %d" % [item.name, Run.party[i].data.name, Rituals.book_resale(item)], _gear_sold.bind(i, item, Rituals.book_resale(item))])
				continue
			if item.kind in UNSOLD:
				unsold = true
			if item.kind != "gear" or Catalog.resale_item(item) <= 0 or item.has("heirloom"):
				continue  # an Heirloom belongs to the Line, not to be sold
			var total := _haggle_total(item)
			var price := Catalog.resale_item(item, total, inf)
			var whose: String = Run.party[i].data.name
			entries.append(["Sell %s from %s's pack for %d%s" % [Items.name_of(item), whose, price, "" if total > 0 else " (or haggle)"],
				_gear_sold.bind(i, item, price)])
			if total == 0:
				entries.append(["   Haggle over the %s" % Items.name_of(item), _haggle_over.bind(item, false)])
				if inf >= 1:
					entries.append(["   Haggle over the %s, with a friend's word (1 Influence, advantage)" % Items.name_of(item), _haggle_over.bind(item, true)])
	if entries.is_empty():
		lines.append("There's no gear in your packs to sell.")
	if unsold:
		lines.append(UNSOLD_SAID)
	entries.append(["Back", _trade.bind(Factions.MARKET, "")])
	_ask("Selling gear", lines, entries)


func _haggle_total(item: Dictionary) -> int:
	for h: Array in _haggles:
		if is_same(h[0], item) and h[2] == Run.day():
			return h[1]
	return 0


func _haggle_over(item: Dictionary, favour: bool) -> void:
	if favour:
		Run.spend_influence(1)
	var who := _dice.best_for(Catalog.HAGGLE_SKILL)
	var total: int = (await _dice.hero_test(who, Catalog.HAGGLE_SKILL, 0, favour or _negotiator(who)))[1]
	_haggles.append([item, maxi(total, 1), Run.day()])
	_sell_gear.call_deferred("%s haggles: %d. They'll go to %d for the %s." % [Run.party[who].data.name, total,
		Catalog.resale_item(item, maxi(total, 1), Run.influence()), Items.name_of(item)])


func _gear_sold(who: int, item: Dictionary, price: int) -> void:
	(Run.party[who].case as Backpack).remove(item)
	Run.coins += price
	Sfx.play("coin")
	_sell_gear.call_deferred("Sold: %s, for %d." % [item.name, price])


func _outfitter(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append_array(["Torches burn bright and take a hand. A lantern is poor light, but lasts and leaves your hands free.",
		"Spare torches %d (room for %d more). Spare oil %d (room for %d more). Lanterns %d of %d. You have %d coin." % [Run.spare(Run.Light.TORCH),
			Run.light_room(Run.Light.TORCH), Run.spare(Run.Light.LANTERN), Run.light_room(Run.Light.LANTERN), _lanterns(), _living(), Run.coins]])
	var entries: Array = [
		["Bundle of %d torches (%d coin)" % [TORCH_BUNDLE, _cost(SHOP.torches)], _buy.bind("torches")],
		["Lantern (%d coin)" % _cost(SHOP.lantern), _buy.bind("lantern")],
		["2 flasks of oil (%d coin)" % _cost(SHOP.oil), _buy.bind("oil")],
	]
	if Run.light_room(Run.Light.TORCH) >= TORCH_BUNDLE:
		entries.append(["Pocket a bundle of torches while the keeper's busy (%s)" % _steal_line(), _steal.bind("a bundle of torches", SHOP.torches,
			func() -> String:
				for i in TORCH_BUNDLE:
					_spread({"kind": "torch"})
				Run.light_up()
				return "%d torches, under a coat and out the door." % TORCH_BUNDLE,
			_outfitter)])
	if Run.journey == null:
		lines.append("Camp Supplies bought: %d%s." % [Run.extra_supplies, ", on top of the client's" if Run.job in ["", "taken"] else ", for the road to the next town"])
		entries.append(["50 Camp Supplies for the wagon (%d coin)" % _cost(SHOP.supplies), _buy.bind("supplies")])
		if not Run.climbing_gear and not "climbing" in Caravan.fitted(Run.own_wagon):
			entries.append(["Climbing Gear for the wagon: ropes, pitons, chocks (%d coin)" % _cost(SHOP.climbing), _buy.bind("climbing")])
	for i in Run.party.size():
		if Run.party[i].alive:
			var sheet := CharacterSheet.from_dict(Run.party[i].data.sheet)
			entries.append(["Arms and armour for %s (%s)" % [sheet.name, sheet.job], _arms.bind(i, "")])
			var most := Flashback.allowed(sheet)
			var left := Flashback.kept(Run.party[i].case)
			if left < most:
				entries.append(["%s leaves room for a Flashback (%d of %d)" % [sheet.name, left, most], _keep_room.bind(i, true),
					"Trained in Knowledge, %s thinks ahead. Two squares of the pack are left empty. Out of a fight, fill them from the pause menu with a Simple piece of their own gear, a treat or spare light, at full price: it was there all along." % sheet.name])
			if left > 0:
				entries.append(["%s takes back the room for a Flashback" % sheet.name, _keep_room.bind(i, false)])
	if Run.contract == "workings":  # the Silver City: silver is cheap here
		for i in Run.party.size():
			if Run.party[i].alive and not bool(Run.party[i].data.sheet.get("silvered", false)):
				entries.append(["Silver %s's weapons: the Workings' Bloom-taken burn at it (%d coin)" % [Run.party[i].data.name, _cost(SHOP.silvering)],
					_silver.bind(i)])
	entries.append(["Ritual scrolls", _scroll_shop.bind("")])
	entries.append(["Potions and the Alchemy Kit", _apothecary.bind("")])
	entries.append(["Arrows, bolts and bullets", _ammo_shop.bind("")])
	for i in Run.party.size():
		if Run.party[i].alive and not Rituals.for_spellbook(Run.party[i].data).is_empty():
			entries.append(["Rituals for %s's spellbook" % Run.party[i].data.name, _spellbook_rituals.bind(i, "")])
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.has("sheet") and not Rituals.for_sale(Run.party[i].data.sheet).is_empty():
			entries.append(["Ritual books for %s (Ritualist)" % Run.party[i].data.name, _ritual_books.bind(i, "")])
	var pitted := _corroded()
	if pitted > 0:
		entries.append(["Scour the ooze's acid off your weapons (%d coin)" % (_cost(SHOP.scour) * pitted), _scour])
	entries.append(["That's all", func() -> void: pass])
	_ask("The outfitter", lines, entries)


## Scrolls of every ritual that's in: anyone reads one once, at a camp's fire.
func _scroll_shop(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("A scroll holds one ritual. Anyone can perform it once, in half the time, and it crumbles. The components are still paid at the fire. You have %d coin." % Run.coins)
	var entries: Array = []
	for id: String in Rituals.DATA:
		var r: Dictionary = Rituals.DATA[id]
		var price := _cost(int(r.market))
		entries.append(["%s (%d coin)" % [r.name, price], func() -> void:
			if Run.coins < price:
				_scroll_shop.call_deferred("You can't pay for that.")
				return
			var who := _spread(Rituals.scroll(id))
			if who < 0:
				_scroll_shop.call_deferred("There's no room for it in anyone's pack.")
				return
			Run.coins -= price
			Sfx.play("coin")
			_scroll_shop.call_deferred("Bought: a scroll of %s, in %s's pack." % [r.name, Run.party[who].data.name]),
			"[color=#d8b65a]%s[/color]  (level %d, %s)\n%s\nAt a %s camp. %d coin of components." % [r.name, r.level, ", ".join(r.sources), r.text,
				{"road": "road", "dungeon": "dungeon", "any": "road or dungeon"}[r.where], r.coin]])
	entries.append(["Back", _outfitter.bind("")])
	_ask("Ritual scrolls", lines, entries, _outfitter.bind(""))


## Cases of shots (Ammo.CASES), new or topped up. Anyone can carry any of them.
func _ammo_shop(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("A quiver holds %d arrows, a bolt case %d bolts, a bullet pouch %d. You have %d coin." % [Ammo.CASES["Arrow quiver"].holds,
		Ammo.CASES["Bolt case"].holds, Ammo.CASES["Bullet pouch"].holds, Run.coins])
	var entries: Array = []
	var top: Array[int] = Ammo.refill_cost(Run.party)
	if top[1] > 0:
		var price := _cost(top[0])
		entries.append(["Fill every case you carry: %d shots (%d coin)" % [top[1], price], func() -> void:
			if Run.coins < price:
				_ammo_shop.call_deferred("You can't pay for that.")
				return
			Run.coins -= price
			Ammo.refill(Run.party)
			Sfx.play("coin")
			_ammo_shop.call_deferred("Every case is full.")])
	for name: String in Ammo.CASES:
		var price := _cost(int(Ammo.CASES[name].price))
		entries.append(["%s, full (%d coin)" % [name, price], func() -> void:
			if Run.coins < price:
				_ammo_shop.call_deferred("You can't pay for that.")
				return
			var who := _spread(Ammo.case(name))
			if who < 0:
				_ammo_shop.call_deferred("There's no room for it in anyone's pack.")
				return
			Run.coins -= price
			Sfx.play("coin")
			_ammo_shop.call_deferred("Bought: a %s, in %s's pack." % [name.to_lower(), Run.party[who].data.name]),
			"[color=#d8b65a]%s[/color]\n%s" % [name, Items.describe(Ammo.case(name))]])
	entries.append(["Back", _outfitter.bind("")])
	_ask("Arrows, bolts and bullets", lines, entries, _outfitter.bind(""))


## The outfitter's shelf of potions (Alchemy.SOLD) and Alchemy Kits. The rest have to be brewed.
func _apothecary(note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Minor Healing Potions and Antidotes on the shelf; anything stronger, you brew yourself from Affinity Materials, Trained in Alchemy with a kit. You have %d coin." % Run.coins)
	var stock: Array = [[Alchemy.kit(), Alchemy.KIT_PRICE], [Alchemy.herb_tools(), Alchemy.HERB_TOOLS_PRICE]]
	for id in Alchemy.SOLD:
		stock.append([Alchemy.potion(id), int(Alchemy.POTIONS[id].price) * Alchemy.DOSES])  # a vial: three doses
	var entries: Array = []
	for pair: Array in stock:
		var item: Dictionary = pair[0]
		var price := _cost(int(pair[1]))
		entries.append(["%s (%d coin)" % [item.name, price], func() -> void:
			if Run.coins < price:
				_apothecary.call_deferred("You can't pay for that.")
				return
			var who := _spread(item.duplicate())
			if who < 0:
				_apothecary.call_deferred("There's no room for it in anyone's pack.")
				return
			Run.coins -= price
			Sfx.play("coin")
			_apothecary.call_deferred("Bought: %s, in %s's pack." % [item.name, Run.party[who].data.name]),
			"[color=#d8b65a]%s[/color]\n%s" % [item.name, Alchemy.describe(item)]])
	entries.append(["Back", _outfitter.bind("")])
	_ask("Potions", lines, entries, _outfitter.bind(""))


## The Ritualist buys a ritual book and masters what's in it.
func _ritual_books(i: int, note: String) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("%s can master any %s ritual of level %d or lower from a book: its Market Price, and %d for the book. They study it at the next camp. You have %d coin." % [sheet.name,
		Spells.SOURCES[sheet.job], Rituals.highest(sheet.job, sheet.level), Rituals.BOOK_PRICE, Run.coins])
	var known := Rituals.known(Run.party[i].data)
	var entries: Array = []
	for id in Rituals.for_sale(sheet.to_dict()):
		if id in known or id in sheet.studying:
			continue
		var r: Dictionary = Rituals.DATA[id]
		var price := _cost(int(r.market) + Rituals.BOOK_PRICE)
		entries.append(["%s (%d coin)" % [r.name, price], func() -> void:
			if Run.coins < price:
				_ritual_books.call_deferred(i, "You can't pay for that.")
				return
			if not Run.give(Rituals.book(id), i):
				_ritual_books.call_deferred(i, "There's no room for the book in %s's pack." % sheet.name)
				return
			Run.coins -= price
			sheet.studying.append(id)
			_set_sheet(i, sheet)
			Sfx.play("coin")
			_ritual_books.call_deferred(i, "%s buys the book of %s, to study at the next camp." % [sheet.name, r.name]), "[color=#d8b65a]%s[/color]  (level %d)\n%s" % [r.name, r.level, r.text]])
	if entries.is_empty():
		lines.append("%s knows every one already." % sheet.name)
	entries.append(["Back", _outfitter.bind("")])
	_ask("Ritual books", lines, entries, _outfitter.bind(""))


## A Wizard's Ritual Caster: copy an Arcane ritual into the spellbook, for its Market Price, and perform it at camp.
func _spellbook_rituals(i: int, note: String) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("%s can copy any Arcane ritual of level %d or lower into the spellbook, for its Market Price, and perform it at camp without knowing it (%d minutes longer). You have %d coin." % [
		sheet.name, Rituals.highest("Wizard", sheet.level), Rituals.SPELLBOOK_EXTRA, Run.coins])
	var entries: Array = []
	for id in Rituals.for_spellbook(Run.party[i].data):
		var r: Dictionary = Rituals.DATA[id]
		var price := _cost(int(r.market))
		entries.append(["%s (%d coin)" % [r.name, price], func() -> void:
			if Run.coins < price:
				_spellbook_rituals.call_deferred(i, "You can't pay for that.")
				return
			Run.coins -= price
			var s := _sheet_of(i)
			s.ritual_book.append(id)
			_set_sheet(i, s)
			Sfx.play("coin")
			_spellbook_rituals.call_deferred(i, "%s copies %s into the spellbook." % [s.name, r.name]),
			"[color=#d8b65a]%s[/color]  (level %d)\n%s" % [r.name, r.level, r.text]])
	if entries.is_empty():
		lines.append("Every Arcane ritual %s could cast is in the book already." % sheet.name)
	entries.append(["Back", _outfitter.bind("")])
	_ask("The spellbook", lines, entries, _outfitter.bind(""))


## Points of corrosion (MonsterMoves.corrode) on the party's weapons.
func _corroded() -> int:
	var out := 0
	for member: Dictionary in Run.party:
		out += int(member.get("corroded", 0))
	return out


func _scour() -> void:
	var cost := _cost(SHOP.scour) * _corroded()
	if Run.coins < cost:
		_outfitter.call_deferred("You can't pay for that.")
		return
	Run.coins -= cost
	for member: Dictionary in Run.party:
		member.corroded = 0
	_outfitter.call_deferred("The outfitter grinds the pitting out and oils the blades.")


## The outfitter keeps Simple and Advanced pieces from each calling's own catalogues. What's bought
## goes in that hero's pack; a piece above their tier waits there until they've trained for it.
func _arms(who: int, note: String) -> void:
	var sheet := CharacterSheet.from_dict(Run.party[who].data.sheet)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("%s can wear only a %s's gear, and Advanced pieces once they've trained for them. You have %d coin." % [sheet.name, sheet.job, Run.coins])
	var entries: Array = []
	var advanced := _advanced_here()
	if not advanced:
		lines.append("%s has no Market: the outfitter keeps Simple gear. Someone who owes you could find Advanced pieces." % _job("town"))
		if Run.influence() >= Towns.ADVANCED_FAVOUR:
			entries.append(["Call in a favour: Advanced pieces, for today (%d Influence)" % Towns.ADVANCED_FAVOUR, func() -> void:
				Run.spend_influence(Towns.ADVANCED_FAVOUR)
				_favour_day = Run.day()
				_arms.call_deferred(who, "A cousin of a friend has a cart of better things round the back.")])
	lines.append(_standing_line())
	for piece: Dictionary in Catalog.for_sale([sheet.job], Catalog.SOLD_UP_TO if advanced else 1):
		var price := _cost(int(piece.entry.price))
		if Estate.has(Run.estate, "forge"):
			price = int(price * Estate.FORGE)  # your own smiths know the trade
		var label := "%s (%d coin)" % [piece.name, price]
		if not sheet.can_use(piece.name):  # "Advanced gear takes level 3": the panel says it's Advanced
			label += " [%s]" % Catalog.refusal(piece.name, sheet.proficiency()).trim_prefix("Advanced gear ").trim_prefix("Simple gear ")
		entries.append([label, _buy_arms.bind(who, piece.name, price), _against_worn(who, piece.name)])
	entries.append(["Pocket something while the keeper's busy (%s)" % _steal_line(), _steal_arms.bind(who)])
	entries.append(["Back", _outfitter.bind("")])
	_ask("The outfitter: %s" % sheet.name, lines, entries)


# --- Holdings and the wagon (Caravan) ---

## The Market's moneychanger: Holdings bought for 250 in someone's name, or an unspent one sold back for 125.
func _moneychanger(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("\"A Holding is a share in something big: a wagon, a building, a field. %d buys one. I'll take one back unspent for %d.\"" % [Caravan.HOLDING, Caravan.SELL_BACK])
	lines.append("Unspent Holdings: %d. You have %d coin.%s" % [Run.holdings, Run.coins, _holding_record()])
	var entries: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and not Run.party[i].lost:
			entries.append(["A Holding in %s's name (%d coin)" % [Run.party[i].data.name, Caravan.HOLDING], _buy_holding.bind(String(Run.party[i].data.name))])
	if Run.holdings > 0:
		entries.append(["Sell an unspent Holding back (%d coin)" % Caravan.SELL_BACK, _sell_holding])
	entries.append(["Leave", func() -> void: pass])
	_ask("The moneychanger", lines, entries)


## Who has put what into the party's Holdings, for the record.
func _holding_record() -> String:
	if Run.holding_paid.is_empty():
		return ""
	var parts: Array[String] = []
	for who: String in Run.holding_paid:
		parts.append("%s %d" % [who, int(Run.holding_paid[who])])
	return " Put in so far: %s." % ", ".join(parts)


func _buy_holding(who: String) -> void:
	if Run.coins < Caravan.HOLDING:
		_moneychanger.call_deferred("You can't pay for that.")
		return
	Run.coins -= Caravan.HOLDING
	Run.add_holdings(1, who)
	Sfx.play("coin")
	_moneychanger.call_deferred("The moneychanger writes a Holding into the book in %s's name." % who)


func _sell_holding() -> void:
	if not Run.spend_holdings(1):
		return
	Run.coins += Caravan.SELL_BACK
	Sfx.play("coin")
	_moneychanger.call_deferred("Sold back: %d coin." % Caravan.SELL_BACK)


## The Common's wagon yard: a standard wagon with two horses for a Holding.
func _wagon_yard(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append(Caravan.describe(Run.own_wagon))
	var entries: Array = []
	if Run.own_wagon.is_empty():
		lines.append("A standard wagon with two horses: Armor %d, Mobility %d, Cargo %d, room for %d upgrades. It costs a Holding (unspent: %d)%s." % [
			Caravan.ARMOR, Caravan.MOBILITY, Caravan.CARGO, Caravan.FRAME, Run.holdings,
			"" if Run.holdings > 0 else "; the moneychanger at a Market sells them" if not Towns.has_district(Run.town(), "Market") else "; the moneychanger is at the Market"])
		lines.append("With your own, no client lends you a cart: it goes job to job with you, and its damage stays until it's mended. Clients still send three hands with a job.")
		if Run.holdings > 0:
			entries.append(["Buy the wagon (1 Holding)", _buy_wagon])
	else:
		if not Run.wagon_rolls():
			lines.append("It's wrecked. Until it's mended, clients lend you a cart.")
		lines.append("Upgrades and mending are at a Workshop%s." % (" (the wainwright, in the Workshops)" if Towns.has_district(Run.town(), "Workshops") else " (Thornwick's)"))
	entries.append(["Leave", func() -> void: pass])
	_ask("The wagon yard", lines, entries)


func _buy_wagon() -> void:
	if not Run.own_wagon.is_empty() or not Run.spend_holdings(1):
		return
	Run.own_wagon = {"damage": 0, "upgrades": [], "nest": 0}
	Sfx.play("coin")
	_wagon_yard.call_deferred("The wagon is yours: two horses, new canvas, and your names chalked on the tailboard.")


## The Workshops' wainwright: upgrades for a Holding each, the Crow's Nest raised, and mending at 5 a point.
func _wainwright(note := "", group := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append(Caravan.describe(Run.own_wagon))
	var entries: Array = []
	if Run.own_wagon.is_empty():
		lines.append("\"Bring me a wagon of your own and I'll fit it out.\" The wagon yard by the outfitter sells them.")
		entries.append(["Leave", func() -> void: pass])
		_ask("The wainwright", lines, entries)
		return
	var w := Run.own_wagon
	var damage := int(w.get("damage", 0))
	lines.append("Unspent Holdings: %d. You have %d coin. Each upgrade is a Holding and takes a point of Frame (%d left)." % [Run.holdings, Run.coins, Caravan.frame_left(w)])
	if damage > 0:
		var cost := damage * Caravan.REPAIR
		entries.append(["Mend the wagon: Armor +%d (%d coin)" % [damage, cost], _mend_wagon])
	if group.is_empty():
		for g in Caravan.GROUPS:
			var open := Caravan.UPGRADES.keys().filter(func(id: String) -> bool: return Caravan.UPGRADES[id].group == g and not id in Caravan.fitted(w)).size()
			entries.append(["%s upgrades (%d to fit)" % [g, open], _wainwright.bind("", g)])
		if "crows_nest" in Caravan.fitted(w) and int(w.get("nest", 0)) < Caravan.NEST_MOST:
			entries.append(["Raise the Crow's Nest: the Warden's level +2 more (1 Holding)", _raise_nest])
		entries.append(["Leave", func() -> void: pass])
	else:
		for id: String in Caravan.UPGRADES:
			var up: Dictionary = Caravan.UPGRADES[id]
			if up.group != group or id in Caravan.fitted(w):
				continue
			entries.append(["%s (1 Holding)" % up.name, _fit_upgrade.bind(id), "[color=#d8b65a]%s[/color]\n%s" % [up.name, up.text]])
		entries.append(["Back", _wainwright.bind("", "")])
	_ask("The wainwright", lines, entries)


func _fit_upgrade(id: String) -> void:
	var w := Run.own_wagon
	if Caravan.frame_left(w) <= 0:
		_wainwright.call_deferred("\"There's no room left on her for it.\" Every point of Frame is taken.", Caravan.UPGRADES[id].group)
		return
	if not Run.spend_holdings(1):
		_wainwright.call_deferred("That's a Holding, and you have none unspent. The moneychanger at a Market sells them.", Caravan.UPGRADES[id].group)
		return
	var ups := Caravan.fitted(w)
	ups.append(id)
	w.upgrades = ups
	Sfx.play("coin")
	var crew := int(Caravan.UPGRADES[id].get("crew", 0))
	_wainwright.call_deferred("Fitted: %s.%s" % [Caravan.UPGRADES[id].name,
		" It needs %d hand%s past the wagon's own three, or it does nothing: hire crew at the outfitter." % [crew, "" if crew == 1 else "s"] if crew > 0 else ""])


func _raise_nest() -> void:
	if not Run.spend_holdings(1):
		_wainwright.call_deferred("That's a Holding, and you have none unspent.")
		return
	Run.own_wagon.nest = int(Run.own_wagon.get("nest", 0)) + 1
	Sfx.play("coin")
	_wainwright.call_deferred("The nest goes up another stage.")


func _mend_wagon() -> void:
	var damage := int(Run.own_wagon.get("damage", 0))
	var afford := mini(damage, Run.coins / Caravan.REPAIR)
	if afford <= 0:
		_wainwright.call_deferred("You can't pay for that.")
		return
	Run.coins -= afford * Caravan.REPAIR
	Run.own_wagon.damage = damage - afford
	Sfx.play("coin")
	_wainwright.call_deferred("Mended: Armor +%d." % afford)


# --- The Estate (Quarters phase 4) ---

func _at_home() -> bool:
	return _level is EstateLevel


## The mark by the road out of town: your Estate, or asking about land.
func _estate_gate() -> void:
	if Run.estate_here():
		enter_estate()
		return
	if not Run.estate.is_empty():
		_tell("Land near %s" % _job("town"), ["Your Estate is by %s. One is all a party can hold." % Run.estate.town] as Array[String])
		return
	var lines: Array[String] = [
		"Land near %s is granted by whoever rules the town: it takes %d Influence here, and %d Holdings for a house and the first fields." % [
			_job("town"), Estate.GRANT_INFLUENCE, Estate.FOUND_HOLDINGS],
		"It starts as a Homestead with 1d%d Retainers who came with the land. It runs while you're away, and grows with Holdings and Terms of Estate Management." % Estate.FIRST_RETAINERS,
		"Your best Influence here: %d. Unspent Holdings: %d." % [Run.influence(), Run.holdings]]
	var entries: Array = []
	if Run.influence() >= Estate.GRANT_INFLUENCE and Run.holdings >= Estate.FOUND_HOLDINGS:
		entries.append(["Take the grant and build (%d Influence, %d Holdings)" % [Estate.GRANT_INFLUENCE, Estate.FOUND_HOLDINGS], _found_estate])
	else:
		lines.append("You haven't the name or the Holdings for it yet. The moneychanger in any Market sells Holdings.")
	entries.append(["Not now", func() -> void: pass])
	_ask("Land near %s" % _job("town"), lines, entries)


func _found_estate() -> void:
	var first := _dice.rng.randi_range(1, Estate.FIRST_RETAINERS)
	if not Run.found_estate(first):
		_tell("Land near %s" % _job("town"), ["The grant falls through: you haven't the name or the Holdings for it."] as Array[String])
		return
	Sfx.play("coin")
	Run.estate.news = ["The land is yours: a house going up, the first fields turned, and %d Retainer%s who came with them." % [first, "" if first == 1 else "s"],
		"Nobody collects the rent until a Follower takes the post of Steward: appoint one with a Term of Estate Management."]
	enter_estate.call_deferred("Your land")


## news_heading: what the Steward's news is called ("While you were away", or the day it's founded).
func enter_estate(news_heading := "While you were away") -> void:
	Run.run_estate()
	_clear()
	_mouse(true)
	var level := EstateLevel.open_estate()
	level.landmark_requested.connect(_on_town_place)
	level.party_lost.connect(_on_party_lost)
	level.rout_requested.connect(_on_rout)
	_play(level)
	_festival_limelight()
	var news: Array = Run.estate.get("news", [])
	if not news.is_empty():
		Run.estate.news = []
		var lines: Array[String] = []
		lines.assign(news)
		_tell.call_deferred(news_heading, lines)


## The Steward at the house: the Estate, its Officers and its Treasury.
func _estate_hall(note := "") -> void:
	Run.run_estate()
	var e := Run.estate
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append_array(Estate.describe(e))
	for post: String in Estate.OFFICERS:
		var f := Run.crew.officer(post)
		lines.append("%s: %s. %s" % [post, "nobody" if f.is_empty() else "%s, working at level %d" % [f.name, Run.officer_level(post)], Estate.OFFICER_INFO[post]])
	var steward := Run.officer_level("Steward")
	var gross := Estate.income(e, steward)
	if gross > 0:
		lines.append("Each Term: %d coin of rent, of which the House takes %d%s." % [gross, Estate.house_share(gross, steward),
			" (the Steward has found the loopholes)" if steward >= Estate.LOOPHOLES_AT else ""])
	if Estate.has(e, "bank"):
		lines.append("The Bank's clock: %d of %d." % [e.bank, Estate.BANK_SEGMENTS])
	lines.append("Treasury: %d coin. Unspent Holdings: %d." % [e.treasury, Run.holdings])
	if int(e.tier) < Estate.SIZES.size() - 1:
		var next: Dictionary = Estate.SIZES[int(e.tier) + 1]
		lines.append("To grow: land. A %s needs %d squares%s. The next lot of 2 x 2 is %d coin, at the blueprint table." % [next.name, EstateLand.TIER_AT[int(e.tier) + 1],
			" and %d Influence with the House" % next.influence if next.has("influence") else "", EstateLand.lot_price(e.land)])
	for p: Dictionary in e.get("projects", []):
		lines.append("Under way: %s%s, %d of %d." % [String(Estate.PROJECTS[p.id].name).to_lower(), " (%s)" % (Run.CONTRACTS[p.arg].name if p.id == "map" else p.arg) if p.arg else "",
			p.filled, Estate.project_segments(p.id)])
	if int(e.get("tax_owed", 0)) > 0:
		lines.append("The House keeps %d more of the rent, for the tax that went unpaid." % e.tax_owed)
	if String(e.get("haunted", "")) != "":
		lines.append("Nobody will work in the %s: restless spirits. Something under it has to be put down: its door leads below." % Estate.BUILDINGS[e.haunted].name)
	lines.append("Stake out buildings and buy land at the blueprint table. Building, upgrading, projects and Officers each take a hero's Term of Estate Management: spend a Term at the house door.")
	var entries: Array = []
	entries.append(["The blueprint table", func() -> void: _blueprint.call_deferred(), "The land drawn out from above: stake out where buildings go, and buy more ground."])
	_estate_matters(lines, entries)
	if int(e.treasury) > 0:
		entries.append(["Take the Treasury (%d coin)" % e.treasury, func() -> void:
			Run.coins += int(Run.estate.treasury)
			var took := int(Run.estate.treasury)
			Run.estate.treasury = 0
			Sfx.play("coin")
			_estate_hall.call_deferred("You take %d coin from the Treasury. You have %d." % [took, Run.coins])])
	_sworn_house(lines, entries)
	entries.append(["Your Line", func() -> void: _your_line.call_deferred(), "Legacy, Scions, and retiring at home."])
	entries.append(["Leave", func() -> void: pass])
	_ask("The Steward", lines, entries)


## A short delve from the Estate: under a haunted building (the Restless Spirits), or into an old ruin on
## the land (once, for what's down there). One place, the crypt's dead, sized by the Estate. Secured, the
## spirits are laid or the ruin's emptied and the ground cleared; either way, back on the land after.
var _delving := ""


func _estate_delve(what: String) -> void:
	var e := Run.estate
	var haunt := what == "estate_haunt"
	if haunt and String(e.get("haunted", "")) == "" or not haunt and EstateLand.ruins(e).is_empty():
		return
	_delving = what
	var name := "Under the %s" % Estate.BUILDINGS[e.haunted].name if haunt else "The Old Ruin"
	var info := {"id": 0, "layer": 1, "lane": 0, "lanes": 1, "kind": "den", "name": name, "seed": hash([Run.seed_value, what, Run.term_now()]),
		"status": DungeonMap.Status.UNKNOWN, "links": [], "chain": 2 + int(e.tier) / 2, "threat": 2 + int(e.tier), "race": "crypt",
		"shrine": false, "omens": [], "boons": [], "trapped": 0, "estate_delve": what}
	_clear()
	_mouse(true)
	Tension.reset(Estate.DELVE_TENSION)
	_level = NodeLevel.open(info)
	_level.finished.connect(_delve_over)
	_level.retreated.connect(func(_secured: bool) -> void: _delve_over(false))
	_level.party_lost.connect(_on_party_lost)
	_level.rout_requested.connect(_on_rout)
	_add_hud(_level)
	_world.add_child(_level)


func _delve_over(secured: bool) -> void:
	var e := Run.estate
	var lines: Array[String] = []
	if not secured:
		lines.append("You come back up into the daylight. Whatever's down there is still down there.")
	elif _delving == "estate_haunt":
		lines.append("The thing under the %s is put down, and the spirits go quiet. Work starts again." % Estate.BUILDINGS[e.haunted].name)
		e.haunted = ""
	else:
		lines.append_array(Run.ruin_emptied(_dice.rng))
	_delving = ""
	enter_estate.call_deferred()
	_tell.call_deferred("Back on the land", lines)


## The blueprint table, at the Steward: the land from above, to stake out buildings and buy ground. The
## host's, online: a guest's hands wait.
var _table: BlueprintScreen


func _blueprint() -> void:
	if _table or Run.estate.is_empty():
		return
	Run.estate_land()
	var seat: Seat = _level.player.seat if _level and _level.player else null
	get_tree().paused = true
	_mouse(false)
	var before := var_to_str([Run.estate.land, Run.estate.buildings, Run.estate.get("works", []), Run.estate.get("plans", [])])
	_table = BlueprintScreen.create(seat)
	_table.closed.connect(func() -> void:
		_table.queue_free()
		_table = null
		get_tree().paused = false
		_mouse(_level != null and _level.player != null and _level.player.enabled)
		var after := var_to_str([Run.estate.land, Run.estate.buildings, Run.estate.get("works", []), Run.estate.get("plans", [])])
		if _level is EstateLevel and after != before:
			enter_estate.call_deferred()  # the land as the blueprint has it now: stakes, new ground
		else:
			_estate_hall.call_deferred(""))
	_ui.add_child(_table)


## The Vault: Treasure kept here waits for a better buyer.
func _vault(note := "") -> void:
	var e := Run.estate
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var kept: Array = e.vault
	var loose := Run.wagon.filter(func(item: Dictionary) -> bool: return item.get("kind", "") == "treasure")
	lines.append("In the Vault: %s." % (", ".join(kept.map(func(t: Dictionary) -> String: return Items.name_of(t))) if not kept.is_empty() else "nothing"))
	lines.append("Treasure on the wagon: %d. Room on the wagon: %d." % [loose.size(), Run.cargo_left()])
	var entries: Array = []
	if not loose.is_empty():
		entries.append(["Put the wagon's Treasure in the Vault (%d)" % loose.size(), func() -> void:
			for item: Dictionary in loose:
				Run.wagon.erase(item)
				Run.estate.vault.append(item)
			_vault.call_deferred("Locked away: %d piece%s." % [loose.size(), "" if loose.size() == 1 else "s"])])
	if not kept.is_empty() and Run.cargo_left() > 0:
		entries.append(["Load the Vault onto the wagon", func() -> void:
			var moved := 0
			while not Run.estate.vault.is_empty() and Run.cargo_left() > 0:
				Run.wagon.append(Run.estate.vault.pop_front())
				moved += 1
			_vault.call_deferred("Loaded: %d piece%s." % [moved, "" if moved == 1 else "s"])])
	entries.append(["Leave", func() -> void: pass])
	_ask("The Vault", lines, entries)


## The Granary's stores: Camp Supplies put by, for the next road.
func _granary() -> void:
	var stores := int(Run.estate.stores)
	if stores <= 0:
		_tell("The Granary", ["Nothing put by yet: the Granary fills a little each month."] as Array[String])
		return
	_ask("The Granary", ["%d Camp Supplies are put by. Loaded, they ride with you on the next road." % stores] as Array[String], [
		["Load them onto the wagon", func() -> void:
			Run.extra_supplies += stores
			Run.estate.stores = 0
			_tell.call_deferred("The Granary", ["%d Camp Supplies go onto the wagon." % stores] as Array[String])],
		["Leave them", func() -> void: pass]])


## The Herb Garden: a Minor Healing Potion or a Good Flora for every Term it grows, and a Batch of herbs.
func _herbs(note := "") -> void:
	var grown := int(Run.estate.get("herbs", 0))
	var batches := int(Run.estate.get("batches", 0))
	var lines: Array[String] = []
	if note:
		lines.append(note)
	if grown <= 0 and batches <= 0:
		lines.append("Nothing's ready yet: the garden gives one a Term.")
		_tell("The Herb Garden", lines)
		return
	var extra: Array = []
	if batches > 0:
		lines.append("%d Batch%s of herbs dried and tied, for brewing." % [batches, "" if batches == 1 else "es"])
		extra.append(["Take a Batch of herbs", func() -> void:
			var who := _spread(Alchemy.batch())
			if who < 0:
				_herbs.call_deferred("There's no room for it in anyone's pack.")
				return
			Run.estate.batches = int(Run.estate.batches) - 1
			_herbs.call_deferred("A Batch of herbs goes into %s's pack." % Run.party[who].data.name)])
	if grown <= 0:
		extra.append(["Leave", func() -> void: pass])
		_ask("The Herb Garden", lines, extra)
		return
	lines.append("%d ready, each a dose of Minor Healing or a Good Flora to sell." % grown)
	var take := func(item: Dictionary, what: String) -> void:
		var who := _spread(item)
		if who < 0:
			_herbs.call_deferred("There's no room for it in anyone's pack.")
			return
		Run.estate.herbs = int(Run.estate.herbs) - 1
		_herbs.call_deferred("%s goes into %s's pack." % [what, Run.party[who].data.name])
	_ask("The Herb Garden", lines, [
		["Take a dose of Minor Healing", take.bind(Alchemy.potion("minor_healing", "", 1), "A dose of Minor Healing")],
		["Take a Good Flora", take.bind(Items.treasure(["a bundle of garden herbs", "Flora", "Good"]), "A bundle of herbs")]] + extra + [
		["Leave", func() -> void: pass]])


## The Alchemist's Lab: pour brews nobody wants into the cauldron for base. A vial's doses give their
## draughts' levels; spoiled brews, troches, syringes and Batches only dregs.
func _lab(note := "") -> void:
	var base := int(Run.estate.get("base", 0))
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("The cauldron holds %d base. Troches want %d, syringes %d, brewed oils %d, and any brew %d more to be Potent: choose them with a Term of Alchemy here." % [
		base, Alchemy.BASE.troche, Alchemy.BASE.syringe, Alchemy.BASE.oil, Alchemy.BASE_POTENT])
	var entries: Array = []
	var dregs: Array = []  # [pack, item]: the spoiled ones, all at once
	for member: Dictionary in Run.party:
		if not member.get("alive", true) or member.get("case") == null:
			continue
		var pack: Backpack = member.case
		for item: Dictionary in pack.items():
			if not item.get("kind", "") in ["potion", "batch", "salts"]:
				continue
			if Alchemy.spoiled(item):
				dregs.append([pack, item])
				continue
			var gives := Alchemy.base_of(item)
			entries.append(["Pour in %s's %s (+%d)" % [member.data.name, item.name, gives], func() -> void:
				pack.remove(item)
				Run.estate.base = int(Run.estate.get("base", 0)) + gives
				Sfx.play("tick")
				_lab.call_deferred("In goes the %s: +%d base." % [item.name, gives]),
				"[color=#d8b65a]%s[/color]\n%d dose%s, +%d base." % [item.name, Alchemy.doses_in(item), "" if Alchemy.doses_in(item) == 1 else "s", gives]])
	if not dregs.is_empty():
		var all := 0
		for d: Array in dregs:
			all += Alchemy.base_of(d[1])
		entries.push_front(["Pour in every spoiled brew (%d, +%d)" % [dregs.size(), all], func() -> void:
			for d: Array in dregs:
				(d[0] as Backpack).remove(d[1])
			Run.estate.base = int(Run.estate.get("base", 0)) + all
			Sfx.play("tick")
			_lab.call_deferred("The spoiled brews go in: +%d base." % all)])
	var batches := int(Run.estate.get("batches", 0))
	if batches > 0:
		entries.append(["Tip in the Herb Garden's Batches (%d, +%d)" % [batches, batches * Alchemy.BASE_DREGS], func() -> void:
			Run.estate.batches = 0
			Run.estate.base = int(Run.estate.get("base", 0)) + batches * Alchemy.BASE_DREGS
			Sfx.play("tick")
			_lab.call_deferred("The dried herbs go in: +%d base." % (batches * Alchemy.BASE_DREGS))])
	if entries.is_empty():
		lines.append("Nobody's carrying anything to pour in.")
	entries.append(["Leave", func() -> void: pass])
	_ask("The Alchemist's Lab", lines, entries)


## The Codex a hero would use: their own, else the first in the party's packs. {} if nobody has one.
func _codex_for(i: int) -> Dictionary:
	var own := Enchants.codex_in(Run.party[i].case)
	if not own.is_empty():
		return own
	for member: Dictionary in Run.party:
		if member.get("alive", true):
			var book := Enchants.codex_in(member.case)
			if not book.is_empty():
				return book
	return {}


## Absorbing rows for a menu: each enchanted piece in the packs, into its carrier's Codex (or the party's).
## fee: a share of the enchantment's price (the Workshops), or 0 (the Estate's own table).
func _absorb_rows(fee: float, back: Callable) -> Array:
	var rows: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		var book := _codex_for(i)
		if book.is_empty():
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if not Enchants.absorbable(item):
				continue
			var id := Enchants.of(item)
			var cost := _cost(roundi(int(Enchants.data(id).price) * fee)) if fee > 0.0 else 0
			var title := Enchants.title(item)
			rows.append(["Absorb the %s (+%d runes%s)" % [title, Enchants.runes_for(id), ", %d coin" % cost if cost > 0 else ""], func() -> void:
					if Run.coins < cost:
						back.call_deferred("You can't pay for that.")
						return
					Run.coins -= cost
					var entry := Enchants.absorb(item, book)
					Sfx.play("tick")
					back.call_deferred("The %s comes out of the %s and into the Codex, which holds %d runes now. The %s is plain." % [
						Enchants.known_name(entry), title, int(book.runes), item.name]),
				"[color=#d8b65a]%s[/color]\nOut of %s's %s, into %s Codex. The piece goes plain%s; the Codex learns it, and gets %d runes to lay it (or another) by hand. Disenchanting for Aether Crystals is the other way." % [
					Enchants.data(id).name, Run.party[i].data.name, title, "their" if not Enchants.codex_in(Run.party[i].case).is_empty() else "the party's",
					" but keeps its second" if Enchants.second(item) else "", Enchants.runes_for(id)]])
	return rows


## What the Codices in the packs hold, a line each.
func _codex_lines() -> Array[String]:
	var out: Array[String] = []
	for member: Dictionary in Run.party:
		if not member.get("alive", true):
			continue
		var book := Enchants.codex_in(member.case)
		if book.is_empty():
			continue
		var names: Array[String] = []
		for entry: String in book.get("known", []):
			names.append(Enchants.known_name(entry))
		out.append("%s's Codex: %d runes. %s" % [member.data.name, int(book.get("runes", 0)), "Knows " + ", ".join(names) + "." if not names.is_empty() else "Nothing in it yet."])
	return out


## The Estate's Enchanting Table: absorb with no fee, and bind a Codex.
func _enchanting_table(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("A slab of dark wood scored with old circles. Lay a piece on it and the enchantment lifts free, into a Codex, with runes to lay it (or another) by hand: Simple %d, Advanced %d, Elite %d." % [
		Enchants.RUNES[1], Enchants.RUNES[2], Enchants.RUNES[3]])
	lines.append_array(_codex_lines())
	var entries: Array = _absorb_rows(0.0, _enchanting_table)
	for i in Run.party.size():
		if Run.party[i].alive and Enchants.codex_in(Run.party[i].case).is_empty():
			var price := Enchants.CODEX_PRICE / 2
			entries.append(["A Codex for %s (%d coin)" % [Run.party[i].data.name, price], func() -> void:
				if Run.coins < price:
					_enchanting_table.call_deferred("You can't pay for that.")
					return
				if not (Run.party[i].case as Backpack).stow(Enchants.codex()):
					_enchanting_table.call_deferred("There's no room in %s's pack." % Run.party[i].data.name)
					return
				Run.coins -= price
				_enchanting_table.call_deferred("A Codex, bound and blank, for %s." % Run.party[i].data.name)])
	entries.append(["Leave", func() -> void: pass])
	_ask("The Enchanting Table", lines, entries)


## What a hero can put in hand with a Term of Estate Management: [label, choice, tooltip].
func _estate_acts() -> Array:
	var e := Run.estate
	var out: Array = []
	if e.is_empty():
		return out
	for p: Dictionary in e.get("plans", []):  # what's staked out on the blueprint
		var id := String(p.id)
		if Estate.cant_build(e, id, Run.holdings).is_empty():
			var b: Dictionary = EstateLand.WORKS[id] if EstateLand.WORKS.has(id) else Estate.BUILDINGS[id]
			var cost := EstateLand.plan_cost(e, id)
			var stock := EstateLand.stock_pays(e, cost)
			var paying := "%d Holding%s%s" % [cost - stock, "" if cost - stock == 1 else "s", ", with %d paid in timber, stone and brick" % stock if stock > 0 else ""]
			if EstateLand.moving(e, id):
				out.append(["Estate Management: move the %s to where you staked it (%s; it stands idle the Term it moves)" % [b.name, paying],
					{"id": "estate", "act": "build", "what": id, "label": "moving the %s" % b.name}, "[color=#d8b65a]%s[/color]\nTaken down and put up again where you staked it, improvements and all." % b.name])
				continue
			out.append(["Estate Management: build the %s you staked out (%s, %d Retainers to staff it)" % [b.name, paying, b.staff],
				{"id": "estate", "act": "build", "what": id, "label": "building the %s" % b.name}, "[color=#d8b65a]%s[/color]\n%s" % [b.name, b.text]])
	for post: String in Estate.OFFICERS:
		for f: Dictionary in Run.crew.followers:
			if f.post != post:
				out.append(["Estate Management: make %s the %s" % [f.name, post], {"id": "estate", "act": "appoint", "what": post, "who": f.name,
					"label": "making %s the %s" % [f.name, post]}, "[color=#d8b65a]%s[/color]\n%s\nThey stay on the land, and don't ride with the wagon." % [post, Estate.OFFICER_INFO[post]]])
	for f: Dictionary in Run.crew.followers:
		if Crew.at_home(f) and not f.get("retired", false) and int(f.level) < _follower_cap(f):
			out.append(["Estate Management: promote %s, the %s, to level %d" % [f.name, f.post, int(f.level) + 1], {"id": "estate", "act": "promote",
				"who": f.name, "label": "promoting %s" % f.name}, "No coin: the Term is the training. They still count against the levels you can lead."])
	for id in Estate.built(e):
		if Estate.cant_upgrade(e, id, Run.holdings).is_empty():
			var b: Dictionary = Estate.BUILDINGS[id]
			out.append(["Estate Management: upgrade the %s (%d Holding): %s" % [b.name, Estate.UPGRADE_HOLDINGS, Estate.UPGRADE[id]], {"id": "estate", "act": "upgrade",
				"what": id, "label": "upgrading the %s" % b.name}, "Upgraded %d of %d times so far." % [Estate.ups(e, id), Estate.UPGRADES_MOST]])
	for id: String in Estate.P_ORDER:
		var p: Dictionary = Estate.PROJECTS[id]
		var officer := Run.officer_level(String(p.get("officer", "Steward")))
		if not Estate.cant_start(e, id, Run.holdings, Run.coins, officer).is_empty():
			continue
		var tip := "[color=#d8b65a]%s[/color]\n%s\n%d Terms, and one less for every hero on Estate Management." % [p.name, p.text, p.segments]
		var cost := _project_cost(p)
		if id == "map":
			for road: String in Run.CONTRACTS:
				if Run.CONTRACTS[road].has("town") and not road in e.get("maps", []) and not e.projects.any(func(q: Dictionary) -> bool: return q.arg == road):
					out.append(["Estate Management: commission a map of the road to %s" % Run.CONTRACTS[road].name, {"id": "estate", "act": "project", "what": id,
						"arg": road, "label": "commissioning a map of the road to %s" % Run.CONTRACTS[road].name}, tip])
		elif id == "shrine":
			for god: String in Calendar.MONTHS:
				out.append(["Estate Management: build a Shrine to %s%s" % [god, cost], {"id": "estate", "act": "project", "what": id, "arg": god,
					"label": "building a Shrine to %s" % god}, tip + "\nThe old gods give the months their names."])
		else:
			out.append(["Estate Management: %s%s" % [String(p.name).to_lower(), cost], {"id": "estate", "act": "project", "what": id,
				"label": String(p.name).to_lower()}, tip])
	return out


## " (2 Holdings, 5 Retainers)": what a project takes to start.
func _project_cost(p: Dictionary) -> String:
	var parts: Array[String] = []
	if p.has("holdings"):
		parts.append("%d Holding%s" % [p.holdings, "" if int(p.holdings) == 1 else "s"])
	if p.has("coin"):
		parts.append("%d coin" % p.coin)
	if p.has("retainers"):
		parts.append("%d Retainers%s" % [p.retainers, "" if p.get("used", false) else " for a while"])
	return " (%s)" % ", ".join(parts) if not parts.is_empty() else ""


func _estate_act_ok(choice: Dictionary) -> bool:
	return not Run.estate.is_empty() and _estate_acts().any(func(a: Array) -> bool: return a[1].act == choice.get("act") \
		and a[1].get("what", "") == choice.get("what", "") and a[1].get("who", "") == choice.get("who", "") and a[1].get("arg", "") == choice.get("arg", ""))


func _follower_named(name: String) -> Dictionary:
	for f in Run.crew.followers:
		if f.name == name:
			return f
	return {}


## A hero's Term of Estate Management: the work done, and every clock a segment on. Lines to tell.
func _manage(i: int, choice: Dictionary) -> Array[String]:
	var e := Run.estate
	var name: String = Run.party[i].data.name
	var lines: Array[String] = []
	match String(choice.act):
		"upgrade":
			var id := String(choice.what)
			var why := Estate.cant_upgrade(e, id, Run.holdings)
			if why:
				lines.append("%s can't upgrade the %s: %s" % [name, Estate.BUILDINGS[id].name, why])
			else:
				Run.spend_holdings(Estate.UPGRADE_HOLDINGS)
				for b: Dictionary in e.buildings:
					if b.id == id:
						b.upgrades = int(b.get("upgrades", 0)) + 1
				lines.append("%s sees the %s improved: %s." % [name, Estate.BUILDINGS[id].name, Estate.UPGRADE[id]])
		"project":
			var id := String(choice.what)
			var p: Dictionary = Estate.PROJECTS[id]
			var why := Estate.cant_start(e, id, Run.holdings, Run.coins, Run.officer_level(String(p.get("officer", "Steward"))))
			if why:
				lines.append("%s can't start %s: %s" % [name, String(p.name).to_lower(), why])
			else:
				Run.start_project(id, String(choice.get("arg", "")))
				lines.append("%s starts %s: %d Terms of work." % [name, choice.label, p.segments])
		"grow":
			var why := Estate.cant_grow(e, Run.holdings, Run.influence())
			if why:
				lines.append("%s can't grow the Estate: %s" % [name, why])
			else:
				Run.spend_holdings(int(Estate.SIZES[int(e.tier) + 1].holdings))
				e.tier = int(e.tier) + 1
				lines.append("%s oversees the building: the Estate is a %s now, with %d plots and room for %d Retainers." % [name, Estate.size(e).name,
					Estate.slots(e), Estate.most_retainers(e)])
				var said := Run.earn_lp(i, Legacy.ESTATE, "growing the Estate")
				if said:
					lines.append(said)
		"build":
			var id := String(choice.what)
			var why := Estate.cant_build(e, id, Run.holdings)
			var moving := EstateLand.moving(e, id)
			if moving and why.is_empty() and Run.raise_planned(id):
				lines.append("%s sees the %s taken down and put up again where it was staked. It works again from next Term." % [name, EstateLand.name_of(id)])
			elif why or not Run.raise_planned(id):
				lines.append("%s can't build the %s: %s" % [name, EstateLand.name_of(id), why if why else "it isn't staked out any more."])
			else:
				var staff := int(EstateLand.WORKS[id].staff) if EstateLand.WORKS.has(id) else int(Estate.BUILDINGS[id].staff)
				lines.append("%s sees the %s go up where it was staked out. It works from next Term%s." % [name, EstateLand.name_of(id),
					"" if Estate.free_hands(e) >= staff else ", if %d Retainers are free to staff it" % staff])
		"appoint":
			var f := _follower_named(String(choice.who))
			if f.is_empty():
				lines.append("%s meant to appoint %s, who isn't with you any more." % [name, choice.who])
			else:
				Run.crew.assign(f, String(choice.what))
				lines.append("%s makes %s the Estate's %s. They stay on the land." % [name, f.name, choice.what])
		"promote":
			var f := _follower_named(String(choice.who))
			if f.is_empty() or int(f.level) >= Run.crew.highest_hero():
				lines.append("%s can't promote %s." % [name, choice.who])
			elif Run.crew.used() + 1 > Run.crew.capacity():
				lines.append("%s can't promote %s: you can't lead that many levels (%d of %d)." % [name, f.name, Run.crew.used(), Run.crew.capacity()])
			else:
				f.level = int(f.level) + 1
				lines.append("%s trains %s up: the %s is level %d now." % [name, f.name, f.post, f.level])
	Run.clocks_turn(1)  # a holder at home speeds every clock
	return lines


## What's waiting at the Steward: the tax, refugees, a rival's claim. Lines and entries added to the hall's.
func _estate_matters(lines: Array[String], entries: Array) -> void:
	var e := Run.estate
	for m: Dictionary in e.get("matters", []):
		match String(m.kind):
			"tax":
				lines.append("The House's tax collector is waiting: %d coin, or %d Influence to forget it." % [m.amount, Estate.TAX_INFLUENCE])
				entries.append(["Pay the tax (%d coin; you have %d, the Treasury %d)" % [m.amount, Run.coins, e.treasury], func() -> void:
					var from_treasury := mini(int(Run.estate.treasury), int(m.amount))
					if Run.coins + from_treasury < int(m.amount):
						_estate_hall.call_deferred("You can't find that much between you and the Treasury.")
						return
					Run.estate.treasury = int(Run.estate.treasury) - from_treasury
					Run.coins -= int(m.amount) - from_treasury
					Run.estate.matters.erase(m)
					Sfx.play("coin")
					_estate_hall.call_deferred("The collector counts it twice and goes.")])
				if Run.influence() >= Estate.TAX_INFLUENCE:
					entries.append(["Have a word in the right ear (%d Influence)" % Estate.TAX_INFLUENCE, func() -> void:
						if Run.spend_influence(Estate.TAX_INFLUENCE):
							Run.estate.matters.erase(m)
						_estate_hall.call_deferred("The collector remembers an appointment elsewhere.")])
			"refugees":
				var room := Estate.most_retainers(e) - int(e.retainers)
				lines.append("%d refugees wait at the gate. There's room on the land for %d." % [m.count, room])
				entries.append(["Take them in", func() -> void:
					var came := Run.add_retainers(int(m.count))
					Run.estate.matters.erase(m)
					_estate_hall.call_deferred("%d of them stay on as Retainers%s." % [came, "; there's no room for the rest, who go on" if came < int(m.count) else ""])])
				entries.append(["Turn them away", func() -> void:
					Run.estate.matters.erase(m)
					_estate_hall.call_deferred("They go on down the road.")])
	if not e.get("rival", false):
		return
	lines.append("A neighbouring lord disputes your claim, and the rent is halved until it's settled.")
	if Run.influence() >= Estate.RIVAL_INFLUENCE:
		entries.append(["Settle it through friends in town (%d Influence)" % Estate.RIVAL_INFLUENCE, func() -> void:
			if Run.spend_influence(Estate.RIVAL_INFLUENCE):
				Run.estate.rival = false
			_estate_hall.call_deferred("The right people have a word with the right people. The claim is dropped.")])
	for secret: Dictionary in Run.secrets:
		if secret.get("great", false):
			entries.append(["Settle it with a great secret: %s" % secret.text, func() -> void:
				Run.secrets.erase(secret)
				Run.estate.rival = false
				_estate_hall.call_deferred("A letter goes to the neighbour's house. The claim is dropped by the next post.")])
			break
	entries.append(["Meet their champion on your land (a duel)", _rival_duel,
		"The lord's champion fights the hero you lead, and yields at half their health. Win, and the claim is dropped."])


## A rival's champion, on an open square of the land: by the Training Yard, if one stands.
func _rival_duel() -> void:
	var level := _level as EstateLevel
	if level == null or level.player == null or level.player.fighter == null or not level.player.fighter.is_up():
		_estate_hall.call_deferred("Nobody's fit to fight.")
		return
	resume()
	level.start_bout(level.player.fighter)


func _duel_over(hero: Fighter, won: bool) -> void:
	if won:
		Run.estate.rival = false
		_tell("The duel", ["%s stands over the champion, who yields. The neighbour drops the claim, and the rent comes in whole again." % hero.display_name] as Array[String])
	else:
		_tell("The duel", ["%s is beaten. The claim stands, and the rent stays halved; there's always another day." % hero.display_name] as Array[String])


## A festival on the land: Limelight for each of you, when you're next home.
func _festival_limelight() -> void:
	if int(Run.estate.get("festival", 0)) <= 0:
		return
	Run.estate.festival = 0
	var lines: Array[String] = []
	for i in _life_heroes():
		Run.set_limelight(i, Run.limelight_of(i) + 1)
		lines.append("%s: Limelight %d." % [Run.party[i].data.name, Run.limelight_of(i)])
	Events.say.call_deferred("The festival's still talked about: Limelight +1 each", Color("d8b65a"))


## The Cartographer, before the road: the top cards, one for each level, and you choose which comes first.
func _chart_ahead() -> void:
	var j := Run.journey
	var at := Run.officer_level("Cartographer")
	if j == null or at <= 0 or j.deck.size() < 2:
		show_caravan()
		return
	var seen := mini(at, j.deck.size())
	var holder: String = Run.crew.officer("Cartographer").name
	var lines: Array[String] = ["%s's maps of the road ahead: the next %d card%s. Choose which you meet first." % [holder, seen, "" if seen == 1 else "s"]]
	var entries: Array = []
	for k in seen:
		var id: String = j.deck[k]
		var card: Dictionary = JourneyCards.DATA.get(id, {})
		entries.append(["%s first%s" % [card.get("name", id.capitalize()), " (%s %d)" % [card.suit, card.rank] if card.has("suit") else ""], func() -> void:
			j.deck.erase(id)
			j.deck.insert(0, id)
			show_caravan.call_deferred()])
	entries.append(["Leave them as they lie", func() -> void: show_caravan.call_deferred()])
	_ask("The Cartographer", lines, entries, func() -> void: show_caravan())


## The Workshops: armour or a shield from a pack, rebuilt in a better material (Materials). The
## party pays the material's price, and the piece is ready in Materials.DAYS days.
func _workshops(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append_array(Run.collect_commissions())  # waited in town till it's done
	lines.append("An armourer's yard, with a forge at the back. \"Bring me a piece out of your pack and I'll rebuild it in something better. You pay for the stuff; it's ready in %d days.\"" % Materials.DAYS)
	lines.append("Masterwork is Elite: only a hero Expert in its catalogue gets more out of it than the plain piece. You have %d coin." % Run.coins)
	for job: Dictionary in Run.commissions:
		lines.append("Being made: %s's %s, ready %s." % [Run.party[job.who].data.name, Enchants.title(job.item), Calendar.long_date(int(job.ready))])
	lines.append("Past the forge, an enchanter's bench: Simple enchantments laid into a weapon, armour or a focus%s, and an enchantment lifted from one piece into another for half its price." % (", Advanced ones too, with the Market's trade" if Towns.has_district(_job("town"), "Market") else ""))
	var entries: Array = []
	var enchantable := false
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind == "gear" and Materials.material_of(item).is_empty() and not Materials.fitting(item.name).is_empty():
				entries.append(["Rebuild %s's %s" % [Run.party[i].data.name, Enchants.title(item)], _commission_piece.bind(i, item)])
			if item.kind == "gear" and not Enchants.can_take(item, _enchant_tier()).is_empty():
				enchantable = true
	if enchantable:
		entries.append(["The enchanter's bench", _enchanter.bind("")])
	if entries.is_empty():
		lines.append("Nobody has armour, a shield, a weapon or a focus in their pack to work on. Take it off first, from the pack screen.")
	entries.append(["Leave", func() -> void: pass])
	_ask("The Workshops", lines, entries)


func _commission_piece(who: int, item: Dictionary) -> void:
	var sheet := CharacterSheet.from_dict(Run.party[who].data.sheet)
	var lines: Array[String] = ["%s's %s. %s" % [sheet.name, item.name, Items.gear_line(item.name)]]
	if not Materials.works_for(item.name, sheet.proficiency()):
		lines.append("%s isn't Expert in it yet: rebuilt, it works as the plain piece for them until they are." % sheet.name)
	lines.append("You have %d coin." % Run.coins)
	var entries: Array = []
	for material: String in Materials.fitting(item.name):
		var price := _cost(int(Materials.DATA[material].price))
		entries.append(["%s (%d coin): %s" % [material, price, Materials.DATA[material].text], _commission.bind(who, item, material, price)])
	entries.append(["Back", _workshops.bind("")])
	_ask("Rebuild the %s" % item.name, lines, entries)


func _commission(who: int, item: Dictionary, material: String, price: int) -> void:
	if Run.coins < price:
		_workshops.call_deferred("You can't pay for that.")
		return
	if not (Run.party[who].case as Backpack).remove(item):
		_workshops.call_deferred("That's not in the pack any more.")
		return
	Run.coins -= price
	var made := item.duplicate()  # an enchantment stays in it
	made["material"] = material
	Catalog.bought(made, int(Materials.DATA[material].price), price)
	Run.commissions.append({"who": who, "item": made, "ready": Run.day() + Materials.DAYS})
	Sfx.play("coin")
	_workshops.call_deferred("The armourer takes the %s. \"%s. Come back %s.\"" % [item.name, material, Calendar.long_date(Run.day() + Materials.DAYS)])


## The enchanter's bench at the Workshops: lay an enchantment (Simple, or Advanced with a Market), or
## move one from one piece into another for half its price, no test (the wiki's hired rate).
func _enchanter(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("\"Bring it out of the pack. An enchantment works only for a hero who's reached its tier in that catalogue, and the piece's.\" You have %d coin." % Run.coins)
	lines.append_array(_codex_lines())
	var entries: Array = _absorb_rows(Enchants.ABSORB_FEE, _enchanter)
	if _codex_for(0).is_empty():
		entries.append(["Buy an Enchanter's Codex (%d coin)" % _cost(Enchants.CODEX_PRICE), func() -> void:
			var price := _cost(Enchants.CODEX_PRICE)
			if Run.coins < price:
				_enchanter.call_deferred("You can't pay for that.")
				return
			var who := _spread(Enchants.codex())
			if who < 0:
				_enchanter.call_deferred("There's no room for it in anyone's pack.")
				return
			Run.coins -= price
			_enchanter.call_deferred("\"Blank, and yours. Bring me what you want lifted.\" The Codex is in %s's pack." % Run.party[who].data.name),
			"[color=#d8b65a]Enchanter's Codex[/color]\nA rolled scroll: enchantments lifted out of your gear go into it, with runes to lay them again by hand in place of their Affinity Material."])
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind != "gear":
				continue
			if not Enchants.can_take(item, _enchant_tier()).is_empty():
				entries.append(["Enchant %s's %s" % [Run.party[i].data.name, Enchants.title(item)], _enchant_piece.bind(i, item)])
			if Enchants.of(item) and not Enchants.is_worn_item(String(item.name)):
				entries.append(["Move the %s out of %s's %s" % [Enchants.data(Enchants.of(item)).name, Run.party[i].data.name, item.name], _move_from.bind(i, item)])
	entries.append(["Back", _workshops.bind("")])
	_ask("The enchanter's bench", lines, entries, func() -> void: _workshops(""))


func _enchant_tier() -> int:
	return 2 if Towns.has_district(_job("town"), "Market") else 1


func _enchant_piece(who: int, item: Dictionary) -> void:
	var lines: Array[String] = ["%s's %s. %s" % [Run.party[who].data.name, item.name, Items.gear_line(item.name)], "You have %d coin." % Run.coins]
	var entries: Array = []
	for id: String in Enchants.can_take(item, _enchant_tier()):
		if id == "resistant" and String(item.get("resist", "")):
			continue  # one Resistant to a piece
		var e := Enchants.data(id)
		var price := _cost(int(e.price))
		var said := Enchants.text(Enchants.make(item.name, id))
		if id == "resistant":
			for type: String in Enchants.RESIST_TYPES:
				entries.append(["Resistant to %s (%d coin)" % [type, price], _enchant.bind(who, item, id, price, type)])
			continue
		entries.append(["%s (%d coin): %s" % [e.name, price, said], _enchant.bind(who, item, id, price, "")])
	entries.append(["Back", _enchanter.bind("")])
	_ask("Enchant the %s" % item.name, lines, entries, func() -> void: _enchanter(""))


func _enchant(who: int, item: Dictionary, id: String, price: int, resist: String) -> void:
	if Run.coins < price:
		_enchanter.call_deferred("You can't pay for that.")
		return
	if not (Run.party[who].case as Backpack).remove(item):
		_enchanter.call_deferred("That's not in the pack any more.")
		return
	Run.coins -= price
	var made := item.duplicate()
	Enchants.lay(made, id, resist)
	Catalog.bought(made, int(Enchants.data(id).price), price)
	Run.commissions.append({"who": who, "item": made, "ready": Run.day() + Materials.DAYS})
	Sfx.play("coin")
	_enchanter.call_deferred("The enchanter takes the %s. \"%s. Come back %s.\"" % [item.name, Enchants.data(id).name, Calendar.long_date(Run.day() + Materials.DAYS)])


func _move_from(who: int, item: Dictionary) -> void:
	var id := Enchants.of(item)
	var price := _cost(int(Enchants.data(id).price) / 2)
	var lines: Array[String] = ["The %s in %s's %s, lifted into another piece for %d coin. The %s is left plain." % [Enchants.data(id).name, Run.party[who].data.name, item.name, price, item.name]]
	var entries: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for other: Dictionary in (Run.party[i].case as Backpack).items():
			if other != item and other.kind == "gear" and Enchants.room(other) and id != Enchants.of(other) and Enchants.fits(String(other.name), id):
				entries.append(["Into %s's %s" % [Run.party[i].data.name, Enchants.title(other)], _move_enchant.bind(who, item, i, other, price)])
	if entries.size() == 0:
		lines.append("Nobody has a plain piece it fits in their pack.")
	entries.append(["Back", _enchanter.bind("")])
	_ask("Move the %s" % Enchants.data(id).name, lines, entries, func() -> void: _enchanter(""))


func _move_enchant(from: int, item: Dictionary, to: int, other: Dictionary, price: int) -> void:
	if Run.coins < price:
		_enchanter.call_deferred("You can't pay for that.")
		return
	var from_pack := Run.party[from].case as Backpack
	var to_pack := Run.party[to].case as Backpack
	if not item in from_pack.items() or not other in to_pack.items():
		_enchanter.call_deferred("That's not in the pack any more.")
		return
	Run.coins -= price
	var taken := Enchants.take(item)
	Enchants.lay(other, String(taken[0]), String(taken[1]))
	Sfx.play("coin")
	_enchanter.call_deferred("Done while you wait: %s's %s now." % [Run.party[to].data.name, Enchants.title(other)])


## Advanced gear: in a town with a Market, or anywhere today once a favour's been called in.
var _favour_day := -1


func _advanced_here() -> bool:
	return Towns.has_district(_job("town"), "Market") or _favour_day == Run.day()


## For the outfitter's panel: a piece set against what the hero wears where it'd go.
func _against_worn(who: int, item_name: String) -> String:
	var case: Backpack = Run.party[who].case
	if case == null:
		return ""
	var hero: Fighter = _level.heroes[who] if _level and who < _level.heroes.size() else null
	var text := ItemCards.against_text(Items.gear(item_name), case.worn, case.proficiency, hero)
	return "[color=#d8b65a]%s[/color]\n%s%s" % [item_name, Items.gear_line(item_name), "\n\n" + text if text else ""]


func _buy_arms(who: int, item_name: String, price: int) -> void:
	if Run.coins < price:
		_arms.call_deferred(who, "You can't pay for that.")
		return
	if not Run.give(Catalog.bought(Items.gear(item_name), int(Catalog.entry(item_name).get("price", 0)), price), who):
		_arms.call_deferred(who, "There's no room in %s's pack. Make some, then come back." % Run.party[who].data.name)
		return
	Run.coins -= price
	Sfx.play("coin")
	_arms.call_deferred(who, "Bought: %s, in %s's pack. Put it on from the pack." % [item_name, Run.party[who].data.name])


func _lanterns() -> int:
	return Run.party.filter(func(m: Dictionary) -> bool: return m.alive and m.case.lantern).size()


func _living() -> int:
	return Run.party.filter(func(m: Dictionary) -> bool: return m.alive).size()


func _buy(what: String) -> void:
	var cost: int = _cost(SHOP[what])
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
		"climbing":
			Run.climbing_gear = true
			said = "Ropes, pitons and chocks, coiled in the wagon bed. Narrow ledges hold fewer fears."
	Run.coins -= cost
	Run.light_up()
	Sfx.play("coin")
	_outfitter.call_deferred(said)


## A silversmith in the Silver City washes a hero's blades in silver (CharacterSheet.silvered).
func _silver(i: int) -> void:
	var cost := _cost(SHOP.silvering)
	if Run.coins < cost:
		_outfitter.call_deferred("You can't afford it.")
		return
	Run.coins -= cost
	Run.party[i].data.sheet["silvered"] = true
	Sfx.play("coin")
	_outfitter.call_deferred("The silversmith washes %s's weapons in silver. The Bloom-taken will feel it." % Run.party[i].data.name)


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
	lines.append("The tavern is full of talk about %s. A round buys a rumour; so does a good story, CHA (Oration) against DC %d." % [_job("place"), Rumours.DC])
	lines.append(_standing_line())
	var entries: Array = []
	if not unheard.is_empty():
		entries.append(["Buy a round (%d coin)" % Rumours.ROUND, func() -> void:
			if Run.coins < Rumours.ROUND:
				_tavern.call_deferred("You can't pay for a round.")
				return
			Run.coins -= Rumours.ROUND
			_tavern.call_deferred(_hear(1))])
		if Run.influence() >= 1:
			entries.append(["Call in a favour: someone tells you what they know (1 Influence)", func() -> void:
				Run.spend_influence(1)
				_tavern.call_deferred(_hear(1))])
		if not _asked_around:
			for i in Run.party.size():
				if Run.party[i].alive:
					entries.append(["%s gets them talking (%s)" % [Run.party[i].data.name, _dice.odds(i, "CHA (Oration)", Rumours.DC)], _ask_around.bind(i),
						_dice.odds_detail(i, "CHA (Oration)", Rumours.DC)])
	else:
		lines.append("You've heard everything they have to say.")
	if Run.journey == null and Run.job in ["", "taken"]:
		var wage := _cost(SHOP.crew)
		if Run.influence() <= Towns.SHUNNED:
			lines.append("The wagon has %d crew. Nobody here will sign on with the likes of you." % (3 + Run.extra_crew))
		else:
			lines.append("The wagon has %d crew. Hands for hire: %d coin each. More people make the caravan louder on the road." % [3 + Run.extra_crew, wage])
			entries.append(["Hire a hand for the wagon (%d coin)" % wage, func() -> void:
				if Run.coins < wage:
					_tavern.call_deferred("You can't pay a hand.")
					return
				Run.coins -= wage
				Run.extra_crew += 1
				_tavern.call_deferred("A hand signs on.")])
	for heard: int in Run.rumours:
		lines.append("Heard: \"%s\"" % Rumours.DATA[Run.contract][heard].text)
	_crew_at_the_tavern(lines, entries)
	entries.append(["Leave", func() -> void: pass])
	_ask("The tavern", lines, entries)


# --- The support crew, in town ---

func _crew_at_the_tavern(lines: Array[String], entries: Array) -> void:
	var crew := Run.crew
	lines.append("Soldiers: %d. They hold your Checkpoints in the dungeon and keep the supply line open; they ride with the wagon and eat its Camp Supplies." % crew.soldiers)
	if Run.influence() <= Towns.SHUNNED:
		lines.append("Nobody here will fight for the likes of you.")
	else:
		entries.append(["Hire a Soldier (%d coin)" % Followers.SOLDIER, func() -> void:
			if Run.coins < Followers.SOLDIER:
				_tavern.call_deferred("You can't pay a Soldier.")
				return
			Run.coins -= Followers.SOLDIER
			crew.soldiers += 1
			_tavern.call_deferred("A Soldier signs on. You have %d." % crew.soldiers)])
		entries.append(["Recruit a Follower (%d coin)" % Followers.RECRUIT, _recruit, "Followers hold the Officer posts at your Checkpoints. You can lead %d of their levels, +1 each; you lead %d now." % [crew.capacity(), crew.used()]])
		if Run.influence() >= Towns.FOLLOWER_FAVOUR:
			entries.append(["Call in a favour: a Follower comes to you (%d Influence)" % Towns.FOLLOWER_FAVOUR, _recruit.bind(true),
				"Someone who's heard of you asks to sign on, and the recruiting costs nothing."])
	if not Run.estate.is_empty():
		var room := Estate.most_retainers(Run.estate) - int(Run.estate.retainers)
		lines.append("Your Estate by %s has %d Retainers, room for %d more." % [Run.estate.town, Run.estate.retainers, room])
		if room > 0:
			entries.append(["Send a Retainer out to your Estate (%d coin)" % Estate.RETAINER, func() -> void:
				if Run.coins < Estate.RETAINER:
					_tavern.call_deferred("You can't pay their way.")
					return
				Run.coins -= Estate.RETAINER
				Run.add_retainers(1)
				_tavern.call_deferred("Someone takes your coin and the road to your land. Retainers: %d." % Run.estate.retainers),
				"Retainers live off the land and cost nothing to keep. They staff your buildings: a building with too few does nothing."])
	if not crew.followers.is_empty():
		entries.append(["Your Followers (%d)" % crew.followers.size(), _followers_menu.bind(""), "Posts, levels, bonuses, and letting them go. Wages come due at the end of every Term: %d coin now." % crew.wages()])


func _recruit(favour := false) -> void:
	var crew := Run.crew
	var entries: Array = []
	for id: String in Followers.TEMPLATES:
		var t: Dictionary = Followers.TEMPLATES[id]
		var suits: String = ", ".join(t.suits) if not t.suits.is_empty() else "none of the Adventure posts"
		entries.append([t.name, func() -> void:
			if not favour and Run.coins < Followers.RECRUIT:
				_tavern.call_deferred("You can't pay the recruiting.")
				return
			if crew.used() + 1 > crew.capacity():
				_tavern.call_deferred("You can't lead anyone else (%d of %d)." % [crew.used(), crew.capacity()])
				return
			if favour and not Run.spend_influence(Towns.FOLLOWER_FAVOUR):
				_tavern.call_deferred("Nobody here owes you that much.")
				return
			if not favour:
				Run.coins -= Followers.RECRUIT
			var f := crew.recruit(id)
			var kind: Dictionary = Followers.ARCHETYPES[f.archetype]
			_followers_menu.call_deferred("%s the %s signs on: a %s. They like %s, and hate %s." % [f.name, t.name, kind.name, kind.likes, kind.hates]),
			"%s (%s training). %s\n\nSuits: %s." % [t.name, t.class, t.about, suits]])
	entries.append(["Back", func() -> void: _tavern.call_deferred()])
	_ask("Recruit a Follower", ["Which kind of Follower? They start at level 0. The game rolls their Archetype.", "You have %d coin." % Run.coins] as Array[String], entries, func() -> void: _tavern())


func _follower_line(f: Dictionary) -> String:
	if f.get("retired", false):
		return "%s, retired %s, level %d. %s" % [f.name, f.job, f.level, "Post: %s." % f.post if f.post else "At home."]
	var kind: Dictionary = Followers.ARCHETYPES[f.archetype]
	var scion := ("%s's Scion: " % _hero_named(str(f.scion_of))) if f.has("scion_of") else ""
	return scion + "%s, %s %d, %s. Loyalty %d (%s). %s" % [f.name, Followers.TEMPLATES[f.template].name, f.level, kind.name, f.loyalty,
		Followers.state(int(f.loyalty)), ("At your side." if f.post == Followers.SIDE else "Post: %s." % f.post) if f.post else "No post."]


# --- The party sheet ---

const KNACK_TEXT := {
	"sellsword": "Holds the line: a friend right beside them takes a little less from every blow (Shield Wall).",
	"wanderer": "Moves without a sound, and strikes again at once after a blow lands.",
	"hedge_druid": "Kneels by whoever nearby is worst hurt and mends them, once a rest.",
	"rune_scribe": "Fights with a rune rod, keeping a little way back.",
	"hedge_blood": "Fights with hexes from the hand.",
}


## Everyone at a glance: each hero's and each Follower's sheet, shown as they're highlighted. Read only.
func _party_sheet(back: Callable) -> void:
	var entries: Array = []
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		var tag := "" if member.get("alive", true) else "  (fallen)"
		entries.append([String(member.data.name) + tag, _party_sheet.bind(back), _hero_sheet_text(i)])
	for i in Run.party.size():
		if Run.party[i].data.has("sheet") and Run.party[i].get("alive", true) and not _is_companion(i):
			var sheet := _sheet_of(i)
			var left := sheet.owed_picks.size() + sheet.owed_advances
			if left > 0:
				entries.append(["Choose a skill for %s (%d)" % [sheet.name, left], _owed_skill.bind(i, back),
					"Some skills have been folded together, and %s had both halves of one. They keep the higher tier, and choose again for the other." % sheet.name])
	for f: Dictionary in Run.crew.followers:
		entries.append(["%s (Follower)" % f.name, _party_sheet.bind(back), _follower_sheet_text(f)])
	entries.append(["Back", back])
	_paused_with(MenuScreen.create("The Party", ["Highlight anyone to read their sheet. Skills in grey aren't rolled in the game yet."] as Array[String], entries, back, 0.88))


## A hero from before the skills were folded chooses again: any skill for a pick that came out double,
## then a tier for a Skill Advance that did.
func _owed_skill(i: int, back: Callable) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	var line := "Any skill they aren't trained in."
	if not sheet.owed_picks.is_empty():
		var slot: int = sheet.owed_picks[0]
		for skill in sheet.options_for(slot):
			if sheet.skill_tier(skill) == 0 or skill == sheet.picks[slot]:
				entries.append([skill + ("  (now)" if skill == sheet.picks[slot] else ""), func() -> void:
					sheet.picks[slot] = skill
					sheet.owed_picks.pop_front()
					if sheet.job == "Rogue":
						sheet.tidy_rogue()
					_refit_hero(i, sheet)
					_party_sheet.call_deferred(back), SheetText.skill(skill)])
	else:
		line = "A Skill Advance: one skill, a tier up."
		for skill: String in Rulebook.skills():
			if sheet.can_advance(skill):
				entries.append([skill, func() -> void:
					sheet.advances.append(skill)
					sheet.owed_advances -= 1
					_refit_hero(i, sheet)
					_party_sheet.call_deferred(back), SheetText.skill(skill)])
	entries.append(["Back", _party_sheet.bind(back)])
	_paused_with(MenuScreen.create("%s: choose a skill" % sheet.name, [line] as Array[String], entries, _party_sheet.bind(back), 0.88))


func _hero_sheet_text(i: int) -> String:
	var data: Dictionary = Run.party[i].data
	if not data.has("sheet"):
		return String(data.name)
	var sh := CharacterSheet.from_dict(data.sheet)
	var gold := "[color=#d8b65a]%s[/color]"
	var out: Array[String] = []
	out.append((gold % data.name) + "  %s %s, level %d" % [sh.heritage, sh.job, sh.level])
	var numbers := "Health %d   Armour %d%%   Phase %d   Pack %d   Followers %d" % [sh.max_hp(), roundi(HeroKits.fighter_data(sh).armor * 100.0),
		sh.phase(), sh.inventory_slots(), sh.follower_capacity()]
	var mana := sh.mana_pool()
	if mana.size() == 2:
		numbers += "   Mana %dd%d" % [mana[0], mana[1]]
	out.append(numbers + "   Limelight %d" % Run.limelight_of(i))
	var scores: Array[String] = []
	for attribute in Rulebook.ATTRIBUTES:
		scores.append("%s %d (%s)" % [attribute, sh.score(attribute), Rulebook.mod_text(sh.score(attribute))])
	out.append(gold % "Attributes" + "  " + "   ".join(scores))
	var trained: Array[String] = []
	var untrained: Array[String] = []
	for skill: String in Rulebook.skills():
		var tier := sh.skill_tier(skill)
		if tier > 0:
			trained.append("%s, %s d%d: %s" % [skill, ["Trained", "Adept", "Expert", "Master"][mini(tier, 4) - 1], [4, 6, 8, 10][mini(tier, 4) - 1],
				SheetText.skill(skill)] if SheetText.in_game(skill) else "[color=#8a8a8a]%s, tabletop only[/color]" % skill)
		else:
			untrained.append(skill.get_slice("(", 1).trim_suffix(")") if SheetText.in_game(skill) else "[color=#8a8a8a]%s[/color]" % skill.get_slice("(", 1).trim_suffix(")"))
	out.append(gold % "Skills")
	out.append_array(trained)
	out.append("Untrained: " + ", ".join(untrained))
	if not sh.talents.is_empty():
		out.append(gold % "Talents" + "  " + ", ".join(sh.talents.map(func(id: String) -> String: return Talents.title(id))))
	var moves: Array[String] = []
	for id: String in Array(data.get("specials", [])) + Array(data.get("abilities", [])):
		if Abilities.DATA.has(id) and not id in moves:
			moves.append(id)
	if not moves.is_empty():
		out.append(gold % "Moves")
		for id in moves:
			out.append("%s: %s" % [Abilities.DATA[id].name, String(Abilities.DATA[id].get("desc", ""))])
	return "\n".join(out)


func _follower_sheet_text(f: Dictionary) -> String:
	var out: Array[String] = [_follower_line(f)]
	var template: Dictionary = Followers.TEMPLATES.get(String(f.get("template", "")), {})
	if not template.is_empty():
		out.append("[color=#d8b65a]%s[/color] (%s): %s" % [template.name, template["class"], template.about])
		out.append("In a fight: " + String(KNACK_TEXT.get(String(f.template), "Fights at your side.")))
		var posts: Array[String] = []
		for post: String in Followers.POSTS:
			posts.append("%s%s: %s" % [post, " (suits them: a level higher)" if post in Array(template.suits) else "", Followers.POST_INFO[post]])
		out.append("[color=#d8b65a]Posts[/color]")
		out.append_array(posts)
	if not f.get("retired", false):
		var kind: Dictionary = Followers.ARCHETYPES[f.archetype]
		out.append("Loyalty rises with %s, and falls with %s." % [kind.likes, kind.hates])
	return "\n".join(out)


func _followers_menu(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	for f in Run.crew.followers:
		lines.append(_follower_line(f))
	lines.append("You have %d coin. Wages each Term: %d." % [Run.coins, Run.crew.wages()])
	var entries: Array = []
	for f in Run.crew.followers:
		entries.append([f.name, _follower.bind(f, "")])
	entries.append(["Back", func() -> void: _tavern.call_deferred()])
	_ask("Your Followers", lines, entries, func() -> void: _tavern())


func _follower(f: Dictionary, note := "") -> void:
	var crew := Run.crew
	var kind: Dictionary = Followers.ARCHETYPES[f.archetype]
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append(_follower_line(f))
	var entries: Array = []
	if f.get("retired", false):
		lines.append("Retired, and family: no wages, and they don't count against the levels you lead. A Term of Estate Management can make them an Officer of the Estate, at their own level. While they're with you, any Scion can be raised to their level.")
		if f.post:
			entries.append(["Take them off their post", func() -> void:
				f.post = ""
				_follower.call_deferred(f, "")])
		entries.append(["Back", func() -> void: _followers_menu.call_deferred()])
		_ask(f.name, lines, entries, func() -> void: _followers_menu())
		return
	lines.append("A %s: Loyalty rises with %s, and falls with %s." % [kind.name, kind.likes, kind.hates])
	if not f.has("scion_of"):
		for i in _life_heroes():
			var sheet := _sheet_of(i)
			if not Run.has_line(i) or not Run.crew.scion_of(sheet.id).is_empty():
				continue
			entries.append(["Name them %s's Scion" % sheet.name, func() -> void:
				if int(f.level) > Run.scion_most(sheet.id):
					_follower.call_deferred(f, "A Scion can't be above level %d: one under %s, or a retired mentor's level." % [Run.scion_most(sheet.id), sheet.name])
					return
				f.scion_of = sheet.id
				_follower.call_deferred(f, "%s is %s's Scion now: Voidkissed, and their heir. Raise them with Legacy at the inn, or with Mentorship at home." % [f.name, sheet.name]),
				"One Scion a hero. A Scion is a Follower who is Voidkissed. They can be raised to a level under their hero's, and they take up the hero's place when the hero falls for good or retires."])
	if f.post != Followers.SIDE:
		var full := not crew.side_room(f)
		entries.append(["%s%s" % [Followers.SIDE, " (%d already are)" % Followers.SIDE_MOST if full else ""], func() -> void:
			if not crew.side_room(f):
				_follower.call_deferred(f, "No more than %d can walk with you." % Followers.SIDE_MOST)
				return
			crew.assign(f, Followers.SIDE)
			_follower.call_deferred(f, "%s will walk with you, and fight beside you." % f.name), Followers.SIDE_INFO])
	for post in Followers.POSTS:
		if f.post == post:
			continue
		var holder := crew.officer(post)
		var suited: bool = post in Followers.TEMPLATES[f.template].suits
		entries.append(["Post: %s%s%s" % [post, " (suits them)" if suited else "", (", instead of %s" % holder.name) if not holder.is_empty() else ""], func() -> void:
			crew.assign(f, post)
			_follower.call_deferred(f, "%s takes the post of %s." % [f.name, post]), Followers.POST_INFO[post]])
	if f.post:
		entries.append(["Leave them at the wagon" if f.post == Followers.SIDE else "Take them off their post", func() -> void:
			f.post = ""
			_follower.call_deferred(f, "")])
	var cost := Followers.raise_cost(int(f.level))
	if int(f.level) < _follower_cap(f):
		entries.append(["Train them to level %d (%d coin)" % [int(f.level) + 1, cost], func() -> void:
			if Run.coins < cost:
				_follower.call_deferred(f, "You can't pay for the training.")
			elif crew.used() + 1 > crew.capacity():
				_follower.call_deferred(f, "You can't lead that many levels (%d of %d)." % [crew.used(), crew.capacity()])
			else:
				Run.coins -= cost
				f.level = int(f.level) + 1
				_follower.call_deferred(f, "%s is level %d now." % [f.name, f.level])])
	entries.append(["Give them a bonus (%d coin)" % Followers.wage(int(f.level)), func() -> void:
		_follower.call_deferred(f, "%s is pleased." % f.name if crew.give_bonus(f) else "You can't pay a bonus.")])
	entries.append(["Let them go", func() -> void:
		crew.followers.erase(f)
		_followers_menu.call_deferred("%s goes their own way." % f.name)])
	entries.append(["Back", func() -> void: _followers_menu.call_deferred()])
	_ask(f.name, lines, entries, func() -> void: _followers_menu())


## Mentorship: the hero's own Experience raises their Scion a level.
func _mentor(i: int) -> String:
	var name: String = Run.party[i].data.name
	var scion := Run.crew.scion_of(_sheet_of(i).id)
	if scion.is_empty() or int(scion.level) >= Run.scion_cap(scion):
		return "%s has nobody to teach." % name
	if Run.crew.used() + 1 > Run.crew.capacity():
		return "%s teaches %s, but you can't lead that many levels (%d of %d)." % [name, scion.name, Run.crew.used(), Run.crew.capacity()]
	Run.party[i].exp = maxi(int(Run.party[i].exp) - Legacy.MENTOR_EXP, 0)
	scion.level = int(scion.level) + 1
	return "%s teaches %s all Term: %s is level %d now." % [name, scion.name, scion.name, scion.level]


# --- Legacy: your Line ---

## Your Line, from the Term menu at the inn or at home, or the Steward: Legacy, Scions, the Line's name, and retiring.
func _your_line(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var entries: Array = []
	var shown := {}
	for i in _life_heroes():
		if not Run.has_line(i):
			continue
		var sheet := _sheet_of(i)
		var key := sheet.line
		if key.is_empty():
			lines.append("%s has no Line yet. Their first great deed begins one: %s." % [sheet.name, Legacy.title(Legacy.surname(sheet.name), Legacy.new_line())])
		elif not shown.has(key):
			shown[key] = true
			var line: Dictionary = Run.bloodlines.get(key, Legacy.new_line())
			lines.append("%s: %d Legacy to spend, %d earned in all.%s" % [_cap(Legacy.title(key, line)), int(line.lp), int(line.earned),
				" Sworn to House %s." % line.sworn if str(line.get("sworn", "")) != "" else ""])
			var family: Array = line.get("talents", [])
			if not family.is_empty():
				lines.append("Family Talents: %s. Anyone of the Line can take them, whatever their class." % ", ".join(family.map(func(id: String) -> String: return Talents.title(id))))
			for item: Dictionary in Run.heirlooms_waiting.get(key, []):
				lines.append("At home, waiting for the next of the Line: %s." % Materials.title(item))
			if Legacy.family_room(line) > 0:
				entries.append(["Choose a Family Talent (%d Legacy)" % Legacy.FAMILY_LP, _family_talent.bind(key),
					"One Talent every hero of the Line can take at their Talent picks, even outside their class and without its requirements. One for every %d Legacy the Line has earned." % Legacy.FAMILY_EVERY])
			if Run.heirloom_count(key) < Legacy.HEIRLOOMS_MOST:
				entries.append(["Make an Heirloom (%d Legacy)" % Legacy.HEIRLOOM_LP, _make_heirloom.bind(key),
					"A weapon, armour or a shield that belongs to the Line. Each time it passes to an heir it grows a step, as far as +%d: a weapon's blows +1, armour +1 AR, a shield +1 Defense. It can't be sold, and it always comes home. %d of %d." % [
						Legacy.HEIRLOOM_TOP, Run.heirloom_count(key), Legacy.HEIRLOOMS_MOST]])
			entries.append(["Call %s something else" % Legacy.title(key, line), _rename_line.bind(key)])
		for item in Run.heirlooms_on(i):
			lines.append("%s carries %s." % [sheet.name, Materials.title(item)])
		var scion := Run.crew.scion_of(sheet.id)
		if scion.is_empty():
			lines.append("%s has no Scion: recruit a Follower at the tavern, and name them %s's Scion." % [sheet.name, sheet.name])
		else:
			var cap := Run.scion_cap(scion)
			lines.append("%s's Scion: %s, level %d (as far as %d)." % [sheet.name, scion.name, scion.level, cap])
			if int(scion.level) < cap and key:
				entries.append(["Raise %s to level %d (%d Legacy)" % [scion.name, int(scion.level) + 1, Legacy.SCION_LP], func() -> void:
					if Run.crew.used() + 1 > Run.crew.capacity():
						_your_line.call_deferred("You can't lead that many levels (%d of %d)." % [Run.crew.used(), Run.crew.capacity()])
					elif not Run.spend_lp(key, Legacy.SCION_LP):
						_your_line.call_deferred("%s hasn't the Legacy to spend." % _cap(Legacy.title(key, Run.bloodlines.get(key, {}))))
					else:
						scion.level = int(scion.level) + 1
						_your_line.call_deferred("%s is level %d now." % [scion.name, scion.level]),
					"Lessons, letters of introduction, an old sword handed down: the Line's name opens doors for its young."])
		if sheet.retiring:
			lines.append("%s retires when this run ends." % sheet.name)
			entries.append(["%s stays on after all" % sheet.name, func() -> void:
				Run.party[i].data.sheet.retiring = false
				_your_line.call_deferred("%s isn't done yet." % sheet.name)])
		else:
			entries.append(["Retire %s" % sheet.name, _confirm_retire.bind(i),
				"When this run ends, %s leaves the road for good and stays with the household: they can hold a post at the Estate, and mentor the young.%s" % [sheet.name,
					" Their Scion, %s, takes up their place." % scion.name if not scion.is_empty() else " They have no Scion to take up their place."]])
	for f in Run.crew.followers:
		if f.get("retired", false):
			lines.append("At home: %s, retired %s, level %d%s." % [f.name, f.job, f.level, ", the %s" % f.post if f.post else ""])
	if Run.mentor_level() > 0:
		lines.append("A retired hero mentors the young: any Scion can be raised as far as level %d." % Run.mentor_level())
	if shown.is_empty() and lines.is_empty():
		lines.append("Nobody here has a Line yet.")
	entries.append(["Leave", func() -> void: pass])
	_ask("Your Line", lines, entries)


## At the Steward: a Line of the household can become a Sworn House of a Great House.
func _sworn_house(lines: Array[String], entries: Array) -> void:
	var seen := {}
	for i in _life_heroes():
		var key := Run.line_of(i)
		if not Run.has_line(i) or key.is_empty() or seen.has(key):
			continue
		seen[key] = true
		var line: Dictionary = Run.bloodlines.get(key, {})
		if str(line.get("sworn", "")) != "":
			continue
		var houses: Array[String] = []
		for town: String in Towns.DATA:
			var house := Legacy.house_of(town)
			if house and not house in houses:
				houses.append(house)
		var why_not: Array[String] = []
		for house in houses:
			var why := Run.cant_swear(key, house)
			if why:
				why_not.append("House %s: %s" % [house, why])
				continue
			entries.append(["Swear %s to House %s (%d Legacy)" % [Legacy.title(key, line), house, Legacy.SWORN_LP], func() -> void:
				if Run.cant_swear(key, house) or not Run.spend_lp(key, Legacy.SWORN_LP):
					_estate_hall.call_deferred("Not now.")
					return
				line.sworn = house
				_estate_hall.call_deferred("%s is a Sworn House of House %s: a minor noble house in its own right." % [_cap(Legacy.title(key, line)), house]),
				"Its heroes count as nobility in House %s's lands (Patronage there costs %d less Limelight), and each gains %d Influence the first time they come to a town it rules." % [
					house, Legacy.SWORN_PATRONAGE, Legacy.SWORN_WELCOME]])
		if not why_not.is_empty() and int(line.get("earned", 0)) >= Legacy.SWORN_EARNED / 2:
			lines.append("%s could become a Sworn House, with %s." % [_cap(Legacy.title(key, line)), "; ".join(why_not)])


func _family_talent(key: String) -> void:
	var line: Dictionary = Run.bloodlines.get(key, {})
	var entries: Array = []
	for id: String in Talents.DATA:
		if id in line.get("talents", []):
			continue
		entries.append(["%s (%s): %s" % [Talents.title(id), Talents.DATA[id].list, Talents.DATA[id].text], func() -> void:
			if Legacy.family_room(line) <= 0 or not Run.spend_lp(key, Legacy.FAMILY_LP):
				_your_line.call_deferred("%s can't take another Family Talent now." % _cap(Legacy.title(key, line)))
				return
			line.talents = Array(line.get("talents", [])) + [id]
			_your_line.call_deferred("%s is a Family Talent of %s now." % [Talents.title(id), Legacy.title(key, line)])])
	entries.append(["Back", func() -> void: _your_line.call_deferred()])
	_ask("A Family Talent", ["Which Talent runs in the family? It still takes a Talent pick to learn."] as Array[String], entries, func() -> void: _your_line())


func _make_heirloom(key: String) -> void:
	var entries: Array = []
	for i in _life_heroes():
		if Run.line_of(i) != key or not Run.has_line(i):
			continue
		var pack := Run.party[i].case as Backpack
		for item: Dictionary in pack.worn.values() + pack.items():
			if Legacy.can_heirloom(item):
				entries.append(["%s's %s" % [Run.party[i].data.name, Materials.title(item)], func() -> void:
					var why := Run.make_heirloom(i, item)
					_your_line.call_deferred(why if why else "%s is an Heirloom now: %s." % [String(item.name), Materials.title(item)])])
	entries.append(["Back", func() -> void: _your_line.call_deferred()])
	_ask("Make an Heirloom", ["Which piece belongs to the Line from now on?"] as Array[String], entries, func() -> void: _your_line())


func _confirm_retire(i: int) -> void:
	var name: String = Run.party[i].data.name
	_ask("Retire %s?" % name, ["%s finishes this run with you, and then hangs up their pack for good. They leave your heroes, and stay with the household." % name] as Array[String],
		[["Retire %s when the run ends" % name, func() -> void:
			Run.party[i].data.sheet.retiring = true
			_your_line.call_deferred("%s will retire when the run ends." % name)],
		["Not yet", func() -> void: _your_line.call_deferred()]], func() -> void: _your_line())


func _rename_line(key: String) -> void:
	var line: Dictionary = Run.bloodlines.get(key, Legacy.new_line())
	var entries: Array = []
	for form in Legacy.FORMS.size():
		entries.append([_cap(Legacy.FORMS[form] % key), func() -> void:
			line.form = form
			Run.bloodlines[key] = line
			_your_line.call_deferred("You'll be known as %s." % Legacy.title(key, line))])
	entries.append(["Back", func() -> void: _your_line.call_deferred()])
	_ask("What are you called?", ["Now: %s." % Legacy.title(key, line)] as Array[String], entries, func() -> void: _your_line())


## Legacy for the job: the dungeon banished, and the contract seen through.
func _contract_legacy() -> Array[String]:
	var deep := int(Run.job_info().get("die", 4)) >= Legacy.DEEP_DIE
	if Run.job_kind() != "banish" and not Run.job_progress.get("heart", false):
		return Run.earn_lp_all(Legacy.CONTRACT, "seeing the job through: %s" % _job("done"))
	return Run.earn_lp_all((Legacy.BANISH_DEEP if deep else Legacy.BANISH) + Legacy.CONTRACT, "banishing %s and seeing the job through" % _job("place"))


## The most a Follower can be trained to: the best hero's level, or a Scion's own cap.
func _follower_cap(f: Dictionary) -> int:
	return Run.scion_cap(f) if f.has("scion_of") else Run.crew.highest_hero()


func _hero_named(hero_id: String) -> String:
	for member in Run.party:
		if str(member.data.get("sheet", {}).get("id", "")) == hero_id:
			return str(member.data.name)
	for sheet in Roster.all():
		if sheet.id == hero_id:
			return sheet.name
	return "a hero"


func _ask_around(who: int) -> void:
	_asked_around = true
	var roll := await _dice.hero_test(who, "CHA (Oration)", Rumours.DC)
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
# --- Lifestyles: a Term in town ---

## Each hero's choice for the next Term, by party index: {id, stake (Trade), piece and price (a new craft)}.
var _life := {}


func _life_of(i: int) -> Dictionary:
	var town: String = _job("town")
	var choice: Dictionary = _life.get(i, _own_life(i))
	var sheet := _sheet_of(i)
	if not _life_open(choice.id) and not (choice.get("favour", false) and not _at_home()) or choice.id == "recovery" and sheet.injuries <= 0 \
			or choice.id == "estate" and not _estate_act_ok(choice) or _at_home() and choice.get("favour", false) \
			or choice.id == "faction_work" and not str(choice.get("faction", "")) in Run.buyers \
			or choice.id == "crafting" and (Lifestyles.craft_tier(sheet) <= 0 and not choice.has("enchant") and not choice.has("move") or sheet.crafting.is_empty() and not choice.has("piece")) \
			or choice.id == "alchemy" and (not Lifestyles.can_brew(Run.party[i].data, Run.party[i].case) or not choice.has("potion")) \
			or choice.id in ["trade", "smuggling"] and not int(choice.get("stake", 0)) in Lifestyles.stakes(town) \
			or choice.id == "patronage" and Run.limelight_of(i) < Run.patron_cost(i) \
			or choice.id == "inquisitor" and (not Lifestyles.inquisitor(sheet) or choice.way == "serve" and sheet.shut_out):
		choice = {"id": "rest"} if _at_home() else {"id": "work"}
	return choice


## What a companion does with a Term if nobody says otherwise: their own Alchemy, if they've the makings of
## something in the pack; otherwise Work. A hero a player drives waits to be told.
func _own_life(i: int) -> Dictionary:
	if _is_companion(i) and _life_open("alchemy"):
		var brew := Lifestyles.own_brew(Run.party[i].data, Run.party[i].case)
		if not brew.is_empty():
			return brew
	return {"id": "work"}


## Is this hero an AI companion: nobody at this table, or online, plays them.
func _is_companion(i: int) -> bool:
	if _level == null or i >= _level.heroes.size():
		return i >= Controls.local_seats().size()
	for p in _level.players:
		if p.own == _level.heroes[i]:
			return false
	return true


## A Lifestyle you can take here: in town by its Districts, at home by the Estate's buildings.
func _life_open(id: String) -> bool:
	if _at_home():
		return id in Estate.home_life(Run.estate)
	return Lifestyles.open_in(id, _job("town"))


func _life_heroes() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		if Run.party[i].alive and not Run.party[i].lost and Run.party[i].data.has("sheet"):
			out.append(i)
	return out


## What a hero's choice costs up front: the Lifestyle, a venture's stake, a new craft's materials.
func _life_cost(i: int) -> int:
	var choice := _life_of(i)
	var cost := Lifestyles.cost(choice.id, _job("town"))
	if choice.id == "rest" and (_trusted_here(i) or choice.get("favour", false)) or _at_home() and choice.id in ["rest", "recovery"]:
		cost = 0  # a Faction's hall, a friend's spare room, or your own roof
	if choice.id in ["trade", "smuggling"]:
		cost += int(choice.stake)
	if choice.id == "crafting" and _sheet_of(i).crafting.is_empty():
		if choice.has("move"):
			cost += int(choice.price)  # a quarter of the enchantment's price, in materials
		elif not choice.has("enchant"):  # an enchantment's material is in the pack already
			cost += maxi(int(choice.price) / 2 - int(choice.get("worth", 0)), 0)
	return cost


func _life_label(i: int) -> String:
	var choice := _life_of(i)
	var sheet := _sheet_of(i)
	var town: String = _job("town")
	match choice.id:
		"work":
			var skill := Lifestyles.best_skill(Run.party[i].data)
			return "Work, at %s (%s)" % [skill, Journey.range_text(Run.party[i].data, skill)]
		"trade":
			return "Trade, a venture of %d coin (%s)" % [choice.stake, Journey.range_text(Run.party[i].data, Lifestyles.TRADE_SKILL)]
		"crafting":
			if not sheet.crafting.is_empty():
				return "Crafting, the %s (%d of %d done)" % [sheet.crafting.name, sheet.crafting.progress, sheet.crafting.price]
			if choice.has("move"):
				return "Crafting, moving the %s out of the %s by hand (%d coin; %s)" % [Enchants.data(Enchants.of(choice.item)).name, choice.piece, int(choice.price),
					Journey.range_text(Run.party[i].data, Lifestyles.enchant_skill(Enchants.of(choice.item)))]
			if choice.has("enchant"):
				return "Crafting, laying %s in the %s with the %s" % [Enchants.data(choice.enchant).name, choice.piece, choice.material.name]
			if choice.has("material"):
				return "Crafting, a %s Affinity-made round the %s (materials %d coin)" % [choice.piece, choice.material.name, maxi(int(choice.price) / 2 - int(choice.worth), 0)]
			return "Crafting, a %s (materials %d coin)" % [choice.piece, int(choice.price) / 2]
		"alchemy":
			var r: Dictionary = Alchemy.POTIONS[choice.potion]
			var brewing: Dictionary = Run.party[i].get("brewing", {})
			var along := int(brewing.progress) if String(brewing.get("potion", "")) == String(choice.potion) else 0
			return "Alchemy, brewing %s%s (%s)%s" % [_brew_title(choice), " (%d of %d toward the next)" % [along, int(r.price)] if along > 0 else "",
				Journey.range_text(Run.party[i].data, Alchemy.SKILL), "  (their own idea)" if choice.get("own", false) else ""]
		"inquisitor":
			var skills := Lifestyles.SERVE_SKILLS if choice.way == "serve" else Lifestyles.ROB_SKILLS
			var skill := Lifestyles.better_of(Run.party[i].data, skills)
			return "Inquisitor, %s the network for %s (%s, %s)" % ["serving" if choice.way == "serve" else "robbing", Lifestyles.DROPS[choice.drop],
				skill, Journey.range_text(Run.party[i].data, skill)]
		"smuggling":
			var skill := Lifestyles.better_of(Run.party[i].data, Lifestyles.SMUGGLE_SKILLS)
			return "Smuggling, a load of %d coin (%s, %s)%s" % [choice.stake, skill, Journey.range_text(Run.party[i].data, skill), _favour_note(choice)]
		"prize_fighting":
			return "Prize Fighting (%d coin; a bout in the ring)" % Lifestyles.ENTRY
		"patronage":
			return "Patronage (%d Limelight; %s)%s" % [Run.patron_cost(i), Journey.range_text(Run.party[i].data, Lifestyles.PATRON_SKILL), _favour_note(choice)]
		"faction_work":
			var skill := Lifestyles.better_of(Run.party[i].data, _work_skills(choice.faction))
			return "Faction Work for %s, at %s (%s)" % [Factions.display_name(choice.faction), skill, Journey.range_text(Run.party[i].data, skill)]
		"devotion":
			return "Devotion (%d coin; %s)%s" % [Lifestyles.DONATION, Journey.range_text(Run.party[i].data, Lifestyles.DEVOTION_SKILL), _favour_note(choice)]
		"estate":
			return "Estate Management: %s" % choice.label
	var cost := _life_cost(i)
	return "%s%s%s" % [Lifestyles.DATA[choice.id].name, " (%d coin)" % cost if cost > 0 else "", _favour_note(choice)]


## The Influence the whole Term calls in.
func _term_favours() -> int:
	var owed := 0
	for i in _life_heroes():
		owed += _favour_cost(_life_of(i))
	return owed


func _shares_colour(i: int, faction: String) -> bool:
	var sheet: Dictionary = Run.party[i].data.sheet
	return Factions.DATA[faction].colour in [sheet.get("primary", ""), sheet.get("secondary", "")]


func _favour_note(choice: Dictionary) -> String:
	return ", on a favour (%d Influence)" % _favour_cost(choice) if choice.get("favour", false) else ""


## The Influence a hero's Term calls in: a free Peaceful Rest, or a District the town hasn't got.
func _favour_cost(choice: Dictionary) -> int:
	if not choice.get("favour", false):
		return 0
	return Lifestyles.FAVOUR_REST if choice.id == "rest" else Lifestyles.FAVOUR_DISTRICT


## Trusted by a Faction with a hall here: its halls give Peaceful Rest for nothing.
func _trusted_here(i: int) -> bool:
	return Run.buyers.any(func(b: String) -> bool: return Run.standing_of(i, b) >= Factions.TRUSTED)


func _work_skills(faction: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(Factions.DATA[faction].work)
	return out


func _terms(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("A Term is %d days %s, and each of you spends it one way. It's %s." % [Lifestyles.DAYS, _term_place(), Calendar.long_date(Run.day())])
	if Run.job == "taken":
		lines.append(_deadline_line())
	if Run.terms_spent >= Lifestyles.CALLS_AFTER:
		lines.append("The Bloom is calling. Every day more here is Dread %d for each of you in the next dungeon: %d so far." % [int(Lifestyles.CALL_DREAD), int(Run.called)])
	else:
		lines.append("Terms here since the road: %d. After %d, the Bloom calls: every day more becomes Dread in the next dungeon." % [Run.terms_spent, Lifestyles.CALLS_AFTER])
	var total := 0
	var heroes := _life_heroes()
	for i in heroes:
		total += _life_cost(i)
		var sheet := _sheet_of(i)
		if sheet.injuries > 0:
			lines.append("%s carries %d Injur%s: %d max HP and %d Exhaustion that only Recovery clears." % [sheet.name, sheet.injuries,
				"y" if sheet.injuries == 1 else "ies", sheet.injuries, sheet.injuries])
	for i in _masters():
		if _sheet_of(i).beast.is_empty():
			lines.append("%s has no beast: this Term raises a new hound." % _sheet_of(i).name)
	lines.append("You have %d coin." % Run.coins)
	var owed := _term_favours()
	if owed > 0:
		lines.append("Favours called in this Term: %d Influence, from whoever is best known (%d)." % [owed, Run.influence()])
	var entries: Array = []
	if heroes.is_empty():
		lines.append("Nobody here can spend a Term.")
	elif owed > Run.influence():
		lines.append("That's more favours than anyone here is owed.")
	elif total <= Run.coins:
		entries.append(["Spend the Term (%d coin)" % total, _spend_term])
	else:
		lines.append("That's %d coin up front. You have %d." % [total, Run.coins])
	for i in heroes:
		entries.append(["%s: %s" % [Run.party[i].data.name, _life_label(i)], _pick_life.bind(i)])
	if Run.household_on:
		entries.append(["Your Line", func() -> void: _your_line.call_deferred(), "Legacy, Scions, the Line's name, and retiring. Not a Term: any time in town."])
	entries.append(["Not now", func() -> void: pass])
	_ask("A Term %s" % _term_place(), lines, entries)


## "in Thornwick", or "at home".
func _term_place() -> String:
	return "at home" if _at_home() else "in %s" % _job("town")


func _pick_life(i: int) -> void:
	var town: String = _job("town")
	var sheet := _sheet_of(i)
	var data: Dictionary = Run.party[i].data
	var set_to := func(choice: Dictionary) -> void:
		_life[i] = choice
		_terms.call_deferred()
	var lines: Array[String] = ["How does %s spend the Term?" % sheet.name]
	var entries: Array = []
	for id: String in Lifestyles.ORDER:
		var text: String = Lifestyles.DATA[id].text
		match id:
			"devotion":
				text = text % [Lifestyles.BLESS_AT, Lifestyles.BLESS, Lifestyles.BLESS_HIGH, Lifestyles.BLESS_HIGH_AT, Lifestyles.LIFT_AT]
			"prize_fighting":
				text = text % Lifestyles.PURSE
			"patronage":
				text = text % Lifestyles.PATRON_COST
			"research":
				text = text % Lifestyles.RESEARCH_COST
		if _at_home() and not _life_open(id):
			continue  # nothing at home for it
		if not _at_home() and not Lifestyles.open_in(id, town):
			# Someone owes you: a Lifestyle this town has no District for.
			if id in Lifestyles.BY_FAVOUR and Run.influence() >= Lifestyles.FAVOUR_DISTRICT \
					and not (id == "patronage" and Run.limelight_of(i) < Run.patron_cost(i)):
				var cost := Lifestyles.cost(id, town)
				var label := "%s, on a favour (%d Influence%s): no %s here, but someone owes you. %s" % [Lifestyles.DATA[id].name,
					Lifestyles.FAVOUR_DISTRICT, ", %d coin" % cost if cost > 0 else "", Lifestyles.DATA[id].district, text]
				if id in ["trade", "smuggling"]:
					for stake in Lifestyles.stakes(town):
						entries.append(["%s, %s of %d coin: on a favour (%d Influence). %s" % [Lifestyles.DATA[id].name, "a venture" if id == "trade" else "a load",
							stake, Lifestyles.FAVOUR_DISTRICT, text], set_to.bind({"id": id, "stake": stake, "favour": true})])
				else:
					entries.append([label, set_to.bind({"id": id, "favour": true})])
			continue
		match id:
			"mentorship":
				var scion := Run.crew.scion_of(sheet.id)
				if scion.is_empty():
					continue
				if int(scion.level) >= Run.scion_cap(scion):
					lines.append("%s can't take %s further: a Scion stays under their hero's level, or a retired mentor's." % [sheet.name, scion.name])
					continue
				if Run.party[i].exp - Legacy.MENTOR_EXP < CharacterSheet.exp_for(sheet.level):
					lines.append("%s hasn't the Experience to spare for Mentorship: it takes %d past what their level needs." % [sheet.name, Legacy.MENTOR_EXP])
					continue
				entries.append(["Mentorship: raise %s to level %d" % [scion.name, int(scion.level) + 1], set_to.bind({"id": id}),
					"[color=#d8b65a]Mentorship[/color]\n%s\n%s has %d Experience; their level needs %d." % [text % Legacy.MENTOR_EXP, sheet.name, Run.party[i].exp, CharacterSheet.exp_for(sheet.level)]])
				continue
			"estate":
				var shrines: Array = []
				for act: Array in _estate_acts():
					if act[1].get("what", "") == "shrine":
						shrines.append(act)
						continue
					entries.append([act[0], set_to.bind(act[1]), act[2]])
				if not shrines.is_empty():  # twelve gods: chosen on a page of their own
					entries.append(["Estate Management: build a Shrine%s (choose its god)" % _project_cost(Estate.PROJECTS.shrine), func() -> void:
						var gods: Array = []
						for act: Array in shrines:
							gods.append([String(act[0]).trim_prefix("Estate Management: build a Shrine to "), set_to.bind(act[1]), act[2]])
						gods.append(["Back", _pick_life.bind(i)])
						_ask.call_deferred("A Shrine to which god?", ["The old gods give the months their names."] as Array[String], gods), shrines[0][2]])
				if _estate_acts().is_empty():
					lines.append("There's nothing to put in hand at the Estate: no Holdings to build or grow with, and no Followers to make Officers.")
				continue
			"rest":
				if _at_home():
					entries.append(["Peaceful Rest at home, free: %s" % text, set_to.bind({"id": id})])
					continue
				if _trusted_here(i):
					entries.append(["Peaceful Rest, free: a hall that trusts %s puts them up. %s" % [sheet.name, text], set_to.bind({"id": id})])
					continue
				entries.append(["Peaceful Rest (%d coin): %s" % [Lifestyles.cost(id, town), text], set_to.bind({"id": id})])
				if Run.influence() >= Lifestyles.FAVOUR_REST:
					entries.append(["Peaceful Rest, on a favour (%d Influence): a friend's spare room." % Lifestyles.FAVOUR_REST, set_to.bind({"id": id, "favour": true})])
			"faction_work":
				for buyer: String in Run.buyers:
					if Run.blacklisted(buyer) or Run.influence() <= Towns.SHUNNED:
						continue
					var skill := Lifestyles.better_of(data, _work_skills(buyer))
					var standing := Run.standing_of(i, buyer)
					var promoted := int(sheet.promotions.get(buyer, 0))
					entries.append(["Faction Work for %s: at %s (%s). %s, %s" % [Factions.display_name(buyer), skill, Journey.range_text(data, skill),
						sheet.name, Factions.rank(standing)], set_to.bind({"id": id, "faction": buyer}),
						("[color=#d8b65a]Faction Work[/color]\n%s\n\n%s is %s %s: %s\nPromotion: 1d4 against %d, +1 for every %d the result beats %d%s. Each Promotion raises Standing by 1." % [
							text, sheet.name, "an" if Factions.rank(standing)[0] in "AEIOU" else "a", Factions.rank(standing), Factions.GIVES[standing],
							Factions.promotion_dc(promoted), Factions.YIELD_PER, Factions.YIELD_FROM,
							", +1 for sharing its colour" if _shares_colour(i, buyer) else "" ] if standing < Factions.TOP else "%s is already an Officer." % sheet.name) + "\n\n" + Journey.range_detail(data, skill)])
			"devotion":
				entries.append(["Devotion, a donation of %d coin: %s. %s" % [Lifestyles.DONATION, Journey.range_text(data, Lifestyles.DEVOTION_SKILL), text],
					set_to.bind({"id": id}), Journey.range_detail(data, Lifestyles.DEVOTION_SKILL)])
			"prize_fighting":
				entries.append(["Prize Fighting (%d coin entry): a %d-coin purse. %s" % [Lifestyles.ENTRY,
					Lifestyles.purse(sheet.level, int(sheet.promotions.get(Lifestyles.FIGHT_KEY, 0))), text], set_to.bind({"id": id})])
			"patronage":
				if Run.limelight_of(i) < Run.patron_cost(i):
					lines.append("Patronage costs %d Limelight; %s has %d." % [Run.patron_cost(i), sheet.name, Run.limelight_of(i)])
					continue
				entries.append(["Patronage (%d Limelight): %s%s. %s" % [Run.patron_cost(i), Journey.range_text(data, Lifestyles.PATRON_SKILL),
					", as nobility of a Sworn House" if Run.patron_cost(i) < Lifestyles.PATRON_COST else "", text], set_to.bind({"id": id}), Journey.range_detail(data, Lifestyles.PATRON_SKILL)])
			"smuggling":
				var skill := Lifestyles.better_of(data, Lifestyles.SMUGGLE_SKILLS)
				for stake in Lifestyles.stakes(town):
					entries.append(["Smuggling, a load of %d coin: %s, %s. %s" % [stake, skill, Journey.range_text(data, skill), text], set_to.bind({"id": id, "stake": stake}), Journey.range_detail(data, skill)])
			"skulduggery", "research":
				var skill := Lifestyles.better_of(data, Lifestyles.SKULK_SKILLS if id == "skulduggery" else Lifestyles.RESEARCH_SKILLS)
				var cost := Lifestyles.cost(id, town)
				entries.append(["%s%s: %s, %s. %s" % [Lifestyles.DATA[id].name, " (%d coin)" % cost if cost > 0 else "", skill, Journey.range_text(data, skill), text],
					set_to.bind({"id": id}), Journey.range_detail(data, skill)])
			"work":
				var skill := Lifestyles.best_skill(data)
				entries.append(["Work with %s: %s. %s" % [skill, Journey.range_text(data, skill), text % Lifestyles.WORK_STEP], set_to.bind({"id": id}), Journey.range_detail(data, skill)])
			"recovery":
				if sheet.injuries > 0:
					entries.append(["Recovery (%s): %s" % ["free, at the Abbey" if _at_home() else "%d coin" % Lifestyles.cost(id, town), text], set_to.bind({"id": id})])
			"trade":
				for stake in Lifestyles.stakes(town):
					entries.append(["Trade, a venture of %d coin: %s. %s" % [stake, Journey.range_text(data, Lifestyles.TRADE_SKILL), text], set_to.bind({"id": id, "stake": stake}), Journey.range_detail(data, Lifestyles.TRADE_SKILL)])
			"crafting":
				if Lifestyles.craft_tier(sheet) <= 0:
					lines.append("%s isn't trained in %s, so can't take up Crafting." % [sheet.name, Lifestyles.CRAFT_SKILL])
				elif not sheet.crafting.is_empty():
					entries.append(["Crafting the %s: %d of %d done; %s" % [sheet.crafting.name, sheet.crafting.progress, sheet.crafting.price,
						Journey.range_text(data, Lifestyles.CRAFT_SKILL)], set_to.bind({"id": id}), Journey.range_detail(data, Lifestyles.CRAFT_SKILL)])
				else:
					entries.append(["Crafting a new piece: %s" % text, _pick_craft.bind(i)])
				if sheet.crafting.is_empty() and not _hand_enchants(i).is_empty():
					entries.append(["Lay an enchantment by hand: with an Affinity Material from the pack", _pick_hand_enchant.bind(i)])
				if sheet.crafting.is_empty() and not _hand_moves(i).is_empty():
					entries.append(["Move an enchantment by hand: from one piece to another", _pick_hand_move.bind(i)])
			"alchemy":
				if not Alchemy.trained(data):
					lines.append("%s isn't trained in %s, so can't take up Alchemy." % [sheet.name, Alchemy.SKILL])
				elif not Alchemy.has_kit(Run.party[i].case):
					lines.append("%s needs an Alchemy Kit in the pack to take up Alchemy." % sheet.name)
				else:
					entries.append(["Alchemy: choose what to brew. %s" % text, _pick_brew.bind(i)])
			"inquisitor":
				if not Lifestyles.inquisitor(sheet):
					continue
				lines.append("Dead Drops: %s knows how to tap the Amber Inquisition's hidden network of supplies and contacts. Whether they serve it or rob it is up to them." % sheet.name)
				for way: String in ["serve", "rob"]:
					if way == "serve" and sheet.shut_out:
						lines.append("The Inquisition caught %s robbing it, and won't have them serve again." % sheet.name)
						continue
					var skills := Lifestyles.SERVE_SKILLS if way == "serve" else Lifestyles.ROB_SKILLS
					var skill := Lifestyles.better_of(data, skills)
					var about := ("Serve: %s. Half the result in coin; at %d a drop is left for you; at %d a contact tells you something." % [skill,
						Lifestyles.DROP_AT, Lifestyles.CONTACT_AT]) if way == "serve" else ("Rob: %s. Under %d you're caught, and the watch comes; from 10 a drop; from %d its coin too; at %d double, and a Good Affinity Material. Caught, the Inquisition won't have you serve again." % [
						skill, Lifestyles.CAUGHT_UNDER, Lifestyles.ROB_COIN_AT, Lifestyles.ROB_RICH_AT])
					for drop: String in Lifestyles.DROPS:
						entries.append(["Inquisitor, %s for %s: %s, for %s" % [way, drop, Journey.range_text(data, skill), Lifestyles.DROPS[drop]],
							set_to.bind({"id": id, "way": way, "drop": drop}), "[color=#d8b65a]Inquisitor[/color]\n%s\n\n%s" % [about, Journey.range_detail(data, skill)]])
			_:
				var cost := Lifestyles.cost(id, town)
				entries.append(["%s%s: %s" % [Lifestyles.DATA[id].name, " (%d coin)" % cost if cost > 0 else "", text], set_to.bind({"id": id})])
	entries.append(["Back", _terms.bind("")])
	_ask("%s's Term" % sheet.name, lines, entries)


## Alchemy: what to brew this Term. Anything up to two levels past the hero's own.
func _pick_brew(i: int) -> void:
	var data: Dictionary = Run.party[i].data
	var pack: Backpack = Run.party[i].case
	var lines: Array[String] = ["Each Term adds %s result x %d coin of progress; every potion's price of it makes one, %d at most. Each takes a material (or a Batch) from %s's pack, the poorest that will do, or half its price in coin. Under %d, nothing, and a quarter of the price wasted. At %d, a dose more." % [
		Alchemy.SKILL, Lifestyles.CRAFT_PER, Lifestyles.BREW_MOST, data.name, Lifestyles.CRAFT_FAILS, Lifestyles.BREW_EXTRA],
		"A workshop makes potions a camp's fire can't, and some %d levels past %s's own." % [Lifestyles.BREW_ABOVE, data.name]]
	var lab := _lab_here()
	if lab:
		lines.append("At the Alchemist's Lab: the cauldron holds %d base, for troches, syringes, brewed oils and Potent brews." % int(Run.estate.get("base", 0)))
	var entries: Array = []
	for id in Lifestyles.term_potions(data, lab):
		var r: Dictionary = Alchemy.POTIONS[id]
		var kinds: Array = [""]
		if id == "resistance":
			kinds = ["Heat", "Cold", "Shock", "Toxic", "Soul", "Curse"]
		for type: String in kinds:
			var choice := {"id": "alchemy", "potion": id}
			if type:
				choice["resists"] = type
			var stuff := Alchemy.brew_from(id, pack.items(), type)
			entries.append(["%s (level %d, worth %d; %s)%s" % [_brew_title(choice), int(r.level), int(r.price),
				"from the %s" % stuff.name if not stuff.is_empty() else "%d coin of materials each" % (int(r.price) / 2),
				"  (only the Lab)" if r.has("base") else "  (only a workshop)" if r.get("term", false) else ""], func() -> void:
					if lab and Alchemy.drinkable(Alchemy.potion(id)) and not Alchemy.elixir(Alchemy.potion(id)):
						_pick_form.call_deferred(i, choice)
						return
					_life[i] = choice
					_terms.call_deferred(), "[color=#d8b65a]%s[/color]\n%s" % [_brew_title(choice), r.text]])
	entries.append(["Back", _pick_life.bind(i)])
	_ask("%s at the stills" % data.name, lines, entries)


func _brew_title(choice: Dictionary) -> String:
	var form := String(choice.get("form", ""))
	var potent := "Potent " if choice.get("potent", false) else ""
	if form:
		return potent + Alchemy.named(String(choice.potion), String(choice.get("resists", "")), form).replace("Tin of ", "Tins of ") + ("s" if form == "syringe" else "")
	if choice.potion == "resistance":
		return "%sDraughts of %s Resistance" % [potent, String(choice.get("resists", "Heat"))]
	return potent + ("%ss" % Alchemy.POTIONS[choice.potion].name if not String(Alchemy.POTIONS[choice.potion].name).ends_with("s") else String(Alchemy.POTIONS[choice.potion].name))


## At the Alchemist's Lab, with the Estate's cauldron.
func _lab_here() -> bool:
	return _at_home() and Estate.has(Run.estate, "alchemy_lab")


## At the Lab: brew it as a vial, a tin of troches or syringes, plain or Potent. Base comes out of the
## cauldron as each is made.
func _pick_form(i: int, choice: Dictionary) -> void:
	var base := int(Run.estate.get("base", 0))
	var id := String(choice.potion)
	var lines: Array[String] = ["The cauldron holds %d base. Each brew takes its form's base as it's made: troches %d, syringes %d, and %d more for a Potent one (half again as strong, or as long)." % [
		base, Alchemy.BASE.troche, Alchemy.BASE.syringe, Alchemy.BASE_POTENT],
		"A tin holds %d troches at half strength, and each extra dose a skilled hand gets is two troches. Syringes are a dose each, %d to a square, and take a moment to use." % [Alchemy.TROCHE_DOSES, Alchemy.SYRINGE_STACK]]
	var entries: Array = []
	for form: String in ["", "troche", "syringe"]:
		for potent: bool in [false, true]:
			var made := choice.duplicate()
			if form:
				made["form"] = form
			if potent:
				made["potent"] = true
			var need := Alchemy.base_for(id, form, potent)
			entries.append(["%s%s" % [_brew_title(made), " (%d base each)" % need if need > 0 else ""], func() -> void:
				_life[i] = made
				_terms.call_deferred(),
				"[color=#d8b65a]%s[/color]\n%s%s" % [_brew_title(made), Alchemy.POTIONS[id].text,
					"\nThe cauldron has only %d: there won't be enough for one." % base if need > base else ""]])
	entries.append(["Back", _pick_brew.bind(i)])
	_ask("%s at the cauldron" % Run.party[i].data.name, lines, entries)


## A Term of Alchemy: progress, then a potion for each price's worth, each from a material or coin.
## A player's own hero works the brew by hand at the bench (CraftStation): {} if nobody's there to play it
## (a companion, a guest online, or under a test), else the station's result.
func _at_the_bench(i: int, title: String, stuff: Dictionary, potion: Dictionary, form: String) -> Dictionary:
	if _is_companion(i) or not _dice.asking() or _ui == null:
		return {}
	var seats := Controls.seats
	var seat: Seat = seats[mini(i, seats.size() - 1)]
	if _level:
		for p in _level.players:
			if i < _level.heroes.size() and p.own == _level.heroes[i]:
				seat = p.seat
	if seat.is_remote():
		return {}
	var colour := ItemModel._affinity_colour(String(stuff.get("affinity", potion.get("affinity", ""))))
	var station := CraftStation.create(seat, title, stuff if not stuff.is_empty() else {"name": "Market materials"}, colour,
		_sheet_of(i).skill_tier(Alchemy.SKILL), form)
	var was_paused := get_tree().paused
	var hud_was := _hud != null and _hud.visible
	get_tree().paused = true
	if _hud:
		_hud.hide()
	var below: Array[Control] = []
	for child in _ui.get_children():
		if child is Control and child.visible:
			below.append(child)
			child.visible = false
	_ui.add_child(station)
	var result: Dictionary = await station.finished
	station.queue_free()
	for c in below:
		if is_instance_valid(c):
			c.visible = true
	if hud_was:
		_hud.show()
	get_tree().paused = was_paused
	return result


## " Worked by hand: Good (+1)." for a line, or "" if it was left to the dice.
static func _bench_note(work: Dictionary) -> String:
	if work.is_empty() or work.get("skipped", false):
		return ""
	return " Worked by hand: %s (%+d)." % [CraftStation.word_for(float(work.score)), int(work.bonus)]


func _alchemy_term(i: int, choice: Dictionary) -> String:
	var member: Dictionary = Run.party[i]
	var name: String = member.data.name
	var id := String(choice.potion)
	var resists := String(choice.get("resists", ""))
	var form := String(choice.get("form", ""))
	var potent := bool(choice.get("potent", false))
	var r: Dictionary = Alchemy.POTIONS[id]
	var price := int(r.price)
	var pack: Backpack = member.case
	var need := Alchemy.base_for(id, form, potent)
	var brewing: Dictionary = (member.get("brewing", {}) as Dictionary).duplicate()
	if String(brewing.get("potion", "")) != id or String(brewing.get("resists", "")) != resists:
		brewing = {"potion": id, "resists": resists, "progress": 0}
	var work := await _at_the_bench(i, "%s at the cauldron: %s" % [name, _brew_title(choice)], Alchemy.brew_from(id, pack.items(), resists), r,
		"elixir" if r.get("elixir", false) else form)
	if work.get("spoiled", false):
		var burnt := mini(price / 4, Run.coins)
		Run.coins -= burnt
		member["brewing"] = brewing
		return "%s lets the fire run too hot under the %s: it boils over and spoils, and %d coin of materials is wasted." % [name, _brew_title(choice), burnt]
	var roll := await _dice.hero_test(i, Alchemy.SKILL, Lifestyles.CRAFT_FAILS, false, false, int(work.get("bonus", 0)))
	if not roll[0]:
		var waste := mini(price / 4, Run.coins)
		Run.coins -= waste
		member["brewing"] = brewing
		return "%s spoils the work on the %s (%d): nothing made, and %d coin of materials wasted.%s" % [name, _brew_title(choice), roll[1], waste, _bench_note(work)]
	brewing.progress = int(brewing.progress) + int(roll[1]) * Lifestyles.CRAFT_PER
	var made: Array[String] = []
	var short := false
	var spent := 0
	var wagon := false
	var dry := false
	while int(brewing.progress) >= price and made.size() < Lifestyles.BREW_MOST:
		if need > 0 and (not _lab_here() or int(Run.estate.get("base", 0)) < need):
			dry = true  # the cauldron's run dry (or it's not to hand)
			break
		var stuff := Alchemy.brew_from(id, pack.items(), resists)
		if stuff.is_empty():
			if Run.coins < price / 2:
				short = true
				break
			Run.coins -= price / 2
			spent += price / 2
		else:
			pack.remove(stuff)
		if need > 0:
			Run.estate.base = int(Run.estate.get("base", 0)) - need
		var doses := Alchemy.doses(member.data) + (1 if made.is_empty() and int(roll[1]) >= Lifestyles.BREW_EXTRA else 0)
		var batch: Array[Dictionary] = []
		if r.get("elixir", false):  # a dose, two from an Expert's hand; an Amazing material makes it Potent
			var expert := CharacterSheet.from_dict(member.data.sheet).skill_tier(Alchemy.SKILL) >= 3
			form = "elixir"
			batch.append(Alchemy.made_from(id, stuff, 2 if expert else 1, "", potent or String(stuff.get("quality", "")) == "Amazing"))
		match form:
			"elixir":
				pass  # made above
			"troche":  # a tin of ten; each extra dose the hand gets is two troches
				batch.append(Alchemy.made_from(id, stuff, Alchemy.TROCHE_DOSES + 2 * (doses - Alchemy.dose_cap(member.data)), form, potent) if not stuff.is_empty() \
					else Alchemy.potion(id, resists, Alchemy.TROCHE_DOSES + 2 * (doses - Alchemy.dose_cap(member.data)), form, potent))
			"syringe":  # a dose each, stacked three to a square
				while doses > 0:
					var n := mini(doses, Alchemy.SYRINGE_STACK)
					batch.append(Alchemy.made_from(id, stuff, n, form, potent) if not stuff.is_empty() else Alchemy.potion(id, resists, n, form, potent))
					doses -= n
			_:
				batch.append(Alchemy.made_from(id, stuff, doses, "", potent) if not stuff.is_empty() else Alchemy.potion(id, resists, doses, "", potent))
		for potion in batch:
			if not Run.give(potion, i):
				Run.wagon.append(potion)
				wagon = true
		made.append(String(batch[0].name))
		brewing.progress = int(brewing.progress) - price
	member["brewing"] = brewing
	var line := "%s works the stills (%d)" % [name, roll[1]]
	if made.is_empty():
		line += ": %d of %d toward %s." % [int(brewing.progress), price, _brew_title(choice)] if not short and not dry else \
			": enough work for one, but the cauldron hasn't the %d base it wants." % need if dry else \
			": enough work for one, but no material in the pack and no coin for it."
		return line + _bench_note(work)
	var unit: String = {"": "a vial", "troche": "a tin", "syringe": "a stack", "elixir": "a vial"}[form] if made.size() == 1 else "%d %s" % [made.size(), {"": "vials", "troche": "tins", "syringe": "stacks", "elixir": "vials"}[form]]
	line += ": %s of %s" % [unit, made[0]]
	if spent > 0:
		line += " (%d coin of materials)" % spent
	line += "."
	if wagon:
		line += " Some wouldn't fit in the pack: they're in the wagon."
	if short:
		line += " There was work for more, but nothing left to make it from."
	if dry:
		line += " There was work for more, but the cauldron's run dry."
	if need > 0:
		line += " The cauldron has %d base left." % int(Run.estate.get("base", 0))
	if int(brewing.progress) > 0:
		line += " %d of %d toward the next." % [int(brewing.progress), price]
	return line + _bench_note(work)


## The enchantments this hero could lay by hand now: [item, id, material], in their own pack.
func _hand_enchants(i: int) -> Array:
	var out: Array = []
	var sheet := _sheet_of(i)
	var pack: Backpack = Run.party[i].case
	for item: Dictionary in pack.items():
		if item.kind != "gear":
			continue
		for id in Enchants.can_take(item):
			if id == "resistant" and String(item.get("resist", "")):
				continue
			if int(Enchants.data(id).tier) > Lifestyles.enchant_tier(sheet, Enchants.FOCUS.has(id)):
				continue
			var stuff := Lifestyles.enchant_material(id, pack.items())
			if not stuff.is_empty():
				out.append([item, id, stuff])
		var book := Enchants.codex_in(pack)  # a known one, for runes in place of the material
		for entry: String in book.get("known", []):
			var id := entry.get_slice(":", 0)
			if not id in Enchants.can_take(item) or id == "resistant" and String(item.get("resist", "")):
				continue
			if int(Enchants.data(id).tier) > Lifestyles.enchant_tier(sheet, Enchants.FOCUS.has(id)) or int(book.runes) < Enchants.runes_for(id):
				continue
			out.append([item, entry, book])
	return out


func _pick_hand_enchant(i: int) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = ["The enchantment's Affinity Material goes in (Simple wants Good, Advanced High, Elite Amazing), and the work is half its price: %s result x %d coin a Term (%s for a focus). Under %d, no progress." % [
		Lifestyles.CRAFT_SKILL, Lifestyles.CRAFT_PER, Lifestyles.FOCUS_SKILL, Lifestyles.CRAFT_FAILS],
		"%s can lay %s enchantments, and in a focus %s." % [sheet.name, ["no", "Simple", "Advanced", "Elite"][mini(Lifestyles.enchant_tier(sheet, false), 3)],
			["none", "Simple", "Advanced", "Elite"][mini(Lifestyles.enchant_tier(sheet, true), 3)]]]
	var entries: Array = []
	for row: Array in _hand_enchants(i):
		var item: Dictionary = row[0]
		var entry: String = row[1]
		var id := entry.get_slice(":", 0)
		var stuff: Dictionary = row[2]
		var codex: bool = stuff.get("kind", "") == "codex"
		var e := Enchants.data(id)
		var work := int(int(e.price) * Lifestyles.ENCHANT_SHARE)
		var resist := (entry.get_slice(":", 1) if codex else String(Alchemy.RESIST_BY.get(stuff.affinity, "Heat"))) if id == "resistant" else ""
		var said := String(Enchants.ARMOUR.resistant.text) % resist if id == "resistant" else String(e.text)
		var with := "%d runes from the Codex" % Enchants.runes_for(id) if codex else "the %s" % stuff.name
		entries.append(["%s in the %s, with %s (work %d). %s" % [e.name, Enchants.title(item), with, work, said], func() -> void:
			var choice := {"id": "crafting", "piece": String(item.name), "enchant": id, "resist": resist, "item": item, "material": stuff, "price": work}
			if codex:
				choice["runes"] = Enchants.runes_for(id)
			_life[i] = choice
			_terms.call_deferred()])
	entries.append(["Back", _pick_life.bind(i)])
	_ask("%s's enchanting" % sheet.name, lines, entries)


## Enchanted pieces this hero could move by hand: [item, other, to], any pack in the party.
func _hand_moves(i: int) -> Array:
	var out: Array = []
	var sheet := _sheet_of(i)
	for from in Run.party.size():
		if not Run.party[from].alive:
			continue
		for item: Dictionary in (Run.party[from].case as Backpack).items():
			var id := Enchants.of(item) if item.kind == "gear" and not Enchants.is_worn_item(String(item.name)) else ""
			if id.is_empty() or int(Enchants.data(id).tier) > Lifestyles.enchant_tier(sheet, Enchants.FOCUS.has(id)):
				continue
			for to in Run.party.size():
				if not Run.party[to].alive:
					continue
				for other: Dictionary in (Run.party[to].case as Backpack).items():
					if other != item and other.kind == "gear" and Enchants.room(other) and id != Enchants.of(other) and Enchants.fits(String(other.name), id):
						out.append([item, other, to, from])
	return out


func _pick_hand_move(i: int) -> void:
	var lines: Array[String] = ["A quarter of the enchantment's price in materials, and a Term's test: %d or more and it moves; from %d it moves, but the old piece breaks; under that, the materials are lost. The Workshops' enchanter does it for half the price, and never breaks anything." % [
		Lifestyles.MOVE_CLEAN, Lifestyles.CRAFT_FAILS]]
	var entries: Array = []
	for row: Array in _hand_moves(i):
		var item: Dictionary = row[0]
		var other: Dictionary = row[1]
		var id := Enchants.of(item)
		var price := int(int(Enchants.data(id).price) * Lifestyles.MOVE_SHARE)
		entries.append(["The %s from %s's %s into %s's %s (%d coin)" % [Enchants.data(id).name, Run.party[row[3]].data.name, item.name,
			Run.party[row[2]].data.name, Enchants.title(other), price], func() -> void:
				_life[i] = {"id": "crafting", "piece": String(item.name), "move": true, "item": item, "other": other, "from": int(row[3]), "to": int(row[2]), "price": price}
				_terms.call_deferred()])
	entries.append(["Back", _pick_life.bind(i)])
	_ask("%s moves an enchantment" % _sheet_of(i).name, lines, entries)


## A piece from the hero's own catalogues, up to what their Crafting allows.
func _pick_craft(i: int) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = ["Materials cost half the piece's price, paid when the work starts. Each Term adds %s result x %d coin of progress towards the price; under %d, nothing, and another quarter of the price in materials." % [
		Lifestyles.CRAFT_SKILL, Lifestyles.CRAFT_PER, Lifestyles.CRAFT_FAILS]]
	lines.append("%s can make %s pieces." % [sheet.name, "Simple and Advanced" if Lifestyles.craft_tier(sheet) >= 2 else "Simple"])
	var entries: Array = []
	for piece: Dictionary in Catalog.for_sale([sheet.job], Lifestyles.craft_tier(sheet)):
		var price := int(piece.entry.price)
		entries.append(["%s (price %d, materials %d). %s" % [piece.name, price, price / 2, Items.gear_line(piece.name)], func() -> void:
			_life[i] = {"id": "crafting", "piece": piece.name, "price": price}
			_terms.call_deferred()])
		var stuff := Lifestyles.affinity_material(piece.name, (Run.party[i].case as Backpack).items())
		if not stuff.is_empty():
			var worth := Treasure.base_price(String(stuff.quality))
			entries.append(["%s, Affinity-made round the %s (materials %d, work %d): it takes two enchantments%s" % [piece.name, stuff.name, maxi(price / 2 - worth, 0),
				maxi(price, worth), ". The material is worth more than this piece's materials" if worth > price / 2 else ""], func() -> void:
				_life[i] = {"id": "crafting", "piece": piece.name, "price": price, "material": stuff, "worth": worth}
				_terms.call_deferred()])
	entries.append(["Back", _pick_life.bind(i)])
	_ask("%s at the bench" % sheet.name, lines, entries)


func _spend_term() -> void:
	var heroes := _life_heroes()
	var total := 0
	for i in heroes:
		total += _life_cost(i)
	if total > Run.coins:
		_terms.call_deferred("You can't pay for that.")
		return
	if not Run.spend_influence(_term_favours()):
		_terms.call_deferred("Nobody here owes you that much.")
		return
	Run.coins -= total
	_bouts.clear()
	_fighting.assign(heroes.filter(func(i: int) -> bool: return _life_of(i).id == "prize_fighting"))
	if not _fighting.is_empty() and _level is TownLevel and (_level as TownLevel).tiles[0].node.has_node("Ring"):
		resume()
		_next_bout.call_deferred()  # the bouts, fought for real, then the Term's summary
		return
	_fighting.clear()
	_term_passes()


# --- The Arena's bouts, in the middle of a Term ---

## Heroes still to fight this Term, and how each bout went: {hero: {"won", "clean"}}.
var _fighting: Array[int] = []
var _bouts := {}
## Seconds between one bout's end and the next.
const BOUT_GAP := 2.5


func _next_bout() -> void:
	var level := _level as TownLevel
	while not _fighting.is_empty():
		var i: int = _fighting.pop_front()
		if level and i < level.heroes.size() and level.heroes[i].is_up():
			level.start_bout(level.heroes[i])
			return
	_term_passes()


## A bout is over. The next, after a breath, or the Term goes on.
func _bout_over(hero: Fighter, won: bool) -> void:
	var level := _level as TownLevel
	var i := level.heroes.find(hero) if level else -1
	if i >= 0:
		_bouts[i] = {"won": won, "clean": won and hero.hp > hero.max_hp * 0.5}
	await get_tree().create_timer(BOUT_GAP).timeout
	_next_bout()


func _bouts_on() -> bool:
	return _level is TownLevel and (_level as TownLevel).bout != null or not _fighting.is_empty()


func _term_passes() -> void:
	var heroes := _life_heroes()
	Run.watch += Run.WATCHES_A_DAY * Lifestyles.DAYS
	Run.rests += 1  # five days and nights
	var lines: Array[String] = ["%d days pass %s. It's %s." % [Lifestyles.DAYS, _term_place(), Calendar.long_date(Run.day())]]
	for i in heroes:
		lines.append_array(await _live(i, _life_of(i)))
	Run.run_estate()
	if _at_home():
		for line: String in Run.estate.get("news", []):
			lines.append(line)
		Run.estate.news = []
	_bouts.clear()
	if not _at_home():
		Run.board_term()  # an old notice down, a new one up
	lines.append_array(_raise_hounds())
	lines.append_array(Run.crew.pay_wages())
	lines.append_array(_debt_term())
	var calling := Run.town_days(Lifestyles.DAYS, true)
	if calling > 0.0:
		lines.append("The Bloom is calling, and you're still here: Dread %d each when you reach the next dungeon." % int(Run.called))
	elif Run.terms_spent == Lifestyles.CALLS_AFTER:
		lines.append("That's %d Terms in town. Stay longer and the Bloom will call." % Lifestyles.CALLS_AFTER)
	if Run.job == "taken":
		lines.append(_deadline_line() if Run.days_left() > 0 else "The deadline has passed.")
	lines.append_array(Run.collect_commissions())
	lines.append("You have %d coin." % Run.coins)
	if not _term_crime.is_empty():
		var crime := _term_crime
		_term_crime = []
		_ask("A Term %s" % _term_place(), lines, [["The watch is at the door", func() -> void: _crime.call_deferred(crime[0], crime[1])]],
			func() -> void: _crime(crime[0], crime[1]))
		return
	var back := enter_estate if _at_home() else enter_town
	_autosave("estate" if _at_home() else "town")  # every Term's end, its Lifestyles done
	_ask("A Term %s" % _term_place(), lines, [["Spend another Term", _terms.bind("")], ["Go on", func() -> void: back.call_deferred()]],
		func() -> void: back.call())


## One hero's Term. Lines to tell.
func _live(i: int, choice: Dictionary) -> Array[String]:
	var member: Dictionary = Run.party[i]
	var name: String = member.data.name
	var town: String = _job("town")
	var lines: Array[String] = []
	match choice.id:
		"work":
			var skill := Lifestyles.best_skill(member.data)
			var roll := await _dice.hero_test(i, skill, 0)
			var pay := maxi(int(roll[1]), 0) + Lifestyles.WORK_STEP * (Lifestyles.step(town) - 1)
			Run.coins += pay
			lines.append("%s works, at %s (%d): %d coin." % [name, skill, roll[1], pay])
		"rest":
			_rested(i)
			lines.append("%s rests. Wounds and ordinary Exhaustion are gone." % name)
		"recovery":
			_rested(i)
			var dice := 1
			if Towns.has_district(town, "Temple") or _at_home():  # the Temple's or the Abbey's free Caretaker
				var care := _dice.roll_dice("%s: the priest's INT (Medicine)" % name, 20, 1, Lifestyles.CARE_SKILL)
				dice += Lifestyles.care_dice(care)
				lines.append("A priest of the Temple tends %s (%d): %d more d4." % [name, care, Lifestyles.care_dice(care)])
			var healed := mini(_dice.roll_dice("%s: Recovery" % name, 4, dice), _sheet_of(i).injuries)
			_injure(i, -healed)
			var left := _sheet_of(i).injuries
			lines.append("%s recovers %d Injur%s%s." % [name, healed, "y" if healed == 1 else "ies", ", and is whole again" if left == 0 else "; %d still to mend" % left])
		"estate":
			lines.append_array(_manage(i, choice))
		"mentorship":
			lines.append(_mentor(i))
		"faction_work":
			lines.append_array(await _faction_work(i, String(choice.faction)))
		"devotion":
			lines.append_array(await _devotion(i))
			if _at_home() and String(Run.estate.get("shrine", "")) != "":
				member.favour = Run.estate.shrine
				lines.append("%s prays at the Shrine to %s, and carries the god's favour into the next dungeon." % [name, Run.estate.shrine])
		"prize_fighting":
			lines.append_array(await _prize_fight(i))
		"patronage":
			Run.set_limelight(i, Run.limelight_of(i) - Run.patron_cost(i))
			var roll := await _dice.hero_test(i, Lifestyles.PATRON_SKILL, Lifestyles.PATRON_TWO)
			var gained := Lifestyles.patron_influence(int(roll[1]))
			Run.add_influence(i, gained)
			lines.append("%s dines and hunts with the people who run %s (%d): %s" % [name, town, roll[1],
				"Influence +%d." % gained if gained > 0 else ("they offend someone who matters. Influence -1." if gained < 0 else "pleasant, and no more.")])
		"smuggling":
			var stake := int(choice.stake)
			var skill := Lifestyles.better_of(member.data, Lifestyles.SMUGGLE_SKILLS)
			var roll := await _dice.hero_test(i, skill, Lifestyles.SMUGGLE_CAUGHT)
			if int(roll[1]) < Lifestyles.SMUGGLE_CAUGHT:
				Run.add_influence(i, -Lifestyles.SMUGGLE_SHAME)
				lines.append("%s is caught with the load (%s, %d): the %d coin is gone, and Influence -%d." % [name, skill, roll[1], stake, Lifestyles.SMUGGLE_SHAME])
			else:
				var back := Lifestyles.smuggle_return(stake, int(roll[1]))
				Run.coins += back
				lines.append("%s moves a load of %d coin past the House's eyes (%s, %d): it comes back as %d." % [name, stake, skill, roll[1], back])
		"skulduggery":
			lines.append_array(await _skulduggery(i))
		"research":
			lines.append_array(await _research(i))
		"carousing":
			var roll := await _dice.hero_test(i, Lifestyles.CAROUSE_SKILL, Lifestyles.CAROUSE_ONE)
			var gained := Lifestyles.carouse_influence(int(roll[1]))
			if gained > 0:
				Run.add_influence(i, gained)
				lines.append("%s is the life of every night (%d): Influence +%d." % [name, roll[1], gained])
			else:
				lines.append("%s drinks and sings, and nobody much remembers it (%d)." % [name, roll[1]])
			lines.append(_night_out(i))
		"trade":
			var stake := int(choice.stake)
			var roll := await _dice.hero_test(i, Lifestyles.TRADE_SKILL, 10)
			var back := Lifestyles.trade_return(stake, int(roll[1]))
			Run.coins += back
			lines.append("%s's venture of %d coin (%d) comes back as %d." % [name, stake, roll[1], back])
		"crafting":
			lines.append(await _craft(i, choice))
		"alchemy":
			lines.append(await _alchemy_term(i, choice))
		"inquisitor":
			lines.append_array(await _inquisitor(i, choice))
	return lines


## A Term of a Faction's work: half the better skill's result in coin, the roll again for each Promotion won in it
## (keeping the best), then a Promotion roll.
func _faction_work(i: int, faction: String) -> Array[String]:
	var name: String = Run.party[i].data.name
	var skill := Lifestyles.better_of(Run.party[i].data, _work_skills(faction))
	var promoted := int(Run.party[i].data.sheet.get("promotions", {}).get(faction, 0))
	var best := -INF
	for n in 1 + promoted:  # a Bonus Yield for each Promotion
		best = maxf(best, float((await _dice.hero_test(i, skill, Factions.YIELD_FROM))[1]))
	var result := int(best)
	var pay := floori(maxi(result, 0) * Factions.WORK_SHARE)
	Run.coins += pay
	var lines: Array[String] = ["%s works for %s (%s, %d): %d coin." % [name, Factions.display_name(faction), skill, result, pay]]
	lines.append(_promotion(i, faction, Factions.promotion_bonus(result, _shares_colour(i, faction))))
	return lines


## A Promotion roll in a Faction's work: 1d4 + bonus against its DC. Won, Standing rises. A line saying how it went.
func _promotion(i: int, faction: String, bonus: int) -> String:
	var name: String = Run.party[i].data.name
	if Run.standing_of(i, faction) >= Factions.TOP:
		return "%s is already one of its Officers." % name
	var sheet: Dictionary = Run.party[i].data.sheet
	var held: Dictionary = sheet.get("promotions", {}).duplicate()
	var dc := Factions.promotion_dc(int(held.get(faction, 0)))
	var roll := _dice.roll_dice("%s: Promotion (DC %d)" % [name, dc], Factions.PROMOTE_DIE, 1, bonus)
	if roll < dc:
		return "No Promotion this time (%d against %d)." % [roll, dc]
	held[faction] = int(held.get(faction, 0)) + 1
	sheet.promotions = held
	var now := Run.add_standing(i, faction, 1)
	return " ".join(["%s is promoted (%d against %d): %s of %s now. %s" % [name, roll, dc, Factions.rank(now), Factions.display_name(faction), Factions.GIVES[now]]]
		+ Run.legacy_news())


## Devotion: blessed for the next dungeon, and at a high enough result a curse lifted.
func _devotion(i: int) -> Array[String]:
	var member: Dictionary = Run.party[i]
	var name: String = member.data.name
	var roll := await _dice.hero_test(i, Lifestyles.DEVOTION_SKILL, Lifestyles.BLESS_AT)
	var result := int(roll[1])
	var lines: Array[String] = []
	var blessing := Lifestyles.blessing(result)
	if blessing > 0:
		member.blessed = maxi(int(member.get("blessed", 0)), blessing)
		lines.append("%s prays and serves (%d), and goes into the next dungeon blessed: the first %d Dread there passes them by." % [name, result, blessing])
	else:
		lines.append("%s prays and serves (%d), and feels no answer." % [name, result])
	var ill := String(member.get("disease", ""))
	if result >= Lifestyles.LIFT_AT and ill and Disease.is_curse(ill):
		member.disease = ""
		lines.append("The priests lift %s from %s." % [Disease.name_of(ill), name])
	return lines


## Prize Fighting: the bout fought in the ring if there was one, or the wiki's roll if not. Lines saying how it went.
func _prize_fight(i: int) -> Array[String]:
	var name: String = Run.party[i].data.name
	var sheet: Dictionary = Run.party[i].data.sheet
	var won := false
	var clean := false
	if _bouts.has(i):
		won = _bouts[i].won
		clean = _bouts[i].clean
	else:
		var skill := Lifestyles.better_of(Run.party[i].data, ["STR (Athletics)", "DEX (Agility)"] as Array[String])
		var roll := await _dice.hero_test(i, skill, 15)
		if int(roll[1]) >= 10 and int(roll[1]) < 15:
			return ["%s fights to a draw in the ring (%s, %d): no purse, and no harm done." % [name, skill, roll[1]]] as Array[String]
		won = int(roll[1]) >= 15
		clean = int(roll[1]) >= 20
	if not won:
		_injure(i, 1)
		return ["%s is beaten in the ring, and takes an Injury." % name] as Array[String]
	var promoted := int(sheet.get("promotions", {}).get(Lifestyles.FIGHT_KEY, 0))
	var purse := Lifestyles.purse(int(sheet.get("level", 1)), promoted)
	Run.coins += purse
	Run.set_limelight(i, Run.limelight_of(i) + 1)
	var lines: Array[String] = ["%s wins in the ring: a purse of %d coin, and Limelight +1." % [name, purse]]
	var dc := Factions.promotion_dc(promoted)
	var roll := _dice.roll_dice("%s: Promotion in the Arena (DC %d)" % [name, dc], Factions.PROMOTE_DIE, 1, int(clean))
	if roll >= dc:
		var held: Dictionary = sheet.get("promotions", {}).duplicate()
		held[Lifestyles.FIGHT_KEY] = promoted + 1
		sheet.promotions = held
		lines.append("The crowd chants %s's name: a Promotion (%d against %d). The purses grow." % [name, roll, dc])
	return lines


## Skulduggery: a secret at 15, Influence too at 20; under 10, someone notices.
func _skulduggery(i: int) -> Array[String]:
	var name: String = Run.party[i].data.name
	var skill := Lifestyles.better_of(Run.party[i].data, Lifestyles.SKULK_SKILLS)
	var roll := await _dice.hero_test(i, skill, Lifestyles.SECRET_AT)
	var result := int(roll[1])
	if result < Lifestyles.NOTICED_UNDER:
		Run.add_influence(i, -1)
		return ["%s listens at the wrong door (%s, %d), and someone notices. Influence -1." % [name, skill, result]] as Array[String]
	if result < Lifestyles.SECRET_AT:
		return ["%s spends the Term in the Undercity's alleys (%s, %d), and learns nothing worth selling." % [name, skill, result]] as Array[String]
	var about: Array = Run.buyers.map(Factions.display_name)
	var house := str(Towns.DATA.get(_job("town"), {}).get("house", ""))
	if house:
		about.append("House " + house)
	var text: String = Lifestyles.SECRETS[_dice.rng.randi_range(0, Lifestyles.SECRETS.size() - 1)] % _cap(about[_dice.rng.randi_range(0, about.size() - 1)])
	Run.secrets.append({"town": _job("town"), "text": text})
	var lines: Array[String] = ["%s learns a secret (%s, %d): %s" % [name, skill, result, text]]
	if result >= Lifestyles.SKULK_INFLUENCE_AT:
		Run.add_influence(i, 1)
		lines.append("And who owes whom: Influence +1.")
	return lines


## Research: for every 5 over 10, a true word about the job, or an Enigma or Vestige studied up a quality.
func _research(i: int) -> Array[String]:
	var name: String = Run.party[i].data.name
	var skill := Lifestyles.better_of(Run.party[i].data, Lifestyles.RESEARCH_SKILLS)
	var roll := await _dice.hero_test(i, skill, Lifestyles.RESEARCH_FROM + Lifestyles.RESEARCH_PER)
	var lines: Array[String] = ["%s reads in the Library (%s, %d)." % [name, skill, roll[1]]]
	for n in Lifestyles.findings(int(roll[1])):
		if not Rumours.unheard(Run.contract, Run.rumours).is_empty():
			_hear(1)
			lines.append("The scholars know of %s: \"%s\"" % [_job("place"), Rumours.DATA[Run.contract][Run.rumours[-1]].text])
			continue
		var studied := _study()
		if studied.is_empty():
			break
		lines.append(studied)
	if lines.size() == 1:
		lines.append("Nothing that helps.")
	return lines


## The least of the Enigmas and Vestiges carried, a quality better. A line, or "" if there's nothing to study.
func _study() -> String:
	var tops := Treasure.QUALITIES.find(Lifestyles.STUDY_TOP)
	var pick: Dictionary = {}
	for find: Dictionary in Run.finds:
		var q := Treasure.QUALITIES.find(str(find.get("quality", "")))
		if find.get("type", "") in Lifestyles.STUDIED and q >= 0 and q < tops and (pick.is_empty() or q < Treasure.QUALITIES.find(str(pick.quality))):
			pick = find
	if pick.is_empty():
		return ""
	var was := str(pick.quality)
	pick.quality = Treasure.QUALITIES[Treasure.QUALITIES.find(was) + 1]
	return "Studied, the %s turns out to be worth more: %s, not %s." % [pick.name, pick.quality, was]


# --- The city's districts ---

func _library() -> void:
	var lines: Array[String] = ["Archives, colleges and scribes. Research here is a Term's work (%d coin): for every 5 over 10 on INT (Knowledge), something true about %s, or an Enigma or Vestige you carry studied up a quality." % [
		Lifestyles.RESEARCH_COST, _job("place")]]
	lines.append("Scholars and fencing masters will train you here as well as at the inn.")
	_ask("The Library", lines, [["Train", _train], ["Leave", func() -> void: pass]])


func _noble(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var house := str(Towns.DATA.get(_job("town"), {}).get("house", ""))
	lines.append("The manor of House %s, behind its low red wall. Patronage is a Term's work: dinners, hunts and favours for %d Limelight, CHA (Poise) for Influence." % [
		house, Lifestyles.PATRON_COST] if house else "The manor houses of the people who run %s." % _job("town"))
	lines.append(_standing_line())
	var entries: Array = []
	for secret: Dictionary in Run.secrets_here():
		var worth := Lifestyles.SECRET_INFLUENCE * (Estate.GREAT_SECRET if secret.get("great", false) else 1)
		entries.append(["Let a secret slip to the right ear (Influence +%d): %s" % [worth, secret.text], func() -> void:
			Run.secrets.erase(secret)
			Run.add_influence(Run.lead, worth)
			_noble.call_deferred("Someone powerful owes %s now: Influence +%d." % [Run.party[Run.lead].data.name, worth])])
	entries.append(["Leave", func() -> void: pass])
	_ask("The Noble Quarter", lines, entries)


func _arena() -> void:
	var lines: Array[String] = ["Fighting pits, bookmakers and crowds. Prize Fighting is a Term's work: %d coin to enter, and when the Term is spent each fighter steps into the ring against a pit fighter, who yields at half his health." % Lifestyles.ENTRY]
	for i in _life_heroes():
		var sheet: Dictionary = Run.party[i].data.sheet
		lines.append("%s: a purse of %d if they win; an Injury if they're beaten." % [Run.party[i].data.name,
			Lifestyles.purse(int(sheet.get("level", 1)), int(sheet.get("promotions", {}).get(Lifestyles.FIGHT_KEY, 0)))])
	_ask("The Arena", lines, [["Leave", func() -> void: pass]])


func _undercity(note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Fences, gangs and everything the Houses ban. Smuggling and Skulduggery are a Term's work. The fence takes any Treasure at the Reduced Price, and asks nothing.")
	var entries: Array = [["Sell to the fence", _trade.bind(Factions.FENCE, "")]]
	var price := Lifestyles.SECRET_COIN * Lifestyles.step(_job("town"))
	for secret: Dictionary in Run.secrets_here():
		var paid := price * (Estate.GREAT_SECRET if secret.get("great", false) else 1)
		entries.append(["Sell a secret (%d coin): %s" % [paid, secret.text], func() -> void:
			Run.secrets.erase(secret)
			Run.coins += paid
			Sfx.play("coin")
			_undercity.call_deferred("Sold, for %d coin." % paid)])
	entries.append(["Leave", func() -> void: pass])
	_ask("The Undercity", lines, entries)


## Caught robbing the Inquisition during a Term: the watch comes once the Term is told. [line, worth], or [].
var _term_crime: Array = []


## Dead Drops: serving the Amber Inquisition's network, or robbing it.
func _inquisitor(i: int, choice: Dictionary) -> Array[String]:
	var name: String = Run.party[i].data.name
	var serve: bool = choice.way == "serve"
	var skill := Lifestyles.better_of(Run.party[i].data, Lifestyles.SERVE_SKILLS if serve else Lifestyles.ROB_SKILLS)
	var roll := await _dice.hero_test(i, skill, Lifestyles.DROP_AT if serve else Lifestyles.CAUGHT_UNDER)
	var result := int(roll[1])
	var lines: Array[String] = []
	if serve:
		var pay := maxi(result, 0) / 2
		Run.coins += pay
		lines.append("%s runs errands for the Amber Inquisition (%s, %d): %d coin." % [name, skill, result, pay])
		if result >= Lifestyles.DROP_AT:
			lines.append("A drop is left where only %s would look: %s" % [name, _drop(String(choice.drop))])
		if result >= Lifestyles.CONTACT_AT:
			lines.append("A contact talks. %s" % (_hear(1) if not Rumours.unheard(Run.contract, Run.rumours).is_empty() else "Nothing you hadn't heard."))
		return lines
	if result < Lifestyles.CAUGHT_UNDER:
		var sheet := _sheet_of(i)
		sheet.shut_out = true
		_set_sheet(i, sheet)
		_term_crime = ["%s is caught at an Inquisition drop that wasn't theirs to open (%s, %d). The Inquisition won't forget it." % [name, skill, result], Lifestyles.ROB_WORTH]
		lines.append(_term_crime[0])
		return lines
	lines.append("%s robs the Amber Inquisition's drops (%s, %d): %s" % [name, skill, result, _drop(String(choice.drop))])
	if result >= Lifestyles.ROB_COIN_AT:
		var coin := result * (2 if result >= Lifestyles.ROB_RICH_AT else 1)
		Run.coins += coin
		lines.append("And %d coin from a strongbox." % coin)
	if result >= Lifestyles.ROB_RICH_AT:
		var kinds := Alchemy.AFFINITIES.keys()
		var stuff := Alchemy.material(String(kinds[_dice.rng.randi_range(0, kinds.size() - 1)]), "Good")
		lines.append("And %s from the Inquisition's stores%s." % [stuff.name, "" if _spread(stuff) >= 0 else ", left behind for want of room"])
	return lines


## An Inquisition drop: what was asked for. A line saying where it went.
func _drop(kind: String) -> String:
	match kind:
		"supplies":
			if Run.journey:
				Run.journey.supplies += 50
			else:
				Run.extra_supplies += 50
			return "50 Camp Supplies, for the wagon."
		"light":
			var kept := 0
			for n in TORCH_BUNDLE:
				kept += int(_spread({"kind": "torch"}) >= 0)
			for n in 2:
				kept += int(_spread({"kind": "oil"}) >= 0)
			Run.light_up()
			return "a bundle of torches and 2 flasks of oil%s." % ("" if kept == TORCH_BUNDLE + 2 else ", some left behind for want of room")
		"potions":
			var kept := Alchemy.add_doses(Run.party, "minor_healing", 2)
			return "%d dose%s of Minor Healing%s." % [kept, "" if kept == 1 else "s", "" if kept == 2 else ", one left behind for want of room"]
	return ""


## Wounds and ordinary Exhaustion go; Injuries stay.
func _rested(i: int) -> void:
	var member: Dictionary = Run.party[i]
	member.hp = float(member.data.hp)
	member.exhaustion = Run.lasting(member.data)
	member.drained = 0.0
	member.erase("beast_hp")


## Injuries gained (or, negative, mended): max HP and the Exhaustion floor follow.
func _injure(i: int, points: int) -> void:
	var member: Dictionary = Run.party[i]
	var sheet := _sheet_of(i)
	var before := sheet.injuries
	sheet.injuries = maxi(before + points, 0)
	var hp := float(member.hp)
	_set_sheet(i, sheet)
	member.hp = minf(hp, float(member.data.hp))
	member.exhaustion = clampf(float(member.exhaustion) + (sheet.injuries - before), Run.lasting(member.data), Fighter.MAX_STRAIN)


## Carousing's d6: whatever the nights bring.
func _night_out(i: int) -> String:
	var name: String = Run.party[i].data.name
	match _dice.roll_dice("%s: the nights" % name, 6):
		1:
			var points := maxi(_dice.roll_dice("%s: the brawl" % name, 4, 1, -1), 0)
			if points == 0:
				return "A brawl breaks out, and %s walks away from it with bruises." % name
			_injure(i, points)
			return "A brawl breaks out. %s takes %d Injur%s." % [name, points, "y" if points == 1 else "ies"]
		2:
			var lost := mini(_dice.roll_dice("%s: the purse" % name, 6) * 5, Run.coins)
			Run.coins -= lost
			return "%s wakes with a lighter purse: %d coin gone." % [name, lost]
		3:
			if Rumours.unheard(Run.contract, Run.rumours).is_empty():
				return "%s hears plenty of talk, none of it new." % name
			return "%s hears something over the cups. %s" % [name, _hear(1)]
		4:
			Run.add_influence(i, 1)
			return "%s makes a friend worth having: Influence +1." % name
		5:
			Run.add_influence(i, 1)  # no other work in town yet: a job offered becomes a friend
			return "Someone wants to hire %s, but there's no other work here yet. They'll remember the name: Influence +1." % name
	Run.party[i].undrained = true
	return "%s is the talk of %s: their Limelight won't fade when you next leave." % [name, _job("town")]


## A Term at the bench: progress towards the price, or materials wasted. Done, it goes in the pack.
func _craft(i: int, choice: Dictionary) -> String:
	var name: String = Run.party[i].data.name
	var bench: Dictionary = (Run.party[i].data.sheet.get("crafting", {}) as Dictionary).duplicate()
	var pack: Backpack = Run.party[i].case
	if bench.is_empty() and choice.has("move"):
		return await _move_by_hand(i, choice)
	if bench.is_empty():
		bench = {"name": choice.piece, "price": int(choice.price), "progress": 0}  # materials paid up front
		if choice.has("runes"):  # laid from the Codex: its runes, not a material
			var book: Dictionary = choice.material
			if not pack.holds(book) or int(book.get("runes", 0)) < int(choice.runes):
				_life[i] = {"id": "work"}
				return "%s goes to the bench, but the Codex hasn't the %d runes: nothing done." % [name, int(choice.runes)]
			book["runes"] = int(book.runes) - int(choice.runes)
			bench["enchant"] = String(choice.enchant)
			bench["resist"] = String(choice.resist)
		elif choice.has("material") or choice.has("enchant"):
			if not pack.remove(choice.material):
				_life[i] = {"id": "work"}
				return "%s goes to the bench, but the %s isn't in the pack any more: nothing done." % [name, choice.material.name]
			if choice.has("enchant"):
				bench["enchant"] = String(choice.enchant)
				bench["resist"] = String(choice.resist)
			else:
				bench["affinity_made"] = true
				bench.price = maxi(int(bench.price), int(choice.worth))  # never less work than the material's worth
	var skill := Lifestyles.enchant_skill(String(bench.enchant)) if bench.has("enchant") else Lifestyles.CRAFT_SKILL
	var roll := await _dice.hero_test(i, skill, Lifestyles.CRAFT_FAILS)
	var line := ""
	if not roll[0] and bench.has("enchant"):
		line = "%s can't make the %s take in the %s (%d): no progress." % [name, Enchants.data(bench.enchant).name, bench.name, roll[1]]
	elif not roll[0]:
		var waste := mini(int(bench.price) / 4, Run.coins)
		Run.coins -= waste
		line = "%s botches the %s (%d): no progress, and %d coin more in materials." % [name, bench.name, roll[1], waste]
	else:
		bench.progress = int(bench.progress) + int(roll[1]) * Lifestyles.CRAFT_PER
		line = "%s works on the %s (%d): %d of %d done." % [name, bench.name, roll[1], mini(bench.progress, bench.price), bench.price]
	if int(bench.progress) >= int(bench.price) and bench.has("enchant"):
		var id := String(bench.enchant)
		var piece := {}
		for item: Dictionary in pack.items():
			if item.kind == "gear" and String(item.name) == String(bench.name) and id in Enchants.can_take(item):
				piece = item
				break
		if piece.is_empty():
			Run.party[i].data.sheet.crafting = bench
			return line + " The %s is ready to lay, but there's no %s in %s's pack to take it. Bring one next Term." % [Enchants.data(id).name, bench.name, name]
		Enchants.lay(piece, id, String(bench.get("resist", "")))
		Run.party[i].data.sheet.crafting = {}
		_life[i] = {"id": "work"}
		return line + " It takes: %s's %s now." % [name, Enchants.title(piece)]
	if int(bench.progress) >= int(bench.price):
		Run.party[i].data.sheet.crafting = {}
		_life[i] = {"id": "work"}
		var made := Items.gear(bench.name)
		if bench.get("affinity_made", false):
			made["affinity_made"] = true
		if Run.give(made, i):
			return line + " It's finished%s, and in %s's pack." % [", Affinity-made: room for two enchantments" if made.has("affinity_made") else "", name]
		Run.wagon.append(made)
		return line + " It's finished. There's no room in the pack, so it's in the wagon."
	Run.party[i].data.sheet.crafting = bench
	return line


## Moving an enchantment by hand: a Term, the materials paid, and a test.
func _move_by_hand(i: int, choice: Dictionary) -> String:
	var name: String = Run.party[i].data.name
	var item: Dictionary = choice.item
	var other: Dictionary = choice.other
	var from_pack := Run.party[int(choice.from)].case as Backpack
	var to_pack := Run.party[int(choice.to)].case as Backpack
	_life[i] = {"id": "work"}
	var id := Enchants.of(item)
	if id.is_empty() or not item in from_pack.items() or not other in to_pack.items() or not Enchants.room(other):
		return "%s goes to the bench, but the pieces aren't both there any more: nothing done." % name
	var roll := await _dice.hero_test(i, Lifestyles.enchant_skill(id), Lifestyles.CRAFT_FAILS)
	var what := String(Enchants.data(id).name)
	if not roll[0]:
		return "%s tries to lift the %s out of the %s (%d), and it won't come: the materials are spent." % [name, what, item.name, roll[1]]
	var taken := Enchants.take(item)
	Enchants.lay(other, String(taken[0]), String(taken[1]))
	if int(roll[1]) >= Lifestyles.MOVE_CLEAN:
		return "%s lifts the %s out of the %s (%d) and into the %s: %s now." % [name, what, item.name, roll[1], other.name, Enchants.title(other)]
	from_pack.remove(item)
	return "%s gets the %s out (%d) and into the %s, but the %s cracks and is ruined." % [name, what, roll[1], Enchants.title(other), item.name]


# --- Training ---

const TRAINING_DAYS := 5
const PREPARE: Array[String] = ["Cleric", "Wizard"]   ## who prepares spells rather than knowing them

## What's left to choose after the Hit Dice: Improvements and Skill Advances, then the summary.
var _level_steps: Array[Callable] = []
var _trained_lines: Array[String] = []


## Heroes turn Experience into levels: 5 days for everyone training, and coin for every level.
func _train(chosen: Array = [], note := "") -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Training takes %d days, whoever trains, and %d coin times each level gained. You have %d coin." % [TRAINING_DAYS,
		CharacterSheet.TRAINING_PER_LEVEL, Run.coins])
	var entries: Array = []
	var cost := 0
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if not member.alive or not member.data.has("sheet"):
			continue
		var sheet := _sheet_of(i)
		if sheet.ready_level() <= sheet.level:
			var next := "the top of the playtest" if sheet.level >= CharacterSheet.MAX_LEVEL else "%d Experience to level %d" % [sheet.exp_to_next(), sheet.level + 1]
			entries.append(["%s: level %d, %d Experience (%s)" % [sheet.name, sheet.level, sheet.exp, next], func() -> void: _train.call_deferred(chosen)])
			continue
		if i in chosen:
			cost += sheet.training_cost()
		entries.append(["%s%s: level %d to %d (%d coin)" % ["[training] " if i in chosen else "", sheet.name, sheet.level, sheet.ready_level(),
			sheet.training_cost()], func() -> void:
				var next := chosen.duplicate()
				if i in next:
					next.erase(i)
				else:
					next.append(i)
				_train.call_deferred(next)])
	if not chosen.is_empty():
		if cost <= Run.coins:
			entries.push_front(["Train for %d days (%d coin)" % [TRAINING_DAYS, cost], _do_training.bind(chosen)])
		else:
			lines.append("That's %d coin. You have %d." % [cost, Run.coins])
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.get("job", "") == "Fighter":
			entries.append(["Practise other Feats: %s" % Run.party[i].data.name, _swap_feats.bind(i, "")])
		if Run.party[i].alive and Run.party[i].data.get("job", "") == "Rogue" and int(Run.party[i].data.get("level", 1)) >= 2:
			entries.append(["Practise other Exploits: %s" % Run.party[i].data.name, _swap_exploits.bind(i, "")])
		var job: String = Run.party[i].data.get("job", "")
		if Run.party[i].alive and Spells.casts_spells(job) and Spells.table(job, "mana", int(Run.party[i].data.get("level", 1))) + Spells.table(job, "cantrips", int(Run.party[i].data.get("level", 1))) > 0:
			entries.append(["%s: %s" % ["Prepare spells" if job in PREPARE else "Spells", Run.party[i].data.name], _caster_spells.bind(i, "")])
	entries.append(["Buttons", _buttons_who.bind(func() -> void: _train.call_deferred())])
	if _any_talents():
		entries.append(["Talents", _talents_who.bind(func() -> void: _train.call_deferred())])
	entries.append(["Not now", func() -> void: pass])
	_ask("Training", lines, entries)


## Level 3: the Fighter's subclass, for good. A Kensei then picks their two weapons.
func _fighter_subclass(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for path: String in Feats.SUBCLASSES:
		entries.append(["%s: %s" % [path, Feats.SUBCLASSES[path]], func() -> void:
			sheet.subclass = path
			sheet.kensei.clear()
			sheet.tidy_kensei()
			_set_sheet(i, sheet)
			_trained_lines.append("%s becomes a %s." % [sheet.name, path])
			if path == "Kensei":
				_kensei_weapon.call_deferred(i, 0, _next_level_step)
			else:
				_next_level_step.call_deferred()])
	_ask("%s: subclass" % sheet.name, ["Level 3. Choose one, for good."] as Array[String], entries)


## A Kensei's weapon, first or second (k), from the Fighter Arsenal. `then`: what comes after.
func _kensei_weapon(i: int, k: int, then: Callable) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for name in WarPaths.arsenal():
		if name in sheet.kensei and sheet.kensei.find(name) != k:
			continue
		entries.append([name, func() -> void:
			sheet.kensei[k] = name
			_set_sheet(i, sheet)
			if k == 0 and then == _next_level_step:
				_kensei_weapon.call_deferred(i, 1, then)
			else:
				_trained_lines.append("%s's Kensei weapons: %s." % [sheet.name, " and ".join(sheet.kensei)])
				then.call_deferred()])
	_ask("%s: Kensei weapon %d" % [sheet.name, k + 1], ["Now: %s." % " and ".join(sheet.kensei)] as Array[String], entries)


## A Fighter's new Feat, one for each level gained, and the Warmonger's three more.
func _learn_feat(i: int) -> void:
	var sheet := _sheet_of(i)
	if sheet.feats.size() >= Feats.count(sheet.level, sheet.subclass):
		_next_level_step()
		return
	var entries: Array = []
	for id in Feats.open_at(sheet.level):
		if id in sheet.feats:
			continue
		var feat: Dictionary = Feats.FIGHTER[id]
		entries.append(["%s (level %d, %s): %s" % [feat.name, feat.level, feat.kind, feat.text], func() -> void:
			sheet.feats.append(id)
			_set_sheet(i, sheet)
			_trained_lines.append("%s learns %s." % [sheet.name, feat.name])
			_learn_feat.call_deferred(i)])
	_ask("%s: a new Feat" % sheet.name, ["Known: %s." % ", ".join(sheet.feats.map(Feats.feat_name))] as Array[String], entries)


## Out of a fight, a Fighter can swap any Feat for another of their level.
func _swap_feats(i: int, note: String) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Swap a Feat %s knows for another of level %d or lower." % [sheet.name, sheet.level])
	var entries: Array = []
	for k in sheet.feats.size():
		entries.append(["Put aside %s" % Feats.feat_name(sheet.feats[k]), _swap_feat.bind(i, k)])
	if sheet.subclass == "Kensei":
		for k in sheet.kensei.size():
			entries.append(["Change Kensei weapon: %s" % sheet.kensei[k], _kensei_weapon.bind(i, k, _swap_feats.bind(i, "Kensei weapons changed."))])
	entries.append(["Done", func() -> void: enter_town.call_deferred()])
	_ask("Feats: %s" % sheet.name, lines, entries, func() -> void: enter_town())


func _swap_feat(i: int, k: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for id in Feats.open_at(sheet.level):
		if id in sheet.feats:
			continue
		var feat: Dictionary = Feats.FIGHTER[id]
		entries.append(["%s (%s): %s" % [feat.name, feat.kind, feat.text], func() -> void:
			var old := Feats.feat_name(sheet.feats[k])
			sheet.feats[k] = id
			_set_sheet(i, sheet)
			_swap_feats.call_deferred(i, "%s for %s." % [feat.name, old])])
	entries.append(["Back", _swap_feats.bind(i, "")])
	_ask("Instead of %s" % Feats.feat_name(sheet.feats[k]), [] as Array[String], entries)


## A Wizard's subclass, at level 3: for good. A Bladesinger then chooses their weapon.
func _wizard_subclass(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for path in ArcanePaths.subclasses():
		entries.append(["%s: %s" % [path, Spells.SCHOOLS[path].text], func() -> void:
			sheet.calling_choice = path
			sheet.tidy_feats()
			_set_sheet(i, sheet)
			_trained_lines.append("%s becomes %s %s." % [sheet.name, "an" if path in ["Evoker", "Abjurer"] else "a", path])
			if path == "Bladesinger":
				_blade.call_deferred(i)
			else:
				_next_level_step.call_deferred()])
	_ask("%s: subclass" % sheet.name, ["Level 3. Choose one, for good."] as Array[String], entries)


## A Bladesinger's weapon: one-handed, from any Arsenal in the game. Bought at the outfitter.
func _blade(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for name in Catalog.blades():
		var e := Catalog.entry(name)
		entries.append(["%s (%s, %s)" % [name, e.get("damage", ""), e.get("qualities", "")], func() -> void:
			sheet.blade = name
			_set_sheet(i, sheet)
			_trained_lines.append("%s trains with the %s. The outfitter sells one." % [sheet.name, name])
			_next_level_step.call_deferred()])
	_ask("%s: Training in War and Song" % sheet.name, ["One weapon to sing with. Their own Dagger and Quarterstaff serve too."] as Array[String], entries)


## A Ranger's subclass, at level 2: for good. Then its choice, if it has one.
func _ranger_subclass(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for path in RangerPaths.subclasses():
		entries.append(["%s: %s" % [path, Spells.HUNTS[path].text], func() -> void:
			sheet.calling_choice = path
			if path == Beasts.SUBCLASS and sheet.beast.is_empty():
				Beasts.first_hound(sheet)
				_trained_lines.append("A hound comes with them: %s." % sheet.beast.name)
			sheet.tidy_feats()
			_set_sheet(i, sheet)
			_trained_lines.append("%s becomes a %s." % [sheet.name, path])
			_ranger_choices.call_deferred(i, RangerPaths.SUBCLASS_AT)])
	_ask("%s: subclass" % sheet.name, ["Level 2. Choose one, for good."] as Array[String], entries)


## The choices a Ranger's subclass makes from this level: Hunter's Prey, Defensive Tactics, a
## Constellation, an Imbued Arrow. They can be changed at camp.
func _ranger_choices(i: int, at: int) -> void:
	var sheet := _sheet_of(i)
	for choice: Array in RangerPaths.CHOICES.get(sheet.calling_choice, []):
		if int(choice[3]) != at:
			continue
		var entries: Array = []
		for option: String in choice[1]:
			entries.append([option, func() -> void:
				sheet.set(choice[0], option)
				_set_sheet(i, sheet)
				_trained_lines.append("%s's %s: %s." % [sheet.name, choice[2], option])
				_next_level_step.call_deferred()])
		_ask("%s: %s" % [sheet.name, choice[2]], ["See Subclass for each. It can be changed at camp."] as Array[String], entries)
		return
	_next_level_step.call_deferred()


## At camp, a Ranger's subclass choices can be changed: an entry for each, cycling.
func _ranger_entries(then: Callable) -> Array:
	var out: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive or Run.party[i].data.get("job", "") != "Ranger" or not Run.party[i].data.has("sheet"):
			continue
		var sheet := _sheet_of(i)
		for choice: Array in RangerPaths.CHOICES.get(sheet.calling_choice, []):
			if sheet.level < int(choice[3]):
				continue
			var options: Array = choice[1]
			var now := String(sheet.get(choice[0]))
			out.append(["%s's %s: %s" % [sheet.name, choice[2], now], _ranger_choice.bind(i, choice, then),
				"[color=#d8b65a]%s's %s: %s[/color]\n%s\n\nPress to choose another." % [sheet.name, choice[2], now, Spells.HUNTS[sheet.calling_choice].text]])
	return out


## One of a Ranger's subclass choices, at camp: each option, the subclass's text beside it.
func _ranger_choice(i: int, choice: Array, then: Callable) -> void:
	var sheet := _sheet_of(i)
	var now := String(sheet.get(choice[0]))
	var entries: Array = []
	for option: String in choice[1]:
		entries.append([option + ("  (now)" if option == now else ""), func() -> void:
			sheet.set(choice[0], option)
			_set_spells(i, sheet)
			then.call_deferred(), "[color=#d8b65a]%s[/color]\n%s" % [option, Spells.HUNTS[sheet.calling_choice].text]])
	_ask("%s's %s" % [sheet.name, choice[2]], ["Changed at any camp."] as Array[String], entries, then)


## A Rogue's subclass, at level 2: for good.
func _rogue_subclass(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for path in RoguePaths.subclasses():
		entries.append(["%s: %s" % [path, Exploits.CALLINGS[path].text], func() -> void:
			sheet.calling_choice = path
			sheet.tidy_rogue()
			_set_sheet(i, sheet)
			_trained_lines.append("%s takes up the %s's ways." % [sheet.name, path])
			_next_level_step.call_deferred()])
	_ask("%s: subclass" % sheet.name, ["Level 2. Choose one, for good."] as Array[String], entries)


## A Rogue's new level: new Exploits up to the class table, and at level 5 a third Specialist skill.
func _rogue_growth(i: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	if sheet.chosen_exploits().size() < Exploits.known_count(sheet.level):
		for id in Exploits.open_at(sheet.level):
			if id in sheet.exploits:
				continue
			var exploit: Dictionary = Exploits.ROGUE[id]
			entries.append(["%s (level %d, %s): %s" % [exploit.name, exploit.level, exploit.kind, exploit.text], func() -> void:
				sheet.exploits.append(id)
				_set_sheet(i, sheet)
				_trained_lines.append("%s learns %s." % [sheet.name, exploit.name])
				_rogue_growth.call_deferred(i)])
		var known: Array[String] = []
		known.assign(sheet.exploits.map(Exploits.exploit_name))
		_ask("%s: a new Exploit" % sheet.name, ["Known: %s." % (", ".join(known) if known else "none yet")] as Array[String], entries)
		return
	if sheet.specialties.size() < Exploits.specialty_count(sheet.level):
		for skill in sheet.skills():
			if skill in sheet.specialties:
				continue
			entries.append([skill, func() -> void:
				sheet.specialties.append(skill)
				_set_sheet(i, sheet)
				_trained_lines.append("%s's %s is a specialty now." % [sheet.name, skill])
				_rogue_growth.call_deferred(i)])
		_ask("%s: a third specialty" % sheet.name, ["Specialist: a d4 more on checks with this skill. Now: %s." % ", ".join(sheet.specialties)] as Array[String], entries)
		return
	_next_level_step()


## Out of a fight, a Rogue can swap any Exploit for another of their level.
func _swap_exploits(i: int, note: String) -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Swap an Exploit %s knows for another of level %d or lower." % [sheet.name, sheet.level])
	var entries: Array = []
	for k in sheet.exploits.size():
		entries.append(["Put aside %s" % Exploits.exploit_name(sheet.exploits[k]), _swap_exploit.bind(i, k)])
	entries.append(["Done", func() -> void: enter_town.call_deferred()])
	_ask("Exploits: %s" % sheet.name, lines, entries, func() -> void: enter_town())


func _swap_exploit(i: int, k: int) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for id in Exploits.open_at(sheet.level):
		if id in sheet.exploits:
			continue
		var exploit: Dictionary = Exploits.ROGUE[id]
		entries.append(["%s (%s): %s" % [exploit.name, exploit.kind, exploit.text], func() -> void:
			var old := Exploits.exploit_name(sheet.exploits[k])
			sheet.exploits[k] = id
			_set_sheet(i, sheet)
			_swap_exploits.call_deferred(i, "%s for %s." % [exploit.name, old])])
	entries.append(["Back", _swap_exploits.bind(i, "")])
	_ask("Instead of %s" % Exploits.exploit_name(sheet.exploits[k]), [] as Array[String], entries)


## A caster's new level: a Paladin's Fighting Style at level 2, then new cantrips and spells,
## then the Oath's or Domain's.
func _caster_growth(i: int) -> void:
	var sheet := _sheet_of(i)
	if sheet.level >= 2 and sheet.style.is_empty() and not Spells.styles(sheet.job).is_empty():
		var styles: Array = []
		for style: String in Spells.styles(sheet.job):
			styles.append(["%s: %s" % [style, Spells.styles(sheet.job)[style]], func() -> void:
				sheet.style = style
				_set_sheet(i, sheet)
				_trained_lines.append("%s fights in the %s style." % [sheet.name, style])
				_caster_growth.call_deferred(i)])
		_ask("%s: Fighting Style" % sheet.name, ["Level 2. Choose one, for good."] as Array[String], styles)
		return
	for cantrips: bool in [true, false]:
		if sheet.chosen_spells(cantrips).size() >= sheet.spell_choices(cantrips):
			continue
		var entries: Array = []
		for id in Spells.open_to(sheet.job, sheet.calling_choice, sheet.level, cantrips, sheet.spell_colours()):
			if id in sheet.spells:
				continue
			entries.append(["%s: %s" % [Spells.spell_name(id), Spells.DIVINE[id].text], func() -> void:
				sheet.spells.append(id)
				_set_sheet(i, sheet)
				_trained_lines.append("%s %s %s." % [sheet.name, "prepares" if sheet.job in PREPARE else "learns", Spells.spell_name(id)])
				_caster_growth.call_deferred(i)])
		if entries.is_empty():
			continue
		var kind := "cantrip" if cantrips else "level %d spell or lower" % Spells.table(sheet.job, "level", sheet.level)
		_ask("%s: a new %s" % [sheet.name, "cantrip" if cantrips else "spell"], ["Choose a %s. Known: %s." % [kind,
			", ".join(sheet.spells.map(Spells.spell_name)) if not sheet.spells.is_empty() else "none yet"]] as Array[String], entries)
		return
	if sheet.rituals.size() < Rituals.known_count(sheet.job, sheet.level):
		var rites: Array = []
		for id in Rituals.choosable(sheet.job, sheet.level):
			if id in sheet.rituals:
				continue
			rites.append(["%s: %s" % [Rituals.ritual_name(id), Rituals.DATA[id].text], func() -> void:
				sheet.rituals.append(id)
				_set_sheet(i, sheet)
				_trained_lines.append("%s masters %s." % [sheet.name, Rituals.ritual_name(id)])
				_caster_growth.call_deferred(i)])
		if not rites.is_empty():
			_ask("%s: a new ritual" % sheet.name, ["Choose a ritual of level %d or lower. Known: %s." % [Rituals.highest(sheet.job, sheet.level),
				", ".join(sheet.rituals.map(Rituals.ritual_name)) if not sheet.rituals.is_empty() else "none yet"]] as Array[String], rites)
			return
	var before := sheet.spells.duplicate()
	sheet.tidy_spells()
	for id in sheet.spells:
		if not id in before:
			_trained_lines.append("%s's %s gives %s." % [sheet.name, {"Cleric": "Domain", "Paladin": "Oath"}.get(sheet.job, "Subclass"), Spells.spell_name(id)])
	if sheet.job == "Wizard" and sheet.level == 3 and sheet.calling_choice == "Evoker" and sheet.spell_colours().size() > 1:
		_trained_lines.append("%s's spellbook opens to %s." % [sheet.name, sheet.spell_colours()[1]])
	_set_sheet(i, sheet)
	_next_level_step()


## Out of a fight, a Paladin can swap a spell for another, a Cleric prepare others, and either
## choose which go on the buttons first. `back`: where Done goes.
func _caster_spells(i: int, note: String, back := Callable()) -> void:
	var sheet := _sheet_of(i)
	var leave := back if back.is_valid() else func() -> void: enter_town.call_deferred()
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var moves := HeroKits.caster_moves(sheet)
	var named := func(ids: Array) -> String: return ", ".join(ids.map(func(id: String) -> String: return Abilities.DATA[id].name))
	lines.append("On X: %s. On the bar: %s." % [named.call(moves.specials.filter(func(id: String) -> bool: return not id.is_empty())) if not "".join(moves.specials).is_empty() else "nothing",
		named.call(moves.abilities.filter(func(id: String) -> bool: return not id.is_empty()))])
	if not moves.book.is_empty():
		lines.append("Waiting in the book, with no button: %s. Change that with Buttons, at a camp or the training yard." % named.call(moves.book))
	if not moves.cantrips.is_empty():
		lines.append("On Y, in turn with LB + Y: %s." % named.call(moves.cantrips))
	var entries: Array = []
	if sheet.channels().size() > 1:
		var other: String = sheet.channels()[(sheet.channels().find(sheet.channel) + 1) % sheet.channels().size()]
		lines.append("Channel Divinity calls on %s." % Abilities.DATA[sheet.channel].name)
		entries.append(["Channel Divinity: %s instead" % Abilities.DATA[other].name, func() -> void:
			sheet.channel = other
			_set_spells(i, sheet)
			_caster_spells.call_deferred(i, "Channel Divinity calls on %s." % Abilities.DATA[other].name, back)])
	for id in sheet.spells:
		if Spells.DIVINE[id].get("camp", false):
			continue
		if id in moves.cantrips and id != moves.cantrips[0]:
			entries.append(["Put %s first on Y" % Spells.spell_name(id), func() -> void:
				sheet.spells.erase(id)
				sheet.spells.push_front(id)
				_set_spells(i, sheet)
				_caster_spells.call_deferred(i, "%s is first on Y." % Spells.spell_name(id), back)])
	var gifts := Spells.granted(sheet.job, sheet.calling_choice, sheet.level)
	for id in sheet.spells:
		if not id in gifts:
			entries.append(["%s %s for another" % ["Prepare" if sheet.job in PREPARE else "Swap", Spells.spell_name(id)], _swap_spell.bind(i, id, back)])
	entries.append(["Done", leave])
	_ask("Spells: %s" % sheet.name, lines, entries, leave)


func _swap_spell(i: int, old: String, back := Callable()) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for id in Spells.open_to(sheet.job, sheet.calling_choice, sheet.level, Spells.cost(old) == 0, sheet.spell_colours()):
		if id in sheet.spells:
			continue
		entries.append(["%s: %s" % [Spells.spell_name(id), Spells.DIVINE[id].text], func() -> void:
			sheet.spells[sheet.spells.find(old)] = id
			_set_spells(i, sheet)
			_caster_spells.call_deferred(i, "%s for %s." % [Spells.spell_name(id), Spells.spell_name(old)], back)])
	entries.append(["Back", _caster_spells.bind(i, "", back)])
	_ask("Instead of %s" % Spells.spell_name(old), [] as Array[String], entries)


## A caster's spells changed out of training: their buttons follow, here and now, but nobody is healed.
func _set_spells(i: int, sheet: CharacterSheet) -> void:
	var member: Dictionary = Run.party[i]
	member.data = HeroKits.fighter_data(sheet)
	if _level and i < _level.heroes.size():
		var hero: Fighter = _level.heroes[i]
		hero.data = member.data
		hero.specials = member.data.specials
		hero.abilities = member.data.abilities
		hero.cantrips = member.data.get("cantrips", [])
		hero.cantrip_at = 0


# --- Talents, at a rest ---

## The sheet as it would be with the k-th Talent put aside; the sheet itself for k < 0.
func _without_talent(sheet: CharacterSheet, k: int) -> CharacterSheet:
	if k < 0 or k >= sheet.talents.size():
		return sheet
	var trial := CharacterSheet.from_dict(sheet.to_dict())
	trial.drop_talent(k)
	return trial


func _has_swapped(i: int) -> bool:
	return int(Run.party[i].get("swapped_at", -1)) == Run.rests


## Heroes with Talents, for a swap. `back`: where Done goes.
func _talents_who(back: Callable) -> void:
	var entries: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.has("sheet") and not _sheet_of(i).talents.is_empty():
			entries.append(["%s%s" % [Run.party[i].data.name, " (swapped this rest)" if _has_swapped(i) else ""], _talent_swap.bind(i, _talents_who.bind(back))])
	entries.append(["Done", back])
	_ask("Talents", ["Each hero can swap one Talent for another at each rest: a campfire, a night on the road, or a stay in town."] as Array[String], entries, back)


func _any_talents() -> bool:
	for i in Run.party.size():
		if Run.party[i].alive and not Array(Run.party[i].data.get("sheet", {}).get("talents", [])).is_empty():
			return true
	return false


func _talent_swap(i: int, back: Callable, note := "") -> void:
	var sheet := _sheet_of(i)
	var lines: Array[String] = []
	if note:
		lines.append(note)
	var entries: Array = []
	if _has_swapped(i):
		lines.append("%s has swapped a Talent this rest. The next rest brings another." % sheet.name)
	else:
		lines.append("Put one Talent aside for another. What it raised comes off; the new one's goes on.")
		for k in sheet.talents.size():
			entries.append(["Put aside %s" % Talents.label(sheet.talents[k]), _talent_instead.bind(i, k, back)])
	entries.append(["Done", back])
	_ask("%s: Talents" % sheet.name, lines, entries, back)


## What could replace the k-th Talent.
func _talent_instead(i: int, k: int, back: Callable) -> void:
	var sheet := _sheet_of(i)
	var trial := _without_talent(sheet, k)
	var entries: Array = []
	for id in Talents.open_for(trial):
		entries.append(["%s (%s): %s" % [Talents.title(id), Talents.DATA[id].list, Talents.DATA[id].text], _talent_chosen.bind(i, id, back, "", "", k)])
	entries.append(["Back", _talent_swap.bind(i, back, "")])
	_ask("Instead of %s" % Talents.label(sheet.talents[k]), ["Without it: %s." % _scores_line(trial)] as Array[String], entries, _talent_swap.bind(i, back, ""))


func _scores_line(sheet: CharacterSheet) -> String:
	return ", ".join(Rulebook.ATTRIBUTES.map(func(a: String) -> String: return "%s %d" % [a, sheet.score(a)]))


## The swap made: numbers follow without healing anyone, and gear they can't use now comes off,
## into the pack, or onto the floor if it's full.
func _swap_done(i: int, k: int, id: String, choice: String, raise: String, back: Callable) -> void:
	var sheet := _sheet_of(i)
	var old := Talents.label(sheet.talents[k])
	sheet.swap_talent(k, id, choice, raise)
	Run.party[i].swapped_at = Run.rests
	var lines: Array[String] = ["%s puts aside %s for %s." % [sheet.name, old, Talents.label(sheet.talents[-1])]]
	lines.append_array(_refit_hero(i, sheet))
	_talent_swap.call_deferred(i, back, "\n".join(lines))


## A hero's sheet changed out of training: numbers follow, health and mana capped but not
## refilled, and worn gear they can't use any more taken off. Hands back what was moved, in words.
func _refit_hero(i: int, sheet: CharacterSheet) -> Array[String]:
	var member: Dictionary = Run.party[i]
	var hero: Fighter = _level.heroes[i] if _level and i < _level.heroes.size() else null
	_set_spells(i, sheet)
	var data: Dictionary = member.data
	member.hp = minf(float(member.hp), float(data.hp))
	var said: Array[String] = []
	var case: Backpack = member.get("case")
	if case:
		case.proficiency = data.proficiency
		for slot: String in case.worn.keys():
			var item: Dictionary = case.worn[slot]
			if case.trained_for(item):
				continue
			case.remove(item)
			var named := Items.name_of(item)
			if case.stow(item):
				said.append("%s can't use the %s now: it's off, and in their pack." % [sheet.name, named])
			elif hero and _level:
				_level.drop_pile([item], hero.global_position)
				said.append("%s can't use the %s now: it's off, and with no room in their pack, it's on the floor." % [sheet.name, named])
			else:
				Run.wagon.append(item)
				said.append("%s can't use the %s now: it's off, and with no room in their pack, it's in the wagon." % [sheet.name, named])
	if hero:
		hero.max_hp = maxf(float(data.hp) - hero.drained, 1.0)  # Toughness, CON
		hero.hp = minf(hero.hp, hero.max_hp)
		var mana: Array = data.get("mana", [])
		if not mana.is_empty():
			hero.mana_dice = int(mana[0])
			hero.mana_sides = int(mana[1])
		hero.put_on(HeroKits.dressed(member))
	for line in said:
		Events.say(line, Color("d8b65a"))
	return said


# --- Buttons, at a rest ---

## Who to change the buttons of. `back`: where Done goes.
func _buttons_who(back: Callable) -> void:
	var entries: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.has("sheet"):
			entries.append([Run.party[i].data.name, _buttons.bind(i, _buttons_who.bind(back))])
	entries.append(["Done", back])
	_ask("Buttons", ["Whose moves go where?"] as Array[String], entries, back)


## X, Y, then the bar's eight, as the player's own controls name them.
func _slot_name(k: int) -> String:
	var action: String = "special_%d" % (k + 1) if k < 2 else Controls.ABILITY_ACTIONS[(k - 2) % 4]
	var bound: Array = Controls.BINDINGS[action]
	var pad := String(bound[4])
	var key := String(bound[3])
	if k >= 6:
		pad = "%s + %s" % [Controls.BINDINGS.modifier[4], pad]
		key = "%s + %s" % [Controls.BINDINGS.modifier[3], key]
	return "%s (%s)" % [pad, key]


## A hero's moves now: their sheet's, and a Rogue's kit from what's in their pack.
func _moves_of(i: int) -> Dictionary:
	var sheet := _sheet_of(i)
	if sheet.job == "Rogue" and Run.party[i].get("case") is Backpack:
		return HeroKits.rogue_moves(sheet, Exploits.kit_buttons(Run.party[i].case))
	var data := HeroKits.fighter_data(sheet)
	return {"specials": data.specials, "abilities": data.abilities, "cantrips": data.get("cantrips", []), "book": data.get("book", [])}


## [X, Y, the bar's eight], "" where a button is empty.
func _slots_of(moves: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.resize(2 + HeroKits.BAR)
	out.fill("")
	for k in mini(moves.specials.size(), 2):
		out[k] = moves.specials[k]
	for k in mini(moves.abilities.size(), HeroKits.BAR):
		out[2 + k] = moves.abilities[k]
	return out


func _move_name(id: String) -> String:
	return "empty" if id.is_empty() else String(Abilities.DATA[id].name)


func _buttons(i: int, back: Callable, note := "") -> void:
	var sheet := _sheet_of(i)
	var moves := _moves_of(i)
	var slots := _slots_of(moves)
	var caster := not Array(moves.get("cantrips", [])).is_empty()
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Choose a button to change. A move with no button waits in the book, and can't be used until it has one.")
	if caster:
		lines.append("%s is for cantrips: %s." % [_slot_name(1), ", ".join(Array(moves.cantrips).map(_move_name))])
	if not moves.book.is_empty():
		lines.append("In the book: %s." % ", ".join(Array(moves.book).map(_move_name)))
	var entries: Array = []
	for k in slots.size():
		if k == 1 and caster:
			continue
		entries.append(["%s: %s" % [_slot_name(k), _move_name(slots[k])], _button_pick.bind(i, k, back)])
	entries.append(["Done", back])
	_ask("Buttons: %s" % sheet.name, lines, entries, back)


## What could go on button k: every move the hero knows. One on another button swaps with it.
func _button_pick(i: int, k: int, back: Callable) -> void:
	var moves := _moves_of(i)
	var slots := _slots_of(moves)
	var entries: Array = []
	for id: String in slots + Array(moves.book):
		if id.is_empty() or id == slots[k]:
			continue
		var from := slots.find(id)
		entries.append(["%s (%s)" % [_move_name(id), "swaps with %s" % _slot_name(from) if from >= 0 else "from the book"], _bind_button.bind(i, k, id, back)])
	if not slots[k].is_empty():
		entries.append(["Leave it empty (%s goes to the book)" % _move_name(slots[k]), _bind_button.bind(i, k, "", back)])
	entries.append(["Back", _buttons.bind(i, back, "")])
	_ask("%s: %s" % [_sheet_of(i).name, _slot_name(k)], ["Now: %s." % _move_name(slots[k])] as Array[String], entries, _buttons.bind(i, back, ""))


func _bind_button(i: int, k: int, id: String, back: Callable) -> void:
	var sheet := _sheet_of(i)
	var moves := _moves_of(i)
	var slots := _slots_of(moves)
	var known: Array[String] = []
	for each: String in slots + Array(moves.book):
		if not each.is_empty():
			known.append(each)
	var from := slots.find(id) if not id.is_empty() else -1
	if from >= 0:
		slots[from] = slots[k]
	slots[k] = id
	sheet.layout = {"x": slots[0], "y": slots[1], "bar": slots.slice(2), "seen": known}
	_set_spells(i, sheet)
	if _level and i < _level.heroes.size() and sheet.job == "Rogue":
		Exploits.refit(_level.heroes[i], _level.heroes[i].pack)  # the kit in their pack
	_buttons.call_deferred(i, back, "%s: %s." % [_slot_name(k), _move_name(id)])


## Clerics and Wizards who could prepare other spells: [index], living ones in the party.
func _preparers() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		if Run.party[i].alive and Run.party[i].data.get("job", "") in PREPARE:
			out.append(i)
	return out


## After a dungeon campfire, a Cleric or Wizard may prepare other spells.
# --- Checkpoints ---

## A patrol broke through the Checkpoint on the chart: the rest waits until it's dead.
var _rest_after_fight := false
## Treasure the Packmaster has sent out since the last rest.
var _sent_out := 0
var _rest_lines: Array[String] = []


## Camping on the chart. With a crew, the place becomes a Checkpoint and a patrol may test it.
func _map_rest() -> void:
	var node := Run.current()
	var held := {} if Run.current_id == 0 else Run.crew.hold(Run.current_id, Followers.qualities(str(node.kind)))
	if held.is_empty():
		Run.rest()
		Sfx.play("learn")
		_autosave("dungeon")
		return
	var lines := _checkpoint_lines(held, str(node.name))
	var which := Run.crew.draw(NodeLevel.PATROLS, Tension.tier())
	var row: Array = NodeLevel.PATROLS[which]
	var met := Run.crew.meet(Followers.danger(row[1]) if not row.is_empty() else 0.0)
	lines.append_array(met.lines)
	_clear()
	if met.outcome == "broke":
		node.assault = which
		_rest_after_fight = true
		_ui.add_child(MenuScreen.create("The Checkpoint", lines, [["Fight", enter_node.bind(Run.current_id)]], enter_node.bind(Run.current_id)))
		return
	_rest_at_checkpoint(lines)


func _checkpoint_lines(held: Dictionary, place: String) -> Array[String]:
	var lines: Array[String] = ["The crew moves up: %d Soldier%s hold %s." % [Run.crew.at_hand(), "" if Run.crew.at_hand() == 1 else "s", place]]
	if not held.fortified.is_empty():
		lines.append("%s fortifies it: %s." % [Run.crew.officer("Engineer").name, ", ".join(held.fortified)])
	var q: Array = held.qualities
	lines.append("Reinforcement %d%s." % [Run.crew.reinforcement(), (" (%s)" % ", ".join(q)) if not q.is_empty() else ""])
	if Run.crew.cut:
		lines.append("The supply line is cut: a Checkpoint behind you was left with nobody. No porters, no runs to the wagon.")
	return lines


func _rest_at_checkpoint(lines: Array[String]) -> void:
	Run.rest()
	Sfx.play("learn")
	var settle := Run.rest_tension()
	lines.append("You rest behind the Soldiers. Hours pass (Tension %s%d)." % ["+" if settle > 0.0 else "", int(settle)])
	lines.append_array(Run.crew.rested())
	_sent_out = 0
	_rest_lines = lines
	_autosave("dungeon")
	_rest_report()


func _rest_report() -> void:
	_clear()
	var entries: Array = _packmaster_entries(_rest_report)
	entries.append(["Go on", show_map])
	_ui.add_child(MenuScreen.create("The Checkpoint", _rest_lines, entries, show_map))


## The Packmaster's runs down the supply line: Treasure out to the wagon, where it's safe.
func _packmaster_entries(back: Callable) -> Array:
	var slots := Run.crew.packmaster_slots()
	if slots <= 0 or Run.contract.is_empty():
		return []
	if _sent_out >= slots:
		return [["%s has made every run this rest" % Run.crew.officer("Packmaster").name, func() -> void: back.call_deferred()]]
	return [["%s: send Treasure out to the wagon (%d of %d)" % [Run.crew.officer("Packmaster").name, slots - _sent_out, slots], _packmaster.bind(back)]]


func _packmaster(back: Callable) -> void:
	var entries: Array = []
	for who in Run.party.size():
		for item in Run.carried_by(who):
			if item.kind == "treasure":
				entries.append(["%s (%s), from %s" % [item.name, item.quality, Run.party[who].data.name], func() -> void:
					Run.remove_find(item)
					Run.wagon.append(item)
					_sent_out += 1
					back.call_deferred()])
	entries.append(["Back", func() -> void: back.call_deferred()])
	var lines: Array[String] = ["What goes back up the line? It waits on the wagon, safe whatever happens down here."]
	if entries.size() == 1:
		lines = ["Nobody is carrying any Treasure."]
	if _level:
		_ask("The Packmaster", lines, entries, back)
	else:
		_clear()
		_ui.add_child(MenuScreen.create("The Packmaster", lines, entries, back))


func _on_camped() -> void:
	_save_due = "road" if _level is JourneyLevel else "dungeon"  # written once the party steps away from the fire
	var entries: Array = []
	if _level and not _level.checkpoint.is_empty():
		entries.append_array(_packmaster_entries(_on_camped))
	for i in _preparers():
		entries.append(["Prepare spells: %s" % Run.party[i].data.name, _caster_spells.bind(i, "", _on_camped)])
	entries.append_array(_forge_entry(_on_camped))
	entries.append_array(_ranger_entries(_on_camped))
	entries.append_array(_heritage_entries(_on_camped))
	entries.append_array(_ritual_entries(_on_camped))
	entries.append(["Buttons", _buttons_who.bind(_on_camped)])
	if _any_talents():
		entries.append(["Talents", _talents_who.bind(_on_camped)])
	entries.append(["Go on", func() -> void: pass])
	_ask("The camp", ["The fire is low. Before you go on, a Cleric can pray over other spells, a Wizard study their spellbook, and anyone can change which move is on which button."] as Array[String], entries, func() -> void: pass)


# --- Rituals, at a camp's fire ---

## Rituals performed at this camp: id -> who. A road camp's last until the next card; a dungeon camp's until the next.
var _rites := {}
## The dead hero Call Back the Fallen is for tonight, or -1.
var _calling_back := -1
const CALL_BACK_TASK := "Call Back the Fallen"


func _ritual_place() -> String:
	return "road" if _level is JourneyLevel else "dungeon"


## The fire's Rituals entry, when anyone here knows a ritual for this kind of camp or carries a scroll of one.
func _ritual_entries(back: Callable) -> Array:
	if _ritual_options().is_empty() and _alchemy_options().is_empty():
		return []
	return [["Rituals", _rituals.bind(back, "")]]


## Everything that could be performed here: [who, ritual id, the scroll or {}]. Known Nemesis rituals are
## the shrine's business; their scrolls work at any dungeon camp.
func _ritual_options() -> Array:
	var place := _ritual_place()
	var out: Array = []
	for i in mini(_level.heroes.size(), Run.party.size()):
		if not Run.party[i].alive or _level.heroes[i].state == Fighter.State.DEAD:
			continue
		for id in Rituals.known(Run.party[i].data):
			if Rituals.fits(id, place) and not Rituals.is_nemesis(id):
				out.append([i, id, {}])
	for pair: Array in Rituals.scrolls():
		var i: int = pair[0]
		if i < _level.heroes.size() and _level.heroes[i].state != Fighter.State.DEAD and Rituals.fits(String(pair[1].ritual), place):
			out.append([i, String(pair[1].ritual), pair[1]])
	return out


func _rituals(back: Callable, note: String) -> void:
	var lines: Array[String] = []
	if note:
		lines.append(note)
	lines.append("Rituals cost no mana: only time, and coin for the components. Anyone can read a scroll, once. You have %d coin%s." % [Run.coins,
		" and Aether Crystals worth %d, which pay components first" % Run.aether if Run.aether > 0 else ""])
	var entries: Array = []
	for option: Array in _ritual_options():
		var who: int = option[0]
		var id: String = option[1]
		var scroll: Dictionary = option[2]
		var r: Dictionary = Rituals.DATA[id]
		var why := _ritual_blocked(who, id, scroll)
		var label := "%s%s: %s%s" % [Run.party[who].data.name, " reads a scroll" if not scroll.is_empty() else "", r.name,
			" (%d coin)" % r.coin if int(r.coin) > 0 else ""]
		var about := "[color=#d8b65a]%s[/color]  (level %d, %s)\n%s\n%s" % [r.name, r.level, ", ".join(r.sources), r.text,
			"Key Skill: %s." % Rituals.best_skill(id, Run.party[who].data)]
		if why:
			entries.append(["%s  (%s)" % [label, why], _rituals.bind(back, why), about])
		else:
			entries.append([label, _begin_ritual.bind(who, id, scroll, back), about])
	for option: Array in _alchemy_options():
		entries.append([option[0], func() -> void:
			var said: String = await option[1].call()
			_rituals.call_deferred(back, said), option[2]])
	entries.append(["Back", back])
	_ask("Rituals", lines, entries, back)


# --- Alchemy, at a road camp's fire ---

## Brew Potion (an hour, so a road camp's alone) and Start a Volatile Reaction, for everyone Trained in
## Alchemy with a kit in their pack: [label, what it does (returns the line), about].
func _alchemy_options() -> Array:
	var out: Array = []
	if _ritual_place() != "road" or _level == null:
		return out
	for i in mini(_level.heroes.size(), Run.party.size()):
		var member: Dictionary = Run.party[i]
		if not member.alive or _level.heroes[i].state == Fighter.State.DEAD:
			continue
		var pack: Backpack = member.case
		var name: String = member.data.name
		var made := Alchemy.doses(member.data)
		for pair: Array in Alchemy.brewable(member.data, pack):
			var id: String = pair[0]
			var r: Dictionary = Alchemy.POTIONS[id]
			var stuff := Alchemy.brew_with(id, pack)
			var potion_name := String(Alchemy.made_from(id, stuff).name)
			out.append(["%s brews a vial of %s, %d doses (from %s)" % [name, potion_name, made, stuff.name], func() -> String:
				return await _brew(i, id),
				"[color=#d8b65a]Brew Potion[/color]  (level %d, %s)\n%s\nAn hour with the Alchemy Kit. Uses one %s material, %s or better: the poorest that will do%s. A vial of %d doses: 3 Trained, 4 Adept, 5 Expert%s." % [
					r.level, Alchemy.SKILL, r.text, r.affinity, r.quality, ", or a Batch of herbs" if Alchemy.takes_batch(id) else "", made, ", and Moon Pestle's one more" if Alchemy.pestle(member.data) else ""]])
		if Alchemy.trained(member.data) and Alchemy.has_kit(pack) and not _rites.has("volatile:%d" % i):
			out.append(["%s starts a Volatile Reaction (a Smoke Pellet)" % name, func() -> String:
				return _volatile(i),
				"[color=#d8b65a]Start a Volatile Reaction[/color]\nA pinch of reagent, lit just so: a Smoke Pellet for the pack, with no cost. Once a camp. Anyone can throw one."])
	return out


func _brew(i: int, id: String) -> String:
	var member: Dictionary = Run.party[i]
	var pack: Backpack = member.case
	var stuff := Alchemy.brew_with(id, pack)
	if stuff.is_empty():
		return "There's nothing left to brew it from."
	var r: Dictionary = Alchemy.POTIONS[id]
	var work := await _at_the_bench(i, "%s over the kit: %s" % [member.data.name, String(Alchemy.made_from(id, stuff).name)], stuff, r, "camp")
	pack.remove(stuff)
	if work.get("spoiled", false):
		return "%s lets the fire run too hot: the brew boils over, and the %s is lost." % [member.data.name, stuff.name]
	var doses := Alchemy.doses(member.data) + Alchemy.camp_doses(work)
	var made := Alchemy.made_from(id, stuff, maxi(doses, 1))
	var kept := Run.give(made, i) or _spread(made) >= 0
	Events.say("%s brews %s." % [member.data.name, made.name], Alchemy.COLOR)
	return "%s works an hour over the kit: a vial of %s, %d doses, from the %s.%s%s" % [member.data.name, made.name, Alchemy.doses_in(made), stuff.name,
		_bench_note(work), "" if kept else " There's no room for it in any pack, so it's poured away."]


func _volatile(i: int) -> String:
	_rites["volatile:%d" % i] = i
	var pellet := Items.gear("Smoke Pellet")
	if not Run.give(pellet, i) and _spread(pellet) < 0:
		return "There's no room in any pack for a Smoke Pellet."
	return "%s lights a pinch of reagent just so, and seals the smoke in a pellet." % Run.party[i].data.name


## Why this can't be performed now, or "".
func _ritual_blocked(who: int, id: String, scroll: Dictionary) -> String:
	var r: Dictionary = Rituals.DATA[id]
	if Run.coins + Run.aether < int(r.coin):
		return "not enough coin"
	if _rites.has(id) and not id in ["tongues_of_ink"]:
		return "done here already"
	match id:
		"lunar_augury":
			if Run.journey == null or Run.journey.deck.is_empty():
				return "no road left to read"
		"skyreading":
			if Run.journey == null:
				return "no road to read the sky over"
		"beast_messenger":
			if Run.job != "taken" or Run.deadline <= 0:
				return "no client waiting on word"
			if Run.word_sent == Run.contract:
				return "word sent already this job"
		"leyline_passage":
			if _leyline_places().is_empty():
				return "no circle you know to go to"
		"preserve_the_fallen":
			if Run.party.all(func(m: Dictionary) -> bool: return not m.alive or Rituals.preserved(m)):
				return "everyone is made ready already"
		"speak_with_the_departed":
			if _untold().is_empty():
				return "nothing left to ask about"
		"disenchant_magic_item":
			if _magic_items().is_empty():
				return "no magic item in any pack"
		"call_back_the_fallen":
			if _fallen().is_empty():
				return "nobody to call back"
			if _party_hit_dice() < Rituals.CALL_BACK_DICE:
				return "the party has fewer than %d Hit Dice left" % Rituals.CALL_BACK_DICE
	if Rituals.is_nemesis(id):
		var shape := String(r.nemesis)
		if Run.nemesis.is_empty() and not shape in Nemeses.open_shapes():
			return "too strong for you yet"
		if Run.nemesis_charges().is_empty():
			return "too little Tension, or coin"
	return ""


func _begin_ritual(who: int, id: String, scroll: Dictionary, back: Callable) -> void:
	if Rituals.is_nemesis(id):
		var entries: Array = []
		for charge in Run.nemesis_charges():
			entries.append(["Charge %d (Tension -%d, %d coin)" % [charge, roundi(charge * Nemeses.PER_CHARGE), charge * Nemeses.COIN_PER_CHARGE], func() -> void:
				if not scroll.is_empty():
					Run.remove_find(scroll)
				var feeding := not Run.nemesis.is_empty()
				Run.call_nemesis(String(Rituals.DATA[id].nemesis), charge, who)
				Sfx.play("alarm", null, -8.0)
				var hunter: String = Nemeses.SHAPES[Run.nemesis.shape].name
				Events.say(("%s grows stronger. Charge %d." if feeding else "Somewhere below, %s wakes. Charge %d.") % [hunter, Run.nemesis.charge], Lexicon.COLOR.nemesis)
				_rituals.call_deferred(back, "%s reads the scroll, and it crumbles. %s %s." % [Run.party[who].data.name, hunter, "grows" if feeding else "wakes"])])
		entries.append(["Back", _rituals.bind(back, "")])
		_ask(Rituals.ritual_name(id), [Rituals.DATA[id].text, "Choose the Charge: the Tension it takes, and 10 coin a point."] as Array[String], entries, _rituals.bind(back, ""))
		return
	if id == "leyline_passage":
		_leyline_menu(who, scroll, _rituals.bind(back, ""))
		return
	if id == "disenchant_magic_item":
		var entries: Array = []
		for pair: Array in _magic_items():
			var item: Dictionary = pair[1]
			entries.append(["%s's %s (Aether Crystals worth %d)" % [Run.party[pair[0]].data.name, Enchants.title(item), Enchants.aether(item)], func() -> void:
				_disenchanting = item
				_perform(who, id, scroll, back)])
		entries.append(["Back", _rituals.bind(back, "")])
		_ask(Rituals.ritual_name(id), ["Which piece loses its magic? It has to be in a pack, not worn."] as Array[String], entries, _rituals.bind(back, ""))
		return
	if id == "call_back_the_fallen":
		var entries: Array = []
		for dead in _fallen():
			entries.append([Run.party[dead].data.name, func() -> void:
				_calling_back = dead
				_rites[id] = who
				_work[who] = CALL_BACK_TASK
				if not scroll.is_empty():
					Run.remove_find(scroll)
				_rituals.call_deferred(back, "Tonight %s works to call %s back: the night's task. The coin and Hit Dice are spent at dawn." % [
					Run.party[who].data.name, Run.party[dead].data.name])])
		entries.append(["Back", _rituals.bind(back, "")])
		_ask(Rituals.ritual_name(id), ["Whose body?"] as Array[String], entries, _rituals.bind(back, ""))
		return
	_perform(who, id, scroll, back)


func _perform(who: int, id: String, scroll: Dictionary, back: Callable) -> void:
	var r: Dictionary = Rituals.DATA[id]
	var name: String = Run.party[who].data.name
	if not scroll.is_empty():
		Run.remove_find(scroll)
	var from_aether := mini(Run.aether, int(r.coin))  # Aether Crystals pay first
	Run.aether -= from_aether
	Run.coins -= int(r.coin) - from_aether
	_rites[id] = who
	if _ritual_place() == "dungeon":
		var minutes: float = float(r.minutes) + (Rituals.SPELLBOOK_EXTRA if scroll.is_empty() and Rituals.from_spellbook(Run.party[who].data, id) else 0.0)
		Run.pass_time(minutes * 60.0 * (0.5 if not scroll.is_empty() else 1.0))  # a scroll takes half the time
	var result := [true, 0]
	if r.get("check", false):
		var skill := Rituals.best_skill(id, Run.party[who].data)
		result = await _roller().hero_test(who, skill, int(r.get("dc", 0)), Rituals.helped(who, skill))
	var said := ""
	match id:
		"alarm_ward":
			said = "A line of salt rings the camp. Tonight counts as watched."
		"moonlit_vigil":
			said = "A circle of silver-dusted earth. No beast will find the camp tonight."
		"grove_sanctuary":
			said = "Roots and marks ring the camp. Nothing will find you tonight."
		"lunar_augury":
			var j := Run.journey
			j.augury = j.deck[0]
			j.augury_named = int(result[1]) >= Rituals.AUGURY_NAMES
			var card: Dictionary = JourneyCards.DATA[j.augury]
			said = "The smoke shows %s (%d)%s." % [Rituals.omen_of(j.augury), result[1], ": %s, %s" % [card.name, card.suit] if j.augury_named else ""]
		"beast_messenger":
			Run.deadline += 1
			Run.word_sent = Run.contract
			said = "A sparrow takes your words to %s. The job's deadline gains a day: %s." % [_client(), _deadline_line()]
		"skyreading":
			var j := Run.journey
			j.north_rests = Run.rests + 1
			said = "You know north (%d): you can't get Lost tomorrow." % result[1]
			if int(result[1]) >= Rituals.SKY_WHERE:
				said += " %d card%s of road left." % [j.deck.size(), "" if j.deck.size() == 1 else "s"]
			if int(result[1]) >= Rituals.SKY_THREATS:
				var threat := j.deck.slice(0, Rituals.SKY_CARDS).any(func(c: String) -> bool: return String(JourneyCards.DATA[c].suit) == "Threat")
				said += " The birds say %s in the next %d." % ["something waits" if threat else "nothing hunts", Rituals.SKY_CARDS]
		"tongues_of_ink":
			Run.party[who]["tongues"] = Rituals.TONGUES_SECONDS
			_level.heroes[who].effects["tongues"] = Rituals.TONGUES_SECONDS
			said = "%s understands every tongue for an hour." % name
		"preserve_the_fallen":
			for member: Dictionary in Run.party:
				member["preserved"] = Run.day() + Rituals.PRESERVED_DAYS
			said = "Oils and wrappings, ready for any of you. For %d days, nobody rises in the Hollow King's court." % Rituals.PRESERVED_DAYS
		"disenchant_magic_item":
			var item := _disenchanting
			var worth := Enchants.aether(item)
			var title := Enchants.title(item)
			for i in Run.party.size():
				var pack := Run.party[i].case as Backpack
				if item in pack.items():
					pack.remove(item)
					if not Enchants.is_worn_item(String(item.name)):
						pack.stow(Enchants.plain(item))  # it was just there: it fits again
			Run.aether += worth
			said = "The %s's magic bleeds out into Aether Crystals worth %d.%s" % [title, worth, "" if Enchants.is_worn_item(String(item.name)) else " The piece is ordinary now."]
		"speak_with_the_departed":
			var told: Array[String] = []
			for node: Dictionary in _untold().slice(0, int(result[1]) / Rituals.DEPARTED_PER):
				node["told"] = true
				told.append(str(node.name))
			said = "The dead answer %d question%s (%d)%s" % [told.size(), "" if told.size() == 1 else "s", result[1],
				": %s. Their traps and hidden doors will show when you go in." % ", ".join(told) if not told.is_empty() else ", and say nothing of use."]
	Events.say("%s performs %s." % [name, r.name], Rituals.COLOR)
	_rituals.call_deferred(back, "%s%s performs %s. %s" % [name, " reads the scroll, and it crumbles:" if not scroll.is_empty() else "", r.name, said])


## Disenchant Magic Item: the piece being unpicked.
var _disenchanting := {}


## Magic items in the packs (not worn): [who, item].
func _magic_items() -> Array:
	var out: Array = []
	for i in Run.party.size():
		if not Run.party[i].alive:
			continue
		for item: Dictionary in (Run.party[i].case as Backpack).items():
			if item.kind == "gear" and (Enchants.of(item) or Enchants.is_worn_item(String(item.name))):
				out.append([i, item])
	return out


## Towns Leyline Passage could reach from here: ones the party has been in. With a job still to do, only its town.
func _leyline_places() -> Array[String]:
	var out: Array[String] = []
	var in_town := Run.journey == null
	if Run.job == "taken":
		if not in_town and Run.contract in Run.visited:
			out.append(Run.contract)
		return out
	for c: String in Run.visited:
		if not (in_town and c == Run.contract):
			out.append(c)
	return out


## Who here could perform Leyline Passage: [who, scroll or {}], known first.
func _leyline_casters() -> Array:
	var out: Array = []
	for i in Run.party.size():
		if Run.party[i].alive and "leyline_passage" in Rituals.known(Run.party[i].data):
			out.append([i, {}])
	for pair: Array in Rituals.scrolls():
		if String(pair[1].ritual) == "leyline_passage":
			out.append([pair[0], pair[1]])
	return out


## Where to: each town, then the passage.
func _leyline_menu(who: int, scroll: Dictionary, back: Callable) -> void:
	var r: Dictionary = Rituals.DATA["leyline_passage"]
	var entries: Array = []
	for c in _leyline_places():
		var town: String = Run.CONTRACTS[c].town
		entries.append(["To %s (%d coin)" % [town, r.coin], func() -> void:
			if Run.coins < int(r.coin):
				back.call_deferred()
				return
			Run.coins -= int(r.coin)
			if not scroll.is_empty():
				Run.remove_find(scroll)
			Events.say.call_deferred("%s opens the leylines. The Caravan steps out beside the standing stones at %s." % [Run.party[who].data.name, town], Rituals.COLOR)
			_leyline_to.call_deferred(c)])
	entries.append(["Back", back])
	_ask("Leyline Passage", [r.text, "%s%s. You have %d coin." % [Run.party[who].data.name, " reads the scroll" if not scroll.is_empty() else " leads it", Run.coins]] as Array[String], entries, back)


## Out of the road (or the town) and into a town you know. Home ends the trip home; another town is travelled to.
func _leyline_to(c: String) -> void:
	var j := Run.journey
	if j:
		if j.home or j.to:
			_off_the_road(j)
		Run.journey = null
		if c == Run.contract:
			if j.home and _home_then.is_valid():
				_home_then.call()
				return
			_start_in_town()
			return
	Run.travel_to(c)
	_start_in_town()


## Whoever rolls the checks here: the road's dice on the road, the town's hidden ones elsewhere.
func _roller() -> Journey:
	return Run.journey if Run.journey else _dice


## Rooms on the chart you haven't been to and the dead haven't told you of, nearest layers first.
func _untold() -> Array:
	if Run.map == null:
		return []
	var out: Array = Run.map.nodes.filter(func(n: Dictionary) -> bool:
		return n.status == DungeonMap.Status.UNKNOWN and not n.get("told", false) and not n.has("memory"))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.layer) < int(b.layer))
	return out


## The party's dead who could be called back: a body, and not past raising.
func _fallen() -> Array[int]:
	var out: Array[int] = []
	for i in Run.party.size():
		if not Run.party[i].alive and not Run.party[i].lost and int(Run.party[i].deaths) < Run.RAISE_LIMIT:
			out.append(i)
	return out


## Hit Dice left among the living, here and now.
func _party_hit_dice() -> int:
	var out := 0
	for hero in _level.heroes:
		if hero.state != Fighter.State.DEAD:
			out += HitDice.left(hero)
	return out


## The night's work of Call Back the Fallen: the coin and 5 Hit Dice, from those with the most left, and the check.
func _call_back(who: int, j: Journey) -> String:
	var dead := _calling_back
	_calling_back = -1
	_work[who] = CAMP_WORK[0]
	var r: Dictionary = Rituals.DATA["call_back_the_fallen"]
	var name: String = Run.party[who].data.name
	if dead < 0 or Run.party[dead].alive or Run.coins < int(r.coin) or _party_hit_dice() < Rituals.CALL_BACK_DICE:
		return "%s can't finish the ritual: the coin or the Hit Dice aren't there." % name
	Run.coins -= int(r.coin)
	for d in Rituals.CALL_BACK_DICE:
		var giver: Fighter = null
		for hero in _level.heroes:
			if hero.state != Fighter.State.DEAD and HitDice.left(hero) > 0 and (giver == null or HitDice.left(hero) > HitDice.left(giver)):
				giver = hero
		giver.spent["hit_dice"] = int(giver.spent.get("hit_dice", 0)) + 1
	var skill := Rituals.best_skill("call_back_the_fallen", Run.party[who].data)
	var result := await j.hero_test(who, skill, int(r.dc), Rituals.helped(who, skill))
	var back_name: String = Run.party[dead].data.name
	if not result[0]:
		return "%s works all night to call %s back (%d against %d). The heart doesn't start." % [name, back_name, result[1], r.dc]
	var member: Dictionary = Run.party[dead]
	member.alive = true
	member.hp = Rituals.CALL_BACK_HEALTH
	member.exhaustion = maxf(float(member.exhaustion), Rituals.CALL_BACK_EXHAUSTION)
	member.dread = 0.0
	member.dread_meter = 0.0
	if dead < _level.heroes.size():
		var hero := _level.heroes[dead]
		hero.visible = true
		hero.process_mode = Node.PROCESS_MODE_INHERIT
		hero.rise(Rituals.CALL_BACK_HEALTH)
		hero.exhaustion = member.exhaustion
	Events.say("%s breathes again" % back_name, Rituals.COLOR)
	return "%s works all night (%d against %d), and before dawn %s's heart starts: back with 1 health and %d Exhaustion." % [
		name, result[1], r.dc, back_name, int(Rituals.CALL_BACK_EXHAUSTION)]


# --- Heritage choices at the fire ---

## A Wasteland Goblin's next mutation, and a Shifter's second form from level 5, when they're owed.
func _heritage_entries(back: Callable) -> Array:
	var out: Array = []
	for i in Run.party.size():
		if not Run.party[i].get("alive", true):
			continue
		for c: Dictionary in Heritage.camp_choices(i):
			out.append(["%s: %s" % [c.title, Run.party[i].data.name], _choose_camp.bind(i, c.field, back)])
	for i in Heritage.owed():
		out.append(["Mutation: %s" % Run.party[i].data.name, _choose_mutation.bind(i, back)])
	for i in Heritage.forms_owed():
		out.append(["Second form: %s" % Run.party[i].data.name, _choose_form.bind(i, back)])
	return out


## Many Masks, Lingering Essence, Sworn, Warding Charm: the choices are Heritage.camp_choices.
func _choose_camp(i: int, field: String, back: Callable) -> void:
	var found := Heritage.camp_choices(i).filter(func(c: Dictionary) -> bool: return c.field == field)
	if found.is_empty():
		back.call()
		return
	var choice: Dictionary = found[0]
	var sheet := _sheet_of(i)
	var now: Variant = sheet.get(field)
	var entries: Array = []
	for option: Array in choice.options:
		var on: bool = option[0] in now if now is Array else option[0] == now
		entries.append(["%s%s" % [option[1], "  (now)" if on else ""], func() -> void:
			if not Heritage.take_camp_choice(i, field, option[0], _level.heroes if _level else []):
				Events.say("Not enough coin for the materials")
			back.call_deferred(), "[color=#d8b65a]%s[/color]\n%s" % [option[1], option[2]]])
	entries.append(["Not now", back])
	_ask("%s: %s" % [sheet.name, choice.title], [] as Array[String], entries, back)


func _choose_mutation(i: int, back: Callable) -> void:
	var name: String = Run.party[i].data.name
	var now := String(Run.party[i].data.get("mutation", ""))
	var entries: Array = []
	for id: String in Heritage.MUTATIONS:
		var m: Dictionary = Heritage.MUTATIONS[id]
		entries.append(["%s%s" % [m.name, " (now)" if id == now else ""], func() -> void:
			Heritage.set_mutation(i, id, false, _level.heroes if _level else [])
			back.call_deferred(), "[color=#d8b65a]%s[/color]\n%s" % [m.name, m.text]])
	entries.append(["Not now", back])
	_ask("%s's mutation" % name, ["Last time the change came by chance. This time %s chooses. If they don't, they keep what they have, and the next is rolled." % name] as Array[String], entries, back)


func _choose_form(i: int, back: Callable) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for id: String in Heritage.FORMS:
		if id in sheet.forms:
			continue
		var form: Dictionary = Heritage.FORMS[id]
		entries.append([form.name, func() -> void:
			sheet.forms.append(id)
			Heritage.refit(i, sheet, _level.heroes if _level else [])
			back.call_deferred(), "[color=#d8b65a]%s[/color]\n%s" % [form.name, form.text]])
	entries.append(["Not now", back])
	_ask("%s's second form" % sheet.name, ["At level 5 a Shifter learns a second form, and Shift changes between them."] as Array[String], entries, back)


func _sheet_of(i: int) -> CharacterSheet:
	var sheet := CharacterSheet.from_dict(Run.party[i].data.sheet)
	sheet.exp = Run.party[i].exp
	return sheet


## A hero's sheet changed: their numbers follow, and they're rested and whole after the days of it.
func _set_sheet(i: int, sheet: CharacterSheet) -> void:
	var member: Dictionary = Run.party[i]
	var data := HeroKits.fighter_data(sheet)
	member.data = data
	member.hp = float(data.hp)
	(member.case as Backpack).cols = maxi((member.case as Backpack).cols, int(data.case_cols))
	(member.case as Backpack).proficiency = data.proficiency


func _do_training(chosen: Array) -> void:
	var cost := 0
	for i: int in chosen:
		cost += _sheet_of(i).training_cost()
	Run.coins -= cost
	Run.watch += Run.WATCHES_A_DAY * TRAINING_DAYS
	Run.town_days(TRAINING_DAYS)
	_level_steps.clear()
	Run.rests += 1  # days in the yard
	_trained_lines = ["%d days pass in the inn's yard. It's %s." % [TRAINING_DAYS, Calendar.long_date(Run.day())]]
	for i: int in chosen:
		var sheet := _sheet_of(i)
		var target := sheet.ready_level()
		var start := sheet.level
		var hp := 0
		while sheet.level < target:
			var die := int(sheet.calling().hit_die)
			var roll := _dice.rng.randi_range(1, die)
			var gained := sheet.gain_level(roll)
			hp += gained
			Journey.pending.append({"label": "%s, level %d: Hit Die" % [sheet.name, sheet.level], "dice": [[die, roll, true]],
				"flat": sheet.value("CON"), "total": gained, "dc": 0})
			if sheet.job == "Fighter" and sheet.level == Feats.SUBCLASS_AT:
				_level_steps.append(_fighter_subclass.bind(i))
			if sheet.job == "Fighter":
				_level_steps.append(_learn_feat.bind(i))
			if sheet.job == "Rogue" and sheet.level == RoguePaths.SUBCLASS_AT:
				_level_steps.append(_rogue_subclass.bind(i))
			if sheet.job == "Wizard" and sheet.level == ArcanePaths.SUBCLASS_AT:
				_level_steps.append(_wizard_subclass.bind(i))
			if sheet.job == "Ranger" and sheet.level == RangerPaths.SUBCLASS_AT:
				_level_steps.append(_ranger_subclass.bind(i))
			if sheet.job == "Ranger" and sheet.level == RangerPaths.TACTICS_AT:
				_level_steps.append(_ranger_choices.bind(i, RangerPaths.TACTICS_AT))
			if sheet.job == "Rogue":
				_level_steps.append(_rogue_growth.bind(i))
			if Spells.casts_spells(sheet.job):
				_level_steps.append(_caster_growth.bind(i))
			if sheet.level == 4:
				_level_steps.append(_improve.bind(i))
			if sheet.level == 5:
				_level_steps.append(_advance_skill.bind(i, "Level 5: a Skill Advance"))
		sheet.exp = Run.party[i].exp
		_set_sheet(i, sheet)
		if sheet.level >= CharacterSheet.MAX_LEVEL:
			var said := Run.earn_lp(i, Legacy.TOP_LEVEL, "reaching level %d" % sheet.level, "top_level")
			if said:
				_trained_lines.append(said)
		_trained_lines.append("%s goes from level %d to %d, and %d HP." % [sheet.name, start, sheet.level, hp])
	_next_level_step()


func _next_level_step() -> void:
	if _level_steps.is_empty():
		_ask("Training", _trained_lines, [["Go on", func() -> void: enter_town.call_deferred()]], func() -> void: enter_town())
		return
	var step: Callable = _level_steps.pop_front()
	step.call()


## Level 4, the Improvement: two picks from a Talent, a Skill Advance and a step in gear proficiency.
## The same one twice is fine. CharacterSheet.improved counts them.
func _improve(i: int) -> void:
	var sheet := _sheet_of(i)
	var left := 2 - sheet.improved.size()
	if left <= 0:
		_next_level_step.call_deferred()
		return
	var again := _improve.bind(i)
	var entries: Array = []
	if not Talents.open_for(sheet).is_empty():
		entries.append(["A Talent", _pick_talent.bind(i, again)])
	entries.append(["A Skill Advance", _advance_skill.bind(i, "Improvement: a Skill Advance", again, "skill")])
	if not _gear_catalogs(sheet).is_empty():
		entries.append(["A step in gear proficiency", _gear_step.bind(i, again)])
	_ask("%s: Improvement" % sheet.name, ["Level 4. Choose two, or the same one twice: %d to go." % left] as Array[String], entries)


const GEAR_TIERS: Array[String] = ["", "Simple", "Advanced", "Elite"]
const CATALOGS := {"arsenal": "Arsenal", "armory": "Armory", "equipment": "Equipment"}


## The class's catalogues not yet at Elite.
func _gear_catalogs(sheet: CharacterSheet) -> Array[String]:
	var out: Array[String] = []
	var gear: Dictionary = Rulebook.classes().get(sheet.job, {}).get("gear", {})
	for catalog: String in CATALOGS:
		if sheet.gear_tier(catalog) < 3 and gear.values().any(func(e: Dictionary) -> bool: return Catalog.catalogue_of(e) == catalog):
			out.append(catalog)
	return out


func _gear_step(i: int, then: Callable) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	for catalog in _gear_catalogs(sheet):
		var tier := sheet.gear_tier(catalog)
		entries.append(["%s: %s to %s" % [CATALOGS[catalog], GEAR_TIERS[tier], GEAR_TIERS[tier + 1]], func() -> void:
			sheet.gear_steps.append(catalog)
			sheet.improved.append("gear")
			_set_sheet(i, sheet)
			_trained_lines.append("%s can use %s gear from the %s now." % [sheet.name, GEAR_TIERS[tier + 1], CATALOGS[catalog]])
			then.call_deferred()])
	entries.append(["Back", then])
	_ask("%s: Improvement" % sheet.name, ["A step up in one of your class's gear catalogues."] as Array[String], entries)


func _pick_talent(i: int, then: Callable) -> void:
	var sheet := _sheet_of(i)
	var entries: Array = []
	var family := Talents.family(sheet)
	for id in Talents.open_for(sheet):
		entries.append(["%s (%s%s): %s" % [Talents.title(id), Talents.DATA[id].list, ", Family" if id in family else "", Talents.DATA[id].text], _talent_chosen.bind(i, id, then)])
	entries.append(["Back", then])
	var lists := ", ".join(Talents.lists_for(sheet.job))
	_ask("%s: a Talent" % sheet.name, ["A %s chooses from the %s Talents." % [sheet.job, lists]] as Array[String], entries)


## What the Talent still needs chosen, then take it.
## swap: the Talent it replaces, at a rest (-1 at the Improvement).
func _talent_chosen(i: int, id: String, then: Callable, choice := "", raise := "", swap := -1) -> void:
	var sheet := _sheet_of(i)
	var base := _without_talent(sheet, swap)
	var back := _pick_talent.bind(i, then) if swap < 0 else _talent_instead.bind(i, swap, then)
	var t: Dictionary = Talents.DATA[id]
	if id == "attribute_increase" and choice.is_empty():
		_ask("%s: %s" % [sheet.name, t.name], [String(t.text)] as Array[String], [
			["+2 to one attribute, +1 to another", _attribute_increase.bind(i, then, [2, 1], [], swap)],
			["+1 to three attributes", _attribute_increase.bind(i, then, [1, 1, 1], [], swap)],
			["Back", back]])
		return
	if t.has("choice") and choice.is_empty():
		var entries: Array = []
		for option in Talents.choices(base, id):
			entries.append([option, _talent_chosen.bind(i, id, then, option, "", swap)])
		entries.append(["Back", back])
		_ask("%s: %s" % [sheet.name, t.name], ["Choose the %s." % String(t.choice)] as Array[String], entries)
		return
	var ups := Talents.raises(base, id)
	if ups.size() > 1 and not t.get("both", false) and raise.is_empty():
		var entries: Array = []
		for attribute in ups:
			entries.append(["+1 %s (%d)" % [attribute, base.score(attribute)], _talent_chosen.bind(i, id, then, choice, attribute, swap)])
		entries.append(["Back", back])
		_ask("%s: %s" % [sheet.name, t.name], ["Which attribute does it raise?"] as Array[String], entries)
		return
	if swap >= 0:
		var problem := sheet.swap_problem(swap, id, choice, raise)
		if not problem.is_empty():
			_ask("%s: Talents" % sheet.name, ["Not that one: %s." % problem] as Array[String], [["Back", back]], back)
			return
		_swap_done(i, swap, id, choice, raise, then)
		return
	sheet.take_talent(id, choice, raise)
	sheet.improved.append("talent")
	_set_sheet(i, sheet)
	_trained_lines.append("%s takes the %s Talent." % [sheet.name, Talents.label(sheet.talents[-1])])
	then.call_deferred()


## The Attribute Score Increase: plan is the points, one attribute each; chosen, those picked so far.
func _attribute_increase(i: int, then: Callable, plan: Array, chosen: Array, swap := -1) -> void:
	if chosen.size() == plan.size():
		var parts: Array[String] = []
		for k in plan.size():
			parts.append("%s+%d" % [chosen[k], plan[k]])
		_talent_chosen(i, "attribute_increase", then, ",".join(parts), "", swap)
		return
	var sheet := _sheet_of(i)
	var base := _without_talent(sheet, swap)
	var entries: Array = []
	for attribute: String in Rulebook.ATTRIBUTES:
		if attribute in chosen or base.score(attribute) >= Talents.MOST:
			continue
		entries.append(["%s %d" % [attribute, base.score(attribute)], _attribute_increase.bind(i, then, plan, chosen + [attribute], swap)])
	entries.append(["Back", _pick_talent.bind(i, then) if swap < 0 else _talent_instead.bind(i, swap, then)])
	_ask("%s: Attribute Score Increase" % sheet.name, ["The attribute to raise by %d. None past %d." % [plan[chosen.size()], Talents.MOST]] as Array[String], entries)


func _advance_skill(i: int, why: String, then := Callable(), mark := "") -> void:
	var sheet := _sheet_of(i)
	var tiers: Array[String] = ["untrained", "Trained", "Adept", "Expert"]
	var entries: Array = []
	var skills: Array = Rulebook.skills().filter(func(s: String) -> bool: return sheet.can_advance(s))
	skills.sort_custom(func(a: String, b: String) -> bool: return sheet.skill_tier(a) > sheet.skill_tier(b) or (sheet.skill_tier(a) == sheet.skill_tier(b) and a < b))
	for skill: String in skills:
		var tier := sheet.skill_tier(skill)
		entries.append(["%s: %s to %s" % [skill, tiers[tier], tiers[tier + 1]], func() -> void:
			sheet.advances.append(skill)
			if mark:
				sheet.improved.append(mark)
			_set_sheet(i, sheet)
			_trained_lines.append("%s: %s is %s now." % [sheet.name, skill, tiers[tier + 1]])
			(then if then.is_valid() else _next_level_step).call_deferred()])
	if then.is_valid():
		entries.append(["Back", then])
	_ask("%s: %s" % [sheet.name, why], ["Choose a skill to step up a tier."] as Array[String], entries)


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
	var ill := 0
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		if member.alive and not String(member.get("disease", "")).is_empty():
			ill += 1
			var price := _cost(Disease.price(String(member.disease)))
			entries.append(["Cure %s of %s (%d coin)" % [member.data.name, Disease.name_of(member.disease), price], func() -> void:
				if Run.coins < price:
					_healer.call_deferred("You can't pay for that.")
					return
				Run.coins -= price
				member["disease"] = ""
				Sfx.play("coin")
				_healer.call_deferred("%s is well again." % member.data.name)])
	var temple := Towns.has_district(_job("town"), "Temple")
	if temple:
		var draught := _cost(Towns.TEMPLE_DRAUGHT)
		lines.append("The temple's hospice. A priest will bless anyone who spends a Term here in Devotion, and tends those in Recovery for nothing.")
		entries.append(["Buy a healing draught (%d coin)" % draught, func() -> void:
			if Run.coins < draught:
				_healer.call_deferred("You can't pay for that.")
				return
			if Alchemy.add_doses(Run.party, "minor_healing", 1) < 1:
				_healer.call_deferred("Nobody has room for it.")
				return
			Run.coins -= draught
			Sfx.play("coin")
			_healer.call_deferred("A Minor Healing Potion, stoppered with wax.")])
	if dead == 0 and ill == 0:
		lines.append("\"Nobody for me today. Good.\"")
	elif dead == 0:
		lines.append("\"A fever? I've a draught for that.\" You have %d coin." % Run.coins)
	else:
		lines.append("Every time a hero dies, raising them costs %d more and brings them back with a point more Exhaustion. At %d, they stay dead. You have %d coin." % [Run.RAISE_STEP, Run.RAISE_LIMIT, Run.coins])
	entries.append(["Leave", func() -> void: pass])
	_ask("The temple" if temple else "The healer", lines, entries)


func _raise(who: int) -> void:
	if not Run.raise_dead(who):
		_healer.call_deferred("You can't pay for that.")
		return
	enter_town.call_deferred()  # back on their feet, out in the square
	Events.say.call_deferred("%s breathes again" % Run.party[who].data.name, Color("9fc08a"))


## The road north: out to the job, or home and done.
func _leave_town() -> void:
	_board_tidy()
	match Run.job:
		"":
			_tell("The road out", ["Nobody's paying you to go out there yet. See %s at the inn, or read the contract board beside it." % _client()] as Array[String])
		"taken":
			var lines: Array[String] = ["The wagon is ready to go %s, to %s." % [_job("way"), _job("place")], _deadline_line()]
			if Run.light == Run.Light.DARK:
				lines.append("You have no light. %s is dark, and so is the road at night." % _cap(_job("place")))
			_ask("Set out?", lines, [["Set out", _set_out], ["Give up the job and leave town", _give_up], ["Not yet", func() -> void: pass]])
		"banished", "unfinished":
			_tell("The road out", ["Report to %s at the inn first." % _client()] as Array[String])
		_:
			var lines: Array[String] = ["The job here is over. Take the road to another town, or end the run with %d coin." % Run.coins]
			if not Run.finds.is_empty():
				lines.append("Treasure unsold: worth %d at Base Price." % Run.finds_value())
			var entries: Array = []
			for next: String in Run.roads():
				var town: String = Run.CONTRACTS[next].town
				entries.append(["Take the road to %s (%s; %s)" % [town, "been there" if Run.settled.has(next) else "they have work",
					"your own wagon" if Run.wagon_rolls() else "a carter's wagon, %d coin" % _carter()],
					_travel.bind(next)])
			for caster: Array in _leyline_casters():
				if not _leyline_places().is_empty():
					entries.append(["Leyline Passage, %s%s" % [Run.party[caster[0]].data.name, " (a scroll)" if not caster[1].is_empty() else ""], _leyline_menu.bind(caster[0], caster[1], _leave_town)])
					break
			entries.append_array([["Leave for good: end the run", _leave_for_good], ["Not yet", func() -> void: pass]])
			_ask("Leave %s?" % _job("town"), lines, entries)


## Walking away: the deadline will pass with the barrow awake, and the steward wants his Advance.
func _give_up() -> void:
	var back := Run.fail_job()
	Run.shame(Towns.FAILED_JOB)
	var lines: Array[String] = ["You give up the job. Each of you loses %d Influence here." % Towns.FAILED_JOB]
	lines.append_array(_client_standing(-1))
	if back > 0:
		lines.append("You hand back %d of the Advance." % back)
	_debt_lines(lines)
	_ask(_client(), lines, [["Go on", _leave_town]])


## On to another town: the wagon, with what the party bought for it.
func _travel(next: String) -> void:
	if Run.coins < _carter():
		_tell("The carter", ["\"%d, or you walk, and you're not walking with my wagon.\" You have %d coin." % [_carter(), Run.coins]] as Array[String])
		return
	Run.coins -= _carter()
	Run.rests += 1  # the stay in town is over
	Run.left_town()
	for gain: Array in Run.invest_limelight():
		Events.say.call_deferred("%s's name will be remembered in %s: Influence +%d" % [gain[0], _job("town"), gain[1]], Color("d8b65a"))
	Run.journey = Journey.between(Run.contract, next, Run.seed_value)
	_chart_ahead.call_deferred()


## The client's wagon went back when the job was settled: between towns, a carter takes you.
func _carter() -> int:
	if Run.wagon_rolls():
		return 0  # you drive your own
	return Run.CARTER * Run.party.filter(func(m: Dictionary) -> bool: return m.alive and not m.lost).size()


func _set_out() -> void:
	Run.rests += 1  # the stay in town is over
	Run.left_town()
	Run.invest_limelight()
	Run.journey = Journey.out_to(Run.contract, Run.seed_value)
	_chart_ahead.call_deferred()


func _leave_for_good(note := "") -> void:
	var lines: Array[String] = ["%s." % _job("done") if Run.job == "done" else "%s %s." % [_job("name"), _job("still")]]
	if note:
		lines.append(note)
	for job: Dictionary in Run.commissions:
		lines.append("The Workshops will send %s's %s on after them." % [Run.party[job.who].data.name, Enchants.title(job.item)])
	for gain: Array in Run.invest_limelight():
		lines.append("%s's name will be remembered in %s: Influence +%d." % [gain[0], _job("town"), gain[1]])
	lines.append("You leave %s on %s, with %d coin." % [_job("town"), Calendar.long_date(Run.day()), Run.coins])
	var dead := Run.party.filter(func(m: Dictionary) -> bool: return not m.alive and not m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	if not dead.is_empty():
		lines.append("%s stay%s behind in the healer's back room, unraised, and %s gone for good." % [" and ".join(dead), "s" if dead.size() == 1 else "",
			"is" if dead.size() == 1 else "are"])
	var lost := Run.party.filter(func(m: Dictionary) -> bool: return m.lost).map(func(m: Dictionary) -> String: return m.data.name)
	if not lost.is_empty():
		lines.append("%s never came out of the dark." % " and ".join(lost))
	_end.call_deferred("The road goes on", lines)


func _end(heading: String, lines: Array[String]) -> void:
	Run.settle_roster()
	_save_due = ""
	if not Net.is_guest():
		Saves.clear_run()  # the trip is over: Load Game sets out again
		Saves.note(_party_list(), "Between trips")
	lines.append_array(Run.legacy_news())
	_clear()
	_mouse(false)
	_ui.add_child(MenuScreen.create(heading, lines, [["Back to the surface", show_title]], show_title))


func _clear() -> void:
	if Net.is_host() and _level:
		Net.end_level()
	for child in _ui.get_children():
		_ui.remove_child(child)
		child.queue_free()
	_pause_menu = null
	_shrine_menu = null
	_case = null
	if _level:
		_world.remove_child(_level)
		_level.queue_free()
		_level = null


func _mouse(captured: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
