class_name TownLevel
extends JourneyLevel
## A town to walk about in: Harrow's Ford, so far. Every place is a RoadMark that asks main.gd
## through landmark_requested, as on the road: "steward" at the inn, "outfitter", "healer",
## "market", "hall:<faction>", "tavern", "healer" (the temple, where there is one), "terms" (a Term of Lifestyles) and "train" at the inn, and "leave" at the road out.
## The dead aren't here: they lie in the healer's back room until they're raised.

const TOWN_TILES := "res://scenes/tiles/town/"
## Faction halls, by the tile's spot names.
const HALLS := {"Hearthroot": "hearthroot_granges", "Saltway": "saltway_company"}
const TILE := {"Harrow's Ford": "harrows_ford", "Thornwick": "thornwick", "The Silver City": "silver_city"}
## A city's districts, by the tile's spot names: [spot, mark, words].
const DISTRICTS := [
	["Library", "library", "Hold to go into the Library"],
	["Noble", "noble", "Hold to call at the manor in the Noble Quarter"],
	["Arena", "arena", "Hold to look in at the Arena"],
	["Undercity", "undercity", "Hold to go down into the Undercity"],
]

## Where the town is: "Harrow's Ford".
var town := ""
## The watch, once someone's resisted it. null until then.
var watch: Pack
var _watch_beaten := false


static func open_town(p_town: String) -> TownLevel:
	var level := TownLevel.new()
	level.town = p_town
	level.setup({"id": 0, "kind": "town", "name": p_town, "seed": hash([Run.seed_value, p_town]), "chain": 1, "threat": 0,
		"race": "", "shrine": false, "omens": [], "boons": []})
	return level


func hour() -> Journey.Hour:
	return Journey.Hour.DAY


func _tiles_path() -> String:
	return TOWN_TILES


func _tile() -> String:
	return TILE[town]


func _spawn_props() -> void:
	var spot := func(id: String) -> Transform3D: return tiles[0].node.spot(id)
	var wagon := CaravanWagon.new()
	add_child(wagon)
	wagon.global_transform = spot.call("Wagon")
	_mark("Wagon", "leave", "Hold to set out, %s" % Run.job_info().way if Run.job in ["", "taken", "banished", "unfinished"]
		else "Hold to take the road on")
	_mark("Inn", "steward", "Hold to see %s at the inn" % Run.job_info().client_name)
	_mark("Inn", "train", "Hold to train in the inn's back yard", false, Vector3(2.4, 0, 0.6))
	_mark("Inn", "terms", "Hold to spend a Term in %s (%d days)" % [town, Lifestyles.DAYS], false, Vector3(-2.4, 0, 0.6))
	_board(spot.call("Inn") * Transform3D(Basis.IDENTITY, BOARD_AT))
	_mark("Inn", "board", "Hold to read the contract board", false, BOARD_AT)
	_mark("Outfitter", "outfitter", "Hold to buy light, supplies and gear")
	_mark("Healer", "healer", "Hold to go into the temple" if Towns.has_district(town, "Temple") else "Hold to see the healer")
	_mark("Market", "market", "Hold to sell at the market stall")
	if Towns.has_district(town, "Market"):
		_mark("Market", "moneychanger", "Hold to see the moneychanger (Holdings)", false, Vector3(2.4, 0, 0.6))
	_mark("Outfitter", "wagons", "Hold to look over the wagon yard", false, Vector3(-2.4, 0, 0.6))
	_mark("Wagon", "estate", "Hold to ride out to your Estate" if Run.estate_here() else "Hold to ask about land near %s" % town, false, Vector3(-3.0, 0, 1.5))
	for buyer: String in Run.buyers:
		var at := hall_spot(buyer)
		if at:
			_mark(at, "hall:" + buyer, "Hold to visit %s" % Factions.display_name(buyer))
	for district: Array in DISTRICTS:
		if tiles[0].node.has_node(district[0]):
			_mark(district[0], district[1], district[2])
	if tiles[0].node.has_node("Ring"):
		_folk(spot.call("Arena") * Transform3D(Basis.IDENTITY, Vector3(2.4, 0, 0.6)), [Color("a8322c"), Color("5a4a3a")])
	_mark("Tavern", "tavern", "Hold to go into the tavern")
	if Towns.has_district(town, "Tavern"):
		_mark("Tavern", "den", "Hold to go down to the dice in the back room", false, Vector3(-2.4, 0, 0.6))
	if tiles[0].node.has_node("Workshops"):
		_mark("Workshops", "workshops", "Hold to look in at the Workshops")
		_mark("Workshops", "wainwright", "Hold to see the wainwright", false, Vector3(2.4, 0, 0.6))
	_folk(spot.call("Folk"), [Color("7a5a3a"), Color("5a6a4a"), Color("8a7a9a")])
	_folk(spot.call("Market") * Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.6)), [Color("a06a3a")])
	_folk(spot.call("Inn") * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.0)), [Color("3a4a6a")])


## The contract board, against the inn's front wall beside the door, from the Inn spot (whose +z is the door).
const BOARD_AT := Vector3(4.4, 0, 0.5)


## Two posts, a roof plank, and the notices pinned up.
func _board(at: Transform3D) -> void:
	var board := Node3D.new()
	add_child(board)
	board.global_transform = at
	var wood := Color("5a4030")
	for x: float in [-0.75, 0.75]:
		RoadFinds._box(board, Vector3(0.12, 2.0, 0.12), Vector3(x, 1.0, 0), wood)
	RoadFinds._box(board, Vector3(1.6, 1.0, 0.06), Vector3(0, 1.35, 0), Color("6a4a32"))
	RoadFinds._box(board, Vector3(1.8, 0.08, 0.3), Vector3(0, 2.0, 0), wood)
	var paper := [Color("e8dcc0"), Color("d8c8a0"), Color("efe4cc")]
	for i in 5:
		RoadFinds._box(board, Vector3(0.3, 0.38, 0.01), Vector3(-0.55 + i * 0.27, 1.38 + (0.12 if i % 2 == 0 else -0.1), -0.04), paper[i % 3])


## Where a Faction's hall is on this town's tile: "Hall_<faction>", or the older towns' own names. "" if it has none.
func hall_spot(faction: String) -> String:
	if tiles[0].node.has_node("Hall_" + faction):
		return "Hall_" + faction
	for id: String in HALLS:
		if HALLS[id] == faction and tiles[0].node.has_node(id):
			return id
	return ""


# --- The Arena ---

## The bout being fought: its pit fighter's pack and the hero in the ring. null between bouts.
var bout: Pack
var bout_hero: Fighter


## A prize fight: the hero in the ring, a pit fighter facing them, the others outside the ring. It ends in
## landmark "bout_won" (he yields at half health) or "bout_lost" (the hero is beaten, or walks out).
func start_bout(hero: Fighter) -> Pack:
	var node: MapTile = tiles[0].node
	hero.global_transform = node.spot("Ring")
	for other in heroes:
		if other != hero and other.is_up():
			other.global_position = _ground(node.spot("Arena").origin + Vector3(_rng.randf_range(-1.5, 1.5), 0, _rng.randf_range(-1.0, 0.0)))
	var ids: Array[String] = ["pit_fighter"]
	bout = _make_pack("arena", ids, [node.spot("Corner").origin])
	bout.bout = true
	bout_hero = hero
	bout.begin_duel(hero)
	Events.say("The crowd roars. %s steps into the ring." % hero.display_name, Color("d8b65a"))
	return bout


func _on_pack_resolved(pack: Pack, how: String) -> void:
	if pack == bout and how in ["bout_won", "bout_lost"]:
		var hero := bout_hero
		for member in pack.members:
			member.retire()  # back to the pits
		bout = null
		bout_hero = null
		if hero.state == Fighter.State.DOWNED:
			hero.revive()
		landmark_requested.emit(how, hero)
		return
	super(pack, how)


func _announce() -> void:
	Events.say(town, Color("d9cfc0"))


func banner() -> String:
	return town


func objective() -> String:
	match Run.job:
		"":
			return "See %s at the inn about %s." % [Run.job_info().client_name, Run.job_info().place]
		"taken":
			return "Buy light and supplies, then set out from the wagon."
		"banished", "unfinished":
			return "Report to %s at the inn." % Run.job_info().client_name
	if not Run.finds.is_empty():
		return "Sell your Treasure at the halls or the market."
	return "Your business here is done. Go to the wagon to end the run."


func _check_secured() -> void:
	if watch and not _watch_beaten and watch.active_members().is_empty() and watch.members.any(func(m: Fighter) -> bool: return m.is_up()):
		_watch_beaten = true
		Events.say("The watch is beaten. You're still wanted in %s." % town, Lexicon.COLOR.watch)


# --- The watch ---

## Someone resisted: the watch comes out of the streets for them. They beat heroes down and drag
## them to the cells; they don't kill, and beaten themselves, they kneel. A watchman killed is
## blood on the street (landmark "killed_watch").
func call_the_watch() -> void:
	if watch and not watch.active_members().is_empty():
		return
	var lead := player.fighter if player and player.fighter else heroes[0]
	var spots: Array = []
	for i in Towns.watch_size(town):
		var angle := TAU * i / float(Towns.watch_size(town))
		spots.append(_ground(lead.global_position + Vector3(cos(angle), 0, sin(angle)) * 7.0))
	var ids: Array[String] = []
	for i in spots.size():
		ids.append("watchman")
	watch = _make_pack("watch", ids, spots)
	_watch_beaten = false
	for man: Fighter in watch.members:
		man.died.connect(func(_f: Fighter) -> void: landmark_requested.emit("killed_watch", null))
	watch.turn_hostile(lead)
	Events.say("Whistles in the street. The watch is coming.", Lexicon.COLOR.watch)


func watch_out() -> bool:
	return watch != null and not watch.active_members().is_empty()


func _physics_process(delta: float) -> void:
	super(delta)
	if watch_out():
		for hero in heroes:
			if hero.state == Fighter.State.DOWNED and not hero.stable:
				hero.stable = true  # held down and bound, not left to bleed
				Events.say("The watch binds %s's hands" % hero.display_name, Lexicon.COLOR.watch)


## Everyone down with the watch about: the cells, not the grave.
func give_in() -> void:
	if _done or anyone_up():
		return
	if watch_out():
		_done = true
		landmark_requested.emit("jailed", null)
		return
	super()


func exp_key(_at: Vector3) -> String:
	return ""


## The road north. main.gd decides whether you're ready.
func travel_on() -> void:
	landmark_requested.emit("leave", player.fighter if player else null)


func air() -> String:
	return "town"
